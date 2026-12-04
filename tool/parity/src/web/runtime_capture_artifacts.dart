import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

enum RuntimeCaptureArtifactFailure {
  compilerFailed,
  inputUnavailable,
  invalidJavaScript,
  invalidSourceMap,
  sourceMapLinkMismatch,
  consumedTextMismatch,
  outputNotFresh,
  outputOverlap,
  inputChanged,
  retainedArtifactChanged,
  ioFailure,
}

/// An explicit unavailable result. Callers must not substitute another build.
final class RuntimeCaptureArtifactException implements Exception {
  const RuntimeCaptureArtifactException(this.code, this.message);

  final RuntimeCaptureArtifactFailure code;
  final String message;

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'availability': 'unavailable',
    'code': code.name,
    'reason': message,
  };

  @override
  String toString() => 'Runtime capture artifacts ${code.name}: $message';
}

/// Literal file evidence, without interpreting or executing its contents.
final class RuntimeCaptureArtifactFile {
  const RuntimeCaptureArtifactFile._(
    this.path,
    this.sha256,
    this.bytes,
    this.mode,
  );

  final String path;
  final String sha256;
  final int bytes;
  final String mode;

  Map<String, Object?> toJson() => {
    'path': path,
    'sha256': sha256,
    'bytes': bytes,
    'mode': mode,
  };

  void requireCurrent() {
    final current = _fileRef(File(path));
    if (!_sameFile(this, current)) {
      _fail(
        RuntimeCaptureArtifactFailure.retainedArtifactChanged,
        'Retained artifact bytes or mode changed: $path',
      );
    }
  }
}

/// Retained outputs of one caller-recorded successful compiler operation.
///
/// This does not authenticate compiler provenance or a browser-loaded script.
/// [manifest] is a separate byte reference; the manifest cannot hash itself.
final class RuntimeCaptureArtifactBundle {
  const RuntimeCaptureArtifactBundle._(
    this.javascript,
    this.sourceMap,
    this.manifest,
    this._record,
  );

  final RuntimeCaptureArtifactFile javascript;
  final RuntimeCaptureArtifactFile sourceMap;
  final RuntimeCaptureArtifactFile manifest;
  final Map<String, Object?> _record;

  Map<String, Object?> toJson() =>
      (jsonDecode(jsonEncode(_record)) as Map).cast<String, Object?>();

  void requireCurrent() {
    javascript.requireCurrent();
    sourceMap.requireCurrent();
    manifest.requireCurrent();
  }
}

/// Checks a fresh external destination without reserving or creating it.
///
/// Registration can check capture paths here; the actual writer rechecks the
/// temporary compilation directory once it exists. Normal ancestor aliases
/// such as /var to /private/var are resolved rather than forbidden.
Directory validateRuntimeCaptureArtifactOutput({
  required Directory outputDirectory,
  required Directory sourceRoot,
  Iterable<String> additionalDisjointPaths = const [],
}) {
  if (!sourceRoot.existsSync() ||
      additionalDisjointPaths.any((path) => path.isEmpty)) {
    _fail(
      RuntimeCaptureArtifactFailure.inputUnavailable,
      'An existing source directory and explicit disjoint paths are required.',
    );
  }
  final requested = p.normalize(outputDirectory.absolute.path);
  if (FileSystemEntity.typeSync(requested, followLinks: false) !=
      FileSystemEntityType.notFound) {
    _fail(
      RuntimeCaptureArtifactFailure.outputNotFresh,
      'Use a fresh output path.',
    );
  }
  final resolved = _resolveFuture(requested);
  for (final path in [sourceRoot.path, ...additionalDisjointPaths]) {
    final other =
        FileSystemEntity.typeSync(path) == FileSystemEntityType.notFound
        ? _resolveFuture(p.normalize(p.absolute(path)))
        : File(path).resolveSymbolicLinksSync();
    if (p.equals(resolved, other) ||
        p.isWithin(resolved, other) ||
        p.isWithin(other, resolved)) {
      _fail(
        RuntimeCaptureArtifactFailure.outputOverlap,
        'Evidence must be disjoint from source and all declared capture paths.',
      );
    }
  }
  return Directory(resolved);
}

/// Copies the actual compiler JS/map pair before its temporary directory dies.
///
/// The caller owns the real compilation and must supply its unchanged argv,
/// exit code and the exact string it will return to the capture harness. This
/// helper does not compile, execute JS, load map sources or rewrite either
/// file.
/// Compiler metadata is recorded, not independently authenticated. Its narrow
/// map contract matches Dart's adjacent `entry.js` / `entry.js.map` outputs.
/// Failure is explicit and leaves any partial retained evidence in place.
RuntimeCaptureArtifactBundle retainRuntimeCaptureArtifacts({
  required Directory sourceRoot,
  required Directory outputDirectory,
  required File javascript,
  required File sourceMap,
  required String consumedJavaScript,
  required List<String> compilerArgv,
  required String compilerWorkingDirectory,
  required int compilerExitCode,
}) {
  try {
    return _retain(
      sourceRoot: sourceRoot,
      outputDirectory: outputDirectory,
      javascript: javascript,
      sourceMap: sourceMap,
      consumedJavaScript: consumedJavaScript,
      compilerArgv: compilerArgv,
      compilerWorkingDirectory: compilerWorkingDirectory,
      compilerExitCode: compilerExitCode,
    );
  } on FileSystemException catch (error) {
    throw RuntimeCaptureArtifactException(
      RuntimeCaptureArtifactFailure.ioFailure,
      error.message,
    );
  }
}

RuntimeCaptureArtifactBundle _retain({
  required Directory sourceRoot,
  required Directory outputDirectory,
  required File javascript,
  required File sourceMap,
  required String consumedJavaScript,
  required List<String> compilerArgv,
  required String compilerWorkingDirectory,
  required int compilerExitCode,
}) {
  if (compilerExitCode != 0) {
    _fail(
      RuntimeCaptureArtifactFailure.compilerFailed,
      'Compiler exit is not zero.',
    );
  }
  if (compilerArgv.isEmpty ||
      compilerArgv.any((arg) => arg.isEmpty) ||
      compilerWorkingDirectory.isEmpty) {
    _fail(
      RuntimeCaptureArtifactFailure.inputUnavailable,
      'Actual compiler argv and working directory are required.',
    );
  }
  final jsBefore = _fileRef(javascript);
  final mapBefore = _fileRef(sourceMap);
  final compilationDirectory = javascript.parent.resolveSymbolicLinksSync();
  if (!p.equals(
    compilationDirectory,
    sourceMap.parent.resolveSymbolicLinksSync(),
  )) {
    _fail(
      RuntimeCaptureArtifactFailure.sourceMapLinkMismatch,
      'The actual output pair must share its compilation directory.',
    );
  }
  final jsName = p.basename(javascript.path);
  final mapName = p.basename(sourceMap.path);
  if (!jsName.endsWith('.js')) {
    _fail(
      RuntimeCaptureArtifactFailure.invalidJavaScript,
      'Expected a .js output.',
    );
  }
  final bytes = javascript.readAsBytesSync();
  final String decoded;
  try {
    decoded = utf8.decode(bytes);
  } on FormatException {
    _fail(
      RuntimeCaptureArtifactFailure.invalidJavaScript,
      'JS is not valid UTF-8.',
    );
  }
  if (decoded != consumedJavaScript) {
    _fail(
      RuntimeCaptureArtifactFailure.consumedTextMismatch,
      'Consumed text differs from the actual compiler file decoding.',
    );
  }
  final directives = RegExp(
    r'^//# sourceMappingURL=([^\r\n]+)$',
    multiLine: true,
  ).allMatches(decoded).toList();
  if (directives.length != 1 ||
      directives.single.group(1) != mapName ||
      mapName != '$jsName.map' ||
      !RegExp(r'^[a-zA-Z0-9_.-]+$').hasMatch(mapName)) {
    _fail(
      RuntimeCaptureArtifactFailure.sourceMapLinkMismatch,
      'Expected one unchanged adjacent local sourceMappingURL.',
    );
  }
  final Object? map;
  try {
    map = jsonDecode(sourceMap.readAsStringSync());
  } on FormatException {
    _fail(RuntimeCaptureArtifactFailure.invalidSourceMap, 'Map is not JSON.');
  }
  if (map is! Map || map['version'] is! int || map['version'] != 3) {
    _fail(RuntimeCaptureArtifactFailure.invalidSourceMap, 'Expected a v3 map.');
  }
  if (map['file'] != jsName) {
    _fail(
      RuntimeCaptureArtifactFailure.sourceMapLinkMismatch,
      'The map file field must name the actual JS output basename.',
    );
  }
  final output = validateRuntimeCaptureArtifactOutput(
    outputDirectory: outputDirectory,
    sourceRoot: sourceRoot,
    additionalDisjointPaths: [compilationDirectory],
  )..createSync(recursive: true);
  final retainedJS = _fileRef(javascript.copySync(p.join(output.path, jsName)));
  final retainedMap = _fileRef(
    sourceMap.copySync(p.join(output.path, mapName)),
  );
  final jsAfter = _fileRef(javascript);
  final mapAfter = _fileRef(sourceMap);
  if (!_sameFile(jsBefore, jsAfter) ||
      !_sameFile(mapBefore, mapAfter) ||
      !_sameContent(jsBefore, retainedJS) ||
      !_sameContent(mapBefore, retainedMap)) {
    _fail(
      RuntimeCaptureArtifactFailure.inputChanged,
      'Compiler outputs changed or were not retained byte/mode-exactly.',
    );
  }
  final textBytes = utf8.encode(consumedJavaScript);
  final record = <String, Object?>{
    'schemaVersion': 1,
    'availability': 'available',
    'javascript': retainedJS.toJson(),
    'sourceMap': retainedMap.toJson(),
    'sourceMapLink': {
      'sourceMappingURL': directives.single.group(1),
      'file': map['file'],
      'version': map['version'],
      'scope':
          'Adjacent-file declarations; not mapping validation '
          'or source authentication.',
    },
    'consumedText': {
      'utf8SHA256': sha256.convert(textBytes).toString(),
      'utf8Bytes': textBytes.length,
      'matchesCompilerFileDecoding': true,
      'rawFileBytesEqualUTF8TextBytes': _sameBytes(bytes, textBytes),
      'actualEmbeddedPayloadRelation': null,
    },
    'compiler': {
      'argv': List<String>.of(compilerArgv),
      'workingDirectory': compilerWorkingDirectory,
      'exitCode': compilerExitCode,
      'scope':
          'Caller-recorded actual invocation; not independently authenticated.',
    },
    'inputSTART': [jsBefore.toJson(), mapBefore.toJson()],
    'inputEOF': [jsAfter.toJson(), mapAfter.toJson()],
    'inputSTARTEqualsEOF': true,
    'mapSourcesRead': false,
    'javascriptExecutedByWriter': false,
    'sourceAuthenticated': false,
    'sharedFrameClaim': false,
  };
  final manifest =
      File(p.join(output.path, 'runtime-capture-artifacts.v1.json'))
        ..writeAsStringSync(
          '${const JsonEncoder.withIndent('  ').convert(record)}\n',
        );
  return RuntimeCaptureArtifactBundle._(
    retainedJS,
    retainedMap,
    _fileRef(manifest),
    record,
  )..requireCurrent();
}

RuntimeCaptureArtifactFile _fileRef(File file) {
  if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
      FileSystemEntityType.file) {
    _fail(
      RuntimeCaptureArtifactFailure.inputUnavailable,
      'Expected an ordinary nonsymlink file: ${file.path}',
    );
  }
  final stat = file.statSync();
  final bytes = file.readAsBytesSync();
  if (bytes.length != stat.size) {
    _fail(
      RuntimeCaptureArtifactFailure.inputChanged,
      'File size changed during read.',
    );
  }
  return RuntimeCaptureArtifactFile._(
    file.resolveSymbolicLinksSync(),
    sha256.convert(bytes).toString(),
    stat.size,
    '0o${(stat.mode & 0x1ff).toRadixString(8)}',
  );
}

bool _sameContent(RuntimeCaptureArtifactFile a, RuntimeCaptureArtifactFile b) =>
    a.sha256 == b.sha256 && a.bytes == b.bytes && a.mode == b.mode;

bool _sameFile(RuntimeCaptureArtifactFile a, RuntimeCaptureArtifactFile b) =>
    a.path == b.path && _sameContent(a, b);

bool _sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

String _resolveFuture(String path) {
  var existing = Directory(path);
  final suffix = <String>[];
  while (FileSystemEntity.typeSync(existing.path, followLinks: false) ==
      FileSystemEntityType.notFound) {
    suffix.insert(0, p.basename(existing.path));
    final parent = existing.parent;
    if (p.equals(parent.path, existing.path)) {
      _fail(
        RuntimeCaptureArtifactFailure.outputNotFresh,
        'No existing output parent.',
      );
    }
    existing = parent;
  }
  if (!existing.existsSync()) {
    _fail(
      RuntimeCaptureArtifactFailure.outputNotFresh,
      'Output parent is not a directory.',
    );
  }
  return p.normalize(
    p.joinAll([existing.resolveSymbolicLinksSync(), ...suffix]),
  );
}

Never _fail(RuntimeCaptureArtifactFailure code, String message) =>
    throw RuntimeCaptureArtifactException(code, message);

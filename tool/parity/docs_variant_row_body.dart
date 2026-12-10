import 'dart:convert';
import 'dart:io';

import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart' show findRepoRoot;
import 'package:path/path.dart' as p;

import 'src/cli/flags.dart';
import 'src/model/docs_scene_body_contract.dart';
import 'src/model/docs_surface_capture_request.dart';
import 'src/model/docs_variant_row_body.dart';
import 'src/model/matrix_entry.dart';

// Data-only body-book author. No renderer or live authority is invoked.
void main(List<String> arguments) {
  final flags = exactFlags(arguments, const {
    'source-root',
    'manifest',
    'manifest-sha256',
    'request-book',
    'request-book-sha256',
    'out',
  });
  final root = requireSourceRoot(flags['source-root']!);
  final manifest = requireRegularFile(flags['manifest']!);
  final requestFile = requireRegularFile(flags['request-book']!);
  final output = newOutputDirectory(root, flags['out']!, [
    manifest,
    requestFile,
  ]);
  final manifestBytes = checkedBytes(manifest, flags['manifest-sha256']!);
  final requestBytes = checkedBytes(requestFile, flags['request-book-sha256']!);
  final value = jsonDecode(utf8.decode(manifestBytes));
  if (value is! Map ||
      value.length != 1 ||
      !value.containsKey('entries') ||
      value['entries'] is! List) {
    throw const FormatException('Whole original manifest envelope required.');
  }
  final entries = <MatrixEntry>[];
  for (final raw in value['entries']! as List) {
    if (raw is! Map || raw.keys.any((key) => key is! String)) {
      throw const FormatException('Original full descriptor required.');
    }
    final descriptor = raw.cast<String, Object?>();
    final entry = MatrixEntry.fromJson(descriptor);
    if (docsSurfaceJsonSha256(descriptor) !=
        docsSurfaceJsonSha256(entry.toJson())) {
      throw const FormatException('Original descriptor cannot be reduced.');
    }
    if (entry.component != 'button') {
      throw const FormatException(
        'The nine-source body contract requires a whole Button manifest.',
      );
    }
    entries.add(entry);
  }
  final original = DocsSurfaceCaptureBook.fromJson(
    jsonDecode(utf8.decode(requestBytes)),
  )..requireEntries(entries, actualManifestSha256: flags['manifest-sha256']!);
  final sources = <String, DocsSceneBodySource>{};
  for (final declared in kDocsVariantRowBodySourcePaths.entries) {
    final file = requireRegularFile(p.join(root.path, declared.value));
    if (!p.isWithin(root.path, file.path)) {
      throw const FormatException('Normal origin must remain in source root.');
    }
    final bytes = file.readAsBytesSync();
    sources[declared.key] = DocsSceneBodySource(
      repoPath: declared.value,
      sha256: docsSurfaceBytesSha256(bytes),
      bytes: bytes.length,
    );
  }
  final declaredScenes = readDocsScenes(
    'button',
    contentDir: p.join(root.path, 'docs_core/content/components'),
  );
  final scenes = <String, DocsScene>{};
  for (final entry in entries) {
    final matches = declaredScenes
        .where((scene) => scene.reference == entry.variant)
        .toList();
    if (matches.length != 1) {
      throw const FormatException('One actual original scene required.');
    }
    scenes[entry.variant] = matches.single;
  }
  final book = DocsVariantRowBodyBook(
    originalBook: original,
    originalEntries: entries,
    actualManifestSha256: flags['manifest-sha256']!,
    scenesByVariant: scenes,
    sources: sources,
  );
  requireWholeOriginalButtonProfile(entries, original, book);
  requireSourceFiles(root, book);
  checkedBytes(manifest, flags['manifest-sha256']!);
  checkedBytes(requestFile, flags['request-book-sha256']!);
  final bookBytes = utf8.encode('${jsonEncode(book.toJson())}\n');
  // Typed decode checks the complete wire; it is not source authentication.
  DocsVariantRowBodyBook.fromJson(jsonDecode(utf8.decode(bookBytes)));
  output.createSync(recursive: true);
  File(p.join(output.path, 'body-book.json'))
    ..createSync(exclusive: true)
    ..writeAsBytesSync(bookBytes, flush: true);
  writeIndex(output, 'body-book-inputs.json', {
    'schemaVersion': 1,
    'kind': 'whole-original-variant-row-body-book-inputs',
    'manifest': inputRef(manifest, manifestBytes),
    'originalRequestBook': inputRef(requestFile, requestBytes),
    'originalRequestSourceEpoch': {
      'sourceHead': original.requests.first.identity.toJson()['sourceHead'],
      'sourceTree': original.requests.first.identity.toJson()['sourceTree'],
    },
    'originalRequestSourceEpochChanged': false,
    'normalOrigins': {
      for (final source in sources.entries) source.key: source.value.toJson(),
    },
    'bodyBook': byteRef('body-book.json', bookBytes),
    'originalRows': original.requests.length,
    'bodyCases': book.cases.length,
    'declaredSupported': book.cases.where((c) => c.supportsBody).length,
    'declaredUnsupported': book.cases.where((c) => !c.supportsBody).length,
    'wholeOriginalOrderRetained': true,
    'renderersInvoked': false,
    'componentFieldsProved': 0,
    'sourceAuthenticated': false,
    'sharedCaseEligible': false,
    'pairEligible': false,
    'numericEligible': false,
    'cropProved': false,
    'wholePaintProved': false,
  });
}

/// The existing normal-author host already requires this whole profile. Keep
/// that requirement at this data entry too; never fill, subset or reindex rows.
void requireWholeOriginalButtonProfile(
  List<MatrixEntry> entries,
  DocsSurfaceCaptureBook original,
  DocsVariantRowBodyBook book,
) {
  if (entries.length != 280 ||
      entries.map((entry) => entry.key).toSet().length != 280 ||
      original.requests.length != 280 ||
      book.cases.length != 280) {
    throw const FormatException('Whole original Button280 required.');
  }
  final supported = <int>[];
  for (var slot = 0; slot < 280; slot++) {
    final request = original.requests[slot];
    final identity = request.identity.toJson();
    if (request.dependencies.length != 17 ||
        identity['sharedCaseId'] != null ||
        identity['sharedCaseSha256'] != null ||
        docsSurfaceJsonSha256(book.cases[slot].originalRequest.descriptor) !=
            docsSurfaceJsonSha256(entries[slot].toJson())) {
      throw const FormatException(
        'Original order/all17/unpaired request changed.',
      );
    }
    if (book.cases[slot].supportsBody) supported.add(slot);
  }
  if (supported.length != 70 ||
      book.cases.where((row) => !row.supportsBody).length != 210 ||
      !List.generate(
        70,
        (index) => index + 20,
      ).asMap().entries.every((entry) => supported[entry.key] == entry.value)) {
    throw const FormatException(
      'Original70 slots20..89 and unsupported210 required.',
    );
  }
}

/// Closed explicit flags, without duplicate or valueless arguments.
Map<String, String> exactFlags(List<String> arguments, Set<String> names) {
  final flags = parseFlags(arguments);
  if (arguments.length != names.length ||
      flags.length != names.length ||
      !flags.keys.toSet().containsAll(names) ||
      flags.values.any((value) => value.trim().isEmpty) ||
      arguments.any(
        (value) => !value.startsWith('--') || !value.contains('='),
      )) {
    throw ArgumentError('Required exact --name=value flags: $names');
  }
  return flags;
}

/// Data files must come from the same checkout as these relative imports.
Directory requireSourceRoot(String path) {
  final root = Directory(Directory(path).resolveSymbolicLinksSync());
  final compiledRoot = Directory.fromUri(
    Platform.script.resolve('../../'),
  ).resolveSymbolicLinksSync();
  final discoveredRoot = findRepoRoot().resolveSymbolicLinksSync();
  if (!p.equals(root.path, compiledRoot) ||
      !p.equals(discoveredRoot, compiledRoot)) {
    throw const FormatException(
      'CLI imports, discovered checkout and supplied root differ.',
    );
  }
  return root;
}

/// Rejects a symbolic-link file and returns its physical regular path.
File requireRegularFile(String path) {
  if (FileSystemEntity.typeSync(path, followLinks: false) !=
      FileSystemEntityType.file) {
    throw FileSystemException('Regular input file required.', path);
  }
  return File(File(path).resolveSymbolicLinksSync());
}

/// Reads the complete literal input and requires the caller's exact digest.
List<int> checkedBytes(File file, String expectedSha256) {
  final bytes = requireRegularFile(file.path).readAsBytesSync();
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(expectedSha256) ||
      docsSurfaceBytesSha256(bytes) != expectedSha256) {
    throw FormatException('Literal input digest changed: ${file.path}');
  }
  return bytes;
}

/// A fresh output is physically outside the checkout and all input files.
Directory newOutputDirectory(Directory root, String path, List<File> inputs) {
  final output = Directory(p.normalize(p.absolute(path)));
  if (FileSystemEntity.typeSync(output.path, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw const FileSystemException('Output must be a new owned path.');
  }
  var parent = output.parent;
  while (!parent.existsSync()) {
    parent = parent.parent;
  }
  final physical = p.normalize(
    p.join(
      parent.resolveSymbolicLinksSync(),
      p.relative(output.path, from: parent.path),
    ),
  );
  if (p.equals(root.path, physical) ||
      p.isWithin(root.path, physical) ||
      inputs.any(
        (input) =>
            p.equals(input.path, physical) || p.isWithin(physical, input.path),
      )) {
    throw const FileSystemException('Source, inputs and output must differ.');
  }
  return Directory(physical);
}

/// Verifies every declared normal origin without altering its source epoch.
void requireSourceFiles(Directory root, DocsVariantRowBodyBook book) {
  for (final source in book.sources.values) {
    final file = requireRegularFile(p.join(root.path, source.repoPath));
    if (!p.isWithin(root.path, file.path)) {
      throw const FormatException('Normal origin left the supplied root.');
    }
    final bytes = checkedBytes(file, source.sha256);
    if (bytes.length != source.bytes) {
      throw const FormatException('Normal origin length changed.');
    }
  }
}

/// Literal bytes, independent of JSON-value identity links.
Map<String, Object?> byteRef(String path, List<int> bytes) => {
  'path': path,
  'sha256': docsSurfaceBytesSha256(bytes),
  'bytes': bytes.length,
};

/// Names the actual physical input, without claiming it is authenticated.
Map<String, Object?> inputRef(File file, List<int> bytes) =>
    byteRef(file.path, bytes);

/// An index is a separate description; it never rewrites the artifact bytes.
void writeIndex(Directory output, String name, Map<String, Object?> value) {
  File(p.join(output.path, name))
    ..createSync(exclusive: true)
    ..writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(value)}\n',
      flush: true,
    );
}

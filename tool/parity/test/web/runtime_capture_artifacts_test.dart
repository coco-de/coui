import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';

import '../../src/web/runtime_capture_artifacts.dart';

void main() {
  late Directory root;
  late Directory source;
  late Directory compilation;
  late File javascript;
  late File sourceMap;
  late Directory output;
  const script =
      'const label = "\uC800\uC7A5";\n//# sourceMappingURL=entry.js.map\n';
  setUp(() {
    root = Directory.systemTemp.createTempSync(
      'runtime-capture-artifacts-test-',
    );
    source = Directory('${root.path}/source')..createSync();
    compilation = Directory('${root.path}/temporary-compilation')..createSync();
    javascript = File('${compilation.path}/entry.js')
      ..writeAsStringSync(script);
    sourceMap = File('${compilation.path}/entry.js.map')
      ..writeAsStringSync(
        jsonEncode({
          'version': 3,
          'file': 'entry.js',
          'sources': ['never-read.dart', 'https://invalid.example/source.dart'],
          'names': <String>[],
          'mappings': 'AAAA',
        }),
      );
    output = Directory('${root.path}/evidence');
  });
  tearDown(() => root.deleteSync(recursive: true));

  RuntimeCaptureArtifactBundle retain({String? consumed, int exitCode = 0}) =>
      retainRuntimeCaptureArtifacts(
        sourceRoot: source,
        outputDirectory: output,
        javascript: javascript,
        sourceMap: sourceMap,
        consumedJavaScript: consumed ?? javascript.readAsStringSync(),
        compilerArgv: const ['actual-dart', 'compile', 'js', '-O1'],
        compilerWorkingDirectory: source.path,
        compilerExitCode: exitCode,
      );

  Matcher fails(RuntimeCaptureArtifactFailure code) => throwsA(
    isA<RuntimeCaptureArtifactException>().having((e) => e.code, 'code', code),
  );

  test('retains exact linked files before compiler directory deletion', () {
    final jsBytes = javascript.readAsBytesSync();
    final mapBytes = sourceMap.readAsBytesSync();
    final bundle = retain();
    compilation.deleteSync(recursive: true);
    bundle.requireCurrent();
    expect(File(bundle.javascript.path).readAsBytesSync(), jsBytes);
    expect(File(bundle.sourceMap.path).readAsBytesSync(), mapBytes);
    expect(bundle.javascript.sha256, sha256.convert(jsBytes).toString());
    expect(bundle.sourceMap.sha256, sha256.convert(mapBytes).toString());
    final record = bundle.toJson();
    expect(record['availability'], 'available');
    expect(record['inputSTART'], record['inputEOF']);
    expect(record['mapSourcesRead'], false);
    expect(record['sourceAuthenticated'], false);
    expect(record['sharedFrameClaim'], false);
    expect(output.listSync().length, 3);
    final consumed = record['consumedText']! as Map;
    expect(
      consumed['utf8SHA256'],
      sha256.convert(utf8.encode(script)).toString(),
    );
    expect(consumed['rawFileBytesEqualUTF8TextBytes'], true);
    expect(consumed['actualEmbeddedPayloadRelation'], isNull);
  });

  test('records decoding separately and never rewrites a byte-order mark', () {
    final original = [0xef, 0xbb, 0xbf, ...utf8.encode(script)];
    javascript.writeAsBytesSync(original);
    final bundle = retain();
    expect(File(bundle.javascript.path).readAsBytesSync(), original);
    final consumed = bundle.toJson()['consumedText']! as Map;
    expect(consumed['matchesCompilerFileDecoding'], true);
    expect(consumed['rawFileBytesEqualUTF8TextBytes'], false);
    expect(consumed['actualEmbeddedPayloadRelation'], isNull);
  });

  test('missing and symlink maps are unavailable without output creation', () {
    sourceMap.deleteSync();
    expect(retain, fails(RuntimeCaptureArtifactFailure.inputUnavailable));
    final other = File('${root.path}/other.map')..writeAsStringSync('{}');
    Link(sourceMap.path).createSync(other.path);
    expect(retain, fails(RuntimeCaptureArtifactFailure.inputUnavailable));
    expect(output.existsSync(), false);
  });

  test(
    'different compilation directories and map file claims are rejected',
    () {
      final moved = sourceMap.copySync('${root.path}/entry.js.map');
      sourceMap = moved;
      expect(
        retain,
        fails(RuntimeCaptureArtifactFailure.sourceMapLinkMismatch),
      );
      sourceMap = File('${compilation.path}/entry.js.map')
        ..writeAsStringSync('{"version":3,"file":"another.js"}');
      expect(
        retain,
        fails(RuntimeCaptureArtifactFailure.sourceMapLinkMismatch),
      );
      expect(output.existsSync(), false);
    },
  );

  test('remote, traversing and duplicate sourceMappingURL are rejected', () {
    for (final directive in [
      'https://invalid.example/entry.js.map',
      '../entry.js.map',
      'entry.js.map\n//# sourceMappingURL=entry.js.map',
    ]) {
      javascript.writeAsStringSync(
        'const x = 1;\n//# sourceMappingURL=$directive\n',
      );
      expect(
        retain,
        fails(RuntimeCaptureArtifactFailure.sourceMapLinkMismatch),
      );
    }
    expect(output.existsSync(), false);
  });

  test('invalid map and unrelated consumed text fail explicitly', () {
    sourceMap.writeAsStringSync('not-json');
    expect(retain, fails(RuntimeCaptureArtifactFailure.invalidSourceMap));
    sourceMap.writeAsStringSync('{"version":3.0,"file":"entry.js"}');
    expect(retain, fails(RuntimeCaptureArtifactFailure.invalidSourceMap));
    expect(
      () => retain(consumed: '$script// changed'),
      fails(RuntimeCaptureArtifactFailure.consumedTextMismatch),
    );
    expect(
      () => retain(exitCode: 1),
      fails(RuntimeCaptureArtifactFailure.compilerFailed),
    );
    expect(output.existsSync(), false);
  });

  test('existing output and final symlink never replace prior evidence', () {
    output.createSync();
    final keep = File('${output.path}/old')..writeAsStringSync('keep');
    expect(retain, fails(RuntimeCaptureArtifactFailure.outputNotFresh));
    expect(keep.readAsStringSync(), 'keep');
    output = Directory('${root.path}/output-link');
    Link(output.path).createSync('${root.path}/missing');
    expect(retain, fails(RuntimeCaptureArtifactFailure.outputNotFresh));
  });

  test('rejects overlap with source or any compilation directory subtree', () {
    for (final path in [
      '${source.path}/retained',
      '${compilation.path}/retained',
    ]) {
      output = Directory(path);
      expect(retain, fails(RuntimeCaptureArtifactFailure.outputOverlap));
      expect(output.existsSync(), false);
    }
  });

  test(
    'resolves ordinary parent aliases and rejects aliased compilation overlap',
    () {
      final alias = Link('${root.path}/alias')..createSync(root.path);
      output = Directory('${alias.path}/retained');
      final bundle = retain();
      expect(
        bundle.javascript.path,
        '${root.resolveSymbolicLinksSync()}/retained/entry.js',
      );
      output = Directory('${alias.path}/temporary-compilation/nested');
      expect(retain, fails(RuntimeCaptureArtifactFailure.outputOverlap));
    },
  );

  test('later retained bytes or symlink replacement fails currentness', () {
    final bundle = retain();
    final retained = File(bundle.sourceMap.path);
    final original = retained.readAsBytesSync();
    retained.writeAsStringSync('{}');
    expect(
      bundle.requireCurrent,
      fails(RuntimeCaptureArtifactFailure.retainedArtifactChanged),
    );
    retained.deleteSync();
    final equalBytes = File('${root.path}/equal.map')
      ..writeAsBytesSync(original);
    Link(retained.path).createSync(equalBytes.path);
    expect(
      bundle.requireCurrent,
      fails(RuntimeCaptureArtifactFailure.inputUnavailable),
    );
  });

  test(
    'preflight creates nothing and rejects future capture overlap '
    'in both directions',
    () {
      final valid = validateRuntimeCaptureArtifactOutput(
        outputDirectory: output,
        sourceRoot: source,
        additionalDisjointPaths: ['${root.path}/future/canonical'],
      );
      expect(valid.existsSync(), false);
      expect(output.existsSync(), false);
      for (final other in [
        '${output.path}/future/canonical',
        root.path,
        javascript.path,
      ]) {
        final candidate = other == javascript.path
            ? Directory('${javascript.path}/nested')
            : output;
        expect(
          () => validateRuntimeCaptureArtifactOutput(
            outputDirectory: candidate,
            sourceRoot: source,
            additionalDisjointPaths: [other],
          ),
          throwsA(isA<RuntimeCaptureArtifactException>()),
        );
      }
      expect(output.existsSync(), false);
    },
  );
}

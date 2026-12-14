// Synthetic completed-build records exercise integrity refusals only. They do
// not authenticate a build, mount a normal State or execute a browser capture.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';

import '../../src/web/normal_playground_bundle.dart';

const _head = '1111111111111111111111111111111111111111';
const _tree = '2222222222222222222222222222222222222222';

void _json(File file, Object value) =>
    file.writeAsStringSync(jsonEncode(value));

void main() {
  late Directory root;
  late Directory assets;
  late Directory control;
  late File input;
  late File index;
  late Directory sourceRoot;

  setUp(() {
    root = Directory.systemTemp.createTempSync('normal-playground-bundle-');
    sourceRoot = Directory('${root.path}/source')..createSync();
    assets = Directory('${sourceRoot.path}/docs_site/build/jaspr')
      ..createSync(recursive: true);
    control = Directory('${root.path}/control')..createSync();
    input = File('${root.path}/input.json');
    index = File('${root.path}/index.json');
    _json(input, {
      'sourceHead': _head,
      'sourceTree': _tree,
      'sourceRoot': sourceRoot.path,
      'entryKey': 'same-original-key',
      'captureAvailableWidthPx': 800,
    });
    final stage = {
      'name': 'normal-build',
      'cwd': '${sourceRoot.path}/docs_site',
      'argv': [
        'jaspr',
        'build',
        '--optimize=1',
        '--input',
        kNormalPlaygroundServerEntry,
      ],
    };
    _json(File('${control.path}/config.ACTUAL-GO.json'), {
      'sourceHead': _head,
      'sourceTree': _tree,
      'sourceRoot': sourceRoot.path,
      'environmentRequiredBeforeInvoke': {
        'COUI_NORMAL_PLAYGROUND_BUILD_INPUT': input.absolute.path,
      },
      'requiredSourceSHA256': {
        input.absolute.path: sha256.convert(input.readAsBytesSync()).toString(),
      },
      'stages': [stage],
    });
    _json(File('${control.path}/START.runner.json'), {
      'source': {
        'Git': [_head, _tree],
      },
    });
    _json(File('${control.path}/EOF.runner.json'), {
      'source': {
        'Git': [_head, _tree],
      },
      'exitCode': 0,
      'primaryError': null,
      'postcheckError': null,
      'stages': [
        {...stage, 'exitCode': 0},
      ],
    });
    _json(File('${control.path}/EOF.official.json'), {
      'exitCode': 0,
      'TERMRequested': false,
      'forcedKill': false,
      'automaticRetry': false,
      'officialPIDAbsent': true,
      'officialPGAbsent': true,
      'jobDirectoriesPresent': <String>[],
    });
    for (final name in [
      'flutter_bootstrap.js',
      'flutter.js',
      'main.dart.js',
      kNormalPlaygroundClientBundle,
    ]) {
      File('${assets.path}/$name').writeAsStringSync('original $name');
    }
    File('${assets.path}/index.html').writeAsStringSync(
      '<script src="$kNormalPlaygroundClientBundle"></script>',
    );
    indexCompletedNormalPlaygroundBundle(
      directory: assets,
      buildControl: control,
      originalInput: input,
      output: index,
    );
  });
  tearDown(() => root.deleteSync(recursive: true));

  CompletedNormalPlaygroundBundle open() =>
      CompletedNormalPlaygroundBundle.open(directory: assets, index: index);

  test('an original asset is served byte-for-byte without rebuilding', () {
    final bundle = open();
    expect(
      bundle.readAsset('/main.dart.js'),
      File('${assets.path}/main.dart.js').readAsBytesSync(),
    );
    expect(bundle.readAsset('/../outside'), isNull);
    expect(bundle.readAsset('/absent.js'), isNull);
    bundle.requireCurrent();
  });
  test('changed input file is rejected after a successful open', () {
    final bundle = open();
    _json(input, {'sourceHead': _head, 'sourceTree': _tree, 'changed': true});
    expect(bundle.requireCurrent, throwsStateError);
    expect(() => bundle.readAsset('/main.dart.js'), throwsStateError);
  });
  test('same head and key cannot bind a different build input', () {
    final other = File('${root.path}/other-input.json');
    final payload = (jsonDecode(input.readAsStringSync()) as Map)
        .cast<String, Object?>();
    payload['captureAvailableWidthPx'] = 640;
    _json(other, payload);
    expect(
      () => indexCompletedNormalPlaygroundBundle(
        directory: assets,
        buildControl: control,
        originalInput: other,
        output: File('${root.path}/other-index.json'),
      ),
      throwsStateError,
    );
  });
  test('same input cannot bind another serving directory', () {
    final other = Directory('${root.path}/other-assets')..createSync();
    for (final file in assets.listSync().whereType<File>()) {
      file.copySync('${other.path}/${file.uri.pathSegments.last}');
    }
    expect(
      () => indexCompletedNormalPlaygroundBundle(
        directory: other,
        buildControl: control,
        originalInput: input,
        output: File('${root.path}/other-directory-index.json'),
      ),
      throwsStateError,
    );
  });
  test('mutated in-memory input or index is rejected', () {
    final bundle = open();
    bundle.input['foreign'] = true;
    expect(bundle.requireCurrent, throwsStateError);
    final other = open();
    other.data['files'] = <Map<String, Object?>>[];
    expect(() => other.readAsset('/main.dart.js'), throwsStateError);
  });
  test('new symbolic link cannot disappear from the current roster', () {
    final bundle = open();
    Link('${assets.path}/late.js').createSync('${assets.path}/main.dart.js');
    expect(bundle.requireCurrent, throwsStateError);
  });
  test('changed requested asset bytes are never served', () {
    final bundle = open();
    File('${assets.path}/main.dart.js').writeAsStringSync('replacement');
    expect(() => bundle.readAsset('/main.dart.js'), throwsStateError);
  });
  test('failed or missing final build outcome rejects existing assets', () {
    final bundle = open();
    final end = File('${control.path}/EOF.runner.json');
    final data = (jsonDecode(end.readAsStringSync()) as Map)..['exitCode'] = 1;
    _json(end, data);
    expect(bundle.requireCurrent, throwsStateError);
    File('${control.path}/EOF.official.json').deleteSync();
    expect(open, throwsA(isA<FileSystemException>()));
  });
}

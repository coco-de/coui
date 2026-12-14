// Synthetic completed-build records exercise integrity refusals only. They do
// not authenticate a build, mount a normal State or execute a browser capture.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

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

  setUp(() {
    root = Directory.systemTemp.createTempSync('normal-playground-bundle-');
    assets = Directory('${root.path}/assets')..createSync();
    control = Directory('${root.path}/control')..createSync();
    input = File('${root.path}/input.json');
    index = File('${root.path}/index.json');
    _json(input, {
      'sourceHead': _head,
      'sourceTree': _tree,
      'sourceRoot': '${root.path}/source',
    });
    final stage = {
      'name': 'normal-build',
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
      'jobDirectoriesPresent': [],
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

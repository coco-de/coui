import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:test/test.dart';

import '../../src/model/box_observation_source_spec.dart';
import '../../src/source/docs_scene_declarations.dart';

// A small mechanical loader fixture from ordinary original parser output and
// actual source bytes. It does not claim to be an original whole-matrix export,
// a capture source book or source-ownership proof. The genuine full declaration
// book is checked separately by the capture's publication/source preflight.
void main() {
  final root = findRepoRoot();
  final scenes = readDocsScenes('button'); // One preparation call, no build.
  final anatomy = scenes.firstWhere((scene) => scene.tag == 'Anatomy');
  final preview = scenes.firstWhere((scene) => scene.tag == 'Preview');
  late Directory temporary;
  late File manifest;
  late File contractFile;
  late File gitFile;
  late Map<String, Object?> contract;
  late Map<String, Object?> git;
  late List<Map<String, Object?>> entries;

  void writeContract() => contractFile.writeAsStringSync(jsonEncode(contract));

  void writeGit() {
    gitFile.writeAsStringSync(jsonEncode(git));
    contract['allGitSourceBook'] = _ref(gitFile);
    writeContract();
  }

  DocsSceneDeclarations load({Directory? sourceRoot}) =>
      DocsSceneDeclarations.load(
        sourceRoot: sourceRoot ?? root,
        manifestFile: manifest,
        declarationsFile: contractFile,
      );

  Map<String, String> authority(DocsSceneDeclarations declarations) =>
      declarations.anatomyAuthority(
        entryKey: entries.first['key']! as String,
        component: 'button',
        reference: anatomy.reference,
      );

  setUp(() {
    temporary = Directory.systemTemp.createTempSync('docs-declaration-test-');
    manifest = File('${temporary.path}/manifest.json');
    contractFile = File('${temporary.path}/declarations.json');
    gitFile = File('${temporary.path}/git.json');
    entries = [
      for (final scene in [anatomy, preview])
        for (final theme in ['light', 'dark'])
          {
            'key': 'button-${scene.reference}-$theme-defaultStyle',
            'component': 'button',
            'variant': scene.reference,
            'theme': theme,
            'surfaceStyle': 'defaultStyle',
            'probes': [
              {
                'role': 'root',
                'boxObservationSource': BoxObservationSourceSpec.docsStage
                    .toJson(),
              },
            ],
          },
    ];
    manifest.writeAsStringSync(jsonEncode({'entries': entries}));
    final byReference = {
      for (final scene in [anatomy, preview]) scene.reference: scene,
    };
    git = {
      'sourceHead': 'mechanical-fixture-origin',
      'sourceTree': 'mechanical-fixture-tree',
      'rows': [
        for (final logical in [
          ...kDocsAnatomyDeclarationSources,
          'docs_core/content/components/button.md',
        ])
          _sourceRow(root, logical),
      ],
    };
    contract = {
      'schemaVersion': 1,
      'sourceHead': git['sourceHead'],
      'sourceTree': git['sourceTree'],
      'expectedDefaultManifest': _ref(manifest),
      'allKeys': [for (final entry in entries) entry['key']],
      'perKey': {
        for (final (ordinal, entry) in entries.indexed)
          entry['key']! as String: {
            'manifestOrdinal': ordinal,
            'key': entry['key'],
            'component': 'button',
            'sceneReference': entry['variant'],
            'theme': entry['theme'],
            'surfaceStyle': 'defaultStyle',
            'tag': byReference[entry['variant']]!.tag,
            'inputKey': 'button/${entry['variant']}',
            'sourceTuple': BoxObservationSourceSpec.docsStage.toJson(),
            'originalIdentityJSONSHA256': sha256
                .convert(utf8.encode(byReference[entry['variant']]!.identity))
                .toString(),
            'sourceLogicalPath': 'docs_core/content/components/button.md',
          },
      },
      'sceneInputs': {
        for (final scene in [anatomy, preview])
          'button/${scene.reference}': {
            'inputKey': 'button/${scene.reference}',
            'component': 'button',
            'sceneReference': scene.reference,
            'tag': scene.tag,
            'sourceLogicalPath': 'docs_core/content/components/button.md',
            'originalSceneJSON': scene.toJson(),
            'originalIdentityJSON': scene.identity,
          },
      },
    };
    writeGit();
  });
  tearDown(() => temporary.deleteSync(recursive: true));

  test(
    'original representative values retain exactly ordered closure rows',
    () {
      final value = authority(load());
      final rows = (git['rows']! as List).cast<Map<String, Object?>>();
      final closure = {
        'declarationContractSHA256': _sha(contractFile),
        'allGitSourceBookSHA256': _sha(gitFile),
        'sourceRows': rows,
      };
      expect(value.keys, [
        'component',
        'reference',
        'tag',
        'documentPath',
        'documentSha256',
        'sourceClosureSha256',
        'manifestSha256',
        'sceneValueSha256',
      ]);
      expect(value['tag'], 'Anatomy');
      expect(
        value['sourceClosureSha256'],
        sha256.convert(utf8.encode(jsonEncode(closure))).toString(),
      );
      expect(
        value['sceneValueSha256'],
        sha256.convert(utf8.encode(anatomy.identity)).toString(),
      );
      expect(() => value['tag'] = 'Preview', throwsUnsupportedError);
    },
  );

  test('non-Anatomy membership never receives Anatomy authority', () {
    final declarations = load();
    expect(
      declarations.tagFor(
        entryKey: entries.last['key']! as String,
        component: 'button',
        reference: preview.reference,
      ),
      'Preview',
    );
    expect(
      () => declarations.anatomyAuthority(
        entryKey: entries.last['key']! as String,
        component: 'button',
        reference: preview.reference,
      ),
      throwsFormatException,
    );
  });

  test('missing or borrowed original operation arguments fail closed', () {
    final declarations = load();
    for (final args in [
      ('missing-key', 'button', anatomy.reference),
      (entries.first['key']! as String, 'badge', anatomy.reference),
      (entries.first['key']! as String, 'button', preview.reference),
    ]) {
      expect(
        () => declarations.anatomyAuthority(
          entryKey: args.$1,
          component: args.$2,
          reference: args.$3,
        ),
        throwsFormatException,
      );
    }
  });

  test(
    'changed actual manifest bytes cannot borrow the declaration digest',
    () {
      manifest.writeAsStringSync('${manifest.readAsStringSync()}\n');
      expect(load, throwsFormatException);
    },
  );

  test('whole ordered roster rejects missing extra and duplicate keys', () {
    final original = List<Object?>.of(contract['allKeys']! as List);
    for (final keys in [
      original.reversed.toList(),
      original.sublist(1),
      [...original, original.first],
    ]) {
      contract['allKeys'] = keys;
      writeContract();
      expect(load, throwsFormatException);
    }
  });

  test('a missing or extra per-entry declaration is not a success subset', () {
    final rows = contract['perKey']! as Map<String, Object?>;
    final removed = rows.remove(entries.last['key']);
    writeContract();
    expect(load, throwsFormatException);
    rows[entries.last['key']! as String] = removed;
    rows['extra'] = removed;
    writeContract();
    expect(load, throwsFormatException);
  });

  test(
    'boolean versions ordinals and tuple versions cannot alias integers',
    () {
      final rows = contract['perKey']! as Map<String, Object?>;
      final first = rows[entries.first['key']]! as Map<String, Object?>;
      contract['schemaVersion'] = true;
      writeContract();
      expect(load, throwsFormatException);
      contract['schemaVersion'] = 1;
      first['manifestOrdinal'] = false;
      writeContract();
      expect(load, throwsFormatException);
      first['manifestOrdinal'] = 0;
      first['sourceTuple'] = {
        ...BoxObservationSourceSpec.docsStage.toJson(),
        'schemaVersion': true,
      };
      writeContract();
      expect(load, throwsFormatException);
    },
  );

  test(
    'full original scene values cannot be replaced under the same reference',
    () {
      final inputs = contract['sceneInputs']! as Map<String, Object?>;
      final input =
          inputs['button/${anatomy.reference}']! as Map<String, Object?>;
      input['originalSceneJSON'] = {
        ...anatomy.toJson(),
        'attributes': {'demo': 'foreign'},
      };
      writeContract();
      expect(load, throwsFormatException);
    },
  );

  test('unreferenced scene inputs cannot be silently retained', () {
    final inputs = contract['sceneInputs']! as Map<String, Object?>;
    inputs['extra'] = inputs.values.first;
    writeContract();
    expect(load, throwsFormatException);
  });

  test('Git book bytes and source epochs are independently checked', () {
    gitFile.writeAsStringSync('${gitFile.readAsStringSync()}\n');
    expect(load, throwsFormatException);
    git['sourceHead'] = 'foreign';
    writeGit();
    expect(load, throwsFormatException);
  });

  test('duplicate logical source rows fail closed', () {
    final rows = git['rows']! as List;
    rows.add(rows.first);
    writeGit();
    expect(load, throwsFormatException);
  });

  test(
    'missing or changed closed factory source is not a missing-file waiver',
    () {
      final rows = git['rows']! as List;
      final first = rows.removeAt(0);
      writeGit();
      expect(load, throwsFormatException);
      rows.insert(0, {
        ...(first as Map<String, Object?>),
        'sha256': '0'.padLeft(64, '0'),
      });
      writeGit();
      expect(load, throwsFormatException);
    },
  );

  test(
    'document bytes belong to the source root and declared logical path',
    () {
      final declarations = load();
      final rows = git['rows']! as List;
      final document = rows.last as Map<String, Object?>;
      document['sha256'] = '0'.padLeft(64, '0');
      writeGit();
      // Construction only checks the fixed factory closure. Document authority
      // is checked at the exact per-entry lookup, before the builder operation.
      expect(() => authority(load()), throwsFormatException);
      expect(authority(declarations)['tag'], 'Anatomy');
    },
  );

  test(
    'a foreign current source root cannot reuse the original source book',
    () {
      expect(() => load(sourceRoot: temporary), throwsFormatException);
    },
  );
}

String _sha(File file) => sha256.convert(file.readAsBytesSync()).toString();

Map<String, Object?> _ref(File file) => {
  'path': file.path,
  'sha256': _sha(file),
  'bytes': file.lengthSync(),
  'mode': '0o${(file.statSync().mode & 0xfff).toRadixString(8)}',
};

Map<String, Object?> _sourceRow(Directory root, String logical) {
  final file = File('${root.path}/$logical');
  final bytes = file.readAsBytesSync();
  return {
    'path': logical,
    'gitMode': '100644',
    'gitBlobSHA1': sha1.convert([
      ...utf8.encode('blob ${bytes.length}\u0000'),
      ...bytes,
    ]).toString(),
    'sha256': sha256.convert(bytes).toString(),
    'bytes': bytes.length,
    'mode': '0o${(file.statSync().mode & 0xfff).toRadixString(8)}',
  };
}

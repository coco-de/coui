@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart' show CoreSurfaceStyleId;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../docs_scene_body_contract.dart';
import '../src/model/docs_scene_body_contract.dart';
import '../src/model/docs_surface_capture_request.dart';
import '../src/model/matrix_entry.dart';
import '../src/model/parity_theme.dart';
import '../src/model/parity_tier.dart';
import '../src/model/probe_spec.dart';

// Synthetic metadata only. No factory, mounted owner, renderer or source proof.
const _kHead = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
const _kTree = 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';
const _kMarkdown = '''
<Playground component="button" />

<Preview demo="button/states" />

<VariantRow name="one" component="button" props="variant=primary" label="" />

<Anatomy demo="button/anatomy">
<AnatomyItem part="label" name="child">Original annotation.</AnatomyItem>
</Anatomy>

<SizeSpec component="button" label="original size caption" />

<Card demo="button/states" title="Original title">

**Original body** and [original link](https://example.invalid).

</Card>
''';

typedef _Fixture = ({
  DocsSceneBodyContract contract,
  List<int> manifest,
  List<int> mismatchInput,
  List<Map<String, Object?>> descriptors,
  Map<String, Map<String, Object?>> scenes,
  Map<String, DocsSceneBodySource> documents,
  List<DocsSceneBodySource> sources,
  DocsSceneBodyMismatchBook reviewed,
});

Map<String, Object?> _copy(Object? value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, Object?>();

DocsSceneBodySource _source(String path, String text) => DocsSceneBodySource(
  repoPath: path,
  sha256: docsSurfaceBytesSha256(utf8.encode(text)),
  bytes: utf8.encode(text).length,
);

DocsSceneBodyExcerpt _excerpt(String platform) {
  final body = platform == 'flutter'
      ? "return Text('native original body');\n"
      : "return div([Text('web body'), Text('original caption')]);\n";
  const prefix = '// synthetic prefix\n';
  final whole = '$prefix$body// synthetic suffix\n';
  return DocsSceneBodyExcerpt(
    source: _source('docs_core/lib/pages/button/button_$platform.dart', whole),
    symbol: '_syntheticStates',
    startByte: utf8.encode(prefix).length,
    endByte: utf8.encode('$prefix$body').length,
    body: body,
    bodySha256: docsSurfaceBytesSha256(utf8.encode(body)),
  );
}

_Fixture _fixture({bool reviewed = false}) {
  final sourceScenes = visibleDocsScenes(
    _kMarkdown,
    sourcePath: '/SYNTHETIC/docs_core/content/components/button.md',
  );
  expect(sourceScenes.map((s) => s.tag).toSet(), {
    'Playground',
    'Preview',
    'VariantRow',
    'Anatomy',
    'SizeSpec',
    'Card',
  });
  final descriptors = <Map<String, Object?>>[];
  final scenes = <String, Map<String, Object?>>{};
  for (final scene in sourceScenes) {
    for (final theme in ParityTheme.values) {
      for (final style in CoreSurfaceStyleId.values) {
        final key = 'button-${scene.reference}-${theme.name}-${style.name}';
        final entry = MatrixEntry(
          component: 'button',
          variant: scene.reference,
          theme: theme,
          surfaceStyle: style,
          tier: ParityTier.t1,
          probes: [
            rootProbeSpec(key: key, flutterClassName: scene.flutterOwnerType),
          ],
        );
        descriptors.add(entry.toJson());
        scenes[key] = scene.toJson();
      }
    }
  }
  final book = DocsSceneBodyMismatchBook([
    if (reviewed)
      DocsSceneBodyMismatch(
        component: 'button',
        demo: 'button/states',
        reason: 'Synthetic reviewed complete-body mismatch, not equivalence.',
        flutter: _excerpt('flutter'),
        web: _excerpt('web'),
      ),
  ]);
  final document = _source(
    'docs_core/content/components/button.md',
    _kMarkdown,
  );
  final sources = [
    document,
    if (reviewed) ...[
      book.declarations.single.flutter.source,
      book.declarations.single.web.source,
    ],
  ];
  final manifest = utf8.encode(' ${jsonEncode({'entries': descriptors})}\n');
  final mismatchInput = utf8.encode('${jsonEncode(book.toJson())}\n');
  return (
    contract: DocsSceneBodyContract(
      manifestSha256: docsSurfaceBytesSha256(manifest),
      manifestBytes: manifest.length,
      reviewedMismatchSha256: docsSurfaceBytesSha256(mismatchInput),
      reviewedMismatchBytes: mismatchInput.length,
      sourceHead: _kHead,
      sourceTree: _kTree,
      reviewedMismatches: book,
      sources: sources,
      descriptors: descriptors,
      scenesByKey: scenes,
      documentsByComponent: {'button': document},
    ),
    manifest: manifest,
    mismatchInput: mismatchInput,
    descriptors: descriptors,
    scenes: scenes,
    documents: {'button': document},
    sources: sources,
    reviewed: book,
  );
}

void _requireInputs(DocsSceneBodyContract contract, _Fixture f) {
  contract.requireInputs(
    manifest: f.manifest,
    reviewedMismatchInput: f.mismatchInput,
    actualSourceHead: _kHead,
    actualSourceTree: _kTree,
  );
}

DocsSceneBodyContract _rebuild(
  _Fixture f, {
  List<Map<String, Object?>>? descriptors,
  Map<String, Map<String, Object?>>? scenes,
  List<DocsSceneBodySource>? sources,
}) => DocsSceneBodyContract(
  manifestSha256: f.contract.manifestSha256,
  manifestBytes: f.manifest.length,
  reviewedMismatchSha256: f.contract.reviewedMismatchSha256,
  reviewedMismatchBytes: f.mismatchInput.length,
  sourceHead: _kHead,
  sourceTree: _kTree,
  reviewedMismatches: f.reviewed,
  sources: sources ?? f.sources,
  descriptors: descriptors ?? f.descriptors,
  scenesByKey: scenes ?? f.scenes,
  documentsByComponent: f.documents,
);

void main() {
  group('original metadata contract', () {
    test('parser retains six tag bodies and every original row', () {
      final f = _fixture();
      final decoded = DocsSceneBodyContract.fromJson(f.contract.toJson());
      _requireInputs(decoded, f);
      expect(decoded.rows, hasLength(60));
      expect(
        decoded.rows.map((r) => r['originalDescriptor']),
        f.descriptors,
      );
      for (final row in decoded.rows) {
        expect(row['originalScene'], f.scenes[row['key']]);
        expect(row['fields'], hasLength(17));
        final disposition = row['disposition']! as Map<String, Object?>;
        expect(disposition['status'], 'unproved');
        expect(disposition['reviewedDeclarationSha256'], isNull);
        for (final field in row['fields']! as List) {
          final v = field as Map<String, Object?>;
          expect(v['status'], 'unproved');
          expect(v.containsKey('value'), isFalse);
        }
        for (final gate in [
          'sourceAuthenticated',
          'sharedCaseAuthenticated',
          'ownerEvidenceAvailable',
          'pairEligible',
          'numericComparisonEligible',
        ]) {
          expect(row[gate], false);
        }
      }
      final card =
          decoded.rows.firstWhere((r) {
                final scene = r['originalScene']! as Map<String, Object?>;
                return scene['tag'] == 'Card';
              })['originalScene']!
              as Map<String, Object?>;
      expect(card['captureUnit'], 'whole-card');
      expect(card['nativeCardBody'], contains('**Original body**'));
      expect(card['cardBody'], isNotEmpty);
      final anatomy =
          decoded.rows.firstWhere((r) {
                final scene = r['originalScene']! as Map<String, Object?>;
                return scene['tag'] == 'Anatomy';
              })['originalScene']!
              as Map<String, Object?>;
      expect(anatomy['anatomyBody'], isNotEmpty);
      expect(anatomy['anatomyParts'], ['label@']);
    });

    test('metadata relocation preserves the original scene identity', () {
      final f = _fixture();
      final movedScenes = {
        for (final entry in f.scenes.entries)
          entry.key: {
            ...entry.value,
            'origins': ['/RELOCATED/${entry.value['tag']}[0]'],
          },
      };
      final relocated = _rebuild(f, scenes: movedScenes);
      for (var i = 0; i < f.contract.rows.length; i++) {
        final original = f.contract.rows[i];
        final moved = relocated.rows[i];
        final oldScene = original['originalScene']! as Map<String, Object?>;
        final movedScene = moved['originalScene']! as Map<String, Object?>;
        expect(
          DocsScene.fromJson(movedScene).identity,
          DocsScene.fromJson(oldScene).identity,
        );
        expect(movedScene['origins'], movedScenes[moved['key']]!['origins']);
        expect(
          moved['sceneMetadataSha256'],
          isNot(original['sceneMetadataSha256']),
        );
        expect(moved.containsKey('sceneValueSha256'), isFalse);
      }
    });

    test('explicit mismatch retains both bodies without equivalence', () {
      final f = _fixture(reviewed: true);
      final decoded = DocsSceneBodyContract.fromJson(f.contract.toJson());
      _requireInputs(decoded, f);
      final mismatches = decoded.rows.where((r) {
        final d = r['disposition']! as Map<String, Object?>;
        return d['status'] == 'fixtureMismatch';
      });
      // Preview and whole Card contain the same explicitly reviewed demo.
      expect(mismatches, hasLength(20));
      expect(decoded.rows.length - mismatches.length, 40);
      final declaration = decoded.reviewedMismatches.declarations.single;
      expect(declaration.flutter.body, contains('native original body'));
      expect(declaration.web.body, contains('original caption'));
      expect(decoded.toJson()['sharedCaseAuthenticated'], false);
      expect(decoded.toJson()['numericComparisonEligible'], false);
    });

    test('order swap is rejected against actual original raw manifest', () {
      final f = _fixture();
      _requireInputs(f.contract, f);
      final wire = _copy(f.contract.toJson());
      final rows = wire['rows']! as List;
      final first = rows[0];
      rows[0] = rows[1];
      rows[1] = first;
      final reordered = DocsSceneBodyContract.fromJson(wire);
      expect(() => _requireInputs(reordered, f), throwsFormatException);
    });

    test('missing, duplicate and unexpected rows reject', () {
      final f = _fixture();
      _requireInputs(f.contract, f);
      expect(
        () => _rebuild(f, scenes: {...f.scenes}..remove(f.scenes.keys.first)),
        throwsFormatException,
      );
      expect(
        () => _rebuild(f, descriptors: [...f.descriptors, f.descriptors.first]),
        throwsFormatException,
      );
      expect(
        () => _rebuild(
          f,
          scenes: {...f.scenes, 'foreign': f.scenes.values.first},
        ),
        throwsFormatException,
      );
    });

    for (final tag in ['Card', 'Anatomy']) {
      test('changed $tag body rejects under original descriptor', () {
        final f = _fixture();
        _requireInputs(f.contract, f);
        final scenes = {
          for (final e in f.scenes.entries) e.key: _copy(e.value),
        };
        final scene = scenes.values.firstWhere((s) => s['tag'] == tag);
        if (tag == 'Card') {
          scene['nativeCardBody'] = 'foreign caption';
        } else {
          scene['anatomyBody'] = [];
        }
        expect(() => _rebuild(f, scenes: scenes), throwsFormatException);
      });
    }

    test('all17 and exact full descriptor shape are mandatory', () {
      final f = _fixture();
      for (final mutation in ['field', 'duplicate-field', 'unknown', 'probe']) {
        final descriptors = f.descriptors.map(_copy).toList();
        final first = descriptors.first;
        final probe = (first['probes']! as List).first as Map;
        switch (mutation) {
          case 'field':
            (probe['fields']! as List).removeLast();
          case 'duplicate-field':
            final fields = probe['fields']! as List;
            fields[0] = fields[1];
          case 'unknown':
            first['validated'] = true;
          case 'probe':
            probe.remove('webSelector');
        }
        expect(
          () => _rebuild(f, descriptors: descriptors),
          throwsFormatException,
        );
      }
    });

    test('forged gates, disposition, scalar and unknown body keys reject', () {
      final f = _fixture();
      _requireInputs(f.contract, f);
      for (final mutation in ['auth', 'pair', 'disposition', 'value', 'body']) {
        final wire = _copy(f.contract.toJson());
        final row = (wire['rows']! as List).first as Map;
        switch (mutation) {
          case 'auth':
            wire['sourceAuthenticated'] = true;
          case 'pair':
            row['pairEligible'] = true;
          case 'disposition':
            (row['disposition']! as Map)['status'] = 'equivalent';
          case 'value':
            ((row['fields']! as List).first as Map)['value'] = null;
          case 'body':
            (row['originalScene']! as Map)['foreign'] = 'hidden body';
        }
        expect(
          () => DocsSceneBodyContract.fromJson(wire),
          throwsFormatException,
        );
      }
    });

    test('raw bytes and actual source epoch are independently required', () {
      final f = _fixture();
      _requireInputs(f.contract, f);
      for (final mutation in ['manifest', 'review', 'head', 'tree']) {
        expect(
          () => f.contract.requireInputs(
            manifest: mutation == 'manifest' ? [...f.manifest, 32] : f.manifest,
            reviewedMismatchInput: mutation == 'review'
                ? [...f.mismatchInput, 32]
                : f.mismatchInput,
            actualSourceHead: mutation == 'head' ? 'c' * 40 : _kHead,
            actualSourceTree: mutation == 'tree' ? 'd' * 40 : _kTree,
          ),
          throwsFormatException,
        );
      }
    });

    test('retained descriptors and bodies are deeply immutable', () {
      final f = _fixture();
      final before = _copy(f.contract.toJson());
      f.descriptors.first['key'] = 'changed caller data';
      f.scenes.values.first['origins'] = ['changed caller origin'];
      expect(f.contract.toJson(), before);
      expect(() => f.contract.rows.clear(), throwsUnsupportedError);
      expect(
        () => (f.contract.rows.first['originalScene']! as Map).clear(),
        throwsUnsupportedError,
      );
    });
  });

  group('reviewed static source input', () {
    test('literal full file and exact byte range are both checked', () {
      final e = _excerpt('flutter');
      final whole = utf8.encode(
        '// synthetic prefix\n${e.body}// synthetic suffix\n',
      );
      e.requireSourceBytes(whole);
      final changedBody = [...whole]..[e.startByte] = 88;
      final changedOutside = [...whole]..[0] = 88;
      for (final bytes in [changedBody, changedOutside, whole.sublist(1)]) {
        expect(() => e.requireSourceBytes(bytes), throwsFormatException);
      }
    });

    test('stale excerpt digest and nonportable source paths reject', () {
      final wire = _copy(_excerpt('web').toJson());
      wire['bodySha256'] = '0' * 64;
      expect(() => DocsSceneBodyExcerpt.fromJson(wire), throwsFormatException);
      for (final path in [
        '../foreign.dart',
        '/absolute.dart',
        'C:/body.dart',
      ]) {
        expect(
          () => _source(path, 'original source'),
          throwsFormatException,
        );
      }
    });

    test('duplicate or unknown declarations cannot assert equivalence', () {
      final f = _fixture(reviewed: true);
      final declaration = f.reviewed.declarations.single;
      expect(
        () => DocsSceneBodyMismatchBook([declaration, declaration]),
        throwsFormatException,
      );
      final wire = _copy(f.reviewed.toJson());
      final raw = (wire['declarations']! as List).first as Map;
      raw['equivalent'] = true;
      expect(
        () => DocsSceneBodyMismatchBook.fromJson(wire),
        throwsFormatException,
      );
      expect(
        () => _rebuild(f, sources: [f.documents['button']!]),
        throwsFormatException,
      );
    });
  });

  group('closed CLI and fresh destination', () {
    final arguments = [
      '--manifest=/SYNTHETIC/manifest.json',
      '--manifest-sha256=${'a' * 64}',
      '--mismatch-book=/SYNTHETIC/review.json',
      '--mismatch-book-sha256=${'b' * 64}',
      '--source-head=$_kHead',
      '--source-tree=$_kTree',
      '--out=/SYNTHETIC/new/contract.json',
    ];
    test('complete flags retain exact input paths and source identity', () {
      final result = parseDocsSceneBodyArguments(arguments);
      expect(result.manifest, '/SYNTHETIC/manifest.json');
      expect(result.sourceHead, _kHead);
      expect(result.sourceTree, _kTree);
      expect(result.output, '/SYNTHETIC/new/contract.json');
    });

    test('missing, repeated, unknown, filter and malformed flags reject', () {
      for (final args in [
        arguments.sublist(1),
        [...arguments, arguments.first],
        [...arguments, '--components=button'],
        [...arguments.take(6), '--unknown=PATH'],
        [...arguments.take(6), 'output.json'],
        [...arguments.take(6), '--out='],
        [arguments.first, '--manifest-sha256=foreign', ...arguments.skip(2)],
      ]) {
        expect(() => parseDocsSceneBodyArguments(args), throwsFormatException);
      }
    });

    late Directory temporary;
    late Directory source;
    late File manifest;
    late File review;
    setUp(() {
      temporary = Directory.systemTemp.createTempSync('coui-scene-body-test-');
      source = Directory(p.join(temporary.path, 'source'))..createSync();
      manifest = File(p.join(temporary.path, 'manifest.json'))
        ..writeAsStringSync('unchanged original manifest');
      review = File(p.join(temporary.path, 'review.json'))
        ..writeAsStringSync('unchanged explicit review input');
    });
    tearDown(() => temporary.deleteSync(recursive: true));

    File validate(String output) => newDocsSceneBodyOutput(
      sourceRoot: source,
      inputs: [manifest, review],
      outputPath: output,
    );

    test('fresh outside output validation creates nothing', () {
      final out = p.join(temporary.path, 'new', 'contract.json');
      final validated = validate(out);
      expect(validated.existsSync(), isFalse);
      expect(validated.parent.existsSync(), isFalse);
      expect(manifest.readAsStringSync(), 'unchanged original manifest');
      expect(review.readAsStringSync(), 'unchanged explicit review input');
    });

    test('existing files and dangling symlinks are never overwritten', () {
      final previous = File(p.join(temporary.path, 'prior.json'))
        ..writeAsStringSync('prior evidence');
      final broken = Link(p.join(temporary.path, 'broken'))
        ..createSync(p.join(temporary.path, 'absent'));
      for (final out in [
        manifest.path,
        review.path,
        previous.path,
        broken.path,
      ]) {
        expect(() => validate(out), throwsA(isA<FileSystemException>()));
      }
      expect(previous.readAsStringSync(), 'prior evidence');
      expect(broken.targetSync(), p.join(temporary.path, 'absent'));
    });

    test('normalized missing segments and aliases cannot enter source', () {
      final alias = Link(p.join(temporary.path, 'source-alias'))
        ..createSync(source.path);
      for (final out in [
        '${temporary.path}/missing/../source/new.json',
        p.join(alias.path, 'new.json'),
      ]) {
        expect(() => validate(out), throwsA(isA<FileSystemException>()));
      }
      expect(source.listSync(), isEmpty);
    });

    test('ordinary outside directory aliases resolve', () {
      final outside = Directory(p.join(temporary.path, 'outside'))
        ..createSync();
      final alias = Link(p.join(temporary.path, 'outside-alias'))
        ..createSync(outside.path);
      final out = validate(p.join(alias.path, 'new', 'contract.json'));
      expect(
        out.path,
        p.join(outside.resolveSymbolicLinksSync(), 'new', 'contract.json'),
      );
      expect(out.existsSync(), isFalse);
    });
  });
}

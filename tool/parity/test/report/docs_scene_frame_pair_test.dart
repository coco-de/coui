// Synthetic declarations/PNGs only; no renderer, capture or browser credit.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:coui_web/coui_web.dart' show CoreSurfaceStyleId;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

import '../../src/baseline/parity_platform.dart';
import '../../src/diff/comparator.dart';
import '../../src/model/box_observation_source_spec.dart';
import '../../src/model/docs_surface_capture_request.dart'
    show docsSurfaceBytesSha256;
import '../../src/model/matrix_entry.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/parity_tier.dart';
import '../../src/model/probe_spec.dart';
import '../../src/model/property_field.dart';
import '../../src/report/docs_scene_frame_pair.dart';
import '../../src/report/entry_loader.dart';

const List<String> _tags = [
  'Preview',
  'Anatomy',
  'VariantRow',
  'Playground',
  'SizeSpec',
  'Card',
];
const List<BoxObservationSourceSpec> _units = [
  BoxObservationSourceSpec.docsStage,
  BoxObservationSourceSpec.docsStage,
  BoxObservationSourceSpec.docsStage,
  BoxObservationSourceSpec.docsPlayground,
  BoxObservationSourceSpec.docsSizePreview,
  BoxObservationSourceSpec.wholeDocCard,
];

final class _Fixture {
  _Fixture() {
    scenes = [
      for (final tag in _tags)
        DocsScene(
          tag: tag,
          attributes: {'component': 'button'},
          selections: [
            PreviewSelection.attributes({'component': 'button'}),
          ],
          origins: ['synthetic/button.md:$tag'],
          nativeCardAttributes: tag == 'Card' ? {'component': 'button'} : null,
          nativeCardBody: tag == 'Card' ? 'Original synthetic card body' : null,
        ),
    ];
    entries = [
      for (final (index, scene) in scenes.indexed)
        _entry(scene.reference, source: _units[index]),
    ];
    originalEntries = [_entry('catalog-only'), ...entries];
  }

  late final List<DocsScene> scenes;
  late final List<MatrixEntry> entries;
  late final List<MatrixEntry> originalEntries;

  DocsSceneFramePairPlan plan({List<MatrixEntry>? cases}) => .new(
    originalEntries: originalEntries,
    cases: cases ?? entries,
    scenesByVariant: {for (final scene in scenes) scene.reference: scene},
  );
}

MatrixEntry _entry(
  String variant, {
  BoxObservationSourceSpec source = BoxObservationSourceSpec.docsStage,
  ParityTheme theme = ParityTheme.light,
}) => MatrixEntry(
  component: 'button',
  variant: variant,
  theme: theme,
  surfaceStyle: CoreSurfaceStyleId.defaultStyle,
  tier: ParityTier.t2,
  probes: [
    rootProbeSpec(
      key: 'button-$variant-${theme.name}-defaultStyle',
      flutterClassName: 'Button',
      boxObservationSource: source,
    ),
  ],
);

Uint8List _png({int size = 2, int red = 0}) {
  final image = img.Image(width: size, height: size, numChannels: 4);
  for (final pixel in image) {
    pixel
      ..r = red
      ..g = 10
      ..b = 20
      ..a = 255;
  }
  return Uint8List.fromList(img.encodePng(image));
}

File _export(
  DocsSceneFramePairPlan plan,
  DocsSceneFramePairCase originalCase,
  Directory directory,
  ParityPlatform platform,
  Uint8List png,
) => plan.exportOriginalPng(
  originalCase: originalCase,
  platform: platform,
  entryKey: originalCase.originalEntry.key,
  probeRole: originalCase.probeRole,
  actualSceneTag: originalCase.sceneTag,
  actualLogicalUnitId: originalCase.logicalUnitId,
  pngBytes: png,
  capturedDir: directory,
);

void _exportAll(DocsSceneFramePairPlan plan, Directory directory) {
  for (final originalCase in plan.cases) {
    for (final platform in ParityPlatform.values) {
      _export(plan, originalCase, directory, platform, _png());
    }
  }
  _writeProducerIndices(plan, directory);
}

// These final indices are synthetic run data, not producer/source authority.
const Map<String, bool> _unproved = {
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
};

File _index(Directory directory, ParityPlatform platform) =>
    File('${directory.path}/${platform.wireName}-producer/index.json');

List<ComparisonResult> _compare(
  DocsSceneFramePairPlan plan,
  Directory directory,
) => plan.compareExportedPixels(
  capturedDir: directory,
  flutterProducerIndex: _index(directory, .flutter),
  webProducerIndex: _index(directory, .web),
);

void _writeProducerIndices(
  DocsSceneFramePairPlan plan,
  Directory directory,
) {
  for (final platform in ParityPlatform.values) {
    final native = platform == ParityPlatform.flutter;
    final rows = <Map<String, Object?>>[];
    for (final originalCase in plan.cases) {
      final file = File(
        '${directory.path}/${originalCase.originalEntry.key}'
        '.${platform.wireName}.png',
      );
      final bytes = file.readAsBytesSync();
      rows.add({
        'entryKey': originalCase.originalEntry.key,
        'probeRole': originalCase.probeRole,
        'sceneTag': originalCase.sceneTag,
        'logicalUnitId': originalCase.logicalUnitId,
        'failure': null,
        'cleanupErrors': <Object?>[],
        if (native) ...{
          'completed': true,
          'frameClosed': true,
          'postExportCurrentObserved': true,
          'png': file.path,
          'pngBytes': bytes.length,
          'pngSHA256': docsSurfaceBytesSha256(bytes),
          'facts': {
            'sceneTag': originalCase.sceneTag,
            'logicalUnitId': originalCase.logicalUnitId,
          },
          'history': {
            'attempted': true,
            'completed': true,
            'retired': true,
            'failure': null,
          },
        } else ...{
          'status': 'exported',
          'exportedPNG': file.path,
          'bytes': bytes.length,
          'sha256': docsSurfaceBytesSha256(bytes),
        },
        ..._unproved,
      });
    }
    final file = _index(directory, platform);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      jsonEncode({
        'sourceHead': 'a' * 40,
        'sourceTree': 'b' * 40,
        'manifestSHA256': 'c' * 64,
        'manifestEntries': plan.originalEntries.length,
        'predeclaredCases': [
          for (final originalCase in plan.cases)
            {
              'descriptor': originalCase.originalEntry.toJson(),
              'scene': originalCase.originalScene.toJson(),
              'probeRole': originalCase.probeRole,
              'logicalUnitId': originalCase.logicalUnitId,
            },
        ],
        'entryKeysAndProbeRolesAreCorrelationOnly': true,
        'failure': null,
        'cleanupErrors': <Object?>[],
        if (native) ...{
          'completedLocalPngs': 6,
          'captures': rows,
        } else ...{
          'exportedWebPngCount': 6,
          'records': rows,
        },
        ..._unproved,
      }),
      flush: true,
    );
  }
}

void main() {
  late Directory directory;
  setUp(() {
    directory = Directory.systemTemp.createTempSync('docs-scene-pair-');
  });
  tearDown(() {
    directory.deleteSync(recursive: true);
  });

  test('retains six original cases and the unchanged full manifest order', () {
    final fixture = _Fixture();
    final before = jsonEncode(
      fixture.originalEntries.map((e) => e.toJson()).toList(),
    );
    final plan = fixture.plan();
    expect(plan.cases.map((c) => c.sceneTag), _tags);
    expect(plan.originalEntries, orderedEquals(fixture.originalEntries));
    for (final (index, originalCase) in plan.cases.indexed) {
      expect(originalCase.originalEntry, same(fixture.entries[index]));
      expect(originalCase.originalScene, same(fixture.scenes[index]));
      expect(originalCase.probeRole, 'root');
      expect(originalCase.logicalUnitId, _units[index].logicalUnitId);
      expect(
        originalCase.originalEntry.probes.single.fields,
        PropertyField.all,
      );
    }
    expect(
      jsonEncode(fixture.originalEntries.map((e) => e.toJson()).toList()),
      before,
    );
    expect(() => plan.cases.clear(), throwsUnsupportedError);
    expect(plan.originalEntries.clear, throwsUnsupportedError);
  });

  test('missing case and changed tag order cannot become a passing subset', () {
    final fixture = _Fixture();
    expect(
      () => fixture.plan(cases: fixture.entries.take(5).toList()),
      throwsArgumentError,
    );
    expect(
      () => fixture.plan(
        cases: [
          fixture.entries[1],
          fixture.entries[0],
          ...fixture.entries.skip(2),
        ],
      ),
      throwsArgumentError,
    );
  });

  test('rejects reconstructed entries and duplicate original keys', () {
    final fixture = _Fixture();
    final foreign = MatrixEntry.fromJson(fixture.entries.first.toJson());
    expect(
      () => fixture.plan(cases: [foreign, ...fixture.entries.skip(1)]),
      throwsArgumentError,
    );
    fixture.originalEntries.add(fixture.entries.first);
    expect(fixture.plan, throwsArgumentError);
  });

  test('scene mismatch and a foreign logical unit are rejected', () {
    final fixture = _Fixture();
    expect(
      () => DocsSceneFramePairPlan(
        originalEntries: fixture.originalEntries,
        cases: fixture.entries,
        scenesByVariant: {
          for (final entry in fixture.entries)
            entry.variant: fixture.scenes.last,
        },
      ),
      throwsArgumentError,
    );
    final changed = _entry(
      fixture.scenes.first.reference,
      source: BoxObservationSourceSpec.docsPlayground,
    );
    fixture.entries[0] = changed;
    fixture.originalEntries[1] = changed;
    expect(fixture.plan, throwsArgumentError);
  });

  test('dark context and incomplete field declarations are not relabeled', () {
    final fixture = _Fixture();
    final dark = _entry(
      fixture.scenes.first.reference,
      theme: ParityTheme.dark,
    );
    fixture.entries[0] = dark;
    fixture.originalEntries[1] = dark;
    expect(fixture.plan, throwsArgumentError);
    final partial = _entry(fixture.scenes.first.reference);
    final root = partial.probes.single;
    partial.probes[0] = ProbeSpec(
      role: root.role,
      webSelector: root.webSelector,
      flutterFinder: root.flutterFinder,
      fields: const {PropertyField.widthPx},
      nativeBoxSource: root.nativeBoxSource,
      boxObservationSource: root.boxObservationSource,
    );
    fixture.entries[0] = partial;
    fixture.originalEntries[1] = partial;
    expect(fixture.plan, throwsArgumentError);
  });

  test('retained scene and probe mutation refuse export and comparison', () {
    final fixture = _Fixture();
    final plan = fixture.plan();
    fixture.scenes.first.attributes['label'] = 'changed';
    expect(
      () => _export(plan, plan.cases.first, directory, .flutter, _png()),
      throwsStateError,
    );
    expect(
      () => _compare(plan, directory),
      throwsStateError,
    );
    fixture.scenes.first.attributes.remove('label');
    fixture.entries.first.probes.clear();
    expect(
      () => _export(plan, plan.cases.first, directory, .flutter, _png()),
      throwsStateError,
    );
    expect(directory.listSync(), isEmpty);
  });

  test('foreign plan case and wrong capture correlations write nothing', () {
    final fixture = _Fixture();
    final plan = fixture.plan();
    final foreign = fixture.plan().cases.first;
    expect(
      () => _export(plan, foreign, directory, .flutter, _png()),
      throwsArgumentError,
    );
    final originalCase = plan.cases.first;
    for (final changed in ['key', 'role', 'tag', 'unit']) {
      expect(
        () => plan.exportOriginalPng(
          originalCase: originalCase,
          platform: .web,
          entryKey: changed == 'key'
              ? 'foreign'
              : originalCase.originalEntry.key,
          probeRole: changed == 'role' ? 'stage' : 'root',
          actualSceneTag: changed == 'tag' ? 'Card' : originalCase.sceneTag,
          actualLogicalUnitId: changed == 'unit'
              ? 'foreign'
              : originalCase.logicalUnitId,
          pngBytes: _png(),
          capturedDir: directory,
        ),
        throwsArgumentError,
      );
    }
    expect(directory.listSync(), isEmpty);
  });

  test('exports original bytes under the established root artifact name', () {
    final plan = _Fixture().plan();
    final originalCase = plan.cases.first;
    final bytes = _png();
    final before = Uint8List.fromList(bytes);
    final file = _export(plan, originalCase, directory, .flutter, bytes);
    expect(
      file.uri.pathSegments.last,
      '${originalCase.originalEntry.key}.flutter.png',
    );
    bytes.fillRange(0, bytes.length, 0);
    expect(file.readAsBytesSync(), orderedEquals(before));
    expect(
      () => _export(plan, originalCase, directory, .flutter, _png()),
      throwsA(isA<FileSystemException>()),
    );
    expect(file.readAsBytesSync(), orderedEquals(before));
  });

  test('empty original capture does not create a placeholder PNG', () {
    final plan = _Fixture().plan();
    expect(
      () => _export(plan, plan.cases.first, directory, .web, Uint8List(0)),
      throwsFormatException,
    );
    expect(directory.listSync(), isEmpty);
  });

  test('all six results use the original comparator without properties', () {
    final plan = _Fixture().plan();
    _exportAll(plan, directory);
    final results = _compare(plan, directory);
    expect(
      results.map((r) => r.key),
      plan.cases.map((c) => c.originalEntry.key),
    );
    for (final result in results) {
      final direct = compareEntry(
        key: result.key,
        probeRole: 'root',
        signal: .pixel,
        flutterPng: _png(),
        webPng: _png(),
        pixelModes: const {.parity},
      );
      expect(
        result.crossPlatformParity!.describe(),
        direct.crossPlatformParity!.describe(),
      );
      expect(result.passed, direct.passed);
      expect(result.propertyDiff, isNull);
      expect(result.flutterRegression, isNull);
      expect(result.webRegression, isNull);
    }
  });

  test('DPR-size mismatch is preserved rather than resized or skipped', () {
    final plan = _Fixture().plan();
    for (final originalCase in plan.cases) {
      _export(plan, originalCase, directory, .flutter, _png());
      _export(plan, originalCase, directory, .web, _png(size: 4));
    }
    _writeProducerIndices(plan, directory);
    final results = _compare(plan, directory);
    expect(results, hasLength(6));
    for (final result in results) {
      expect(result.crossPlatformParity!.dimensionMismatch, '2x2 vs 4x4');
      expect(result.passed, isFalse);
    }
  });

  test('one missing platform fails the batch and preserves existing files', () {
    final plan = _Fixture().plan();
    _exportAll(plan, directory);
    File(
      '${directory.path}/${plan.cases.last.originalEntry.key}.web.png',
    ).deleteSync();
    expect(
      () => _compare(plan, directory),
      throwsA(isA<InfraFailure>()),
    );
    expect(directory.listSync().whereType<File>(), hasLength(11));
  });

  test('twelve PNGs cannot bypass failed or incomplete Native final index', () {
    final plan = _Fixture().plan();
    _exportAll(plan, directory);
    final index = _index(directory, .flutter);
    final original = index.readAsStringSync();
    for (final changes in <Map<String, Object?>>[
      {'failure': 'post-export currentness failed'},
      {'completedLocalPngs': 5},
      {
        'cleanupErrors': ['actual close failed'],
      },
    ]) {
      final bad = (jsonDecode(original) as Map).cast<String, Object?>();
      index.writeAsStringSync(jsonEncode({...bad, ...changes}), flush: true);
      expect(() => _compare(plan, directory), throwsA(isA<InfraFailure>()));
      expect(directory.listSync().whereType<File>(), hasLength(12));
    }
  });

  test('twelve PNGs plus only a pending index are not a complete pair', () {
    final plan = _Fixture().plan();
    _exportAll(plan, directory);
    final index = _index(directory, .flutter);
    index.renameSync('${index.path}.pending');
    expect(() => _compare(plan, directory), throwsA(isA<InfraFailure>()));
    expect(directory.listSync().whereType<File>(), hasLength(12));
    expect(File('${index.path}.pending').existsSync(), isTrue);
  });

  test('late Web failure keeps all PNGs but cannot enter pixel comparison', () {
    final plan = _Fixture().plan();
    _exportAll(plan, directory);
    final index = _index(directory, .web);
    final bad = (jsonDecode(index.readAsStringSync()) as Map)
        .cast<String, Object?>();
    final rows = (bad['records']! as List).cast<Map<String, Object?>>();
    rows.last['status'] = 'failed';
    rows.last['failure'] = 'Late original PNG export.';
    bad['failure'] = 'Late original PNG export.';
    bad['exportedWebPngCount'] = 5;
    index.writeAsStringSync(jsonEncode(bad), flush: true);
    expect(() => _compare(plan, directory), throwsA(isA<InfraFailure>()));
    expect(directory.listSync().whereType<File>(), hasLength(12));
    expect(index.readAsStringSync(), contains('Late original PNG export.'));
  });

  test('unclosed, foreign or mismatched rows cannot accept copies', () {
    final plan = _Fixture().plan();
    _exportAll(plan, directory);
    final index = _index(directory, .flutter);
    final original = index.readAsStringSync();
    for (final changes in <Map<String, Object?>>[
      {'frameClosed': false},
      {'postExportCurrentObserved': false},
      {
        'cleanupErrors': ['close failed'],
      },
      {'entryKey': 'foreign'},
      {'logicalUnitId': 'foreign'},
      {'png': '${directory.path}/foreign.png'},
      {'pngSHA256': '0' * 64},
    ]) {
      final bad = (jsonDecode(original) as Map).cast<String, Object?>();
      final rows = (bad['captures']! as List).cast<Map<String, Object?>>();
      rows[0] = {...rows.first, ...changes};
      index.writeAsStringSync(jsonEncode(bad), flush: true);
      expect(() => _compare(plan, directory), throwsA(isA<InfraFailure>()));
      expect(directory.listSync().whereType<File>(), hasLength(12));
    }
  });

  test('a PNG replaced after successful indices is not compared', () {
    final plan = _Fixture().plan();
    _exportAll(plan, directory);
    File(
      '${directory.path}/${plan.cases.first.originalEntry.key}.web.png',
    ).writeAsBytesSync(_png(red: 255), flush: true);
    expect(() => _compare(plan, directory), throwsA(isA<InfraFailure>()));
    expect(directory.listSync().whereType<File>(), hasLength(12));
  });
}

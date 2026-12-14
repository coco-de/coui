// Synthetic manifest/result controls; no Ego, renderer or capture execution.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:coui_web/coui_web.dart' show CoreSurfaceStyleId, ThemeConfig;
import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

import '../../capture_docs_scene_frames_web.dart' as driver;
import '../../src/model/box_observation_source_spec.dart';
import '../../src/model/docs_scene_frame_context.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/parity_tier.dart';
import '../../src/model/probe_spec.dart';
import '../../src/report/docs_scene_frame_pair.dart';
import '../../src/web/offline_tailwind_harness.dart';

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

List<DocsScene> _scenes() => [
  for (final tag in _tags)
    DocsScene(
      tag: tag,
      attributes: switch (tag) {
        'Anatomy' => {'demo': 'button/anatomy'},
        'VariantRow' => {'component': 'button', 'name': 'primary'},
        'Card' => {'component': 'button', 'title': 'rectangle'},
        _ => {'component': 'button'},
      },
      selections: [
        PreviewSelection.attributes({'component': 'button'}),
      ],
      origins: ['synthetic/button.md:$tag'],
      nativeCardAttributes: tag == 'Card'
          ? {'component': 'button', 'title': 'rectangle'}
          : null,
      nativeCardBody: tag == 'Card' ? 'Original synthetic card body' : null,
    ),
];

Map<String, Object?> _manifest(List<DocsScene> scenes) {
  final otherStyle = CoreSurfaceStyleId.values.firstWhere(
    (style) => style != CoreSurfaceStyleId.defaultStyle,
  );
  return {
    'entries': [
      for (var index = 0; index < 20370; index++)
        MatrixEntry(
          component: 'button',
          variant: index < 6 ? scenes[index].reference : 'synthetic-$index',
          theme: ParityTheme.light,
          surfaceStyle: index < 4074 ? .defaultStyle : otherStyle,
          tier: ParityTier.t2,
          probes: [
            rootProbeSpec(
              key:
                  'button-'
                  '${index < 6 ? scenes[index].reference : 'synthetic-$index'}'
                  '-light-${index < 4074 ? 'defaultStyle' : otherStyle.name}',
              flutterClassName: 'Button',
              boxObservationSource: index < 6
                  ? _units[index]
                  : BoxObservationSourceSpec.docsStage,
            ),
          ],
        ).toJson(),
    ],
  };
}

Map<String, Object?> _raw(
  DocsSceneFramePairCase originalCase,
  Uint8List png,
) => {
  'captureComplete': true,
  'entryKey': originalCase.originalEntry.key,
  'sceneTag': originalCase.sceneTag,
  'logicalUnitId': originalCase.logicalUnitId,
  'componentFieldsRead': false,
  'paddingQuantityRead': false,
  'metricsOrCSSMutation': false,
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
  'cleanupErrors': <Object?>[],
  'originalPNG': {
    'path': '/synthetic/frame.png',
    'bytes': png.length,
    'sha256': sha256.convert(png).toString(),
  },
};

void main() {
  late List<DocsScene> scenes;
  late Map<String, Object?> manifest;
  late DocsSceneFramePairPlan plan;
  setUpAll(() {
    scenes = _scenes();
    manifest = _manifest(scenes);
    plan = prepareDocsSceneFramePairPlan(
      manifest: manifest,
      buttonScenes: scenes,
    );
  });

  test('six profile is closed and is not a VariantRow receipt alias', () {
    const profile = DocsSceneFrameContextProfile.originalNormalSixSceneV1;
    expect(
      DocsSceneFrameContextProfile.fromName(
        DocsSceneFrameContextProfile.name,
      ),
      same(profile),
    );
    for (final name in ['original-normal-variant-row-v1', 'unknown']) {
      expect(
        () => DocsSceneFrameContextProfile.fromName(name),
        throwsFormatException,
      );
    }
    expect(profile.toJson()['rasterPixelsPerLogicalPixel'], 1);
  });

  test('context HTML only adds the declared language and direction', () {
    String html(DocsSceneFrameContextProfile? profile) =>
        buildOfflineTailwindHarnessHtml(
          bodyHtml: '<main>Original untouched normal body</main>',
          themeConfig: ThemeConfig.defaults(),
          vendoredTailwindScript: '',
          sceneFrameContext: profile,
        );
    final original = html(null);
    final declared = html(
      DocsSceneFrameContextProfile.originalNormalSixSceneV1,
    );
    expect(original, isNot(contains('lang="en-US"')));
    expect(declared.replaceFirst(' lang="en-US" dir="ltr"', ''), original);
  });

  test('context record cannot bypass restoration or the natural gate', () {
    const profile = DocsSceneFrameContextProfile.originalNormalSixSceneV1;
    final originalCase = plan.cases.first;
    final png = Uint8List.fromList(
      img.encodePng(img.Image(width: 1, height: 1)),
    );
    final raw = _raw(originalCase, png);
    final incoming = <String, Object?>{
      'width': 1476,
      'height': 1031,
      'outerWidth': 1728,
      'outerHeight': 1084,
      'dpr': 2,
      'offline': false,
      'mobile': false,
      'touchPoints': 0,
      'screen': {'height': 1117},
      'visual': {'scale': 1},
    };
    raw['before'] = {
      'viewport': {'width': 800, 'height': 1200, 'dpr': 1},
    };
    final context = <String, Object?>{
      'profile': profile.toJson(),
      'profileConsumed': true,
      'incomingEnvironment': incoming,
      'afterRestorationEnvironment': Map<String, Object?>.from(incoming),
      'afterSetupEnvironment': {'width': 800, 'height': 1200, 'dpr': 1},
      'frameHost': {'documentLanguage': 'en-US', 'direction': 'ltr'},
      'incomingObservableEnvironmentRestored': true,
      'hiddenOverrideIdentityProved': false,
      'imageOrCSSSubstitutionNeverApplied': true,
    };
    raw['metricsOrCSSMutation'] = true;
    raw['declaredContext'] = context;
    void require(DocsSceneFrameContextProfile? selected) =>
        driver.requireDocsSceneWebExport(
          originalCase: originalCase,
          raw: raw,
          originalPngPath: '/synthetic/frame.png',
          pngBytes: png,
          contextProfile: selected,
        );
    expect(() => require(profile), returnsNormally);
    expect(() => require(null), throwsStateError);
    for (final key in [
      'profileConsumed',
      'incomingObservableEnvironmentRestored',
      'imageOrCSSSubstitutionNeverApplied',
    ]) {
      context[key] = false;
      expect(() => require(profile), throwsStateError);
      context[key] = true;
    }
    context['afterRestorationEnvironment'] = {...incoming, 'dpr': 3};
    expect(() => require(profile), throwsStateError);
    context['afterRestorationEnvironment'] = {...incoming, 'outerHeight': 1085};
    expect(() => require(profile), throwsStateError);
    context['afterRestorationEnvironment'] = incoming;
    context['hiddenOverrideIdentityProved'] = true;
    expect(() => require(profile), throwsStateError);
  });

  test('selects exact six original branches without reducing the manifest', () {
    expect(plan.originalEntries, hasLength(20370));
    expect(plan.cases.map((c) => c.sceneTag), _tags);
    for (final (index, originalCase) in plan.cases.indexed) {
      expect(originalCase.originalScene, same(scenes[index]));
      expect(originalCase.originalEntry, same(plan.originalEntries[index]));
      expect(originalCase.originalEntry.theme, ParityTheme.light);
      expect(
        originalCase.originalEntry.surfaceStyle,
        CoreSurfaceStyleId.defaultStyle,
      );
      expect(originalCase.originalEntry.variant, scenes[index].reference);
    }
    expect(
      plan.cases.last.originalScene.nativeCardBody,
      'Original synthetic card body',
    );
  });

  test('missing or ambiguous original branches cannot become a subset', () {
    expect(
      () => prepareDocsSceneFramePairPlan(
        manifest: manifest,
        buttonScenes: scenes.take(5).toList(),
      ),
      throwsStateError,
    );
    expect(
      () => prepareDocsSceneFramePairPlan(
        manifest: manifest,
        buttonScenes: [...scenes, scenes.first],
      ),
      throwsStateError,
    );
  });

  test('full count and field order are required before capture', () {
    final rows = manifest['entries']! as List;
    expect(
      () => prepareDocsSceneFramePairPlan(
        manifest: {'entries': rows.take(20369).toList()},
        buttonScenes: scenes,
      ),
      throwsFormatException,
    );
    final first = rows.first as Map<String, Object?>;
    final probe = (first['probes']! as List).first as Map<String, Object?>;
    final fields = probe['fields'];
    try {
      probe['fields'] = (fields! as List).reversed.toList();
      expect(
        () => prepareDocsSceneFramePairPlan(
          manifest: manifest,
          buttonScenes: scenes,
        ),
        throwsFormatException,
      );
    } finally {
      probe['fields'] = fields;
    }
  });

  test('original normal body changes cannot borrow a prior descriptor', () {
    final changed = DocsScene.fromJson({
      ...scenes.last.toJson(),
      'nativeCardBody': 'Changed original body',
    });
    expect(
      () => prepareDocsSceneFramePairPlan(
        manifest: manifest,
        buttonScenes: [...scenes.take(5), changed],
      ),
      throwsStateError,
    );
  });

  test('checks retained PNG bytes and exact result correlation', () {
    final originalCase = plan.cases.first;
    final png = Uint8List.fromList(
      img.encodePng(
        img.Image(width: 2, height: 2, numChannels: 4),
      ),
    );
    final raw = _raw(originalCase, png);
    driver.requireDocsSceneWebExport(
      originalCase: originalCase,
      raw: raw,
      originalPngPath: '/synthetic/frame.png',
      pngBytes: png,
    );
    for (final changes in <Map<String, Object?>>[
      {'entryKey': 'foreign'},
      {'sceneTag': 'Card'},
      {'logicalUnitId': 'foreign'},
      {'pairEligible': true},
      {
        'cleanupErrors': ['release failed'],
      },
      {'captureComplete': false, 'failure': 'fixtureMismatch: original bodies'},
      {
        'originalPNG': {...(raw['originalPNG']! as Map), 'sha256': '0' * 64},
      },
    ]) {
      final failed = {...raw, ...changes};
      final before = jsonEncode(failed);
      expect(
        () => driver.requireDocsSceneWebExport(
          originalCase: originalCase,
          raw: failed,
          originalPngPath: '/synthetic/frame.png',
          pngBytes: png,
        ),
        throwsStateError,
      );
      expect(jsonEncode(failed), before);
    }
    png[0] = 0;
    expect(
      () => driver.requireDocsSceneWebExport(
        originalCase: originalCase,
        raw: raw,
        originalPngPath: '/synthetic/frame.png',
        pngBytes: png,
      ),
      throwsStateError,
    );
  });

  test('incomplete flags fail before source or IO', () async {
    await expectLater(driver.main(const []), throwsArgumentError);
    await expectLater(
      driver.main(const [
        '--manifest=unused',
        '--source-head=unused',
        '--source-tree=unused',
        '--out=unused',
        '--space=1',
        '--page=p1',
        '--ego-helper=unused',
        '--ego-helper-sha256=unused',
      ]),
      throwsArgumentError,
    );
  });

  test('Web final index follows a complete flushed pending write', () {
    final out = Directory.systemTemp.createTempSync('docs-web-index-');
    try {
      final index = File('${out.path}/index.json');
      final metadata = <String, Object?>{'failure': null, 'records': []};
      driver.publishDocsSceneWebIndex(index: index, metadata: metadata);
      expect(jsonDecode(index.readAsStringSync()), metadata);
      expect(File('${index.path}.pending').existsSync(), isFalse);
      expect(
        () => driver.publishDocsSceneWebIndex(
          index: index,
          metadata: {'failure': 'replacement'},
        ),
        throwsStateError,
      );
      expect(jsonDecode(index.readAsStringSync()), metadata);
    } finally {
      out.deleteSync(recursive: true);
    }
  });

  test('actual pending-write IO failure leaves no final Web index', () {
    final out = Directory.systemTemp.createTempSync('docs-web-index-io-');
    try {
      final index = File('${out.path}/index.json');
      Directory('${index.path}.pending').createSync();
      expect(
        () => driver.publishDocsSceneWebIndex(
          index: index,
          metadata: {'failure': null, 'records': []},
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(index.existsSync(), isFalse);
      expect(Directory('${index.path}.pending').existsSync(), isTrue);
    } finally {
      out.deleteSync(recursive: true);
    }
  });
}

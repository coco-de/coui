import 'dart:convert';

import 'package:coui_web/coui_web.dart' show CoreSurfaceStyleId;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:test/test.dart';

import '../../src/model/docs_measurement_frame.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/parity_tier.dart';
import '../../src/model/probe_spec.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_capture_surface.dart';

// Entirely synthetic model inputs.
// No mounted factory, capture, or source proof.
DocsMeasurementSource source(String symbol, {String digest = 'a'}) =>
    DocsMeasurementSource(
      repoPath: 'tool/synthetic/$symbol.dart',
      sha256: digest * 64,
      symbol: symbol,
    );
DocsMeasurementFrameRecipe recipe({String localeDigest = 'a'}) =>
    DocsMeasurementFrameRecipe.closedV1(
      widthContractSource: source('kCaptureAvailableWidthPx'),
      framePolicySource: source('authoredMeasurementFrameV1'),
      backdropTokenSource: source('CoreColorRole_surfaceContainer'),
      platformInputs: {
        for (final platform in ['flutter', 'web'])
          platform: DocsMeasurementPlatformInputs(
            selectionFactory: source('${platform}OriginalSelectionFactory'),
            themeOrigin: source('${platform}OrdinaryTheme'),
            localeOrigin: source(
              '${platform}OrdinaryLocale',
              digest: localeDigest,
            ),
            surfaceStyleOrigin: source('${platform}SurfaceStyle'),
            backdropResolver: source('${platform}SurfaceContainerResolver'),
          ),
      },
    );

typedef Cohort = ({
  DocsSurfaceCaptureBook book,
  List<MatrixEntry> entries,
  Map<String, DocsScene> scenes,
});
Cohort cohort() {
  final scenes = [
    DocsScene(
      tag: 'Playground',
      attributes: {'component': 'button'},
      selections: [
        PreviewSelection.properties('button', {
          'size': 'lg',
          'leading': 'plus',
        }, 'original label'),
      ],
      origins: ['synthetic-button:Playground'],
    ),
    for (var i = 1; i < 28; i++)
      DocsScene(
        tag: 'Preview',
        attributes: {'demo': 'synthetic-demo/$i'},
        selections: [
          PreviewSelection.attributes({'demo': 'synthetic-demo/$i'}),
        ],
        origins: ['synthetic-button:Preview[$i]'],
      ),
  ];
  final entries = <MatrixEntry>[];
  final requests = <DocsSurfaceCaptureRequest>[];
  for (final scene in scenes) {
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
        entries.add(entry);
        requests.add(
          DocsSurfaceCaptureRequest(
            captureId: 'SYNTHETIC-frame-model',
            descriptor: entry.toJson(),
            identity: DocsSurfaceIdentity(
              quantityId: DocsCaptureSurface.quantity,
              recipeVersion: 1,
              sceneValueSha256: docsSurfaceBytesSha256(
                utf8.encode(scene.identity),
              ),
              descriptorSha256: docsSurfaceJsonSha256(entry.toJson()),
              sourceHead: 'a' * 40,
              sourceTree: 'b' * 40,
              sharedCaseId: null,
              sharedCaseSha256: null,
            ),
            context: DocsSurfaceContext(
              themeMode: theme.name,
              style: style.name,
              interactionCase: 'synthetic-original-initial-props',
              semanticCheckpoint: 'synthetic-not-mounted',
              settlingPolicy: 'platform-original-unpaired',
              constraintPolicyId: 'platform-original-unpaired',
              constraintParameters: {},
            ),
            dependencies: {
              for (final f in PropertyField.values)
                f: switch (f) {
                  PropertyField.borderColor => {PropertyField.borderWidthPx},
                  PropertyField.outlineOffsetPx => {
                    PropertyField.outlineWidthPx,
                  },
                  _ => <PropertyField>{},
                },
            },
          ),
        );
      }
    }
  }
  return (
    book: DocsSurfaceCaptureBook(
      manifestSha256: 'e' * 64,
      captureId: 'SYNTHETIC-frame-model',
      requests: requests,
    ),
    entries: entries,
    scenes: {for (final scene in scenes) scene.reference: scene},
  );
}

DocsMeasurementFrameBook frameBook(
  Cohort c, {
  DocsMeasurementFrameRecipe? policy,
}) => DocsMeasurementFrameBook(
  originalBook: c.book,
  originalEntries: c.entries,
  actualManifestSha256: 'e' * 64,
  scenesByVariant: c.scenes,
  recipe: policy ?? recipe(),
);
Map<String, Object?> copy(Object? value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, Object?>();
DocsMeasurementFrameRow read(
  DocsMeasurementFrameCase c, {
  Map<String, Object?>? policyReadback,
  Map<String, Object?>? frameFacts,
}) => c.read(
  platform: 'web',
  policyReadback: policyReadback ?? c.recipe.policy,
  frameFacts:
      frameFacts ??
      {
        'size': {'width': 800.0, 'height': 200.0},
        'resolvedBackdrop': {'r': 244, 'g': 245, 'b': 246, 'a': 1.0},
      },
  seatFacts: {'retainedOriginalChild': true},
  factoryReturnFacts: {'factoryCalls': 1, 'mountedReturnRetained': true},
  checkpoint: {'scope': 'synthetic-local-read-only', 'clock': 1.25},
);
Map<String, Object?> png() => {
  'relativePath': 'frames/SYNTHETIC.web.frame.png',
  'sha256': 'f' * 64,
  'bytes': 500,
  'pixelWidth': 800,
  'pixelHeight': 200,
};

void main() {
  test('portable source and PNG paths reject a single Windows backslash', () {
    for (final path in [
      r'tool\foreign.dart',
      r'..\foreign.dart',
      '/absolute.dart',
      '../foreign.dart',
      'tool//foreign.dart',
    ]) {
      expect(
        () => DocsMeasurementSource(
          repoPath: path,
          sha256: 'a' * 64,
          symbol: 'fixture',
        ),
        throwsFormatException,
      );
    }
    final fc = frameBook(cohort()).cases.first;
    for (final path in [r'frames\foreign.png', r'..\foreign.png']) {
      expect(
        () => read(fc).withPngOutcome(
          status: DocsMeasurementFramePngStatus.written,
          reason: null,
          artifact: png()..['relativePath'] = path,
        ),
        throwsFormatException,
      );
    }
  });
  test(
    'complete synthetic280 preserves original order/full descriptors/all17',
    () {
      final c = cohort();
      expect(c.entries, hasLength(280));
      final b = frameBook(c);
      final decoded = DocsMeasurementFrameBook.fromJson(b.toJson())
        ..requireOriginal(
          entries: c.entries,
          actualManifestSha256: 'e' * 64,
        );
      expect(decoded.cases.map((v) => v.key), c.entries.map((v) => v.key));
      expect(decoded.cases.where((v) => v.supportsFrame), hasLength(10));
      expect(decoded.originalBook.toJson(), c.book.toJson());
      for (var i = 0; i < c.entries.length; i++) {
        expect(
          decoded.cases[i].originalRequest.descriptor,
          c.entries[i].toJson(),
        );
      }
      final rows = decoded.completeRows(
        platform: 'web',
        rows: {},
        captureFailures: {},
      );
      expect(rows, hasLength(280));
      for (final row in rows) {
        final wire = row.toJson();
        expect(wire['frameReadStatus'], 'unattempted');
        expect(wire['componentFields'], hasLength(17));
        expect(
          (wire['componentFields']! as List).every(
            (v) => (v as Map)['status'] == 'unproved',
          ),
          isTrue,
        );
      }
    },
  );
  test(
    'original roster cannot omit/reorder or change selector or requested fields',
    () {
      final c = cohort();
      final b = frameBook(c);
      for (final entries in [c.entries.reversed, c.entries.skip(1)]) {
        expect(
          () => b.requireOriginal(
            entries: entries,
            actualManifestSha256: 'e' * 64,
          ),
          throwsFormatException,
        );
      }
      for (final field in ['webSelector', 'fields']) {
        final descriptor = copy(c.entries.first.toJson());
        ((descriptor['probes']! as List).first as Map)[field] =
            field == 'fields' ? ['widthPx'] : '.foreign';
        expect(
          () => b.caseFor(MatrixEntry.fromJson(descriptor)),
          throwsFormatException,
        );
      }
      expect(
        () => b.requireOriginal(
          entries: c.entries,
          actualManifestSha256: 'f' * 64,
        ),
        throwsFormatException,
      );
    },
  );
  test(
    'changed original selection label/props/component/source origins reject',
    () {
      final c = cohort();
      final fc = frameBook(c).cases.first;
      final original = c.scenes[c.entries.first.variant]!;
      for (final change in ['label', 'props', 'component', 'origins']) {
        final wire = copy(original.toJson());
        final selected = (wire['selections']! as List).single as Map;
        switch (change) {
          case 'label':
            selected['label'] = 'foreign';
          case 'props':
            selected['props'] = {'size': 'xs'};
          case 'component':
            selected['component'] = 'badge';
          case 'origins':
            wire['origins'] = ['foreign-source'];
        }
        expect(
          () => fc.requireScene(DocsScene.fromJson(wire)),
          throwsFormatException,
          reason: change,
        );
      }
    },
  );
  test(
    'case identity is input-derived and changes with declared locale source',
    () {
      final c = cohort();
      final a = frameBook(c);
      final b = frameBook(c);
      expect(a.cases.first.caseId, b.cases.first.caseId);
      expect(
        a.cases.first.caseId,
        isNot(
          frameBook(c, policy: recipe(localeDigest: 'b')).cases.first.caseId,
        ),
      );
      final before = a.cases.first.caseId;
      read(a.cases.first, frameFacts: {'actualHeight': 240});
      expect(a.cases.first.caseId, before);
    },
  );
  test('closed recipe rejects peer dimensions, clipping and expected RGBA', () {
    for (final change in [
      'logicalWidth',
      'minimumNaturalHeight',
      'overflowClip',
      'rgba',
    ]) {
      final wire = copy(recipe().toJson());
      final policy = wire['policy']! as Map;
      switch (change) {
        case 'logicalWidth':
          policy[change] = 526;
        case 'minimumNaturalHeight':
          policy[change] = 192;
        case 'overflowClip':
          policy[change] = true;
        case 'rgba':
          (policy['backdrop']! as Map)[change] = [255, 255, 255, 1];
      }
      expect(
        () => DocsMeasurementFrameRecipe.fromJson(wire),
        throwsFormatException,
      );
    }
  });
  test(
    'fresh read cannot accept changed width/minimum/alignment under old case',
    () {
      final fc = frameBook(cohort()).cases.first;
      final healthy = read(fc);
      expect(healthy.frameReadStatus, DocsMeasurementFrameReadStatus.read);
      for (final key in ['logicalWidth', 'minimumNaturalHeight', 'alignment']) {
        final changed = copy(fc.recipe.policy)
          ..[key] = key == 'alignment' ? 'start' : 300;
        expect(() => read(fc, policyReadback: changed), throwsFormatException);
      }
    },
  );
  test(
    'frame read has separate namespace and never publishes component channels',
    () {
      final fc = frameBook(cohort()).cases.first;
      final wire = read(fc).toJson();
      expect(wire.containsKey('sourceReadStatus'), isFalse);
      expect(wire.containsKey('readEvent'), isFalse);
      expect(wire.containsKey('sourceRecord'), isFalse);
      for (final flag in [
        'sourceAuthenticated',
        'pairEligible',
        'sharedFrameProved',
        'wholePaintExtentProved',
        'cropCorrespondenceProved',
      ]) {
        expect(wire[flag], isFalse);
      }
      expect(wire['frameId'], isNull);
      expect(wire['sourceProofId'], isNull);
      for (final field in wire['componentFields']! as List) {
        expect((field as Map)['status'], 'unproved');
        expect(field.containsKey('value'), isFalse);
      }
      expect(
        DocsMeasurementFrameRow.fromJson(
          wire,
          frameCase: fc,
          expectedPlatform: 'web',
        ).toJson(),
        wire,
      );
    },
  );
  test(
    'a failed PNG write preserves actual frame event and complete denominator',
    () {
      final b = frameBook(cohort());
      final fc = b.cases.first;
      final actual = read(fc);
      final failed = actual.withPngOutcome(
        status: DocsMeasurementFramePngStatus.failed,
        reason: 'synthetic I/O failure',
      );
      final rows = b.completeRows(
        platform: 'web',
        rows: {fc.key: failed},
        captureFailures: {fc.key: 'canonical capture/write failed'},
      );
      expect(rows, hasLength(280));
      expect(rows.first.frameReadStatus, DocsMeasurementFrameReadStatus.read);
      expect(rows.first.frameReadEvent, actual.frameReadEvent);
      expect(rows.first.framePngStatus, DocsMeasurementFramePngStatus.failed);
      expect(rows.first.captureFailure, 'canonical capture/write failed');
      expect(
        rows
            .skip(1)
            .every(
              (r) =>
                  r.frameReadStatus ==
                  DocsMeasurementFrameReadStatus.unattempted,
            ),
        isTrue,
      );
    },
  );
  test(
    'attempted-no-read, known unsupported, and initial unattempted '
    'stay distinct',
    () {
      final b = frameBook(cohort());
      final supported = b.cases.first;
      final unsupported = b.cases.firstWhere((c) => !c.supportsFrame);
      final rows = b.completeRows(
        platform: 'web',
        rows: {
          unsupported.key: unsupported.unread(
            platform: 'web',
            status: DocsMeasurementFrameReadStatus.unsupported,
            reason: unsupported.unsupportedReason!,
          ),
        },
        captureFailures: {supported.key: 'source failed before read'},
      );
      expect(
        rows.first.frameReadStatus,
        DocsMeasurementFrameReadStatus.notCompleted,
      );
      expect(
        rows
            .firstWhere((r) => r.frameCase.key == unsupported.key)
            .frameReadStatus,
        DocsMeasurementFrameReadStatus.unsupported,
      );
      expect(
        rows.last.frameReadStatus,
        DocsMeasurementFrameReadStatus.unattempted,
      );
      expect(
        () => supported.unread(
          platform: 'web',
          status: DocsMeasurementFrameReadStatus.unsupported,
          reason: 'incorrect',
        ),
        throwsFormatException,
      );
      expect(() => read(unsupported), throwsFormatException);
    },
  );
  test(
    'written PNG needs actual relative artifact metadata and a frame read',
    () {
      final fc = frameBook(cohort()).cases.first;
      final valid = read(fc).withPngOutcome(
        status: DocsMeasurementFramePngStatus.written,
        reason: null,
        artifact: png(),
      );
      expect(valid.framePngArtifact, png());
      expect(
        () => read(fc).withPngOutcome(
          status: DocsMeasurementFramePngStatus.written,
          reason: null,
        ),
        throwsFormatException,
      );
      expect(
        () => fc
            .unread(
              platform: 'web',
              status: DocsMeasurementFrameReadStatus.notCompleted,
              reason: 'source failed',
            )
            .withPngOutcome(
              status: DocsMeasurementFramePngStatus.written,
              reason: null,
              artifact: png(),
            ),
        throwsFormatException,
      );
      for (final changed in [
        png()..['relativePath'] = '../canonical/foreign.png',
        png()..['bytes'] = 0,
        png()..['pixelWidth'] = 800.5,
      ]) {
        expect(
          () => read(fc).withPngOutcome(
            status: DocsMeasurementFramePngStatus.written,
            reason: null,
            artifact: changed,
          ),
          throwsFormatException,
        );
      }
    },
  );
  test(
    'forged row flags/field state/old event names and event digest reject',
    () {
      final fc = frameBook(cohort()).cases.first;
      final healthy = read(fc).toJson();
      for (final change in [
        'sourceAuthenticated',
        'pairEligible',
        'frameId',
        'componentField',
        'eventHash',
        'caseId',
        'sourceReadStatus',
      ]) {
        final wire = copy(healthy);
        switch (change) {
          case 'sourceAuthenticated' || 'pairEligible':
            wire[change] = true;
          case 'frameId':
            wire[change] = 'invented-frame';
          case 'componentField':
            ((wire['componentFields']! as List).first as Map)['status'] =
                'observed';
          case 'eventHash':
            wire['frameReadEventValueSha256'] = 'f' * 64;
          case 'caseId':
            wire[change] = 'invented-case';
          case 'sourceReadStatus':
            wire[change] = 'sampled';
        }
        expect(
          () => DocsMeasurementFrameRow.fromJson(
            wire,
            frameCase: fc,
            expectedPlatform: 'web',
          ),
          throwsFormatException,
          reason: change,
        );
      }
    },
  );
  test('reserved legacy/proof claims are rejected even inside raw facts', () {
    final fc = frameBook(cohort()).cases.first;
    for (final key in [
      'sourceAuthenticated',
      'frameId',
      'sourceReadStatus',
      'readEvent',
      'proofId',
    ]) {
      expect(
        () => read(
          fc,
          frameFacts: {
            'nested': {key: 'forged'},
          },
        ),
        throwsFormatException,
      );
    }
  });
  test(
    'real input maps freeze and toJson copies do not change cached events',
    () {
      final fc = frameBook(cohort()).cases.first;
      final facts = <String, Object?>{
        'rect': <String, Object?>{'width': 800.0},
      };
      final row = read(fc, frameFacts: facts);
      final original = row.toJson();
      (facts['rect']! as Map)['width'] = 526;
      final wire = row.toJson();
      (wire['frameReadEvent']! as Map)['foreign'] = true;
      expect(row.toJson(), original);
      expect(
        () => row.frameReadEvent!['foreign'] = true,
        throwsUnsupportedError,
      );
    },
  );
  test(
    'decoded JS-like integral doubles preserve exact semantic event digest',
    () {
      Object? jsNumbers(Object? value) {
        if (value is double && value == value.truncateToDouble()) {
          return value.toInt();
        }
        if (value is Map) {
          return <Object?, Object?>{
            for (final entry in value.entries)
              entry.key: jsNumbers(entry.value),
          };
        }
        if (value is List) return value.map(jsNumbers).toList();
        return value;
      }

      final fc = frameBook(cohort()).cases.first;
      final row = read(fc);
      expect(
        DocsMeasurementFrameRow.fromJson(
          jsNumbers(row.toJson()),
          frameCase: fc,
          expectedPlatform: 'web',
        ).toJson(),
        row.toJson(),
      );
      final changed = copy(row.toJson());
      ((changed['frameReadEvent']! as Map)['checkpoint']! as Map)['clock'] =
          1.2500000000000002;
      expect(
        () => DocsMeasurementFrameRow.fromJson(
          changed,
          frameCase: fc,
          expectedPlatform: 'web',
        ),
        throwsFormatException,
      );
    },
  );
  test(
    'nonfinite/unsafe values, unknown versions and foreign platforms reject',
    () {
      final fc = frameBook(cohort()).cases.first;
      for (final number in [double.nan, double.infinity, 9007199254740992]) {
        expect(
          () => read(fc, frameFacts: {'width': number}),
          throwsFormatException,
        );
      }
      for (final version in [2, 1.0, true]) {
        expect(
          () => DocsMeasurementFrameRecipe.fromJson(
            copy(recipe().toJson())..['schemaVersion'] = version,
          ),
          throwsFormatException,
        );
      }
      expect(
        () => DocsMeasurementFrameRow.fromJson(
          read(fc).toJson(),
          frameCase: fc,
          expectedPlatform: 'flutter',
        ),
        throwsFormatException,
      );
    },
  );
  test(
    'book decoder rejects removed case, changed descriptor/scene and forged IDs',
    () {
      final b = frameBook(cohort());
      for (final change in [
        'remove',
        'descriptor',
        'scene',
        'caseId',
        'flag',
      ]) {
        final wire = copy(b.toJson());
        final cases = wire['cases']! as List;
        final first = cases.first as Map;
        switch (change) {
          case 'remove':
            cases.removeLast();
          case 'descriptor':
            (first['originalDescriptor']! as Map)['tier'] = 't2';
          case 'scene':
            ((first['originalScene']! as Map)['origins']! as List).add(
              'foreign',
            );
          case 'caseId':
            first['caseId'] = 'invented';
          case 'flag':
            wire['sourceAuthenticated'] = true;
        }
        expect(
          () => DocsMeasurementFrameBook.fromJson(wire),
          throwsFormatException,
          reason: change,
        );
      }
    },
  );
  test('unknown row or failure key cannot alter full original ledger', () {
    final b = frameBook(cohort());
    expect(
      () => b.completeRows(
        platform: 'web',
        rows: {},
        captureFailures: {'foreign': 'failure'},
      ),
      throwsFormatException,
    );
    expect(
      () => b.completeRows(
        platform: 'web',
        rows: {'foreign': read(b.cases.first)},
        captureFailures: {},
      ),
      throwsFormatException,
    );
  });
}

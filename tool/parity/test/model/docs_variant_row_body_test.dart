import 'dart:convert';

import 'package:coui_core/coui_core.dart' show CoreSurfaceStyleId;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:test/test.dart';

import '../../src/model/docs_scene_body_contract.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/docs_variant_row_body.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/parity_tier.dart';
import '../../src/model/probe_spec.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_capture_surface.dart';

// Synthetic model data only; these tests cannot establish a mounted body.
typedef _Inputs = ({
  DocsSurfaceCaptureBook book,
  List<MatrixEntry> entries,
  Map<String, DocsScene> scenes,
});

_Inputs _inputs() {
  final scenes = [
    for (final variant in [
      'primary',
      'secondary',
      'tonal',
      'outline',
      'ghost',
      'plain',
      'destructive',
    ])
      DocsScene(
        tag: 'VariantRow',
        attributes: {
          'component': 'button',
          'name': variant,
          'props': 'variant=$variant',
          'label': 'label-$variant',
        },
        selections: [
          PreviewSelection.properties('button', {
            'variant': variant,
          }, 'label-$variant'),
        ],
        origins: ['synthetic:VariantRow/$variant'],
      ),
    DocsScene(
      tag: 'Playground',
      attributes: {'component': 'button'},
      selections: [PreviewSelection.playground('button')],
      origins: ['synthetic:Playground'],
    ),
    DocsScene(
      tag: 'Preview',
      attributes: {'demo': 'button/states'},
      selections: [
        PreviewSelection.attributes({'demo': 'button/states'}),
      ],
      origins: ['synthetic:Preview'],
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
            captureId: 'SYNTHETIC-original-body',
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
              interactionCase: 'original-initial-props',
              semanticCheckpoint: 'synthetic-not-mounted',
              settlingPolicy: 'platform-original-unpaired',
              constraintPolicyId: 'original-normal-body',
              constraintParameters: {},
            ),
            dependencies: {
              for (final field in PropertyField.values)
                field: switch (field) {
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
      manifestSha256: 'c' * 64,
      captureId: 'SYNTHETIC-original-body',
      requests: requests,
    ),
    entries: entries,
    scenes: {for (final scene in scenes) scene.reference: scene},
  );
}

Map<String, DocsSceneBodySource> _sources() => {
  for (final entry in kDocsVariantRowBodySourcePaths.entries)
    entry.key: DocsSceneBodySource(
      repoPath: entry.value,
      sha256: 'd' * 64,
      bytes: 1,
    ),
};
DocsVariantRowBodyBook _book(
  _Inputs input, {
  Map<String, DocsScene>? scenes,
  Map<String, DocsSceneBodySource>? sources,
}) => DocsVariantRowBodyBook(
  originalBook: input.book,
  originalEntries: input.entries,
  actualManifestSha256: 'c' * 64,
  scenesByVariant: scenes ?? input.scenes,
  sources: sources ?? _sources(),
);
Map<String, Object?> _copy(Object? value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, Object?>();
Map<String, Object?> _facts(DocsVariantRowBodyCase bodyCase) => {
  'normalEntry': 'renderWebScene',
  'sceneFactoryCalls': 1,
  'retainedBodyMounted': true,
  'retainedSelectionMounted': true,
  'originalSelection': bodyCase.originalScene.selections.single.toJson(),
  'stage': {'scope': 'synthetic-not-mounted'},
  'selectedReturn': {},
  'context': {},
};
DocsVariantRowBodyRow _read(DocsVariantRowBodyCase bodyCase) => bodyCase.read(
  platform: 'web',
  bodyFacts: _facts(bodyCase),
  checkpoint: {'scope': 'synthetic-not-mounted'},
);

void main() {
  test('whole original roster and order survive with unsupported rows', () {
    final input = _inputs();
    final book = _book(input);
    expect(book.cases.map((c) => c.key), input.entries.map((e) => e.key));
    expect(book.cases.where((c) => c.supportsBody), hasLength(70));
    expect(book.cases.where((c) => !c.supportsBody), hasLength(20));
    expect(book.originalBook.toJson(), input.book.toJson());
    expect(
      DocsVariantRowBodyBook.fromJson(book.toJson()).toJson(),
      book.toJson(),
    );
  });

  test('missing extra and reordered original descriptors cannot bind', () {
    final input = _inputs();
    for (final entries in [
      input.entries.reversed,
      input.entries.skip(1),
      [...input.entries, input.entries.first],
    ]) {
      expect(
        () => DocsVariantRowBodyBook(
          originalBook: input.book,
          originalEntries: entries,
          actualManifestSha256: 'c' * 64,
          scenesByVariant: input.scenes,
          sources: _sources(),
        ),
        throwsFormatException,
      );
    }
    expect(
      () => DocsVariantRowBodyBook(
        originalBook: input.book,
        originalEntries: input.entries,
        actualManifestSha256: 'e' * 64,
        scenesByVariant: input.scenes,
        sources: _sources(),
      ),
      throwsFormatException,
    );
  });

  test('origins differ from scene value identity and are still guarded', () {
    final input = _inputs();
    final bodyCase = _book(input).cases.first;
    final scene = bodyCase.originalScene;
    final changed = _copy(scene.toJson())..['origins'] = ['foreign:origin'];
    final foreign = DocsScene.fromJson(changed);
    expect(foreign.identity, scene.identity);
    expect(() => bodyCase.requireScene(foreign), throwsFormatException);
    expect(
      bodyCase.sceneMetadataSha256,
      isNot(docsSurfaceJsonSha256(foreign.toJson())),
    );
    bodyCase.requireScene(scene);
  });

  test('label props and attributes remain exact original input', () {
    final bodyCase = _book(_inputs()).cases.first;
    for (final key in ['label', 'props']) {
      final changed = _copy(bodyCase.originalScene.toJson());
      final attributes = (changed['attributes']! as Map)..[key] = 'foreign';
      changed['attributes'] = attributes;
      expect(
        () => bodyCase.requireScene(DocsScene.fromJson(changed)),
        throwsFormatException,
      );
    }
    final copy = bodyCase.originalScene;
    copy.origins.add('foreign');
    expect(() => bodyCase.requireScene(copy), throwsFormatException);
    bodyCase.requireScene(bodyCase.originalScene);
  });

  test('closed normal source paths and hashes change case identity', () {
    final input = _inputs();
    final original = _book(input);
    final sources = _sources();
    sources['webProps'] = DocsSceneBodySource(
      repoPath: sources['webProps']!.repoPath,
      sha256: 'e' * 64,
      bytes: 2,
    );
    expect(
      _book(input, sources: sources).cases.first.caseSha256,
      isNot(original.cases.first.caseSha256),
    );
    sources['webProps'] = DocsSceneBodySource(
      repoPath: 'tool/foreign.dart',
      sha256: 'e' * 64,
      bytes: 2,
    );
    expect(() => _book(input, sources: sources), throwsFormatException);
    expect(
      () => _book(input, sources: _sources()..remove('document')),
      throwsFormatException,
    );
  });

  test('unknown fields versions and reordered serialized cases reject', () {
    final wire = _book(_inputs()).toJson();
    for (final version in [1.0, '1', 2]) {
      expect(
        () => DocsVariantRowBodyBook.fromJson(
          _copy(wire)..['schemaVersion'] = version,
        ),
        throwsFormatException,
      );
    }
    expect(
      () => DocsVariantRowBodyBook.fromJson(_copy(wire)..['foreign'] = true),
      throwsFormatException,
    );
    final changed = _copy(wire);
    changed['cases'] = (changed['cases']! as List).reversed.toList();
    expect(
      () => DocsVariantRowBodyBook.fromJson(changed),
      throwsFormatException,
    );
    final nested = _copy(wire);
    final nestedBook = nested['originalRequestBook']! as Map<String, Object?>;
    final nestedRequests = nestedBook['requests']! as List<Object?>;
    (nestedRequests.first! as Map<String, Object?>)['schemaVersion'] = 1.0;
    expect(
      () => DocsVariantRowBodyBook.fromJson(nested),
      throwsFormatException,
    );
  });

  test('body read retains all17 ordered fields with no values or proof', () {
    final bodyCase = _book(_inputs()).cases.first;
    final row = _read(bodyCase);
    final wire = row.toJson();
    expect(wire['bodyReadStatus'], 'read');
    final fields = (wire['componentFields']! as List)
        .cast<Map<String, Object?>>();
    expect(
      fields.map((f) => f['field']),
      ((bodyCase.originalRequest.descriptor['probes']! as List).single
          as Map<String, Object?>)['fields'],
    );
    expect(fields, hasLength(17));
    for (final field in fields) {
      expect(field['status'], 'unproved');
      expect(field.containsKey('value'), false);
      expect(field.containsKey('proofId'), false);
    }
    for (final gate in [
      'sourceAuthenticated',
      'sharedCaseAuthenticated',
      'pairEligible',
      'numericComparisonEligible',
      'sharedFrameProved',
      'cropCorrespondenceProved',
      'wholePaintExtentProved',
    ]) {
      expect(wire[gate], false);
      expect(
        () => DocsVariantRowBodyRow.fromJson(
          _copy(wire)..[gate] = true,
          bodyCase: bodyCase,
          expectedPlatform: 'web',
        ),
        throwsFormatException,
      );
    }
    expect(
      DocsVariantRowBodyRow.fromJson(
        wire,
        bodyCase: bodyCase,
        expectedPlatform: 'web',
      ).toJson(),
      wire,
    );
  });

  test(
    'raw facts reject proof fields, unknown grammar, or foreign selection',
    () {
      final bodyCase = _book(_inputs()).cases.first;
      for (final key in [
        'sourceAuthenticated',
        'proofId',
        'componentFields',
        'fieldValues',
      ]) {
        final facts = _facts(bodyCase);
        facts['context'] = {
          'nested': {key: true},
        };
        expect(
          () =>
              bodyCase.read(platform: 'web', bodyFacts: facts, checkpoint: {}),
          throwsFormatException,
        );
      }
      for (final facts in [
        _facts(bodyCase)..['unknown'] = 1,
        _facts(bodyCase)..['sceneFactoryCalls'] = 1.0,
        _facts(bodyCase)..['originalSelection'] = {},
        _facts(bodyCase)..['normalEntry'] = 'renderFlutterScene',
      ]) {
        expect(
          () =>
              bodyCase.read(platform: 'web', bodyFacts: facts, checkpoint: {}),
          throwsFormatException,
        );
      }
    },
  );

  test('retained read bytes are immutable and input maps are copied', () {
    final bodyCase = _book(_inputs()).cases.first;
    final facts = _facts(bodyCase);
    final row = bodyCase.read(
      platform: 'web',
      bodyFacts: facts,
      checkpoint: {},
    );
    final before = jsonEncode(row.toJson());
    (facts['stage']! as Map<String, Object?>)['changed'] = 'after-read';
    expect(jsonEncode(row.toJson()), before);
    expect(() => row.bodyReadEvent!['changed'] = true, throwsUnsupportedError);
    final publicCopy = row.toJson();
    (publicCopy['bodyReadEvent']! as Map)['changed'] = true;
    expect(jsonEncode(row.toJson()), before);
  });

  test('full progress separates unsupported failures and unattempted rows', () {
    final book = _book(_inputs());
    final rows = book.completeRows(
      platform: 'web',
      rows: {book.cases.first.key: _read(book.cases.first)},
      failures: {book.cases[1].key: 'actual setup failed'},
    );
    expect(rows, hasLength(book.cases.length));
    expect(rows[0].bodyReadStatus, DocsVariantRowBodyReadStatus.read);
    expect(rows[1].bodyReadStatus, DocsVariantRowBodyReadStatus.notCompleted);
    expect(rows[2].bodyReadStatus, DocsVariantRowBodyReadStatus.unattempted);
    expect(rows.last.bodyReadStatus, DocsVariantRowBodyReadStatus.unsupported);
    expect(
      () => book.completeRows(
        platform: 'web',
        rows: {'foreign': rows.first},
        failures: {},
      ),
      throwsFormatException,
    );
    expect(
      () => book.completeRows(
        platform: 'web',
        rows: {book.cases.first.key: rows.first},
        failures: {book.cases.first.key: 'hidden failure'},
      ),
      throwsFormatException,
    );
    expect(
      () =>
          book.cases.last.read(platform: 'web', bodyFacts: {}, checkpoint: {}),
      throwsFormatException,
    );
  });
}

import 'dart:convert';

import 'package:test/test.dart';

import '../../src/model/docs_surface_observation.dart';
import '../../src/model/property_field.dart';
import '../../src/model/property_snapshot.dart';

/// Synthetic wire data tests shape only; these IDs are not producer evidence.
Map<String, Object?> syntheticDocsObservation({String platform = 'flutter'}) {
  final color = <String, Object?>{'r': 20, 'g': 30, 'b': 40, 'a': 1.0};
  return {
    'schemaVersion': 1,
    'key': 'synthetic-button',
    'platform': platform,
    'identity': <String, Object?>{
      'quantityId': 'docs-selected-component-surface-v1',
      'recipeVersion': 1,
      'sceneValueSha256': 'a' * 64,
      'descriptorSha256': 'b' * 64,
      'sourceHead': 'c' * 40,
      'sourceTree': 'd' * 40,
      'sharedCaseId': 'synthetic-shared-button-case',
      'sharedCaseSha256': 'e' * 64,
    },
    'context': <String, Object?>{
      'themeMode': 'light',
      'style': 'defaultStyle',
      'interactionCase': 'initial',
      'semanticCheckpoint': 'public-ready',
      'settlingPolicy': 'synthetic-two-public-frames',
      'constraintPolicyId': 'synthetic-declared-slot',
      'constraintParameters': <String, Object?>{
        'maxWidth': 800.0,
        'textScale': 1.0,
      },
    },
    'localEvidence': <String, Object?>{
      'captureId': 'synthetic-$platform',
      'frameId': platform == 'flutter' ? 7 : 91,
      'sourceProofId': 'synthetic-$platform-source-proof',
    },
    'fields': <Map<String, Object?>>[
      for (final f in PropertyField.values)
        <String, Object?>{
          'field': f.name, 'status': 'observed',
          'value': switch (f) {
            PropertyField.fontFamily => 'Synthetic font',
            PropertyField.fontWeight => 500,
            PropertyField.color ||
            PropertyField.backgroundColor ||
            PropertyField.borderColor => Map.of(color),
            PropertyField.borderRadiusPx ||
            PropertyField.paddingPx => [1.0, 2.0, 3.0, 4.0],
            PropertyField.boxShadow => <Object?>[],
            _ => 1.0,
          },
          'proofId': 'synthetic-$platform-${f.name}',
          // Explicit synthetic derivation contract, not a production default.
          'dependencies': switch (f) {
            PropertyField.borderColor ||
            PropertyField.paddingPx => ['borderWidthPx'],
            PropertyField.outlineOffsetPx => ['outlineWidthPx'],
            PropertyField.lineHeightPx => ['fontSizePx'],
            _ => <String>[],
          },
        },
    ],
  };
}

Map<String, Object?> _row(Map<String, Object?> wire, PropertyField field) =>
    (wire['fields']! as List<Map<String, Object?>>)[field.index];

void main() {
  test('strict17 roundtrip retains typed values', () {
    final wire = syntheticDocsObservation();
    final o = DocsSurfaceObservation.fromJson(wire);
    expect(o.fields, hasLength(17));
    expect(o[PropertyField.fontFamily], isA<DocsObservedField>());
    expect(
      (o[PropertyField.color] as DocsObservedField).value,
      isA<NormalizedColor>(),
    );
    expect(
      (o[PropertyField.paddingPx] as DocsObservedField).value,
      isA<FourSidePx>(),
    );
    expect(o.toJson(), equals(wire));
    expect(
      DocsSurfaceObservation.fromJson(
        jsonDecode(jsonEncode(o.toJson())),
      ).toJson(),
      equals(wire),
    );
  });

  for (final field in PropertyField.values) {
    test('observed ${field.name} cannot be null', () {
      final wire = syntheticDocsObservation();
      _row(wire, field)['value'] = null;
      expect(
        () => DocsSurfaceObservation.fromJson(wire),
        throwsFormatException,
      );
    });
  }

  test('field roster rejects missing, duplicate, extra and reordered rows', () {
    for (final change in ['missing', 'duplicate', 'extra', 'reordered']) {
      final wire = syntheticDocsObservation();
      final rows = wire['fields']! as List<Map<String, Object?>>;
      switch (change) {
        case 'missing':
          rows.removeLast();
        case 'duplicate':
          rows[1] = Map.of(rows.first);
        case 'extra':
          rows.add(Map.of(rows.first));
        case 'reordered':
          rows.setRange(0, 2, [rows[1], rows[0]]);
      }
      expect(
        () => DocsSurfaceObservation.fromJson(wire),
        throwsFormatException,
      );
    }
  });

  test('unknown flags, status, version, platform and malformed IDs reject', () {
    final mutations = <void Function(Map<String, Object?>)>[
      (v) => v['validated'] = true,
      (v) => v['schemaVersion'] = true,
      (v) => v['schemaVersion'] = 1.0,
      (v) => v['platform'] = 'legacy-root',
      (v) => _row(v, .color)['status'] = 'complete',
      (v) => _row(v, .color)['validated'] = true,
      (v) => (v['identity']! as Map)['sourceHead'] = 'short',
      (v) => (v['localEvidence']! as Map)['frameId'] = true,
    ];
    for (final change in mutations) {
      final wire = syntheticDocsObservation();
      change(wire);
      expect(
        () => DocsSurfaceObservation.fromJson(wire),
        throwsFormatException,
      );
    }
  });

  test('finite numbers and exact color/inset/shadow shapes are required', () {
    final mutations = <void Function(Map<String, Object?>)>[
      (v) => _row(v, .widthPx)['value'] = double.infinity,
      (v) => _row(v, .opacity)['value'] = double.nan,
      (v) => _row(v, .fontWeight)['value'] = 500.0,
      (v) => _row(v, .paddingPx)['value'] = [1, 2, 3],
      (v) => (_row(v, .color)['value']! as Map)['a'] = 2.0,
      (v) => (_row(v, .color)['value']! as Map)['r'] = true,
      (v) => _row(v, .boxShadow)['value'] = [
        {
          'offsetX': 0,
          'offsetY': 0,
          'blur': 1,
          'spread': 0,
          'color': {'r': 0, 'g': 0, 'b': 0, 'a': 1},
          'unknown': true,
        },
      ],
    ];
    for (final change in mutations) {
      final wire = syntheticDocsObservation();
      change(wire);
      expect(
        () => DocsSurfaceObservation.fromJson(wire),
        throwsFormatException,
      );
    }
  });

  test('zero transparent and empty lists remain non-null observations', () {
    final wire = syntheticDocsObservation();
    _row(wire, .widthPx)['value'] = 0.0;
    (_row(wire, .backgroundColor)['value']! as Map)['a'] = 0.0;
    final o = DocsSurfaceObservation.fromJson(wire);
    expect((o[.widthPx] as DocsObservedField).value, 0);
    expect((o[.boxShadow] as DocsObservedField).value, isEmpty);
    expect(o[.backgroundColor], isA<DocsObservedField>());
  });

  test('public validator checks typed nested finite physical domains', () {
    final color = NormalizedColor.fromJson(const {
      'r': 0,
      'g': 0,
      'b': 0,
      'a': 1.0,
    });
    final invalid = <(PropertyField, Object)>[
      (
        .color,
        NormalizedColor.fromJson(const {
          'r': 0,
          'g': 0,
          'b': 0,
          'a': double.nan,
        }),
      ),
      (.paddingPx, const FourSidePx(1, 2, double.infinity, 4)),
      (.borderRadiusPx, const FourSidePx(1, 2, -1, 4)),
      (.widthPx, -1.0),
      (.fontSizePx, -1.0),
      (.opacity, 1.01),
      (.fontWeight, 0),
      (.fontWeight, 1001),
      (.fontFamily, '   '),
      (
        .boxShadow,
        [
          BoxShadowLayer(
            offsetX: double.nan,
            offsetY: 0,
            blur: 1,
            spread: 0,
            color: color,
          ),
        ],
      ),
      (
        .boxShadow,
        [
          BoxShadowLayer(
            offsetX: 0,
            offsetY: 0,
            blur: -1,
            spread: 0,
            color: color,
          ),
        ],
      ),
      (
        .boxShadow,
        [
          BoxShadowLayer(
            offsetX: 0,
            offsetY: 0,
            blur: 1,
            spread: 0,
            color: color,
            blurStyle: 'unknown',
          ),
        ],
      ),
    ];
    for (final (field, value) in invalid) {
      expect(
        () => validateDocsSurfaceFieldValue(field, value),
        throwsFormatException,
        reason: field.name,
      );
    }
    expect(validateDocsSurfaceFieldValue(.letterSpacingPx, -1.2345), -1.2345);
    expect(validateDocsSurfaceFieldValue(.outlineOffsetPx, -2), -2);
    final actual =
        validateDocsSurfaceFieldValue(.boxShadow, [
              BoxShadowLayer(
                offsetX: -1,
                offsetY: -2,
                blur: 0,
                spread: -3,
                color: color,
              ),
            ])
            as List<BoxShadowLayer>;
    expect(actual.single.spread, -3);
    expect(actual.clear, throwsUnsupportedError);
  });

  test('absence needs a reference and cannot carry a boolean or value', () {
    final wire = syntheticDocsObservation();
    final rows = wire['fields']! as List<Map<String, Object?>>;
    rows[PropertyField.color.index] = {
      'field': 'color',
      'status': 'verifiedAbsent',
      'proofId': 'synthetic-absence-reference',
      'dependencies': <String>[],
    };
    expect(
      DocsSurfaceObservation.fromJson(wire)[.color],
      isA<DocsAbsentField>(),
    );
    rows[PropertyField.color.index]['absenceVerified'] = true;
    expect(() => DocsSurfaceObservation.fromJson(wire), throwsFormatException);
    rows[PropertyField.color.index].remove('absenceVerified');
    rows[PropertyField.color.index]['proofId'] = null;
    expect(() => DocsSurfaceObservation.fromJson(wire), throwsFormatException);
  });

  test('unsupported rows retain17 unproved fields', () {
    final wire = syntheticDocsObservation();
    (wire['identity']! as Map)
      ..['sharedCaseId'] = null
      ..['sharedCaseSha256'] = null;
    (wire['localEvidence']! as Map)
      ..['frameId'] = null
      ..['sourceProofId'] = null;
    wire['fields'] = [
      for (final f in PropertyField.values)
        {
          'field': f.name,
          'status': 'unproved',
          'reason': 'OPAQUE_DEMO_UNPROVED',
        },
    ];
    final o = DocsSurfaceObservation.fromJson(wire);
    expect(o.fields, hasLength(17));
    expect(o.fields.every((f) => f is DocsUnprovedField), isTrue);
    expect(o.identity.hasSharedCase, isFalse);
    expect(o.toJson(), equals(wire));
  });

  test('dependency syntax rejects duplicates and self dependencies', () {
    for (final dependencies in [
      ['color'],
      ['widthPx', 'widthPx'],
      ['foreign'],
    ]) {
      final wire = syntheticDocsObservation();
      _row(wire, .color)['dependencies'] = dependencies;
      expect(
        () => DocsSurfaceObservation.fromJson(wire),
        throwsFormatException,
      );
    }
  });

  test('nested source data and collections are immutable snapshots', () {
    final wire = syntheticDocsObservation();
    final o = DocsSurfaceObservation.fromJson(wire);
    ((wire['context']! as Map)['constraintParameters']! as Map)['maxWidth'] = 1;
    expect(
      (o.context.toJson()['constraintParameters']! as Map)['maxWidth'],
      800,
    );
    expect(o.fields.clear, throwsUnsupportedError);
    expect(() => o[.color].dependencies.add(.heightPx), throwsUnsupportedError);
    expect(
      () => (o.context.toJson()['constraintParameters']! as Map).clear(),
      throwsUnsupportedError,
    );
  });
}

import 'dart:convert';

import 'package:test/test.dart';

import '../../src/model/docs_source_origin_projection.dart';
import '../../src/model/property_field.dart';

void main() {
  Map<String, Object?> data() => DocsSourceOriginProjection(
    runId: 'data-only-test',
    originalKey: 'original-case',
    slot: 20,
    requestSha256: 'a' * 64,
    sourceSha256: 'b' * 64,
    fields: [
      for (final field in PropertyField.values)
        DocsSourceOriginFieldResult(
          field: field,
          sourceStatus: field == PropertyField.heightPx
              ? 'unproved'
              : 'observed',
          dependencies: switch (field) {
            PropertyField.borderColor => {PropertyField.borderWidthPx},
            PropertyField.outlineOffsetPx => {PropertyField.outlineWidthPx},
            _ => {},
          },
          rejectionReason: field == PropertyField.heightPx ? 'UNPROVED' : null,
        ),
    ],
  ).toJson();

  test('historical all17 round trip grants no proof gates or capability', () {
    final original = data();
    final parsed = DocsSourceOriginProjection.fromJson(
      jsonDecode(jsonEncode(original)),
    );
    expect(parsed.toJson(), original);
    expect(parsed.fields, hasLength(17));
    expect(parsed.fields.last.rejectionReason, 'UNPROVED');
    for (final key in _kGates) {
      expect(parsed.toJson()[key], false, reason: key);
    }
    expect(() => parsed.fields.clear(), throwsUnsupportedError);
    expect(
      () => parsed.fields[PropertyField.borderColor.index].dependencies.clear(),
      throwsUnsupportedError,
    );
  });

  test('cannot smuggle a frame reference or promote a false gate', () {
    expect(
      () => DocsSourceOriginProjection.fromJson({...data(), 'frameId': 'fake'}),
      throwsFormatException,
    );
    for (final key in _kGates) {
      expect(
        () => DocsSourceOriginProjection.fromJson({...data(), key: true}),
        throwsFormatException,
        reason: key,
      );
    }
  });

  test('rejects foreign namespace, scope, platform and partial roster', () {
    for (final key in ['namespace', 'scope', 'platform']) {
      expect(
        () => DocsSourceOriginProjection.fromJson({...data(), key: 'foreign'}),
        throwsFormatException,
        reason: key,
      );
    }
    final partial = data();
    (partial['fields']! as List).removeLast();
    expect(
      () => DocsSourceOriginProjection.fromJson(partial),
      throwsFormatException,
    );
  });

  test('all17 original field order cannot be substituted or duplicated', () {
    final value = data();
    final fields = value['fields']! as List;
    fields[1] = fields[0];
    expect(
      () => DocsSourceOriginProjection.fromJson(value),
      throwsFormatException,
    );
  });

  test('absence and unproved dispositions cannot become origin positives', () {
    for (final status in ['verifiedAbsent', 'unproved']) {
      expect(
        () => DocsSourceOriginFieldResult.fromJson({
          'field': 'fontFamily',
          'sourceStatus': status,
          'dependencies': <String>[],
          'rejectionReason': null,
        }),
        throwsFormatException,
      );
    }
  });

  test('dependency list cannot lose its vocabulary, uniqueness or order', () {
    for (final dependencies in [
      ['unknownField'],
      ['borderWidthPx', 'borderWidthPx'],
      ['outlineWidthPx', 'borderWidthPx'],
      ['borderColor'],
    ]) {
      expect(
        () => DocsSourceOriginFieldResult.fromJson({
          'field': 'borderColor',
          'sourceStatus': 'observed',
          'dependencies': dependencies,
          'rejectionReason': null,
        }),
        throwsFormatException,
      );
    }
  });
}

const _kGates = [
  'sourceAuthenticated',
  'sharedCaseAuthenticated',
  'sharedFrameProved',
  'constraintCorrespondenceProved',
  'textScaleEquivalenceProved',
  'cropCorrespondenceProved',
  'wholePaintExtentProved',
  'pairEligible',
];

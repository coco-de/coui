import 'package:test/test.dart';

import '../../src/model/docs_native_source_origin_projection.dart';
import '../../src/model/docs_source_origin_projection.dart';
import '../../src/model/property_field.dart';

DocsNativeSourceOriginProjection _data() => DocsNativeSourceOriginProjection(
  runId: 'unit-data-not-authority',
  originalKey: 'original20',
  slot: 20,
  requestSha256: 'a' * 64,
  sourceSha256: 'b' * 64,
  fields: [
    for (final field in PropertyField.values)
      DocsSourceOriginFieldResult(
        field: field,
        sourceStatus: 'unproved',
        dependencies: const {},
        rejectionReason: 'unit unproved',
      ),
  ],
);

void main() {
  test('Native historical envelope keeps all17 and eight false gates', () {
    final data = _data().toJson();
    expect(DocsNativeSourceOriginProjection.fromJson(data).toJson(), data);
    expect(data['platform'], 'flutter');
    expect(data['fields'], hasLength(17));
    for (final gate in _gates) {
      expect(data[gate], false);
    }
  });
  test('Native and Web historical envelopes cannot substitute platforms', () {
    final data = _data().toJson();
    expect(
      () => DocsSourceOriginProjection.fromJson(data),
      throwsFormatException,
    );
    for (final changed in [
      {...data, 'platform': 'web'},
      {...data, 'namespace': DocsSourceOriginProjection.namespace},
      {...data, 'kind': DocsSourceOriginProjection.kind},
      {...data, 'accepted': true},
    ]) {
      expect(
        () => DocsNativeSourceOriginProjection.fromJson(changed),
        throwsFormatException,
      );
    }
  });
  test(
    'Native data rejects each proof promotion and missing original field',
    () {
      for (final gate in _gates) {
        expect(
          () => DocsNativeSourceOriginProjection.fromJson({
            ..._data().toJson(),
            gate: true,
          }),
          throwsFormatException,
          reason: gate,
        );
      }
      final value = _data().toJson();
      final fields = List<Object?>.of(value['fields']! as List)..removeLast();
      expect(
        () => DocsNativeSourceOriginProjection.fromJson({
          ...value,
          'fields': fields,
        }),
        throwsFormatException,
      );
    },
  );
  test('Native data rejects changed original order and invalid slot', () {
    final value = _data().toJson();
    final fields = List<Object?>.of(value['fields']! as List).reversed.toList();
    expect(
      () => DocsNativeSourceOriginProjection.fromJson({
        ...value,
        'fields': fields,
      }),
      throwsFormatException,
    );
    for (final slot in [-1, true, 9007199254740992]) {
      expect(
        () =>
            DocsNativeSourceOriginProjection.fromJson({...value, 'slot': slot}),
        throwsFormatException,
      );
    }
  });
}

const _gates = [
  'sourceAuthenticated',
  'sharedCaseAuthenticated',
  'sharedFrameProved',
  'constraintCorrespondenceProved',
  'textScaleEquivalenceProved',
  'cropCorrespondenceProved',
  'wholePaintExtentProved',
  'pairEligible',
];

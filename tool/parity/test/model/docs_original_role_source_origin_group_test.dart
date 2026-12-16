import 'dart:convert';

import 'package:test/test.dart';

import '../../src/model/docs_original_role_source_origin_group.dart';
import '../../src/model/docs_source_origin_projection.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_original_button_role_registry.dart';
import '../fixtures/docs_original_button_role_fixture.dart';

const _run = 'model-codec-only';

Map<String, Object?> _copy(Map<String, Object?> value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, Object?>();

Map<String, Object?> _firstRole(Map<String, Object?> data) =>
    (data['roles']! as List<Object?>).first! as Map<String, Object?>;

Map<String, Object?> _roleField(Map<String, Object?> data, int index) =>
    (_firstRole(data)['fields']! as List<Object?>)[index]!
        as Map<String, Object?>;

List<DocsSourceOriginFieldResult> _fields(
  DocsOriginalRoleSourceOriginRoleSlot role,
) => [
  for (final field in PropertyField.values)
    DocsSourceOriginFieldResult(
      field: field,
      sourceStatus: field == PropertyField.borderColor
          ? 'unproved'
          : 'observed',
      dependencies: role.dependencies[field]!,
      rejectionReason: field == PropertyField.borderColor
          ? 'SOURCE_FIELD_UNPROVED:borderColor:Codec fixture only.'
          : null,
    ),
];

Map<String, Object?> _history(
  DocsOriginalRoleSourceOriginGroup group,
  int index,
  String literal, {
  String status = 'accepted',
}) => {
  'schemaVersion': 1,
  'kind': 'historical-live-source-transaction',
  'runId': _run,
  'key': group.originalKey,
  'sourceRole': group.roles[index].sourceRole,
  'platform': 'web',
  'status': status,
  'requestValueSha256': group.roles[index].requestSha256,
  'declarationSha256': group.roles[index].declarationSha256,
  'sourceLiteral': literal,
  'sourceRecordValueSha256': docsSurfaceJsonSha256(jsonDecode(literal)),
  'failure': null,
  'retentionFailure': null,
  ...kDocsOriginalRoleSourceOriginUnprovedGates,
};

DocsOriginalRoleSourceOriginSources _partial(
  DocsOriginalRoleSourceOriginGroup group,
) {
  // Historical model data, never a protected source or an enrollment.
  const literal = '{"modelCodecOnly":true}';
  return DocsOriginalRoleSourceOriginSources(
    group: group,
    runId: _run,
    platform: 'web',
    failure: 'Later role failed.',
    roles: [
      DocsOriginalRoleSourceOriginSource(
        role: group.roles[0],
        status: 'accepted',
        sourceLiteral: literal,
        history: _history(group, 0, literal),
      ),
      DocsOriginalRoleSourceOriginSource(
        role: group.roles[1],
        status: 'failed',
        sourceLiteral: literal,
        history: _history(group, 1, literal),
        failure: 'Failure after local acceptance.',
      ),
      for (final role in group.roles.skip(2))
        DocsOriginalRoleSourceOriginSource(role: role, status: 'not-attempted'),
    ],
  );
}

void main() {
  test('Card and VariantRow groups retain their single original role', () {
    for (final tag in ['Card', 'VariantRow']) {
      final roleCase = originalRoleFixture(tag);
      final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
      final group = DocsOriginalRoleSourceOriginGroup.fromBindings(
        registry.bindingsForCase(roleCase),
        slot: tag == 'Card' ? 10 : 20,
      );
      expect(group.roles, hasLength(1));
      expect(group.originalCase, same(roleCase));
      expect(group.originalKey, roleCase.originalKey);
      expect(group.roles.single.sourceRole, roleCase.roles.single.role);
      expect(
        DocsOriginalRoleSourceOriginGroup.fromJson(
          group.toJson(),
          expectedGroup: group,
        ).toJson(),
        group.toJson(),
      );
    }
  });

  test('snapshot retains exact inputs and six ordered original role slots', () {
    final roleCase = originalRoleFixture('SizeSpec');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final bindings = registry.bindingsForCase(roleCase);
    final group = DocsOriginalRoleSourceOriginGroup.fromBindings(
      bindings,
      slot: 0,
    );
    expect(group.originalCase, same(roleCase));
    expect(group.originalKey, roleCase.originalKey);
    expect(group.roles.map((role) => role.roleSlot), [0, 1, 2, 3, 4, 5]);
    for (final (index, role) in group.roles.indexed) {
      expect(role.sourceRole, 'size-row:$index.preview');
      expect(role.requestSha256, bindings[index].request.sha256);
      expect(role.declarationSha256, bindings[index].declarationSha256);
      expect(role.dependencies, bindings[index].request.dependencies);
    }
    expect(group.roles.clear, throwsUnsupportedError);
    expect(group.roles[0].dependencies.clear, throwsUnsupportedError);
    expect(
      group.roles[0].dependencies[PropertyField.borderColor]!.clear,
      throwsUnsupportedError,
    );
    expect(
      () => DocsOriginalRoleSourceOriginGroup.fromBindings(
        bindings.reversed.toList(),
        slot: 0,
      ),
      throwsStateError,
    );
    expect(
      () => DocsOriginalRoleSourceOriginGroup.fromBindings(
        bindings.take(5).toList(),
        slot: 0,
      ),
      throwsFormatException,
    );
    final foreign = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    expect(
      () => DocsOriginalRoleSourceOriginGroup.fromBindings([
        bindings.first,
        ...foreign.bindingsForCase(roleCase).skip(1),
      ], slot: 0),
      throwsStateError,
    );
  });

  test('snapshot readback never invokes retired live case guards', () {
    final roleCase = originalRoleFixture('SizeSpec');
    final group = DocsOriginalRoleSourceOriginGroup.fromCase(roleCase, slot: 4);
    final frozen = group.toJson();
    roleCase.scene.attributes['label'] = 'retire this live declaration';
    expect(roleCase.requireCurrent, throwsStateError);
    final decoded = DocsOriginalRoleSourceOriginGroup.fromJson(
      frozen,
      expectedGroup: group,
    );
    expect(decoded.toJson(), frozen);
    expect(decoded.originalCase, same(roleCase));
    expect(group.toJson(), frozen);
    for (final mutation in <void Function(Map<String, Object?>)>[
      (data) => data['slot'] = 5,
      (data) => data['schemaVersion'] = 2.0,
      (data) => _firstRole(data)['roleSlot'] = 0.0,
      (data) => data['extra'] = true,
      (data) => data['sourceAuthenticated'] = true,
      (data) => data['roles'] = (data['roles']! as List).reversed.toList(),
    ]) {
      final data = _copy(frozen);
      mutation(data);
      expect(
        () => DocsOriginalRoleSourceOriginGroup.fromJson(
          data,
          expectedGroup: group,
        ),
        throwsFormatException,
      );
    }
  });

  test('partial sources retain accepted transactions after later failure', () {
    final roleCase = originalRoleFixture('SizeSpec');
    final group = DocsOriginalRoleSourceOriginGroup.fromCase(roleCase, slot: 0);
    final source = _partial(group);
    final before = source.toJson();
    roleCase.scene.attributes['label'] = 'retired after completed data';
    expect(roleCase.requireCurrent, throwsStateError);
    final decoded = DocsOriginalRoleSourceOriginSources.fromJson(
      before,
      expectedGroup: group,
    );
    expect(decoded.toJson(), before);
    expect(decoded.roles.map((role) => role.status), [
      'accepted',
      'failed',
      'not-attempted',
      'not-attempted',
      'not-attempted',
      'not-attempted',
    ]);
    expect(decoded.roles[1].history!['status'], 'accepted');
    final historyCopy = decoded.roles[1].history!;
    historyCopy['status'] = 'failed';
    expect(decoded.roles[1].history!['status'], 'accepted');
    expect(decoded.roles.clear, throwsUnsupportedError);
    for (final flag in kDocsOriginalRoleSourceOriginUnprovedGates.keys) {
      expect(decoded.toJson()[flag], false);
    }
  });

  test('source envelopes reject roster, history, status and flag drift', () {
    final group = DocsOriginalRoleSourceOriginGroup.fromCase(
      originalRoleFixture('SizeSpec'),
      slot: 0,
    );
    final frozen = _partial(group).toJson();
    for (final mutation in <void Function(Map<String, Object?>)>[
      (data) => data['roles'] = (data['roles']! as List).take(5).toList(),
      (data) => data['roles'] = (data['roles']! as List).reversed.toList(),
      (data) => _firstRole(data)['requestSha256'] = 'f' * 64,
      (data) => _firstRole(data)['sourceLiteral'] = '{"changed":1}',
      (data) => (_firstRole(data)['history']! as Map<String, Object?>)['key'] =
          'foreign',
      (data) => _firstRole(data)['status'] = 'not-attempted',
      (data) => data['platform'] = 'flutter',
      (data) => data['runId'] = 'foreign',
      (data) => data['pairEligible'] = true,
      (data) => data['extra'] = true,
    ]) {
      final data = _copy(frozen);
      mutation(data);
      expect(
        () => DocsOriginalRoleSourceOriginSources.fromJson(
          data,
          expectedGroup: group,
        ),
        throwsFormatException,
      );
    }
  });

  test('group projection reuses field17 order, dependencies and refusals', () {
    final roleCase = originalRoleFixture('SizeSpec');
    final group = DocsOriginalRoleSourceOriginGroup.fromCase(roleCase, slot: 0);
    final projection = DocsOriginalRoleSourceOriginProjection(
      group: group,
      runId: _run,
      platform: 'flutter',
      roles: [
        for (final role in group.roles)
          DocsOriginalRoleSourceOriginRoleProjection(
            role: role,
            sourceSha256: 'a' * 64,
            fields: _fields(role),
          ),
      ],
    );
    final frozen = projection.toJson();
    roleCase.scene.attributes['label'] = 'retired projection owner';
    expect(roleCase.requireCurrent, throwsStateError);
    expect(
      DocsOriginalRoleSourceOriginProjection.fromJson(
        frozen,
        expectedGroup: group,
      ).toJson(),
      frozen,
    );
    expect(projection.roles, hasLength(6));
    expect(projection.roles.first.fields, hasLength(17));
    expect(
      projection
          .roles
          .first
          .fields[PropertyField.borderColor.index]
          .rejectionReason,
      startsWith('SOURCE_FIELD_UNPROVED:'),
    );
    for (final mutation in <void Function(Map<String, Object?>)>[
      (data) => data['roles'] = (data['roles']! as List).reversed.toList(),
      (data) => _firstRole(data)['sourceSha256'] = 'invalid',
      (data) => _firstRole(data)['fields'] = <Object?>[],
      (data) => _roleField(data, 7)['dependencies'] = <Object?>[],
      (data) => _roleField(data, 7)['rejectionReason'] = null,
      (data) => data['scope'] = 'paired',
      (data) => data['sharedCaseAuthenticated'] = true,
    ]) {
      final data = _copy(frozen);
      mutation(data);
      expect(
        () => DocsOriginalRoleSourceOriginProjection.fromJson(
          data,
          expectedGroup: group,
        ),
        throwsFormatException,
      );
    }
  });
}

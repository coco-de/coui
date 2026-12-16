import 'dart:convert';

import 'package:docs_core/internal/preview/selection.dart';
import 'package:test/test.dart';

import '../../src/model/docs_authored_button_declaration.dart';
import '../../src/model/docs_original_role_authored_case.dart';
import '../../src/model/docs_original_role_source_origin_group.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/source/docs_original_button_role.dart';
import '../../src/source/docs_original_button_role_registry.dart';
import '../fixtures/docs_original_button_role_fixture.dart';

// Data/schema tests only. No fixture enrolls a mounted source or proves a pair.
Map<String, Object?> _copy(Map<String, Object?> value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, Object?>();

({
  List<DocsOriginalButtonRoleCase> cases,
  DocsOriginalButtonRoleRegistry registry,
  List<DocsOriginalRoleSourceOriginGroup> groups,
  DocsOriginalRoleAuthoredCaseBook book,
})
_inputs() {
  final cases = [
    originalRoleFixture('SizeSpec'),
    originalRoleFixture('Card'),
    originalRoleFixture('VariantRow', variantName: 'destructive'),
  ];
  final registry = DocsOriginalButtonRoleRegistry(cases: cases);
  final groups = [
    for (final (index, roleCase) in cases.indexed)
      DocsOriginalRoleSourceOriginGroup.fromBindings(
        registry.bindingsForCase(roleCase),
        slot: [0, 10, 80][index],
      ),
  ];
  return (
    cases: cases,
    registry: registry,
    groups: groups,
    book: DocsOriginalRoleAuthoredCaseBook(originalGroups: groups),
  );
}

DocsOriginalRoleAuthoredCaseProjection _projection(
  DocsOriginalRoleAuthoredCase role, {
  Map<String, Object?>? facts,
  int factoryCalls = 1,
}) => DocsOriginalRoleAuthoredCaseProjection(
  authoredCase: role,
  runId: 'model-only-not-a-live-run',
  platform: 'web',
  sourceSha256: 'a' * 64,
  actualSemanticDeclaration: facts ?? role.semanticDeclaration,
  normalSceneFactoryCalls: factoryCalls,
);

void main() {
  test('original tuples and constructor inputs keep six sizes and labels', () {
    final input = _inputs();
    expect(input.book.groups.map((group) => group.slot), [0, 10, 80]);
    expect(input.book.groups.expand((group) => group.roles), hasLength(8));
    for (final (index, group) in input.book.groups.indexed) {
      expect(group.original, same(input.groups[index]));
      expect(group.originalKey, input.cases[index].originalKey);
      for (final binding in input.registry.bindingsForCase(
        input.cases[index],
      )) {
        final role = group.forBinding(binding);
        expect(role.sourceRole, binding.sourceRole);
        expect(role.requestSha256, binding.request.sha256);
        expect(role.declarationSha256, binding.declarationSha256);
      }
    }
    expect(
      input.book.groups.first.roles.map(
        (role) => role.semanticDeclaration['size'],
      ),
      ['xs', 'sm', 'md', 'lg', 'xl', 'xl2'],
    );
    final card = input.book.groups[1].roles.single.semanticDeclaration;
    expect(card['childText'], '저장하기');
    expect(card['size'], 'md');
    expect(card['variant'], 'primary');
    final destructive = input.book.groups.last.roles.single.semanticDeclaration;
    expect(destructive['childText'], '삭제');
    expect(destructive['leadingIconId'], 'lucide:trash-2');
    expect(destructive.keys, hasLength(21));
    expect(destructive['childDeclaredInputs'], isA<Map<String, Object?>>());
    expect(input.book.groups.clear, throwsUnsupportedError);
    expect(input.book.groups.first.roles.clear, throwsUnsupportedError);
  });

  test('equal JSON from foreign actual cases is not the retained input', () {
    final input = _inputs();
    final foreignCase = DocsOriginalButtonRoleCase.fromJson(
      input.cases.first.toJson(),
    );
    final foreignRegistry = DocsOriginalButtonRoleRegistry(
      cases: [foreignCase],
    );
    final foreignGroup = DocsOriginalRoleSourceOriginGroup.fromBindings(
      foreignRegistry.bindingsForCase(foreignCase),
      slot: 0,
    );
    expect(() => input.book.forGroup(foreignGroup), throwsStateError);
    expect(
      () => input.book.groups.first.forBinding(
        foreignRegistry.bindingsForCase(foreignCase).first,
      ),
      throwsStateError,
    );
  });

  test(
    'snapshot rejects group order, role order, unknown data and true gates',
    () {
      final input = _inputs();
      expect(
        () => DocsOriginalRoleAuthoredCaseBook(
          originalGroups: input.groups.reversed.toList(),
        ),
        throwsFormatException,
      );
      final variants = <Map<String, Object?>>[
        _copy(input.book.toJson())..['unknown'] = true,
        _copy(input.book.toJson())..['sharedCaseAuthenticated'] = true,
        _copy(input.book.toJson())..['schemaVersion'] = 1.0,
      ];
      final changedOrder = _copy(input.book.toJson());
      changedOrder['groups'] = (changedOrder['groups']! as List).reversed
          .toList();
      variants.add(changedOrder);
      final changedRole = _copy(input.book.toJson());
      final first = (changedRole['groups']! as List).first as Map;
      first['roles'] = (first['roles'] as List).reversed.toList();
      variants.add(changedRole);
      for (final value in variants) {
        expect(
          () => DocsOriginalRoleAuthoredCaseBook.fromJson(
            value,
            expectedBook: input.book,
          ),
          throwsFormatException,
        );
      }
    },
  );

  test('retiring actual input does not rewrite or revive retained data', () {
    final input = _inputs();
    final before = input.book.toJson();
    final recipe = input.cases.first.roles.first;
    expect(
      () => recipe.requireRequest(
        DocsSurfaceCaptureRequest.fromJson(recipe.request.toJson()),
      ),
      throwsStateError,
    );
    expect(() => input.book.forGroup(input.groups.first), throwsStateError);
    expect(input.book.toJson(), before);
    final historical = DocsOriginalRoleAuthoredCaseBook.fromJson(
      before,
      expectedBook: input.book,
    );
    expect(historical.toJson(), before);
    expect(() => historical.forGroup(input.groups.first), throwsStateError);
    for (final key in kDocsOriginalRoleSourceOriginUnprovedGates.keys) {
      expect(historical.toJson()[key], isFalse);
    }
  });

  test('nested integer-valued doubles cannot replace typed selectors', () {
    final input = _inputs();
    for (final location in [
      'group-schema',
      'source-schema',
      'source-slot',
      'source-role-slot',
      'authored-group-slot',
      'authored-role-slot',
    ]) {
      final data = _copy(input.book.toJson());
      final group = (data['groups']! as List).first as Map;
      final source = group['originalGroup'] as Map;
      final sourceRole = (source['roles'] as List).first as Map;
      final authoredRole = (group['roles'] as List).first as Map;
      switch (location) {
        case 'group-schema':
          group['schemaVersion'] = 1.0;
        case 'source-schema':
          source['schemaVersion'] = 2.0;
        case 'source-slot':
          source['slot'] = 0.0;
        case 'source-role-slot':
          sourceRole['roleSlot'] = 0.0;
        case 'authored-group-slot':
          authoredRole['groupSlot'] = 0.0;
        case 'authored-role-slot':
          authoredRole['roleSlot'] = 0.0;
      }
      expect(
        () => DocsOriginalRoleAuthoredCaseBook.fromJson(
          data,
          expectedBook: input.book,
        ),
        throwsFormatException,
        reason: location,
      );
    }
  });

  test(
    'declarations reject recipes the original plain-text path cannot read',
    () {
      for (final props in [
        {'size': 'unknown'},
        {'shape': 'circle'},
        {'variant': 'unknown'},
        {'enabled': 'false'},
        {'leading': 'unknown'},
        {'trailing': 'trash-2'},
      ]) {
        expect(
          () => docsAuthoredButtonDeclaration(
            PreviewSelection.properties('button', props, 'text'),
          ),
          throwsFormatException,
        );
      }
    },
  );

  test('wrong facts and repeated factories cannot form a projection', () {
    final role = _inputs().book.groups.first.roles.first;
    for (final key in ['childText', 'size', 'leadingIconId']) {
      expect(
        () => _projection(
          role,
          facts: role.semanticDeclaration..[key] = 'changed',
        ),
        throwsStateError,
      );
    }
    for (final count in [0, 2]) {
      expect(
        () => _projection(role, factoryCalls: count),
        throwsFormatException,
      );
    }
  });

  test('factory labels follow each platform actual normal entry', () {
    final input = _inputs();
    expect(
      input.book.groups.map(
        (group) => _projection(group.roles.first).toJson()['normalEntry'],
      ),
      ['renderWebScene', 'renderWebScene', 'buildWebDocsVariantRow'],
    );
    for (final group in input.book.groups) {
      final role = group.roles.first;
      final native = DocsOriginalRoleAuthoredCaseProjection(
        authoredCase: role,
        runId: 'model-only-not-a-live-run',
        platform: 'flutter',
        sourceSha256: 'a' * 64,
        actualSemanticDeclaration: role.semanticDeclaration,
        normalSceneFactoryCalls: 1,
      );
      expect(
        native.toJson()['normalEntry'],
        'NativeDocsSceneFrameMount._mount',
      );
    }
  });

  test('projection freezes input and keeps every authority gate false', () {
    final role = _inputs().book.groups.first.roles.first;
    final facts = role.semanticDeclaration;
    final projection = _projection(role, facts: facts);
    final before = projection.toJson();
    facts['size'] = 'changed';
    expect(projection.toJson(), before);
    expect(
      DocsOriginalRoleAuthoredCaseProjection.fromJson(
        before,
        authoredCase: role,
      ).toJson(),
      before,
    );
    for (final key in kDocsOriginalRoleSourceOriginUnprovedGates.keys) {
      expect(before[key], isFalse);
    }
    expect(before['internalPropsFactoryCalls'], 'unobserved');
  });

  test(
    'projection rejects changed tuple, facts, extra fields or true gates',
    () {
      final role = _inputs().book.groups.first.roles.first;
      final original = _projection(role).toJson();
      for (final change in [
        {'sourceRole': 'replacement-role'},
        {'roleSlot': 1},
        {'groupSlot': 10},
        {'pairEligible': true},
        {'unknown': true},
        {'normalSceneFactoryCalls': 2},
        {
          'semanticDeclaration': role.semanticDeclaration
            ..['childText'] = 'changed',
        },
      ]) {
        expect(
          () => DocsOriginalRoleAuthoredCaseProjection.fromJson(
            {..._copy(original), ...change},
            authoredCase: role,
          ),
          throwsA(anyOf(isA<FormatException>(), isA<StateError>())),
        );
      }
    },
  );

  test(
    'a later failure retains the complete role order and literal prefix',
    () {
      final group = _inputs().book.groups.first;
      final first = _projection(group.roles.first);
      final retained = DocsOriginalRoleAuthoredCaseProjectionGroup(
        group: group,
        runId: first.runId,
        platform: first.platform,
        failure: 'Second actual role read failed.',
        roles: [
          DocsOriginalRoleAuthoredCaseResult(
            authoredCase: group.roles[0],
            status: 'completed',
            projection: first,
          ),
          DocsOriginalRoleAuthoredCaseResult(
            authoredCase: group.roles[1],
            status: 'failed',
            failure: 'Second actual role read failed.',
          ),
          for (final role in group.roles.skip(2))
            DocsOriginalRoleAuthoredCaseResult(
              authoredCase: role,
              status: 'not-attempted',
            ),
        ],
      );
      expect(retained.roles, hasLength(6));
      expect(retained.roles.map((row) => row.status), [
        'completed',
        'failed',
        'not-attempted',
        'not-attempted',
        'not-attempted',
        'not-attempted',
      ]);
      expect(retained.roles.first.projection!.toJson(), first.toJson());
      final data = retained.toJson();
      expect(
        DocsOriginalRoleAuthoredCaseProjectionGroup.fromJson(
          data,
          expectedGroup: group,
        ).toJson(),
        data,
      );
      expect(retained.roles.clear, throwsUnsupportedError);
      for (final key in kDocsOriginalRoleSourceOriginUnprovedGates.keys) {
        expect(data[key], isFalse);
      }
    },
  );

  test('omitted failures, missing suffixes and out-of-order outcomes fail', () {
    final group = _inputs().book.groups.first;
    final prefix = [
      for (final role in group.roles)
        DocsOriginalRoleAuthoredCaseResult(
          authoredCase: role,
          status: 'completed',
          projection: _projection(role),
        ),
    ];
    for (final results in [
      prefix.take(5).toList(),
      prefix.reversed.toList(),
      [
        DocsOriginalRoleAuthoredCaseResult(
          authoredCase: group.roles.first,
          status: 'not-attempted',
        ),
        ...prefix.skip(1),
      ],
    ]) {
      expect(
        () => DocsOriginalRoleAuthoredCaseProjectionGroup(
          group: group,
          runId: 'model-only-not-a-live-run',
          platform: 'web',
          roles: results,
        ),
        throwsFormatException,
      );
    }
    expect(
      () => DocsOriginalRoleAuthoredCaseProjectionGroup(
        group: group,
        runId: 'model-only-not-a-live-run',
        platform: 'web',
        roles: [
          for (final role in group.roles)
            DocsOriginalRoleAuthoredCaseResult(
              authoredCase: role,
              status: 'not-attempted',
            ),
        ],
      ),
      throwsFormatException,
    );
  });

  test('late-failure projection literals decode after input retirement', () {
    final input = _inputs();
    final group = input.book.groups.first;
    final completed = _projection(group.roles[0]);
    final failedRead = _projection(group.roles[1]);
    final retained = DocsOriginalRoleAuthoredCaseProjectionGroup(
      group: group,
      runId: completed.runId,
      platform: completed.platform,
      failure: 'Currentness failed after the second declaration read.',
      roles: [
        DocsOriginalRoleAuthoredCaseResult(
          authoredCase: group.roles[0],
          status: 'completed',
          projection: completed,
        ),
        DocsOriginalRoleAuthoredCaseResult(
          authoredCase: group.roles[1],
          status: 'failed',
          projection: failedRead,
          failure: 'Currentness failed after the second declaration read.',
        ),
        for (final role in group.roles.skip(2))
          DocsOriginalRoleAuthoredCaseResult(
            authoredCase: role,
            status: 'not-attempted',
          ),
      ],
    );
    final data = retained.toJson();
    final recipe = input.cases.first.roles.first;
    expect(
      () => recipe.requireRequest(
        DocsSurfaceCaptureRequest.fromJson(recipe.request.toJson()),
      ),
      throwsStateError,
    );
    final historical = DocsOriginalRoleAuthoredCaseProjectionGroup.fromJson(
      data,
      expectedGroup: group,
    );
    expect(historical.toJson(), data);
    expect(historical.roles[1].projection!.toJson(), failedRead.toJson());
    expect(() => input.book.forGroup(input.groups.first), throwsStateError);
    for (final key in kDocsOriginalRoleSourceOriginUnprovedGates.keys) {
      expect(historical.toJson()[key], isFalse);
    }
  });
}

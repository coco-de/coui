import 'dart:convert';

import 'package:test/test.dart';

import '../../src/source/docs_live_source_control.dart';
import '../../src/source/docs_original_role_source_origin_control.dart';

void main() {
  test('all group selectors retain the closed source-only grammar', () {
    for (final operation in DocsOriginalRoleSourceOriginOperation.values) {
      final runLevel =
          operation == DocsOriginalRoleSourceOriginOperation.open ||
          operation == DocsOriginalRoleSourceOriginOperation.close;
      final command = DocsOriginalRoleSourceOriginCommand(
        operation: operation,
        runId: 'original-role-model',
        originalKey: runLevel ? null : 'unchanged-original-key',
        slot: runLevel ? null : 12,
      );
      expect(
        DocsOriginalRoleSourceOriginCommand.fromJson(command.toJson()).toJson(),
        command.toJson(),
      );
      expect(
        DocsOriginalRoleSourceOriginCommand.fromLiteral(
          jsonEncode(command.toJson()),
        ).toJson(),
        command.toJson(),
      );
      expect(
        () => DocsLiveSourceControlCommand.fromJson(command.toJson()),
        throwsFormatException,
      );
    }
    final legacy = DocsLiveSourceControlCommand(
      operation: DocsLiveSourceControlOperation.open,
      runId: 'legacy',
      originalKey: null,
      slot: null,
    );
    expect(
      () => DocsOriginalRoleSourceOriginCommand.fromJson(legacy.toJson()),
      throwsFormatException,
    );
  });

  test('group selectors reject unknown fields, operations and wrong types', () {
    final command = DocsOriginalRoleSourceOriginCommand(
      operation: DocsOriginalRoleSourceOriginOperation.startGroup,
      runId: 'model',
      originalKey: 'unchanged-original-key',
      slot: 0,
    ).toJson();
    for (final mutation in <void Function(Map<String, Object?>)>[
      (data) => data.remove('slot'),
      (data) => data['slot'] = -1,
      (data) => data['slot'] = 0.0,
      (data) => data['slot'] = 9007199254740992,
      (data) => data['originalKey'] = null,
      (data) => data['originalKey'] = ' ',
      (data) => data['runId'] = '',
      (data) => data['operation'] = 'accept-role',
      (data) => data['operation'] = 'open',
      (data) => data['sourceRole'] = 'caller-selected-role',
      (data) => data['sourceAuthenticated'] = true,
      (data) => data['namespace'] = DocsLiveSourceControlCommand.namespace,
    ]) {
      final changed = Map<String, Object?>.from(command);
      mutation(changed);
      expect(
        () => DocsOriginalRoleSourceOriginCommand.fromJson(changed),
        throwsFormatException,
      );
    }
  });
}

import 'dart:convert';

import 'package:test/test.dart';

import '../../src/source/docs_live_source_control.dart';
import '../../src/source/docs_native_authored_case_control.dart';
import '../../src/source/docs_native_source_origin_control.dart';

void main() {
  for (final operation in DocsNativeAuthoredCaseOperation.values) {
    final command = DocsNativeAuthoredCaseCommand(
      operation: operation,
      runId: 'unit-correlation-only',
      originalKey: 'original20',
      slot: 20,
    );
    test('closed case selector roundtrip ${operation.wireName}', () {
      expect(
        DocsNativeAuthoredCaseCommand.fromLiteral(
          ' ${jsonEncode(command.toJson())} ',
        ).toJson(),
        command.toJson(),
      );
      expect(command.toJson(), hasLength(5));
      expect(
        () => DocsLiveSourceControlCommand.fromJson(command.toJson()),
        throwsFormatException,
      );
      expect(
        () => DocsNativeSourceOriginQuery.fromJson(command.toJson()),
        throwsFormatException,
      );
      for (final key in command.toJson().keys) {
        expect(
          () => DocsNativeAuthoredCaseCommand.fromJson(
            Map.of(command.toJson())..remove(key),
          ),
          throwsFormatException,
        );
      }
      for (final key in [
        'accepted',
        'caseRecord',
        'verifier',
        'path',
        'frameId',
      ]) {
        expect(
          () => DocsNativeAuthoredCaseCommand.fromJson({
            ...command.toJson(),
            key: true,
          }),
          throwsFormatException,
        );
      }
      for (final change in [
        {'slot': null},
        {'slot': true},
        {'slot': -1},
        {'operation': 'accept'},
        {'runId': ''},
        {'originalKey': ' '},
        {'namespace': DocsLiveSourceControlCommand.namespace},
      ]) {
        expect(
          () => DocsNativeAuthoredCaseCommand.fromJson({
            ...command.toJson(),
            ...change,
          }),
          throwsFormatException,
        );
      }
    });
  }
}

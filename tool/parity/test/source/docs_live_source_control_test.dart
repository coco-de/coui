import 'dart:convert';

import 'package:test/test.dart';

import '../../src/source/docs_live_source_control.dart';

Map<String, Object?> _command(String operation) => {
  'namespace': DocsLiveSourceControlCommand.namespace,
  'operation': operation,
  'runId': 'Root-selected-run',
  'originalKey': operation == 'open' || operation == 'close'
      ? null
      : 'original-key',
  'slot': operation == 'open' || operation == 'close' ? null : 20,
};

void main() {
  test('one closed shape roundtrips every operation', () {
    for (final operation in DocsLiveSourceControlOperation.values) {
      final wire = _command(operation.wireName);
      final command = DocsLiveSourceControlCommand.fromJson(wire);
      expect(command.operation, operation);
      expect(command.toJson(), wire);
      expect(
        DocsLiveSourceControlCommand.fromLiteral(jsonEncode(wire)).toJson(),
        wire,
      );
    }
  });

  test('all five keys are required including explicit run nulls', () {
    for (final key in _command('open').keys) {
      final missing = _command('open')..remove(key);
      expect(
        () => DocsLiveSourceControlCommand.fromJson(missing),
        throwsFormatException,
        reason: key,
      );
    }
  });

  test('old shapes, foreign namespace and extra authority fields reject', () {
    for (final extra in ['accepted', 'sourceRecord', 'read', 'callback']) {
      final wire = _command('accept')..[extra] = true;
      expect(
        () => DocsLiveSourceControlCommand.fromJson(wire),
        throwsFormatException,
      );
    }
    expect(
      () => DocsLiveSourceControlCommand.fromJson({
        ..._command('open'),
        'namespace': 'docs-normal-context-v1',
      }),
      throwsFormatException,
    );
    expect(
      () => DocsLiveSourceControlCommand.fromJson({
        'schemaVersion': 1,
        'kind': 'docs-live-source-control-v1',
        'command': 'open',
        'runId': 'Root-selected-run',
      }),
      throwsFormatException,
    );
  });

  test('unknown operation and non-string run reject', () {
    for (final operation in [null, true, 1, '', 'release', 'startCase']) {
      expect(
        () => DocsLiveSourceControlCommand.fromJson({
          ..._command('open'),
          'operation': operation,
        }),
        throwsFormatException,
      );
    }
    for (final run in [null, true, 1, '', <String, Object?>{}]) {
      expect(
        () => DocsLiveSourceControlCommand.fromJson({
          ..._command('open'),
          'runId': run,
        }),
        throwsFormatException,
      );
    }
  });

  test('run commands reject non-null case fields', () {
    for (final operation in ['open', 'close']) {
      for (final changed in [
        {'originalKey': 'original-key'},
        {'slot': 0},
      ]) {
        expect(
          () => DocsLiveSourceControlCommand.fromJson({
            ..._command(operation),
            ...changed,
          }),
          throwsFormatException,
        );
      }
    }
  });

  test('case commands require an original key and a safe roster ordinal', () {
    for (final operation in ['start-case', 'accept', 'abort']) {
      for (final key in [null, true, 1, '']) {
        expect(
          () => DocsLiveSourceControlCommand.fromJson({
            ..._command(operation),
            'originalKey': key,
          }),
          throwsFormatException,
        );
      }
      for (final slot in [null, true, '20', -1, 0.5, 9007199254740992]) {
        expect(
          () => DocsLiveSourceControlCommand.fromJson({
            ..._command(operation),
            'slot': slot,
          }),
          throwsFormatException,
        );
      }
    }
  });

  test('decoded command retains values when the input map changes', () {
    final original = _command('accept');
    final command = DocsLiveSourceControlCommand.fromJson(original);
    original
      ..['runId'] = 'foreign-run'
      ..['originalKey'] = 'foreign-key'
      ..['slot'] = 0;
    expect(command.runId, 'Root-selected-run');
    expect(command.originalKey, 'original-key');
    expect(command.slot, 20);
  });

  test('wire key order and whitespace have no authorization meaning', () {
    final command = DocsLiveSourceControlCommand.fromLiteral('''
      {"slot":20,"originalKey":"original-key","runId":"Root-selected-run",
       "operation":"accept","namespace":"docs-live-source-control-v1"}
    ''');
    expect(command.toJson(), _command('accept'));
  });
}

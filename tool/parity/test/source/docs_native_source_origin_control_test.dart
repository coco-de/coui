import 'dart:convert';

import 'package:test/test.dart';

import '../../src/source/docs_live_source_control.dart';
import '../../src/source/docs_native_source_origin_control.dart';

void main() {
  final query = DocsNativeSourceOriginQuery(
    runId: 'unit-data',
    originalKey: 'original20',
    slot: 20,
  );
  test('query-only Native selector has exactly five data fields', () {
    expect(
      DocsNativeSourceOriginQuery.fromLiteral(
        '  ${jsonEncode(query.toJson())}  ',
      ).toJson(),
      query.toJson(),
    );
    expect(query.toJson(), hasLength(5));
  });
  test('v1 rejects the sibling query and sibling rejects every v1 opcode', () {
    expect(
      () => DocsLiveSourceControlCommand.fromJson(query.toJson()),
      throwsFormatException,
    );
    for (final operation in DocsLiveSourceControlOperation.values) {
      expect(
        () => DocsNativeSourceOriginQuery.fromJson({
          ...query.toJson(),
          'operation': operation.wireName,
        }),
        throwsFormatException,
      );
    }
  });
  test('query cannot nominate a verifier, record or accepted flag', () {
    for (final extra in ['record', 'verifier', 'accepted', 'stored', 'path']) {
      expect(
        () => DocsNativeSourceOriginQuery.fromJson({
          ...query.toJson(),
          extra: true,
        }),
        throwsFormatException,
      );
    }
    for (final key in query.toJson().keys) {
      final value = Map<String, Object?>.of(query.toJson())..remove(key);
      expect(
        () => DocsNativeSourceOriginQuery.fromJson(value),
        throwsFormatException,
      );
    }
  });
  test(
    'query selector rejects missing ordinal, empty strings '
    'and foreign namespace',
    () {
      for (final value in [
        {...query.toJson(), 'slot': null},
        {...query.toJson(), 'slot': true},
        {...query.toJson(), 'slot': -1},
        {...query.toJson(), 'runId': ' '},
        {...query.toJson(), 'originalKey': ''},
        {
          ...query.toJson(),
          'namespace': DocsLiveSourceControlCommand.namespace,
        },
      ]) {
        expect(
          () => DocsNativeSourceOriginQuery.fromJson(value),
          throwsFormatException,
        );
      }
    },
  );
}

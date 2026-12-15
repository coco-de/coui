import 'dart:convert';

import 'package:test/test.dart';

import '../../src/model/docs_original_button_role_batch.dart';
import '../../src/model/docs_original_button_role_capture.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_original_button_role.dart';
import '../fixtures/docs_original_button_role_fixture.dart';

// Pure transport fixtures, never real capture or original-source qualification.
List<DocsOriginalButtonRoleCase> _cases() => [
  for (final tag in ['SizeSpec', 'Card', 'VariantRow'])
    for (final name
        in tag == 'VariantRow'
            ? kOriginalButtonVariantRowReferences.keys
            : ['primary'])
      for (final theme in ['light', 'dark'])
        for (final style in [
          'defaultStyle',
          'liquidGlass',
          'neoBrutalism',
          'claymorphism',
          'neumorphism',
        ])
          originalRoleFixture(
            tag,
            theme: theme,
            style: style,
            variantName: name,
          ),
];

String _bookSha(List<DocsOriginalButtonRoleCase> cases) =>
    docsSurfaceBytesSha256(
      utf8.encode(
        jsonEncode([
          for (final roleCase in cases) roleCase.toJson(),
        ]),
      ),
    );

DocsOriginalButtonRoleBatchRange _range(
  List<DocsOriginalButtonRoleCase> cases,
  int start, {
  String? bookSha,
}) => DocsOriginalButtonRoleBatchRange(
  fullCases: cases,
  fullCaseBookByteSha256: bookSha ?? _bookSha(cases),
  originalManifestByteSha256: kOriginalButtonRoleManifestByteSha256,
  sourceHead: 'a' * 40,
  sourceTree: 'b' * 40,
  startInclusive: start,
  endExclusive: start + 30,
);

List<Object?> _rows(
  List<DocsOriginalButtonRoleCase> cases,
  int start, {
  int count = 30,
  String platform = 'web',
}) => [
  for (final roleCase in cases.sublist(start, start + count))
    DocsOriginalButtonRoleCapture.complete(
      roleCase: roleCase,
      platform: platform,
      records: {
        for (final role in roleCase.roles)
          role.role: modelRoleRecord(
            role,
            platform,
            values: {PropertyField.widthPx: 123.25},
          ),
      },
    ).toJson(),
];

List<int> _bytes(Object value) => utf8.encode(jsonEncode(value));

DocsOriginalButtonRoleCaptureBatch _batch(
  List<DocsOriginalButtonRoleCase> cases,
  int start, {
  int count = 30,
  String platform = 'web',
  String terminal = 'completed',
  String? failure,
  String? bookSha,
}) => DocsOriginalButtonRoleCaptureBatch(
  range: _range(cases, start, bookSha: bookSha),
  platform: platform,
  terminal: terminal,
  failure: failure,
  captureBytes: _bytes(_rows(cases, start, count: count, platform: platform)),
  captureFileMode: '0o644',
);

DocsOriginalButtonRoleCaptureBatch _decode(
  List<DocsOriginalButtonRoleCase> cases,
  Object? metadata,
  List<int> bytes, {
  String mode = '0o644',
}) => DocsOriginalButtonRoleCaptureBatch.fromJson(
  metadata,
  fullCases: cases,
  fullCaseBookByteSha256: _bookSha(cases),
  originalManifestByteSha256: kOriginalButtonRoleManifestByteSha256,
  sourceHead: 'a' * 40,
  sourceTree: 'b' * 40,
  platform: 'web',
  captureBytes: bytes,
  captureFileMode: mode,
);

List<Object?> _aggregate(
  List<DocsOriginalButtonRoleCase> cases,
  List<DocsOriginalButtonRoleCaptureBatch> batches,
) => aggregateDocsOriginalButtonRoleBatches(
  fullCases: cases,
  fullCaseBookByteSha256: _bookSha(cases),
  originalManifestByteSha256: kOriginalButtonRoleManifestByteSha256,
  sourceHead: 'a' * 40,
  sourceTree: 'b' * 40,
  platform: 'web',
  batches: batches,
);

Map<String, Object?> _copy(Object value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, Object?>();

void main() {
  test('no batch flags preserve legacy2/primary10/original20/30/90', () {
    final all = _cases();
    for (final cases in [
      [all[0], all[10]],
      all.sublist(20, 30),
      all.take(20).toList(),
      all.take(30).toList(),
      all,
    ]) {
      expect(
        DocsOriginalButtonRoleBatchRange.optional(
          start: null,
          end: null,
          fullCases: cases,
          fullCaseBookByteSha256: _bookSha(cases),
          originalManifestByteSha256: kOriginalButtonRoleManifestByteSha256,
          sourceHead: 'a' * 40,
          sourceTree: 'b' * 40,
        ),
        isNull,
      );
    }
  });

  test('paired endpoints are strict aligned half-open original30 windows', () {
    final cases = _cases();
    for (final start in [0, 30, 60]) {
      final range = _range(cases, start);
      expect(range.globalIndices, List.generate(30, (i) => start + i));
      expect(range.toJson()['expectedEntryCount'], 30);
      expect(range.toJson()['fullOriginalEntryCount'], 90);
    }
    for (final endpoints in <(String?, String?)>[
      ('0', null),
      (null, '30'),
      ('00', '30'),
      ('-1', '29'),
      ('1', '31'),
      ('0', '29'),
      ('0', '60'),
      ('90', '120'),
    ]) {
      expect(
        () => DocsOriginalButtonRoleBatchRange.optional(
          start: endpoints.$1,
          end: endpoints.$2,
          fullCases: cases,
          fullCaseBookByteSha256: _bookSha(cases),
          originalManifestByteSha256: kOriginalButtonRoleManifestByteSha256,
          sourceHead: 'a' * 40,
          sourceTree: 'b' * 40,
        ),
        throwsFormatException,
      );
    }
  });

  test('full90 validation rejects invalid unselected tail and wrong epoch', () {
    final cases = _cases();
    final changed = [...cases]..[89] = cases[79];
    expect(() => _range(changed, 0), throwsFormatException);
    expect(() => _range(cases.take(30).toList(), 0), throwsFormatException);
    for (final axis in ['head', 'tree', 'manifest']) {
      expect(
        () => DocsOriginalButtonRoleBatchRange(
          fullCases: cases,
          fullCaseBookByteSha256: _bookSha(cases),
          originalManifestByteSha256: axis == 'manifest'
              ? 'c' * 64
              : kOriginalButtonRoleManifestByteSha256,
          sourceHead: (axis == 'head' ? 'c' : 'a') * 40,
          sourceTree: (axis == 'tree' ? 'c' : 'b') * 40,
          startInclusive: 0,
          endExclusive: 30,
        ),
        throwsFormatException,
      );
    }
  });

  test('partial and late-failed history is retained and cannot aggregate', () {
    final cases = _cases();
    final partial = _batch(
      cases,
      0,
      count: 7,
      terminal: 'failed',
      failure: 'Actual entry stopped.',
    );
    expect(partial.captureRows, hasLength(7));
    expect(partial.toJson()['capturedGlobalIndices'], [0, 1, 2, 3, 4, 5, 6]);
    expect(partial.toJson()['capturedEntryCount'], 7);
    expect(() => _batch(cases, 0, count: 7), throwsFormatException);
    final late = _batch(
      cases,
      0,
      terminal: 'failed',
      failure: 'Late currentness check failed after all records.',
    );
    expect(late.captureRows, _rows(cases, 0));
    for (final first in [partial, late]) {
      expect(
        () => _aggregate(cases, [first, _batch(cases, 30), _batch(cases, 60)]),
        throwsFormatException,
      );
    }
  });

  test('closed metadata binds ranges, bytes, modes and actual indices', () {
    final cases = _cases();
    final batch = _batch(cases, 30);
    final bytes = _bytes(_rows(cases, 30));
    expect(_decode(cases, batch.toJson(), bytes).toJson(), batch.toJson());
    for (final mutation in [
      'missing',
      'extra',
      'count',
      'indices',
      'keys',
      'head',
      'tree',
      'book',
      'range',
      'flag',
      'file',
    ]) {
      final meta = _copy(batch.toJson());
      final range = meta['range']! as Map;
      switch (mutation) {
        case 'missing':
          meta.remove('failure');
        case 'extra':
          meta['extra'] = true;
        case 'count':
          meta['capturedEntryCount'] = 29;
        case 'indices':
          (meta['capturedGlobalIndices']! as List)[0] = 0;
        case 'keys':
          (meta['capturedOriginalEntryKeys']! as List)[0] = 'foreign';
        case 'head':
          range['sourceHead'] = 'c' * 40;
        case 'tree':
          range['sourceTree'] = 'c' * 40;
        case 'book':
          range['fullCaseBookByteSha256'] = 'c' * 64;
        case 'range':
          range['startInclusive'] = 0;
        case 'flag':
          meta['sourceAuthenticated'] = true;
        case 'file':
          (meta['capturesRef']! as Map)['fileName'] = '../other.json';
      }
      expect(
        () => _decode(cases, meta, bytes),
        throwsFormatException,
        reason: mutation,
      );
    }
    expect(
      () => _decode(cases, batch.toJson(), [...bytes, 32]),
      throwsFormatException,
    );
    expect(
      () => _decode(cases, batch.toJson(), bytes, mode: '0o600'),
      throwsFormatException,
    );
    expect(
      () => _decode(cases, batch.toJson(), _bytes(_rows(cases, 0))),
      throwsFormatException,
    );
  });

  test('valid read events cannot assert batch source authority', () {
    final cases = _cases();
    final role = cases.first.roles.first;
    final record = role.request.sampled(
      platform: 'web',
      values: {},
      unproved: {
        for (final field in PropertyField.values) field: 'Unavailable.',
      },
      raw: {'unitFixtureOnly': true},
      ownerEvidence: {...role.declaration(), 'sourceAuthenticated': true},
      actualPhase: 'model-fixture-only',
    );
    final rows = _rows(cases, 0);
    final capture = rows.first! as Map;
    final first = (capture['records']! as List).first as Map;
    first['record'] = record.toJson();
    expect(
      () => DocsOriginalButtonRoleCaptureBatch(
        range: _range(cases, 0),
        platform: 'web',
        terminal: 'completed',
        failure: null,
        captureBytes: _bytes(rows),
        captureFileMode: '0o644',
      ),
      throwsFormatException,
    );
  });

  test('missing/overlap/duplicate/epoch/platform batches reject', () {
    final cases = _cases();
    final first = _batch(cases, 0);
    final middle = _batch(cases, 30);
    final last = _batch(cases, 60);
    for (final batches in [
      [first, last],
      [first, first, last],
      [middle, middle, last],
      [first, middle, _batch(cases, 60, bookSha: 'c' * 64)],
      [first, middle, _batch(cases, 60, platform: 'flutter')],
    ]) {
      expect(() => _aggregate(cases, batches), throwsFormatException);
    }
  });

  test('complete data keeps original order and all17 unknowns', () {
    final cases = _cases();
    final allRows = [
      for (final start in [0, 30, 60]) ..._rows(cases, start),
    ];
    final result = _aggregate(cases, [
      for (final start in [60, 0, 30]) _batch(cases, start),
    ]);
    expect(jsonEncode(result), jsonEncode(allRows));
    expect(result, hasLength(90));
    var fields = 0;
    var observed = 0;
    var unknown = 0;
    for (final value in result) {
      final capture = value! as Map;
      for (final row in capture['records']! as List) {
        final record = (row as Map)['record']! as Map;
        final observation = record['observation']! as Map;
        final statuses = observation['fields']! as List;
        expect(statuses, hasLength(17));
        for (final status in statuses) {
          fields++;
          final field = status as Map;
          if (field['status'] == 'observed') {
            observed++;
          } else {
            expect(field['status'], 'unproved');
            expect(field['reason'], isNotEmpty);
            unknown++;
          }
        }
      }
    }
    expect(fields, 2380);
    expect(observed, 140);
    expect(unknown, 2240);
  });
}

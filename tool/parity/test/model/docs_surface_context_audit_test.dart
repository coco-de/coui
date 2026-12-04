import 'dart:convert';

import 'package:test/test.dart';

import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_context_audit.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/property_field.dart';
import '../fixtures/docs_surface_capture_fixture.dart';

// These are data-integrity tests. Synthetic facts establish no source proof.
Map<String, Object?> _copy(Object? value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, Object?>();

DocsSurfaceCaptureRecord _sample(
  DocsSurfaceCaptureRequest request, {
  String phase = 'synthetic-read',
}) => request.sampled(
  platform: 'web',
  values: {PropertyField.widthPx: 10.0},
  unproved: {
    for (final field in PropertyField.values)
      if (field != PropertyField.widthPx) field: 'Synthetic unavailable role',
  },
  raw: {'width': 10.0},
  ownerEvidence: {'origin': 'synthetic-test-only'},
  actualPhase: phase,
);

DocsSurfaceContextFacts _facts() => DocsSurfaceContextFacts(
  platform: 'web',
  origin: 'synthetic-retained-role-read',
  facts: {
    'viewport': {'width': 800.0},
    'diagnosticBoolean': true,
  },
  checkpoint: {'observerGeneration': null, 'frameRelation': null},
  limitations: ['Not an actual browser execution'],
);

DocsSurfaceContextAuditRow _row(
  DocsSurfaceCaptureRequest request,
  DocsSurfaceCaptureRecord record,
) => DocsSurfaceContextAuditRow(
  request: request,
  sourceRecord: record,
  platform: 'web',
  status: DocsContextAuditStatus.sampled,
  context: _facts(),
  reason: null,
);

void main() {
  final request = syntheticCaptureRequest();
  final record = _sample(request);
  final requests = DocsSurfaceCaptureBook(
    manifestSha256: 'e' * 64,
    captureId: 'synthetic-capture',
    requests: [
      request,
      syntheticCaptureRequest(theme: ParityTheme.dark),
    ],
  );

  test(
    'finite/unbounded bounds retain exact large double without infinity',
    () {
      for (final value in [0.0, 1.25, 1e200, double.maxFinite]) {
        final wire = DocsContextBound.finite(value).toJson();
        expect(wire['valueDecimal'], value.toString());
        expect(DocsContextBound.fromJson(wire).toJson(), wire);
      }
      expect(
        DocsContextBound.fromJson({'kind': 'unbounded'}).toJson(),
        {'kind': 'unbounded'},
      );
      for (final value in [-1.0, double.nan, double.infinity]) {
        expect(() => DocsContextBound.finite(value), throwsFormatException);
      }
      for (final wire in [
        {'kind': 'finite', 'valueDecimal': 'Infinity'},
        {'kind': 'finite', 'valueDecimal': '1'},
        {'kind': 'unbounded', 'valueDecimal': null},
      ]) {
        expect(() => DocsContextBound.fromJson(wire), throwsFormatException);
      }
    },
  );

  test('raw facts freeze nested structural maps and every returned copy', () {
    final nested = <Object?, Object?>{
      'values': <Object?>[1.0, null],
    };
    final facts = DocsSurfaceContextFacts(
      platform: 'flutter',
      origin: 'synthetic',
      facts: {'nested': nested},
      checkpoint: {},
      limitations: [],
    );
    (nested['values']! as List)[0] = 99;
    final wire = facts.toJson();
    final values = ((wire['facts']! as Map)['nested'] as Map)['values'] as List;
    expect(values.first, 1.0);
    values[0] = 123;
    expect(
      (((facts.toJson()['facts']! as Map)['nested'] as Map)['values'] as List)
          .first,
      1.0,
    );
  });

  test('generic facts reject non-JSON/non-string/nonfinite/unsafe numbers', () {
    for (final value in [
      <Object?, Object?>{1: 'foreign'},
      Object(),
      double.nan,
      double.infinity,
      9007199254740992,
    ]) {
      expect(
        () => DocsSurfaceContextFacts(
          platform: 'web',
          origin: 'synthetic',
          facts: {'bad': value},
          checkpoint: {},
          limitations: [],
        ),
        throwsFormatException,
      );
    }
  });

  test('all17 source references are derived without source authentication', () {
    final row = _row(request, record);
    final wire = row.toJson();
    expect(wire['sourceAuthenticated'], false);
    expect(wire['pairEligible'], false);
    expect(wire['sourceReadStatus'], 'sampled');
    expect(wire['contextAvailability'], 'available');
    expect(wire['requestValueSha256'], request.sha256);
    expect(
      wire['readEventValueSha256'],
      docsSurfaceJsonSha256(record.readEvent),
    );
    final fields = wire['fields']! as List;
    expect(fields, hasLength(17));
    for (final field in PropertyField.values) {
      final value = fields[field.index] as Map;
      expect(value['field'], field.name);
      expect(value['sourceAuthenticated'], false);
      expect(value['pairEligible'], false);
      expect(
        value['blockers'],
        contains('SOURCE_AUTHENTICATION_NOT_IMPLEMENTED'),
      );
      expect(
        (value['sourceObservationReference'] as Map)['pointer'],
        '/observation/fields/${field.index}',
      );
    }
    expect(
      DocsSurfaceContextAuditRow.fromJson(
        wire,
        request: request,
        sourceRecord: record,
      ).toJson(),
      wire,
    );
    expect(record.observation.localEvidence.frameId, null);
    expect(record.observation.localEvidence.sourceProofId, null);
  });

  test('audit does not turn generic booleans into trusted proof', () {
    final row = _row(request, record).toJson();
    expect(
      ((row['context']! as Map)['facts'] as Map)['diagnosticBoolean'],
      true,
    );
    expect(row['sourceAuthenticated'], false);
    expect(row['pairEligible'], false);
  });

  test('foreign source/request/event and reordered fields reject', () {
    final original = _row(request, record).toJson();
    final mutations = <Map<String, Object?>>[
      _copy(original)..['requestValueSha256'] = 'f' * 64,
    ];
    final foreignSource = _copy(original);
    (foreignSource['sourceIdentity']! as Map)['sourceHead'] = 'f' * 40;
    mutations
      ..add(foreignSource)
      ..add(_copy(original)..['readEventValueSha256'] = 'f' * 64);
    final reordered = _copy(original);
    final fields = reordered['fields']! as List;
    final first = fields[0];
    fields[0] = fields[1];
    fields[1] = first;
    mutations.add(reordered);
    for (final value in mutations) {
      expect(
        () => DocsSurfaceContextAuditRow.fromJson(
          value,
          request: request,
          sourceRecord: record,
        ),
        throwsFormatException,
      );
    }
    expect(
      () => DocsSurfaceContextAuditRow.fromJson(
        original,
        request: request,
        sourceRecord: _sample(request, phase: 'foreign'),
      ),
      throwsFormatException,
    );
    final foreignRequestWire = _copy(request.toJson());
    (foreignRequestWire['identity']! as Map)['sourceTree'] = 'f' * 40;
    final foreignRequest = DocsSurfaceCaptureRequest.fromJson(
      foreignRequestWire,
    );
    expect(
      () => DocsSurfaceContextAuditRow.fromJson(
        original,
        request: foreignRequest,
        sourceRecord: record,
      ),
      throwsFormatException,
    );
  });

  test('later caller mutations cannot change held references or blockers', () {
    final blockers = <String>['Synthetic context correspondence unavailable'];
    final row = DocsSurfaceContextAuditRow(
      request: request,
      sourceRecord: record,
      platform: 'web',
      status: DocsContextAuditStatus.sampled,
      context: _facts(),
      reason: null,
      additionalBlockers: {PropertyField.widthPx: blockers},
    );
    final before = row.toJson();
    blockers[0] = 'Foreign replacement';
    final returned = row.toJson();
    final field =
        (returned['fields']! as List)[PropertyField.widthPx.index] as Map;
    (field['diagnosticBlockers']! as List).clear();
    (field['sourceObservationReference']! as Map)['pointer'] = '/foreign';
    expect(row.toJson(), before);
  });

  test('closed versions/shapes reject forged proof and missing fields', () {
    final original = _row(request, record).toJson();
    for (final key in ['sourceAuthenticated', 'pairEligible']) {
      final wire = _copy(original)..[key] = true;
      expect(
        () => DocsSurfaceContextAuditRow.fromJson(
          wire,
          request: request,
          sourceRecord: record,
        ),
        throwsFormatException,
      );
    }
    for (final mutation in [
      _copy(original)..['schemaVersion'] = 1.0,
      _copy(original)..['foreign'] = false,
      _copy(original)..remove('sourceIdentity'),
    ]) {
      expect(
        () => DocsSurfaceContextAuditRow.fromJson(
          mutation,
          request: request,
          sourceRecord: record,
        ),
        throwsFormatException,
      );
    }
    final missingField = _copy(original);
    (missingField['fields']! as List).removeLast();
    expect(
      () => DocsSurfaceContextAuditRow.fromJson(
        missingField,
        request: request,
        sourceRecord: record,
      ),
      throwsFormatException,
    );
    final forgedField = _copy(original);
    ((forgedField['fields']! as List).first as Map)['pairEligible'] = true;
    expect(
      () => DocsSurfaceContextAuditRow.fromJson(
        forgedField,
        request: request,
        sourceRecord: record,
      ),
      throwsFormatException,
    );
  });

  test('read without new context remains sampled with an explicit blocker', () {
    final row = DocsSurfaceContextAuditRow(
      request: request,
      sourceRecord: record,
      platform: 'web',
      status: DocsContextAuditStatus.sampled,
      context: null,
      reason: 'Context instrument not available in this actual read',
    ).toJson();
    expect(row['sourceReadStatus'], 'sampled');
    expect(row['contextAvailability'], 'unavailable');
    expect(row['readEventValueSha256'], isNotNull);
    expect(
      ((row['fields']! as List).first as Map)['blockers'],
      contains('ACTUAL_CONTEXT_UNAVAILABLE'),
    );
  });

  test('sampled event cannot be erased as unsupported or wrong platform', () {
    expect(
      () => DocsSurfaceContextAuditRow(
        request: request,
        sourceRecord: record,
        platform: 'web',
        status: DocsContextAuditStatus.unsupported,
        context: null,
        reason: 'Would erase a read',
      ),
      throwsFormatException,
    );
    expect(
      () => DocsSurfaceContextAuditRow(
        request: request,
        sourceRecord: record,
        platform: 'flutter',
        status: DocsContextAuditStatus.sampled,
        context: null,
        reason: 'Foreign',
      ),
      throwsFormatException,
    );
  });

  test(
    'partial roster retains all original rows/fields and rejects omissions',
    () {
      final dark = requests.requests.last;
      final absent = DocsSurfaceContextAuditRow(
        request: dark,
        sourceRecord: null,
        platform: 'web',
        status: DocsContextAuditStatus.unattempted,
        context: null,
        reason: 'Actual run stopped before this row',
      );
      final rows = [_row(request, record), absent];
      final audit = DocsSurfaceContextAuditBook(
        requests: requests,
        platform: 'web',
        rows: rows,
      );
      expect(audit.rows.map((r) => r.key), requests.requests.map((r) => r.key));
      expect(absent.toJson()['fields']! as List, hasLength(17));
      expect(
        DocsSurfaceContextAuditBook.fromJson(
          audit.toJson(),
          requests: requests,
          sourceRecords: {request.key: record},
        ).toJson(),
        audit.toJson(),
      );
      for (final invalid in [
        rows.reversed,
        rows.take(1),
        [rows.first, rows.first],
      ]) {
        expect(
          () => DocsSurfaceContextAuditBook(
            requests: requests,
            platform: 'web',
            rows: invalid,
          ),
          throwsFormatException,
        );
      }
      final wire = audit.toJson()..['sourceAuthenticated'] = true;
      expect(
        () => DocsSurfaceContextAuditBook.fromJson(
          wire,
          requests: requests,
          sourceRecords: {request.key: record},
        ),
        throwsFormatException,
      );
    },
  );
}

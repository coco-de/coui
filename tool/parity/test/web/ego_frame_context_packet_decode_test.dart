import 'dart:convert';

import 'package:test/test.dart';

import '../../src/model/docs_measurement_frame_context_request.dart';
import '../../src/model/docs_surface_context_audit.dart';
import '../../src/model/property_field.dart';
import '../../src/web/ego_docs_measurement_frame_context_backend.dart';
import '../model/docs_measurement_frame_test.dart'
    as fixture
    show cohort, frameBook;

// Synthetic finite wire values only, not an actual mounted/browser source read.
({DocsMeasurementFrameContextRequest request, Map<String, Object?> envelope})
_input({bool contextAvailable = false}) {
  final cohort = fixture.cohort();
  final book = DocsMeasurementFrameContextBook(
    frameBook: fixture.frameBook(cohort),
    originalEntries: cohort.entries,
    actualManifestSha256: 'e' * 64,
    captureId: 'SYNTHETIC-decode',
  );
  final request = book.requests.first;
  final source = request.surfaceRequest.sampled(
    platform: 'web',
    values: {PropertyField.fontSizePx: 16.25},
    unproved: {
      for (final field in PropertyField.values)
        if (field != PropertyField.fontSizePx)
          field: 'Synthetic unproved channel.',
    },
    raw: {'synthetic': true},
    ownerEvidence: {'synthetic': true},
    actualPhase: 'synthetic-decoder-control',
  );
  final audit = request.audit(
    platform: 'web',
    sourceRecord: source,
    context: contextAvailable
        ? DocsSurfaceContextFacts(
            platform: 'web',
            origin: 'synthetic-only',
            facts: {},
            checkpoint: {},
            limitations: ['No actual browser/source proof.'],
          )
        : null,
    status: DocsContextAuditStatus.sampled,
    reason: contextAvailable ? null : 'Synthetic unavailable context.',
  );
  return (
    request: request,
    envelope: {
      'schemaVersion': 1,
      'sourceRecord': source.toJson(),
      'audit': audit.toJson(),
      'error': null,
    },
  );
}

void main() {
  test('unchanged DTO decode preserves full17 historical references', () {
    final input = _input();
    final literal = ' ${jsonEncode(input.envelope)}\n';
    final decoded = decodeWebFrameContextLiteral(
      literal,
      request: input.request,
    )!;
    expect(decoded.sourceRecord.toJson(), input.envelope['sourceRecord']);
    expect(decoded.audit.toJson(), input.envelope['audit']);
    expect(decoded.audit.toJson()['fields'], hasLength(17));
    expect(decoded.audit.toJson()['sourceReadStatus'], 'sampled');
    expect(decoded.audit.toJson()['contextAvailability'], 'unavailable');
    expect(decoded.audit.toJson()['sourceAuthenticated'], false);
    expect(decoded.audit.toJson()['pairEligible'], false);
  });

  test('concurrent client error cannot erase previously available context', () {
    final input = _input(contextAvailable: true);
    input.envelope['error'] = 'actual later currentness error';
    final decoded = decodeWebFrameContextLiteral(
      jsonEncode(input.envelope),
      request: input.request,
    )!;
    expect(decoded.audit.toJson()['contextAvailability'], 'available');
    expect(decoded.sourceRecord.readEvent, isNotNull);
    expect(decoded.audit.toJson()['pairEligible'], false);
  });

  test('actual pre-source error has no fabricated completed record', () {
    final input = _input();
    expect(
      decodeWebFrameContextLiteral(
        jsonEncode({
          'schemaVersion': 1,
          'sourceRecord': null,
          'audit': null,
          'error': 'actual source guard error',
        }),
        request: input.request,
      ),
      isNull,
    );
    expect(
      () => decodeWebFrameContextLiteral(
        jsonEncode({
          'schemaVersion': 1,
          'sourceRecord': null,
          'audit': null,
          'error': null,
        }),
        request: input.request,
      ),
      throwsFormatException,
    );
  });

  test('unknown envelope fields and forged source/auth references reject', () {
    final input = _input();
    for (final change in ['extra', 'missing', 'flag', 'reference']) {
      final value = (jsonDecode(jsonEncode(input.envelope)) as Map)
          .cast<String, Object?>();
      switch (change) {
        case 'extra':
          value['validator'] = true;
        case 'missing':
          value.remove('audit');
        case 'flag':
          (value['audit']! as Map)['sourceAuthenticated'] = true;
        case 'reference':
          (value['audit']! as Map)['sourceRecordValueSha256'] = 'f' * 64;
      }
      expect(
        () => decodeWebFrameContextLiteral(
          jsonEncode(value),
          request: input.request,
        ),
        throwsFormatException,
        reason: change,
      );
    }
  });
}

import 'dart:convert';

import 'package:test/test.dart';

import '../../src/model/docs_surface_context_audit.dart';
import '../../src/model/property_field.dart';
import '../../src/web/docs_context_read.dart';
import '../../src/web/docs_context_request_head.dart';
import '../fixtures/docs_surface_capture_fixture.dart';

// Synthetic data-integrity controls, not actual browser/source authentication.
void main() {
  final request = syntheticCaptureRequest();
  final record = request.sampled(
    platform: 'web',
    values: {PropertyField.widthPx: 10.0},
    unproved: {
      for (final field in PropertyField.values)
        if (field != PropertyField.widthPx) field: 'Synthetic unavailable role',
    },
    raw: {'width': 10.0},
    ownerEvidence: {'origin': 'synthetic-only'},
    actualPhase: 'synthetic-read',
  );
  Map<String, Object?> wire() => {
    'schemaVersion': 1,
    'requestValueSha256': request.sha256,
    'sourceRecord': jsonDecode(jsonEncode(record.toJson())),
    'reason': null,
    'context': DocsSurfaceContextFacts(
      platform: 'web',
      origin: 'synthetic-data-only',
      facts: {
        'rect': {'kind': 'finite', 'valueDecimal': '10.0'},
      },
      checkpoint: {'observerGeneration': null},
      limitations: ['No actual browser execution'],
    ).toJson(),
  };

  test('closed durable read links the exact original sampled record', () {
    final data = jsonDecode(jsonEncode(wire()));
    final facts = validateDocsContextRead(
      data,
      request: request,
      sourceRecord: record,
    );
    expect(facts.context!.platform, 'web');
    expect(facts.context!.toJson()['origin'], 'synthetic-data-only');
    expect(facts.reason, null);
  });

  test('context-only failure retains the exact successful source read', () {
    final packet = wire()
      ..['context'] = null
      ..['reason'] = 'Actual separate context collector failed';
    final outcome = validateDocsContextRead(
      packet,
      request: request,
      sourceRecord: record,
    );
    expect(outcome.context, null);
    expect(outcome.reason, contains('context collector failed'));
    final retained = validateDocsContextSourceRead({
      'schemaVersion': 1,
      'requestValueSha256': request.sha256,
      'sourceRecord': record.toJson(),
    }, request: request);
    expect(retained.toJson(), record.toJson());
  });

  test('unknown keys, wrong versions and request swaps reject', () {
    for (final data in [
      wire()..['unknown'] = true,
      wire()..['schemaVersion'] = true,
      wire()..['schemaVersion'] = 2,
      wire()..['requestValueSha256'] = 'f' * 64,
    ]) {
      expect(
        () => validateDocsContextRead(
          data,
          request: request,
          sourceRecord: record,
        ),
        throwsFormatException,
      );
    }
  });

  test('unread, changed-event and foreign-platform records reject', () {
    final changed = wire();
    final source = changed['sourceRecord']! as Map;
    (source['readEvent']! as Map)['actualPhase'] = 'foreign-phase';
    final unread = wire()
      ..['sourceRecord'] = request
          .unproved(
            platform: 'web',
            reason: 'Synthetic unattempted read',
          )
          .toJson();
    final foreign = wire();
    (foreign['context']! as Map)['platform'] = 'flutter';
    for (final data in [changed, unread, foreign]) {
      expect(
        () => validateDocsContextRead(
          data,
          request: request,
          sourceRecord: record,
        ),
        throwsFormatException,
      );
    }
  });

  test('opt-in head binds exact digest in its independent namespace', () {
    final script = docsContextRequestHeadScript(request.sha256);
    expect(script, contains(kDocsContextHeadRequest));
    expect(script, contains(request.sha256));
    expect(script, contains('writable:false,configurable:false'));
    for (final invalid in ['', 'foreign', 'A' * 64, '<script>']) {
      expect(
        () => docsContextRequestHeadScript(invalid),
        throwsFormatException,
      );
    }
  });
}

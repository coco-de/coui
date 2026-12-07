@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_measurement_frame_context_read_controls.dart';

void main() {
  testClient('normal frame companion retains actual source/context and all17', (
    tester,
  ) async {
    final fixture = DocsMeasurementFrameContextReadFixture();
    tester.pumpComponent(fixture.app);
    fixture.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    final result = await fixture.ready();
    expect(result['normalFactoryCalls'], [1, 1, 1]);
    expect(result['independentEqualValuedMountsHealthy'], true);
    expect(result['sampleFieldCount'], result['expectedFieldCount']);
    final audit = result['audit']! as Map<String, Object?>;
    expect(audit['sourceReadStatus'], 'sampled');
    expect(audit['contextAvailability'], 'available');
    expect(audit['fields'], hasLength(result['expectedFieldCount']! as int));
    for (final value in audit['fields']! as List) {
      final field = (value as Map).cast<String, Object?>();
      expect(field['sourceObservationReference'], isNotNull);
      expect(field['sourceAuthenticated'], false);
      expect(field['pairEligible'], false);
    }
    final complete = result['fullFixtureBook']! as Map<String, Object?>;
    final rows = complete['rows']! as List;
    expect(rows, hasLength(2));
    expect(
      rows.map((r) => (r as Map)['key']).toList(),
      result['originalFixtureKeys'],
    );
    expect((rows.last as Map)['sourceReadStatus'], 'unattempted');
    expect((rows.last as Map)['contextAvailability'], 'unavailable');
    final source = result['sourceRecord']! as Map<String, Object?>;
    expect(source['readEvent'], isNotNull);
    final observation = source['observation']! as Map<String, Object?>;
    final local = observation['localEvidence']! as Map<String, Object?>;
    expect(local['frameId'], isNull);
    expect(local['sourceProofId'], isNull);
    expect(result['actualRuntimeCaptureAppBranch'], false);
    expect(result['syntheticRequestMetadata'], true);
    for (final key in [
      'durablePublicationProved',
      'sourceAuthenticated',
      'pairEligible',
      'sharedFrameProved',
      'constraintCorrespondenceProved',
      'cropCorrespondenceProved',
      'wholePaintExtentProved',
    ]) {
      expect(result[key], false);
    }
  });

  for (final command in [
    'foreign-equal-witness',
    'unsupported-normal-return',
    'foreign-frame-case',
    'inherited-word-break',
    'consumed-padding',
    'stale-text-leaf',
  ]) {
    testClient('frame companion rejects $command after healthy initial read', (
      tester,
    ) async {
      final fixture = DocsMeasurementFrameContextReadFixture();
      tester.pumpComponent(fixture.app);
      fixture.binding = tester.binding;
      addTearDown(tester.binding.detachRootComponent);
      await fixture.ready();
      final result = await fixture.check(command);
      expect(result['command'], command);
      switch (command) {
        case 'foreign-equal-witness':
          expect(result['reason'], 'DOCS_FRAME_CONTEXT_FOREIGN_WITNESS');
          expect(result['sampleReason'], 'DOCS_CAPTURE_CONTEXT_FOREIGN_SAMPLE');
          expect(
            result['recordReason'],
            'Context audit source/reference changed.',
          );
          expect(result['bothMountsHealthy'], true);
          expect(result['equalRawValues'], true);
        case 'unsupported-normal-return':
          expect(
            result['reason'],
            startsWith('DOCS_FRAME_CONTEXT_UNSUPPORTED: '),
          );
          expect(result['unsupportedFrameStillCurrent'], true);
          expect(result['unsupportedReadEvent'], isNull);
          final book = result['auditBook']! as Map<String, Object?>;
          final rows = book['rows']! as List;
          expect(rows, hasLength(2));
          expect((rows.last as Map)['sourceReadStatus'], 'unsupported');
          expect((rows.last as Map)['contextAvailability'], 'unavailable');
          expect((rows.last as Map)['fields'], hasLength(17));
        case 'foreign-frame-case':
          expect(result['reason'], 'Frame context case changed.');
          expect(result['bothMountsHealthy'], true);
        case 'inherited-word-break':
          expect(result['reason'], 'DOCS_CAPTURE_CONTEXT_CHANGED');
          expect(result['sampleStillCurrentAfterMutation'], true);
          expect(result['before'], isNot(result['after']));
          expect(result['historicalRecordUnchanged'], true);
          expect(result['originalCacheHealthyAfterExactRestore'], true);
        case 'consumed-padding':
          expect(result['reason'], 'DOCS_CAPTURE_SAMPLE_CHANGED');
          expect(result['ownerStillCurrentAfterMutation'], true);
          expect(result['sampleChangeDiagnostics'], isNotNull);
          expect(result['historicalRecordUnchanged'], true);
          expect(result['originalCacheHealthyAfterExactRestore'], true);
        case 'stale-text-leaf':
          expect(result['reason'], 'DOCS_CAPTURE_SURFACE_TEXT_LEAF_CHANGED');
          expect(result['historicalRecordUnchanged'], true);
          expect(result['originalCacheHealthyAfterExactRestore'], true);
      }
    });
  }
}

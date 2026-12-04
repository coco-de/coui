@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_measurement_frame_book_bootdata_controls.dart';
import 'fixtures/docs_measurement_frame_controls.dart';

// Normal assets and original 800x1200/DPR1 are supplied externally.
// This suite executes helper/fixture routes, not runtime entrypoint main.
void main() {
  testClient('embedded payload uses the genuine normal runtime once', (
    tester,
  ) async {
    final controls = DocsMeasurementFrameBookBootdataControls();
    try {
      tester.pumpComponent(controls.app);
      controls.binding = tester.binding;
      final value = await controls.ready();
      expect(value['normalSelectionFactoryCalls'], 1);
      expect(value['actualRuntimeCaptureAppBranch'], true);
      expect(value['actualRuntimeMainExecutedByControl'], false);
      final row = value['frameRow']! as Map<String, Object?>;
      expect(row['frameReadStatus'], 'read');
      expect(row['sourceAuthenticated'], false);
      expect(row['pairEligible'], false);
      final fields = row['componentFields']! as List;
      expect(fields, hasLength(17));
      for (final field in fields.cast<Map<String, Object?>>()) {
        expect(field['status'], 'unproved');
        expect(field.containsKey('value'), false);
      }
    } finally {
      controls.dispose();
    }
  });

  for (final mutation in [
    'missing',
    'duplicate',
    'body',
    'attributes',
    'type',
  ]) {
    testClient('HEAD $mutation rejects before the next runtime factory', (
      tester,
    ) async {
      final controls = DocsMeasurementFrameBookBootdataControls();
      try {
        tester.pumpComponent(controls.app);
        controls.binding = tester.binding;
        final result = await controls.rejectDOM(mutation);
        expect(result['healthyActualBaselineBeforeMutation'], true);
        expect(result['rejectionOrigin'], 'bootdata-helper');
        expect(result['runtimeBoundaryReached'], false);
        expect(result['healthyActualBaselineAfterExactRestoration'], true);
        expect(result['normalSelectionFactoryCalls'], 1);
      } finally {
        controls.dispose();
      }
    });
  }

  for (final mutation in ['dual', 'unknown']) {
    testClient(
      'closed config $mutation rejects before the next runtime factory',
      (tester) async {
        final controls = DocsMeasurementFrameBookBootdataControls();
        try {
          tester.pumpComponent(controls.app);
          controls.binding = tester.binding;
          final result = await controls.rejectConfiguration(mutation);
          expect(result['healthyActualBaselineBeforeMutation'], true);
          expect(result['rejectedBeforeRuntimeCaptureApp'], true);
          expect(result['runtimeBoundaryReached'], false);
          expect(result['normalSelectionFactoryCalls'], 1);
        } finally {
          controls.dispose();
        }
      },
    );
  }

  testClient('existing no-ref inline fixture keeps its direct normal route', (
    tester,
  ) async {
    final fixture = DocsMeasurementFrameFixture();
    tester.pumpComponent(fixture.app);
    fixture.binding = tester.binding;
    final result = await fixture.ready();
    expect(result['normalSelectionFactoryCalls'], 1);
    expect(result['actualRuntimeCaptureAppBranch'], true);
  });
}

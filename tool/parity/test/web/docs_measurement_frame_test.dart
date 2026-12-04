@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_measurement_frame_controls.dart';

// Requires normal shipped assets and original800x1200/DPR1 viewport.
// Browser/viewport setup belongs to the external producer, never this fixture.
void main() {
  for (final tall in [false, true]) {
    testClient('new frame keeps one normal return tall=$tall', (
      tester,
    ) async {
      final fixture = DocsMeasurementFrameFixture(tall: tall);
      tester.pumpComponent(fixture.app);
      fixture.binding = tester.binding;
      final result = await fixture.ready();
      expect(result['normalSelectionFactoryCalls'], 1);
      expect(result['normalDocsEnvironmentRootReused'], true);
      expect(result['actualRuntimeCaptureAppBranch'], true);
      final row = result['frameRow']! as Map<String, Object?>;
      expect(row['frameReadStatus'], 'read');
      expect(row['sourceAuthenticated'], false);
      expect(row['pairEligible'], false);
      expect(row['sharedFrameProved'], false);
      expect(row['wholePaintExtentProved'], false);
      expect(row['cropCorrespondenceProved'], false);
      final fields = row['componentFields']! as List;
      expect(fields, hasLength(17));
      for (final field in fields.cast<Map<String, Object?>>()) {
        expect(field['status'], 'unproved');
        expect(field.containsKey('value'), false);
      }
      final event = row['frameReadEvent']! as Map<String, Object?>;
      final policy = event['policyReadback']! as Map<String, Object?>;
      expect(policy['logicalWidth'], 800);
      expect(policy['minimumNaturalHeight'], 200);
      expect(policy['ownPadding'], [0, 0, 0, 0]);
      expect(policy['ownBorder'], [0, 0, 0, 0]);
      expect(policy['overflowClip'], false);
      final frame = event['frameFacts']! as Map<String, Object?>;
      final rect = frame['rect']! as Map<String, Object?>;
      expect(rect['width'], 800);
      expect(
        rect['height'],
        tall ? greaterThan(200) : greaterThanOrEqualTo(200),
      );
    });
  }

  for (final mutation in ['root-theme', 'foreign-runtime-row']) {
    testClient('actual runtime rejects and restores $mutation', (tester) async {
      final fixture = DocsMeasurementFrameFixture();
      tester.pumpComponent(fixture.app);
      fixture.binding = tester.binding;
      await fixture.ready();
      final result = await fixture.mutateAndReject(mutation);
      expect(result['runtimeCachedReadRejected'], true);
      expect(result['exactOriginalReferenceAndThemeRestored'], true);
      expect(result['runtimeValidAfterRestoration'], true);
      expect(result['normalSelectionFactoryCalls'], 1);
    });
  }

  for (final mutation in [
    'width',
    'minimum-height',
    'alignment',
    'padding',
    'border',
    'overflow-clip',
    'same-valued-return',
    'same-valued-frame',
    'cloned-frame',
    'reparent-seat',
    'duplicate-mount',
  ]) {
    testClient('cached and fresh frame reject $mutation under the old case', (
      tester,
    ) async {
      final fixture = DocsMeasurementFrameFixture();
      tester.pumpComponent(fixture.app);
      fixture.binding = tester.binding;
      await fixture.ready();
      final result = await fixture.mutateAndReject(mutation);
      expect(result['healthyCachedBaselineBeforeMutation'], true);
      expect(result['cachedRejected'], true);
      expect(result['freshBindRejected'], true);
      expect(result['runtimeCachedReadRejected'], true);
      expect(result['normalSelectionFactoryCalls'], 1);
    });
  }
}

@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_button_sample_controls.dart';

void main() {
  testClient('normal Button sample records14 values and3 unproved fields', (
    tester,
  ) async {
    final fixture = DocsButtonSampleFixture();
    tester.pumpComponent(fixture.owner.app);
    fixture.owner.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    final evidence = await fixture.ready();
    final owner = evidence['owner']! as Map<String, Object?>;
    final sample = evidence['sample']! as Map<String, Object?>;
    expect(owner['normalSceneFactoryCalls'], 1);
    expect(sample['fieldCount'], 17);
    expect(sample['valueCount'], 14);
    expect(sample['unprovedCount'], 3);
    expect(sample['sourceAuthenticatedEligible'], false);
    expect(sample['crossPlatformPairEligibilityProved'], false);
    expect(sample['wholePaintExtentProved'], false);
  });

  for (final mutation in ['ancestor-transform', 'external-letter-spacing']) {
    testClient('cached Button sample rejects $mutation', (tester) async {
      final fixture = DocsButtonSampleFixture();
      tester.pumpComponent(fixture.owner.app);
      fixture.owner.binding = tester.binding;
      addTearDown(tester.binding.detachRootComponent);
      await fixture.ready();
      final evidence = fixture.mutateAndReject(mutation);
      expect(evidence['ownerWitnessRemainedCurrent'], true);
      expect(evidence['declaredRootAndTextAttributesUnchanged'], true);
      expect(evidence['cachedSampleRejected'], true);
      expect(evidence['reason'], 'DOCS_CAPTURE_SAMPLE_CHANGED');
      expect(evidence['externalInputRestored'], true);
    });
  }
}

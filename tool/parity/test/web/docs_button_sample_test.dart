@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_button_sample_controls.dart';

void main() {
  testClient('normal Button sample records15 values and2 unproved fields', (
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
    expect(sample['valueCount'], 15);
    expect(sample['unprovedCount'], 2);
    expect(sample['sourceAuthenticatedEligible'], false);
    expect(sample['crossPlatformPairEligibilityProved'], false);
    expect(sample['wholePaintExtentProved'], false);
    expect(sample['productionCoordinatorIntegrated'], false);
    final fields = (sample['fields']! as List<Object?>)
        .cast<Map<String, Object?>>();
    final opacity = fields.singleWhere((field) => field['field'] == 'opacity');
    expect(opacity['status'], 'observed');
    final raw = sample['raw']! as Map<String, Object?>;
    final paint = raw['paint']! as Map<String, Object?>;
    expect(paint['opacity'], isNotEmpty);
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

  for (final control in [
    'own-opacity',
    'external-stage-opacity',
    'slot-child-opacity',
  ]) {
    testClient('Button sample retains only its own opacity for $control', (
      tester,
    ) async {
      final fixture = DocsButtonSampleFixture();
      tester.pumpComponent(fixture.owner.app);
      fixture.owner.binding = tester.binding;
      addTearDown(tester.binding.detachRootComponent);
      await fixture.ready();
      final evidence = fixture.mutateAndReject(control);
      expect(evidence['ownerWitnessRemainedCurrent'], true);
      expect(evidence['declaredRootAndTextAttributesUnchanged'], true);
      expect(evidence['cachedSampleRejected'], true);
      expect(evidence['reason'], 'DOCS_CAPTURE_SAMPLE_CHANGED');
      expect(evidence['ownComputedOpacityRaw'], '0.375');
      expect(evidence['cachedRawExactlyRetained'], true);
      expect(
        evidence['outsideOwnRootOpacityExcluded'],
        control != 'own-opacity',
      );
      expect(
        evidence['outsideComputedOpacityRaw'],
        control == 'own-opacity' ? null : '0.25',
      );
      expect(evidence['externalInputRestored'], true);
      final sample = evidence['freshSample']! as Map<String, Object?>;
      expect(sample['fieldCount'], 17);
      expect(sample['valueCount'], 15);
      expect(sample['unprovedCount'], 2);
      final fields = (sample['fields']! as List<Object?>)
          .cast<Map<String, Object?>>();
      final opacity = fields.singleWhere(
        (field) => field['field'] == 'opacity',
      );
      expect(opacity['status'], 'observed');
      expect(opacity['value'], 0.375);
      final raw = sample['raw']! as Map<String, Object?>;
      expect((raw['paint']! as Map<String, Object?>)['opacity'], '0.375');
      for (final flag in [
        'sourceAuthenticatedEligible',
        'crossPlatformPairEligibilityProved',
        'wholePaintExtentProved',
        'productionCoordinatorIntegrated',
      ]) {
        expect(sample[flag], false);
      }
    });
  }
}

@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_button_context_controls.dart';

void main() {
  testClient(
    'normal Button retains actual context and unavailable proof gaps',
    (
      tester,
    ) async {
      final fixture = DocsButtonContextFixture();
      tester.pumpComponent(fixture.owner.app);
      fixture.owner.binding = tester.binding;
      addTearDown(tester.binding.detachRootComponent);
      final evidence = await fixture.ready();
      expect(fixture.owner.normalSceneFactoryCalls, 1);
      expect(evidence['sameOriginalWitness'], true);
      expect(evidence['scalarFieldCount'], 17);
      expect(evidence['sourceAuthenticated'], false);
      expect(evidence['pairEligible'], false);
      final checkpoint = evidence['checkpoint']! as Map<String, Object?>;
      final generation = checkpoint['observerGeneration']! as Map;
      expect(generation['kind'], 'unavailable');
      final facts = evidence['facts']! as Map<String, Object?>;
      expect(facts['nodes'], isNotEmpty);
      expect((facts['routeBoundaries']! as Map).length, 4);
      fixture.context.requireCurrent();
    },
  );

  testClient('volatile clock does not invalidate stable current context', (
    tester,
  ) async {
    final fixture = DocsButtonContextFixture();
    tester.pumpComponent(fixture.owner.app);
    fixture.owner.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    await fixture.ready();
    expect((await fixture.afterFrames())['stillCurrent'], true);
  });

  testClient('returned context data cannot mutate the held snapshot', (
    tester,
  ) async {
    final fixture = DocsButtonContextFixture();
    tester.pumpComponent(fixture.owner.app);
    fixture.owner.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    await fixture.ready();
    final copy = fixture.context.raw;
    (copy['nodes']! as List).clear();
    expect(fixture.context.raw['nodes'], isNotEmpty);
    fixture.context.requireCurrent();
  });

  for (final mutation in [
    'ancestor-direction',
    'context-only-direction',
    'ancestor-writing-mode',
    'ancestor-transform',
    'cloned-root-dom',
  ]) {
    testClient(
      'healthy normal context rejects $mutation for its actual reason',
      (
        tester,
      ) async {
        final fixture = DocsButtonContextFixture();
        tester.pumpComponent(fixture.owner.app);
        fixture.owner.binding = tester.binding;
        addTearDown(tester.binding.detachRootComponent);
        await fixture.ready();
        final result = fixture.mutateAndReject(mutation);
        expect(result['rejected'], true);
        expect(result['reason'], isNotEmpty);
      },
    );
  }
}

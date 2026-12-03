@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_playground_lifecycle_controls.dart';

void main() {
  testClient('original ColorPicker first receipt is current', (tester) async {
    final fixture = DocsPlaygroundLifecycleFixture(
      docsPlaygroundLifecycleConfig(),
    );
    tester.pumpComponent(fixture.app);
    fixture.attach(tester.binding);
    addTearDown(tester.binding.detachRootComponent);
    final ready = await fixture.ready();
    expect(ready['phase'], 'idle');
    expect(ready['ownedCount'], 13);
    expect((await fixture.exchange(expectSuccess: true))['validation'], true);
  });

  for (final equalValued in [true, false]) {
    testClient('foreign Theme before request rejects ($equalValued)', (
      tester,
    ) async {
      final fixture = DocsPlaygroundLifecycleFixture(
        docsPlaygroundLifecycleConfig(),
      );
      tester.pumpComponent(fixture.app);
      fixture.attach(tester.binding);
      addTearDown(tester.binding.detachRootComponent);
      await fixture.ready();
      final mutation = await fixture.replaceTheme(equalValued: equalValued);
      expect(mutation['sameChild'], true);
      expect(mutation['sameData'], false);
      expect(
        (await fixture.exchange(
          expectSuccess: false,
          expectedError: 'CLIENT_PLAYGROUND_SOURCE_CHANGED',
        ))['passed'],
        true,
      );
    });
  }

  testClient('owned inner extra attribute still rejects', (tester) async {
    final fixture = DocsPlaygroundLifecycleFixture(
      docsPlaygroundLifecycleConfig(),
    );
    tester.pumpComponent(fixture.app);
    fixture.attach(tester.binding);
    addTearDown(tester.binding.detachRootComponent);
    await fixture.ready();
    await fixture.poisonOwnedAttribute();
    final result = await fixture.exchange(
      expectSuccess: false,
      expectedError: 'CLIENT_PLAYGROUND_SOURCE_CHANGED',
    );
    expect(result['passed'], true);
  });
}

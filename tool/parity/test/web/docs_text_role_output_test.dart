@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_text_role_output_controls.dart';

void main() {
  testClient('normal retained text range preserves all fragments and v1', (
    tester,
  ) async {
    final fixture = DocsTextRoleOutputFixture();
    tester.pumpComponent(fixture.owner.app);
    fixture.owner.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    final result = await fixture.ready();
    expect(result['allRangeRectanglesExact'], true);
    expect(result['rangeUnionExact'], true);
    expect(result['selectionStateUnchanged'], true);
    expect(result['v1SampleUnchanged'], true);
    expect(result['v1FieldCount'], 17);
  });

  for (final mutation in ['foreign-text-leaf', 'changed-text-leaf']) {
    testClient('actual source guard rejects $mutation before rereading range', (
      tester,
    ) async {
      final fixture = DocsTextRoleOutputFixture();
      tester.pumpComponent(fixture.owner.app);
      fixture.owner.binding = tester.binding;
      addTearDown(tester.binding.detachRootComponent);
      await fixture.ready();
      final result = fixture.mutateAndReject(mutation);
      expect(result['rejected'], true);
      expect(result['rejectionOrigin'], 'upstream-source');
      expect(result['newHelperIsolationProved'], false);
      expect(result['actualInputRestored'], true);
      expect(result['selectionStateUnchanged'], true);
    });
  }

  testClient('literal layout CSS is retained without normal or auto defaults', (
    tester,
  ) async {
    final fixture = DocsTextRoleOutputFixture();
    tester.pumpComponent(fixture.owner.app);
    fixture.owner.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    await fixture.ready();
    expect(fixture.checkCss()['literalCssReadExact'], true);
  });

  testClient('inherited layout CSS reports the actual rejection origin', (
    tester,
  ) async {
    final fixture = DocsTextRoleOutputFixture();
    tester.pumpComponent(fixture.owner.app);
    fixture.owner.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    await fixture.ready();
    final result = fixture.mutateAndReject('inherited-word-break');
    expect(result['rejected'], true);
    expect(
      result['rejectionOrigin'],
      isIn(['new-output-helper', 'upstream-sample']),
    );
    expect(
      result['newHelperIsolationProved'],
      result['rejectionOrigin'] == 'new-output-helper' &&
          result['upstreamSampleRemainedCurrent'] == true,
    );
    expect(result['actualInputRestored'], true);
    expect(result['selectionStateUnchanged'], true);
  });
}

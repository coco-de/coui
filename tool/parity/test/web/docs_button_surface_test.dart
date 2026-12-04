@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_button_surface_controls.dart';

void main() {
  testClient('normal Playground exposes actual Button and its declared text', (
    tester,
  ) async {
    final fixture = DocsButtonSurfaceFixture();
    tester.pumpComponent(fixture.app);
    fixture.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    final result = await fixture.ready();
    expect(result['normalSceneFactoryCalls'], 1);
    expect(fixture.currentWitness.entryKind.name, 'normalDocumentation');
    expect(result['rootTag'], 'button');
    expect(result['textIsOriginalButtonChild'], true);
    expect(result['text'], result['originalLabel']);
    expect(result['declaredTextLeaf'], result['text']);
    expect(result['actualTextLeaf'], result['text']);
    expect(result['actualTextLeafCount'], 1);
    expect(result['isDocumentationStage'], false);
  });

  for (final mutation in [
    'equal-button',
    'equal-text',
    'extra-root-attribute',
    'cloned-root-dom',
    'foreign-text-leaf',
    'changed-text-leaf',
    'empty-text-leaf',
    'extra-text-leaf',
  ]) {
    testClient('actual selected ownership rejects $mutation', (tester) async {
      final fixture = DocsButtonSurfaceFixture();
      tester.pumpComponent(fixture.app);
      fixture.binding = tester.binding;
      addTearDown(tester.binding.detachRootComponent);
      await fixture.ready();
      expect(fixture.mutateAndReject(mutation)['rejected'], true);
    });
  }
}

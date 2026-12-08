@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_variant_row_body_controls.dart';

// The normal emitted document supplies the full genuine book and its current
// descriptor, normal CSS/fonts and the external800x1200/DPR1 environment.
// Run each original supported descriptor in its own matching normal document.
// No synthetic metadata fallback or browser-unit execution is implied.
void main() {
  testClient('original compact scene preserves actual body return and label', (
    tester,
  ) async {
    final declaration = DocsVariantRowBodyFixtureInput.fromDocument();
    final fixture = DocsVariantRowBodyFixture(declaration);
    tester.pumpComponent(fixture.app);
    fixture.binding = tester.binding;
    addTearDown(() async {
      final cleanup = await fixture.cleanup();
      expect(cleanup['cleanupComplete'], true, reason: '$cleanup');
    });
    final result = await fixture.ready();
    expect(result['independentHealthyMounts'], true);
    expect(result['equalOriginalSelection'], true);
    expect(result['sceneFactoryCalls'], 1);
    expect(result['foreignSceneFactoryCalls'], 1);
    expect(result['actualRuntimeCaptureAppBranch'], false);
    final row = result['bodyRow']! as Map<String, Object?>;
    expect(row['bodyReadStatus'], 'read');
    expect(row['sourceAuthenticated'], false);
    expect(row['pairEligible'], false);
    expect(row['numericComparisonEligible'], false);
    final fields = (row['componentFields']! as List)
        .cast<Map<String, Object?>>();
    expect(fields, hasLength(17));
    for (final field in fields) {
      expect(field['status'], 'unproved');
      expect(field.containsKey('value'), false);
    }
    final event = row['bodyReadEvent']! as Map<String, Object?>;
    final facts = event['bodyFacts']! as Map<String, Object?>;
    final selected = facts['selectedReturn']! as Map<String, Object?>;
    final label = fixture.input.scene.selections.single.label;
    expect(selected['actualCoUITextData'], label);
    expect(selected['actualTextContent'], contains(label));
    expect(selected['retainedChildMountedInsideReturn'], true);
    expect(
      selected['hasLeadingDeclaration'],
      fixture.input.scene.selections.single.props.containsKey('leading'),
    );
    expect(selected['internalPropsFactoryCallCount'], 'unobserved');
    expect(
      (facts['stage']! as Map)['normalDispatch'],
      'buildWebDocsStage(compact:true)',
    );
    expect(
      declaration.book.cases.map((c) => c.key),
      declaration.book.originalBook.requests.map((r) => r.key),
    );
  });

  for (final command in [
    'foreign-input',
    'same-valued-return',
    'foreign-body',
    'clone-render-node',
    'reparent-return-node',
    'duplicate-mount',
    'rebuild-stage',
    'changed-original-label',
  ]) {
    testClient('healthy original normal body rejects $command', (tester) async {
      final fixture = DocsVariantRowBodyFixture(
        DocsVariantRowBodyFixtureInput.fromDocument(),
      );
      tester.pumpComponent(fixture.app);
      fixture.binding = tester.binding;
      addTearDown(() async {
        final cleanup = await fixture.cleanup();
        expect(cleanup['cleanupComplete'], true, reason: '$cleanup');
      });
      await fixture.ready();
      final result = await fixture.mutateAndReject(command);
      expect(result['healthyBaselineBeforeMutation'], true);
      expect(result['guardRejected'], true);
      expect(result['historicalBodyRowUnchanged'], true);
      expect(result['sceneFactoryCalls'], 1);
      expect(result['foreignSceneFactoryCalls'], 1);
      expect(result['sourceAuthenticated'], false);
      expect(result['pairEligible'], false);
    });
  }
}

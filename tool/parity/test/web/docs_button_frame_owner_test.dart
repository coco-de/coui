@TestOn('browser')
library;

import 'dart:convert';

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_button_frame_owner_controls.dart';

void main() {
  testClient('new frame entry consumes the original mounted Button roles', (
    tester,
  ) async {
    final fixture = DocsButtonFrameOwnerFixture();
    tester.pumpComponent(fixture.app);
    fixture.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    final result = await fixture.ready();
    expect(result['entryKind'], 'authoredMeasurementFrame');
    expect(result['actualRuntimeCaptureAppBranch'], true);
    expect(result['normalSelectionFactoryCalls'], 1);
    expect(result['sameMountedOriginalReturn'], true);
    expect(result['selectedGeometryIsFrame'], false);
    expect(result['actualTextLeaf'], result['originalLabel']);
    expect(result['fieldCount'], 17);
    expect(result['sourceAuthenticated'], false);
    expect(result['pairEligible'], false);
  });
  for (final mutation in [
    'documentation-getters',
    'same-valued-return',
    'equal-text',
    'cloned-root-dom',
    'foreign-text-leaf',
    'extra-root-attribute',
    'reparent-seat',
    'duplicate-mount',
    'consumed-padding',
  ]) {
    testClient('new entry keeps actual owner guards for $mutation', (
      tester,
    ) async {
      final fixture = DocsButtonFrameOwnerFixture();
      tester.pumpComponent(fixture.app);
      fixture.binding = tester.binding;
      addTearDown(tester.binding.detachRootComponent);
      await fixture.ready();
      final result = await fixture.mutateAndReject(mutation);
      expect(result['mutation'], mutation);
      if (mutation == 'consumed-padding') {
        expect(result['reason'], 'DOCS_CAPTURE_SAMPLE_CHANGED');
        final diagnostic =
            result['sampleChangeDiagnostics']! as Map<String, Object?>;
        expect(
          diagnostic['kind'],
          'docs-capture-sample-changed-diagnostics',
        );
        expect(
          diagnostic['cachedAncestorLength'],
          diagnostic['currentAncestorLength'],
        );
        final identities =
            diagnostic['ancestorIdenticalByIndex']! as List<bool>;
        expect(
          identities,
          hasLength(diagnostic['cachedAncestorLength']! as int),
        );
        expect(identities, everyElement(isTrue));
        final cached =
            (jsonDecode(diagnostic['cachedRawJson']! as String) as Map)
                .cast<String, Object?>();
        final current =
            (jsonDecode(diagnostic['currentRawJson']! as String) as Map)
                .cast<String, Object?>();
        final cachedPaint = (cached['paint']! as Map).cast<String, Object?>();
        final currentPaint = (current['paint']! as Map).cast<String, Object?>();
        expect(cachedPaint['padding-top'], isNot(currentPaint['padding-top']));
        expect(
          cachedPaint['padding-bottom'],
          isNot(currentPaint['padding-bottom']),
        );
        expect(
          () => diagnostic['cachedRawJson'] = 'foreign diagnostic',
          throwsUnsupportedError,
        );
        expect(() => identities.add(false), throwsUnsupportedError);
      }
    });
  }
}

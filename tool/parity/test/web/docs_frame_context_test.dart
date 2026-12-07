@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_frame_context_controls.dart';

void main() {
  testClient(
    'authored frame context uses actual frame/seat/return boundaries',
    (
      tester,
    ) async {
      final fixture = DocsFrameContextFixture();
      tester.pumpComponent(fixture.app);
      fixture.binding = tester.binding;
      addTearDown(tester.binding.detachRootComponent);
      final result = await fixture.ready();
      expect(result['normalSelectionFactoryCalls'], 1);
      expect(result['foreignNormalSelectionFactoryCalls'], 1);
      expect(result['independentCurrentMounts'], true);
      expect(result['sampleFieldCount'], result['expectedFieldCount']);
      expect(
        result['documentationPathReason'],
        'DOCS_CAPTURE_SURFACE_NORMAL_DOCUMENTATION_REQUIRED',
      );
      final context = result['context']! as Map<String, Object?>;
      expect(context.containsKey('routeBoundaries'), false);
      final boundaries = context['frameBoundaries']! as Map<String, Object?>;
      expect(
        boundaries.keys,
        unorderedEquals(['frame', 'seat', 'originalReturn']),
      );
      final nodes = context['nodes']! as List;
      final frame = (nodes[boundaries['frame']! as int] as Map)
          .cast<String, Object?>();
      final returned = (nodes[boundaries['originalReturn']! as int] as Map)
          .cast<String, Object?>();
      expect(frame['tag'], 'div');
      expect(returned['tag'], 'button');
      expect(boundaries['frame'], isNot(boundaries['originalReturn']));
      final entry = context['frameEntry']! as Map<String, Object?>;
      expect(entry['kind'], 'authoredMeasurementFrame');
      final audit = result['audit']! as Map<String, Object?>;
      expect(audit['sourceReadStatus'], 'sampled');
      expect(audit['contextAvailability'], 'available');
      expect(audit['fields'], hasLength(result['expectedFieldCount']! as int));
      expect(audit['sourceAuthenticated'], false);
      expect(audit['pairEligible'], false);
      for (final field in audit['fields']! as List) {
        final row = (field as Map).cast<String, Object?>();
        expect(row['sourceObservationReference'], isNotNull);
        expect(row['sourceAuthenticated'], false);
        expect(row['pairEligible'], false);
      }
      expect(result['actualRuntimeCaptureAppBranch'], false);
      expect(result['syntheticRequestMetadata'], true);
      expect(result['cropCorrespondenceProved'], false);
      expect(result['wholePaintExtentProved'], false);
    },
  );

  for (final command in [
    'inherited-word-break',
    'foreign-frame',
    'foreign-sample',
    'foreign-record',
  ]) {
    testClient('authored frame context rejects $command after healthy reads', (
      tester,
    ) async {
      final fixture = DocsFrameContextFixture();
      tester.pumpComponent(fixture.app);
      fixture.binding = tester.binding;
      addTearDown(tester.binding.detachRootComponent);
      await fixture.ready();
      final result = await fixture.check(command);
      expect(result['command'], command);
      expect(result['reason'], switch (command) {
        'inherited-word-break' => 'DOCS_CAPTURE_CONTEXT_CHANGED',
        'foreign-frame' => 'DOCS_CAPTURE_CONTEXT_FOREIGN_FRAME',
        'foreign-sample' => 'DOCS_CAPTURE_CONTEXT_FOREIGN_SAMPLE',
        _ => 'Context audit source/reference changed.',
      });
      if (command == 'inherited-word-break') {
        expect(result['sampleStillCurrentAfterMutation'], true);
        expect(result['before'], isNot(result['after']));
      } else {
        expect(result['bothMountsHealthy'], true);
      }
    });
  }
}

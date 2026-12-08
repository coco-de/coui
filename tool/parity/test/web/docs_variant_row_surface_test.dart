@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import '../../src/model/docs_surface_capture_request.dart';
import 'fixtures/docs_variant_row_body_controls.dart';
import 'fixtures/docs_variant_row_surface_controls.dart';

// Each supplied original family descriptor gets its own normal whole-book
// document. This file supplies no synthetic metadata or CSS/factory fallback.
void main() {
  for (final command in [
    'ready',
    'foreign-surface',
    'equal-valued-foreign-request',
    'current-root-cssom',
    'actual-text-leaf',
  ]) {
    testClient('original selected read control $command', (tester) async {
      final fixture = DocsVariantRowSurfaceFixture(
        DocsVariantRowBodyFixtureInput.fromDocument(),
      );
      tester.pumpComponent(fixture.app);
      fixture.body.binding = tester.binding;
      addTearDown(() async {
        final result = await fixture.cleanup();
        expect(result['cleanupComplete'], true, reason: '$result');
        expect(result['selectedHistoricalRecordsUnchanged'], true);
      });
      final ready = await fixture.ready();
      final wire = ready['selectedRecord']! as Map;
      final record = DocsSurfaceCaptureRecord.fromJson(
        wire,
        request: fixture.body.input.bodyCase.originalRequest,
      );
      expect(record.observation.fields, hasLength(17));
      expect(record.observation.localEvidence.frameId, isNull);
      expect(record.observation.localEvidence.sourceProofId, isNull);
      expect(ready['selectedPlainTextIsRetainedButtonChild'], true);
      expect(ready['sceneFactoryCalls'], 1);
      expect(ready['foreignSceneFactoryCalls'], 1);
      if (command != 'ready') {
        final result = await fixture.mutateAndReject(command);
        expect(result['healthyIndependentBaselinesBeforeMutation'], true);
        expect(result['guardRejected'], true);
        expect(result['historicalRecordsUnchanged'], true);
      }
    });
  }
}

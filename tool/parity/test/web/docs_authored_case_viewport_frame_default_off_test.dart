@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_authored_case_controls.dart';

// Original bootstrap: no frame declaration, unchanged normal protocol.
void main() {
  testClient(
    'omitted whole-view option cannot acquire the new capture quantity',
    (_) async {
      final control = DocsAuthoredCaseControl.acquire();
      addTearDown(control.closeIfNeeded);
      await control.open();
      await control.start();
      await control.accept();
      await control.queryOrigin();
      await control.queryCase();
      await expectLater(control.captureViewportFrame(), throwsA(anything));
      final closed = await control.close();
      expect(closed['state'], 'failed');
      expect(closed['factoryCalls'], 1);
    },
  );
}

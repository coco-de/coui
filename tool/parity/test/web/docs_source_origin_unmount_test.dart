@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import 'fixtures/docs_source_origin_proof_controls.dart';

void main() {
  testClient('real owner detachment prevents a new accepted-origin binding', (
    _,
  ) async {
    final control = DocsSourceOriginProofControl.acquire();
    addTearDown(control.closeIfNeeded);
    await control.open();
    await control.start();
    final accepted = await control.accept();
    expect(accepted['state'], 'accepted');
    final capture = web.document.querySelector(
      '[data-docs-live-source-capture]',
    );
    expect(capture, isNotNull);
    capture!.remove();
    Object? failure;
    try {
      await control.query();
    } on Object catch (error) {
      failure = error;
    }
    expect(failure, isNotNull);
    final closed = await control.close();
    expect(closed['state'], 'failed');
    expect(
      closed['primaryError'],
      'Bad state: DOCS_VARIANT_BODY_CONNECTED_DOM_REQUIRED',
    );
    expect(closed['history'], accepted['history']);
    expect(closed['factoryCalls'], 1);
    expect(closed['cleanupError'], isNull);
    expect(
      web.document.querySelectorAll('[data-docs-live-source-capture]').length,
      0,
    );
  });
}

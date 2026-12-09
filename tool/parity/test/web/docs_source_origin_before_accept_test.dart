@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_source_origin_proof_controls.dart';

void main() {
  testClient('proof acquisition cannot query before original acceptance', (
    _,
  ) async {
    final control = DocsSourceOriginProofControl.acquire();
    addTearDown(control.closeIfNeeded);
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
      'Bad state: DOCS_SOURCE_ORIGIN_ACCEPTED_READ_REQUIRED',
    );
    expect(closed['factoryCalls'], 0);
    expect(closed['history'], isNull);
    expect(closed['cleanupError'], isNull);
  });
}

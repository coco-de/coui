@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';
import 'fixtures/docs_authored_case_controls.dart';

void main() {
  testClient(
    'normal held authored case docs_authored_case_before_accept_test',
    (_) async {
      final control = DocsAuthoredCaseControl.acquire();
      addTearDown(control.closeIfNeeded);
      await control.open();
      Object? failure;
      try {
        await control.queryCase();
      } on Object catch (error) {
        failure = error;
      }
      expect(failure, isNotNull);
      final closed = await control.close();
      expect(closed['factoryCalls'], 0);
      expect(closed['state'], 'failed');
      expect(closed['history'], isNull);
    },
  );
}

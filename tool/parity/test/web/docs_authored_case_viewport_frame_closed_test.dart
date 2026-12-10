@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_authored_case_controls.dart';

void main() {
  testClient(
    'normal close synchronously retires an unfinished whole-view lease',
    (_) async {
      final control = DocsAuthoredCaseControl.acquire();
      addTearDown(control.closeIfNeeded);
      await control.open();
      await control.start();
      await control.accept();
      await control.queryOrigin();
      await control.queryCase();
      final lease = await control.captureViewportFrame();
      final pending = control.close();
      JSString requireRetiredFrameCurrent() => lease.requireCurrent();
      expect(requireRetiredFrameCurrent, throwsA(anything));
      expect(() => lease.finish(false.toJS), throwsA(anything));
      final closed = await pending;
      expect(closed['state'], 'failed');
      expect(closed['factoryCalls'], 1);
    },
  );
}

@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import 'fixtures/docs_authored_case_controls.dart';

void main() {
  testClient(
    'whole-view lease rejects actual document scroll '
    'without recapturing its owner',
    (_) async {
      final control = DocsAuthoredCaseControl.acquire();
      addTearDown(control.closeIfNeeded);
      await control.open();
      await control.start();
      await control.accept();
      await control.queryOrigin();
      await control.queryCase();
      final lease = await control.captureViewportFrame();
      final node = web.document.querySelector('button')!;
      final parent = node.parentNode;
      // Deliberate external document invalidation; the production adapter never
      // changes document size, scroll, style or viewport to satisfy its
      // contract.
      final spacer = web.HTMLDivElement()..style.height = '2400px';
      web.document.body!.appendChild(spacer);
      addTearDown(() {
        spacer.remove();
        web.window.scrollTo(0.toJS, 0);
      });
      web.window.scrollTo(0.toJS, 1);
      expect(web.window.scrollY, isNot(0));
      expect(node.parentNode, same(parent));
      JSString requireRetiredFrameCurrent() => lease.requireCurrent();
      expect(requireRetiredFrameCurrent, throwsA(anything));
      expect(() => lease.finish(false.toJS), throwsA(anything));
      spacer.remove();
      web.window.scrollTo(0.toJS, 0);
      final closed = await control.close();
      expect(closed['state'], 'failed');
      expect(closed['factoryCalls'], 1);
    },
  );
}

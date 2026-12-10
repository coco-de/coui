@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import 'fixtures/docs_authored_case_controls.dart';

void main() {
  testClient(
    'selected-root lease rejects stylesheet movement of the same Button',
    (_) async {
      final control = DocsAuthoredCaseControl.acquire();
      addTearDown(control.closeIfNeeded);
      await control.open();
      await control.start();
      await control.accept();
      await control.queryOrigin();
      await control.queryCase();
      final raster = await control.captureSelectedRootRaster();
      final node = raster.node;
      final parent = node.parentNode;
      final before = node.getBoundingClientRect();
      final rule = web.HTMLStyleElement()
        ..textContent = '.docs-stage { justify-content:flex-end !important; }';
      web.document.head!.appendChild(rule);
      void removeMovementRule() => rule.remove();
      addTearDown(removeMovementRule);
      final moved = node.getBoundingClientRect();
      expect(node.parentNode, same(parent));
      expect(moved.width, before.width);
      expect(moved.height, before.height);
      expect(moved.left, isNot(before.left));
      JSString requireRetiredRasterCurrent() => raster.requireCurrent();
      expect(requireRetiredRasterCurrent, throwsA(anything));
      rule.remove();
      expect(() => raster.finish(false.toJS), throwsA(anything));
      final closed = await control.close();
      expect(closed['state'], 'failed');
      expect(closed['factoryCalls'], 1);
      expect(node.isConnected, false);
    },
  );
}

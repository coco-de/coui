@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import '../../src/model/docs_variant_row_viewport_frame.dart';
import 'fixtures/docs_authored_case_controls.dart';

// Root must explicitly predeclare the frame literal/SHA in this fixture URL.
// No test callback, declaration or decoded data can supply the retained owner.
void main() {
  testClient(
    'same normal held document exposes actual whole-view facts '
    'and retires the fixed lease',
    (_) async {
      final control = DocsAuthoredCaseControl.acquire();
      addTearDown(control.closeIfNeeded);
      await control.open();
      await control.start();
      await control.accept();
      await control.queryOrigin();
      final projection = await control.queryCase();
      final node = web.document.querySelector('button')!;
      final before = node.getBoundingClientRect();
      final parent = node.parentNode;
      final lease = await control.captureViewportFrame();
      final facts = jsonDecode(lease.requireCurrent().toDart) as Map;
      expect(
        facts['spec'],
        DocsVariantRowViewportFrameSpec.originalNormalV1.toJson(),
      );
      expect(facts['frame'], {'x': 0, 'y': 0, 'width': 800, 'height': 1200});
      expect(
        (facts['currentness']! as Map)['authoredCaseSha256'],
        projection['authoredCaseSha256'],
      );
      expect(facts['normalSceneFactoryCalls'], 1);
      expect(node.isConnected, true);
      expect(node.parentNode, same(parent));
      final after = node.getBoundingClientRect();
      expect(
        [after.left, after.top, after.width, after.height],
        [before.left, before.top, before.width, before.height],
      );
      for (final gate in DocsVariantRowViewportFrameSpec.unproved.keys) {
        expect(facts[gate], isFalse);
      }
      lease.finish(true.toJS);
      JSString requireRetiredFrameCurrent() => lease.requireCurrent();
      expect(requireRetiredFrameCurrent, throwsA(anything));
      await expectLater(control.captureViewportFrame(), throwsA(anything));
      final closed = await control.close();
      expect(closed['factoryCalls'], 1);
    },
  );
}

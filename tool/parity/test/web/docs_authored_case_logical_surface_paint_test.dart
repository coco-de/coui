@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_authored_case_controls.dart';

void main() {
  testClient('held logical surface rejects an equal-looking paint root', (
    _,
  ) async {
    final control = DocsAuthoredCaseControl.acquire();
    addTearDown(control.closeIfNeeded);
    await control.open();
    await control.start();
    await control.accept();
    await control.queryOrigin();
    await control.queryCase();
    final lease = await control.captureSelectedLogicalSurface();
    final node = lease.node;
    final parent = node.parentNode!;
    final replacement = node.cloneNode(true);
    parent.replaceChild(replacement, node);
    try {
      expect(replacement.textContent, node.textContent);
      expect(replacement.isConnected, true);
      expect(node.isConnected, false);
      JSString requireForeignPaintCurrent() => lease.requireCurrent();
      expect(requireForeignPaintCurrent, throwsA(anything));
    } finally {
      // Restore the displaced original only for its actual normal unmount.
      parent.replaceChild(node, replacement);
    }
    expect(() => lease.finish(false.toJS), throwsA(anything));
    final closed = await control.close();
    expect(closed['state'], 'failed');
    expect(closed['factoryCalls'], 1);
    expect(node.isConnected, false);
    expect(replacement.isConnected, false);
  });
}

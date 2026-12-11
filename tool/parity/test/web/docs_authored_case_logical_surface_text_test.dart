@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import 'fixtures/docs_authored_case_controls.dart';

void main() {
  testClient('held logical surface rejects an equal-looking Text leaf', (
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
    final leaves = <web.Node>[];
    void visit(web.Node current) {
      if (current.nodeType == 3) leaves.add(current);
      final children = current.childNodes;
      for (var index = 0; index < children.length; index++) {
        visit(children.item(index)!);
      }
    }

    visit(node);
    expect(leaves, hasLength(1));
    final original = leaves.single;
    final parent = original.parentNode!;
    final replacement = original.cloneNode(true);
    final before = node.getBoundingClientRect();
    parent.replaceChild(replacement, original);
    try {
      expect(replacement.textContent, original.textContent);
      expect(node.getBoundingClientRect().width, before.width);
      expect(node.getBoundingClientRect().height, before.height);
      JSString requireReplacedTextCurrent() => lease.requireCurrent();
      expect(requireReplacedTextCurrent, throwsA(anything));
    } finally {
      parent.replaceChild(original, replacement);
    }
    expect(() => lease.finish(false.toJS), throwsA(anything));
    final closed = await control.close();
    expect(closed['state'], 'failed');
    expect(closed['factoryCalls'], 1);
    expect(node.isConnected, false);
  });
}

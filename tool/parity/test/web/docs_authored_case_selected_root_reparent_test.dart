@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import 'fixtures/docs_authored_case_controls.dart';

void main() {
  testClient('selected-root lease rejects reparented original Button', (
    _,
  ) async {
    final control = DocsAuthoredCaseControl.acquire();
    addTearDown(control.closeIfNeeded);
    await control.open();
    await control.start();
    await control.accept();
    await control.queryOrigin();
    await control.queryCase();
    final raster = await control.captureSelectedRootRaster();
    final node = raster.node;
    final parent = node.parentNode!;
    web.document.body!.appendChild(node);
    JSString requireRetiredRasterCurrent() => raster.requireCurrent();
    expect(requireRetiredRasterCurrent, throwsA(anything));
    // Return the displaced original to its owner before normal unmount.
    parent.appendChild(node);
    expect(() => raster.finish(false.toJS), throwsA(anything));
    final closed = await control.close();
    expect(closed['state'], 'failed');
    expect(closed['factoryCalls'], 1);
    expect(node.isConnected, false);
  });
}

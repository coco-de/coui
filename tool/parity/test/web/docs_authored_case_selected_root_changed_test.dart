@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_authored_case_controls.dart';

void main() {
  testClient('selected-root lease rejects changed consumed Button source', (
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
    raster.node.setAttribute('style', 'opacity:0.5');
    JSString requireRetiredRasterCurrent() => raster.requireCurrent();
    expect(requireRetiredRasterCurrent, throwsA(anything));
    expect(() => raster.finish(false.toJS), throwsA(anything));
    final closed = await control.close();
    expect(closed['state'], 'failed');
    expect(closed['factoryCalls'], 1);
    expect(raster.node.isConnected, false);
  });
}

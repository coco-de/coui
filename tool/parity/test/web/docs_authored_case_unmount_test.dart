@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import 'fixtures/docs_authored_case_controls.dart';

void main() {
  testClient('normal held authored case docs_authored_case_unmount_test', (
    _,
  ) async {
    final control = DocsAuthoredCaseControl.acquire();
    addTearDown(control.closeIfNeeded);
    await control.open();
    await control.start();
    final accepted = await control.accept();
    await control.queryOrigin();
    await control.queryCase();
    await control.requireCurrent();
    final raster = await control.captureSelectedRootRaster();
    final capture = web.document.querySelector(
      '[data-docs-live-source-capture]',
    );
    expect(capture, isNotNull);
    capture!.remove();
    Object? failure;
    try {
      raster.requireCurrent();
    } on Object catch (error) {
      failure = error;
    }
    expect(failure, isNotNull);
    expect(() => raster.finish(false.toJS), throwsA(anything));
    final closed = await control.close();
    expect(closed['history'], accepted['history']);
    expect(closed['factoryCalls'], 1);
    expect(closed['state'], 'failed');
    expect(
      web.document.querySelectorAll('[data-docs-live-source-capture]').length,
      0,
    );
  });
}

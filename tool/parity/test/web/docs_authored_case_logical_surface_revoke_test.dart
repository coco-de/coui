@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_authored_case_controls.dart';

@JS('Object.getOwnPropertyDescriptor')
external JSObject? _ownDescriptor(JSObject object, JSString key);
@JS('Reflect.get')
external JSFunction _method(JSObject object, JSString key);
@JS('Reflect.defineProperty')
external bool _define(JSObject object, JSString key, JSObject descriptor);
@JS('Reflect.deleteProperty')
external bool _delete(JSObject object, JSString key);

extension type _MethodDescriptor._(JSObject _) implements JSObject {
  external factory _MethodDescriptor({
    required JSFunction value,
    required bool configurable,
    required bool writable,
  });
}

void main() {
  testClient('logical surface closes during its last actual DOM current read', (
    _,
  ) async {
    final control = DocsAuthoredCaseControl.acquire();
    addTearDown(control.closeIfNeeded);
    await control.open();
    await control.start();
    final accepted = await control.accept();
    await control.queryOrigin();
    await control.queryCase();
    final lease = await control.captureSelectedLogicalSurface();
    final node = lease.node;
    final key = 'getBoundingClientRect'.toJS;
    final descriptor = _ownDescriptor(node, key);
    final original = _method(node, key);
    var calls = 0;
    var synchronousCloseReads = 0;
    int? closeAt;
    Future<Map<String, Object?>>? closing;
    JSAny? readAndClose() {
      final result = original.callAsFunction(node);
      calls++;
      if (calls == closeAt) {
        final beforeClose = calls;
        closing = control.close();
        // The real close synchronously checks retained owners before awaiting.
        // Keep those native reads separate from this lease guard's traversal.
        synchronousCloseReads = calls - beforeClose;
      }
      return result;
    }

    // This observes the actual node method, returning its unmodified DOMRect.
    // It neither supplies source facts nor substitutes a successful guard.
    expect(
      _define(
        node,
        key,
        _MethodDescriptor(
          value: readAndClose.toJS,
          configurable: true,
          writable: true,
        ),
      ),
      true,
    );
    try {
      final current = jsonDecode(lease.requireCurrent().toDart) as Map;
      expect(current['logicalSurface'], isNotNull);
      final callsPerCurrent = calls;
      expect(callsPerCurrent, greaterThan(0));
      // The unchanged next guard has the same actual DOM reads. Revoke at
      // its final read, before that read returns to the production guard.
      closeAt = calls + callsPerCurrent;
      JSString requireClosingCurrent() => lease.requireCurrent();
      expect(requireClosingCurrent, throwsA(anything));
      expect(calls - synchronousCloseReads, closeAt);
      expect(closing, isNotNull);
    } finally {
      expect(
        descriptor == null
            ? _delete(node, key)
            : _define(node, key, descriptor),
        true,
      );
    }
    final closed = await closing!;
    expect(closed['state'], 'failed');
    expect(closed['history'], accepted['history']);
    expect(closed['factoryCalls'], 1);
    expect(node.isConnected, false);
    expect(() => lease.finish(false.toJS), throwsA(anything));
  });
}

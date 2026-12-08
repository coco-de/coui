@TestOn('browser')
library;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/src/base/surface_refraction_host.dart';
import 'package:jaspr/client.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import '../../src/model/docs_variant_row_surface_transport.dart';
import '../../src/web/client_docs_variant_row_surface.dart';
import '../../src/web/runtime_capture_entry.dart' show runtimeCaptureApp;

const _kExchangeTimeout = Duration(seconds: 8);
const _kHostCleanupTimeout = Duration(seconds: 5);

// Requires a genuine complete input HEAD and descriptor fragment in the normal
// harness. No synthetic book, fixture CSS, alternate factory or publisher.
extension type _Exchange._(JSObject _) implements JSObject {
  external factory _Exchange({
    required JSObject request,
    required JSObject? response,
    required String? error,
  });
  external JSObject get request;
  external set request(JSObject value);
  external JSObject? get response;
  external String? get error;
}
extension type _Reply(JSObject _) implements JSObject {
  external JSObject get sourceRecord;
  external JSObject get audit;
  external JSFunction get validateCurrentRead;
}

Future<void> _frame() {
  final done = Completer<void>();
  web.window.requestAnimationFrame(((JSNumber _) => done.complete()).toJS);
  return done.future;
}

Future<_Exchange> _finish(_Exchange exchange) async {
  final clock = Stopwatch()..start();
  while (exchange.response == null && exchange.error == null) {
    if (clock.elapsed > _kExchangeTimeout) {
      throw TimeoutException('Ordinary runtime exchange did not complete.');
    }
    await _frame();
  }
  return exchange;
}

String _history(_Reply reply) => jsonEncode({
  'sourceRecord': reply.sourceRecord.dartify(),
  'audit': reply.audit.dartify(),
});

void main() {
  for (final command in [
    'ready-repeat',
    'foreign-namespace',
    'equal-request-replacement',
    'rebuild-after-source',
  ]) {
    testClient('actual ordinary runtime $command', (tester) async {
      final raw = Uri.parse(web.window.location.href).fragment;
      final config = (jsonDecode(raw) as Map).cast<String, Object?>();
      final app = runtimeCaptureApp(config); // Exactly one original factory.
      late void Function(void Function()) update;
      var visible = true;
      tester.pumpComponent(
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return visible ? app : const Component.fragment([]);
          },
        ),
      );
      final all = <Element>[];
      void visit(Element element) {
        all.add(element);
        element.visitChildren(visit);
      }

      visit(tester.binding.rootElement!);
      final owners = all
          .where((element) => element.component is ClientDocsVariantRowSurface)
          .toList();
      expect(owners, hasLength(1));
      final owner = owners.single;
      final component = owner.component as ClientDocsVariantRowSurface;
      expect(component.input.sceneFactoryCalls, 1);
      final outers = web.document.querySelectorAll(
        '[data-docs-variant-row-surface-quantity]',
      );
      expect(outers.length, 1);
      final outer = outers.item(0)! as web.Element;
      expect(outer.childNodes.length, 1);
      final host = outer.childNodes.item(0)! as web.Element;
      addTearDown(() async {
        // Ordinary renderer removal precedes host/resource retirement. Public
        // binding detach alone does not remove connected Jaspr DOM.
        update(() {
          visible = false;
        });
        await _frame();
        expect(outer.isConnected, false);
        expect(host.isConnected, false);
        SurfaceRefractionHost.uninstall();
        await SurfaceRefractionHost.whenSettled(
          timeout: _kHostCleanupTimeout,
        );
        tester.binding.detachRootComponent();
      });
      _Exchange send({Map<String, Object?>? request}) {
        final exchange = _Exchange(
          request:
              (request ?? component.transport.eventRequest).jsify()!
                  as JSObject,
          response: null,
          error: null,
        );
        host.dispatchEvent(
          web.CustomEvent(
            kDocsVariantRowSurfaceEvent,
            web.CustomEventInit(detail: exchange),
          ),
        );
        return exchange;
      }

      Future<_Reply> healthy() async {
        final exchange = await _finish(send());
        expect(exchange.error, isNull);
        expect(exchange.response, isNotNull);
        final reply = _Reply(exchange.response!);
        expect(reply.validateCurrentRead.callAsFunction().dartify(), true);
        expect(component.input.sceneFactoryCalls, 1);
        final source = reply.sourceRecord.dartify()! as Map;
        final observation = source['observation']! as Map;
        expect(observation['fields'], hasLength(17));
        final audit = reply.audit.dartify()! as Map;
        expect(audit['sourceAuthenticated'], false);
        expect(audit['pairEligible'], false);
        return reply;
      }

      switch (command) {
        case 'ready-repeat':
          final first = await healthy();
          final again = await healthy();
          expect(identical(first.sourceRecord, again.sourceRecord), true);
          expect(identical(first.audit, again.audit), true);
          expect(
            identical(first.validateCurrentRead, again.validateCurrentRead),
            true,
          );
          expect(_history(first), _history(again));
        case 'foreign-namespace':
          final rejected = await _finish(
            send(
              request: {
                ...component.transport.eventRequest,
                'quantityId': 'docs-frame-context-companion-v1-unpaired',
              },
            ),
          );
          expect(rejected.error, isNotNull);
          expect(rejected.response, isNull);
          await healthy();
        case 'equal-request-replacement':
          final pending = send();
          expect(pending.response, isNull);
          expect(pending.error, isNull);
          final original = pending.request;
          pending.request =
              component.transport.eventRequest.jsify()! as JSObject;
          expect(identical(pending.request, original), false);
          final rejected = await _finish(pending);
          expect(
            rejected.error,
            contains('DOCS_VARIANT_SURFACE_REQUEST_REPLACED'),
          );
          expect(rejected.response, isNull);
          await healthy();
        case 'rebuild-after-source':
          final first = await healthy();
          final literal = _history(first);
          owner.markNeedsBuild();
          await _frame();
          expect(first.validateCurrentRead.callAsFunction().dartify(), false);
          expect(_history(first), literal);
          expect(component.input.sceneFactoryCalls, 1);
        // Old listener was removed; never dispatch a request to recache.
      }
    });
  }
}

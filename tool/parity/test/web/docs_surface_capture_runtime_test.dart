@TestOn('browser')
library;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show div;
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/web/client_box_source_protocol.dart';
import '../../src/web/docs_surface_request_head.dart';
import '../../src/web/runtime_capture_entry.dart';
import '../fixtures/docs_surface_capture_fixture.dart'
    show
        syntheticCaptureAuthority,
        syntheticCaptureRequest,
        syntheticCaptureScene;

@JS('globalThis')
external JSObject get _global;
@JS('requestAnimationFrame')
external JSNumber _raf(JSFunction callback);
@JS('Object.keys')
external JSArray<JSString> _keys(JSObject object);
extension type _Exchange._(JSObject _) implements JSObject {
  external factory _Exchange({
    required JSObject request,
    JSObject? docsSurfaceRequest,
  });
  external JSObject? get response;
  external JSObject? get docsSurfaceResponse;
  external String? get error;
}

void main() {
  for (final enabled in [false, true]) {
    testClient('normal mounted runtime keeps legacy shapes; sidecar=$enabled', (
      tester,
    ) async {
      final request = syntheticCaptureRequest();
      final descriptor = {
        'kind': kClientDocsPlaygroundSourceKind,
        'entryKey': request.key,
        'source': (request.descriptor['probes']! as List).single is Map
            ? ((request.descriptor['probes']! as List).single
                  as Map)['boxObservationSource']
            : null,
        'renderPhase': kClientBoxSourcePhase,
      };
      // Synthetic IDs test real mounting, not source authentication.
      _global.setProperty(
        kDocsSurfaceHeadRequest.toJS,
        enabled
            ? {
                'schemaVersion': 1,
                'request': request.toJson(),
                'manifestSha256': 'e' * 64,
                'authority': syntheticCaptureAuthority(request),
              }.jsify()
            : null,
      );
      addTearDown(
        () => _global.setProperty(kDocsSurfaceHeadRequest.toJS, null),
      );
      final config = <String, Object?>{
        'key': request.key,
        'component': 'button',
        'variant': request.descriptor['variant'],
        'width': 800,
        'scene': syntheticCaptureScene().toJson(),
        'currentClientBoxSource': descriptor,
      };
      tester.pumpComponent(runtimeCaptureApp(config));
      addTearDown(tester.binding.detachRootComponent);
      for (var i = 0; i < 2; i++) {
        final frame = Completer<void>();
        _raf(((JSNumber _) => frame.complete()).toJS);
        await frame.future;
      }
      final captures = <Element>[];
      void visit(Element e) {
        if (e.component case final div input
            when input.attributes?['data-parity-client-key'] == request.key) {
          captures.add(e);
        }
        e.visitChildren(visit);
      }

      visit(tester.binding.rootElement!);
      expect(captures, hasLength(1));
      final node =
          ((captures.single as RenderObjectElement).renderObject
                  as DomRenderElement)
              .node;
      final exchange = _Exchange(
        request: descriptor.jsify()! as JSObject,
        docsSurfaceRequest: enabled
            ? request.toJson().jsify()! as JSObject
            : null,
      );
      node.dispatchEvent(
        web.CustomEvent(
          kClientDocsPlaygroundSourceEvent,
          web.CustomEventInit(detail: exchange, bubbles: false),
        ),
      );
      expect(exchange.error, null);
      expect(
        _keys(exchange.response!).toDart.map((s) => s.toDart),
        hasLength(6),
      );
      final receipt = exchange.response!.getProperty<JSObject>('receipt'.toJS);
      expect(_keys(receipt).toDart, hasLength(8));
      expect(config, hasLength(6));
      if (!enabled) {
        expect(exchange.docsSurfaceResponse, null);
      } else {
        final response = exchange.docsSurfaceResponse!;
        final raw = response.getProperty<JSObject>('record'.toJS).dartify();
        final record = DocsSurfaceCaptureRecord.fromJson(raw, request: request);
        expect(record.observation.fields, hasLength(17));
        expect(
          record.observation.fields.whereType<DocsObservedField>(),
          isNotEmpty,
        );
        expect(record.observation.localEvidence.hasReferences, false);
        expect(record.readEvent!['actualPhase'], 'client-settled');
        final validate = response.getProperty<JSFunction>(
          'validateCurrentSample'.toJS,
        );
        expect(validate.callAsFunction().dartify(), true);
        final head = _global.getProperty<JSObject>(
          kDocsSurfaceHeadRequest.toJS,
        );
        final declared = head.getProperty<JSObject>('request'.toJS);
        final captureId = declared.getProperty<JSString>('captureId'.toJS);
        declared.setProperty('captureId'.toJS, 'forged-after-mount'.toJS);
        expect(validate.callAsFunction().dartify(), false);
        declared.setProperty('captureId'.toJS, captureId);
        expect(validate.callAsFunction().dartify(), true);
        // Mutate the actual supplied text leaf.
        // This selector is a test mutation target, never sampler authority.
        node.querySelector('button span')!.textContent = 'Foreign actual text';
        expect(validate.callAsFunction().dartify(), false);
        expect(jsonEncode(record.toJson()), contains('sha256:'));
      }
    });
  }
}

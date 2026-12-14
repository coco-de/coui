import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:docs_core/internal/preview/normal_playground_mounted_route.dart';
import 'package:coui_web/coui_web.dart' as coui;
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show div;
import 'package:web/web.dart' as web;

import '../components/docs_playground.dart';
import '../components/site_theme_names.dart';
import 'normal_playground_publisher.dart';
import 'normal_playground_source.dart';

@JS('globalThis')
external JSObject get _global;
@JS('Reflect.deleteProperty')
external bool _delete(JSObject object, JSString key);

const _kBridge = '__couiNormalPlaygroundCapture';

extension type _Publication._(JSObject _) implements JSObject {
  external factory _Publication({
    required String route,
    required String entryKey,
    required String sceneReference,
    required JSFunction acquire,
  });
}
extension type _Lease._(JSObject _) implements JSObject {
  external factory _Lease({
    required JSAny stage,
    required JSFunction validate,
    required JSFunction close,
    required String facts,
  });
}

NormalPlaygroundPublisher publishNormalPlayground({
  required NormalPlaygroundSource source,
  required DocsPlayground declaration,
  required Element root,
  required div capture,
}) => _Publisher(source, declaration, root, capture);

final class _Publisher implements NormalPlaygroundPublisher {
  _Publisher(this.source, this.declaration, this.root, this.capture) {
    if (_global.getProperty<JSAny?>(_kBridge.toJS) != null) {
      throw StateError('NORMAL_PLAYGROUND_PUBLICATION_ALREADY_PRESENT');
    }
    publication = _Publication(
      route: 'mounted-normal-docs-playground-state-return-v1',
      entryKey: source.entryKey,
      sceneReference: source.scene.reference,
      acquire: _acquire.toJS,
    );
    _global.setProperty(_kBridge.toJS, publication);
  }
  final NormalPlaygroundSource source;
  final DocsPlayground declaration;
  final Element root;
  final div capture;
  late final _Publication publication;
  bool _attempted = false;
  bool _disposed = false;
  final web.Element? _documentRoot = web.document.documentElement;

  Map<String, Object?> _appearance() {
    final current = web.document.documentElement;
    final descriptor = (source.payload['descriptor']! as Map)
        .cast<String, Object?>();
    final theme = current?.getAttribute(kSiteThemeAttribute);
    final style = current?.getAttribute(coui.kSurfaceStyleAttribute) ??
        coui.CoreSurfaceStyleId.defaultId.name;
    final palette = Uri.parse(web.window.location.href).queryParameters['palette'];
    if (current == null ||
        !identical(current, _documentRoot) ||
        theme != descriptor['theme'] ||
        style != descriptor['surfaceStyle'] ||
        palette != 'neutral') {
      throw StateError('NORMAL_PLAYGROUND_DECLARED_APPEARANCE_REQUIRED');
    }
    return {'theme': theme, 'surfaceStyle': style, 'palette': palette};
  }

  JSObject _acquire(JSString key, JSString reference) {
    if (_disposed ||
        _attempted ||
        key.toDart != source.entryKey ||
        reference.toDart != source.scene.reference ||
        !identical(_global.getProperty<JSAny?>(_kBridge.toJS), publication)) {
      throw StateError('NORMAL_PLAYGROUND_SINGLE_CURRENT_ACQUISITION_REQUIRED');
    }
    _attempted = true;
    source.requireCurrent();
    final appearance = _appearance();
    source.requireCurrent(result: declaration);
    if (declaration.component != source.scene.attributes['component'] ||
        declaration.panelId.isEmpty ||
        source.factoryCalls != 1) {
      throw StateError('NORMAL_PLAYGROUND_ORIGINAL_FACTORY_RETURN_REQUIRED');
    }
    final route = NormalPlaygroundMountedRoute.bind(
      captureElement: root,
      captureDeclaration: capture,
      normalDeclaration: declaration,
      componentName: declaration.component,
      sceneReference: source.scene.reference,
    );
    route.requireCurrent();
    final facts = jsonEncode({
      ...source.inputFacts(),
      ...route.facts(),
      'normalHostAppearance': appearance,
    });
    var closed = false;
    bool validate() {
      try {
        if (_disposed || closed || !identical(_global.getProperty<JSAny?>(_kBridge.toJS), publication)) return false;
        source.requireCurrent();
        _appearance();
        route.requireCurrent();
        return true;
      } on Object {
        closed = true;
        route.retire();
        return false;
      }
    }

    // Only the returned remote lease retains the route. Failure cleanup's
    // original object-group release drops it; the global one-shot publisher
    // never retains a DOM/route lease or permits reacquisition.
    void close() {
      closed = true;
      route.retire();
    }

    return _Lease(
      stage: route.stage.node,
      validate: validate.toJS,
      close: close.toJS,
      facts: facts,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    if (identical(_global.getProperty<JSAny?>(_kBridge.toJS), publication)) {
      _delete(_global, _kBridge.toJS);
    }
  }
}

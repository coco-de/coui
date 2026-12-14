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
@JS('Object.keys')
external JSArray<JSString> _objectKeys(JSObject object);
@JS('Array.isArray')
external bool _isArray(JSAny? value);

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
  web.Element? _appearanceHead;
  web.Element? _appearanceSettings;
  web.Element? _appearanceSheet;
  String? _appearanceSheetText;
  JSObject? _appearanceApi;
  JSFunction? _appearanceGetDraft;

  Map<String, Object?> _appearance() {
    final current = web.document.documentElement;
    final descriptor = (source.payload['descriptor']! as Map).cast<String, Object?>();
    final theme = current?.getAttribute(kSiteThemeAttribute);
    final style = current?.getAttribute(coui.kSurfaceStyleAttribute) ?? coui.CoreSurfaceStyleId.defaultId.name;
    final palette = Uri.parse(web.window.location.href).queryParameters['palette'];
    if (current == null ||
        !identical(current, _documentRoot) ||
        theme != descriptor['theme'] ||
        style != descriptor['surfaceStyle'] ||
        palette != 'neutral') {
      throw StateError('NORMAL_PLAYGROUND_DECLARED_APPEARANCE_REQUIRED');
    }
    // These are the existing normal appearance script's public outputs. The
    // URL selects an input; it does not prove the preset actually consumed it.
    final head = web.document.head;
    final settings = web.document.getElementById('docs-appearance');
    final sheet = web.document.getElementById('docs-preset-css');
    final expectedPreset = 'coui-$theme';
    final api = _global.getProperty<JSAny?>('couiDocsTheme'.toJS);
    if (head == null ||
        settings == null ||
        sheet == null ||
        web.document.querySelectorAll('#docs-appearance').length != 1 ||
        web.document.querySelectorAll('#docs-preset-css').length != 1 ||
        settings.localName != 'script' ||
        settings.getAttribute('src') != '/docs-appearance.js' ||
        !identical(settings.parentNode, head) ||
        sheet.localName != 'style' ||
        !identical(sheet.parentNode, head) ||
        settings.getAttribute('data-selected') != expectedPreset ||
        settings.hasAttribute('data-palette') ||
        settings.hasAttribute('data-preset') ||
        api == null ||
        !api.isA<JSObject>() ||
        _isArray(api)) {
      throw StateError('NORMAL_PLAYGROUND_ACTUAL_NEUTRAL_PRESET_REQUIRED');
    }
    final themeApi = api as JSObject;
    final getDraft = themeApi.getProperty<JSAny?>('getDraft'.toJS);
    if (getDraft == null || !getDraft.isA<JSFunction>()) {
      throw StateError('NORMAL_PLAYGROUND_PUBLIC_DRAFT_READER_REQUIRED');
    }
    final readDraft = getDraft as JSFunction;
    final draft = readDraft.callAsFunction(themeApi, expectedPreset.toJS);
    if (draft == null ||
        !draft.isA<JSObject>() ||
        _isArray(draft) ||
        _objectKeys(draft as JSObject).length != 0) {
      throw StateError('NORMAL_PLAYGROUND_PRISTINE_NEUTRAL_PRESET_REQUIRED');
    }
    final sheetText = sheet.textContent;
    if (sheetText == null || sheetText.isEmpty ||
        (_appearanceSettings != null &&
            (!identical(head, _appearanceHead) ||
                !identical(settings, _appearanceSettings) ||
                !identical(sheet, _appearanceSheet) ||
                sheetText != _appearanceSheetText ||
                !identical(themeApi, _appearanceApi) ||
                !identical(readDraft, _appearanceGetDraft)))) {
      throw StateError('NORMAL_PLAYGROUND_ACTUAL_PRESET_CHANGED');
    }
    _appearanceHead ??= head;
    _appearanceSettings ??= settings;
    _appearanceSheet ??= sheet;
    _appearanceSheetText ??= sheetText;
    _appearanceApi ??= themeApi;
    _appearanceGetDraft ??= readDraft;
    return {
      'theme': theme,
      'surfaceStyle': style,
      'palette': palette,
      'selectedPreset': expectedPreset,
      'paletteAttribute': settings.getAttribute('data-palette'),
      'presetAttribute': settings.getAttribute('data-preset'),
      'pristineNeutralDraft': true,
      'actualPresetSheetRetained': true,
    };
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

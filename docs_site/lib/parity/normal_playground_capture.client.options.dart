// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/client.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:dir_picker/dir_picker.dart' as _dir_picker;
import 'package:docs_core/components/web_preview.dart' deferred as _web_preview;
import 'package:docs_site/components/docs_playground.dart'
    deferred as _docs_playground;
import 'package:docs_site/components/docs_search.dart' deferred as _docs_search;
import 'package:docs_site/components/flutter_preview.dart'
    deferred as _flutter_preview;
import 'package:docs_site/components/site_preset_swatches.dart'
    deferred as _site_preset_swatches;
import 'package:docs_site/parity/normal_playground_capture.dart'
    deferred as _normal_playground_capture;
import 'package:file_drop/file_drop_web.dart' as _file_drop_web;
import 'package:file_saver_ffi/file_saver_ffi.dart' as _file_saver_ffi;
import 'package:flutter_keyboard_visibility_temp_fork/flutter_keyboard_visibility_web.dart'
    as _flutter_keyboard_visibility_web;
import 'package:quill_native_bridge_web/quill_native_bridge_web.dart'
    as _quill_native_bridge_web;
import 'package:url_launcher_web/url_launcher_web.dart' as _url_launcher_web;

/// Default [ClientOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'normal_playground_capture.client.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultClientOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ClientOptions get defaultClientOptions => ClientOptions(
  initialize: () {
    final Registrar registrar = webPluginRegistrar;
    _dir_picker.DirPickerWeb.registerWith(registrar);
    _file_drop_web.FileDropWeb.registerWith(registrar);
    _file_saver_ffi.FileSaverWeb.registerWith(registrar);
    _flutter_keyboard_visibility_web
        .FlutterKeyboardVisibilityTempForkWeb.registerWith(registrar);
    _quill_native_bridge_web.QuillNativeBridgeWeb.registerWith(registrar);
    _url_launcher_web.UrlLauncherPlugin.registerWith(registrar);
    registrar.registerMessageHandler();
  },
  clients: _$clients,
);

// A top-level function, so hot reload picks up added or removed clients.
Map<String, ClientLoader> _$clients() => {
  'docs_core:web_preview': ClientLoader(
    (p) => _web_preview.WebPreview(
      component: p.get<String>('component'),
      variant: p.get<String?>('variant'),
      panelId: p.get<String?>('panelId'),
      chainStep: p.get<int?>('chainStep'),
    ),
    loader: _web_preview.loadLibrary,
    libraryId: kDebugMode
        ? 'package:docs_core/components/web_preview.dart'
        : null,
  ),
  'docs_playground': ClientLoader(
    (p) => _docs_playground.DocsPlayground(
      component: p.get<String>('component'),
      panelId: p.get<String>('panelId'),
    ),
    loader: _docs_playground.loadLibrary,
    libraryId: kDebugMode
        ? 'package:docs_site/components/docs_playground.dart'
        : null,
  ),
  'docs_search': ClientLoader(
    (p) => _docs_search.DocsSearch(),
    loader: _docs_search.loadLibrary,
    libraryId: kDebugMode
        ? 'package:docs_site/components/docs_search.dart'
        : null,
  ),
  'flutter_preview': ClientLoader(
    (p) => _flutter_preview.FlutterPreview(
      component: p.get<String>('component'),
      variant: p.get<String?>('variant'),
      panelId: p.get<String?>('panelId'),
    ),
    loader: _flutter_preview.loadLibrary,
    libraryId: kDebugMode
        ? 'package:docs_site/components/flutter_preview.dart'
        : null,
  ),
  'site_preset_swatches': ClientLoader(
    (p) => _site_preset_swatches.SitePresetSwatches(
      compact: p.get<bool>('compact'),
      showName: p.get<bool>('showName'),
    ),
    loader: _site_preset_swatches.loadLibrary,
    libraryId: kDebugMode
        ? 'package:docs_site/components/site_preset_swatches.dart'
        : null,
  ),
  'normal_playground_capture': ClientLoader(
    (p) => _normal_playground_capture.NormalPlaygroundCapture(
      payload: p.get<String>('payload'),
    ),
    loader: _normal_playground_capture.loadLibrary,
    libraryId: kDebugMode
        ? 'package:docs_site/parity/normal_playground_capture.dart'
        : null,
  ),
};

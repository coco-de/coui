// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/server.dart';
import 'package:docs_core/components/web_preview.dart' as _web_preview;
import 'package:docs_site/components/docs_playground.dart' as _docs_playground;
import 'package:docs_site/components/docs_search.dart' as _docs_search;
import 'package:docs_site/components/flutter_preview.dart' as _flutter_preview;
import 'package:docs_site/components/site_preset_swatches.dart'
    as _site_preset_swatches;
import 'package:docs_site/parity/normal_playground_capture.dart'
    as _normal_playground_capture;

/// Default [ServerOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'normal_playground_capture.server.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultServerOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ServerOptions get defaultServerOptions => ServerOptions(
  clientId: 'parity/normal_playground_capture.client.dart.js',
  clients: {
    _web_preview.WebPreview: ClientTarget<_web_preview.WebPreview>(
      'docs_core:web_preview',
      params: __web_previewWebPreview,
    ),
    _docs_playground.DocsPlayground:
        ClientTarget<_docs_playground.DocsPlayground>(
          'docs_playground',
          params: __docs_playgroundDocsPlayground,
        ),
    _docs_search.DocsSearch: ClientTarget<_docs_search.DocsSearch>(
      'docs_search',
    ),
    _flutter_preview.FlutterPreview:
        ClientTarget<_flutter_preview.FlutterPreview>(
          'flutter_preview',
          params: __flutter_previewFlutterPreview,
        ),
    _site_preset_swatches.SitePresetSwatches:
        ClientTarget<_site_preset_swatches.SitePresetSwatches>(
          'site_preset_swatches',
          params: __site_preset_swatchesSitePresetSwatches,
        ),
    _normal_playground_capture.NormalPlaygroundCapture:
        ClientTarget<_normal_playground_capture.NormalPlaygroundCapture>(
          'normal_playground_capture',
          params: __normal_playground_captureNormalPlaygroundCapture,
        ),
  },
  styles: () => [],
);

Map<String, Object?> __web_previewWebPreview(_web_preview.WebPreview c) => {
  'component': c.component,
  'variant': c.variant,
  'panelId': c.panelId,
  'chainStep': c.chainStep,
};
Map<String, Object?> __docs_playgroundDocsPlayground(
  _docs_playground.DocsPlayground c,
) => {'component': c.component, 'panelId': c.panelId};
Map<String, Object?> __flutter_previewFlutterPreview(
  _flutter_preview.FlutterPreview c,
) => {'component': c.component, 'variant': c.variant, 'panelId': c.panelId};
Map<String, Object?> __site_preset_swatchesSitePresetSwatches(
  _site_preset_swatches.SitePresetSwatches c,
) => {'compact': c.compact, 'showName': c.showName};
Map<String, Object?> __normal_playground_captureNormalPlaygroundCapture(
  _normal_playground_capture.NormalPlaygroundCapture c,
) => {'payload': c.payload};

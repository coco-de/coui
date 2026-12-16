/// Real client execution for previews whose final state cannot exist in SSR.
library;

import 'dart:async';
import 'dart:convert';

import 'package:coui_web/coui_web.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/web_playground_view.dart';
import 'package:docs_core/internal/preview/web_scene.dart';
import 'package:docs_core/previews/web_registry.dart';
import 'package:docs_core/site_head.dart' show docsContentTheme;
import 'package:jaspr/client.dart' as client show runApp;

import '../model/docs_scene_frame_context.dart';
import 'client_docs_button_paint_source.dart';
import 'client_docs_measurement_frame.dart';
import 'client_docs_measurement_frame_context.dart';
import 'client_docs_playground_source.dart';
import 'client_docs_variant_row_surface.dart';
import 'client_stage_callback_source.dart';
import 'client_visual_value_source.dart';
import 'current_client_box_source.dart';
import 'docs_measurement_frame_book_bootdata.dart';

void main() {
  final config = (jsonDecode(Uri.decodeComponent(Uri.base.fragment)) as Map)
      .cast<String, Object?>();
  if (!config.containsKey('docsMeasurementFrameContext') &&
      hasDocsMeasurementFrameBookReference(config)) {
    final resolved = resolveDocsMeasurementFrameBookBootdata(config);
    client.runApp(runtimeCaptureApp(resolved));
    return;
  }
  client.runApp(runtimeCaptureApp(config));
}

/// The exact client harness, also mountable by browser contract tests.
Component runtimeCaptureApp(Map<String, Object?> config) {
  final sceneFrameContext = config['sceneFrameContext'];
  if (sceneFrameContext != null) {
    DocsSceneFrameContextProfile.fromName(sceneFrameContext as String);
  }
  final normalContext = ClientDocsVariantRowSurface.fromContextConfig(config);
  if (normalContext != null) {
    return Component.fragment([
      Style(styles: docsContentTheme().styles),
      CoUIWeb(
        theme: .coui,
        locale: const Locale('en', 'US'),
        child: normalContext,
      ),
    ]);
  }
  final ordinary = ClientDocsVariantRowSurface.fromConfig(config);
  if (ordinary != null) {
    return Component.fragment([
      Style(styles: docsContentTheme().styles),
      CoUIWeb(theme: .coui, child: ordinary),
    ]);
  }
  final frameContext = ClientDocsMeasurementFrameContext.fromConfig(config);
  if (frameContext != null) {
    return Component.fragment([
      Style(styles: docsContentTheme().styles),
      CoUIWeb(
        theme: .coui,
        child: buildWebPlaygroundRoot(frameContext),
      ),
    ]);
  }
  final measurementFrame = ClientDocsMeasurementFrame.fromConfig(config);
  if (measurementFrame != null) {
    return Component.fragment([
      Style(styles: docsContentTheme().styles),
      CoUIWeb(
        theme: .coui,
        child: buildWebPlaygroundRoot(measurementFrame),
      ),
    ]);
  }
  final observer =
      ClientDocsButtonPaintSource.fromConfig(config) ??
      ClientDocsPlaygroundSource.fromConfig(config) ??
      ClientStageCallbackSource.fromConfig(config) ??
      ClientVisualValueSource.fromConfig(config);
  return _normalCaptureApp(config, observer);
}

/// The canonical Root retains this producer's actual prefactory scene/ports.
/// This uses the same normal harness and factory as the public tool entry.
Component runtimeCaptureOriginalRoleRootApp(
  Map<String, Object?> config,
  ClientDocsButtonPaintSource producer,
) {
  if (producer.rootSelectedScene == null) {
    throw StateError('Root-selected original role producer required');
  }
  return _normalCaptureApp(config, producer);
}

Component _normalCaptureApp(
  Map<String, Object?> config,
  CurrentClientBoxSource? observer,
) {
  final sceneFrameContext = config['sceneFrameContext'];
  return Component.fragment([
    Style(styles: docsContentTheme().styles),
    CoUIWeb(
      theme: .coui,
      // The client root owns document language after mounting. Keep its normal
      // negotiation unless this separate, closed capture profile was requested.
      locale: sceneFrameContext == null ? null : const Locale('ko'),
      child: observer == null
          ? _CaptureStage(config)
          : _ObservedCaptureStage(config, observer),
    ),
  ]);
}

class _CaptureStage extends StatelessComponent {
  const _CaptureStage(this.config);

  final Map<String, Object?> config;

  @override
  Component build(BuildContext context) {
    return _buildCaptureStage(config, context).capture;
  }
}

class _ObservedCaptureStage extends StatefulComponent {
  const _ObservedCaptureStage(this.config, this.observer);

  final Map<String, Object?> config;
  final CurrentClientBoxSource observer;

  @override
  State<_ObservedCaptureStage> createState() => _ObservedCaptureStageState();
}

class _ObservedCaptureStageState extends State<_ObservedCaptureStage> {
  int _buildGeneration = 0;

  @override
  Component build(BuildContext context) {
    final built = _buildCaptureStage(
      component.config,
      context,
      observer: component.observer,
    );
    final capture = built.capture;
    final observer = component.observer;
    if (observer is CurrentDocumentationClientSource) {
      final scene = built.scene;
      final content = built.content;
      final host = built.host;
      if (scene == null ||
          content == null ||
          host == null ||
          host.runtimeType != div) {
        throw StateError('CLIENT_PLAYGROUND_NORMAL_DOCS_RETURN_REQUIRED');
      }
      observer.recordDocumentationBuild(
        scene: scene,
        content: content,
        host: host as div,
        capture: capture,
      );
    }
    component.observer.recordBuild(capture.children.single, capture);
    final generation = ++_buildGeneration;
    if (observer is ClientDocsButtonPaintSource) {
      // Retain the original Element/generation and declarations recorded above.
      // The microtask follows the synchronous FIFO child-owner registration.
      final rootElement = context as Element;
      bool currentGeneration() =>
          mounted && rootElement.mounted && generation == _buildGeneration;
      context.binding.addPostFrameCallback(() {
        if (!currentGeneration()) return;
        // Errors retain the normal unhandled asynchronous zone behavior.
        // No catch turns an arm failure into readiness or a new observer.
        unawaited(
          Future<void>.microtask(() {
            if (!currentGeneration()) return;
            observer.arm(rootElement, isMounted: currentGeneration);
          }),
        );
      });
    } else {
      context.binding.addPostFrameCallback(() {
        if (mounted && generation == _buildGeneration) {
          component.observer.arm(
            context as Element,
            isMounted: () => mounted && generation == _buildGeneration,
          );
        }
      });
    }
    return capture;
  }

  @override
  void didUpdateComponent(covariant _ObservedCaptureStage oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (!identical(oldComponent.observer, component.observer)) {
      oldComponent.observer.dispose();
      _buildGeneration++;
    }
  }

  @override
  void dispose() {
    _buildGeneration++;
    component.observer.dispose();
    super.dispose();
  }
}

typedef _NormalCaptureBuild = ({
  div capture,
  DocsScene? scene,
  Component? content,
  Component? host,
});

_NormalCaptureBuild _buildCaptureStage(
  Map<String, Object?> config,
  BuildContext context, {
  CurrentClientBoxSource? observer,
}) {
  final component = config['component']! as String;
  final variant = config['variant']! as String;
  final rootScene = observer is ClientDocsButtonPaintSource
      ? observer.rootSelectedScene
      : null;
  final scene =
      rootScene ??
      (config['scene'] == null
          ? null
          : DocsScene.fromJson((config['scene']! as Map).cast()));
  if (scene != null && scene.reference != variant) {
    throw StateError('Documentation scene input/reference mismatch');
  }
  if (scene != null && observer is ClientDocsButtonPaintSource) {
    observer.prepareDocumentationBuild(scene);
  }
  // Each normal factory runs exactly once. Only this private tool record
  // retains its actual return; the published docs/kit API is unchanged.
  final content = scene == null
      ? null
      : observer is ClientDocsButtonPaintSource && scene.tag == 'VariantRow'
      ? observer.buildOriginalVariantRow(scene)
      : renderWebScene(scene);
  final host = scene == null ? null : docsSceneHost(scene, content!);
  final registry =
      host ??
      kWebPreviewRegistry[component]!(
        context,
        variant == 'default' ? null : variant,
      );
  final capture = div(
    [registry],
    attributes: {
      'data-parity-key': config['key']! as String,
      if (scene != null) 'data-parity-client-key': config['key']! as String,
    },
    styles: Styles(
      raw: {'display': 'flex', 'width': '${config['width']}px'},
    ),
  );
  return (capture: capture, scene: scene, content: content, host: host);
}

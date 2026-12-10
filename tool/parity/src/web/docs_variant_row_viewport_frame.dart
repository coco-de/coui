import 'dart:convert';

import 'package:universal_web/web.dart' as web;

import '../model/docs_variant_row_viewport_frame.dart';
import 'docs_variant_row_surface.dart';

/// The unchanged normal document/owner and its actual whole viewport.
/// This reads no pixels, changes no layout, and accepts no execution callback.
final class WebDocsVariantRowViewportFrame {
  WebDocsVariantRowViewportFrame.bind({
    required this.spec,
    required this.read,
  }) {
    spec.requireRequest(read.surface.body.input.bodyCase.originalRequest);
    _document = web.document;
    _documentElement = web.document.documentElement;
    _root = read.surface.geometry.node;
    _stage = read.surface.body.bodyRender.node;
    _rootParent = _root.parentNode;
    _stageParent = _stage.parentNode;
    _initial = jsonEncode(_facts());
  }

  final DocsVariantRowViewportFrameSpec spec;
  final WebDocsVariantRowSurfaceRead read;
  late final web.Document _document;
  late final web.Element? _documentElement;
  late final web.Element _root;
  late final web.Element _stage;
  late final web.Node? _rootParent;
  late final web.Node? _stageParent;
  late final String _initial;
  bool _retired = false;

  void retire() => _retired = true;

  Map<String, Object?> requireCurrent() {
    final facts = _facts();
    if (jsonEncode(facts) != _initial) {
      throw StateError('DOCS_VIEWPORT_FRAME_GEOMETRY_CHANGED');
    }
    return facts;
  }

  Map<String, Object?> _facts() {
    final surface = read.surface;
    read.requireFor(surface, surface.body.input.bodyCase.originalRequest);
    final visual = web.window.visualViewport;
    if (_retired ||
        !identical(web.document, _document) ||
        !identical(web.document.documentElement, _documentElement) ||
        !identical(surface.geometry.node, _root) ||
        !identical(surface.body.bodyRender.node, _stage) ||
        !identical(_root.parentNode, _rootParent) ||
        !identical(_stage.parentNode, _stageParent) ||
        !_root.isConnected ||
        !_stage.isConnected ||
        web.window.innerWidth != spec.width ||
        web.window.innerHeight != spec.height ||
        web.window.devicePixelRatio != spec.pixelRatio ||
        web.window.scrollX != 0 ||
        web.window.scrollY != 0 ||
        visual == null ||
        visual.width != spec.width ||
        visual.height != spec.height ||
        visual.scale != 1 ||
        visual.offsetLeft != 0 ||
        visual.offsetTop != 0) {
      throw StateError('DOCS_VIEWPORT_FRAME_ACTUAL_ORIGIN_VIEW_REQUIRED');
    }
    Map<String, double> rect(web.Element element) {
      final r = element.getBoundingClientRect();
      final values = [r.left, r.top, r.right, r.bottom, r.width, r.height];
      if (values.any((value) => !value.isFinite)) {
        throw StateError('DOCS_VIEWPORT_FRAME_FINITE_OWNER_REQUIRED');
      }
      return {
        'left': r.left,
        'top': r.top,
        'right': r.right,
        'bottom': r.bottom,
        'width': r.width,
        'height': r.height,
      };
    }

    return {
      'spec': spec.toJson(),
      'frame': {
        'x': web.window.scrollX,
        'y': web.window.scrollY,
        'width': web.window.innerWidth,
        'height': web.window.innerHeight,
      },
      'view': {
        'logicalWidth': web.window.innerWidth,
        'logicalHeight': web.window.innerHeight,
        'devicePixelRatio': web.window.devicePixelRatio,
        'scrollX': web.window.scrollX,
        'scrollY': web.window.scrollY,
        'visualScale': visual.scale,
        'visualOffsetLeft': visual.offsetLeft,
        'visualOffsetTop': visual.offsetTop,
      },
      'documentURL': web.window.location.href,
      'rootRect': rect(_root),
      'stageRect': rect(_stage),
      'normalSceneFactoryCalls': surface.body.input.sceneFactoryCalls,
      'requestValueSha256': surface.body.input.bodyCase.originalRequest.sha256,
      'bodyCaseValueSha256': surface.body.input.bodyCase.caseSha256,
      'target': 'same-held-VariantRow-whole-viewport',
      ...DocsVariantRowViewportFrameSpec.unproved,
    };
  }
}

import 'dart:convert';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show div;
import 'package:universal_web/web.dart' as web;

import '../model/docs_normal_capture_context.dart';
import '../model/docs_surface_capture_request.dart';
import 'docs_button_consumed_surface.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_surface.dart';

/// One real normal host origin, retained before the sole selected read.
final class WebDocsNormalCaptureContext {
  WebDocsNormalCaptureContext._(
    this.profile,
    this.request,
    this.captureElement,
    this.declaration,
    this.hostElement,
    this._capture,
    this._host,
  ) {
    _edges = _currentEdges();
  }

  factory WebDocsNormalCaptureContext.bind({
    required DocsNormalCaptureProfile profile,
    required DocsSurfaceCaptureRequest request,
    required DomElement captureElement,
    required DomComponent declaration,
    required Element hostElement,
  }) {
    DocsNormalCaptureProfile.fromRequest(request);
    final render = captureElement.renderObject;
    final normalHost = hostElement.component;
    if (normalHost is! div) {
      throw StateError('DOCS_NORMAL_CONTEXT_NORMAL_HOST_REQUIRED');
    }
    final hostOutput = requireWebDocsVariantRowDivOutput(
      hostElement,
      normalHost,
    );
    final host = hostOutput.renderObject;
    if (!identical(captureElement.component, declaration) ||
        render is! DomRenderElement ||
        host is! DomRenderElement ||
        !identical(host.node.parentNode, render.node)) {
      throw StateError('DOCS_NORMAL_CONTEXT_HOST_REQUIRED');
    }
    return WebDocsNormalCaptureContext._(
      profile,
      request,
      captureElement,
      declaration,
      hostElement,
      render,
      host,
    )..requireCurrent();
  }

  final DocsNormalCaptureProfile profile;
  final DocsSurfaceCaptureRequest request;
  final DomElement captureElement;
  final DomComponent declaration;
  final Element hostElement;
  final DomRenderElement _capture;
  final DomRenderElement _host;
  late final List<Object?> _edges;
  String? _hostJson;
  WebDocsVariantRowSurfaceRead? _selected;
  DocsNormalCaptureContextReceipt? _receipt;
  String? _consumedJson;
  List<web.Element>? _consumedOwners;
  String? _checkpointJson;
  Object? _failure;
  late StackTrace _failureStack;

  List<Object?> _currentEdges() => [
    captureElement.component,
    captureElement.parent,
    captureElement.slot,
    captureElement.slot.target,
    captureElement.renderObject,
    hostElement.component,
    hostElement.parent,
    hostElement.slot,
    hostElement.slot.target,
    hostElement.slot.target?.renderObject,
    _capture.node,
    _capture.node.parentNode,
    _host.node,
    _host.node.parentNode,
    web.document,
    web.document.documentElement,
  ];

  Map<String, Object?> _hostFacts() {
    final css = web.window.getComputedStyle(_capture.node);
    if (!_capture.node.isConnected ||
        !_host.node.isConnected ||
        !identical(_host.node.parentNode, _capture.node) ||
        web.window.innerWidth != profile.logicalWidth ||
        web.window.innerHeight != profile.logicalHeight ||
        web.window.devicePixelRatio != profile.devicePixelRatio ||
        css.width != '${profile.logicalWidth}px') {
      throw StateError('DOCS_NORMAL_CONTEXT_VIEW_OR_ALLOCATION_CHANGED');
    }
    return {
      'normalDeclaration': webButtonDeclaration(declaration),
      'captureCss': _css(_capture.node),
      'normalHostCss': _css(_host.node),
      'viewportWidth': web.window.innerWidth,
      'viewportHeight': web.window.innerHeight,
      'devicePixelRatio': web.window.devicePixelRatio,
      'visualViewportScale': web.window.visualViewport?.scale,
      'documentLanguage': web.document.documentElement?.getAttribute('lang'),
    };
  }

  /// A changed context is terminal for this retained host; it is not recached.
  void requireCurrent() {
    final failure = _failure;
    if (failure != null) Error.throwWithStackTrace(failure, _failureStack);
    try {
      _requireCurrent();
    } on Object catch (error, stack) {
      _failure = error;
      _failureStack = stack;
      rethrow;
    }
  }

  void _requireCurrent() {
    final current = _currentEdges();
    if (current.length != _edges.length ||
        current.indexed.any((p) => !identical(p.$2, _edges[p.$1])) ||
        !_capture.node.isConnected ||
        !_host.node.isConnected ||
        (_hostJson != null && jsonEncode(_hostFacts()) != _hostJson)) {
      throw StateError('DOCS_NORMAL_CONTEXT_HOST_CHANGED');
    }
    final selected = _selected;
    if (selected != null) {
      selected.requireFor(selected.surface, request);
      final owners = _owners(selected);
      final held = _consumedOwners!;
      if (owners.length != held.length ||
          owners.indexed.any((p) => !identical(p.$2, held[p.$1])) ||
          jsonEncode(_consumed(selected)) != _consumedJson) {
        throw StateError('DOCS_NORMAL_CONTEXT_CONSUMPTION_CHANGED');
      }
    }
  }

  /// Source is already sealed; a failed context read cannot erase it.
  DocsNormalCaptureContextReceipt read({
    required WebDocsVariantRowSurfaceRead selectedRead,
    required Map<String, Object?> checkpoint,
  }) {
    try {
      return _read(selectedRead: selectedRead, checkpoint: checkpoint);
    } on Object catch (error, stack) {
      _failure ??= error;
      _failureStack = stack;
      rethrow;
    }
  }

  DocsNormalCaptureContextReceipt _read({
    required WebDocsVariantRowSurfaceRead selectedRead,
    required Map<String, Object?> checkpoint,
  }) {
    requireCurrent();
    if (!identical(selectedRead.surface.body.hostElement, hostElement) ||
        !identical(selectedRead.surface.recipe.request, request) ||
        (_selected != null && !identical(_selected, selectedRead))) {
      throw StateError('DOCS_NORMAL_CONTEXT_FOREIGN_SELECTED_READ');
    }
    selectedRead.requireFor(selectedRead.surface, request);
    final serializedCheckpoint = jsonEncode(checkpoint);
    if (_checkpointJson != null && _checkpointJson != serializedCheckpoint) {
      throw StateError('DOCS_NORMAL_CONTEXT_CHECKPOINT_CHANGED');
    }
    final retained = _receipt;
    if (retained != null) return retained;
    _hostJson = jsonEncode(_hostFacts());
    final consumed = _consumed(selectedRead);
    final result = DocsNormalCaptureContextReceipt(
      profile: profile,
      request: request,
      sourceRecord: selectedRead.record,
      bodyCaseValueSha256: selectedRead.surface.body.input.bodyCase.caseSha256,
      platform: 'web',
      consumed: consumed,
      checkpoint: {...checkpoint, 'frameId': null, 'sourceProofId': null},
    );
    _selected = selectedRead;
    _consumedOwners = _owners(selectedRead);
    _consumedJson = jsonEncode(consumed);
    _receipt = result;
    _checkpointJson = serializedCheckpoint;
    requireCurrent();
    return result;
  }

  List<web.Element> _owners(WebDocsVariantRowSurfaceRead selected) {
    final surface = selected.surface;
    final result = [
      _capture.node,
      _host.node,
      surface.body.bodyRender.node,
      surface.geometry.node,
      surface.paint.node,
      surface.text.node,
    ];
    for (
      web.Element? current = surface.text.node.parentElement;
      current != null;
      current = current.parentElement
    ) {
      result.add(current);
    }
    return result;
  }

  Map<String, Object?> _consumed(WebDocsVariantRowSurfaceRead selected) {
    final surface = selected.surface;
    final label = surface.button.child;
    if (label is! coui.Text) {
      throw StateError('DOCS_NORMAL_CONTEXT_ORIGINAL_TEXT_REQUIRED');
    }
    final language = _language(surface.text.node);
    final direction = web.window.getComputedStyle(surface.text.node).direction;
    if (language['effectiveLanguage'] != profile.localeTag ||
        direction != profile.textDirection) {
      throw StateError('DOCS_NORMAL_CONTEXT_LANGUAGE_OR_DIRECTION_CHANGED');
    }
    return {
      'host': {
        'origin': 'actual-normal-declared-capture-and-docs-scene-host',
        'declaration': webButtonDeclaration(declaration),
        'captureCss': _css(_capture.node),
        'containingBlockChain': _ancestors(surface.geometry.node),
      },
      'view': {
        'origin': 'actual-owned-window-and-visual-viewport',
        'logicalWidth': web.window.innerWidth,
        'logicalHeight': web.window.innerHeight,
        'devicePixelRatio': web.window.devicePixelRatio,
        'visualViewportScale': web.window.visualViewport?.scale,
      },
      'stage': {
        'origin': 'retained-original-normal-docs-stage',
        'computedCss': _css(surface.body.bodyRender.node),
        'incomingBoxConstraints': null,
        'limitation': 'CSS layout facts are not Native BoxConstraints.',
      },
      'roles': {
        'geometry': _css(surface.geometry.node),
        'paint': _css(surface.paint.node),
        'text': _css(surface.text.node),
      },
      'locale': language,
      'direction': {
        'origin': 'actual-retained-text-computed-style',
        'usedDirection': direction,
        'writingMode': web.window
            .getComputedStyle(surface.text.node)
            .writingMode,
      },
      'textScaling': {
        'origin': 'original-Text-declaration-and-actual-CSS-context',
        'declaredTextScaler': label.textScaler,
        'computedTextScaleVariable': web.window
            .getComputedStyle(surface.text.node)
            .getPropertyValue('--coui-text-scale'),
        'computedTextSizeAdjust': web.window
            .getComputedStyle(surface.text.node)
            .getPropertyValue('text-size-adjust'),
        'computedZoom': web.window
            .getComputedStyle(surface.text.node)
            .getPropertyValue('zoom'),
        'limitation': 'A null declared scaler is not a proved factor of1.',
      },
    };
  }
}

Map<String, Object?> _css(web.Element node) {
  final css = web.window.getComputedStyle(node);
  return {
    'tag': node.localName,
    for (final name in const [
      'display',
      'position',
      'width',
      'height',
      'min-width',
      'max-width',
      'min-height',
      'max-height',
      'box-sizing',
      'overflow',
      'flex',
      'align-self',
      'direction',
      'writing-mode',
    ])
      name: css.getPropertyValue(name),
  };
}

List<Map<String, Object?>> _ancestors(web.Element node) {
  final result = <Map<String, Object?>>[];
  for (
    web.Element? current = node.parentElement;
    current != null;
    current = current.parentElement
  ) {
    result.add(_css(current));
  }
  return result;
}

Map<String, Object?> _language(web.Element node) {
  String? effective;
  var found = false;
  final declarations = <Map<String, Object?>>[];
  for (
    web.Element? current = node;
    current != null;
    current = current.parentElement
  ) {
    final value = current.getAttribute('lang');
    declarations.add({'tag': current.localName, 'language': value});
    if (!found && value != null) {
      effective = value;
      found = true;
    }
  }
  return {
    'origin': 'actual-retained-text-ancestor-language-attributes',
    'effectiveLanguage': effective,
    'declarations': declarations,
  };
}

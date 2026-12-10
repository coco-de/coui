import 'dart:convert';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/web_scene.dart';
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show div;
import 'package:universal_web/web.dart' as web;

import '../model/docs_surface_capture_request.dart';
import '../model/docs_variant_row_body.dart';

/// Retains one actual normal scene/host return before any mount or observation.
/// It never calls the selection factory separately or substitutes a frame.
final class WebDocsVariantRowBodyInput {
  WebDocsVariantRowBodyInput({required this.bodyCase, required this.scene}) {
    bodyCase.requireScene(scene);
    if (!bodyCase.supportsBody) {
      throw StateError('DOCS_VARIANT_BODY_UNSUPPORTED');
    }
    _sceneFactoryCalls++;
    final returned = renderWebScene(scene);
    if (returned is! div ||
        returned.children.length != 1 ||
        returned.children.single is! coui.Button) {
      throw StateError('DOCS_VARIANT_BODY_NORMAL_RETURN_REQUIRED');
    }
    body = returned;
    originalReturn = returned.children.single as coui.Button;
    final hosted = docsSceneHost(scene, body);
    if (hosted is! div) {
      throw StateError('DOCS_VARIANT_BODY_NORMAL_HOST_REQUIRED');
    }
    host = hosted;
    _bodyChildren = List.of(body.children);
    _hostChildren = List.of(host.children);
    _declarations = _inputValues();
  }

  final DocsVariantRowBodyCase bodyCase;
  final DocsScene scene;
  late final div body;
  late final div host;
  late final coui.Button originalReturn;
  int _sceneFactoryCalls = 0;
  int get sceneFactoryCalls => _sceneFactoryCalls;
  WebDocsVariantRowBodyWitness? _witness;
  late final List<Component> _bodyChildren;
  late final List<Component> _hostChildren;
  late final String _declarations;

  void requireCurrent() {
    bodyCase.requireScene(scene);
    if (sceneFactoryCalls != 1 ||
        !_identities(body.children, _bodyChildren) ||
        !_identities(host.children, _hostChildren) ||
        body.children.length != 1 ||
        !identical(body.children.single, originalReturn) ||
        _declarations != _inputValues()) {
      throw StateError('DOCS_VARIANT_BODY_INPUT_CHANGED');
    }
  }

  String _inputValues() => jsonEncode({
    'scene': scene.toJson(),
    'body': _divValues(body),
    'host': _divValues(host),
    'selection': scene.selections.single.toJson(),
  });
}

/// Exact normal host/stage/selected-return mounted identities, not field proof.
final class WebDocsVariantRowBodyWitness {
  WebDocsVariantRowBodyWitness._(this.input, this.hostElement, this._initial);

  factory WebDocsVariantRowBodyWitness.bind({
    required WebDocsVariantRowBodyInput input,
    required Element hostElement,
  }) {
    final existing = input._witness;
    if (existing != null) {
      if (!identical(existing.hostElement, hostElement)) {
        throw StateError('DOCS_VARIANT_BODY_MOUNT_REPLACED');
      }
      existing.requireCurrent();
      return existing;
    }
    final witness = WebDocsVariantRowBodyWitness._(
      input,
      hostElement,
      _read(input, hostElement),
    );
    input._witness = witness;
    return witness;
  }

  final WebDocsVariantRowBodyInput input;
  final Element hostElement;
  final _BodyRead _initial;
  Element get bodyElement => _initial.body;
  Element get returnElement => _initial.returned;
  DomRenderElement get bodyRender => _initial.bodyRender;
  DomRenderElement get returnRender => _initial.returnRender;

  void requireFor(WebDocsVariantRowBodyInput actualInput) {
    if (!identical(input, actualInput)) {
      throw StateError('DOCS_VARIANT_BODY_FOREIGN_INPUT');
    }
    requireCurrent();
  }

  void requireCurrent() {
    final current = _read(input, hostElement);
    if (!_identities(current.held, _initial.held) ||
        current.bytes != _initial.bytes) {
      throw StateError('DOCS_VARIANT_BODY_STALE');
    }
  }

  /// Reads this witness's actual normal return. These are data facts only;
  /// no caller-provided declaration, verifier, renderer or component is used.
  Map<String, Object?> readAuthoredButtonDeclaration() {
    requireCurrent();
    final child = input.originalReturn.child;
    if (child is! coui.Text) {
      throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_TEXT_REQUIRED');
    }
    final declaredTextInputs = <String, Object?>{
      'style': child.style,
      'textSpan': child.textSpan,
      'softWrap': child.softWrap,
      'overflow': child.overflow,
      'maxLines': child.maxLines,
      'textAlign': child.textAlign,
      'textDirection': child.textDirection,
      'locale': child.locale,
      'semanticsLabel': child.semanticsLabel,
      'textScaler': child.textScaler,
    };
    // These are actual public constructor facts of this exact held child.
    // No computed style, private SDK access or inferred font/frame proof.
    if (declaredTextInputs.values.any((value) => value != null) ||
        child.styleBuilder != null) {
      throw StateError('DOCS_AUTHORED_CASE_TEXT_OVERRIDE_UNSUPPORTED');
    }
    String? iconId(Object? value) {
      if (value == null) return null;
      if (value is! coui.Icon || value.iconStyle != null) {
        throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_ICON_REQUIRED');
      }
      return value.icon.id;
    }

    final facts = <String, Object?>{
      'component': 'button',
      'variant': input.originalReturn.variant.name,
      'size': input.originalReturn.size.name,
      'shape': input.originalReturn.shape.name,
      'role': input.originalReturn.role.name,
      'enabledDeclaration': input.originalReturn.enabled,
      'expanded': input.originalReturn.expanded,
      'href': input.originalReturn.href,
      'external': input.originalReturn.external,
      'hasOnPressed': input.originalReturn.onPressed != null,
      'hasButtonStyleOverride': input.originalReturn.buttonStyle != null,
      'hasAlignmentOverride': input.originalReturn.alignment != null,
      'hasMarginAlignmentOverride':
          input.originalReturn.marginAlignment != null,
      'disableTransition': input.originalReturn.disableTransition,
      'disableFocusOutline': input.originalReturn.disableFocusOutline,
      'disableHoverEffect': input.originalReturn.disableHoverEffect,
      'leadingIconId': iconId(input.originalReturn.leading),
      'trailingIconId': iconId(input.originalReturn.trailing),
      'childKind': 'plain-CoUI-Text',
      'childText': child.data,
      'childDeclaredInputs': declaredTextInputs,
    };
    final literal = jsonEncode(facts);
    requireCurrent();
    if (!identical(input.originalReturn.child, child)) {
      throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_RETURN_CHANGED');
    }
    return (jsonDecode(literal) as Map).cast<String, Object?>();
  }

  DocsVariantRowBodyRow read({required Map<String, Object?> checkpoint}) {
    requireCurrent();
    final row = input.bodyCase.read(
      platform: 'web',
      bodyFacts: _initial.facts,
      checkpoint: checkpoint,
    );
    requireCurrent();
    return row;
  }
}

_BodyRead _read(WebDocsVariantRowBodyInput input, Element hostElement) {
  input.requireCurrent();
  final root = hostElement.binding.rootElement;
  if (!hostElement.binding.isClient || root == null) {
    throw StateError('DOCS_VARIANT_BODY_NORMAL_MOUNT_REQUIRED');
  }
  final all = <Element>[];
  void visit(Element element) {
    all.add(element);
    element.visitChildren(visit);
  }

  visit(root);
  if (!all.any((element) => identical(element, hostElement)) ||
      !identical(hostElement.component, input.host)) {
    throw StateError('DOCS_VARIANT_BODY_NORMAL_MOUNT_REQUIRED');
  }
  for (final declaration in [input.host, input.body, input.originalReturn]) {
    if (all.where((e) => identical(e.component, declaration)).length != 1) {
      throw StateError('DOCS_VARIANT_BODY_SINGLE_MOUNT_REQUIRED');
    }
  }
  final host = _divOutput(hostElement, input.host);
  final path = <Element>[];
  bool find(Element element) {
    path.add(element);
    if (identical(element.component, input.body)) {
      return true;
    }
    final children = _children(element);
    for (final child in children) {
      if (find(child)) {
        return true;
      }
    }
    path.removeLast();
    return false;
  }

  if (!find(host) || path.length < 2) {
    throw StateError('DOCS_VARIANT_BODY_ORIGINAL_HOST_EDGE_CHANGED');
  }
  final body = path.last;
  final stage = _divOutput(body, input.body);
  final returned = _only(stage);
  if (!identical(returned.component, input.originalReturn)) {
    throw StateError('DOCS_VARIANT_BODY_RETURN_EDGE_CHANGED');
  }
  final labels = all
      .where((e) => identical(e.component, input.originalReturn.child))
      .toList();
  if (labels.length != 1) {
    throw StateError('DOCS_VARIANT_BODY_DECLARED_CONTENT_CHANGED');
  }
  final contentPath = <Element>[];
  Element? current = labels.single;
  while (current != null && !identical(current, returned)) {
    contentPath.add(current);
    current = current.parent;
  }
  if (!identical(current, returned)) {
    throw StateError('DOCS_VARIANT_BODY_DECLARED_CONTENT_CHANGED');
  }
  final hostRender = _dom(host);
  final stageRender = _dom(stage);
  final selectedRender = _dom(returned);
  if (!hostRender.node.contains(stageRender.node) ||
      !identical(selectedRender.node.parentNode, stageRender.node) ||
      stageRender.node.childNodes.length != 1 ||
      !identical(stageRender.node.childNodes.item(0), selectedRender.node)) {
    throw StateError('DOCS_VARIANT_BODY_RENDER_EDGE_CHANGED');
  }
  final style = web.window.getComputedStyle(stageRender.node);
  final theme = web.document.documentElement?.getAttribute('data-theme');
  final surfaceStyle = web.document.documentElement?.getAttribute(
    'data-coui-style',
  );
  if (theme != input.bodyCase.originalRequest.descriptor['theme'] ||
      (surfaceStyle ?? coui.CoreSurfaceStyleId.defaultStyle.name) !=
          input.bodyCase.originalRequest.descriptor['surfaceStyle']) {
    throw StateError('DOCS_VARIANT_BODY_NORMAL_ENVIRONMENT_CHANGED');
  }
  final held = <Object?>[
    root,
    input,
    input.scene,
    input.host,
    input.body,
    input.originalReturn,
    input.originalReturn.child,
  ];
  for (final element in [
    hostElement,
    ...path,
    stage,
    returned,
    ...contentPath,
  ]) {
    held.addAll([
      element,
      element.component,
      element.parent,
      element.slot,
      element.slot.target,
      element.slot.target?.renderObject,
      ..._children(element),
    ]);
  }
  held.addAll([
    hostRender,
    hostRender.node,
    stageRender,
    stageRender.node,
    selectedRender,
    selectedRender.node,
    ..._nodes(hostRender.node),
  ]);
  final facts = <String, Object?>{
    'normalEntry': 'renderWebScene',
    'sceneFactoryCalls': input.sceneFactoryCalls,
    'retainedBodyMounted': identical(body.component, input.body),
    'retainedSelectionMounted': identical(
      returned.component,
      input.originalReturn,
    ),
    'originalSelection': input.scene.selections.single.toJson(),
    'stage': {
      'normalDispatch': 'buildWebDocsStage(compact:true)',
      'declaration': _divValues(input.body),
      'actualAttributes': _attributes(stageRender.node),
      'rect': _rect(stageRender.node),
      'computedDisplay': style.display,
      'computedMinHeight': style.minHeight,
      'computedPadding': [
        style.paddingTop,
        style.paddingRight,
        style.paddingBottom,
        style.paddingLeft,
      ],
      'normalHostAttributes': _attributes(hostRender.node),
    },
    'selectedReturn': {
      'component': 'Button',
      'actualTag': selectedRender.node.localName,
      'actualAttributes': _attributes(selectedRender.node),
      'declaredLabel': input.scene.selections.single.label,
      'actualTextContent': selectedRender.node.textContent,
      'childIsPlainCoUIText': input.originalReturn.child is coui.Text,
      'actualCoUITextData': input.originalReturn.child is coui.Text
          ? (input.originalReturn.child as coui.Text).data
          : null,
      'retainedChildMountedInsideReturn': identical(current, returned),
      'hasLeadingDeclaration': input.originalReturn.leading != null,
      'hasTrailingDeclaration': input.originalReturn.trailing != null,
      'internalPropsFactoryCallCount': 'unobserved',
    },
    'context': {
      'documentTheme': theme,
      'documentSurfaceStyle': surfaceStyle,
      'documentLanguage': web.document.documentElement?.getAttribute('lang'),
      'computedDirection': style.direction,
      'computedWritingMode': style.writingMode,
      'viewportWidth': web.window.innerWidth,
      'viewportHeight': web.window.innerHeight,
      'devicePixelRatio': web.window.devicePixelRatio,
      'scope': 'normal-captured-compact-stage-not-full-markdown-article',
    },
  };
  return _BodyRead(
    body,
    returned,
    stageRender,
    selectedRender,
    held,
    facts,
    docsSurfaceJsonSha256(facts),
  );
}

final class _BodyRead {
  const _BodyRead(
    this.body,
    this.returned,
    this.bodyRender,
    this.returnRender,
    this.held,
    this.facts,
    this.bytes,
  );
  final Element body;
  final Element returned;
  final DomRenderElement bodyRender;
  final DomRenderElement returnRender;
  final List<Object?> held;
  final Map<String, Object?> facts;
  final String bytes;
}

/// Resolves the actual generated div's public single DOM output.
/// This shares the same strict forwarding guard used by the body witness.
DomElement requireWebDocsVariantRowDivOutput(
  Element wrapper,
  div declaration,
) => _divOutput(wrapper, declaration);

DomElement _divOutput(Element wrapper, div declaration) {
  final output = wrapper.slot.target;
  if (!identical(wrapper.component, declaration) ||
      output is! DomElement ||
      !identical(_only(wrapper), output)) {
    throw StateError('DOCS_VARIANT_BODY_DIV_OUTPUT_CHANGED');
  }
  final actual = output.component;
  if (actual.tag != 'div' ||
      actual.id != declaration.id ||
      actual.classes != declaration.classes ||
      !identical(actual.styles, declaration.styles) ||
      !identical(actual.attributes, declaration.attributes) ||
      !identical(actual.events, declaration.events) ||
      !identical(actual.children, declaration.children)) {
    throw StateError('DOCS_VARIANT_BODY_DIV_FORWARDING_CHANGED');
  }
  return output;
}

DomRenderElement _dom(Element element) {
  final target = element.slot.target;
  final render = target?.renderObject;
  final declaration = target?.component;
  if (render is! DomRenderElement ||
      declaration is! DomComponent ||
      !render.node.isConnected) {
    throw StateError('DOCS_VARIANT_BODY_CONNECTED_DOM_REQUIRED');
  }
  final declared = <String, String>{
    'id': ?declaration.id,
    if (declaration.classes?.isNotEmpty == true) 'class': declaration.classes!,
    if (declaration.styles?.properties.isNotEmpty == true)
      'style': declaration.styles!.properties.entries
          .map((e) => '${e.key}: ${e.value}')
          .join('; '),
    ...?declaration.attributes,
  };
  if (declaration.tag != render.node.localName ||
      docsSurfaceJsonSha256(declared) !=
          docsSurfaceJsonSha256(_attributes(render.node))) {
    throw StateError('DOCS_VARIANT_BODY_DOM_DECLARATION_CHANGED');
  }
  return render;
}

Map<String, Object?> _divValues(div declaration) => {
  'id': declaration.id,
  'classes': declaration.classes,
  'styles': declaration.styles?.properties,
  'attributes': declaration.attributes,
  'hasEvents': declaration.events != null,
};
Map<String, String> _attributes(web.Element node) => {
  for (var i = 0; i < node.attributes.length; i++)
    node.attributes.item(i)!.name: node.attributes.item(i)!.value,
};
Map<String, double> _rect(web.Element node) {
  final rect = node.getBoundingClientRect();
  final values = [rect.x, rect.y, rect.width, rect.height];
  if (values.any((v) => !v.isFinite)) {
    throw StateError('DOCS_VARIANT_BODY_FINITE_RECT_REQUIRED');
  }
  return {'x': rect.x, 'y': rect.y, 'width': rect.width, 'height': rect.height};
}

List<Element> _children(Element parent) {
  final children = <Element>[];
  parent.visitChildren(children.add);
  return children;
}

Element _only(Element parent) {
  final children = _children(parent);
  if (children.length != 1) {
    throw StateError('DOCS_VARIANT_BODY_SINGLE_EDGE_REQUIRED');
  }
  return children.single;
}

List<web.Node> _nodes(web.Element node) => [
  for (var i = 0; i < node.childNodes.length; i++) node.childNodes.item(i)!,
];
bool _identities(List<Object?> a, List<Object?> b) =>
    a.length == b.length && a.indexed.every((p) => identical(p.$2, b[p.$1]));

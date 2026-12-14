/// Passive, distinct route for a mounted normal DocsPlayground State return.
/// Ambient component fields, State, geometry and paint are never read here.
library;

import 'dart:convert';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show div, section;
import 'package:universal_web/web.dart' as web;

import '../../shared/playground_spec.dart';

final class NormalPlaygroundMountedRoute {
  NormalPlaygroundMountedRoute._(
    this.captureElement,
    this.captureDeclaration,
    this.normalDeclaration,
    this.componentName,
    this.sceneReference,
    this._initial,
  );

  factory NormalPlaygroundMountedRoute.bind({
    required Element captureElement,
    required div captureDeclaration,
    required StatefulComponent normalDeclaration,
    required String componentName,
    required String sceneReference,
  }) => NormalPlaygroundMountedRoute._(
    captureElement,
    captureDeclaration,
    normalDeclaration,
    componentName,
    sceneReference,
    _read(captureElement, captureDeclaration, normalDeclaration, componentName),
  );

  final Element captureElement;
  final div captureDeclaration;
  final StatefulComponent normalDeclaration;
  final String componentName;
  final String sceneReference;
  final _NormalRead _initial;
  bool _retired = false;

  DomRenderElement get capture => _initial.capture;
  DomRenderElement get registry => _initial.registry;
  DomRenderElement get stage => _initial.stage;

  void requireCurrent() {
    if (_retired) throw StateError('NORMAL_PLAYGROUND_ROUTE_RETIRED');
    try {
      final current = _read(
        captureElement,
        captureDeclaration,
        normalDeclaration,
        componentName,
      );
      if (!_same(current.held, _initial.held) || current.bytes != _initial.bytes) {
        throw StateError('NORMAL_PLAYGROUND_MOUNTED_RETURN_CHANGED');
      }
    } on Object {
      _retired = true;
      rethrow;
    }
  }

  void retire() => _retired = true;

  Map<String, Object?> facts() {
    requireCurrent();
    return {
      'route': 'mounted-normal-docs-playground-state-return-v1',
      'sceneReference': sceneReference,
      'component': componentName,
      'quantityBoundary': 'own-docs-playground-stage-only',
      'fullNormalCodeAndControlsRemainMounted': true,
      'ambientImplementationFieldsRead': false,
      'StateReadOrFactoryReplayed': false,
      'selectedComponentPaintRead': false,
      'sourceAuthenticated': false,
      'sharedCaseAuthenticated': false,
      'sharedFrameProved': false,
      'constraintCorrespondenceProved': false,
      'textScaleEquivalenceProved': false,
      'cropCorrespondenceProved': false,
      'wholePaintExtentProved': false,
      'pairEligible': false,
      ..._initial.values,
    };
  }
}

final class _NormalRead {
  _NormalRead(this.capture, this.registry, this.stage, this.held, this.values) : bytes = jsonEncode(values);
  final DomRenderElement capture;
  final DomRenderElement registry;
  final DomRenderElement stage;
  final List<Object?> held;
  final Map<String, Object?> values;
  final String bytes;
}

_NormalRead _read(
  Element root,
  div capture,
  StatefulComponent normal,
  String component,
) {
  if (!root.binding.isClient || root.binding.rootElement == null) {
    throw StateError('NORMAL_PLAYGROUND_CLIENT_MOUNT_REQUIRED');
  }
  final reader = _NormalReader();
  final bindingRoot = root.binding.rootElement!;
  final rootPath = _path(bindingRoot, root);
  reader.path(rootPath);
  final capElement = _unique(root, capture);
  reader.path(_path(root, capElement));
  final cap = reader.owned(capElement, capture, 'capture');
  final normalElement = _unique(capElement, normal);
  if (normalElement is! StatefulElement) {
    throw StateError('NORMAL_PLAYGROUND_ORIGINAL_STATEFUL_ELEMENT_REQUIRED');
  }
  reader.path(_path(capElement, normalElement));
  final resultElement = _sole(normalElement);
  final result = resultElement.component;
  if (result is! div ||
      result.classes != 'docs-playground not-content' ||
      result.children.length != 1 ||
      result.children.single is! coui.CoUIWeb ||
      !_maps(result.attributes ?? const {}, {
        coui.kTypographyTierAttribute: coui.CoreBreakpointTier.desktop.name,
      }) ||
      result.styles != null ||
      result.events != null ||
      result.id != null) {
    throw StateError('NORMAL_PLAYGROUND_ACTUAL_STATE_RETURN_REQUIRED');
  }
  final registry = reader.owned(resultElement, result, 'normal-return');
  final app = result.children.single as coui.CoUIWeb;
  final appElement = _sole(_domOutput(resultElement, result));
  if (!identical(appElement.component, app) || appElement is! StatefulElement) {
    throw StateError('NORMAL_PLAYGROUND_ORIGINAL_APP_EDGE_CHANGED');
  }
  final inner = app.child;
  if (inner is! div ||
      inner.classes != 'docs-playground-inner' ||
      !_maps(inner.attributes ?? const {}, {'data-playground-component': component}) ||
      inner.children.length != 2) {
    throw StateError('NORMAL_PLAYGROUND_ORIGINAL_INNER_REQUIRED');
  }
  // The known original child declaration identifies its sole actual mount.
  // Intermediate ambient elements are held only as public identities/slots;
  // no FoldScope/private application implementation field is inspected.
  final innerElement = _unique(appElement, inner);
  reader.path(_path(appElement, innerElement));
  final innerDom = reader.owned(innerElement, inner, 'inner');
  final actualInner = _children(_domOutput(innerElement, inner));
  final main = inner.children.first;
  if (main is! div || !{'docs-playground-main', 'docs-playground-main is-bare'}.contains(main.classes)) {
    throw StateError('NORMAL_PLAYGROUND_MAIN_REQUIRED');
  }
  final spec = kDocsPlaygrounds[component];
  if (spec == null ||
      main.children.length != (spec.controls.isEmpty ? 1 : 2) ||
      main.classes != (spec.controls.isEmpty ? 'docs-playground-main is-bare' : 'docs-playground-main')) {
    throw StateError('NORMAL_PLAYGROUND_ORIGINAL_CONTROLS_REQUIRED');
  }
  final mainElement = actualInner.first;
  reader.owned(mainElement, main, 'main');
  final mainChildren = _children(_domOutput(mainElement, main));
  final stageInput = main.children.first;
  if (stageInput is! div || stageInput.classes != 'docs-playground-stage' || stageInput.children.length != 2) {
    throw StateError('NORMAL_PLAYGROUND_ORIGINAL_STAGE_REQUIRED');
  }
  final stageElement = mainChildren.first;
  final stage = reader.owned(stageElement, stageInput, 'stage');
  final stageChildren = _children(_domOutput(stageElement, stageInput));
  final platforms = stageInput.children[0];
  final panes = stageInput.children[1];
  if (platforms is! div ||
      platforms.classes != 'docs-playground-platforms' ||
      platforms.children.length != 1 ||
      panes is! div ||
      !{'docs-playground-panes', 'docs-playground-panes is-both'}.contains(panes.classes) ||
      panes.children.isEmpty ||
      panes.children.length > 2) {
    throw StateError('NORMAL_PLAYGROUND_PLATFORM_AND_PANES_REQUIRED');
  }
  reader.owned(stageChildren[0], platforms, 'platforms');
  reader.owned(stageChildren[1], panes, 'panes');
  final paneElements = _children(_domOutput(stageChildren[1], panes));
  for (final (index, pane) in panes.children.indexed) {
    final allowed = index == 0
        ? const {'docs-playground-pane', 'docs-playground-pane is-hidden'}
        : const {'docs-playground-pane is-flutter', 'docs-playground-pane is-flutter is-hidden'};
    if (pane is! div || !allowed.contains(pane.classes) || pane.children.length != 1) {
      throw StateError('NORMAL_PLAYGROUND_ORIGINAL_PANE_REQUIRED');
    }
    reader.owned(paneElements[index], pane, 'pane-$index');
  }
  if (main.children.length == 2) {
    final controls = main.children[1];
    if (controls is! div ||
        controls.classes != 'docs-playground-controls' ||
        controls.children.length != spec.controls.length) {
      throw StateError('NORMAL_PLAYGROUND_ORIGINAL_CONTROL_ROSTER_REQUIRED');
    }
    reader.owned(mainChildren[1], controls, 'controls');
  }
  // This branch is deliberately distinct from the old empty-code fixture.
  if (reader.frontier(actualInner[1]).isEmpty) {
    throw StateError('NORMAL_PLAYGROUND_FULL_CODE_RETURN_REQUIRED');
  }
  reader.values['codeOpaqueRootCount'] = reader.frontier(actualInner[1]).length;
  reader.values['paneCount'] = panes.children.length;
  reader.values['wholeStageIncludesOriginalPlatformControls'] = true;
  reader.held.addAll([normal, app, app.child, app.theme, app.locale, spec, spec.controls]);
  // Keep the normal host path and every immediate sibling declaration held.
  // Its containing block was predeclared by the existing capture-width input.
  reader.values['normalReturnAttributes'] = _attributes(registry.node);
  reader.values['innerAttributes'] = _attributes(innerDom.node);
  reader.values['viewport'] = {
    'width': web.window.innerWidth,
    'height': web.window.innerHeight,
    'dpr': web.window.devicePixelRatio,
    'scrollX': web.window.scrollX,
    'scrollY': web.window.scrollY,
  };
  return _NormalRead(cap, registry, stage, reader.held, reader.values);
}

final class _NormalReader {
  final List<Object?> held = [];
  final Map<String, Object?> values = {};

  void path(List<Element> path) {
    for (final e in path) {
      held.addAll([e, e.component, e.parent, e.slot, e.slot.target, e.slot.target?.renderObject, ..._children(e)]);
    }
  }

  List<DomRenderObject> frontier(Element e) {
    final target = e.slot.target;
    final render = target?.renderObject;
    if (target == null || render is! DomRenderObject) {
      throw StateError('NORMAL_PLAYGROUND_CURRENT_SLOT_REQUIRED');
    }
    held.addAll([e, e.component, e.parent, e.slot, target, render]);
    if (render is DomRenderFragment) {
      final input = target.component;
      if (input is! Fragment) throw StateError('NORMAL_PLAYGROUND_FRAGMENT_REQUIRED');
      final actual = _ordered(target, input.children);
      held.addAll([input, input.children, ...input.children, ...actual]);
      return [for (final child in actual) ...frontier(child)];
    }
    if (render is! DomRenderElement && render is! DomRenderText) {
      throw StateError('NORMAL_PLAYGROUND_PUBLIC_RENDER_FRONTIER_REQUIRED');
    }
    held.add(render.node);
    return [render];
  }

  DomRenderElement owned(Element e, Component original, String role) {
    final output = _domOutput(e, original);
    final dom = output.component;
    final render = output.renderObject;
    if (dom is! DomComponent || render is! DomRenderElement || !render.node.isConnected) {
      throw StateError('NORMAL_PLAYGROUND_CONNECTED_OWNED_DOM_REQUIRED');
    }
    final actual = _ordered(output, dom.children ?? const []);
    final roots = [for (final child in actual) ...frontier(child)];
    if (roots.length != render.node.childNodes.length ||
        roots.indexed.any((entry) => !identical(entry.$2.node, render.node.childNodes.item(entry.$1)))) {
      throw StateError('NORMAL_PLAYGROUND_COMPLETE_DOM_ROSTER_REQUIRED');
    }
    final expected = <String, String>{
      'id': ?dom.id,
      if (dom.classes?.isNotEmpty == true) 'class': dom.classes!,
      if (dom.styles?.properties.isNotEmpty == true)
        'style': dom.styles!.properties.entries.map((e) => '${e.key}: ${e.value}').join('; '),
      ...?dom.attributes,
    };
    if (!_maps(expected, _attributes(render.node)) || render.node.localName != dom.tag) {
      throw StateError('NORMAL_PLAYGROUND_DOM_DECLARATION_CHANGED');
    }
    held.addAll([
      e,
      original,
      e.parent,
      e.slot,
      e.slot.target,
      output,
      dom,
      render,
      render.node,
      dom.styles,
      dom.attributes,
      dom.events,
      ...?dom.events?.values,
      dom.children,
      ...?dom.children,
    ]);
    values[role] = {'attributes': expected, 'eventKeys': dom.events?.keys.toList(), 'rootCount': roots.length};
    return render;
  }
}

DomElement _domOutput(Element e, Component original) {
  if (!identical(e.component, original)) throw StateError('NORMAL_PLAYGROUND_ORIGINAL_DECLARATION_REQUIRED');
  final output = _sole(e);
  if (output is! DomElement || output.component is! DomComponent || !identical(e.slot.target, output)) {
    throw StateError('NORMAL_PLAYGROUND_PUBLIC_DOM_OUTPUT_REQUIRED');
  }
  final dom = output.component as DomComponent;
  final List<Component> children;
  final String tag;
  final String? id;
  final String? classes;
  final Object? styles;
  final Object? attrs;
  final Object? events;
  switch (original) {
    case final div input:
      children = input.children;
      tag = 'div';
      id = input.id;
      classes = input.classes;
      styles = input.styles;
      attrs = input.attributes;
      events = input.events;
    case final section input:
      children = input.children;
      tag = 'section';
      id = input.id;
      classes = input.classes;
      styles = input.styles;
      attrs = input.attributes;
      events = input.events;
    default:
      throw StateError('NORMAL_PLAYGROUND_DECLARED_DOM_TYPE_REQUIRED');
  }
  if (dom.tag != tag ||
      dom.id != id ||
      dom.classes != classes ||
      !identical(dom.styles, styles) ||
      !identical(dom.attributes, attrs) ||
      !identical(dom.events, events) ||
      !_same(dom.children ?? const [], children)) {
    throw StateError('NORMAL_PLAYGROUND_COMPLETE_FORWARDING_REQUIRED');
  }
  return output;
}

List<Element> _path(Element root, Element target) {
  final reversed = <Element>[];
  Element? current = target;
  while (current != null) {
    reversed.add(current);
    if (identical(current, root)) return reversed.reversed.toList();
    current = current.parent;
  }
  throw StateError('NORMAL_PLAYGROUND_OWNER_ANCESTOR_CHANGED');
}

Element _unique(Element root, Component declaration) {
  final found = <Element>[];
  void visit(Element e) {
    if (identical(e.component, declaration)) {
      found.add(e);
      return;
    }
    e.visitChildren(visit);
  }

  visit(root);
  if (found.length != 1) throw StateError('NORMAL_PLAYGROUND_SINGLE_ORIGINAL_MOUNT_REQUIRED');
  return found.single;
}

List<Element> _children(Element e) {
  final out = <Element>[];
  e.visitChildren(out.add);
  return out;
}

Element _sole(Element e) {
  final all = _children(e);
  if (all.length != 1 || !identical(all.single.parent, e))
    throw StateError('NORMAL_PLAYGROUND_SINGLE_RETURN_EDGE_REQUIRED');
  return all.single;
}

List<Element> _ordered(Element e, List<Component> expected) {
  final all = _children(e);
  if (all.length != expected.length ||
      all.indexed.any(
        (entry) => !identical(entry.$2.parent, e) || !identical(entry.$2.component, expected[entry.$1]),
      )) {
    throw StateError('NORMAL_PLAYGROUND_DECLARED_CHILD_ORDER_CHANGED');
  }
  return all;
}

Map<String, String> _attributes(web.Element node) => {
  for (var i = 0; i < node.attributes.length; i++) node.attributes.item(i)!.name: node.attributes.item(i)!.value,
};
bool _same(List<Object?> a, List<Object?> b) =>
    a.length == b.length && a.indexed.every((entry) => identical(entry.$2, b[entry.$1]));
bool _maps(Map<String, String> a, Map<String, String> b) =>
    a.length == b.length && a.keys.every((key) => a[key] == b[key]);

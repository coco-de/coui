// Passive current-client route. No measurement, factory replay, State access,
// opaque subtree traversal or style publication belongs in this module.
import 'dart:convert';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/base/fold_scope.dart'
    show FoldLayoutScope, FoldScopeHost;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show Styles, div, section;

const _kHtml = 'http://www.w3.org/1999/xhtml';

/// Actual values returned by the existing normal tool build, before mounting.
/// These references are not a replacement UI fixture or a style publisher.
class RecordedDocsPlaygroundInput {
  RecordedDocsPlaygroundInput({
    required this.scene,
    required this.content,
    required this.host,
    required this.capture,
  }) {
    _initial = _declarations();
  }

  final DocsScene scene;
  final Component content;
  final div host;
  final div capture;
  late final _Declaration _initial;

  /// The original opaque seat, not proof of anything mounted inside it.
  /// A separate semantic quantity must validate its public child/mount edges.
  Component get originalPreviewSeat => _initial.previewSeat;

  _Declaration _declarations() {
    if (scene.selections.length != 1 ||
        scene.selections.single.component == null ||
        scene.selections.single.component!.isEmpty) {
      throw _changed('one original Playground component selection');
    }
    // renderWebScene passes this exact selection to componentName. The page
    // slug is not necessarily the component selected by a Playground block.
    final selection = scene.selections.single;
    final componentName = selection.component!;
    final held = <Object?>[
      scene,
      scene.selections,
      selection,
      componentName,
      content,
      host,
      capture,
    ];
    final values = <String, Object?>{};
    div node(Component input, String role, String classes) {
      if (input.runtimeType != div) throw _changed('$role public div');
      final d = input as div;
      if (d.classes != classes) throw _changed('$role normal class');
      if (d.id != null ||
          d.styles != null ||
          d.events != null ||
          (role != 'playground' && role != 'inner' && d.attributes != null)) {
        throw _changed('$role fixed normal channels before collection reads');
      }
      if (role == 'playground' &&
          !_map(d.attributes ?? const {}, {
            coui.kTypographyTierAttribute: coui.CoreBreakpointTier.desktop.name,
          })) {
        throw _changed('normal public typography-tier declaration');
      }
      if (role == 'inner' &&
          !_map(d.attributes ?? const {}, {
            'data-playground-component': componentName,
          })) {
        throw _changed('normal original Playground component declaration');
      }
      _declare(d, role, held, values);
      return d;
    }

    if (scene.tag != 'Playground' ||
        scene.selections.length != 1 ||
        capture.children.length != 1 ||
        !identical(capture.children.single, host) ||
        host.children.length != 1 ||
        host.attributes?['data-docs-scene'] != scene.reference) {
      throw _changed('same actual scene/content/host/capture operation');
    }
    if (host.id != 'docs-shell' ||
        host.classes != 'docs manual' ||
        host.events != null ||
        host.styles == null ||
        !_map(host.styles!.properties, {'width': '100%', 'min-width': '0'}) ||
        !_map(host.attributes ?? const {}, {
          'data-docs-scene': scene.reference,
        }) ||
        capture.id != null ||
        capture.classes != null ||
        capture.events != null ||
        capture.styles == null ||
        capture.attributes == null ||
        capture.attributes!.length != 2 ||
        capture.attributes!['data-parity-key'] !=
            capture.attributes!['data-parity-client-key']) {
      throw _changed(
        'exact original tool host and caller capture declarations',
      );
    }
    _declare(capture, 'capture', held, values);
    _declare(host, 'host', held, values);
    final themedContent = host.children.single;
    if (themedContent is! InheritedComponent) {
      throw _changed('normal public Content.wrapTheme return');
    }
    held.addAll([themedContent, themedContent.child]);
    final root = node(content, 'playground', 'docs-playground not-content');
    if (root.children.length != 1 ||
        root.children.single.runtimeType != coui.CoUIWeb) {
      throw _changed('one original nested CoUIWeb');
    }
    final app = root.children.single as coui.CoUIWeb;
    if (app.builder != null ||
        app.background != null ||
        !app.enableThemeAnimation ||
        !app.enableScrollInterception) {
      throw _changed('normal nested application branch');
    }
    held.addAll([app, app.child, app.theme, app.locale]);
    final inner = node(app.child, 'inner', 'docs-playground-inner');
    if (inner.children.length != 2 ||
        inner.children.last.runtimeType != Fragment ||
        (inner.children.last as Fragment).children.isNotEmpty) {
      throw _changed('main plus original empty codeView declaration');
    }
    held.addAll([
      inner.children.last,
      (inner.children.last as Fragment).children,
    ]);
    final first = inner.children.first;
    if (first.runtimeType != div) throw _changed('normal main declaration');
    final main = first as div;
    final bare = main.classes == 'docs-playground-main is-bare';
    node(
      main,
      'main',
      bare ? 'docs-playground-main is-bare' : 'docs-playground-main',
    );
    if (main.children.length != (bare ? 1 : 2)) {
      throw _changed('source factory controls/bare branch');
    }
    // This branch is a declaration returned by the normal factory before
    // mounting. It never selects a padding owner from DOM/CSS or success.
    values['hasControls'] = !bare;
    if (!bare) held.add(main.children.last);
    final stage = node(main.children.first, 'stage', 'docs-playground-stage');
    if (stage.children.length != 2) throw _changed('platforms then panes');
    final platforms = node(
      stage.children[0],
      'platforms',
      'docs-playground-platforms',
    );
    final panes = node(stage.children[1], 'panes', 'docs-playground-panes');
    if (platforms.children.length != 1 || panes.children.length != 1) {
      throw _changed('one platform control and one original Web pane');
    }
    held.add(platforms.children.single);
    final pane = node(panes.children.single, 'pane', 'docs-playground-pane');
    if (pane.children.length != 1) throw _changed('one opaque preview seat');
    held.add(pane.children.single);
    for (final role in [
      'playground',
      'inner',
      'main',
      'stage',
      'platforms',
      'panes',
      'pane',
    ]) {
      final v = values[role]! as Map<String, Object?>;
      if (v['id'] != null ||
          v['styles'] != null ||
          v['events'] != null ||
          (role != 'playground' &&
              role != 'inner' &&
              v['attributes'] != null)) {
        throw _changed('$role fixed normal declaration channels');
      }
    }
    return _Declaration(held, values, pane.children.single);
  }

  PlaygroundCurrentRoute read(Element root) {
    final now = _declarations();
    if (!_same(_initial.held, now.held) ||
        jsonEncode(_initial.values) != jsonEncode(now.values)) {
      throw _changed('original normal declarations retained through mount');
    }
    if (root.runtimeType != StatefulElement) {
      throw _changed('normal tool context');
    }
    final r = _Reader([...now.held, root]);
    final cap = r.owned(_sole(root), 'capture', capture);
    final hostNode = r.owned(_sole(cap.element), 'host', host);
    final inherited = _sole(hostNode.element);
    final themeReturn = host.children.single;
    if (inherited.runtimeType != InheritedElement ||
        !identical(inherited.component, themeReturn) ||
        themeReturn is! InheritedComponent) {
      throw _changed('actual Content.wrapTheme inherited return');
    }
    final contentElement = _sole(inherited);
    if (contentElement.runtimeType != StatelessElement ||
        !identical(contentElement.component, themeReturn.child)) {
      throw _changed('normal Content factory from same original host');
    }
    r.retain([
      inherited,
      themeReturn,
      themeReturn.child,
      contentElement,
      contentElement.component,
    ]);
    final contentFragment = r.fragment(_sole(contentElement));
    if (contentFragment.length != 1) {
      throw _changed('client Content one-section branch');
    }
    final sectionElement = contentFragment.single;
    final sectionInput = sectionElement.component;
    if (sectionInput.runtimeType != section ||
        (sectionInput as section).classes != 'content' ||
        sectionInput.children.length != 1 ||
        !identical(sectionInput.children.single, content)) {
      throw _changed('original client section -> SAME normal scene content');
    }
    final contentNode = r.owned(sectionElement, 'content', sectionInput);
    final playground = r.owned(
      _sole(contentNode.element),
      'playground',
      content,
    );
    final nested = _sole(playground.element);
    final app = (content as div).children.single as coui.CoUIWeb;
    r.stateful(nested, app);
    final appChildren = r.fragment(_sole(nested));
    if (appChildren.length != 3 ||
        appChildren[0].component is! Document ||
        appChildren[1].component.runtimeType != coui.Theme ||
        appChildren[2].component.runtimeType != coui.CouiLocalizationsScope) {
      throw _changed('CoUIWeb complete Document/head/localization return');
    }
    // Both off-path declarations and their public slot targets remain held.
    // Do not inspect document head, private page-head fields, or stylesheets.
    r
      ..frontier(appChildren[0])
      ..frontier(appChildren[1]);
    var e = appChildren[2];
    final localizations =
        r.inherited(e, coui.CouiLocalizationsScope)
            as coui.CouiLocalizationsScope;
    r.retain([localizations.localizations]);
    e = _sole(e);
    final density = r.inherited(e, coui.DensityScope) as coui.DensityScope;
    r.retain([density.density]);
    e = _sole(e);
    final quality =
        r.inherited(e, coui.AdaptiveQualityScope) as coui.AdaptiveQualityScope;
    r.retain([quality.tier, quality.opensHold]);
    e = _sole(e);
    if (e.component.runtimeType != FoldScopeHost) {
      throw _changed('normal FoldScopeHost');
    }
    final fold = e.component as FoldScopeHost;
    r
      ..stateful(e, fold)
      ..retain([fold.child, fold.direction]);
    e = _sole(e);
    // FoldScopeHost independently republishes this measured scope on resize.
    // Its mounted edge and forwarding inputs stay fixed before the request;
    // the current component/layout identities are frozen at the first receipt.
    final layout =
        r.inherited(e, FoldLayoutScope, currentAtRequest: true)
            as FoldLayoutScope;
    if (!identical(layout.child, fold.child) ||
        layout.direction != fold.direction) {
      throw _changed('normal FoldLayoutScope forwarding');
    }
    r.held.add(layout.layout);
    r.retain([layout.direction]);
    e = _sole(e);
    final theme = r.inherited(e, coui.Theme) as coui.Theme;
    r.retain([theme.data]);
    e = _sole(e);
    final ambient = r.owned(e, 'ambient-root', theme.child);
    final ambientInput = theme.child;
    if (ambientInput.runtimeType != div ||
        (ambientInput as div).children.length != 3) {
      throw _changed('normal two style roots plus subtree');
    }
    final ambientChildren = _children(ambient.element);
    if (ambientChildren.length != 3) {
      throw _changed('complete ambient root roster');
    }
    r
      ..frontier(ambientChildren[0])
      ..frontier(ambientChildren[1]);
    e = ambientChildren[2];
    if (e.component.runtimeType != coui.ScrollViewInterceptor) {
      throw _changed('normal enabled ScrollViewInterceptor');
    }
    final scroll = e.component as coui.ScrollViewInterceptor;
    r.stateful(e, scroll);
    if (!scroll.enabled) throw _changed('source enabled scroll branch');
    final scrollDom = r.owned(_sole(e), 'scroll-root', null);
    if (!identical(scrollDom.input.children?.single, scroll.child)) {
      throw _changed('original direct scroll DomComponent child');
    }
    e = _sole(scrollDom.element);
    final icon = r.inherited(e, coui.IconTheme) as coui.IconTheme;
    r.retain([icon.data]);
    e = _sole(e);
    if (e.component.runtimeType != coui.RecentColorsScope) {
      throw _changed('normal public RecentColorsScope');
    }
    final recent = e.component as coui.RecentColorsScope;
    r.stateful(e, recent);
    e = _sole(e);
    if (e.runtimeType != InheritedElement ||
        e.component is! InheritedComponent ||
        !identical((e.component as InheritedComponent).child, recent.child)) {
      throw _changed('actual RecentColors normal inherited return');
    }
    r.retain([
      recent.child,
      e,
      e.component,
      (e.component as InheritedComponent).child,
    ]);
    e = _sole(e);
    if (e.component.runtimeType != coui.OverlayHost) {
      throw _changed('normal OverlayHost');
    }
    final overlay = e.component as coui.OverlayHost;
    r.stateful(e, overlay);
    final portalElement = _sole(e);
    final portal =
        r.inherited(portalElement, coui.OverlayPortal) as coui.OverlayPortal;
    r.retain([portal.controller]);
    final overlayChildren = r.fragment(_sole(portalElement));
    if (overlayChildren.length != 6) {
      throw _changed('style/backdrop/four-layer roster');
    }
    r.frontier(overlayChildren[0]);
    final backdropInput = overlayChildren[1].component;
    if (backdropInput.runtimeType != div ||
        (backdropInput as div).children.length != 1 ||
        !identical(backdropInput.children.single, overlay.child) ||
        !identical(overlay.child, app.child)) {
      throw _changed('original overlay backdrop -> SAME original inner');
    }
    final backdrop = r.owned(overlayChildren[1], 'backdrop', backdropInput);
    overlayChildren.skip(2).forEach(r.frontier);
    final inner = r.owned(_sole(backdrop.element), 'inner', app.child);
    final innerChildren = _children(inner.element);
    if (innerChildren.length != 2) {
      throw _changed('main and empty codeView retained');
    }
    r.frontier(innerChildren[1]);
    final mainInput = (app.child as div).children.first as div;
    final main = r.owned(innerChildren.first, 'main', mainInput);
    final mainChildren = _children(main.element);
    if (mainChildren.length != mainInput.children.length) {
      throw _changed('normal main roster');
    }
    if (mainChildren.length == 2) r.frontier(mainChildren.last);
    final stageInput = mainInput.children.first as div;
    final stage = r.owned(mainChildren.first, 'stage', stageInput);
    final stageChildren = _children(stage.element);
    final platforms = r.owned(
      stageChildren[0],
      'platforms',
      stageInput.children[0],
    );
    final panes = r.owned(stageChildren[1], 'panes', stageInput.children[1]);
    r.frontier(_sole(platforms.element));
    final paneInput = (stageInput.children[1] as div).children.single;
    final pane = r.owned(_sole(panes.element), 'pane', paneInput);
    r.frontier(_sole(pane.element));
    return r.finish(
      cap.render,
      playground.render,
      stage.render,
      scene.reference,
    );
  }
}

class PlaygroundCurrentRoute {
  PlaygroundCurrentRoute(
    this.capture,
    this.registry,
    this.stage,
    this.owned,
    this.held,
    this.armHeld,
    this.parameters,
    this.raw,
    this.previewPaneElement,
  );
  final DomRenderElement capture;
  final DomRenderElement registry;
  final DomRenderElement stage;
  final List<DomRenderElement> owned;
  final List<Object?> held;
  final List<Object?> armHeld;
  final Map<String, Object?> parameters;
  final Map<String, Object?> raw;
  final Element previewPaneElement;
}

class _Declaration {
  _Declaration(this.held, this.values, this.previewSeat);
  final List<Object?> held;
  final Map<String, Object?> values;
  final Component previewSeat;
}

void _declare(
  div d,
  String role,
  List<Object?> held,
  Map<String, Object?> values,
) {
  held.addAll([
    d,
    d.children,
    ...d.children,
    d.id,
    d.classes,
    d.styles,
    d.attributes,
    d.events,
    ...?d.events?.values,
  ]);
  values[role] = {
    'id': d.id,
    'classes': d.classes,
    'styles': d.styles == null
        ? null
        : Map<String, String>.of(d.styles!.properties),
    'attributes': d.attributes == null
        ? null
        : Map<String, String>.of(d.attributes!),
    'events': d.events?.keys.toList(),
  };
}

class _Own {
  _Own(
    this.role,
    this.element,
    this.input,
    this.render,
    this.attributes,
    this.slots,
  );
  final String role;
  final Element element;
  final DomComponent input;
  final DomRenderElement render;
  final Map<String, String> attributes;
  final List<List<DomRenderObject>> slots;
}

class _Reader {
  _Reader(this.held) : armHeld = List<Object?>.of(held);
  final List<Object?> held;
  final List<Object?> armHeld;

  void retain(Iterable<Object?> references) {
    held.addAll(references);
    armHeld.addAll(references);
  }

  final Map<String, _Own> nodes = {};
  final Map<String, Object?> values = {};

  void stateful(Element e, Component expected) {
    if (e.runtimeType != StatefulElement || !identical(e.component, expected)) {
      throw _changed('normal public StatefulElement factory');
    }
    retain([e, e.component, e.parent, e.slot, e.slot.target]);
  }

  InheritedComponent inherited(
    Element e,
    Type expected, {
    bool currentAtRequest = false,
  }) {
    if (e.runtimeType != InheritedElement ||
        e.component.runtimeType != expected ||
        e.component is! InheritedComponent) {
      throw _changed('normal public inherited factory');
    }
    final input = e.component as InheritedComponent;
    final next = _sole(e);
    if (!identical(next.component, input.child)) {
      throw _changed('public inherited child forwarding');
    }
    held.addAll([e, input, input.child, e.parent, e.slot, e.slot.target]);
    armHeld.addAll([
      e,
      if (!currentAtRequest) input,
      input.child,
      e.parent,
      e.slot,
      e.slot.target,
    ]);
    return input;
  }

  List<Element> fragment(Element e) {
    final input = e.component;
    if (input.runtimeType != Fragment ||
        e is! RenderObjectElement ||
        e.renderObject is! DomRenderFragment) {
      throw _changed('normal public Fragment factory');
    }
    final children = _ordered(e, (input as Fragment).children);
    retain([
      e,
      input,
      input.children,
      ...input.children,
      e.renderObject,
      e.slot,
      e.slot.target,
      ...children,
    ]);
    return children;
  }

  List<DomRenderObject> frontier(Element e) {
    final target = e.slot.target;
    if (target == null || target.renderObject is! DomRenderObject) {
      throw _changed('public current slot/render frontier');
    }
    final render = target.renderObject as DomRenderObject;
    retain([e, e.component, e.parent, e.slot, target, render]);
    if (render is DomRenderFragment) {
      // Only public transparent Fragment children.
      // Never walk an opaque Element interior.
      final children = fragment(target);
      return [for (final child in children) ...frontier(child)];
    }
    if (render is! DomRenderElement && render is! DomRenderText) {
      throw _changed('unambiguous public top renderer');
    }
    retain([render.node]);
    return [render];
  }

  _Own owned(Element declared, String role, Component? expected) {
    if (expected != null && !identical(declared.component, expected)) {
      throw _changed('$role SAME original declared component');
    }
    final input = declared.component;
    var e = declared;
    if (input.runtimeType == div || input.runtimeType == section) {
      if (declared.runtimeType != StatelessElement) {
        throw _changed('$role normal typed element');
      }
      e = _sole(declared);
    } else if (input.runtimeType != DomComponent || expected != null) {
      throw _changed('$role exact typed/direct DOM declaration');
    }
    if (e.runtimeType != DomElement ||
        e.component.runtimeType != DomComponent ||
        e is! RenderObjectElement ||
        e.renderObject.runtimeType != DomRenderElement ||
        e.renderObject is! DomRenderElement) {
      throw _changed('$role normal DomElement');
    }
    final dom = e.component as DomComponent;
    final render = e.renderObject as DomRenderElement;
    final expectedTag = role == 'content' ? 'section' : 'div';
    if (dom.tag != expectedTag || render.node.localName != expectedTag) {
      throw _changed('$role original source tag');
    }
    final dynamicDeclaration = input.runtimeType == DomComponent;
    final original = dynamicDeclaration ? null : input;
    final (
      String? id,
      String? classes,
      Styles? styles,
      Map<String, String>? attrs,
      Map<String, EventCallback>? events,
      List<Component> children,
    ) = switch (original) {
      final div p => (
        p.id,
        p.classes,
        p.styles,
        p.attributes,
        p.events,
        p.children,
      ),
      final section p => (
        p.id,
        p.classes,
        p.styles,
        p.attributes,
        p.events,
        p.children,
      ),
      _ => (
        dom.id,
        dom.classes,
        dom.styles,
        dom.attributes,
        dom.events,
        dom.children ?? const <Component>[],
      ),
    };
    if (dom.id != id ||
        dom.classes != classes ||
        !identical(dom.styles, styles) ||
        !identical(dom.attributes, attrs) ||
        !identical(dom.events, events) ||
        !_same(dom.children ?? const <Component>[], children)) {
      throw _changed('$role complete normal parameter forwarding');
    }
    final actual = _ordered(e, children);
    final slots = [for (final child in actual) frontier(child)];
    final roots = [for (final slot in slots) ...slot];
    if ((Set<DomRenderObject>.identity()..addAll(roots)).length !=
            roots.length ||
        render.node.childNodes.length != roots.length ||
        roots.indexed.any(
          (p) =>
              !identical(p.$2.node.parentNode, render.node) ||
              !identical(render.node.childNodes.item(p.$1), p.$2.node),
        )) {
      throw _changed('$role whole immediate physical child roster');
    }
    final attributes = <String, String>{
      'id': ?id,
      if (classes?.isNotEmpty == true) 'class': classes!,
      if (styles != null && styles.properties.isNotEmpty)
        'style': styles.properties.entries
            .map((p) => '${p.key}: ${p.value}')
            .join('; '),
      ...?attrs,
    };
    final actualAttrs = {
      for (var i = 0; i < render.node.attributes.length; i++)
        render.node.attributes.item(i)!.name: render.node.attributes
            .item(i)!
            .value,
    };
    if (!render.node.isConnected ||
        render.node.namespaceURI != _kHtml ||
        !_map(attributes, actualAttrs)) {
      throw _changed('$role live declaration differs');
    }
    retain([
      declared,
      input,
      declared.parent,
      declared.slot,
      declared.slot.target,
      e,
      dom,
      render,
      render.node,
      id,
      classes,
      styles,
      attrs,
      events,
      children,
      ...children,
      ...?events?.values,
      ...actual,
    ]);
    final own = _Own(role, e, dom, render, attributes, slots);
    if (nodes.containsKey(role)) throw _changed('duplicate owned role');
    nodes[role] = own;
    values[role] = {
      'attributes': attributes,
      'eventKeys': events?.keys.toList(),
      'slotCounts': slots.map((s) => s.length).toList(),
    };
    return own;
  }

  PlaygroundCurrentRoute finish(
    DomRenderElement capture,
    DomRenderElement registry,
    DomRenderElement stage,
    String reference,
  ) {
    final owned = nodes.values.toList();
    final graph = <Map<String, Object?>>[];
    Map<String, Object?> token(DomRenderObject render) {
      final matches = owned.where((n) => identical(n.render, render)).toList();
      return matches.length == 1
          ? {'owned': matches.single.role}
          : {'opaque': _shape(render)};
    }

    for (final own in owned) {
      graph.add({
        'role': own.role,
        'namespaceURI': _kHtml,
        'localName': own.render.node.localName,
        'attributes': own.attributes,
        'slots': [
          for (final slot in own.slots)
            [for (final render in slot) token(render)],
        ],
      });
    }
    return PlaygroundCurrentRoute(
      capture,
      registry,
      stage,
      owned.map((n) => n.render).toList(),
      held,
      armHeld,
      values,
      {
        'kind': 'current-client-docs-playground-stage-raw-v1',
        'sceneReference': reference,
        'quantityBoundary': 'own-docs-playground-stage-only',
        'factoryOrCallbackReplayed': false,
        'opaqueInteriorsRead': false,
        'ownedOrder': owned.map((n) => n.role).toList(),
        'ownedGraph': graph,
      },
      nodes['pane']!.element,
    );
  }
}

Map<String, Object?> _shape(DomRenderObject render) => {
  'nodeType': render.node.nodeType,
  if (render is DomRenderElement) ...{
    'namespaceURI': render.node.namespaceURI,
    'localName': render.node.localName,
  },
};
List<Element> _children(Element e) {
  final out = <Element>[];
  e.visitChildren(out.add);
  return out;
}

Element _sole(Element e) {
  final all = _children(e);
  if (all.length != 1 || !identical(all.single.parent, e)) {
    throw _changed('one normal current edge');
  }
  return all.single;
}

List<Element> _ordered(Element e, List<Component> declared) {
  final actual = _children(e);
  if (actual.length != declared.length ||
      actual.indexed.any(
        (p) =>
            !identical(p.$2.parent, e) ||
            !identical(p.$2.component, declared[p.$1]),
      )) {
    throw _changed('complete original declaration/Element order');
  }
  return actual;
}

bool _same(List<Object?> a, List<Object?> b) =>
    a.length == b.length && a.indexed.every((p) => identical(p.$2, b[p.$1]));
bool _map(Map<String, String> a, Map<String, String> b) =>
    a.length == b.length && a.keys.every((k) => b[k] == a[k]);
StateError _changed(String message) =>
    StateError('CLIENT_PLAYGROUND_SOURCE_CHANGED: $message');

/// Client-only public observations for opt-in normal capture controls.
/// The same-heap caller supplies actual mounted objects, never private State.
library;

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/shared/playground_spec.dart' show kPlaygroundVariant;
import 'package:docs_core/shared/playground_store.dart' show playgroundStore;
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show div;
import 'package:jaspr_flutter_embed/jaspr_flutter_embed.dart' show FlutterEmbedView;
import 'package:web/web.dart' as web;

import '../components/docs_playground.dart';
import '../components/flutter_preview.dart';

/// Retained across UI transitions to compare actual public mount identities.
final class NormalFlutterMountIdentity {
  NormalFlutterMountIdentity(this.element, this.parent, this.slot, this.target);

  final Element element;
  final Element? parent;
  final Object slot;
  final Element? target;

  bool sameMount(NormalFlutterMountIdentity other) =>
      identical(element, other.element) &&
      identical(parent, other.parent) &&
      identical(slot, other.slot) &&
      identical(target, other.target);
}

final class NormalPublicObservation {
  NormalPublicObservation(this.values, this.flutterMount);

  final Map<String, Object?> values;
  final NormalFlutterMountIdentity? flutterMount;
}

/// Follows the original public State return and declaration identities to the
/// already-held stage. This observer never reauthorizes a stale capture lease.
NormalPublicObservation observeNormalPlaygroundPublicState({
  required Element normalElement,
  required DocsPlayground originalDeclaration,
  required web.Element heldStage,
}) {
  if (!identical(normalElement.component, originalDeclaration) ||
      !normalElement.binding.isClient ||
      !heldStage.isConnected) {
    throw StateError('The actual original mounted declaration is required.');
  }
  final returnElement = _sole(normalElement);
  final root = returnElement.component;
  if (root is! div ||
      root.classes != 'docs-playground not-content' ||
      root.children.length != 1 ||
      root.children.single is! coui.CoUIWeb) {
    throw StateError('The current normal State return is required.');
  }
  final app = root.children.single as coui.CoUIWeb;
  final appElement = _unique(returnElement, app);
  final inner = app.child;
  if (inner is! div || inner.classes != 'docs-playground-inner' || inner.children.length != 2) {
    throw StateError('The original normal app child is required.');
  }
  final innerElement = _unique(appElement, inner);
  final main = inner.children.first;
  if (main is! div || main.children.isEmpty) {
    throw StateError('Original main required.');
  }
  final stage = main.children.first;
  if (stage is! div || stage.classes != 'docs-playground-stage' || stage.children.length != 2) {
    throw StateError('The actual original stage declaration is required.');
  }
  final stageElement = _unique(innerElement, stage);
  final stageRender = stageElement.slot.target?.renderObject;
  if (stageRender is! DomRenderElement || !identical(stageRender.node, heldStage)) {
    throw StateError('The observed public owner must be the already-held stage.');
  }
  final panes = stage.children[1];
  if (panes is! div || panes.children.isEmpty || panes.children.length > 2) {
    throw StateError('Original normal pane declarations required.');
  }
  final panesElement = _unique(stageElement, panes);
  final store = playgroundStore.propsOf(originalDeclaration.panelId);
  NormalFlutterMountIdentity? mount;
  if (panes.children.length == 2) {
    final flutterPane = panes.children[1];
    if (flutterPane is! div || flutterPane.children.length != 1) {
      throw StateError('Original Flutter pane required.');
    }
    final content = flutterPane.children.single;
    if (content is! FlutterPreviewContent ||
        content.component != originalDeclaration.component ||
        content.variant != kPlaygroundVariant ||
        content.panelId != originalDeclaration.panelId) {
      throw StateError('The original FlutterPreviewContent declaration is required.');
    }
    final paneElement = _unique(panesElement, flutterPane);
    final contentElement = _unique(paneElement, content);
    final viewElement = _sole(contentElement);
    if (viewElement.component is! FlutterEmbedView || !identical(viewElement.parent, contentElement)) {
      throw StateError('The original public FlutterEmbedView return is not mounted.');
    }
    mount = NormalFlutterMountIdentity(
      viewElement,
      viewElement.parent,
      viewElement.slot,
      viewElement.slot.target,
    );
  }
  return NormalPublicObservation({
    'component': originalDeclaration.component,
    'panelId': originalDeclaration.panelId,
    // Preserve actual null before the first public store write.
    'actualPublicStoreProps': store == null ? null : Map<String, String>.of(store),
    'actualFlutterEmbedViewElementMounted': mount != null,
    'privateStateRead': false,
    'FlutterWidgetPaintOrGlyphProved': false,
  }, mount);
}

Element _sole(Element owner) {
  final children = <Element>[];
  owner.visitChildren(children.add);
  if (children.length != 1 || !identical(children.single.parent, owner)) {
    throw StateError('The original sole public return edge is required.');
  }
  return children.single;
}

Element _unique(Element root, Component original) {
  final matches = <Element>[];
  void visit(Element element) {
    if (identical(element.component, original)) {
      matches.add(element);
      return;
    }
    element.visitChildren(visit);
  }

  visit(root);
  if (matches.length != 1) {
    throw StateError('A unique exact public declaration mount is required.');
  }
  return matches.single;
}

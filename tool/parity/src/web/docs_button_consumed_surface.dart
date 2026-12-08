import 'package:coui_web/coui_web.dart' as coui;
import 'package:jaspr/client.dart';

/// Already-bound consumed roles. This never authorizes a semantic entry.
abstract interface class WebButtonConsumedSurface {
  DomRenderElement get geometry;
  DomRenderElement get paint;
  DomRenderElement get text;
  void requireCurrent();
}

/// This follows Text.build's one declared Component.text child. It does not
/// search for the first text node or infer ownership from inherited CSS values.
final class WebButtonConsumedTextLeaf {
  const WebButtonConsumedTextLeaf(this.declaration, this.element, this.render);

  factory WebButtonConsumedTextLeaf.bind(
    Element labelElement,
    coui.Text label,
  ) {
    final span = labelElement.slot.target;
    final input = webButtonDomInput(labelElement);
    final declarations = input.children;
    if (label.textSpan != null ||
        label.data.isEmpty ||
        span is! DomElement ||
        input.tag != 'span' ||
        declarations == null ||
        declarations.length != 1 ||
        declarations.single is! Text) {
      throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: plain Text declaration');
    }
    final declaration = declarations.single as Text;
    final leaf = webButtonOnlyChild(span);
    if (leaf is! TextElement) {
      throw StateError('DOCS_CAPTURE_SURFACE_TEXT_LEAF_CHANGED');
    }
    final render = leaf.renderObject;
    final parent = webButtonDom(labelElement);
    if (declaration.text != label.data ||
        !identical(leaf.component, declaration) ||
        render is! DomRenderText ||
        !identical(render.parent, parent) ||
        !identical(render.node.parentNode, parent.node) ||
        parent.node.childNodes.length != 1 ||
        !identical(parent.node.childNodes.item(0), render.node) ||
        !render.node.isConnected ||
        render.node.data != declaration.text) {
      throw StateError('DOCS_CAPTURE_SURFACE_TEXT_LEAF_CHANGED');
    }
    return WebButtonConsumedTextLeaf(declaration, leaf, render);
  }

  final Text declaration;
  final TextElement element;
  final DomRenderText render;

  void requireCurrent(Element labelElement, coui.Text label) {
    final current = WebButtonConsumedTextLeaf.bind(labelElement, label);
    if (!identical(current.declaration, declaration) ||
        !identical(current.element, element) ||
        !identical(current.render, render)) {
      throw StateError('DOCS_CAPTURE_SURFACE_STALE_TEXT_LEAF');
    }
  }
}

Element webButtonOnlyChild(Element parent) {
  final children = <Element>[];
  parent.visitChildren(children.add);
  if (children.length != 1) {
    throw StateError('DOCS_CAPTURE_SURFACE_EDGE_CHANGED');
  }
  return children.single;
}

Element webButtonIdentityDescendant(Element root, Component original) {
  final matches = <Element>[];
  void visit(Element e) {
    if (identical(e.component, original)) matches.add(e);
    e.visitChildren(visit);
  }

  root.visitChildren(visit);
  if (matches.length != 1) {
    throw StateError('DOCS_CAPTURE_SURFACE_AMBIGUOUS_DECLARED_CHILD');
  }
  return matches.single;
}

DomRenderElement webButtonDom(Element e) {
  final target = e.slot.target;
  final render = target?.renderObject;
  if (render is! DomRenderElement) {
    throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: non-single DOM root');
  }
  final input = webButtonDomInput(e);
  final declared = webButtonDeclaration(input);
  final actual = {
    for (var i = 0; i < render.node.attributes.length; i++)
      render.node.attributes.item(i)!.name: render.node.attributes
          .item(i)!
          .value,
  };
  if (input.tag != render.node.localName ||
      declared.length != actual.length ||
      declared.entries.any((p) => actual[p.key] != p.value)) {
    throw StateError('DOCS_CAPTURE_SURFACE_DOM_DECLARATION_CHANGED');
  }
  return render;
}

DomComponent webButtonDomInput(Element e) {
  final input = e.slot.target?.component;
  if (input is! DomComponent) {
    throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: normal DOM declaration');
  }
  return input;
}

Map<String, String> webButtonDeclaration(DomComponent input) => {
  'id': ?input.id,
  if (input.classes?.isNotEmpty == true) 'class': input.classes!,
  if (input.styles != null && input.styles!.properties.isNotEmpty)
    'style': input.styles!.properties.entries
        .map((p) => '${p.key}: ${p.value}')
        .join('; '),
  ...?input.attributes,
};

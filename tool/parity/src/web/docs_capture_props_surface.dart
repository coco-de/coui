part of 'docs_capture_surface.dart';

/// Normal props returns with explicit production roles. This does not replace
/// the established Button witness or establish cross-engine correspondence.
final class WebDocsPropsSurface {
  WebDocsPropsSurface._(
    this.contract,
    this.input,
    this.captureElement,
    this._read,
  );

  factory WebDocsPropsSurface.bind({
    required DocsCaptureSurface contract,
    required RecordedDocsPlaygroundInput input,
    required Element captureElement,
  }) {
    contract
      ..requireCurrent(input.scene)
      ..requireSupportedPlayground();
    if (contract.supportsButtonPlayground) {
      throw StateError('DOCS_CAPTURE_SURFACE_BUTTON_WITNESS_REQUIRED');
    }
    final read = _readProps(contract, input, captureElement);
    return WebDocsPropsSurface._(contract, input, captureElement, read)
      ..requireCurrent();
  }

  final DocsCaptureSurface contract;
  final RecordedDocsPlaygroundInput input;
  final Element captureElement;
  final _PropsRead _read;
  Component get selectedComponent => _read.selected;
  Element get componentElement => _read.geometryElement;
  DomRenderElement get geometry => _read.geometry;
  DomRenderElement? get paint => _read.paint;
  DomRenderElement? get text => _read.text;
  Element? get textElement => _read.textElement;
  String? get primaryText => _read.primaryText;
  String get ownerRole => '${contract.recipe!.name} production owner';
  bool get hasSeparateBorderPaint => _read.separateBorderPaint;
  bool get layoutBoundsProveWholePaintExtent => false;

  void requireCurrent() {
    contract
      ..requireCurrent(input.scene)
      ..requireSupportedPlayground();
    final current = _readProps(contract, input, captureElement);
    if (!_samePropsObjects(_read.held, current.held) ||
        _read.parameters != current.parameters ||
        _read.declarations != current.declarations ||
        !identical(_read.geometry, current.geometry) ||
        !identical(_read.paint, current.paint) ||
        !identical(_read.text, current.text)) {
      throw StateError('DOCS_CAPTURE_PROPS_SURFACE_STALE');
    }
  }
}

final class _PropsRead {
  const _PropsRead(
    this.selected,
    this.geometryElement,
    this.geometry,
    this.paint,
    this.textElement,
    this.text,
    this.primaryText,
    this.held,
    this.parameters,
    this.declarations,
    this.separateBorderPaint,
  );
  final Component selected;
  final Element geometryElement;
  final DomRenderElement geometry;
  final DomRenderElement? paint;
  final Element? textElement;
  final DomRenderElement? text;
  final String? primaryText;
  final List<Object?> held;
  final String parameters;
  final String declarations;
  final bool separateBorderPaint;
}

_PropsRead _readProps(
  DocsCaptureSurface contract,
  RecordedDocsPlaygroundInput input,
  Element capture,
) {
  final route = input.read(capture);
  final seat = input.originalPreviewSeat;
  if (seat is! WebPlaygroundActions) {
    throw StateError('DOCS_CAPTURE_PROPS_SEAT_CHANGED');
  }
  final seatElement = _only(route.previewPaneElement);
  final selectedElement = _only(seatElement);
  final selected = seat.child;
  if (seatElement is! InheritedElement ||
      !identical(seatElement.component, seat) ||
      !identical(selectedElement.component, selected)) {
    throw StateError('DOCS_CAPTURE_PROPS_SELECTED_RETURN_CHANGED');
  }
  final held = <Object?>[
    ...route.held,
    seat,
    seatElement,
    selected,
    selectedElement,
  ];
  final declarations = <Map<String, String>>[];
  void ownDom(Element element) {
    final render = _dom(element);
    final declaration = _domInput(element);
    if (!render.node.isConnected) {
      throw StateError('DOCS_CAPTURE_PROPS_DOM_DETACHED');
    }
    held.addAll([element, declaration, render, render.node]);
    final children = declaration.children;
    if (children != null) {
      held.addAll(children);
    }
    for (var i = 0; i < render.node.childNodes.length; i++) {
      held.add(render.node.childNodes.item(i));
    }
    declarations.add(_declaration(declaration));
  }

  ownDom(selectedElement);
  var geometryElement = selectedElement;
  Element? paintElement;
  Element? textElement;
  String? primaryText;
  var separateBorderPaint = false;
  void suppliedText(Component? child) {
    if (child is! coui.Text || child.textSpan != null) {
      throw StateError('DOCS_CAPTURE_PROPS_REQUIRED_PLAIN_TEXT_CHANGED');
    }
    textElement = _identityDescendant(selectedElement, child);
    primaryText = child.data;
    held.add(child);
  }

  DomComponent requiredSpan(Component original) {
    final element = _identityDescendant(selectedElement, original);
    final DomComponent output;
    if (original is coui.span) {
      output = _forwardedPropsDom(
        element,
        original,
        tag: 'span',
        id: original.id,
        classes: original.classes,
        styles: original.styles,
        attributes: original.attributes,
        events: original.events,
        children: original.children,
      );
    } else if (original is DomComponent &&
        original.tag == 'span' &&
        identical(_domInput(element), original)) {
      output = original;
    } else {
      throw StateError('DOCS_CAPTURE_PROPS_DECLARED_SPAN_CHANGED');
    }
    ownDom(element);
    return output;
  }

  switch (contract.recipe!) {
    case DocsSurfaceRecipe.badge:
      if (selected is! coui.Badge) {
        throw StateError('DOCS_CAPTURE_PROPS_BADGE_RETURN_CHANGED');
      }
      paintElement = selectedElement;
      if (selected.form != coui.CoreBadgeForm.dot) {
        suppliedText(selected.child);
      }
    case DocsSurfaceRecipe.validationBadge:
      if (selected is! coui.ValidationBadge) {
        throw StateError('DOCS_CAPTURE_PROPS_VALIDATION_RETURN_CHANGED');
      }
      paintElement = selectedElement;
      final children = _requiredChildren(_domInput(selectedElement), 2);
      if (children.first is! coui.Icon) {
        throw StateError('DOCS_CAPTURE_PROPS_VALIDATION_ICON_EDGE_CHANGED');
      }
      final label = requiredSpan(children[1]);
      final text = _requiredChildren(label, 1).single;
      if (text is! coui.Text || text.data != selected.label) {
        throw StateError('DOCS_CAPTURE_PROPS_VALIDATION_LABEL_EDGE_CHANGED');
      }
      suppliedText(text);
    case DocsSurfaceRecipe.chip:
      if (selected is! coui.Chip) {
        throw StateError('DOCS_CAPTURE_PROPS_CHIP_RETURN_CHANGED');
      }
      if (selected.onTap != null) {
        final clickableElement = _only(selectedElement);
        final clickable = clickableElement.component;
        if (clickable is! coui.Clickable || clickable.child is! DomComponent) {
          throw StateError('DOCS_CAPTURE_PROPS_CHIP_CLICKABLE_EDGE_CHANGED');
        }
        held.addAll([clickableElement, clickable, clickable.child]);
        paintElement = _identityDescendant(selectedElement, clickable.child!);
      } else {
        paintElement = selectedElement;
      }
      final children = _domInput(paintElement).children;
      if (children == null ||
          selected.child != null ||
          selected.label == null) {
        throw StateError('DOCS_CAPTURE_PROPS_CHIP_LABEL_DECLARATION_CHANGED');
      }
      var index = _stylePrefix(children);
      if (selected.leading != null) {
        index += 2;
      }
      if (selected.prefixLabel != null) {
        index += 2;
      }
      final expected =
          index +
          1 +
          (selected.trailing == null ? 0 : 2) +
          (selected.onRemove != null && selected.enabled ? 2 : 0);
      if (children.length != expected) {
        throw StateError('DOCS_CAPTURE_PROPS_CHIP_SLOT_ROSTER_CHANGED');
      }
      final label = requiredSpan(children[index]);
      final text = _requiredChildren(label, 1).single;
      final original = selected.label!;
      final limit = selected.maxLength;
      final display = limit != null && original.length > limit
          ? '${original.substring(0, limit)}...'
          : original;
      if (text is! coui.Text || text.data != display) {
        throw StateError('DOCS_CAPTURE_PROPS_CHIP_PRIMARY_LABEL_CHANGED');
      }
      suppliedText(text);
    case DocsSurfaceRecipe.outlinedContainer:
      if (selected is! coui.OutlinedContainer) {
        throw StateError('DOCS_CAPTURE_PROPS_OUTLINED_RETURN_CHANGED');
      }
      paintElement = selectedElement;
      final children = _domInput(selectedElement).children;
      separateBorderPaint =
          children != null &&
          children.isNotEmpty &&
          children.first is DomComponent &&
          (children.first as DomComponent).tag == 'svg';
      suppliedText(selected.child);
    case DocsSurfaceRecipe.label:
      if (selected is! coui.Label) {
        throw StateError('DOCS_CAPTURE_PROPS_LABEL_RETURN_CHANGED');
      }
      final children = _requiredChildren(
        _domInput(selectedElement),
        (selected.icon == null ? 0 : 2) + 1 + (selected.isRequired ? 2 : 0),
      );
      final labelIndex = selected.icon == null ? 0 : 2;
      final text = children[labelIndex];
      if (text is! coui.Text || text.data != selected.text) {
        throw StateError('DOCS_CAPTURE_PROPS_LABEL_PRIMARY_SLOT_CHANGED');
      }
      suppliedText(text);
    case DocsSurfaceRecipe.text:
      if (selected is! coui.div) {
        throw StateError('DOCS_CAPTURE_PROPS_TEXT_WRAPPER_CHANGED');
      }
      final output = _forwardedPropsDom(
        selectedElement,
        selected,
        tag: 'div',
        id: selected.id,
        classes: selected.classes,
        styles: selected.styles,
        attributes: selected.attributes,
        events: selected.events,
        children: selected.children,
      );
      final text = _requiredChildren(output, 1).single;
      suppliedText(text);
      geometryElement = textElement!;
    case DocsSurfaceRecipe.textBlock:
      var blockElement = selectedElement;
      var block = selected;
      if (block is Builder) {
        // Observe the normal already-built output; never invoke its callback.
        blockElement = _only(selectedElement);
        block = blockElement.component;
        held.addAll([blockElement, block]);
      }
      if (block is! coui.TextBlock ||
          block.children != null ||
          block.text == null) {
        throw StateError('DOCS_CAPTURE_PROPS_TEXT_BLOCK_RETURN_CHANGED');
      }
      geometryElement = blockElement;
      textElement = blockElement;
      primaryText = block.text;
    case DocsSurfaceRecipe.button:
      throw StateError('DOCS_CAPTURE_SURFACE_BUTTON_WITNESS_REQUIRED');
  }
  ownDom(geometryElement);
  if (paintElement != null) {
    ownDom(paintElement);
  }
  if (textElement != null) {
    ownDom(textElement!);
    final literal = _propsLiteral(textElement!, primaryText!);
    held.addAll([literal.$1, literal.$2, literal.$3]);
  }
  final geometry = _dom(geometryElement);
  final text = textElement == null ? null : _dom(textElement!);
  if (text != null && !geometry.node.contains(text.node)) {
    throw StateError('DOCS_CAPTURE_PROPS_TEXT_GEOMETRY_EDGE_CHANGED');
  }
  return _PropsRead(
    selected,
    geometryElement,
    geometry,
    paintElement == null ? null : _dom(paintElement),
    textElement,
    text,
    primaryText,
    held,
    jsonEncode(route.parameters),
    jsonEncode(declarations),
    separateBorderPaint,
  );
}

List<Component> _requiredChildren(DomComponent owner, int length) {
  final children = owner.children;
  if (children == null || children.length != length) {
    throw StateError('DOCS_CAPTURE_PROPS_DECLARED_ROSTER_CHANGED');
  }
  return children;
}

/// The pinned public div/span build forwards these inputs unchanged. Observe
/// its already-built single output; never call that build or a factory again.
DomComponent _forwardedPropsDom(
  Element element,
  Component original, {
  required String tag,
  required String? id,
  required String? classes,
  required coui.Styles? styles,
  required Map<String, String>? attributes,
  required Map<String, EventCallback>? events,
  required List<Component> children,
}) {
  final target = element.slot.target;
  final output = _domInput(element);
  if (!identical(element.component, original) ||
      target is! DomElement ||
      !identical(_only(element), target) ||
      !identical(target.component, output) ||
      output.tag != tag ||
      output.id != id ||
      output.classes != classes ||
      !identical(output.styles, styles) ||
      !identical(output.attributes, attributes) ||
      !identical(output.events, events) ||
      !identical(output.children, children)) {
    throw StateError('DOCS_CAPTURE_PROPS_FORWARDED_DOM_CHANGED');
  }
  return output;
}

int _stylePrefix(List<Component> children) =>
    children.isNotEmpty &&
        children.first is DomComponent &&
        (children.first as DomComponent).tag == 'style'
    ? 1
    : 0;

(Text, TextElement, DomRenderText) _propsLiteral(Element owner, String value) {
  final target = owner.slot.target;
  final declaration = _domInput(owner);
  final children = _requiredChildren(declaration, 1);

  final child = children.single;
  if (target is! DomElement || child is! Text) {
    throw StateError('DOCS_CAPTURE_PROPS_LITERAL_DECLARATION_CHANGED');
  }
  final leaf = _only(target);
  final parent = _dom(owner);
  if (leaf is! TextElement ||
      !identical(leaf.component, child) ||
      child.text != value) {
    throw StateError('DOCS_CAPTURE_PROPS_LITERAL_ELEMENT_CHANGED');
  }
  final render = leaf.renderObject;
  if (render is! DomRenderText ||
      !identical(render.parent, parent) ||
      !identical(render.node.parentNode, parent.node) ||
      parent.node.childNodes.length != 1 ||
      !identical(parent.node.childNodes.item(0), render.node) ||
      !render.node.isConnected ||
      render.node.data != value) {
    throw StateError('DOCS_CAPTURE_PROPS_LITERAL_PHYSICAL_EDGE_CHANGED');
  }
  return (child, leaf, render);
}

bool _samePropsObjects(List<Object?> a, List<Object?> b) =>
    a.length == b.length && a.indexed.every((p) => identical(p.$2, b[p.$1]));

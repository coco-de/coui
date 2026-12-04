import 'dart:convert';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/web_playground_actions.dart';
import 'package:jaspr/client.dart';

import '../source/docs_capture_surface.dart';
import 'docs_measurement_frame.dart';
import 'docs_playground_current_route.dart';

part 'docs_capture_props_surface.dart';

/// A new selected-component witness. The older opaque stage receipt does not
/// establish this interior ownership, and no CSS values identify these owners.
final class WebDocsCaptureSurface {
  WebDocsCaptureSurface._(
    this.contract,
    this._entry,
    this.componentElement,
    this.button,
    this.geometry,
    this.textElement,
    this.text,
    this._entryHeld,
    this._entryParameters,
    this._rootInput,
    this._textInput,
    this._rootDeclaration,
    this._textDeclaration,
    this._textLeaf,
  );

  factory WebDocsCaptureSurface.bind({
    required DocsCaptureSurface contract,
    required RecordedDocsPlaygroundInput input,
    required Element captureElement,
  }) {
    return WebDocsCaptureSurface._bind(
      contract: contract,
      entry: _WebDocumentationEntry(input, captureElement),
    );
  }

  factory WebDocsCaptureSurface.bindMeasurementFrame({
    required DocsCaptureSurface contract,
    required WebDocsMeasurementFrameWitness witness,
  }) => WebDocsCaptureSurface._bind(
    contract: contract,
    entry: _WebMeasurementFrameEntry(witness),
  );

  factory WebDocsCaptureSurface._bind({
    required DocsCaptureSurface contract,
    required _WebSurfaceEntry entry,
  }) {
    contract.requireButtonPlayground();
    final selected = entry.read(contract);
    final componentElement = selected.element;
    final button = selected.button;
    if (button.child is! coui.Text ||
        (button.child as coui.Text).textSpan != null) {
      throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: original Button/Text');
    }
    final textElement = _identityDescendant(componentElement, button.child);
    final geometry = _dom(componentElement);
    final text = _dom(textElement);
    final rootInput = _domInput(componentElement);
    final textInput = _domInput(textElement);
    final textLeaf = _PlainTextLeaf.bind(
      textElement,
      button.child as coui.Text,
    );
    if (geometry.node.localName != button.tag ||
        !const {'button', 'a'}.contains(button.tag) ||
        !geometry.node.contains(text.node)) {
      throw StateError('DOCS_CAPTURE_SURFACE_RENDER_EDGE_CHANGED');
    }
    return WebDocsCaptureSurface._(
      contract,
      entry,
      componentElement,
      button,
      geometry,
      textElement,
      text,
      List<Object?>.of(selected.held),
      selected.parameters,
      rootInput,
      textInput,
      jsonEncode(_declaration(rootInput)),
      jsonEncode(_declaration(textInput)),
      textLeaf,
    )..requireCurrent();
  }

  final DocsCaptureSurface contract;
  final _WebSurfaceEntry _entry;

  final Element componentElement;
  final coui.Button button;
  final DomRenderElement geometry;
  final Element textElement;
  final DomRenderElement text;
  final List<Object?> _entryHeld;
  final String _entryParameters;
  final DomComponent _rootInput;
  final DomComponent _textInput;
  final String _rootDeclaration;
  final String _textDeclaration;
  final _PlainTextLeaf _textLeaf;

  DocsCaptureSurfaceEntryKind get entryKind => _entry.kind;

  /// An authored frame cannot borrow the old documentation input or route.
  RecordedDocsPlaygroundInput get input {
    final entry = _entry;
    if (entry is! _WebDocumentationEntry) {
      throw StateError('DOCS_CAPTURE_SURFACE_NORMAL_DOCUMENTATION_REQUIRED');
    }
    return entry.input;
  }

  Element get captureElement {
    final entry = _entry;
    if (entry is! _WebDocumentationEntry) {
      throw StateError('DOCS_CAPTURE_SURFACE_NORMAL_DOCUMENTATION_REQUIRED');
    }
    return entry.captureElement;
  }

  /// The exact plain-text leaf emitted by the retained public Text component.
  DomRenderText get textLeaf => _textLeaf.render;

  TextElement get textLeafElement => _textLeaf.element;

  /// Button's own returned DOM element declares its actual paint channels.
  DomRenderElement get paint => geometry;

  /// A layout rectangle alone says nothing about outside focus/shadow paint.
  bool get layoutBoundsProveWholePaintExtent => false;

  void requireCurrent() {
    contract.requireButtonPlayground();
    final selected = _entry.read(contract);
    if (selected.held.length != _entryHeld.length ||
        selected.held.indexed.any((p) => !identical(p.$2, _entryHeld[p.$1])) ||
        selected.parameters != _entryParameters ||
        !identical(selected.element, componentElement) ||
        !identical(selected.button, button) ||
        !identical(componentElement.component, button) ||
        !identical(
          _identityDescendant(componentElement, button.child),
          textElement,
        ) ||
        !identical(_dom(componentElement), geometry) ||
        !identical(_dom(textElement), text) ||
        !identical(_domInput(componentElement), _rootInput) ||
        !identical(_domInput(textElement), _textInput) ||
        jsonEncode(_declaration(_rootInput)) != _rootDeclaration ||
        jsonEncode(_declaration(_textInput)) != _textDeclaration ||
        !geometry.node.isConnected ||
        !text.node.isConnected ||
        !geometry.node.contains(text.node)) {
      throw StateError('DOCS_CAPTURE_SURFACE_STALE');
    }
    _textLeaf.requireCurrent(textElement, button.child as coui.Text);
  }
}

typedef _WebSelectedReturn = ({
  Element element,
  coui.Button button,
  List<Object?> held,
  String parameters,
});

sealed class _WebSurfaceEntry {
  const _WebSurfaceEntry();
  DocsCaptureSurfaceEntryKind get kind;
  _WebSelectedReturn read(DocsCaptureSurface contract);
}

final class _WebDocumentationEntry extends _WebSurfaceEntry {
  const _WebDocumentationEntry(this.input, this.captureElement);
  final RecordedDocsPlaygroundInput input;
  final Element captureElement;

  @override
  DocsCaptureSurfaceEntryKind get kind =>
      DocsCaptureSurfaceEntryKind.normalDocumentation;
  @override
  _WebSelectedReturn read(DocsCaptureSurface contract) {
    contract.requireCurrent(input.scene);
    final route = input.read(captureElement);
    final seat = input.originalPreviewSeat;
    if (seat is! WebPlaygroundActions || seat.child is! coui.Button) {
      throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: selected public seat');
    }
    final seatElement = _only(route.previewPaneElement);
    if (seatElement is! InheritedElement ||
        !identical(seatElement.component, seat)) {
      throw StateError('DOCS_CAPTURE_SURFACE_SEAT_CHANGED');
    }
    final selected = _only(seatElement);
    if (!identical(selected.component, seat.child)) {
      throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: original Button/Text');
    }
    return (
      element: selected,
      button: seat.child as coui.Button,
      held: route.held,
      parameters: jsonEncode(route.parameters),
    );
  }
}

final class _WebMeasurementFrameEntry extends _WebSurfaceEntry {
  const _WebMeasurementFrameEntry(this.witness);
  final WebDocsMeasurementFrameWitness witness;

  @override
  DocsCaptureSurfaceEntryKind get kind =>
      DocsCaptureSurfaceEntryKind.authoredMeasurementFrame;
  @override
  _WebSelectedReturn read(DocsCaptureSurface contract) {
    witness.requireCurrent();
    final input = witness.input;
    contract.requireCurrent(input.scene);
    final original = input.originalReturn;
    if (input.frameCase.originalRequest.descriptor['component'] !=
            contract.sourceComponent ||
        original is! coui.Button ||
        !identical(witness.returnElement.component, original)) {
      throw StateError('DOCS_CAPTURE_SURFACE_FRAME_RETURN_CHANGED');
    }
    return (
      element: witness.returnElement,
      button: original,
      held: [
        witness,
        input,
        witness.frameElement,
        witness.frameDomElement,
        witness.actionElement,
        witness.returnElement,
        original,
      ],
      parameters: jsonEncode({
        'entryKind': kind.name,
        'caseId': input.frameCase.caseId,
        'sceneIdentity': input.scene.identity,
      }),
    );
  }
}

/// This follows Text.build's one declared Component.text child. It does not
/// search for the first text node or infer ownership from inherited CSS values.
final class _PlainTextLeaf {
  const _PlainTextLeaf(this.declaration, this.element, this.render);

  factory _PlainTextLeaf.bind(Element labelElement, coui.Text label) {
    final span = labelElement.slot.target;
    final input = _domInput(labelElement);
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
    final leaf = _only(span);
    if (leaf is! TextElement) {
      throw StateError('DOCS_CAPTURE_SURFACE_TEXT_LEAF_CHANGED');
    }
    final render = leaf.renderObject;
    final parent = _dom(labelElement);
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
    return _PlainTextLeaf(declaration, leaf, render);
  }

  final Text declaration;
  final TextElement element;
  final DomRenderText render;

  void requireCurrent(Element labelElement, coui.Text label) {
    final current = _PlainTextLeaf.bind(labelElement, label);
    if (!identical(current.declaration, declaration) ||
        !identical(current.element, element) ||
        !identical(current.render, render)) {
      throw StateError('DOCS_CAPTURE_SURFACE_STALE_TEXT_LEAF');
    }
  }
}

Element _only(Element parent) {
  final children = <Element>[];
  parent.visitChildren(children.add);
  if (children.length != 1) {
    throw StateError('DOCS_CAPTURE_SURFACE_EDGE_CHANGED');
  }
  return children.single;
}

Element _identityDescendant(Element root, Component original) {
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

DomRenderElement _dom(Element e) {
  final target = e.slot.target;
  final render = target?.renderObject;
  if (render is! DomRenderElement) {
    throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: non-single DOM root');
  }
  final input = _domInput(e);
  final declared = _declaration(input);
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

DomComponent _domInput(Element e) {
  final input = e.slot.target?.component;
  if (input is! DomComponent) {
    throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: normal DOM declaration');
  }
  return input;
}

Map<String, String> _declaration(DomComponent input) => {
  'id': ?input.id,
  if (input.classes?.isNotEmpty == true) 'class': input.classes!,
  if (input.styles != null && input.styles!.properties.isNotEmpty)
    'style': input.styles!.properties.entries
        .map((p) => '${p.key}: ${p.value}')
        .join('; '),
  ...?input.attributes,
};

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show Center, ConstrainedBox, DecoratedBox, Element, Widget;

import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import 'box_padding_preview_receipts.dart';
import 'docs_button_consumed_surface.dart';
import 'docs_measurement_frame.dart';

/// Real mounted owners of the selected component, not its documentation frame.
final class NativeDocsCaptureSurface implements NativeButtonConsumedSurface {
  NativeDocsCaptureSurface._(
    this.contract,
    this._entry,
    this.componentElement,
    this.button,
    this.geometry,
    this.paintElement,
    this.paint,
    this.textElement,
    this.text,
    this._frameElements,
    this._frameInputs,
    this._paintInput,
    this._paintDeclaration,
    this._textDeclaration,
    this.focusElement,
    this.interactionElement,
    this._focusInput,
    this._interactionInput,
    this._contentElement,
    this._contentInput,
    this.opacityPath,
    this.focusRing,
  );

  factory NativeDocsCaptureSurface.bind({
    required DocsCaptureSurface contract,
    required ValidatedPreviewReceipt receipt,
  }) {
    return NativeDocsCaptureSurface._bind(
      contract: contract,
      entry: _NativeDocumentationEntry(receipt),
    );
  }

  factory NativeDocsCaptureSurface.bindMeasurementFrame({
    required DocsCaptureSurface contract,
    required NativeDocsMeasurementFrameWitness witness,
  }) => NativeDocsCaptureSurface._bind(
    contract: contract,
    entry: _NativeMeasurementFrameEntry(witness),
  );

  factory NativeDocsCaptureSurface._bind({
    required DocsCaptureSurface contract,
    required _NativeSurfaceEntry entry,
  }) {
    contract.requireButtonPlayground();
    entry.requireContract(contract);
    final path = _buttonPath(entry);
    final element = path.last;
    final button = element.widget as coui.Button;
    final label = button.child;
    if (label is! coui.Text) {
      throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: non-plain Button child');
    }
    final textElement = nativeButtonIdentityDescendant(element, label);
    final geometry = element.findRenderObject();
    final text = textElement.findRenderObject();
    final content = nativeButtonProductionContent(element, button);
    final painted = nativeButtonProductionPaint(element, button);
    if (geometry is! RenderBox ||
        !geometry.hasSize ||
        text is! RenderParagraph) {
      throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: ambiguous owner roles');
    }
    return NativeDocsCaptureSurface._(
      contract,
      entry,
      element,
      button,
      geometry,
      painted,
      painted.renderObject! as RenderDecoratedBox,
      textElement,
      text,
      path,
      path.map((e) => e.widget).toList(),
      painted.widget,
      (painted.renderObject! as RenderDecoratedBox).decoration,
      text.text,
      content.focus,
      content.interaction,
      content.focus.widget,
      content.interaction.widget,
      content.content,
      content.content.widget,
      NativeButtonConsumedOpacityPath.bind(
        component: element,
        button: button,
        geometry: geometry,
        paintElement: painted,
        paint: painted.renderObject! as RenderDecoratedBox,
      ),
      NativeButtonConsumedFocusRing.bind(
        component: element,
        button: button,
        geometry: geometry,
      ),
    )..requireCurrent();
  }

  final DocsCaptureSurface contract;
  final _NativeSurfaceEntry _entry;

  final Element componentElement;
  @override
  final coui.Button button;
  @override
  final RenderBox geometry;
  @override
  final Element paintElement;
  @override
  final RenderDecoratedBox paint;
  @override
  final Element textElement;
  @override
  final RenderParagraph text;
  final List<Element> _frameElements;
  final List<Widget> _frameInputs;
  final Widget _paintInput;
  final Decoration _paintDeclaration;
  final InlineSpan _textDeclaration;

  /// Separate exterior ring owner; it is not the Button's fill owner.
  final Element focusElement;
  @override
  final Element interactionElement;
  final Widget _focusInput;
  final Widget _interactionInput;
  final Element _contentElement;
  final Widget _contentInput;
  @override
  final NativeButtonConsumedOpacityPath opacityPath;
  @override
  final NativeButtonConsumedFocusRing focusRing;

  DocsCaptureSurfaceEntryKind get entryKind => _entry.kind;

  /// The old registry receipt is never manufactured for an authored frame.
  ValidatedPreviewReceipt get receipt {
    final entry = _entry;
    if (entry is! _NativeDocumentationEntry) {
      throw StateError('DOCS_CAPTURE_SURFACE_NORMAL_DOCUMENTATION_REQUIRED');
    }
    return entry.receipt;
  }

  /// Old entries retain the exact old root. New entries use the actual frame.
  @override
  RenderObject? get captureCoordinateRoot {
    _entry.requireContract(contract);
    return _entry.captureCoordinateRoot;
  }

  /// Layout bounds do not prove coverage of an outside FocusOutline/shadow.
  bool get layoutBoundsProveWholePaintExtent => false;

  @override
  void requireCurrent() {
    contract.requireButtonPlayground();
    _entry.requireContract(contract);
    final path = _buttonPath(_entry);
    final content = nativeButtonProductionContent(componentElement, button);
    if (path.length != _frameElements.length ||
        [for (var i = 0; i < path.length; i++) i].any(
          (i) =>
              !identical(path[i], _frameElements[i]) ||
              !identical(path[i].widget, _frameInputs[i]),
        ) ||
        !identical(path.last, componentElement) ||
        !identical(componentElement.widget, button) ||
        !identical(content.focus, focusElement) ||
        !identical(focusElement.widget, _focusInput) ||
        !identical(content.interaction, interactionElement) ||
        !identical(interactionElement.widget, _interactionInput) ||
        !identical(content.content, _contentElement) ||
        !identical(_contentElement.widget, _contentInput) ||
        !identical(
          nativeButtonIdentityDescendant(componentElement, button.child),
          textElement,
        ) ||
        !identical(componentElement.findRenderObject(), geometry) ||
        !identical(textElement.findRenderObject(), text) ||
        !paintElement.mounted ||
        !identical(
          nativeButtonProductionPaint(componentElement, button),
          paintElement,
        ) ||
        !identical(paintElement.widget, _paintInput) ||
        !identical(paintElement.renderObject, paint) ||
        !identical(paint.decoration, _paintDeclaration) ||
        !identical(text.text, _textDeclaration) ||
        !geometry.attached ||
        !paint.attached ||
        !text.attached) {
      throw StateError('DOCS_CAPTURE_SURFACE_STALE');
    }
    opacityPath.requireCurrent();
    focusRing.requireCurrent();
  }
}

sealed class _NativeSurfaceEntry {
  const _NativeSurfaceEntry();
  DocsCaptureSurfaceEntryKind get kind;
  List<Element> get selectedPath;
  RenderObject? get captureCoordinateRoot;
  void requireContract(DocsCaptureSurface contract);
}

final class _NativeDocumentationEntry extends _NativeSurfaceEntry {
  const _NativeDocumentationEntry(this.receipt);
  final ValidatedPreviewReceipt receipt;

  @override
  DocsCaptureSurfaceEntryKind get kind =>
      DocsCaptureSurfaceEntryKind.normalDocumentation;
  @override
  List<Element> get selectedPath => nativeDocsSelectedPath(receipt);
  @override
  RenderObject? get captureCoordinateRoot =>
      receipt.captureRoot.findRenderObject();
  @override
  void requireContract(DocsCaptureSurface contract) {
    receipt.requireCurrent();
    if (receipt.sceneValueAuthority.component != contract.sourceComponent ||
        receipt.sceneValueAuthority.tag != contract.scene.tag ||
        receipt.sceneValueAuthority.reference != contract.scene.reference ||
        receipt.sceneValueAuthority.sceneValueSha256 !=
            contract.sceneValueSha256) {
      throw StateError('DOCS_CAPTURE_SURFACE_RECEIPT_SCENE_MISMATCH');
    }
  }
}

final class _NativeMeasurementFrameEntry extends _NativeSurfaceEntry {
  const _NativeMeasurementFrameEntry(this.witness);
  final NativeDocsMeasurementFrameWitness witness;

  @override
  DocsCaptureSurfaceEntryKind get kind =>
      DocsCaptureSurfaceEntryKind.authoredMeasurementFrame;
  @override
  List<Element> get selectedPath => [witness.returnElement];
  @override
  RenderObject get captureCoordinateRoot => witness.frame;
  @override
  void requireContract(DocsCaptureSurface contract) {
    witness.requireCurrent();
    final fixture = witness.fixture;
    contract.requireCurrent(fixture.scene);
    if (fixture.frameCase.originalRequest.descriptor['component'] !=
            contract.sourceComponent ||
        !identical(witness.returnElement.widget, fixture.originalReturn)) {
      throw StateError('DOCS_CAPTURE_SURFACE_FRAME_RETURN_CHANGED');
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

Element _declaredChild(Element parent, Widget? child) {
  final actual = _only(parent);
  if (!identical(actual.widget, child)) {
    throw StateError('DOCS_CAPTURE_SURFACE_DECLARED_CHILD_CHANGED');
  }
  return actual;
}

List<Element> _buttonPath(_NativeSurfaceEntry entry) {
  final path = entry.selectedPath;
  if (path.last.widget is! coui.Button) {
    throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: selected public type');
  }
  return path;
}

/// The normal Playground's exact declared selection seat, before typed roles.
/// This follows public child edges, never a descendant/type/value search.
List<Element> nativeDocsSelectedPath(ValidatedPreviewReceipt receipt) {
  // The receipt return is _PlaygroundFrame. Its normal build has already run.
  final constrained = _only(receipt.registryResultElement);
  final constrainedInput = constrained.widget;
  if (constrainedInput is! ConstrainedBox) {
    throw StateError('DOCS_CAPTURE_SURFACE_FRAME_CHANGED');
  }
  final frame = _declaredChild(constrained, constrainedInput.child);
  final frameInput = frame.widget;
  if (frameInput is! DecoratedBox) {
    throw StateError('DOCS_CAPTURE_SURFACE_FRAME_CHANGED');
  }
  final center = _declaredChild(frame, frameInput.child);
  final centerInput = center.widget;
  if (centerInput is! Center) {
    throw StateError('DOCS_CAPTURE_SURFACE_FRAME_CHANGED');
  }
  final component = _declaredChild(center, centerInput.child);
  return [receipt.registryResultElement, constrained, frame, center, component];
}

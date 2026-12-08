import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'docs_button_consumed_surface.dart';

/// The selected Button's current own padding, separate from its border inset.
///
/// Reads the already-mounted public Container/Padding declarations and render
/// objects. It neither calls a builder nor derives padding from measured gaps.
final class NativeButtonConsumedPadding
    implements NativeButtonConsumedPaddingRoles {
  NativeButtonConsumedPadding._(this.surface, this._initial);

  factory NativeButtonConsumedPadding.bind({
    required NativeButtonConsumedSurface surface,
  }) => NativeButtonConsumedPadding._(surface, _read(surface));

  static const quantity = 'docs-selected-component-own-padding-v1';

  @override
  final NativeButtonConsumedSurface surface;
  final _PaddingState _initial;

  Element get containerElement => _initial.containerElement;
  Container get container => _initial.container;
  Element? get animationElement => _initial.animationElement;
  AnimatedContainer? get animationTarget => _initial.animationTarget;
  Element get paddingElement => _initial.paddingElement;
  Padding get paddingDeclaration => _initial.paddingDeclaration;
  RenderPadding get renderPadding => _initial.renderPadding;
  Element get contentElement => _initial.contentElement;
  @override
  TextDirection? get textDirection => _initial.direction;

  /// Public padding on the current (possibly interpolated) inner Container.
  @override
  EdgeInsets get ownPadding => _initial.own;

  /// Decoration.padding uses each border side's strokeInset, not its width.
  @override
  EdgeInsets get borderInsets => _initial.border;

  /// Total insets actually installed on this mounted RenderPadding.
  @override
  EdgeInsets get renderedPadding => _initial.total;

  /// Expanded sizing and parent allocation require their own source proof.
  bool get expandedConstraintProvenanceProved => false;

  @override
  void requireCurrent() {
    final current = _read(surface);
    if (!identical(current.containerElement, _initial.containerElement) ||
        !identical(current.container, _initial.container) ||
        !identical(current.animationElement, _initial.animationElement) ||
        !identical(current.animationTarget, _initial.animationTarget) ||
        !identical(current.paddingElement, _initial.paddingElement) ||
        !identical(current.paddingDeclaration, _initial.paddingDeclaration) ||
        !identical(current.renderPadding, _initial.renderPadding) ||
        !identical(current.contentElement, _initial.contentElement) ||
        !identical(current.contentInput, _initial.contentInput) ||
        !identical(current.contentRender, _initial.contentRender) ||
        current.direction != _initial.direction ||
        current.own != _initial.own ||
        current.border != _initial.border ||
        current.total != _initial.total) {
      throw StateError('DOCS_CAPTURE_PADDING_STALE');
    }
  }
}

final class _PaddingState {
  const _PaddingState({
    required this.containerElement,
    required this.container,
    required this.animationElement,
    required this.animationTarget,
    required this.paddingElement,
    required this.paddingDeclaration,
    required this.renderPadding,
    required this.contentElement,
    required this.contentInput,
    required this.contentRender,
    required this.direction,
    required this.own,
    required this.border,
    required this.total,
  });

  final Element containerElement;
  final Container container;
  final Element? animationElement;
  final AnimatedContainer? animationTarget;
  final Element paddingElement;
  final Padding paddingDeclaration;
  final RenderPadding renderPadding;
  final Element contentElement;
  final Widget contentInput;
  final RenderBox contentRender;
  final TextDirection? direction;
  final EdgeInsets own;
  final EdgeInsets border;
  final EdgeInsets total;
}

_PaddingState _read(NativeButtonConsumedSurface surface) {
  surface.requireCurrent();
  final paintElement = surface.paintElement;
  final paintInput = paintElement.widget;
  final containerElement = _parent(paintElement);
  final containerInput = containerElement.widget;
  if (paintInput is! DecoratedBox ||
      paintInput.position != DecorationPosition.background ||
      containerInput is! Container ||
      !identical(_only(containerElement), paintElement) ||
      !identical(containerInput.decoration, paintInput.decoration) ||
      containerInput.decoration is! BoxDecoration ||
      containerInput.alignment != null ||
      containerInput.color != null ||
      containerInput.foregroundDecoration != null ||
      containerInput.constraints != null ||
      containerInput.margin != null ||
      containerInput.transform != null ||
      containerInput.clipBehavior != Clip.none ||
      containerInput.child == null) {
    throw StateError('DOCS_CAPTURE_PADDING_UNPROVED: Container return');
  }

  final parent = _parent(containerElement);
  Element? animationElement;
  AnimatedContainer? animationTarget;
  if (surface.button.disableTransition) {
    if (parent.widget is AnimatedContainer) {
      throw StateError('DOCS_CAPTURE_PADDING_BRANCH_CHANGED');
    }
  } else {
    final input = parent.widget;
    if (input is! AnimatedContainer ||
        !identical(_only(parent), containerElement) ||
        !identical(input.child, containerInput.child) ||
        input.clipBehavior != containerInput.clipBehavior) {
      throw StateError(
        'DOCS_CAPTURE_PADDING_UNPROVED: animated current return',
      );
    }
    animationElement = parent;
    animationTarget = input;
  }

  final paddingElement = _declaredChild(paintElement, paintInput.child);
  final paddingInput = paddingElement.widget;
  final renderPadding = paddingElement.renderObject;
  if (paddingInput is! Padding ||
      renderPadding is! RenderPadding ||
      !renderPadding.attached ||
      !renderPadding.hasSize ||
      !identical(surface.paint.child, renderPadding) ||
      !identical(paddingInput.child, containerInput.child)) {
    throw StateError('DOCS_CAPTURE_PADDING_UNPROVED: declared Padding');
  }
  final contentElement = _declaredChild(paddingElement, paddingInput.child);
  final contentRender = contentElement.findRenderObject();
  if (contentRender is! RenderBox ||
      !identical(renderPadding.child, contentRender)) {
    throw StateError('DOCS_CAPTURE_PADDING_CONTENT_CHANGED');
  }

  final direction = paddingElement
      .getInheritedWidgetOfExactType<Directionality>()
      ?.textDirection;
  final decoration = containerInput.decoration!;
  final declaredTotal =
      containerInput.padding?.add(decoration.padding) ?? decoration.padding;
  // RenderPadding can keep an older equal-valued Insets instance. Its setter
  // intentionally returns early on ==; pointer equality would reject that.
  if (renderPadding.textDirection != direction ||
      renderPadding.padding != paddingInput.padding ||
      renderPadding.padding.resolve(direction) !=
          declaredTotal.resolve(direction) ||
      surface.paint.decoration != decoration) {
    throw StateError('DOCS_CAPTURE_PADDING_RENDER_VALUE_CHANGED');
  }
  return _PaddingState(
    containerElement: containerElement,
    container: containerInput,
    animationElement: animationElement,
    animationTarget: animationTarget,
    paddingElement: paddingElement,
    paddingDeclaration: paddingInput,
    renderPadding: renderPadding,
    contentElement: contentElement,
    contentInput: containerInput.child!,
    contentRender: contentRender,
    direction: direction,
    // A null Container.padding is a verified absent declaration here, not an
    // unknown measurement or a fallback for a failed owner walk.
    own: containerInput.padding?.resolve(direction) ?? EdgeInsets.zero,
    border: decoration.padding.resolve(direction),
    total: renderPadding.padding.resolve(direction),
  );
}

Element _parent(Element child) {
  Element? parent;
  child.visitAncestorElements((candidate) {
    parent = candidate;
    return false;
  });
  if (parent == null) throw StateError('DOCS_CAPTURE_PADDING_DETACHED');
  return parent!;
}

Element _only(Element parent) {
  final children = <Element>[];
  parent.visitChildren(children.add);
  if (children.length != 1) {
    throw StateError('DOCS_CAPTURE_PADDING_EDGE_CHANGED');
  }
  return children.single;
}

Element _declaredChild(Element parent, Widget? child) {
  final actual = _only(parent);
  if (!identical(actual.widget, child)) {
    throw StateError('DOCS_CAPTURE_PADDING_DECLARED_CHILD_CHANGED');
  }
  return actual;
}

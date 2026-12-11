import 'dart:ui' as ui show Color;

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show
        AnimatedOpacity,
        Container,
        DecoratedBox,
        Element,
        FadeTransition,
        IgnorePointer,
        Positioned,
        RenderObjectElement,
        SingleChildRenderObjectWidget,
        Stack,
        Widget;

import '../../../../tool/parity/src/model/property_snapshot.dart'
    show roundAlpha, roundPx;

/// Typed consumed objects only; semantic entry authorization stays outside.
abstract interface class NativeButtonConsumedSurface {
  coui.Button get button;
  RenderBox get geometry;
  Element get paintElement;
  RenderDecoratedBox get paint;
  Element get textElement;
  RenderParagraph get text;
  NativeButtonConsumedOpacityPath get opacityPath;
  NativeButtonConsumedFocusRing get focusRing;
  Element get interactionElement;
  RenderObject? get captureCoordinateRoot;
  void requireCurrent();
}

abstract interface class NativeButtonConsumedPaddingRoles {
  NativeButtonConsumedSurface get surface;
  TextDirection? get textDirection;
  EdgeInsets get ownPadding;
  EdgeInsets get borderInsets;
  EdgeInsets get renderedPadding;
  void requireCurrent();
}

Element nativeButtonProductionPaint(Element root, coui.Button button) {
  final content = nativeButtonProductionContent(root, button).content;
  final supplied = [button.child, button.leading, button.trailing];
  final candidates = <Element>[];
  void visit(Element e) {
    if (supplied.any((input) => identical(e.widget, input))) return;
    if (e.widget is DecoratedBox && e.renderObject is RenderDecoratedBox) {
      candidates.add(e);
    }
    e.visitChildren(visit);
  }

  visit(content);
  if (candidates.length != 1) {
    throw StateError(
      'DOCS_CAPTURE_SURFACE_UNPROVED: production paint ambiguity',
    );
  }
  return candidates.single;
}

({Element focus, Element interaction, Element content})
nativeButtonProductionContent(Element root, coui.Button button) {
  final supplied = [button.child, button.leading, button.trailing];
  final focusOwners = <Element>[];
  void visit(Element e) {
    if (supplied.any((input) => identical(e.widget, input))) return;
    if (e.widget is coui.FocusOutline) focusOwners.add(e);
    e.visitChildren(visit);
  }

  root.visitChildren(visit);
  if (focusOwners.length != 1) {
    throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: exterior focus ambiguity');
  }
  final focus = focusOwners.single;
  final focusInput = focus.widget as coui.FocusOutline;
  // Button.build declares this public forwarded child. FocusOutline's other
  // Stack children paint the exterior ring, even while transparent. They are
  // never candidates for the component's fill/padding owner.
  final interaction = nativeButtonIdentityDescendant(focus, focusInput.child);
  final interactionInput = interaction.widget;
  if (interactionInput is! coui.Clickable || interactionInput.focusOutline) {
    throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: production interaction');
  }
  final content = nativeButtonIdentityDescendant(
    interaction,
    interactionInput.child,
  );
  return (focus: focus, interaction: interaction, content: content);
}

Element nativeButtonIdentityDescendant(Element root, Widget original) {
  final matches = <Element>[];
  void visit(Element e) {
    if (identical(e.widget, original)) matches.add(e);
    e.visitChildren(visit);
  }

  root.visitChildren(visit);
  if (matches.length != 1) {
    throw StateError('DOCS_CAPTURE_SURFACE_AMBIGUOUS_DECLARED_CHILD');
  }
  return matches.single;
}

/// Retained component-to-production-paint ownership, never a source
/// authenticator. Only a closed settled path can supply its nominal opacity;
/// unknown effect paths remain unproved.
/// No stage/host ancestor or caller-owned child below paint enters this path.
final class NativeButtonConsumedOpacityPath {
  NativeButtonConsumedOpacityPath._(
    this._component,
    this._button,
    this._geometry,
    this._paintElement,
    this._paint,
  );

  factory NativeButtonConsumedOpacityPath.bind({
    required Element component,
    required coui.Button button,
    required RenderBox geometry,
    required Element paintElement,
    required RenderDecoratedBox paint,
  }) {
    final result = NativeButtonConsumedOpacityPath._(
      component,
      button,
      geometry,
      paintElement,
      paint,
    );
    result._nodes = List.unmodifiable(result._read());
    result.requireCurrent();
    return result;
  }

  final Element _component;
  final coui.Button _button;
  final RenderBox _geometry;
  final Element _paintElement;
  final RenderDecoratedBox _paint;
  late final List<_ButtonOpacityPathNode> _nodes;

  /// Structural classification of the retained path, not an observed field.
  /// In particular, a recognized empty group never defaults opacity to1 here.
  String? get unsupportedReason {
    for (final node in _nodes) {
      if (node.element == null) return 'UNOWNED_RENDER_OBJECT';
      if (!node.recognized) return 'UNKNOWN_COMPOSITING_PATH';
      if (node.needsPaint || node.needsLayerUpdate) {
        return 'UNSETTLED_COMPOSITING_PATH';
      }
    }
    return null;
  }

  /// Reads the existing root-own nominal coefficient, not quantized paint
  /// alpha. No raw-list/default fallback can establish a neutral identity.
  double readNominalOpacity() {
    requireCurrent();
    final reason = unsupportedReason;
    if (reason != null) {
      throw FormatException('Unproved owned opacity path: $reason');
    }
    // _read closed this nonempty actual paint-to-component path before bind.
    // Currentness rechecks every owned edge, layer, animation and dirty bit.
    if (_nodes.isEmpty ||
        !identical(_nodes.first.object, _paint) ||
        !identical(_nodes.last.object, _geometry)) {
      throw StateError('DOCS_OPACITY_PATH_INCOMPLETE');
    }
    var nominal = 1.0;
    for (final node in _nodes) {
      if (node.object.runtimeType != RenderOpacity &&
          node.object.runtimeType != RenderAnimatedOpacity) {
        continue; // The closed contract recognized an actual neutral node.
      }
      final value = node.nominal;
      if (value == null ||
          !value.isFinite ||
          value < 0 ||
          value > 1 ||
          node.layer?.runtimeType != OpacityLayer ||
          node.layerAlpha != ui.Color.getAlphaFromOpacity(value)) {
        throw const FormatException(
          'The actual opacity coefficient lacks a matching committed layer.',
        );
      }
      nominal *= value;
    }
    // With no opacity groups, identity1 follows ONLY from the complete retained
    // neutral path above. Unsupported/missing/dirty paths returned no value.
    return roundAlpha(nominal);
  }

  void _requireOwners() {
    if (!_component.mounted ||
        !identical(_component.widget, _button) ||
        !identical(_component.findRenderObject(), _geometry) ||
        !_paintElement.mounted ||
        !identical(_paintElement.renderObject, _paint) ||
        !identical(
          nativeButtonProductionPaint(_component, _button),
          _paintElement,
        ) ||
        !_geometry.attached ||
        !_paint.attached) {
      throw StateError('DOCS_OPACITY_PATH_OWNER_CHANGED');
    }
  }

  List<_ButtonOpacityPathNode> _read() {
    _requireOwners();
    final owners = Map<RenderObject, Element>.identity();
    void visit(Element element) {
      if (element is RenderObjectElement) {
        final object = element.renderObject;
        if (owners.containsKey(object)) {
          throw StateError('DOCS_OPACITY_PATH_AMBIGUOUS_RENDER_OWNER');
        }
        owners[object] = element;
      }
      element.visitChildren(visit);
    }

    visit(_component);
    // Complete public owner traversal before collecting retained render facts.
    // The existing source controller owns the final revocation barrier.
    _requireOwners();
    final nodes = <_ButtonOpacityPathNode>[];
    final seen = Set<RenderObject>.identity();
    RenderObject? object = _paint;
    while (object != null) {
      if (!seen.add(object)) {
        throw StateError('DOCS_OPACITY_PATH_RENDER_CYCLE');
      }
      final element = owners[object];
      final layer = object.debugLayer;
      // Retain current render animation, never AnimatedOpacity's widget target.
      final animation = object is RenderAnimatedOpacity ? object.opacity : null;
      final nominal = object is RenderOpacity
          ? object.opacity
          : animation?.value;
      nodes.add(
        _ButtonOpacityPathNode(
          object,
          identical(object, _geometry) ? null : object.parent,
          element,
          element?.widget,
          layer,
          layer is OpacityLayer ? layer.alpha : null,
          animation,
          nominal,
          needsPaint: object.debugNeedsPaint,
          needsLayerUpdate: object.debugNeedsCompositedLayerUpdate,
          recognized: _recognized(object, layer),
        ),
      );
      if (identical(object, _geometry)) return nodes;
      object = object.parent;
    }
    throw StateError('DOCS_OPACITY_PATH_DID_NOT_REACH_COMPONENT');
  }

  bool _recognized(RenderObject object, Layer? layer) {
    // Exact SDK classes only: a subclass may override paint/compositing.
    // This list does not prove a scalar, layer alpha or absence channel.
    if (identical(object, _paint)) {
      return object.runtimeType == RenderDecoratedBox && layer == null;
    }
    if (object.runtimeType == RenderOpacity ||
        object.runtimeType == RenderAnimatedOpacity) {
      // No retained layer (including unsupported zero-layer states) is not a
      // measured identity or proof of an absent compositing operation.
      return layer?.runtimeType == OpacityLayer;
    }
    if (layer != null &&
        !(object.runtimeType == RenderTransform &&
            layer.runtimeType == TransformLayer) &&
        !(object.runtimeType == RenderStack &&
            layer.runtimeType == ClipRectLayer)) {
      return false;
    }
    return const <Type>{
      RenderConstrainedBox,
      RenderPadding,
      RenderPositionedBox,
      RenderLimitedBox,
      RenderSemanticsAnnotations,
      RenderSemanticsGestureHandler,
      RenderPointerListener,
      RenderMouseRegion,
      RenderIgnorePointer,
      RenderAbsorbPointer,
      RenderExcludeSemantics,
      RenderMergeSemantics,
      RenderStack,
      RenderTransform,
      RenderFractionalTranslation,
    }.contains(object.runtimeType);
  }

  void requireCurrent() {
    final current = _read();
    if (current.length != _nodes.length ||
        current.indexed.any((entry) => !entry.$2.same(_nodes[entry.$1]))) {
      throw StateError('DOCS_OPACITY_PATH_CHANGED');
    }
  }
}

final class _ButtonOpacityPathNode {
  const _ButtonOpacityPathNode(
    this.object,
    this.parent,
    this.element,
    this.widget,
    this.layer,
    this.layerAlpha,
    this.animation,
    this.nominal, {
    required this.needsPaint,
    required this.needsLayerUpdate,
    required this.recognized,
  });

  final RenderObject object;
  final RenderObject? parent;
  final Element? element;
  final Widget? widget;
  final Layer? layer;
  final int? layerAlpha;
  final Object? animation;
  final double? nominal;
  final bool needsPaint;
  final bool needsLayerUpdate;
  final bool recognized;

  bool same(_ButtonOpacityPathNode other) =>
      identical(object, other.object) &&
      identical(parent, other.parent) &&
      identical(element, other.element) &&
      identical(widget, other.widget) &&
      identical(layer, other.layer) &&
      layerAlpha == other.layerAlpha &&
      identical(animation, other.animation) &&
      nominal == other.nominal &&
      needsPaint == other.needsPaint &&
      needsLayerUpdate == other.needsLayerUpdate &&
      recognized == other.recognized;
}

/// The exterior ring returned by this original Button's public FocusOutline.
/// This observes the existing outline fields, not visibility or paint extent.
final class NativeButtonConsumedFocusRing {
  NativeButtonConsumedFocusRing._(
    this._component,
    this._button,
    this._geometry,
  );

  factory NativeButtonConsumedFocusRing.bind({
    required Element component,
    required coui.Button button,
    required RenderBox geometry,
  }) {
    final result = NativeButtonConsumedFocusRing._(component, button, geometry);
    result._held = result._read();
    result.requireCurrent();
    return result;
  }

  final Element _component;
  final coui.Button _button;
  final RenderBox _geometry;
  late final _FocusRingSnapshot _held;

  String? get unsupportedReason => _held.reason;

  Map<String, Object?> get raw {
    requireCurrent();
    return Map.unmodifiable(_held.raw);
  }

  ({double widthPx, double offsetPx}) readFor(
    NativeButtonConsumedSurface surface,
  ) {
    if (!identical(surface.focusRing, this) ||
        !identical(surface.button, _button) ||
        !identical(surface.geometry, _geometry)) {
      throw StateError('DOCS_FOCUS_RING_FOREIGN_SURFACE');
    }
    requireCurrent();
    final value = _held.value;
    if (value == null) {
      throw FormatException('Unproved exterior focus ring: ${_held.reason}');
    }
    requireCurrent();
    return value;
  }

  void requireCurrent() {
    if (!_held.same(_read())) {
      throw StateError('DOCS_FOCUS_RING_CHANGED');
    }
  }

  Element _focusOwner() {
    if (!_component.mounted ||
        !identical(_component.widget, _button) ||
        !identical(_component.findRenderObject(), _geometry) ||
        !_geometry.attached) {
      throw StateError('DOCS_FOCUS_RING_OWNER_CHANGED');
    }
    return nativeButtonProductionContent(_component, _button).focus;
  }

  _FocusRingSnapshot _read() {
    final focus = _focusOwner();
    final input = focus.widget as coui.FocusOutline;
    final identities = <Object?>[focus, input];
    final facts = <Object?>[];
    final boxes = <RenderBox>[];
    void record(RenderObject object) {
      final endpoint = identical(object, _geometry);
      // The enclosing parent's placement belongs to the context envelope.
      // Own ring edges and transforms end at this exact component object.
      identities.addAll([
        object,
        if (endpoint) null else object.parent,
        object.debugLayer,
      ]);
      facts.addAll([
        object.attached,
        object.debugNeedsLayout,
        object.debugNeedsPaint,
        object.debugNeedsCompositedLayerUpdate,
      ]);
      if (object is RenderBox) {
        boxes.add(object);
        // Size relations are proved again below; absolute button size is
        // not either outline field and belongs to the sample raw-value cache.
        facts.add(object.hasSize);
        if (object.attached && object.hasSize && !object.debugNeedsLayout) {
          facts.addAll(object.getTransformTo(_geometry).storage);
        }
      }
      final data = endpoint ? null : object.parentData;
      identities.add(data);
      if (data is StackParentData) {
        facts.addAll([
          data.top,
          data.right,
          data.bottom,
          data.left,
          data.width,
          data.height,
          data.offset,
        ]);
      }
      if (object is RenderAnimatedOpacity) {
        identities.add(object.opacity);
        facts.add(object.opacity.value);
      }
      if (object is RenderDecoratedBox) {
        identities.add(object.decoration);
        facts.add(object.position);
      }
      if (object is RenderStack) {
        facts.addAll([
          object.clipBehavior,
          object.fit,
          object.alignment,
          object.textDirection,
        ]);
      }
      if (object is RenderIgnorePointer) facts.add(object.ignoring);
      if (object.debugLayer case final OpacityLayer layer) {
        facts.add(layer.alpha);
      }
    }

    void visit(Element element) {
      if (identical(element.widget, input.child)) return;
      identities.addAll([element, element.widget]);
      if (element is RenderObjectElement) record(element.renderObject);
      element.visitChildren(visit);
    }

    record(_geometry);
    visit(focus);
    ({double widthPx, double offsetPx})? value;
    String? reason;
    var raw = <String, Object?>{};
    try {
      Never unsupported(String why) => throw FormatException(why);
      Element only(Element parent) {
        final children = <Element>[];
        parent.visitChildren(children.add);
        if (children.length != 1) unsupported('Ambiguous returned ring edge.');
        return children.single;
      }

      Element declared(Element parent, Widget original) {
        final found = <Element>[];
        void find(Element element) {
          if (identical(element.widget, original)) found.add(element);
          element.visitChildren(find);
        }

        parent.visitChildren(find);
        if (found.length != 1) unsupported('Ambiguous declared ring child.');
        return found.single;
      }

      void translation(RenderBox box, RenderObject root, double x, double y) {
        final matrix = box.getTransformTo(root).storage;
        const unit = <double>[
          1,
          0,
          0,
          0,
          0,
          1,
          0,
          0,
          0,
          0,
          1,
          0,
          0,
          0,
          0,
          1,
        ];
        for (var i = 0; i < unit.length; i++) {
          final expected = i == 12 ? x : (i == 13 ? y : unit[i]);
          if (matrix[i] != expected) unsupported('Nonmatching ring transform.');
        }
      }

      if (input.runtimeType != coui.FocusOutline ||
          input.shape != coui.CoreFocusOutlineShape.rectangle) {
        unsupported('Unsupported public focus owner or shape.');
      }
      final stacksElement = only(focus);
      final stacks = stacksElement.widget;
      if (stacks is! coui.Stacks ||
          stacks.runtimeType != coui.Stacks ||
          stacks.fit != coui.CoreStackFit.passthrough ||
          stacks.clipBehavior != coui.CoreClipBehavior.none ||
          (stacks.children.length != 2 && stacks.children.length != 3) ||
          !identical(
            stacks.children[stacks.children.length - 2],
            input.child,
          )) {
        unsupported('Unclosed exterior stack declaration.');
      }
      identities.addAll(stacks.children);
      final stackElement = only(stacksElement);
      final stackInput = stackElement.widget;
      final stackObject = stackElement.findRenderObject();
      if (stackInput is! Stack ||
          stackInput.runtimeType != Stack ||
          stackObject is! RenderStack ||
          stackObject.runtimeType != RenderStack ||
          stackInput.fit != StackFit.passthrough ||
          stackInput.clipBehavior != Clip.none ||
          stackObject.clipBehavior != Clip.none ||
          stackObject.fit != StackFit.passthrough ||
          stackInput.children.length != stacks.children.length ||
          stackInput.children.indexed.any(
            (e) => !identical(e.$2, stacks.children[e.$1]),
          )) {
        unsupported('Unclosed exterior stack render owner.');
      }
      final childElement = declared(stacksElement, input.child);
      final childObject = childElement.findRenderObject();
      if (childObject is! RenderBox ||
          !identical(childObject.parent, stackObject)) {
        unsupported('Original focus child is not this stack child.');
      }
      record(childObject);
      if (stacks.children.length == 3) {
        final band = stacks.children.first;
        if (band.runtimeType != coui.Position) {
          unsupported('Unknown offset band.');
        }
        final bandElement = declared(stacksElement, band);
        final decorations = <DecoratedBox>[];
        void bandBoxes(Element element) {
          if (element.widget case final DecoratedBox box) decorations.add(box);
          element.visitChildren(bandBoxes);
        }

        bandBoxes(bandElement);
        if (decorations.length != 1 ||
            decorations.single.decoration is! ShapeDecoration) {
          unsupported('Offset band is not the separate shape stroke.');
        }
      }
      final position = stacks.children.last;
      if (position is! coui.Position ||
          position.runtimeType != coui.Position ||
          position.child == null ||
          position.width != null ||
          position.height != null) {
        unsupported('Missing exact outer ring position.');
      }
      final positionElement = declared(stacksElement, position);
      final positionedElement = only(positionElement);
      final positioned = positionedElement.widget;
      if (positioned is! Positioned ||
          positioned.runtimeType != Positioned ||
          !identical(positioned.child, position.child) ||
          positioned.top != position.top ||
          positioned.right != position.right ||
          positioned.bottom != position.bottom ||
          positioned.left != position.left ||
          positioned.width != null ||
          positioned.height != null) {
        unsupported('Position did not forward the actual ring coordinates.');
      }
      final outer = declared(positionedElement, position.child!);
      final wrapper = outer.widget;
      // Follow the original Position.child return through its public single
      // child. No private wrapper name grants paint or opacity authority.
      if (wrapper is! SingleChildRenderObjectWidget ||
          wrapper.child is! IgnorePointer) {
        unsupported('Unknown original ring wrapper.');
      }
      final ignoreElement = declared(outer, wrapper.child!);
      final ignore = ignoreElement.widget as IgnorePointer;
      if (ignore.runtimeType != IgnorePointer ||
          !ignore.ignoring ||
          ignore.child is! AnimatedOpacity) {
        unsupported('Unknown ring pointer/opacity declaration.');
      }
      final opacityElement = declared(ignoreElement, ignore.child!);
      final opacityInput = opacityElement.widget as AnimatedOpacity;
      final opacity = opacityElement.findRenderObject();
      if (opacityInput.runtimeType != AnimatedOpacity ||
          opacityInput.child is! Container ||
          opacity is! RenderAnimatedOpacity ||
          opacity.runtimeType != RenderAnimatedOpacity) {
        unsupported('Missing actual dedicated ring opacity.');
      }
      final opacityOwners = <RenderObjectElement>[];
      void opacityOwnersOf(Element element) {
        if (element is RenderObjectElement &&
            identical(element.renderObject, opacity)) {
          opacityOwners.add(element);
        }
        element.visitChildren(opacityOwnersOf);
      }

      opacityOwnersOf(opacityElement);
      if (opacityOwners.length != 1 ||
          opacityOwners.single.widget is! FadeTransition) {
        unsupported('Missing actual FadeTransition declaration.');
      }
      final fade = opacityOwners.single.widget as FadeTransition;
      if (fade.runtimeType != FadeTransition ||
          !identical(fade.opacity, opacity.opacity) ||
          !identical(fade.child, opacityInput.child)) {
        unsupported('Dedicated animation is not its original declared value.');
      }
      final containerElement = declared(opacityElement, opacityInput.child!);
      final container = containerElement.widget as Container;
      if (container.runtimeType != Container ||
          container.child != null ||
          container.foregroundDecoration != null ||
          container.decoration is! BoxDecoration) {
        unsupported('Unknown outer ring box declaration.');
      }
      final paints = <RenderObjectElement>[];
      void paintOwners(Element element) {
        final widget = element.widget;
        if (widget is DecoratedBox &&
            identical(widget.decoration, container.decoration) &&
            element is RenderObjectElement) {
          paints.add(element);
        }
        element.visitChildren(paintOwners);
      }

      paintOwners(containerElement);
      if (paints.length != 1 ||
          paints.single.renderObject is! RenderDecoratedBox) {
        unsupported('Ambiguous outer ring border owner.');
      }
      final paint = paints.single.renderObject as RenderDecoratedBox;
      final decoration = paint.decoration;
      final outerObject = outer.findRenderObject();
      final ignoreObject = ignoreElement.findRenderObject();
      // The SDK setter can retain an equal BoxDecoration instance. Compare
      // its exact data here; the actual owner and held decoration stay pinned.
      if (decoration.runtimeType != BoxDecoration ||
          container.decoration!.runtimeType != BoxDecoration ||
          decoration != container.decoration) {
        unsupported('Actual ring decoration differs from its declared value.');
      }
      if (paint.runtimeType != RenderDecoratedBox ||
          decoration is! BoxDecoration ||
          decoration.shape != BoxShape.rectangle ||
          outerObject is! RenderProxyBox ||
          ignoreObject is! RenderIgnorePointer ||
          ignoreObject.runtimeType != RenderIgnorePointer ||
          !ignoreObject.ignoring ||
          paint.position != DecorationPosition.background ||
          paint.debugLayer != null ||
          outerObject.debugLayer != null ||
          ignoreObject.debugLayer != null ||
          stackObject.debugLayer != null ||
          !identical(outerObject.parent, stackObject) ||
          !identical(outerObject.child, ignoreObject) ||
          !identical(ignoreObject.child, opacity) ||
          !identical(opacity.child, paint)) {
        unsupported('Unclosed exact outer ring render edges.');
      }
      final border = decoration.border;
      final data = outerObject.parentData;
      final top = position.top;
      if (border is! Border ||
          border.runtimeType != Border ||
          !border.isUniform ||
          data is! StackParentData ||
          top == null ||
          !top.isFinite ||
          position.right != top ||
          position.bottom != top ||
          position.left != top ||
          data.top != top ||
          data.right != top ||
          data.bottom != top ||
          data.left != top ||
          data.width != null ||
          data.height != null) {
        unsupported('Asymmetric or unpositioned outer ring.');
      }
      final side = border.top;
      final width = side.width;
      final alpha = side.color.a;
      final nominal = opacity.opacity.value;
      final extent = -top;
      if (!width.isFinite ||
          width < 0 ||
          !alpha.isFinite ||
          alpha < 0 ||
          alpha > 1 ||
          !nominal.isFinite ||
          nominal < 0 ||
          nominal > 1 ||
          side.strokeAlign != BorderSide.strokeAlignInside ||
          (side.style == BorderStyle.solid && width == 0) ||
          (side.style == BorderStyle.none && width != 0)) {
        unsupported('Unsupported stroke alignment, alpha or hairline.');
      }
      if (boxes.any(
        (box) => !box.attached || !box.hasSize || box.debugNeedsLayout,
      )) {
        unsupported('Pending actual exterior ring layout.');
      }
      // Use the SDK's actual (stack.width - right) - left order, including
      // its clamp. Algebraic width + 2 * extent can differ by a final bit.
      final ringConstraints = data.positionedChildConstraints(stackObject.size);
      if (!ringConstraints.isTight ||
          !ringConstraints.biggest.isFinite ||
          childObject.size != stackObject.size ||
          stackObject.size != _geometry.size ||
          outerObject.constraints != ringConstraints ||
          outerObject.size != ringConstraints.biggest ||
          paint.size != outerObject.size ||
          data.offset != Offset(top, top)) {
        unsupported('Nonmatching actual child/ring extents.');
      }
      translation(stackObject, _geometry, 0, 0);
      translation(childObject, stackObject, 0, 0);
      translation(outerObject, stackObject, top, top);
      translation(paint, stackObject, top, top);
      final layer = opacity.debugLayer;
      final committedAlpha = ui.Color.getAlphaFromOpacity(nominal);
      if ((layer != null &&
              (layer.runtimeType != OpacityLayer ||
                  (layer as OpacityLayer).alpha != committedAlpha)) ||
          opacity.debugNeedsCompositedLayerUpdate) {
        unsupported('Unsettled dedicated opacity layer.');
      }
      // Exact SDK RenderAnimatedOpacity skips child.paint at alpha0.
      // A hidden child can remain unpainted with its actual layout current.
      // Keep every dirty flag in the held snapshot. The byte alpha explains
      // this paint skip ONLY; it never selects the measured width's zero case.
      if (committedAlpha != 0 && boxes.any((box) => box.debugNeedsPaint)) {
        unsupported('Pending actual exterior ring paint.');
      }
      final measuredWidth =
          side.style == BorderStyle.none || alpha == 0 || nominal == 0
          ? 0.0
          : roundPx(width);
      final measuredOffset = roundPx(extent - width);
      value = (widthPx: measuredWidth, offsetPx: measuredOffset);
      raw = {
        'borderWidth': width,
        'borderStyle': side.style.name,
        'borderColorRawAlpha': alpha,
        'strokeAlign': side.strokeAlign,
        'outwardExtent': extent,
        'currentOpacity': nominal,
        'committedLayerAlpha': layer is OpacityLayer ? layer.alpha : null,
        'paintSkippedByExactSDK': committedAlpha == 0,
        'outlineWidthPx': measuredWidth,
        'outlineOffsetPx': measuredOffset,
      };
    } on FormatException catch (error) {
      reason = error.message;
      raw = {'unsupportedReason': reason};
    }
    if (!identical(_focusOwner(), focus)) {
      throw StateError('DOCS_FOCUS_RING_OWNER_CHANGED');
    }
    return _FocusRingSnapshot(identities, facts, value, reason, raw);
  }
}

final class _FocusRingSnapshot {
  _FocusRingSnapshot(
    this.identities,
    this.facts,
    this.value,
    this.reason,
    this.raw,
  );
  final List<Object?> identities;
  final List<Object?> facts;
  final ({double widthPx, double offsetPx})? value;
  final String? reason;
  final Map<String, Object?> raw;

  bool same(_FocusRingSnapshot other) =>
      identities.length == other.identities.length &&
      identities.indexed.every(
        (e) => identical(e.$2, other.identities[e.$1]),
      ) &&
      facts.length == other.facts.length &&
      facts.indexed.every((e) => e.$2 == other.facts[e.$1]) &&
      value == other.value &&
      reason == other.reason;
}

import 'dart:ui' as ui show Color;

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show DecoratedBox, Element, RenderObjectElement, Widget;

import '../../../../tool/parity/src/model/property_snapshot.dart'
    show roundAlpha;

/// Typed consumed objects only; semantic entry authorization stays outside.
abstract interface class NativeButtonConsumedSurface {
  coui.Button get button;
  RenderBox get geometry;
  Element get paintElement;
  RenderDecoratedBox get paint;
  Element get textElement;
  RenderParagraph get text;
  NativeButtonConsumedOpacityPath get opacityPath;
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
    // requireCurrent rechecked every owned edge, layer, animation and dirty bit.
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

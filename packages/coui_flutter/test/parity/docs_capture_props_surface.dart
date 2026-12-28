import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show
        AnimatedContainer,
        Builder,
        Column,
        ConstrainedBox,
        Container,
        CustomPaint,
        DecoratedBox,
        Directionality,
        Element,
        Flexible,
        KeyedSubtree,
        MouseRegion,
        Opacity,
        Padding,
        RenderObjectElement,
        Row,
        Semantics,
        SizedBox,
        Widget;

import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import 'box_padding_preview_receipts.dart';
import 'docs_capture_surface.dart';

/// Mounted public roles of one closed non-Button props recipe.
final class NativeDocsPropsSurface {
  NativeDocsPropsSurface._(this.contract, this.receipt, this._initial);

  factory NativeDocsPropsSurface.bind({
    required DocsCaptureSurface contract,
    required ValidatedPreviewReceipt receipt,
  }) {
    contract.requireSupportedPlayground();
    receipt.requireCurrent();
    final authority = receipt.sceneValueAuthority;
    if (authority.component != contract.sourceComponent ||
        authority.reference != contract.scene.reference ||
        authority.tag != contract.scene.tag ||
        authority.sceneValueSha256 != contract.sceneValueSha256) {
      throw StateError('DOCS_PROPS_RECEIPT_SCENE_MISMATCH');
    }
    return NativeDocsPropsSurface._(
      contract,
      receipt,
      _read(contract, receipt),
    );
  }

  final DocsCaptureSurface contract;
  final ValidatedPreviewReceipt receipt;
  final _Roles _initial;
  Element get componentElement => _initial.component;
  RenderBox get geometry => _initial.geometry;
  Element? get textElement => _initial.textElement;
  RenderParagraph? get text => _initial.text;
  String? get label => _initial.label;
  RenderDecoratedBox? get paint => _initial.paint;
  Element? get paintElement => _initial.paintElement;
  EdgeInsets? get ownPadding => _initial.padding;
  TextDirection? get textDirection => _initial.direction;
  bool get externalShadow => _initial.externalShadow;
  bool get externalBorder => _initial.externalBorder;
  bool get compositeBackground => _initial.compositeBackground;
  List<Map<String, Object?>> get materialDeclarations =>
      List.unmodifiable(_initial.materialDeclarations);
  bool get layoutBoundsProveWholePaintExtent => false;

  void requireCurrent() {
    contract.requireSupportedPlayground();
    receipt.requireCurrent();
    final current = _read(contract, receipt);
    if (current.held.length != _initial.held.length ||
        current.held.indexed.any(
          (e) => !identical(e.$2, _initial.held[e.$1]),
        ) ||
        current.label != label ||
        current.padding != ownPadding ||
        current.direction != textDirection ||
        current.externalShadow != externalShadow ||
        current.externalBorder != externalBorder ||
        current.compositeBackground != compositeBackground) {
      throw StateError('DOCS_PROPS_SURFACE_STALE');
    }
  }
}

final class _Roles {
  _Roles(this.component);
  final Element component;
  final held = <Object?>[];
  late RenderBox geometry;
  Element? textElement;
  RenderParagraph? text;
  String? label;
  Element? paintElement;
  RenderDecoratedBox? paint;
  EdgeInsets? padding;
  TextDirection? direction;
  bool externalShadow = false;
  bool externalBorder = false;
  bool compositeBackground = false;
  final materialDeclarations = <Map<String, Object?>>[];
  Element hold(Element e) {
    if (!e.mounted) {
      throw StateError('DOCS_PROPS_DETACHED');
    }
    held.addAll([e, e.widget, if (e is RenderObjectElement) e.renderObject]);
    return e;
  }

  Element only(Element e) {
    hold(e);
    final children = <Element>[];
    e.visitChildren(children.add);
    if (children.length != 1) {
      throw StateError('DOCS_PROPS_EDGE_CHANGED');
    }
    return hold(children.single);
  }

  Element declared(Element root, Widget? child) {
    if (child == null) {
      throw StateError('DOCS_PROPS_MISSING_DECLARED_CHILD');
    }
    final matches = <Element>[];
    void visit(Element e) {
      if (identical(e.widget, child)) {
        matches.add(e);
        return;
      }
      e.visitChildren(visit);
    }

    root.visitChildren(visit);
    if (matches.length != 1) {
      throw StateError('DOCS_PROPS_AMBIGUOUS_DECLARED_CHILD');
    }
    final path = <Element>[];
    var reached = false;
    matches.single.visitAncestorElements((e) {
      if (identical(e, root)) {
        reached = true;
        return false;
      }
      path.add(e);
      return true;
    });
    if (!reached) {
      throw StateError('DOCS_PROPS_FOREIGN_CHILD');
    }
    hold(root);
    path.reversed.forEach(hold);
    return hold(matches.single);
  }

  Element unwrap(Element initial) {
    var e = initial;
    while (true) {
      final input = e.widget;
      if (input is coui.InjectedCast) {
        externalShadow = true;
        e = declared(e, input.child);
      } else if (input is coui.SurfaceBlur) {
        compositeBackground = true;
        materialDeclarations.add(
          Map.unmodifiable({
            'publicWrapper': 'SurfaceBlur',
            'surfaceBlur': input.surfaceBlur,
            'surfaceSaturation': input.surfaceSaturation,
            'surfaceBackdropBrightness': input.surfaceBackdropBrightness,
            'fadeProgress': input.fadeProgress,
            'hasSheenDeclaration': input.surfaceSheen != null,
            'hasRefractionDeclaration': input.refraction != null,
          }),
        );
        e = declared(e, input.child);
      } else if (input is coui.InsetShadow) {
        externalShadow = true;
        e = declared(e, input.child);
      } else if (input is Semantics) {
        e = declared(e, input.child);
      } else if (input is MouseRegion) {
        e = declared(e, input.child);
      } else if (input is Opacity) {
        e = declared(e, input.child);
      } else if (input is CustomPaint) {
        externalBorder = true;
        e = declared(e, input.child);
      } else {
        return e;
      }
    }
  }

  void textRole(Element initial, String? expected) {
    var e = initial;
    while (e.widget is coui.WrappedText) {
      e = declared(e, (e.widget as coui.WrappedText).child);
    }
    final input = e.widget;
    if (input is! coui.Text || input.data == null) {
      throw StateError('DOCS_PROPS_REQUIRED_TEXT_DECLARATION_CHANGED');
    }
    if (expected != null && input.data != expected) {
      throw StateError('DOCS_PROPS_TEXT_SLOT_CHANGED');
    }
    final render = e.findRenderObject();
    if (render is! RenderParagraph || !render.attached) {
      throw StateError('DOCS_PROPS_TEXT_RENDER_CHANGED');
    }
    hold(e);
    textElement = e;
    text = render;
    label = input.data;
    held.addAll([render, render.text]);
  }

  Container currentContainer(Element animated) {
    final target = animated.widget;
    if (target is! AnimatedContainer) {
      throw StateError('DOCS_PROPS_ANIMATION_RETURN_CHANGED');
    }
    final current = only(animated);
    final input = current.widget;
    if (input is! Container || !identical(input.child, target.child)) {
      throw StateError('DOCS_PROPS_CURRENT_CONTAINER_CHANGED');
    }
    hold(current);
    return input;
  }

  Element containerElement(Element e) {
    if (e.widget is AnimatedContainer) {
      currentContainer(e);
      return only(e);
    }
    if (e.widget is! Container) {
      throw StateError('DOCS_PROPS_CONTAINER_CHANGED');
    }
    return hold(e);
  }

  void containerPaint(Element e) {
    final current = containerElement(e);
    final input = current.widget as Container;
    if (input.decoration is! BoxDecoration ||
        input.foregroundDecoration != null ||
        input.color != null ||
        input.margin != null ||
        input.transform != null) {
      throw StateError('DOCS_PROPS_CONTAINER_DECLARATION_CHANGED');
    }
    final candidates = <Element>[];
    void visit(Element node) {
      if (identical(node.widget, input.child)) return;
      hold(node);
      if (node.widget is DecoratedBox) candidates.add(node);
      node.visitChildren(visit);
    }

    current.visitChildren(visit);
    if (candidates.length != 1) {
      throw StateError('DOCS_PROPS_OWN_PAINT_AMBIGUOUS');
    }
    final owner = candidates.single;
    final declaration = owner.widget as DecoratedBox;
    final render = owner.renderObject;
    if (!identical(declaration.decoration, input.decoration) ||
        declaration.position != DecorationPosition.background ||
        render is! RenderDecoratedBox ||
        !render.attached ||
        render.decoration != declaration.decoration) {
      throw StateError('DOCS_PROPS_PAINT_RENDER_CHANGED');
    }
    paintElement = owner;
    paint = render;
    held.addAll([render, render.decoration]);
  }

  void containerPadding(Element e) {
    final current = containerElement(e);
    final input = current.widget as Container;
    final declared = input.padding;
    final border = input.decoration?.padding ?? EdgeInsets.zero;
    final candidates = <Element>[];
    void visit(Element node) {
      if (identical(node.widget, input.child)) return;
      hold(node);
      if (node.widget is Padding) candidates.add(node);
      node.visitChildren(visit);
    }

    current.visitChildren(visit);
    direction = current
        .getInheritedWidgetOfExactType<Directionality>()
        ?.textDirection;
    if (candidates.isEmpty) {
      if (declared != null || border.resolve(direction) != EdgeInsets.zero) {
        throw StateError('DOCS_PROPS_MISSING_OWN_PADDING');
      }
      padding = EdgeInsets.zero;
      return;
    }
    if (candidates.length != 1) {
      throw StateError('DOCS_PROPS_OWN_PADDING_AMBIGUOUS');
    }
    final owner = candidates.single;
    final declaration = owner.widget as Padding;
    final render = owner.renderObject;
    final total = declared?.add(border) ?? border;
    if (render is! RenderPadding ||
        !render.attached ||
        render.padding != declaration.padding ||
        render.textDirection != direction ||
        render.padding.resolve(direction) != total.resolve(direction) ||
        !identical(declaration.child, input.child)) {
      throw StateError('DOCS_PROPS_PADDING_RENDER_CHANGED');
    }
    held.addAll([render, declaration.child]);
    padding = declared?.resolve(direction) ?? EdgeInsets.zero;
  }
}

_Roles _read(DocsCaptureSurface contract, ValidatedPreviewReceipt receipt) {
  final path = nativeDocsSelectedPath(receipt);
  if (contract.recipe == DocsSurfaceRecipe.textBlock &&
      path.last.widget is Builder) {
    // Normal preset factory: read its already-mounted return, never call it.
    final children = <Element>[];
    path.last.visitChildren(children.add);
    if (children.length != 1) {
      throw StateError('DOCS_PROPS_TEXTBLOCK_FACTORY_CHANGED');
    }
    path.add(children.single);
  }
  final r = _Roles(path.last);
  path.forEach(r.hold);
  final input = r.component.widget;
  var geometry = r.component;
  switch (contract.recipe) {
    case DocsSurfaceRecipe.badge:
      if (input is! coui.Badge) {
        throw StateError('DOCS_PROPS_SELECTED_TYPE_CHANGED');
      }
      var box = r.only(r.component);
      if (input.onPressed != null) {
        final touch = box.widget;
        if (touch is! coui.TouchTarget) {
          throw StateError('DOCS_PROPS_BADGE_TOUCH_CHANGED');
        }
        box = r.declared(box, touch.child);
        final clickable = box.widget;
        if (clickable is! coui.Clickable || clickable.focusOutline) {
          throw StateError('DOCS_PROPS_BADGE_CLICK_CHANGED');
        }
        box = r.declared(box, clickable.child);
        final focus = box.widget;
        if (focus is! coui.FocusOutline) {
          throw StateError('DOCS_PROPS_BADGE_FOCUS_CHANGED');
        }
        box = r.declared(box, focus.child);
      }
      if (box.widget is! coui.InjectedCast) {
        throw StateError('DOCS_PROPS_BADGE_CAST_CHANGED');
      }
      box = r.unwrap(box);
      r
        ..containerPaint(box)
        ..containerPadding(box);
      if (input.form != coui.CoreBadgeForm.dot && input.child != null) {
        r.textRole(r.declared(r.component, input.child), null);
      }
    case DocsSurfaceRecipe.validationBadge:
      if (input is! coui.ValidationBadge) {
        throw StateError('DOCS_PROPS_SELECTED_TYPE_CHANGED');
      }
      final box = r.unwrap(r.only(r.component));
      r
        ..containerPaint(box)
        ..containerPadding(box);
      final container = box.widget as Container;
      final row = r.declared(box, container.child);
      final rowInput = row.widget;
      if (rowInput is! Row ||
          rowInput.children.length != 3 ||
          rowInput.children[0] is! coui.Icon ||
          rowInput.children[1] is! coui.Gap ||
          rowInput.children[2] is! Flexible) {
        throw StateError('DOCS_PROPS_VALIDATION_LABEL_SLOT_CHANGED');
      }
      final flexible = r.declared(row, rowInput.children[2]);
      r.textRole(
        r.declared(flexible, (flexible.widget as Flexible).child),
        input.label,
      );
    case DocsSurfaceRecipe.chip:
      if (input is! coui.Chip) {
        throw StateError('DOCS_PROPS_SELECTED_TYPE_CHANGED');
      }
      var box = r.only(r.component);
      if (input.onTap != null) {
        // The source-declared private composition's mounted return.
        // Its private State is never inspected.
        box = r.only(box);
        final touch = box.widget;
        if (touch is! coui.TouchTarget) {
          throw StateError('DOCS_PROPS_CHIP_TOUCH_CHANGED');
        }
        box = r.declared(box, touch.child);
        final clickable = box.widget;
        if (clickable is! coui.Clickable) {
          throw StateError('DOCS_PROPS_CHIP_CLICK_CHANGED');
        }
        box = r.declared(box, clickable.child);
      }
      if (box.widget is! coui.InjectedCast) {
        throw StateError('DOCS_PROPS_CHIP_CAST_CHANGED');
      }
      box = r.unwrap(box);
      final constrained = box.widget;
      if (constrained is! ConstrainedBox) {
        throw StateError('DOCS_PROPS_CHIP_BOX_CHANGED');
      }
      final outlined = r.declared(box, constrained.child);
      final outlinedInput = outlined.widget;
      if (outlinedInput is! coui.OutlinedContainer) {
        throw StateError('DOCS_PROPS_CHIP_SURFACE_CHANGED');
      }
      _outlined(r, outlined);
      final row = r.declared(outlined, outlinedInput.child);
      final rowInput = row.widget;
      if (rowInput is! Row) {
        throw StateError('DOCS_PROPS_CHIP_ROW_CHANGED');
      }
      final hasLabel = input.child != null || input.label != null;
      final labelIndex =
          (input.leading == null ? 0 : 2) +
          (input.prefixLabel == null
              ? 0
              : hasLabel
              ? 2
              : 1);
      final expected =
          (input.leading == null ? 0 : 2) +
          (input.prefixLabel == null
              ? 0
              : hasLabel
              ? 2
              : 1) +
          (hasLabel ? 1 : 0) +
          (input.count == null
              ? 0
              : hasLabel
              ? 2
              : 1) +
          (input.trailing == null ? 0 : 2) +
          (input.onRemove != null && input.enabled ? 2 : 0);
      if (rowInput.children.length != expected) {
        throw StateError('DOCS_PROPS_CHIP_LABEL_SLOT_CHANGED');
      }
      if (hasLabel) {
        final flexible = r.declared(row, rowInput.children[labelIndex]);
        if (flexible.widget is! Flexible) {
          throw StateError('DOCS_PROPS_CHIP_LABEL_SLOT_CHANGED');
        }
        final child = (flexible.widget as Flexible).child;
        if (input.child != null && !identical(input.child, child)) {
          throw StateError('DOCS_PROPS_CHIP_CHILD_CHANGED');
        }
        final label = input.label;
        final displayed =
            label != null &&
                input.maxLength != null &&
                label.length > input.maxLength!
            ? '${label.substring(0, input.maxLength)}...'
            : label;
        r.textRole(
          r.declared(flexible, child),
          input.child == null ? displayed : null,
        );
      }
    case DocsSurfaceRecipe.outlinedContainer:
      if (input is! coui.OutlinedContainer) {
        throw StateError('DOCS_PROPS_SELECTED_TYPE_CHANGED');
      }
      _outlined(r, r.component);
      if (input.child != null) {
        r.textRole(r.declared(r.component, input.child), null);
      }
    case DocsSurfaceRecipe.label:
      if (input is! coui.Label) {
        throw StateError('DOCS_PROPS_SELECTED_TYPE_CHANGED');
      }
      final row = r.unwrap(r.only(r.component));
      final rowInput = row.widget;
      final index = input.icon == null ? 0 : 2;
      if (rowInput is! Row ||
          rowInput.children.length != index + 1 + (input.isRequired ? 2 : 0)) {
        throw StateError('DOCS_PROPS_LABEL_SLOT_CHANGED');
      }
      r.textRole(r.declared(row, rowInput.children[index]), input.text);
    case DocsSurfaceRecipe.text:
      final sized = input;
      if (sized is! SizedBox) {
        throw StateError('DOCS_PROPS_TEXT_FACTORY_CHANGED');
      }
      final column = r.declared(r.component, sized.child);
      final columnInput = column.widget;
      if (columnInput is! Column || columnInput.children.length != 1) {
        throw StateError('DOCS_PROPS_TEXT_FACTORY_CHANGED');
      }
      geometry = r.declared(column, columnInput.children.single);
      r.textRole(geometry, null);
    case DocsSurfaceRecipe.textBlock:
      if (input is! coui.TextBlock || input.children != null) {
        throw StateError('DOCS_PROPS_TEXTBLOCK_RECIPE_CHANGED');
      }
      var content = r.unwrap(r.only(r.component));
      if (input.element == coui.CoreTextBlockElement.blockquote ||
          input.element == coui.CoreTextBlockElement.pre) {
        content = r.only(content);
        final decorated = content.widget;
        if (decorated is! DecoratedBox) {
          throw StateError('DOCS_PROPS_TEXTBLOCK_CONTENT_CHANGED');
        }
        content = r.declared(content, decorated.child);
        final padded = content.widget;
        if (padded is! Padding) {
          throw StateError('DOCS_PROPS_TEXTBLOCK_CONTENT_CHANGED');
        }
        content = r.declared(content, padded.child);
      }
      r.textRole(content, input.text ?? '');
    case DocsSurfaceRecipe.button || null:
      throw StateError('DOCS_PROPS_UNSUPPORTED_RECIPE');
  }
  final render = geometry.findRenderObject();
  if (render is! RenderBox || !render.attached || !render.hasSize) {
    throw StateError('DOCS_PROPS_GEOMETRY_CHANGED');
  }
  r.geometry = render;
  r.held.add(render);
  return r;
}

void _outlined(_Roles r, Element outlined) {
  var content = r.unwrap(r.only(outlined));
  // One opaque source-owned motion component; its actual public return is read.
  content = r.only(content);
  if (content.widget is! AnimatedContainer) {
    throw StateError('DOCS_PROPS_OUTLINED_MOTION_CHANGED');
  }
  r.containerPaint(content);
  final outer = content.widget as AnimatedContainer;
  final inner = r.declared(content, outer.child);
  if (inner.widget is! AnimatedContainer) {
    throw StateError('DOCS_PROPS_OUTLINED_PADDING_CHANGED');
  }
  r.containerPadding(inner);
  final original = (outlined.widget as coui.OutlinedContainer).child;
  final key = r.declared(inner, (inner.widget as AnimatedContainer).child);
  final input = key.widget;
  if (original != null &&
      (input is! KeyedSubtree || !identical(input.child, original))) {
    throw StateError('DOCS_PROPS_OUTLINED_CHILD_CHANGED');
  }
}

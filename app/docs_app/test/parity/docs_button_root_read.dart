import 'dart:convert';
import 'dart:ui' as ui;

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:flutter/rendering.dart' as rendering;
import 'package:flutter/widgets.dart' as widgets;

import '../../../../packages/coui_flutter/test/parity/docs_button_root_path.dart';

typedef _Root = ({String role, widgets.Element element, coui.Button button});

/// Cached original-root diagnostics, independent of frame PNG and field17.
/// The collector supplies exact already-mounted normal declaration roles.
final class NativeDocsButtonRootRead {
  NativeDocsButtonRootRead._(
    this._sceneTag,
    this._logicalUnitId,
    this._frame,
    this._requireFrameCurrent,
    this._roots,
  );

  factory NativeDocsButtonRootRead.bind({
    required String sceneTag,
    required String logicalUnitId,
    required widgets.Element frame,
    required void Function() requireFrameCurrent,
    required List<({String role, widgets.Element element, coui.Button button})>
    roots,
  }) {
    if (!const {'SizeSpec', 'Card'}.contains(sceneTag) ||
        roots.length != (sceneTag == 'SizeSpec' ? 6 : 1)) {
      throw StateError('DOCS_BUTTON_ROOT_COMPLETE_ROSTER_REQUIRED');
    }
    final result = NativeDocsButtonRootRead._(
      sceneTag,
      logicalUnitId,
      frame,
      requireFrameCurrent,
      List<_Root>.unmodifiable(roots),
    );
    final before = result._snapshot();
    final after = result._snapshot();
    if (!before.same(after)) throw StateError('DOCS_BUTTON_ROOT_BIND_CHANGED');
    result._held = before;
    return result;
  }

  static const unproved = <String, Object?>{
    'sourceAuthenticated': false,
    'sharedCaseAuthenticated': false,
    'sharedFrameProved': false,
    'constraintCorrespondenceProved': false,
    'textScaleEquivalenceProved': false,
    'cropCorrespondenceProved': false,
    'wholePaintExtentProved': false,
    'pairEligible': false,
  };

  final String _sceneTag;
  final String _logicalUnitId;
  final widgets.Element _frame;
  final void Function() _requireFrameCurrent;
  final List<_Root> _roots;
  late final _Snapshot _held;
  bool _closed = false;
  bool _revoked = false;
  bool _reading = false;

  Map<String, Object?> read() {
    if (_closed || _revoked || _reading) {
      _revoked = true;
      throw StateError('DOCS_BUTTON_ROOT_READ_RETIRED');
    }
    _reading = true;
    try {
      final before = _snapshot();
      final after = _snapshot();
      if (!_held.same(before) || !before.same(after)) {
        throw StateError('DOCS_BUTTON_ROOT_READ_CHANGED');
      }
      return (jsonDecode(_held.literal) as Map).cast<String, Object?>();
    } on Object {
      _revoked = true;
      rethrow;
    } finally {
      _reading = false;
    }
  }

  void close() => _closed = true;

  _Snapshot _snapshot() {
    _requireFrameCurrent();
    final frame = _box(_frame);
    final held = <Object?>[_frame, _frame.widget, frame, frame.parent];
    _frame.visitAncestorElements((element) {
      if (element.dirty) throw StateError('DOCS_BUTTON_ROOT_PENDING_BUILD');
      held.addAll([element, element.widget]);
      return true;
    });
    final elements = Set<widgets.Element>.identity();
    final buttons = Set<coui.Button>.identity();
    final paints = Set<rendering.RenderDecoratedBox>.identity();
    final rows = <Map<String, Object?>>[];
    for (final (index, role) in _roots.indexed) {
      final element = role.element;
      final button = role.button;
      if (!element.mounted ||
          element.dirty ||
          !identical(element.widget, button) ||
          button.runtimeType != coui.Button ||
          !elements.add(element) ||
          !buttons.add(button) ||
          role.role !=
              (_sceneTag == 'SizeSpec'
                  ? 'size-row:$index.preview'
                  : 'card-preview')) {
        throw StateError('DOCS_BUTTON_ROOT_ORIGINAL_ROLE_CHANGED');
      }
      final path = _elementPath(element, _frame, held);
      final geometry = _box(element);
      final content = nativeButtonRootContent(element, button);
      final paintElement = nativeButtonRootPaint(element, button);
      final paintInput = paintElement.widget;
      final object = paintElement.findRenderObject();
      if (paintElement is! widgets.RenderObjectElement ||
          paintInput is! widgets.DecoratedBox ||
          object is! rendering.RenderDecoratedBox ||
          !identical(paintElement.renderObject, object) ||
          object.decoration != paintInput.decoration ||
          object.position != paintInput.position ||
          !paints.add(object)) {
        throw StateError('DOCS_BUTTON_ROOT_ACTUAL_PAINT_REQUIRED');
      }
      _elementPath(paintElement, element, held);
      rendering.RenderObject? current = object;
      var reached = false;
      while (current != null) {
        if (!current.attached ||
            current.debugNeedsLayout ||
            current.debugNeedsPaint ||
            current.debugNeedsCompositedLayerUpdate) {
          throw StateError('DOCS_BUTTON_ROOT_UNSETTLED_PAINT_PATH');
        }
        held.addAll([current, current.parent]);
        if (identical(current, geometry)) {
          reached = true;
          break;
        }
        current = current.parent;
      }
      if (!reached) throw StateError('DOCS_BUTTON_ROOT_FOREIGN_PAINT');
      held.addAll([
        ..._inputs(button),
        content.focus,
        content.focus.widget,
        content.interaction,
        content.interaction.widget,
        content.content,
        content.content.widget,
        paintElement,
        paintInput,
        paintInput.decoration,
        object,
        object.decoration,
        object.configuration,
        object.configuration.textDirection,
        paintInput.position,
        object.position,
      ]);
      final decoration = object.decoration;
      if (decoration is! widgets.BoxDecoration) {
        throw UnsupportedError('No original BoxDecoration root diagnostic.');
      }
      held.addAll([
        decoration.color,
        decoration.border,
        decoration.borderRadius,
        decoration.gradient,
        decoration.image,
        decoration.boxShadow,
        ...?decoration.boxShadow,
      ]);
      rows.add({
        'role': role.role,
        'pathFromFrame': path,
        'button': {
          'variant': button.variant.name,
          'size': button.size.name,
          'shape': button.shape.name,
          'role': button.role.name,
          'expanded': button.expanded,
          'enabled': button.enabled,
          'href': button.href,
          'external': button.external,
        },
        'componentRoot': _geometry(element, frame, held),
        'paintRoot': _geometry(paintElement, frame, held),
        'paint': {
          'position': object.position.name,
          'textDirection': object.configuration.textDirection?.name,
          'decoration': _decoration(decoration),
        },
      });
    }
    _requireFrameCurrent();
    return _Snapshot(
      held,
      jsonEncode({
        'kind': 'canonical-native-docs-button-paint-root-v1',
        'sceneTag': _sceneTag,
        'logicalUnitId': _logicalUnitId,
        'scope': 'original-Button-own-render-roots-and-decoration-only',
        'pathKind': 'actual-native-Element-child-ordinals-from-original-frame',
        'roots': rows,
        'suppliedInteriorsRead': false,
        'textOrGlyphProved': false,
        'wholeShadowExtentProved': false,
        'liveClientElementIdentityProved': false,
        ...unproved,
      }),
    );
  }
}

List<Object?> _inputs(coui.Button b) => [
  b,
  b.key,
  b.variant,
  b.size,
  b.shape,
  b.role,
  b.child,
  b.leading,
  b.trailing,
  b.onPressed,
  b.enabled,
  b.href,
  b.external,
  b.buttonStyle,
  b.alignment,
  b.marginAlignment,
  b.expanded,
  b.focusNode,
  b.statesController,
  b.disableTransition,
  b.disableFocusOutline,
  b.disableHoverEffect,
  b.enableFeedback,
  b.onFocus,
  b.onHover,
  b.onTapDown,
  b.onTapUp,
  b.onTapCancel,
  b.onSecondaryTapDown,
  b.onSecondaryTapUp,
  b.onSecondaryTapCancel,
  b.onTertiaryTapDown,
  b.onTertiaryTapUp,
  b.onTertiaryTapCancel,
  b.onLongPressStart,
  b.onLongPressUp,
  b.onLongPressMoveUpdate,
  b.onLongPressEnd,
  b.onSecondaryLongPress,
  b.onTertiaryLongPress,
];

List<int> _elementPath(
  widgets.Element child,
  widgets.Element owner,
  List<Object?> held,
) {
  final path = <widgets.Element>[child];
  var reached = identical(child, owner);
  if (!reached) {
    child.visitAncestorElements((element) {
      path.add(element);
      reached = identical(element, owner);
      return !reached;
    });
  }
  if (!reached) throw StateError('DOCS_BUTTON_ROOT_REPARENTED');
  final ordered = path.reversed.toList();
  final result = <int>[];
  for (final (index, element) in ordered.indexed) {
    if (!element.mounted || element.dirty) {
      throw StateError('DOCS_BUTTON_ROOT_UNMOUNTED_OR_DIRTY');
    }
    held.addAll([element, element.widget]);
    if (index + 1 == ordered.length) continue;
    final children = <widgets.Element>[];
    element.visitChildren(children.add);
    final matches = children.indexed.where(
      (e) => identical(e.$2, ordered[index + 1]),
    );
    if (matches.length != 1) {
      throw StateError('DOCS_BUTTON_ROOT_PARENT_CHANGED');
    }
    held.addAll(children);
    result.add(matches.single.$1);
  }
  return result;
}

rendering.RenderBox _box(widgets.Element element) {
  final box = element.findRenderObject();
  if (!element.mounted ||
      box is! rendering.RenderBox ||
      !box.attached ||
      !box.hasSize ||
      box.debugNeedsLayout ||
      box.debugNeedsPaint) {
    throw StateError('DOCS_BUTTON_ROOT_UNSETTLED_BOX');
  }
  return box;
}

Map<String, Object?> _geometry(
  widgets.Element element,
  rendering.RenderBox frame,
  List<Object?> held,
) {
  final box = _box(element);
  final transform = box.getTransformTo(frame);
  final rect = rendering.MatrixUtils.transformRect(
    transform,
    ui.Offset.zero & box.size,
  );
  if (!rect.isFinite || transform.storage.any((v) => !v.isFinite)) {
    throw StateError('DOCS_BUTTON_ROOT_NONFINITE_GEOMETRY');
  }
  held.addAll([box, box.parent]);
  return {
    'size': {'width': box.size.width, 'height': box.size.height},
    'rectInFrame': {
      'x': rect.left,
      'y': rect.top,
      'width': rect.width,
      'height': rect.height,
    },
    'transformToFrame': transform.storage.toList(),
  };
}

Map<String, Object?>? _color(ui.Color? color) => color == null
    ? null
    : {
        'colorSpace': color.colorSpace.name,
        'a': color.a,
        'r': color.r,
        'g': color.g,
        'b': color.b,
      };

Map<String, Object?> _decoration(widgets.BoxDecoration d) => {
  'color': _color(d.color),
  'shape': d.shape.name,
  'backgroundBlendMode': d.backgroundBlendMode?.name,
  'gradientPresent': d.gradient != null,
  'imagePresent': d.image != null,
  'border': d.border == null
      ? null
      : d.border is widgets.Border
      ? {
          for (final side in {
            'top': (d.border! as widgets.Border).top,
            'right': (d.border! as widgets.Border).right,
            'bottom': (d.border! as widgets.Border).bottom,
            'left': (d.border! as widgets.Border).left,
          }.entries)
            side.key: {
              'width': side.value.width,
              'style': side.value.style.name,
              'strokeAlign': side.value.strokeAlign,
              'color': _color(side.value.color),
            },
        }
      : {'observed': false, 'reason': 'Non-physical Border is not projected.'},
  'borderRadius': d.borderRadius == null
      ? null
      : d.borderRadius is widgets.BorderRadius
      ? {
          for (final corner in {
            'topLeft': (d.borderRadius! as widgets.BorderRadius).topLeft,
            'topRight': (d.borderRadius! as widgets.BorderRadius).topRight,
            'bottomLeft': (d.borderRadius! as widgets.BorderRadius).bottomLeft,
            'bottomRight':
                (d.borderRadius! as widgets.BorderRadius).bottomRight,
          }.entries)
            corner.key: {'x': corner.value.x, 'y': corner.value.y},
        }
      : {'observed': false, 'reason': 'Directional radius is not projected.'},
  'boxShadow': d.boxShadow == null
      ? null
      : [
          for (final shadow in d.boxShadow!)
            {
              'color': _color(shadow.color),
              'offset': {'x': shadow.offset.dx, 'y': shadow.offset.dy},
              'blurRadius': shadow.blurRadius,
              'spreadRadius': shadow.spreadRadius,
              'blurStyle': shadow.blurStyle.name,
            },
        ],
};

final class _Snapshot {
  const _Snapshot(this.identities, this.literal);
  final List<Object?> identities;
  final String literal;
  bool same(_Snapshot other) =>
      literal == other.literal &&
      identities.length == other.identities.length &&
      identities.indexed.every((e) => identical(e.$2, other.identities[e.$1]));
}

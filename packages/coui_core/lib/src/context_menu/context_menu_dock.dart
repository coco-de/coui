/// Where a context menu that docks beside its child goes, decided once for
/// both platforms.
///
/// A `ContextMenu` with `anchor: CoreContextMenuAnchor.child` does not open at
/// the pointer: its panel docks beside the child. Which side, and where on it,
/// is this one rule. Each seat's overlay engine asks it while it lays the
/// panel out (the panel's size is known only then) and again on every layout
/// after, so the panel follows the child through a scroll. A vector table
/// (`test/fixtures/context_menu_dock_vectors.json`) pins it for the Core and
/// Web tests, and the Flutter tests check real menus against the same
/// numbers.
library;

import 'package:coui_core/src/component/contracts/context_menu/context_menu_style.dart';
import 'package:coui_core/src/component/contracts/stacks/core_text_direction.dart';
import 'package:coui_core/src/context_menu/context_menu_geometry.dart';
import 'package:coui_core/src/context_menu/context_menu_lift.dart';
import 'package:meta/meta.dart';

/// Which side of the child a docked menu is on.
enum CoreContextMenuDockSide {
  /// After the child's end edge in reading direction: right of the child in
  /// left-to-right text, left of it in right-to-left. Tried first.
  end,

  /// Before the child's start edge: left of the child in left-to-right text,
  /// right of it in right-to-left — the mirror of [end], for a child whose end
  /// side has no room.
  start,
}

/// Where a docked menu sits.
@immutable
class CoreContextMenuDockPlacement {
  /// Creates a placement.
  const CoreContextMenuDockPlacement({required this.side, required this.box});

  /// The side of the child the menu is on.
  final CoreContextMenuDockSide side;

  /// The menu's box: its corner, at the size the seat measured the menu at.
  final CoreMenuBox box;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoreContextMenuDockPlacement &&
          side == other.side &&
          box == other.box;

  @override
  int get hashCode => Object.hash(side, box);

  @override
  String toString() => 'CoreContextMenuDockPlacement($side, $box)';
}

/// The rule that docks a context menu beside its child.
abstract final class CoreContextMenuDock {
  const CoreContextMenuDock._();

  /// Docks a menu of [menuWidth] × [menuHeight] beside the [child] inside
  /// [viewport], or returns `null` when neither side of the child has the
  /// room.
  ///
  /// The sides are tried **end, then start**. On the end side the menu's
  /// start edge is [gap] after the child's end edge; on the start side its end
  /// edge is [gap] before the child's start edge. A side has the room when the
  /// menu, that far from the child, lies within [viewport]'s left and right
  /// edges; touching an edge is inside.
  ///
  /// The menu's top is level with the child's top, then slides back inside
  /// [viewport] where that would leave it: a child near the bottom of the
  /// viewport gets a menu that ends at the bottom edge. A menu taller than the
  /// viewport starts at its top edge, which is where a seat that holds the menu
  /// to the viewport puts it.
  ///
  /// `null` is the answer for a child too wide, or too near both edges, to
  /// have the menu beside it. The seat then places the menu as it would
  /// without docking, at the pointer, by its own flip and shift.
  ///
  /// [direction] decides what *end* and *start* mean; everything else is
  /// physical. [viewport] is the room the seat keeps panels inside — the
  /// window less its margin and the keyboard.
  static CoreContextMenuDockPlacement? place({
    required CoreMenuBox child,
    required double menuWidth,
    required double menuHeight,
    required CoreMenuBox viewport,
    double gap = CoreContextMenuStyle.defaultMenuOffset,
    CoreTextDirection direction = CoreTextDirection.ltr,
  }) {
    final rtl = direction == CoreTextDirection.rtl;
    // The menu's left edge on the child's physical right, and on its left.
    final onRight = child.right + gap;
    final onLeft = child.left - gap - menuWidth;
    // The end side is the right in left-to-right text and the left in
    // right-to-left; the start side is the other one.
    const end = CoreContextMenuDockSide.end;
    const start = CoreContextMenuDockSide.start;
    final sides = rtl
        ? [(end, onLeft), (start, onRight)]
        : [(end, onRight), (start, onLeft)];

    for (final (side, left) in sides) {
      if (left < viewport.left || left + menuWidth > viewport.right) continue;
      final top = _clamp(child.top, viewport.top, viewport.bottom - menuHeight);

      return CoreContextMenuDockPlacement(
        side: side,
        box: CoreMenuBox.fromLTWH(left, top, menuWidth, menuHeight),
      );
    }

    return null;
  }

  /// The box [child] covers once its lift is up: scaled about its centre by
  /// the size the lifted copy reaches (`CoreContextMenuLift.scale` at full
  /// lift, for a style that states [liftScale]).
  ///
  /// A menu that lifts its child docks beside this box — the copy is what is
  /// seen where the child was — and not beside the box the copy is rising
  /// through, so the panel does not move while the lift plays.
  static CoreMenuBox lifted(CoreMenuBox child, {required double liftScale}) {
    final scale = CoreContextMenuLift.scale(1, liftScale: liftScale);
    final centreX = (child.left + child.right) / 2;
    final centreY = (child.top + child.bottom) / 2;
    final halfWidth = child.width * scale / 2;
    final halfHeight = child.height * scale / 2;

    return CoreMenuBox(
      left: centreX - halfWidth,
      top: centreY - halfHeight,
      right: centreX + halfWidth,
      bottom: centreY + halfHeight,
    );
  }

  /// [value] held to [low]..[high]; when the range is empty (the menu is
  /// taller than the room) the low edge wins.
  static double _clamp(double value, double low, double high) {
    if (high < low) return low;
    if (value < low) return low;

    return value > high ? high : value;
  }
}

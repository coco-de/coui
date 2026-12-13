/// Platform-independent contract for sortable list components.
///
/// Defines the interface that all sortable implementations
/// (Flutter, Web) must satisfy.
library;

import 'dart:math' as math;

import 'package:coui_core/src/component/contracts/sortable/sortable_drag_activation.dart';
import 'package:coui_core/src/component/contracts/sortable/sortable_style.dart';
import 'package:coui_core/src/drag/core_sortable.dart';
import 'package:coui_core/src/motion/duration_token.dart';

/// Callback for reorder events with source and target indices.
typedef CoreSortableReorderCallback =
    void Function(
      int oldIndex,
      int newIndex,
    );

/// Callback for item removal events.
typedef CoreSortableRemoveCallback = void Function(int index);

/// Callback for the moment an item is picked up, with its position.
typedef CoreSortableReorderStartCallback = void Function(int index);

/// Callback for the moment a picked-up item is put down, with the position
/// it ends at.
typedef CoreSortableReorderEndCallback = void Function(int index);

/// Contract for a sortable list component.
///
/// Type parameters:
/// - [W] - platform widget type
///   (Flutter `Widget`, Web `Component`).
/// - [ItemBuilder] - builder function for sortable items.
///
/// Implementations should render a reorderable list
/// with drag handles and optional remove buttons.
abstract interface class CoreSortableContract<W, ItemBuilder> {
  /// The axis a sortable list runs along unless told otherwise.
  static const CoreSortableAxis defaultAxis = .vertical;

  /// How a pointer picks an item up unless told otherwise — as soon as it
  /// moves, which is how every sortable list behaved before the choice
  /// existed.
  static const CoreSortableDragActivation defaultDragActivation = .immediate;

  /// How long a [CoreSortableDragActivation.longPress] press has to rest
  /// before the item lifts — [CoreDuration.slow] (500 ms), Flutter's own
  /// long-press timeout. Flutter hands it to its delayed drag recognizer;
  /// the Web, which has no such recognizer, times the press itself.
  ///
  /// A hold threshold, not a transition: it does not go through the
  /// reduced-motion policy, which collapses transition durations to zero —
  /// a zero hold would turn every press into a pick-up.
  static const Duration longPressDelay = Duration(
    milliseconds: CoreDuration.slow,
  );

  /// How far a finger or a pen may drift from where it went down before
  /// [longPressDelay] is up and still lift the item — 18, in logical pixels
  /// on Flutter and CSS pixels on the Web. 18 is Flutter's `kTouchSlop`,
  /// the slop its delayed drag recognizer allows a touch.
  static const double longPressTouchSlop = 18;

  /// The same distance for a mouse — 1, Flutter's
  /// `kPrecisePointerHitSlop`. A mouse that moves while it is held is being
  /// dragged, not pressed.
  static const double longPressMouseSlop = 1;

  /// Whether a pointer that went down at ([originX], [originY]) and is now
  /// at ([x], [y]) has drifted past the long-press slop of its kind —
  /// [longPressMouseSlop] when [mouse], [longPressTouchSlop] otherwise — so
  /// the press no longer lifts the item.
  ///
  /// The slop is a distance compared strictly, the arithmetic Flutter's
  /// delayed drag recognizer runs: a pointer exactly the slop away still
  /// counts as pressing in place. The Web asks this on every move; Flutter's
  /// recognizer asks the same question itself, and one vector table
  /// (`test/fixtures/sortable_long_press_vectors.json`) pins the two answers
  /// together.
  static bool exceedsLongPressSlop({
    required bool mouse,
    required double originX,
    required double originY,
    required double x,
    required double y,
  }) {
    final dx = x - originX;
    final dy = y - originY;
    final slop = mouse ? longPressMouseSlop : longPressTouchSlop;

    return math.sqrt(dx * dx + dy * dy) > slop;
  }

  /// The number of items in the sortable list.
  int get itemCount;

  /// Which way the list runs.
  ///
  /// A grid resolves landing by 2D proximity instead of by one coordinate,
  /// because the cell to the right and the cell below are both "next".
  ///
  /// Item width follows the axis: `.vertical` items stretch to the list's
  /// width (there is only one item per row, so "the row" and "the item"
  /// are the same width). `.horizontal` items size to their own content —
  /// they do not divide the container's width equally, mirroring `Row`'s
  /// un-stretched children. `.grid` items do the same unless [columns]
  /// divides the width into equal columns.
  CoreSortableAxis get axis;

  /// Builder function that creates each sortable item.
  ItemBuilder get itemBuilder;

  /// Callback when items are reordered.
  CoreSortableReorderCallback? get onReorder;

  /// Callback when an item is removed.
  CoreSortableRemoveCallback? get onRemove;

  /// Whether drag-and-drop reordering is enabled.
  bool get enabled;

  /// Whether items can be removed.
  bool get removable;

  /// How a pointer picks an item up.
  ///
  /// [CoreSortableDragActivation.longPress] leaves a short tap to the
  /// item's own content and a swipe to an enclosing scroll view; only a
  /// press that rests for [longPressDelay] lifts the item. The keyboard
  /// path is the same either way.
  CoreSortableDragActivation get dragActivation;

  /// How many equal columns a [CoreSortableAxis.grid] list lays its items
  /// out in, or `null` to leave the width to each item.
  ///
  /// Each item is `(width - (columns - 1) * itemSpacing) / columns` wide,
  /// and the list wraps onto a new row every [columns] items. Ignored on the
  /// other axes, and on Flutter when the list is offered an unbounded width.
  int? get columns;

  /// Called when an item is picked up — by a pointer once [dragActivation]
  /// is satisfied, or by Space or Enter — with its position.
  CoreSortableReorderStartCallback? get onReorderStart;

  /// Called when the picked-up item is put down, dropped or cancelled, with
  /// the position it ends at: where it landed when the drop moved it, where
  /// it started otherwise. A drop that moves the item calls [onReorder]
  /// first.
  CoreSortableReorderEndCallback? get onReorderEnd;

  /// What follows the last item in the same flow without being one of the
  /// items — an "add" tile at the end of a grid, say.
  ///
  /// It is laid out along [axis] where the next item would go: below the
  /// last row of a [CoreSortableAxis.vertical] list (as wide as the rows),
  /// after the last item of a [CoreSortableAxis.horizontal] one, and as the
  /// next cell of a [CoreSortableAxis.grid] — one column wide when
  /// [columns] divides the width, wrapping onto a new row like an item. It
  /// wears none of the item's background, border, padding or hover: what it
  /// looks like is up to it.
  ///
  /// It is not sortable. It is never lifted, never moves aside during a
  /// drag, is not a position an item can land on, and takes no part in the
  /// keyboard reorder; the position announcements count only the
  /// [itemCount] items.
  ///
  /// `null` (the default) adds nothing after the last item.
  W? get trailing;

  /// Per-instance composite chrome / slot style.
  ///
  /// Resolves through the nested-merge chain:
  ///
  /// ```text
  /// design system default
  ///   → CoreSortableTheme (legacy flat fields)
  ///   → CoreSortableTheme.style
  ///   → parent component slot override
  ///   → widget.sortableStyle
  /// ```
  CoreSortableStyle? get sortableStyle;
}

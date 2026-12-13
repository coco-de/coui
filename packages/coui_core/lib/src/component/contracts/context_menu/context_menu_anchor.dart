/// Where a `ContextMenu` opens its panel.
library;

/// Where a `ContextMenu` opens its panel: at the point the menu was opened
/// from, or beside the child it belongs to.
///
/// A choice of the widget (`ContextMenu.anchor`), not a look. The distance a
/// [child] menu keeps from the child is the style's
/// (`CoreContextMenuStyle.menuOffset`).
enum CoreContextMenuAnchor {
  /// At the point the menu was opened from: the pointer for a right click or
  /// a long press, the centre of the focused element for the keyboard, the
  /// centre of the child for a controller. The panel's top-left corner sits
  /// there, and the overlay engine flips and shifts it into the viewport. The
  /// default.
  pointer,

  /// Beside the child, however the menu was opened. The panel's start edge
  /// sits `CoreContextMenuStyle.menuOffset` after the child's end edge (right
  /// in left-to-right text, left in right-to-left) and its top is level with
  /// the child's top. When the end side has no room the panel docks on the
  /// start side, mirrored; when neither side has it the menu opens at the
  /// pointer, as [pointer] does. A child that lifts (`liftChild`) is docked
  /// beside its lifted copy. The rule is `CoreContextMenuDock.place`.
  child,
}

/// How a pointer picks up an item of a sortable list.
library;

/// How a pointer picks up an item of a sortable list.
///
/// Only the pointer differs. The keyboard picks an item up with Space or
/// Enter either way, on the handle or — when the item builder places no
/// handle — on the row itself.
enum CoreSortableDragActivation {
  /// The drag starts as soon as the pressed pointer moves.
  ///
  /// Right for a handle, which is there to be dragged. On a row that is the
  /// grab surface itself the drag competes with the row's own tap and with
  /// an enclosing scroll view for the same gesture.
  immediate,

  /// The pointer has to hold still for
  /// `CoreSortableContract.longPressDelay` before the item lifts, and the
  /// drag then continues without lifting the pointer.
  ///
  /// A shorter press is a tap that reaches the item's own content, and a
  /// pointer that travels past the slop first is a scroll — the list never
  /// claims it. The convention of a home screen or a photo grid.
  longPress,
}

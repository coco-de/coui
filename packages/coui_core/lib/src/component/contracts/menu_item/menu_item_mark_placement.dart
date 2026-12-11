/// Which end of a `MenuItem` row its mark seat sits at.
library;

/// Which end of a `MenuItem` row its mark seat sits at — the glyph a
/// checkbox or radio row draws while it is on, and the empty column a
/// toggle group keeps on the rows that are off.
///
/// Logical, like the row: [start] is the left edge in a left-to-right
/// reading direction and the right edge in a right-to-left one.
enum CoreMenuItemMarkPlacement {
  /// Before the leading slot — the labels of a toggle group start after the
  /// mark column.
  start,

  /// After the trailing slot — the labels start where a plain row's do, and
  /// the mark closes the row, where a list of choices shows its check.
  end,
}

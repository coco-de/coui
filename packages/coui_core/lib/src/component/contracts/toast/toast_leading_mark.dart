/// What a `Toast` draws before its message.
library;

/// The mark a `Toast` draws before its message — chosen in the style
/// (`CoreToastStyle.leadingMark`), so a theme sets it once for every toast.
///
/// The mark backs up the copy and never carries the toast's meaning alone.
/// The contract's `showIcon: false` hides whichever mark is chosen.
enum CoreToastLeadingMark {
  /// The variant's glyph in the message colour — `circle-check` on
  /// `success`, `circle-alert` on `destructive`, nothing on `neutral`.
  icon,

  /// A round dot in the variant's dot colour
  /// (`CoreToastVariantStyle.dotColor`), on every variant — `neutral`
  /// included. Sized by `CoreToastStyle.dotSize` and spaced from the
  /// message by `CoreToastStyle.dotContentGapStyle`.
  dot,

  /// Nothing — the message starts at the panel's padding.
  none,
}

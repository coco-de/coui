/// How an unselected chip is drawn.
library;

/// Visual variants supported by `Chip`.
///
/// Defined locally instead of reusing the 17-value `CoreComponentVariant`
/// so map / switch exhaustiveness checks are meaningful (Chip only ever
/// uses two of those values).
///
/// Three axes, three jobs, one each:
///
/// - **variant** — how an *unselected* chip is drawn: [outlined] or [filled].
/// - **emphasis** — how a *selected* chip is drawn: quietly (`low`) or as a
///   solid fill (`high`).
/// - **chipColor** — which colour a *selected* chip takes: `neutral` or
///   `primary`.
///
/// The variant reaches a selected chip in one place: at `low`, an
/// [outlined] chip marks its selection with a dark line round the page's
/// surface, and a [filled] one with a quiet tint — each the change its own
/// resting look can show (`CoreChipColorStyle.selectedColorsFor`). At
/// `high` the variant does not matter, and it never touches a disabled
/// chip: disabled follows its own tokens whatever the variant says.
///
/// **[filled] is only for `CoreChipEmphasis.high`.** A filled unselected chip
/// and a `low`-selected chip differ by a few percent of lightness — the
/// selected tint is, for `neutral`, slightly *lighter* than the resting
/// fill — so the two states would be told apart by hue alone, which a
/// colour-blind reader or a forced-colours mode does not see (WCAG 1.4.1).
/// `Chip` reports the pair in debug builds when the chip can be selected
/// (`selected`, or an `onTap` that could select it) — a chip that never
/// takes the selected state (a `ChipInput` badge) has no second state to be
/// confused with, so the pair is fine there.
enum CoreChipVariant {
  /// A transparent fill on a hairline border.
  ///
  /// The widget's default variant, and the one every chip drew before this
  /// axis existed.
  outlined,

  /// A grey fill and no visible border — a chip that recommends or runs
  /// something, or a light filter row laid on the page.
  ///
  /// On a grey surface (`surfaceContainer` and up) a filled chip sinks into
  /// the ground; use [outlined] there.
  filled;

  /// Widget default variant.
  ///
  /// Flutter and Web `Chip` constructors both reference
  /// `CoreChipVariant.defaultVariant` so the two stay in lock-step.
  static const CoreChipVariant defaultVariant = outlined;
}

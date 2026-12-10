/// Chip-specific size variants.
///
/// Three tiers, not the shared six. The chip's height ladder is 32 / 36 / 40,
/// 4 apart: the 24 / 28 tiers below it are where `Badge` lives, and the 48 /
/// 56 tiers above it are where `Button` lives — a chip at those heights is a
/// button wearing a chip's label. The 40 step sits level with an `md`
/// `Button` on the same row. Stating the ladder as its own enum makes the
/// three the only values a caller can name, so the resolver's
/// `defaultsBySize[size]!` can never meet a tier the design does not
/// regulate.
library;

/// Size options for a `Chip`.
enum CoreChipSize {
  /// Small chip (32dp).
  sm,

  /// Medium chip (36dp) — the default.
  md,

  /// Large chip (40dp).
  lg;

  /// Widget default size. Flutter / Web `Chip` constructors reference this
  /// so neither platform diverges silently.
  static const CoreChipSize defaultSize = md;
}

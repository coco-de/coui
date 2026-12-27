import 'package:coui_flutter/coui_flutter.dart';

// ═══════════════════════════════════════════════════
// Resolved output
// ═══════════════════════════════════════════════════

/// Paint-ready resolver output for Flutter `StepItem`.
///
/// Widget tree:
///
/// ```text
/// OutlinedContainer (containerStyle)                    // card only
///   └─ ConstrainedBox (minHeight)
///        └─ Padding (padding)
///             └─ Row (cross-axis centre)
///                  ├─ Icon (status glyph, iconStyle)   // no stepNumber
///                  │  or OutlinedContainer (indicatorStyle)
///                  │       └─ Text (indicatorLabelTextStyle)
///                  │          or Icon (indicatorIconStyle)
///                  ├─ Gap (iconTitleGapStyle)
///                  ├─ Expanded
///                  │    ├─ Text title (titleTextStyle; one line or titleWraps)
///                  │    ├─ Gap (titleDescriptionGapStyle)   // description
///                  │    └─ Text (descriptionTextStyle)      // description
///                  ├─ Gap (titleTrailingGapStyle)        // when trailing
///                  ├─ Text trailing (trailingTextStyle)  // when trailing
///                  ├─ Gap (titleTrailingGapStyle)        // trailingAction
///                  └─ trailingAction                     // trailingAction
/// ```
///
/// The geometry carries `theme.scaling` (and the density bend on the
/// padding); the nested [CoreIconStyle] / [CoreGapStyle] slots are
/// forwarded raw, because `Icon` and `Gap` scale themselves. The two
/// [CoreOutlinedContainerStyle] slots are forwarded raw too, except the
/// circle's size, which `OutlinedContainer` does not scale.
class ResolvedStepItem {
  /// Creates a [ResolvedStepItem].
  const ResolvedStepItem({
    required this.minHeight,
    required this.padding,
    required this.iconTitleGapStyle,
    required this.titleTrailingGapStyle,
    required this.iconStyle,
    required this.titleTextStyle,
    required this.trailingTextStyle,
    required this.titleDescriptionGapStyle,
    required this.descriptionTextStyle,
    required this.containerStyle,
    required this.indicatorStyle,
    required this.indicatorLabelTextStyle,
    required this.indicatorIconStyle,
  });

  /// Minimum row height (scaling pre-applied).
  final double minHeight;

  /// Content insets (density and scaling pre-applied).
  final EdgeInsetsGeometry padding;

  /// Nested [CoreGapStyle] forwarded to the `Gap` between the glyph and
  /// the title.
  final CoreGapStyle iconTitleGapStyle;

  /// Nested [CoreGapStyle] forwarded to the `Gap` between the title and
  /// the trailing note.
  final CoreGapStyle titleTrailingGapStyle;

  /// Nested [CoreIconStyle] forwarded to the status glyph's `Icon` — the
  /// size and the status colour.
  final CoreIconStyle iconStyle;

  /// Title [TextStyle] — role and status colour.
  final TextStyle titleTextStyle;

  /// Trailing-note [TextStyle] — role and status colour.
  final TextStyle trailingTextStyle;

  /// Nested [CoreGapStyle] forwarded to the `Gap` between the title and the
  /// description.
  final CoreGapStyle titleDescriptionGapStyle;

  /// Description [TextStyle] — role and colour.
  final TextStyle descriptionTextStyle;

  /// Nested [CoreOutlinedContainerStyle] forwarded to the card around the
  /// row — fill, border and radius. `null` on a bare row, which draws none.
  final CoreOutlinedContainerStyle? containerStyle;

  /// Nested [CoreOutlinedContainerStyle] forwarded to the numbered circle —
  /// its status fill and its size (scaling pre-applied).
  final CoreOutlinedContainerStyle indicatorStyle;

  /// Number [TextStyle] — role and status colour.
  final TextStyle indicatorLabelTextStyle;

  /// Nested [CoreIconStyle] forwarded to the check or cross in the circle.
  final CoreIconStyle indicatorIconStyle;
}

// ═══════════════════════════════════════════════════
// Resolver — entry point
// ═══════════════════════════════════════════════════

/// Resolves [ResolvedStepItem] for the given [context].
///
/// Merge chain:
///
/// ```text
/// CoreStepItemStyle.defaultsFor(variant, status)   // defaults
///   → theme.coreComponentTheme.stepItem.style
///   → theme.coreComponentTheme.stepItem.variantStyles[variant]
///   → theme.coreComponentTheme.stepItem.statusStyles[status]
///   → stepItemStyle
/// ```
///
/// A caller-stated field wins over the defaults; the nested slots merge
/// field by field, so a caller who restates only a colour keeps the role
/// and the size.
ResolvedStepItem resolveStepItem(
  BuildContext context, {
  required CoreStepStatus status,
  CoreStepItemVariant variant = .defaultVariant,
  CoreStepItemStyle? stepItemStyle,
}) {
  final theme = Theme.of(context);
  final scaling = theme.scaling;
  final stepItemTheme = theme.coreComponentTheme?.stepItem;

  // ─── Merge chain ──────────────────────────────────────
  // The status and the variant come straight from the widget — the theme
  // only answers how each looks (render-only.md (c)). The defaults open the
  // chain, so every slot below is non-null once merged — except the card
  // box, which a bare row does not have.
  final merged = resolveStyleChain(
    CoreStepItemStyle.defaultsFor(variant: variant, status: status),
    [
      stepItemTheme?.style,
      stepItemTheme?.variantStyles?[variant],
      stepItemTheme?.statusStyles?[status],
      stepItemStyle,
    ],
  );

  // ─── EMIT ─────────────────────────────────────────────
  // The row height is the row's own, not a control-ladder rung, so only
  // `scaling` moves it; the padding takes the density bend too.
  final indicatorStyle = merged.indicatorStyle!;

  return ResolvedStepItem(
    minHeight: merged.minHeight! * scaling,
    padding: merged.padding!.toGeometry(geometry: theme.geometry) * scaling,
    iconTitleGapStyle: merged.iconTitleGapStyle!,
    titleTrailingGapStyle: merged.titleTrailingGapStyle!,
    iconStyle: merged.iconStyle!,
    titleTextStyle: merged.titleStyle!.toValue(theme: theme),
    trailingTextStyle: merged.trailingStyle!.toValue(theme: theme),
    titleDescriptionGapStyle: merged.titleDescriptionGapStyle!,
    descriptionTextStyle: merged.descriptionStyle!.toValue(theme: theme),
    containerStyle: variant == .card ? merged.containerStyle : null,
    indicatorStyle: indicatorStyle.copyWith(
      width: indicatorStyle.width! * scaling,
      height: indicatorStyle.height! * scaling,
    ),
    indicatorLabelTextStyle: merged.indicatorLabelStyle!.toValue(theme: theme),
    indicatorIconStyle: merged.indicatorIconStyle!,
  );
}

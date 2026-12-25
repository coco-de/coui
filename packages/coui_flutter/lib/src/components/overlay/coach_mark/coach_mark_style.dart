import 'package:coui_flutter/coui_flutter.dart';

// ═══════════════════════════════════════════════════
// Resolved output
// ═══════════════════════════════════════════════════

/// Paint-ready resolver output for Flutter `CoachMark`.
///
/// Widget tree:
///
/// ```text
/// Padding (arrowDepth on the arrow's edge)   // room the arrow reaches into
///   ├─ Popup (panelStyle)
///   │    ├─ Text stepLabel (stepLabelTextStyle)
///   │    ├─ Text title (titleTextStyle)
///   │    ├─ Text description (descriptionTextStyle)
///   │    └─ Padding (actionsPadding)
///   │         └─ Wrap (actionsGap) [leadingAction, trailingAction]
///   └─ arrow (painted: arrowColor, arrowBorderColor)
/// ```
class ResolvedCoachMark {
  /// Creates a [ResolvedCoachMark].
  const ResolvedCoachMark({
    required this.panelStyle,
    required this.stepLabelTextStyle,
    required this.titleTextStyle,
    required this.descriptionTextStyle,
    required this.textGap,
    required this.actionsLead,
    required this.actionsMaxWidth,
    required this.actionsPadding,
    required this.actionsGap,
    required this.arrowWidth,
    required this.arrowDepth,
    required this.arrowColor,
    required this.arrowBorderColor,
    required this.arrowBorderWidth,
    required this.cardBorderRadius,
  });

  /// Nested [CorePopupStyle] forwarded raw to the card's `Popup`, which
  /// scales it itself.
  final CorePopupStyle panelStyle;

  /// Step-label [TextStyle].
  final TextStyle stepLabelTextStyle;

  /// Title [TextStyle].
  final TextStyle titleTextStyle;

  /// Description [TextStyle].
  final TextStyle descriptionTextStyle;

  /// Gap between the texts (density and scaling pre-applied).
  final double textGap;

  /// Gap between the texts and the actions — under them, or beside them while
  /// collapsed (density and scaling pre-applied).
  final double actionsLead;

  /// Widest the actions may be. Unbounded under the texts; beside them, two
  /// thirds of the line, so a long label cannot push the title out.
  final double actionsMaxWidth;

  /// Insets around the actions row (density and scaling pre-applied).
  final EdgeInsetsGeometry actionsPadding;

  /// Gap between the two actions and between their lines once wrapped
  /// (density and scaling pre-applied).
  final double actionsGap;

  /// Length of the arrow's base (scaling pre-applied).
  final double arrowWidth;

  /// Reach of the arrow out of the card (scaling pre-applied).
  final double arrowDepth;

  /// Arrow fill — the card's own, material included.
  final Color arrowColor;

  /// Arrow outline — the card's own border colour.
  final Color arrowBorderColor;

  /// Arrow outline width — the card's own; `0` draws none.
  final double arrowBorderWidth;

  /// The card's corners, which the arrow keeps clear of.
  final BorderRadius cardBorderRadius;
}

/// Paint-ready resolver output for Flutter `CoachMarkSpotlight`.
class ResolvedCoachMarkSpotlight {
  /// Creates a [ResolvedCoachMarkSpotlight].
  const ResolvedCoachMarkSpotlight({
    required this.barrierColor,
    required this.targetPadding,
    required this.borderRadius,
    required this.ringColor,
    required this.ringWidth,
  });

  /// Dim colour, opacity applied.
  final Color barrierColor;

  /// Clear space around the target (scaling pre-applied).
  final double targetPadding;

  /// Corner radius of the clear area.
  final BorderRadius borderRadius;

  /// Ring colour.
  final Color ringColor;

  /// Ring width.
  final double ringWidth;
}

// ═══════════════════════════════════════════════════
// Resolvers — entry points
// ═══════════════════════════════════════════════════

/// Resolves [ResolvedCoachMark] for the given [context].
///
/// Merge chain:
///
/// ```text
/// CoreCoachMarkStyle.default*
///   → theme.coreComponentTheme.coachMark.style
///   → coachMarkStyle
/// ```
ResolvedCoachMark resolveCoachMark(
  BuildContext context, {
  bool expanded = true,
  CoreCoachMarkStyle? coachMarkStyle,
}) {
  final theme = Theme.of(context);
  final scaling = theme.scaling;

  // ─── Merge chain ──────────────────────────────────────
  final merged = resolveStyleChain(const CoreCoachMarkStyle(), [
    theme.coreComponentTheme?.coachMark?.style,
    coachMarkStyle,
  ]);

  // ─── Stage 1 — RESOLVE ────────────────────────────────
  final panelStyle = CoreCoachMarkStyle.defaultPanelStyle.merge(
    merged.panelStyle,
  );
  final actionsGapStyle = CoreCoachMarkStyle.defaultActionsGapStyle.merge(
    merged.actionsGapStyle,
  );

  final titleStyle = expanded
      ? CoreCoachMarkStyle.defaultTitleStyle.merge(merged.titleStyle)
      : CoreCoachMarkStyle.defaultCollapsedTitleStyle.merge(
          merged.collapsedTitleStyle,
        );
  final collapsedTextGapStyle = CoreCoachMarkStyle.defaultCollapsedTextGapStyle
      .merge(merged.collapsedTextGapStyle);
  final collapsedActionGapStyle = CoreCoachMarkStyle
      .defaultCollapsedActionGapStyle
      .merge(merged.collapsedActionGapStyle);

  // The arrow is one shape with the card, so its paint is read off the card's
  // own resolver — a popup theme or a surface style that changes the card
  // changes the arrow with it.
  final panel = resolvePopup(context, popupStyle: panelStyle);

  // ─── Stage 2 — EMIT ───────────────────────────────────
  return ResolvedCoachMark(
    panelStyle: panelStyle,
    stepLabelTextStyle: CoreCoachMarkStyle.defaultStepLabelStyle
        .merge(merged.stepLabelStyle)
        .toValue(theme: theme),
    titleTextStyle: titleStyle.toValue(theme: theme),
    descriptionTextStyle: CoreCoachMarkStyle.defaultDescriptionStyle
        .merge(merged.descriptionStyle)
        .toValue(theme: theme),
    textGap: expanded
        ? panel.spacing
        : theme.geometry.space(collapsedTextGapStyle.size!) * scaling,
    actionsLead: expanded
        ? panel.spacing
        : theme.geometry.space(collapsedActionGapStyle.size!) * scaling,
    actionsMaxWidth: expanded
        ? double.infinity
        : (panel.maxWidth - panel.padding.horizontal) * 2 / 3,
    // Beside the texts there is no line above the actions to keep away from.
    actionsPadding: expanded
        ? (merged.actionsPadding ?? CoreCoachMarkStyle.defaultActionsPadding)
                  .toGeometry(geometry: theme.geometry) *
              scaling
        : EdgeInsets.zero,
    actionsGap: theme.geometry.space(actionsGapStyle.size!) * scaling,
    arrowWidth:
        (merged.arrowWidth ?? CoreCoachMarkStyle.defaultArrowWidth) * scaling,
    arrowDepth:
        (merged.arrowDepth ?? CoreCoachMarkStyle.defaultArrowDepth) * scaling,
    arrowColor: panel.backgroundColor,
    arrowBorderColor: panel.borderColor,
    arrowBorderWidth: panel.borderWidth,
    cardBorderRadius: panel.borderRadius,
  );
}

/// Resolves [ResolvedCoachMarkSpotlight] for the given [context].
///
/// Merge chain:
///
/// ```text
/// CoreCoachMarkSpotlightStyle.default*
///   → theme.coreComponentTheme.coachMark.spotlightStyle
///   → spotlightStyle
/// ```
ResolvedCoachMarkSpotlight resolveCoachMarkSpotlight(
  BuildContext context, {
  CoreCoachMarkSpotlightStyle? spotlightStyle,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final scaling = theme.scaling;

  // ─── Merge chain ──────────────────────────────────────
  final merged = resolveStyleChain(const CoreCoachMarkSpotlightStyle(), [
    theme.coreComponentTheme?.coachMark?.spotlightStyle,
    spotlightStyle,
  ]);

  final barrierColor =
      (merged.barrierColor ?? CoreCoachMarkSpotlightStyle.defaultBarrierColor)
          .scaleAlpha(
            merged.barrierOpacity ??
                CoreCoachMarkSpotlightStyle.defaultBarrierOpacity,
          );

  return ResolvedCoachMarkSpotlight(
    barrierColor: scheme.resolve(barrierColor).toValue(),
    targetPadding:
        (merged.targetPadding ??
            CoreCoachMarkSpotlightStyle.defaultTargetPadding) *
        scaling,
    borderRadius:
        (merged.borderRadius ?? CoreCoachMarkSpotlightStyle.defaultBorderRadius)
            .toValue(geometry: theme.geometry),
    ringColor: scheme
        .resolve(
          merged.ringColor ?? CoreCoachMarkSpotlightStyle.defaultRingColor,
        )
        .toValue(),
    ringWidth: theme.geometry.stroke(
      merged.ringWidth ?? CoreCoachMarkSpotlightStyle.defaultRingWidth,
      scaling: scaling,
    ),
  );
}

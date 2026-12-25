/// Per-instance style for `CoachMark`.
library;

import 'package:coui_core/src/color/core_color.dart';
import 'package:coui_core/src/component/contracts/gap/gap_style.dart';
import 'package:coui_core/src/component/contracts/popup/popup_style.dart';
import 'package:coui_core/src/component/core_style.dart';
import 'package:coui_core/src/shape/border_radius.dart';
import 'package:coui_core/src/shape/radius_scale.dart';
import 'package:coui_core/src/size/layout.dart';
import 'package:coui_core/src/spacing/edge_insets.dart';
import 'package:coui_core/src/spacing/spacing.dart';
import 'package:coui_core/src/typography/core_text_style_token.dart';
import 'package:coui_core/src/typography/text_style_token.dart';
import 'package:meta/meta.dart';

/// Immutable style describing how a `CoachMark` card should render.
///
/// The card box is a composed `Popup`, so its fill, border, radius, padding,
/// shadow and width live in the nested [panelStyle]; this style adds the
/// three text roles, the actions row, the collapsed row and the arrow.
///
/// Which edge the arrow is on, and where along it, are widget parameters —
/// they say where the target is, not how the card looks.
@immutable
class CoreCoachMarkStyle implements CoreStyle<CoreCoachMarkStyle> {
  /// Creates a [CoreCoachMarkStyle].
  const CoreCoachMarkStyle({
    this.panelStyle,
    this.stepLabelStyle,
    this.titleStyle,
    this.descriptionStyle,
    this.actionsPadding,
    this.actionsGapStyle,
    this.collapsedTitleStyle,
    this.collapsedTextGapStyle,
    this.collapsedActionGapStyle,
    this.arrowWidth,
    this.arrowDepth,
  });

  // ─── Design-system defaults ──

  /// Default card box — 320 wide so the card keeps its width from one stop to
  /// the next (a narrower parent still wins), 18 above and below, 20 at the
  /// sides, 14 corners, 8 between its lines, no border. It takes the rest
  /// from `CorePopupStyle`.
  ///
  /// The shadow is the floating-panel geometry drawn stronger: the card
  /// usually sits on a dimmed page, where the regular strength disappears.
  static const CorePopupStyle defaultPanelStyle = CorePopupStyle(
    padding: CoreEdgeInsets.symmetric(
      vertical: CoreSpace.space18,
      horizontal: CoreSpace.space20,
    ),
    borderRadius: CoreBorderRadius.all(CoreRadius.radius14),
    borderWidth: 0,
    boxShadow: [
      (
        offsetX: 0,
        offsetY: 8,
        blurRadius: 24,
        spreadRadius: 0,
        opacity: 0.18,
        inset: false,
      ),
    ],
    minWidth: CoreLayout.layout320,
    maxWidth: CoreLayout.layout320,
    spacing: CoreSpace.space8,
  );

  /// Default step-label typography — the `labelMedium` role in the primary
  /// colour.
  static const CoreTextStyle defaultStepLabelStyle = CoreTextStyle.token(
    CoreTextStyles.labelMedium,
    color: CoreColor.primary,
  );

  /// Default title typography — the `titleMedium` role.
  static const CoreTextStyle defaultTitleStyle = CoreTextStyle.token(
    CoreTextStyles.titleMedium,
    color: CoreColor.onSurface,
  );

  /// Default description typography — the `bodyMedium` role in the second
  /// text tier.
  static const CoreTextStyle defaultDescriptionStyle = CoreTextStyle.token(
    CoreTextStyles.bodyMedium,
    color: CoreColor.onSurfaceVariant,
  );

  /// Default space around the actions row — 8 above it, which with the card's
  /// line gap sets the actions 16 apart from the text.
  static const CoreEdgeInsets defaultActionsPadding = CoreEdgeInsets.only(
    top: CoreSpace.space8,
  );

  /// Default gap kept between the two actions.
  static const CoreGapStyle defaultActionsGapStyle = CoreGapStyle(
    size: CoreSpace.space8,
  );

  /// Default title typography while collapsed — the `labelLarge` role, a step
  /// quieter than [defaultTitleStyle].
  static const CoreTextStyle defaultCollapsedTitleStyle = CoreTextStyle.token(
    CoreTextStyles.labelLarge,
    color: CoreColor.onSurface,
  );

  /// Default gap between the step label and the title while collapsed.
  static const CoreGapStyle defaultCollapsedTextGapStyle = CoreGapStyle(
    size: CoreSpace.space2,
  );

  /// Default gap between the texts and the action beside them while
  /// collapsed.
  static const CoreGapStyle defaultCollapsedActionGapStyle = CoreGapStyle(
    size: CoreSpace.space12,
  );

  /// Default length of the arrow's base (logical px).
  static const double defaultArrowWidth = CoreSpace.space20;

  /// Default reach of the arrow out of the card's edge (logical px).
  static const double defaultArrowDepth = CoreSpace.space10;

  // ─── Fields ──

  /// The card itself — a composed `Popup`: fill, border, radius, padding,
  /// shadow, width band, and the gap between its lines (`spacing`). The arrow
  /// is painted in the same fill and border. Merged on top of
  /// [defaultPanelStyle].
  final CorePopupStyle? panelStyle;

  /// Step-label typography and colour. Merged on top of
  /// [defaultStepLabelStyle].
  final CoreTextStyle? stepLabelStyle;

  /// Title typography and colour. Merged on top of [defaultTitleStyle].
  final CoreTextStyle? titleStyle;

  /// Description typography and colour. Merged on top of
  /// [defaultDescriptionStyle].
  final CoreTextStyle? descriptionStyle;

  /// Space around the actions row, on top of the card's own line gap. Falls
  /// back to [defaultActionsPadding].
  final CoreEdgeInsets? actionsPadding;

  /// Gap kept between the two actions, and between their lines once they
  /// wrap. Merged on top of [defaultActionsGapStyle].
  final CoreGapStyle? actionsGapStyle;

  /// Title typography and colour while the card is collapsed. Merged on top
  /// of [defaultCollapsedTitleStyle]; [titleStyle] does not reach it.
  final CoreTextStyle? collapsedTitleStyle;

  /// Gap between the step label and the title while the card is collapsed.
  /// Merged on top of [defaultCollapsedTextGapStyle].
  final CoreGapStyle? collapsedTextGapStyle;

  /// Gap between the texts and the action beside them while the card is
  /// collapsed. Merged on top of [defaultCollapsedActionGapStyle].
  final CoreGapStyle? collapsedActionGapStyle;

  /// Length of the arrow's base along the edge (logical px). Falls back to
  /// [defaultArrowWidth].
  final double? arrowWidth;

  /// How far the arrow reaches out of the edge (logical px). Falls back to
  /// [defaultArrowDepth].
  final double? arrowDepth;

  /// Returns a copy of this style with non-null fields from [other]
  /// overriding the matching fields here. Nested slots merge field by
  /// field.
  @override
  CoreCoachMarkStyle merge(CoreCoachMarkStyle? other) {
    if (other == null) return this;
    return CoreCoachMarkStyle(
      panelStyle: panelStyle?.merge(other.panelStyle) ?? other.panelStyle,
      stepLabelStyle:
          stepLabelStyle?.merge(other.stepLabelStyle) ?? other.stepLabelStyle,
      titleStyle: titleStyle?.merge(other.titleStyle) ?? other.titleStyle,
      descriptionStyle:
          descriptionStyle?.merge(other.descriptionStyle) ??
          other.descriptionStyle,
      actionsPadding: other.actionsPadding ?? actionsPadding,
      actionsGapStyle:
          actionsGapStyle?.merge(other.actionsGapStyle) ??
          other.actionsGapStyle,
      collapsedTitleStyle:
          collapsedTitleStyle?.merge(other.collapsedTitleStyle) ??
          other.collapsedTitleStyle,
      collapsedTextGapStyle:
          collapsedTextGapStyle?.merge(other.collapsedTextGapStyle) ??
          other.collapsedTextGapStyle,
      collapsedActionGapStyle:
          collapsedActionGapStyle?.merge(other.collapsedActionGapStyle) ??
          other.collapsedActionGapStyle,
      arrowWidth: other.arrowWidth ?? arrowWidth,
      arrowDepth: other.arrowDepth ?? arrowDepth,
    );
  }

  /// Returns a copy of this style with the supplied non-null fields
  /// overridden.
  CoreCoachMarkStyle copyWith({
    CorePopupStyle? panelStyle,
    CoreTextStyle? stepLabelStyle,
    CoreTextStyle? titleStyle,
    CoreTextStyle? descriptionStyle,
    CoreEdgeInsets? actionsPadding,
    CoreGapStyle? actionsGapStyle,
    CoreTextStyle? collapsedTitleStyle,
    CoreGapStyle? collapsedTextGapStyle,
    CoreGapStyle? collapsedActionGapStyle,
    double? arrowWidth,
    double? arrowDepth,
  }) {
    return CoreCoachMarkStyle(
      panelStyle: panelStyle ?? this.panelStyle,
      stepLabelStyle: stepLabelStyle ?? this.stepLabelStyle,
      titleStyle: titleStyle ?? this.titleStyle,
      descriptionStyle: descriptionStyle ?? this.descriptionStyle,
      actionsPadding: actionsPadding ?? this.actionsPadding,
      actionsGapStyle: actionsGapStyle ?? this.actionsGapStyle,
      collapsedTitleStyle: collapsedTitleStyle ?? this.collapsedTitleStyle,
      collapsedTextGapStyle:
          collapsedTextGapStyle ?? this.collapsedTextGapStyle,
      collapsedActionGapStyle:
          collapsedActionGapStyle ?? this.collapsedActionGapStyle,
      arrowWidth: arrowWidth ?? this.arrowWidth,
      arrowDepth: arrowDepth ?? this.arrowDepth,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoreCoachMarkStyle &&
          runtimeType == other.runtimeType &&
          panelStyle == other.panelStyle &&
          stepLabelStyle == other.stepLabelStyle &&
          titleStyle == other.titleStyle &&
          descriptionStyle == other.descriptionStyle &&
          actionsPadding == other.actionsPadding &&
          actionsGapStyle == other.actionsGapStyle &&
          collapsedTitleStyle == other.collapsedTitleStyle &&
          collapsedTextGapStyle == other.collapsedTextGapStyle &&
          collapsedActionGapStyle == other.collapsedActionGapStyle &&
          arrowWidth == other.arrowWidth &&
          arrowDepth == other.arrowDepth;

  @override
  int get hashCode => Object.hash(
    panelStyle,
    stepLabelStyle,
    titleStyle,
    descriptionStyle,
    actionsPadding,
    actionsGapStyle,
    collapsedTitleStyle,
    collapsedTextGapStyle,
    collapsedActionGapStyle,
    arrowWidth,
    arrowDepth,
  );
}

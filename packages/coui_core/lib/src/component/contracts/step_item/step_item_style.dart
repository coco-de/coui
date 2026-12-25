/// Per-instance style for `StepItem`.
library;

import 'package:coui_core/src/color/core_color.dart';
import 'package:coui_core/src/component/contracts/gap/gap_style.dart';
import 'package:coui_core/src/component/contracts/icon/icon_style.dart';
import 'package:coui_core/src/component/contracts/outlined_container/outlined_container_style.dart';
import 'package:coui_core/src/component/contracts/step_item/step_item_variant.dart';
import 'package:coui_core/src/component/contracts/steps/step_status.dart';
import 'package:coui_core/src/component/core_style.dart';
import 'package:coui_core/src/shape/border_radius.dart';
import 'package:coui_core/src/shape/radius_role.dart';
import 'package:coui_core/src/shape/radius_scale.dart';
import 'package:coui_core/src/shape/stroke_width.dart';
import 'package:coui_core/src/size/icon_size.dart';
import 'package:coui_core/src/size/size.dart';
import 'package:coui_core/src/spacing/edge_insets.dart';
import 'package:coui_core/src/spacing/spacing.dart';
import 'package:coui_core/src/typography/core_text_style_token.dart';
import 'package:coui_core/src/typography/text_style_token.dart';
import 'package:meta/meta.dart';

/// Immutable style describing how a `StepItem` should render.
///
/// The row's geometry and type roles are status-independent `static const`
/// defaults; what a status changes — the colours of the glyph, the title
/// and the trailing note — is one row of [defaultsByStatus]. Flutter and
/// Web read both from here.
///
/// **The status and the variant live on the widget, not on this style.** To
/// draw a failed step pass `status:`; this style only describes chrome.
///
/// ```text
/// CoreStepItemStyle.default* + defaultsByVariant[variant]
///     + defaultsByStatus[status] (+ cardDefaultsByStatus[status])
///   → CoreStepItemTheme.style                      // 프로젝트 공통
///   → CoreStepItemTheme.variantStyles[variant]
///   → CoreStepItemTheme.statusStyles[status]
///   → parent slot (CoreStepsStyle.stepItemStyle)
///   → widget.stepItemStyle                         // 인스턴스별
/// ```
@immutable
class CoreStepItemStyle implements CoreStyle<CoreStepItemStyle> {
  /// Creates a [CoreStepItemStyle].
  const CoreStepItemStyle({
    this.minHeight,
    this.padding,
    this.iconTitleGapStyle,
    this.titleTrailingGapStyle,
    this.iconStyle,
    this.titleStyle,
    this.trailingStyle,
    this.titleDescriptionGapStyle,
    this.descriptionStyle,
    this.containerStyle,
    this.indicatorStyle,
    this.indicatorLabelStyle,
    this.indicatorIconStyle,
  });

  /// The defaults a row of [variant] and [status] starts from — the one place
  /// the variant and status rows are layered, so the two platforms cannot
  /// layer them differently.
  factory CoreStepItemStyle.defaultsFor({
    required CoreStepItemVariant variant,
    required CoreStepStatus status,
  }) {
    final base = const CoreStepItemStyle(
      minHeight: defaultMinHeight,
      padding: defaultPadding,
      iconTitleGapStyle: defaultIconTitleGapStyle,
      titleTrailingGapStyle: defaultTitleTrailingGapStyle,
      iconStyle: defaultIconStyle,
      titleStyle: defaultTitleStyle,
      trailingStyle: defaultTrailingStyle,
      titleDescriptionGapStyle: defaultTitleDescriptionGapStyle,
      descriptionStyle: defaultDescriptionStyle,
      indicatorStyle: defaultIndicatorStyle,
      indicatorLabelStyle: defaultIndicatorLabelStyle,
      indicatorIconStyle: defaultIndicatorIconStyle,
    ).merge(defaultsByVariant[variant]).merge(defaultsByStatus[status]);

    return variant == CoreStepItemVariant.card
        ? base.merge(cardDefaultsByStatus[status])
        : base;
  }

  // ─── Design-system defaults (status-independent) ──

  /// Default minimum row height — 32 logical px. The row's own height, not
  /// a rung of the control ladder (a step row is not a control), so the
  /// density axis does not move it; its padding and gap do.
  ///
  /// 6 + 19.6 + 6 = 31.6: the vertical padding around one `labelLarge`
  /// line fits inside it, so one-line rows stack at exactly this pitch.
  static const double defaultMinHeight = CoreSize.size32;

  /// Default content insets — 6 above and below, none at the sides. The
  /// row lines up flush with whatever hosts it (a card's padding, a page
  /// column).
  static const CoreEdgeInsets defaultPadding = CoreEdgeInsets.symmetric(
    vertical: CoreSpace.space6,
  );

  /// Default gap between the status glyph and the title.
  static const CoreGapStyle defaultIconTitleGapStyle = CoreGapStyle(
    size: CoreSpace.space10,
  );

  /// Default gap kept between the title's end and the trailing note — the
  /// same 10 as the glyph gap, so the row has one rhythm and a title cut
  /// with an ellipsis never touches the note.
  static const CoreGapStyle defaultTitleTrailingGapStyle = CoreGapStyle(
    size: CoreSpace.space10,
  );

  /// Default status-glyph style — 16 logical px. The colour is the status
  /// row's ([defaultsByStatus]); the stroke is the icon rule's for 16
  /// (`CoreIconStroke`), not this style's.
  static const CoreIconStyle defaultIconStyle = CoreIconStyle(
    size: CoreIconSize.size16,
  );

  /// Default title typography — the `labelLarge` role (14 / 500 / 1.4).
  /// The colour is the status row's.
  static const CoreTextStyle defaultTitleStyle = CoreTextStyle.token(
    CoreTextStyles.labelLarge,
  );

  /// Default trailing-note typography — the `labelSmall` role
  /// (12 / 500 / 1.4). The colour is the status row's.
  static const CoreTextStyle defaultTrailingStyle = CoreTextStyle.token(
    CoreTextStyles.labelSmall,
  );

  /// Default gap between the title and the description under it.
  static const CoreGapStyle defaultTitleDescriptionGapStyle = CoreGapStyle(
    size: CoreSpace.space2,
  );

  /// Default description typography — the `bodySmall` role in
  /// `onSurfaceVariant`, the tone `Steps` gives a step's description. One
  /// tone on every status and on the current step's tinted card.
  static const CoreTextStyle defaultDescriptionStyle = CoreTextStyle.token(
    CoreTextStyles.bodySmall,
    color: CoreColor.onSurfaceVariant,
  );

  /// Default circle a `stepNumber` is drawn in — 28 across, the diameter of
  /// a `Steps` indicator. The fill is the status row's
  /// ([defaultsByStatus]).
  static const CoreOutlinedContainerStyle defaultIndicatorStyle =
      CoreOutlinedContainerStyle(
        width: CoreSize.size28,
        height: CoreSize.size28,
        borderRadius: CoreBorderRadius.all(CoreRadius.radius9999),
        borderWidth: 0,
        boxShadow: [],
      );

  /// Default number typography — the `labelMedium` role. The colour is the
  /// status row's.
  static const CoreTextStyle defaultIndicatorLabelStyle = CoreTextStyle.token(
    CoreTextStyles.labelMedium,
  );

  /// Default style of the mark a done or failed step draws in the circle —
  /// 16 logical px. The colour is the status row's.
  static const CoreIconStyle defaultIndicatorIconStyle = CoreIconStyle(
    size: CoreIconSize.size16,
  );

  // ─── Variant-keyed defaults ──

  /// What each variant changes in the geometry. The bare row changes
  /// nothing; the card states its own insets, a wider gap after the glyph or
  /// the circle, and the box around the row.
  static const Map<CoreStepItemVariant, CoreStepItemStyle> defaultsByVariant = {
    CoreStepItemVariant.row: CoreStepItemStyle(),
    CoreStepItemVariant.card: CoreStepItemStyle(
      padding: CoreEdgeInsets.symmetric(
        vertical: CoreSpace.space12,
        horizontal: CoreSpace.space16,
      ),
      iconTitleGapStyle: CoreGapStyle(size: CoreSpace.space12),
      containerStyle: CoreOutlinedContainerStyle(
        backgroundColor: CoreColor.surface,
        borderColor: CoreColor.outlineVariant,
        borderRadius: CoreBorderRadius.all(CoreRadiusRole.panel),
        borderWidth: CoreStrokeWidth.stroke1,
        boxShadow: [],
      ),
    ),
  };

  // ─── Status-keyed defaults ──

  /// What each status paints — the glyph, the title and the trailing note.
  ///
  /// The glyph carries the status's colour; the title stays `onSurface`
  /// except on a step not reached yet, which steps back to
  /// `onSurfaceVariant`; the trailing note is the third text tier
  /// (`onSurfaceSubtle`) except on a failed step, where it is the reason
  /// the step failed and reads in `onErrorContainer` — the error family's
  /// text ink, which clears 4.5:1 on a card face where `error` itself does
  /// not.
  ///
  /// The circle of a numbered step is filled in the same status colour, with
  /// the number or the mark in that colour's own ink; a step not reached yet
  /// is a neutral circle.
  ///
  /// The value type is [CoreStepItemStyle] itself, so each row's fields
  /// are the very slots a caller overrides.
  static const Map<CoreStepStatus, CoreStepItemStyle> defaultsByStatus = {
    CoreStepStatus.done: CoreStepItemStyle(
      iconStyle: CoreIconStyle(color: CoreColor.success),
      titleStyle: CoreTextStyle(color: CoreColor.onSurface),
      trailingStyle: CoreTextStyle(
        color: CoreColor.onSurfaceSubtle,
      ),
      indicatorStyle: CoreOutlinedContainerStyle(
        backgroundColor: CoreColor.success,
      ),
      indicatorLabelStyle: CoreTextStyle(
        color: CoreColor.onSuccess,
      ),
      indicatorIconStyle: CoreIconStyle(
        color: CoreColor.onSuccess,
      ),
    ),
    CoreStepStatus.current: CoreStepItemStyle(
      iconStyle: CoreIconStyle(color: CoreColor.primary),
      titleStyle: CoreTextStyle(color: CoreColor.onSurface),
      trailingStyle: CoreTextStyle(
        color: CoreColor.onSurfaceSubtle,
      ),
      indicatorStyle: CoreOutlinedContainerStyle(
        backgroundColor: CoreColor.primary,
      ),
      indicatorLabelStyle: CoreTextStyle(
        color: CoreColor.onPrimary,
      ),
      indicatorIconStyle: CoreIconStyle(
        color: CoreColor.onPrimary,
      ),
    ),
    CoreStepStatus.todo: CoreStepItemStyle(
      iconStyle: CoreIconStyle(
        color: CoreColor.onSurfaceSubtle,
      ),
      titleStyle: CoreTextStyle(
        color: CoreColor.onSurfaceVariant,
      ),
      trailingStyle: CoreTextStyle(
        color: CoreColor.onSurfaceSubtle,
      ),
      indicatorStyle: CoreOutlinedContainerStyle(
        backgroundColor: CoreColor.surfaceContainerHigh,
      ),
      indicatorLabelStyle: CoreTextStyle(
        color: CoreColor.onSurfaceVariant,
      ),
      indicatorIconStyle: CoreIconStyle(
        color: CoreColor.onSurfaceVariant,
      ),
    ),
    CoreStepStatus.failed: CoreStepItemStyle(
      iconStyle: CoreIconStyle(color: CoreColor.error),
      titleStyle: CoreTextStyle(color: CoreColor.onSurface),
      trailingStyle: CoreTextStyle(
        color: CoreColor.onErrorContainer,
      ),
      indicatorStyle: CoreOutlinedContainerStyle(
        backgroundColor: CoreColor.error,
      ),
      indicatorLabelStyle: CoreTextStyle(
        color: CoreColor.onError,
      ),
      indicatorIconStyle: CoreIconStyle(
        color: CoreColor.onError,
      ),
    ),
  };

  /// What a status changes on top of [defaultsByStatus] when the row is a
  /// card. Only the current step differs: its card takes the primary
  /// container and a primary border, and its trailing note reads in that
  /// container's ink.
  static const Map<CoreStepStatus, CoreStepItemStyle> cardDefaultsByStatus = {
    CoreStepStatus.current: CoreStepItemStyle(
      containerStyle: CoreOutlinedContainerStyle(
        backgroundColor: CoreColor.primaryContainer,
        borderColor: CoreColor.primary,
      ),
      trailingStyle: CoreTextStyle(
        color: CoreColor.onPrimaryContainer,
      ),
    ),
  };

  // ─── Fields ──

  /// Minimum row height (logical px). Falls back to [defaultMinHeight].
  final double? minHeight;

  /// Content insets. Falls back to [defaultPadding].
  final CoreEdgeInsets? padding;

  /// Gap between the glyph and the title. Merged on top of
  /// [defaultIconTitleGapStyle].
  final CoreGapStyle? iconTitleGapStyle;

  /// Gap between the title and the trailing note. Merged on top of
  /// [defaultTitleTrailingGapStyle].
  final CoreGapStyle? titleTrailingGapStyle;

  /// Style of the status glyph — size and colour. Merged on top of
  /// [defaultIconStyle] and the status row.
  final CoreIconStyle? iconStyle;

  /// Title typography and colour. Merged on top of [defaultTitleStyle]
  /// and the status row.
  final CoreTextStyle? titleStyle;

  /// Trailing-note typography and colour. Merged on top of
  /// [defaultTrailingStyle] and the status row.
  final CoreTextStyle? trailingStyle;

  /// Gap between the title and the description. Merged on top of
  /// [defaultTitleDescriptionGapStyle].
  final CoreGapStyle? titleDescriptionGapStyle;

  /// Description typography and colour. Merged on top of
  /// [defaultDescriptionStyle].
  final CoreTextStyle? descriptionStyle;

  /// The box around a `card` row — fill, border, radius. Merged on top of the
  /// card row of [defaultsByVariant]. A bare row draws no box and ignores it.
  final CoreOutlinedContainerStyle? containerStyle;

  /// The circle a `stepNumber` is drawn in — size, fill, border, radius.
  /// Merged on top of [defaultIndicatorStyle] and the status row.
  final CoreOutlinedContainerStyle? indicatorStyle;

  /// Typography and colour of the number in the circle. Merged on top of
  /// [defaultIndicatorLabelStyle] and the status row.
  final CoreTextStyle? indicatorLabelStyle;

  /// Size and colour of the check or cross in the circle. Merged on top of
  /// [defaultIndicatorIconStyle] and the status row.
  final CoreIconStyle? indicatorIconStyle;

  /// Returns a copy of this style with non-null fields from [other]
  /// overriding the matching fields here. Nested slots merge field by
  /// field.
  @override
  CoreStepItemStyle merge(CoreStepItemStyle? other) {
    if (other == null) return this;
    return CoreStepItemStyle(
      minHeight: other.minHeight ?? minHeight,
      padding: other.padding ?? padding,
      iconTitleGapStyle:
          iconTitleGapStyle?.merge(other.iconTitleGapStyle) ??
          other.iconTitleGapStyle,
      titleTrailingGapStyle:
          titleTrailingGapStyle?.merge(other.titleTrailingGapStyle) ??
          other.titleTrailingGapStyle,
      iconStyle: iconStyle?.merge(other.iconStyle) ?? other.iconStyle,
      titleStyle: titleStyle?.merge(other.titleStyle) ?? other.titleStyle,
      trailingStyle:
          trailingStyle?.merge(other.trailingStyle) ?? other.trailingStyle,
      titleDescriptionGapStyle:
          titleDescriptionGapStyle?.merge(other.titleDescriptionGapStyle) ??
          other.titleDescriptionGapStyle,
      descriptionStyle:
          descriptionStyle?.merge(other.descriptionStyle) ??
          other.descriptionStyle,
      containerStyle:
          containerStyle?.merge(other.containerStyle) ?? other.containerStyle,
      indicatorStyle:
          indicatorStyle?.merge(other.indicatorStyle) ?? other.indicatorStyle,
      indicatorLabelStyle:
          indicatorLabelStyle?.merge(other.indicatorLabelStyle) ??
          other.indicatorLabelStyle,
      indicatorIconStyle:
          indicatorIconStyle?.merge(other.indicatorIconStyle) ??
          other.indicatorIconStyle,
    );
  }

  /// Returns a copy of this style with the supplied non-null fields
  /// overridden.
  CoreStepItemStyle copyWith({
    double? minHeight,
    CoreEdgeInsets? padding,
    CoreGapStyle? iconTitleGapStyle,
    CoreGapStyle? titleTrailingGapStyle,
    CoreIconStyle? iconStyle,
    CoreTextStyle? titleStyle,
    CoreTextStyle? trailingStyle,
    CoreGapStyle? titleDescriptionGapStyle,
    CoreTextStyle? descriptionStyle,
    CoreOutlinedContainerStyle? containerStyle,
    CoreOutlinedContainerStyle? indicatorStyle,
    CoreTextStyle? indicatorLabelStyle,
    CoreIconStyle? indicatorIconStyle,
  }) {
    return CoreStepItemStyle(
      minHeight: minHeight ?? this.minHeight,
      padding: padding ?? this.padding,
      iconTitleGapStyle: iconTitleGapStyle ?? this.iconTitleGapStyle,
      titleTrailingGapStyle:
          titleTrailingGapStyle ?? this.titleTrailingGapStyle,
      iconStyle: iconStyle ?? this.iconStyle,
      titleStyle: titleStyle ?? this.titleStyle,
      trailingStyle: trailingStyle ?? this.trailingStyle,
      titleDescriptionGapStyle:
          titleDescriptionGapStyle ?? this.titleDescriptionGapStyle,
      descriptionStyle: descriptionStyle ?? this.descriptionStyle,
      containerStyle: containerStyle ?? this.containerStyle,
      indicatorStyle: indicatorStyle ?? this.indicatorStyle,
      indicatorLabelStyle: indicatorLabelStyle ?? this.indicatorLabelStyle,
      indicatorIconStyle: indicatorIconStyle ?? this.indicatorIconStyle,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoreStepItemStyle &&
          runtimeType == other.runtimeType &&
          minHeight == other.minHeight &&
          padding == other.padding &&
          iconTitleGapStyle == other.iconTitleGapStyle &&
          titleTrailingGapStyle == other.titleTrailingGapStyle &&
          iconStyle == other.iconStyle &&
          titleStyle == other.titleStyle &&
          trailingStyle == other.trailingStyle &&
          titleDescriptionGapStyle == other.titleDescriptionGapStyle &&
          descriptionStyle == other.descriptionStyle &&
          containerStyle == other.containerStyle &&
          indicatorStyle == other.indicatorStyle &&
          indicatorLabelStyle == other.indicatorLabelStyle &&
          indicatorIconStyle == other.indicatorIconStyle;

  @override
  int get hashCode => Object.hash(
    minHeight,
    padding,
    iconTitleGapStyle,
    titleTrailingGapStyle,
    iconStyle,
    titleStyle,
    trailingStyle,
    titleDescriptionGapStyle,
    descriptionStyle,
    containerStyle,
    indicatorStyle,
    indicatorLabelStyle,
    indicatorIconStyle,
  );
}

/// Per-instance style for `CoachMarkSpotlight`.
library;

import 'package:coui_core/src/color/core_color.dart';
import 'package:coui_core/src/component/contracts/dialog/dialog_style.dart';
import 'package:coui_core/src/component/core_style.dart';
import 'package:coui_core/src/shape/border_radius.dart';
import 'package:coui_core/src/shape/radius_role.dart';
import 'package:coui_core/src/shape/stroke_width.dart';
import 'package:meta/meta.dart';

/// Immutable style describing the dim and the ring a `CoachMarkSpotlight`
/// draws.
@immutable
class CoreCoachMarkSpotlightStyle
    implements CoreStyle<CoreCoachMarkSpotlightStyle> {
  /// Creates a [CoreCoachMarkSpotlightStyle].
  const CoreCoachMarkSpotlightStyle({
    this.barrierColor,
    this.barrierOpacity,
    this.targetPadding,
    this.borderRadius,
    this.ringColor,
    this.ringWidth,
  });

  // ─── Design-system defaults ──

  /// Default dim colour — the one a `Dialog` lays over the page.
  static const CoreColor defaultBarrierColor =
      CoreDialogStyle.defaultBarrierColor;

  /// Default dim strength — the one a `Dialog` uses.
  static const double defaultBarrierOpacity =
      CoreDialogStyle.defaultBarrierOpacity;

  /// Default clear space around the target — none; the ring hugs it.
  static const double defaultTargetPadding = 0;

  /// Default corner radius of the clear area — the panel role (12).
  static const CoreBorderRadius defaultBorderRadius = CoreBorderRadius.all(
    CoreRadiusRole.panel,
  );

  /// Default ring colour.
  static const CoreColor defaultRingColor = CoreColor.primary;

  /// Default ring width.
  static const double defaultRingWidth = CoreStrokeWidth.stroke2;

  // ─── Fields ──

  /// Colour of the dim. Falls back to [defaultBarrierColor].
  final CoreColor? barrierColor;

  /// Strength of the dim, 0 to 1. Falls back to [defaultBarrierOpacity].
  final double? barrierOpacity;

  /// Clear space kept around the target before the ring starts (logical px).
  /// Falls back to [defaultTargetPadding].
  final double? targetPadding;

  /// Corner radius of the clear area. Match the target's own radius, plus
  /// [targetPadding]. Falls back to [defaultBorderRadius].
  final CoreBorderRadius? borderRadius;

  /// Colour of the ring around the clear area. Falls back to
  /// [defaultRingColor].
  final CoreColor? ringColor;

  /// Width of the ring (logical px), drawn outside the clear area. `0` draws
  /// no ring. Falls back to [defaultRingWidth].
  final double? ringWidth;

  /// Returns a copy of this style with non-null fields from [other]
  /// overriding the matching fields here. Nested slots merge field by
  /// field.
  @override
  CoreCoachMarkSpotlightStyle merge(CoreCoachMarkSpotlightStyle? other) {
    if (other == null) return this;
    return CoreCoachMarkSpotlightStyle(
      barrierColor: other.barrierColor ?? barrierColor,
      barrierOpacity: other.barrierOpacity ?? barrierOpacity,
      targetPadding: other.targetPadding ?? targetPadding,
      borderRadius: other.borderRadius ?? borderRadius,
      ringColor: other.ringColor ?? ringColor,
      ringWidth: other.ringWidth ?? ringWidth,
    );
  }

  /// Returns a copy of this style with the supplied non-null fields
  /// overridden.
  CoreCoachMarkSpotlightStyle copyWith({
    CoreColor? barrierColor,
    double? barrierOpacity,
    double? targetPadding,
    CoreBorderRadius? borderRadius,
    CoreColor? ringColor,
    double? ringWidth,
  }) {
    return CoreCoachMarkSpotlightStyle(
      barrierColor: barrierColor ?? this.barrierColor,
      barrierOpacity: barrierOpacity ?? this.barrierOpacity,
      targetPadding: targetPadding ?? this.targetPadding,
      borderRadius: borderRadius ?? this.borderRadius,
      ringColor: ringColor ?? this.ringColor,
      ringWidth: ringWidth ?? this.ringWidth,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoreCoachMarkSpotlightStyle &&
          runtimeType == other.runtimeType &&
          barrierColor == other.barrierColor &&
          barrierOpacity == other.barrierOpacity &&
          targetPadding == other.targetPadding &&
          borderRadius == other.borderRadius &&
          ringColor == other.ringColor &&
          ringWidth == other.ringWidth;

  @override
  int get hashCode => Object.hash(
    barrierColor,
    barrierOpacity,
    targetPadding,
    borderRadius,
    ringColor,
    ringWidth,
  );
}

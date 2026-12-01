/// Theme values shared by browser frames, device frames and code listings.
library;

import 'package:coui_core/src/color/core_color.dart';
import 'package:coui_core/src/component/core_style.dart';
import 'package:coui_core/src/shape/border_radius.dart';
import 'package:meta/meta.dart';

/// Theme overrides read by `Mockup.browser`, `Mockup.device`, and the
/// independent `MockupCode` component.
///
/// The renderer starts with its own defaults, applies `CoreMockupTheme.style`,
/// then applies the component-specific theme and instance style. An omitted
/// field keeps its component-specific default. Foldable frames read their
/// own `CoreMockupFoldableTheme.style`.
///
/// The shared [frameColor] sets the device rail. An explicit frame color on
/// an individual browser, device, or foldable frame takes precedence on that
/// frame's colored surfaces.
@immutable
class CoreMockupStyle implements CoreStyle<CoreMockupStyle> {
  /// Creates a [CoreMockupStyle].
  const CoreMockupStyle({
    this.backgroundColor,
    this.borderColor,
    this.frameColor,
    this.borderRadius,
  });

  /// Fill for the area behind the content. Browser windows and independent
  /// `MockupCode` listings default to `surfaceContainerLow`. Device screens
  /// default to `surface`.
  final CoreColor? backgroundColor;

  /// Color of the browser outline or the device rim. The browser defaults
  /// to `outlineVariant`. The device uses a hardware rim color that stays
  /// the same in light and dark themes.
  final CoreColor? borderColor;

  /// Fill of the device's outer rail. A supplied color replaces the default
  /// rail gradient with a solid fill.
  final CoreColor? frameColor;

  /// Radius of the outer corners. Defaults are `radius14` for a browser,
  /// `radius24` for a phone, `radius16` for a tablet and `radius8` for
  /// an independent `MockupCode` listing.
  final CoreBorderRadius? borderRadius;

  @override
  CoreMockupStyle merge(CoreMockupStyle? other) {
    if (other == null) return this;
    return CoreMockupStyle(
      backgroundColor: other.backgroundColor ?? backgroundColor,
      borderColor: other.borderColor ?? borderColor,
      frameColor: other.frameColor ?? frameColor,
      borderRadius: other.borderRadius ?? borderRadius,
    );
  }

  /// Returns a copy of this style with the supplied non-null fields
  /// overridden.
  CoreMockupStyle copyWith({
    CoreColor? backgroundColor,
    CoreColor? borderColor,
    CoreColor? frameColor,
    CoreBorderRadius? borderRadius,
  }) => .new(
    backgroundColor: backgroundColor ?? this.backgroundColor,
    borderColor: borderColor ?? this.borderColor,
    frameColor: frameColor ?? this.frameColor,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoreMockupStyle &&
          runtimeType == other.runtimeType &&
          backgroundColor == other.backgroundColor &&
          borderColor == other.borderColor &&
          frameColor == other.frameColor &&
          borderRadius == other.borderRadius;

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    borderColor,
    frameColor,
    borderRadius,
  );
}

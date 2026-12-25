/// Theme slot for `CoachMark`.
library;

import 'package:coui_core/src/component/contracts/coach_mark/coach_mark_spotlight_style.dart';
import 'package:coui_core/src/component/contracts/coach_mark/coach_mark_style.dart';
import 'package:meta/meta.dart';

/// Project-level theme overrides for `CoachMark` and its spotlight layer.
///
/// ```text
/// CoreCoachMarkStyle.default*
///   → CoreCoachMarkTheme.style            // 프로젝트 공통
///   → widget.coachMarkStyle
///
/// CoreCoachMarkSpotlightStyle.default*
///   → CoreCoachMarkTheme.spotlightStyle   // 프로젝트 공통
///   → widget.spotlightStyle
/// ```
@immutable
class CoreCoachMarkTheme {
  /// Creates a [CoreCoachMarkTheme].
  const CoreCoachMarkTheme({this.style, this.spotlightStyle});

  /// Chrome applied to every `CoachMark` card in the project.
  final CoreCoachMarkStyle? style;

  /// Chrome applied to every `CoachMarkSpotlight` in the project.
  final CoreCoachMarkSpotlightStyle? spotlightStyle;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoreCoachMarkTheme &&
          runtimeType == other.runtimeType &&
          style == other.style &&
          spotlightStyle == other.spotlightStyle;

  @override
  int get hashCode => Object.hash(style, spotlightStyle);
}

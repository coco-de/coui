/// Cross-platform contracts for `CoachMark` and its spotlight layer.
library;

import 'package:coui_core/src/component/callback_types.dart';
import 'package:coui_core/src/component/contracts/coach_mark/coach_mark_spotlight_style.dart';
import 'package:coui_core/src/component/contracts/coach_mark/coach_mark_style.dart';
import 'package:coui_core/src/component/contracts/coach_mark/core_coach_mark_arrow_side.dart';

/// A card that points at one control on the screen and explains it — one stop
/// of a product tour or an onboarding tutorial.
///
/// Anatomy, top to bottom:
///
/// ```text
///        ▲                      arrow (arrowSide, arrowOffset)
/// ┌──────────────────────────┐
/// │ stepLabel                │  "1 of 3"
/// │ title                    │
/// │ description …            │
/// │ [leadingAction]  [trailingAction]
/// └──────────────────────────┘
/// ```
///
/// The card is only the card: it draws no scrim and does not place itself.
/// The host measures the target, puts the card beside it, and dims the rest
/// with [CoreCoachMarkSpotlightContract].
///
/// [W] is the platform widget type (`Widget` on Flutter, `Component` on Web).
abstract interface class CoreCoachMarkContract<W> {
  /// What the target does, in a few words. Also names the card to assistive
  /// technology.
  String get title;

  /// One or two sentences under the title. `null` draws nothing.
  String? get description;

  /// Where the reader is in the tour ("1 of 3"), above the title. `null`
  /// draws nothing. The caller writes the text, so it is localised there.
  String? get stepLabel;

  /// The quiet action at the start of the actions row — "Skip", "Later". A
  /// `ghost` or `link` button keeps it behind [trailingAction].
  W? get leadingAction;

  /// The action that moves the tour on, at the end of the actions row.
  W? get trailingAction;

  /// The edge the arrow grows from.
  CoreCoachMarkArrowSide get arrowSide;

  /// The distance in logical pixels from the start of [arrowSide]'s edge to
  /// the arrow's centre — from the leading corner on the top and bottom
  /// edges, from the top corner on the start and end edges. `null` centres
  /// it.
  ///
  /// Set it when the card was pushed back inside the screen and no longer
  /// lines up with its target. The arrow never leaves the straight part of
  /// the edge ([CoreCoachMarkArrowSide.arrowCenter]).
  double? get arrowOffset;

  /// Called when the reader asks to leave without pressing an action —
  /// `Escape` while focus is inside the card, or the dismiss gesture of a
  /// screen reader on Flutter. `null` ignores both.
  CoreVoidCallback? get onDismiss;

  /// Per-instance chrome override.
  ///
  /// ```text
  /// CoreCoachMarkStyle.default*
  ///   → CoreCoachMarkTheme.style
  ///   → coachMarkStyle
  /// ```
  CoreCoachMarkStyle? get coachMarkStyle;
}

/// A layer that dims everything except one rectangle and draws a ring around
/// it, so a `CoachMark` can explain a control the reader still sees and can
/// still press.
///
/// The layer fills the box it is given; [target] is measured in that box's
/// coordinates.
///
/// [R] is the platform rectangle type — `Rect` on Flutter,
/// `Rectangle<double>` (`dart:math`) on Web.
abstract interface class CoreCoachMarkSpotlightContract<R extends Object> {
  /// The control to leave clear, in the layer's own coordinates (logical
  /// pixels). `null` dims the whole layer and draws no ring.
  R? get target;

  /// Whether presses on [target] reach the control underneath. `true` lets
  /// the reader try the real control; `false` makes the layer swallow every
  /// press.
  bool get targetEnabled;

  /// Called when the reader presses the layer — the dimmed area, and the
  /// target too when [targetEnabled] is `false`. The press never reaches
  /// what is underneath, with or without a callback.
  CoreVoidCallback? get onBarrierPressed;

  /// Per-instance chrome override.
  ///
  /// ```text
  /// CoreCoachMarkSpotlightStyle.default*
  ///   → CoreCoachMarkTheme.spotlightStyle
  ///   → spotlightStyle
  /// ```
  CoreCoachMarkSpotlightStyle? get spotlightStyle;
}

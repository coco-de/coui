/// Cross-platform contract for `StepItem`.
library;

import 'package:coui_core/src/component/contracts/step_item/step_item_style.dart';
import 'package:coui_core/src/component/contracts/step_item/step_item_variant.dart';
import 'package:coui_core/src/component/contracts/steps/step_status.dart';

/// One row of a step list — a status glyph, the step's title on one line,
/// and an optional note pinned to the end of the row.
///
/// The row `Steps(variant: CoreStepsVariant.list)` stacks, public on its
/// own so a screen can place rows one by one (and so the Figma `StepItem`
/// set maps 1:1 to a widget).
///
/// Not `Stepper`'s step: `CoreStepItem` is the data class of `Stepper`, an
/// input flow the user moves through. This row only reports where a step
/// stands.
///
/// Anatomy, start to end:
/// `[ glyph ] [ title … ] [ trailing ] [ trailingAction ]`. The glyph
/// is the [status]'s ([CoreStepStatus.glyph]); its colour, the title's and
/// the trailing note's come from the status row in
/// [CoreStepItemStyle.defaultsByStatus]. The title takes the space left
/// and ends with an ellipsis rather than wrap, unless [titleWraps]; the
/// trailing note and the action keep their own width at the end.
///
/// Two optional parts turn the row into a checklist entry: a [description]
/// under the title, and a [stepNumber] that draws a filled circle in place
/// of the glyph — the number while the step is ahead or in progress, the
/// status's own mark ([CoreStepStatus.indicatorGlyph]) once it is over.
/// [variant] puts the row in a card of its own.
///
/// Chrome flows through the single [stepItemStyle] slot; everything else
/// here is data (the texts and the number) or semantic (the status and the
/// variant).
///
/// [W] is the platform widget type (`Widget` on Flutter, `Component` on Web).
abstract interface class CoreStepItemContract<W> {
  /// The step's name. One line — a longer title is cut with an ellipsis,
  /// unless [titleWraps].
  String get title;

  /// Whether a [title] longer than the row wraps onto more lines instead of
  /// being cut. For a checklist, where the title says what to do and an
  /// action beside it leaves little room.
  bool get titleWraps;

  /// Where the step stands. Picks the glyph and the colours.
  CoreStepStatus get status;

  /// A short note at the end of the row — a duration, a count, a reason.
  /// `null` draws nothing there.
  String? get trailing;

  /// A control at the very end of the row, after [trailing] — a small button
  /// that starts the step. `null` draws nothing there. The row itself stays
  /// unpressable: only the control takes presses and focus.
  W? get trailingAction;

  /// A second text under the title — what the step is about. It wraps onto
  /// as many lines as it needs. `null` draws nothing there.
  String? get description;

  /// The step's position, drawn in a circle at the start of the row in place
  /// of the status glyph. A done or failed step shows its mark in the circle
  /// instead of the number. `null` keeps the bare glyph.
  int? get stepNumber;

  /// Whether the row is bare or sits in its own card.
  CoreStepItemVariant get variant;

  /// Per-instance chrome override.
  ///
  /// ```text
  /// CoreStepItemStyle.default* + defaultsByVariant[variant]
  ///     + defaultsByStatus[status] (+ cardDefaultsByStatus[status])
  ///   → CoreStepItemTheme.style
  ///   → CoreStepItemTheme.variantStyles[variant]
  ///   → CoreStepItemTheme.statusStyles[status]
  ///   → stepItemStyle
  /// ```
  CoreStepItemStyle? get stepItemStyle;
}

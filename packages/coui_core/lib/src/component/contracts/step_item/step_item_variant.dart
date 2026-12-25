/// Shape axis for `StepItem`.
library;

/// How a `StepItem` sits on the page.
///
/// ```dart
/// StepItem(
///   variant: CoreStepItemVariant.card,
///   stepNumber: 2,
///   title: 'Invite your team',
/// )
/// ```
enum CoreStepItemVariant {
  /// A bare row — no fill, no border, flush with whatever hosts it. The row
  /// `Steps(variant: CoreStepsVariant.list)` stacks.
  row,

  /// The same row inside its own bordered card. The current step's card is
  /// filled and bordered in the primary colour, so the step to act on stands
  /// out in a checklist.
  card;

  /// Default variant — the bare row. The Flutter / Web constructors reference
  /// this so the default cannot silently diverge.
  static const CoreStepItemVariant defaultVariant = row;
}

import 'package:coui_flutter/coui_flutter.dart';

/// One row of a step list — a status glyph, the step's title on one line,
/// and an optional note pinned to the end of the row.
///
/// The row [Steps] stacks with `variant: CoreStepsVariant.list`, public so
/// a screen can place rows one by one. Not `Stepper`'s step — that one
/// (`CoreStepItem`) is an input flow; this row only reports where a step
/// stands.
///
/// ```dart
/// StepItem(
///   title: 'Build',
///   status: CoreStepStatus.done,
///   trailing: '1m 12s',
/// )
/// ```
///
/// The glyph is the [status]'s own (`CoreStepStatus.glyph`); its colour,
/// the title's and the trailing note's are the status row of
/// `CoreStepItemStyle.defaultsByStatus`. The title takes the space left
/// and ends with an ellipsis; the trailing note keeps its width at the end
/// of the row (the start in a right-to-left locale). The row fills the
/// width it is given.
///
/// A checklist entry adds a [description] under the title, a [stepNumber]
/// drawn in a circle in place of the glyph, and a card of its own:
///
/// ```dart
/// StepItem(
///   variant: CoreStepItemVariant.card,
///   stepNumber: 2,
///   title: 'Invite your team',
///   description: 'They can comment right away.',
///   status: CoreStepStatus.current,
///   titleWraps: true,
///   trailingAction: Button(
///     size: CoreComponentSize.sm,
///     onPressed: invite,
///     child: const Text('Start'),
///   ),
/// )
/// ```
///
/// [trailingAction] sits after the trailing note and is the only part of the
/// row that takes presses. [titleWraps] lets a long title run onto more lines
/// instead of being cut.
///
/// A row on its own announces nothing beyond its text; inside a list
/// [Steps] marks it as a list entry.
///
/// `StepItem` is render-only — every colour / size / gap is pre-resolved
/// by [resolveStepItem] into a [ResolvedStepItem].
class StepItem extends StatelessWidget implements CoreStepItemContract<Widget> {
  /// Creates a [StepItem].
  const StepItem({
    required this.title,
    this.status = CoreStepStatus.defaultStatus,
    this.titleWraps = false,
    this.trailing,
    this.trailingAction,
    this.description,
    this.stepNumber,
    this.variant = CoreStepItemVariant.defaultVariant,
    this.stepItemStyle,
    super.key,
  });

  @override
  final String title;

  @override
  final CoreStepStatus status;

  @override
  final bool titleWraps;

  @override
  final String? trailing;

  @override
  final Widget? trailingAction;

  @override
  final String? description;

  @override
  final int? stepNumber;

  @override
  final CoreStepItemVariant variant;

  @override
  final CoreStepItemStyle? stepItemStyle;

  /// Returns a copy of this [StepItem] with the given fields replaced.
  /// All fields default to this instance's current value when omitted.
  StepItem copyWith({
    Key? key,
    String? title,
    CoreStepStatus? status,
    bool? titleWraps,
    String? trailing,
    Widget? trailingAction,
    String? description,
    int? stepNumber,
    CoreStepItemVariant? variant,
    CoreStepItemStyle? stepItemStyle,
  }) {
    return StepItem(
      key: key ?? this.key,
      title: title ?? this.title,
      status: status ?? this.status,
      titleWraps: titleWraps ?? this.titleWraps,
      trailing: trailing ?? this.trailing,
      trailingAction: trailingAction ?? this.trailingAction,
      description: description ?? this.description,
      stepNumber: stepNumber ?? this.stepNumber,
      variant: variant ?? this.variant,
      stepItemStyle: stepItemStyle ?? this.stepItemStyle,
    );
  }

  /// The start of the row: the status glyph, or — with a [stepNumber] — a
  /// filled circle that holds the number, or the status's own mark once the
  /// step is over (`CoreStepStatus.indicatorGlyph`).
  Widget _buildLeading(ResolvedStepItem resolved) {
    final number = stepNumber;
    if (number == null) {
      return Icon(status.glyph, iconStyle: resolved.iconStyle);
    }
    final mark = status.indicatorGlyph;

    return OutlinedContainer(
      containerStyle: resolved.indicatorStyle,
      child: Center(
        // The circle keeps its size at any text scale, so a number that
        // outgrows it is scaled back down rather than cut.
        child: FittedBox(
          fit: .scaleDown,
          child: mark == null
              ? Text(
                  number.toString(),
                  maxLines: 1,
                  style: resolved.indicatorLabelTextStyle,
                )
              : Icon(mark, iconStyle: resolved.indicatorIconStyle),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolved = resolveStepItem(
      context,
      variant: variant,
      status: status,
      stepItemStyle: stepItemStyle,
    );
    final note = trailing;
    final action = trailingAction;
    final details = description;

    final titleText = Text(
      title,
      maxLines: titleWraps ? null : 1,
      overflow: titleWraps ? null : .ellipsis,
      style: resolved.titleTextStyle,
    );

    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: resolved.minHeight),
      child: Padding(
        padding: resolved.padding,
        child: Row(
          children: [
            _buildLeading(resolved),
            Gap(gapStyle: resolved.iconTitleGapStyle),
            Expanded(
              child: details == null
                  ? titleText
                  : Column(
                      mainAxisSize: .min,
                      crossAxisAlignment: .start,
                      children: [
                        titleText,
                        Gap(gapStyle: resolved.titleDescriptionGapStyle),
                        Text(details, style: resolved.descriptionTextStyle),
                      ],
                    ),
            ),
            if (note != null) ...[
              Gap(gapStyle: resolved.titleTrailingGapStyle),
              Text(
                note,
                maxLines: 1,
                style: resolved.trailingTextStyle,
              ),
            ],
            if (action != null) ...[
              Gap(gapStyle: resolved.titleTrailingGapStyle),
              action,
            ],
          ],
        ),
      ),
    );

    return switch (variant) {
      .row => row,
      .card => OutlinedContainer(
        containerStyle: resolved.containerStyle,
        child: row,
      ),
    };
  }
}

/// Chain sugar for merging a [CoreStepItemStyle] patch into
/// [StepItem.stepItemStyle] without hand-reconstructing every field.
/// Mirrors the Web `StepItem.withStyle` extension so both platforms read
/// identically.
///
/// Later `.withStyle(...)` calls in a chain win on conflicting fields
/// (matches `CoreStepItemStyle.merge` right-side-wins semantics).
extension StepItemStyleChain on StepItem {
  /// Sets the content padding.
  StepItem contentPadding(CoreEdgeInsets value) =>
      withStyle(CoreStepItemStyle(padding: value));

  /// Returns a copy of this [StepItem] with [patch] merged into
  /// [stepItemStyle] (patch fields win on conflict).
  StepItem withStyle(CoreStepItemStyle patch) => copyWith(
    stepItemStyle: (stepItemStyle ?? const CoreStepItemStyle()).merge(patch),
  );
}

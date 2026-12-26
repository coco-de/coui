import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/base/ui_component.dart';
import 'package:coui_web/src/base/web_layout.dart';
import 'package:coui_web/src/components/icon/icon.dart';
import 'package:coui_web/src/components/infra/outlined_container/outlined_container.dart';
import 'package:coui_web/src/components/layout/gap/gap.dart';
import 'package:coui_web/src/components/layout/step_item/step_item_style.dart';
import 'package:coui_web/src/components/text/text.dart';
import 'package:jaspr/dom.dart' hide Gap, Position, css, events;
import 'package:jaspr/jaspr.dart' hide Text;

const _kDivTag = 'div';

/// One row of a step list for CoUI Web — a status glyph, the step's title
/// on one line, and an optional note pinned to the end of the row.
///
/// The row `Steps` stacks with `variant: CoreStepsVariant.list`, public so
/// a page can place rows one by one. Not `Stepper`'s step — that one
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
/// of the row (the start in a right-to-left page). The row fills the width
/// it is given.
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
/// `Steps` marks it as a list entry through `attributes`.
///
/// All paint resolution is delegated to [resolveStepItem].
class StepItem extends UiComponent implements CoreStepItemContract<Component> {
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
    super.attributes,
    super.classes,
    super.css,
    super.id,
    super.tag = _kDivTag,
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
  final Component? trailingAction;

  @override
  final String? description;

  @override
  final int? stepNumber;

  @override
  final CoreStepItemVariant variant;

  @override
  final CoreStepItemStyle? stepItemStyle;

  @override
  StepItem copyWith({
    Map<String, String>? attributes,
    String? classes,
    Styles? css,
    String? id,
    String? tag,
    String? title,
    CoreStepStatus? status,
    bool? titleWraps,
    String? trailing,
    Component? trailingAction,
    String? description,
    int? stepNumber,
    CoreStepItemVariant? variant,
    CoreStepItemStyle? stepItemStyle,
    Key? key,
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
      attributes: attributes ?? userProvidedAttributes,
      classes: mergeClasses(this.classes, classes),
      css: css ?? this.css,
      id: id ?? this.id,
      tag: tag ?? this.tag,
    );
  }

  /// The start of the row: the status glyph, or — with a [stepNumber] — a
  /// filled circle that holds the number, or the status's own mark once the
  /// step is over (`CoreStepStatus.indicatorGlyph`).
  Component _buildLeading(ResolvedStepItem resolved) {
    final number = stepNumber;
    if (number == null) {
      return Icon(status.glyph, iconStyle: resolved.iconStyle);
    }
    final mark = status.indicatorGlyph;

    return OutlinedContainer(
      containerStyle: resolved.indicatorStyle,
      classes: '${WebLayout.flexCenter} ${WebLayout.shrinkZero}',
      child: mark == null
          ? span(
              [Text(number.toString())],
              classes: resolved.indicatorLabel.className,
              styles: resolved.indicatorLabel.inlineStyles,
            )
          : Icon(mark, iconStyle: resolved.indicatorIconStyle),
    );
  }

  /// The texts: the title alone, or the title over its [description].
  Component _buildTexts(ResolvedStepItem resolved) {
    final details = description;
    if (details == null) {
      return span(
        [Text(title)],
        classes: resolved.title.className,
        styles: resolved.title.inlineStyles,
      );
    }

    return div(
      [
        div(
          [Text(title)],
          classes: resolved.title.className,
          styles: resolved.title.inlineStyles,
        ),
        Gap(gapStyle: resolved.titleDescriptionGapStyle),
        div(
          [Text(details)],
          classes: resolved.description.className,
          styles: resolved.description.inlineStyles,
        ),
      ],
      classes: '${WebLayout.flex1} ${WebLayout.minWZero}',
    );
  }

  @override
  Component build(BuildContext context) {
    final resolved = resolveStepItem(
      context,
      variant: variant,
      status: status,
      titleWraps: titleWraps,
      stepItemStyle: stepItemStyle,
    );
    final note = trailing;
    final action = trailingAction;
    final row = [
      _buildLeading(resolved),
      Gap(gapStyle: resolved.iconTitleGapStyle),
      _buildTexts(resolved),
      if (note != null) ...[
        Gap(gapStyle: resolved.titleTrailingGapStyle),
        span(
          [Text(note)],
          classes: resolved.trailing.className,
          styles: resolved.trailing.inlineStyles,
        ),
      ],
      if (action != null) ...[
        Gap(gapStyle: resolved.titleTrailingGapStyle),
        div([action], classes: WebLayout.shrinkZero),
      ],
    ];

    final isCard = variant == .card;

    return Component.element(
      tag: tag,
      id: id,
      classes: rootClasses(
        isCard ? WebLayout.wFull : resolved.root.className,
      ),
      styles: isCard
          ? css
          : Styles.combine([?resolved.root.inlineStyles, ?css]),
      attributes: componentAttributes.isEmpty ? null : componentAttributes,
      events: events.isEmpty ? null : events,
      children: isCard
          ? [
              OutlinedContainer(
                containerStyle: resolved.containerStyle,
                child: div(
                  row,
                  classes: resolved.root.className,
                  styles: resolved.root.inlineStyles,
                ),
              ),
            ]
          : row,
    );
  }
}

/// Chain sugar mirroring the Flutter `StepItem.withStyle` extension —
/// merges a [CoreStepItemStyle] patch into [StepItem.stepItemStyle] via
/// the existing [StepItem.copyWith].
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

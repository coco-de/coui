import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/base/ui_component.dart';
import 'package:coui_web/src/base/ui_events.dart';
import 'package:coui_web/src/components/overlay/coach_mark/coach_mark_style.dart';
import 'package:coui_web/src/components/text/text.dart';
import 'package:coui_web/src/util/core_to_css.dart';
import 'package:jaspr/dom.dart' hide Position, css, events;
import 'package:jaspr/jaspr.dart' hide Text;

/// A diamond on a unit box, stretched to the size the resolver gives the
/// `<svg>`.
const String _kArrowViewBox = '0 0 2 2';
const String _kArrowPath = 'M0 1 L1 0 L2 1 L1 2 Z';

const _kDivTag = 'div';

/// A card that points at one control on the page and explains it, for CoUI
/// Web — one stop of a product tour or an onboarding tutorial.
///
/// ```dart
/// CoachMark(
///   stepLabel: '1 of 3',
///   title: 'Pick a template',
///   description: 'Start from a template and change only what you need.',
///   arrowSide: CoreCoachMarkArrowSide.top,
///   leadingAction: Button(
///     variant: CoreButtonVariant.ghost,
///     onPressed: skip,
///     child: const Text('Skip'),
///   ),
///   trailingAction: Button(onPressed: next, child: const Text('Next')),
///   onDismiss: skip,
/// )
/// ```
///
/// The card grows with its text and never cuts it; two actions that no longer
/// fit side by side wrap onto two lines. The arrow adds its own depth to the
/// element's size on [arrowSide], so a host lines up the arrow's tip, not the
/// card's edge, with the target.
///
/// With [expanded] `false` the card folds to one row — step label over title,
/// [trailingAction] beside them. Keep passing [description] and
/// [leadingAction]: they are left out until the card is expanded again, and
/// [trailingAction] keeps its state and its focus across the change.
///
/// The card does not place itself and draws no scrim. Put it over the page in
/// a positioned box, above a `CoachMarkSpotlight`.
///
/// It is a `role="dialog"` named by [title], and stays non-modal
/// (`aria-modal="false"`): it does not take the focus or trap it, so the
/// reader can still use the control it points at. Move the focus into the
/// card yourself when a tour starts from the keyboard — `Escape` calls
/// [onDismiss] only while focus is inside.
///
/// All paint resolution is delegated to [resolveCoachMark].
class CoachMark extends UiComponent
    implements CoreCoachMarkContract<Component> {
  /// Creates a [CoachMark].
  const CoachMark({
    required this.title,
    this.description,
    this.stepLabel,
    this.leadingAction,
    this.trailingAction,
    this.expanded = true,
    this.arrowSide = CoreCoachMarkArrowSide.defaultSide,
    this.arrowOffset,
    this.onDismiss,
    this.coachMarkStyle,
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
  final String? description;

  @override
  final String? stepLabel;

  @override
  final Component? leadingAction;

  @override
  final Component? trailingAction;

  @override
  final bool expanded;

  @override
  final CoreCoachMarkArrowSide arrowSide;

  @override
  final double? arrowOffset;

  @override
  final CoreVoidCallback? onDismiss;

  @override
  final CoreCoachMarkStyle? coachMarkStyle;

  @override
  CoachMark copyWith({
    Map<String, String>? attributes,
    String? classes,
    Styles? css,
    String? id,
    String? tag,
    String? title,
    String? description,
    String? stepLabel,
    Component? leadingAction,
    Component? trailingAction,
    bool? expanded,
    CoreCoachMarkArrowSide? arrowSide,
    double? arrowOffset,
    CoreVoidCallback? onDismiss,
    CoreCoachMarkStyle? coachMarkStyle,
    Key? key,
  }) {
    return CoachMark(
      key: key ?? this.key,
      title: title ?? this.title,
      description: description ?? this.description,
      stepLabel: stepLabel ?? this.stepLabel,
      leadingAction: leadingAction ?? this.leadingAction,
      trailingAction: trailingAction ?? this.trailingAction,
      expanded: expanded ?? this.expanded,
      arrowSide: arrowSide ?? this.arrowSide,
      arrowOffset: arrowOffset ?? this.arrowOffset,
      onDismiss: onDismiss ?? this.onDismiss,
      coachMarkStyle: coachMarkStyle ?? this.coachMarkStyle,
      attributes: attributes ?? userProvidedAttributes,
      classes: mergeClasses(this.classes, classes),
      css: css ?? this.css,
      id: id ?? this.id,
      tag: tag ?? this.tag,
    );
  }

  @override
  Component build(BuildContext context) {
    final leading = expanded ? leadingAction : null;
    final trailing = trailingAction;
    final resolved = resolveCoachMark(
      context,
      arrowSide: arrowSide,
      arrowOffset: arrowOffset,
      expanded: expanded,
      hasLeadingAction: leading != null,
      coachMarkStyle: coachMarkStyle,
    );
    final label = stepLabel;
    final details = expanded ? description : null;
    final dismiss = onDismiss;
    final arrow = resolved.arrow;

    return Component.element(
      tag: tag,
      id: id,
      classes: rootClasses(resolved.root.className),
      styles: Styles.combine([?resolved.root.inlineStyles, ?css]),
      attributes: {
        'role': CoreSemanticRole.dialog.ariaRole,
        'aria-modal': 'false',
        'aria-label': title,
        ...componentAttributes,
      },
      events: dismiss == null
          ? null
          : {
              'keydown': EventHandlers.createKeyboardEventHandler((event) {
                if (event.key != 'Escape') return;
                // The press is spent here — a dialog the card sits in does
                // not close with it.
                event.stopPropagation();
                dismiss();
              }),
            },
      children: [
        div(
          [
            div(
              [
                if (label != null)
                  div(
                    [Text(label)],
                    classes: resolved.stepLabel.className,
                    styles: resolved.stepLabel.inlineStyles,
                  ),
                div(
                  [Text(title)],
                  classes: resolved.title.className,
                  styles: resolved.title.inlineStyles,
                ),
                if (details != null)
                  div(
                    [Text(details)],
                    classes: resolved.description.className,
                    styles: resolved.description.inlineStyles,
                  ),
              ],
              classes: resolved.texts.className,
              styles: resolved.texts.inlineStyles,
            ),
            if (leading != null || trailing != null)
              div(
                // Keyed, so the trailing action keeps its element — and the
                // focus on it — when the leading one goes.
                [
                  if (leading != null)
                    Component.fragment(key: const ValueKey('leading'), [
                      leading,
                    ]),
                  if (trailing != null)
                    Component.fragment(key: const ValueKey('trailing'), [
                      trailing,
                    ]),
                ],
                classes: resolved.actions.className,
                styles: resolved.actions.inlineStyles,
              ),
          ],
          classes: resolved.panel.className,
          styles: resolved.panel.inlineStyles,
        ),
        if (arrow != null)
          div(
            [
              Component.element(
                tag: 'svg',
                classes: resolved.arrowShape!.className,
                styles: resolved.arrowShape!.inlineStyles,
                attributes: const {
                  'viewBox': _kArrowViewBox,
                  'preserveAspectRatio': 'none',
                },
                children: const [
                  Component.element(
                    tag: 'path',
                    attributes: {
                      'd': _kArrowPath,
                      // The box is stretched to the arrow's size; its line
                      // keeps the stated width all the same.
                      'vector-effect': 'non-scaling-stroke',
                    },
                  ),
                ],
              ),
            ],
            classes: arrow.className,
            styles: arrow.inlineStyles,
            attributes: const {'aria-hidden': 'true'},
          ),
      ],
    );
  }
}

/// Chain sugar mirroring the Flutter `CoachMark.withStyle` extension —
/// merges a [CoreCoachMarkStyle] patch into [CoachMark.coachMarkStyle] via
/// the existing [CoachMark.copyWith].
///
/// Later `.withStyle(...)` calls in a chain win on conflicting fields
/// (matches `CoreCoachMarkStyle.merge` right-side-wins semantics).
extension CoachMarkStyleChain on CoachMark {
  /// Sets the card's content padding.
  CoachMark contentPadding(CoreEdgeInsets value) => withStyle(
    CoreCoachMarkStyle(panelStyle: CorePopupStyle(padding: value)),
  );

  /// Returns a copy of this [CoachMark] with [patch] merged into
  /// [coachMarkStyle] (patch fields win on conflict).
  CoachMark withStyle(CoreCoachMarkStyle patch) => copyWith(
    coachMarkStyle: (coachMarkStyle ?? const CoreCoachMarkStyle()).merge(
      patch,
    ),
  );
}

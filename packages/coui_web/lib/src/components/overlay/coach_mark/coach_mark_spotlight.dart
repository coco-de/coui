import 'dart:math' as math;

import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/base/ui_component.dart';
import 'package:coui_web/src/components/overlay/coach_mark/coach_mark_style.dart';
import 'package:jaspr/dom.dart' hide Position, css, events;
import 'package:jaspr/jaspr.dart';

const _kDivTag = 'div';

/// A layer that dims everything except one rectangle and draws a ring around
/// it, for CoUI Web, so a `CoachMark` can explain a control the reader still
/// sees and can still press.
///
/// ```dart
/// div(classes: 'relative', [
///   page,
///   CoachMarkSpotlight(target: saveButtonRect),
///   div(classes: 'absolute', styles: cardPosition, [coachMark]),
/// ])
/// ```
///
/// The layer is `absolute inset-0`: it fills the nearest positioned ancestor,
/// and [target] is measured from that ancestor's top-left corner in CSS
/// pixels. Pass `css: Styles(position: .fixed())` to fill the viewport and
/// hand it the control's `getBoundingClientRect()` as it is. Measure again
/// when the page scrolls or resizes — the layer does not follow the control
/// by itself.
///
/// Presses on the dimmed area never reach the page. Presses on the target do,
/// unless [targetEnabled] is `false`.
///
/// The layer is hidden from assistive technology and does not make the page
/// behind it inert; a tour that must hold the reader puts `inert` on the page
/// itself.
class CoachMarkSpotlight extends UiComponent
    implements CoreCoachMarkSpotlightContract<math.Rectangle<double>> {
  /// Creates a [CoachMarkSpotlight].
  const CoachMarkSpotlight({
    this.target,
    this.targetEnabled = true,
    this.onBarrierPressed,
    this.spotlightStyle,
    super.key,
    super.attributes,
    super.classes,
    super.css,
    super.id,
    super.tag = _kDivTag,
  });

  @override
  final math.Rectangle<double>? target;

  @override
  final bool targetEnabled;

  @override
  final CoreVoidCallback? onBarrierPressed;

  @override
  final CoreCoachMarkSpotlightStyle? spotlightStyle;

  @override
  CoachMarkSpotlight copyWith({
    Map<String, String>? attributes,
    String? classes,
    Styles? css,
    String? id,
    String? tag,
    math.Rectangle<double>? target,
    bool? targetEnabled,
    CoreVoidCallback? onBarrierPressed,
    CoreCoachMarkSpotlightStyle? spotlightStyle,
    Key? key,
  }) {
    return CoachMarkSpotlight(
      key: key ?? this.key,
      target: target ?? this.target,
      targetEnabled: targetEnabled ?? this.targetEnabled,
      onBarrierPressed: onBarrierPressed ?? this.onBarrierPressed,
      spotlightStyle: spotlightStyle ?? this.spotlightStyle,
      attributes: attributes ?? userProvidedAttributes,
      classes: mergeClasses(this.classes, classes),
      css: css ?? this.css,
      id: id ?? this.id,
      tag: tag ?? this.tag,
    );
  }

  @override
  Component build(BuildContext context) {
    final resolved = resolveCoachMarkSpotlight(
      context,
      target: target,
      targetEnabled: targetEnabled,
      spotlightStyle: spotlightStyle,
    );
    final opening = resolved.opening;
    final pressed = onBarrierPressed;

    return Component.element(
      tag: tag,
      id: id,
      classes: rootClasses(resolved.root.className),
      styles: Styles.combine([?resolved.root.inlineStyles, ?css]),
      attributes: {'aria-hidden': 'true', ...componentAttributes},
      children: [
        if (opening != null)
          div(
            const [],
            classes: opening.className,
            styles: opening.inlineStyles,
          ),
        for (final blocker in resolved.blockers)
          div(
            const [],
            classes: blocker.className,
            styles: blocker.inlineStyles,
            events: pressed == null ? null : {'click': (_) => pressed()},
          ),
      ],
    );
  }
}

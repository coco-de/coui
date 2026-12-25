import 'dart:math' as math;

import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/base/web_element_chrome.dart';
import 'package:coui_web/src/base/web_layout.dart';
import 'package:coui_web/src/base/web_resolved_chrome.dart';
import 'package:coui_web/src/components/infra/popup/popup_style.dart';
import 'package:coui_web/src/theme/coui_theme.dart';
import 'package:coui_web/src/util/core_to_css.dart';
import 'package:coui_web/src/util/web_constants.dart';
import 'package:jaspr/dom.dart' hide Gap, Position;
import 'package:jaspr/jaspr.dart' show BuildContext;

// ═══════════════════════════════════════════════════
// Resolved output
// ═══════════════════════════════════════════════════

/// Paint-ready chrome for Web `CoachMark`.
///
/// DOM shape:
///
/// ```text
/// root (<div role="dialog">)        // relative, room for the arrow on its edge
///   ├─ panel (<div>)                // the composed `Popup` box
///   │    ├─ texts (<div>)          // beside the actions while collapsed
///   │    │    ├─ stepLabel (<div>)
///   │    │    ├─ title (<div>)
///   │    │    └─ description (<div>)
///   │    └─ actions (<div>)         // wraps when the two do not fit
///   └─ arrow (<div>)                // clips the diamond to its outer half
///        └─ arrowShape (<svg>)      // a diamond centred on the card's edge
/// ```
///
/// The arrow is a diamond clipped at the card's edge rather than a triangle:
/// a diamond looks the same from both sides, so placing it by the logical
/// edge is all a right-to-left page needs — nothing has to be mirrored.
class ResolvedCoachMark implements WebResolvedChrome {
  /// Creates a [ResolvedCoachMark].
  const ResolvedCoachMark({
    required this.root,
    required this.panel,
    required this.texts,
    required this.stepLabel,
    required this.title,
    required this.description,
    required this.actions,
    required this.arrow,
    required this.arrowShape,
  });

  /// Paint-ready chrome for the outer `<div>`.
  @override
  final WebElementChrome root;

  /// Paint-ready chrome for the card box — the `Popup` resolver's output.
  final WebElementChrome panel;

  /// Paint-ready chrome for the column the texts share.
  final WebElementChrome texts;

  /// Paint-ready chrome for the step label.
  final WebElementChrome stepLabel;

  /// Paint-ready chrome for the title.
  final WebElementChrome title;

  /// Paint-ready chrome for the description.
  final WebElementChrome description;

  /// Paint-ready chrome for the actions row.
  final WebElementChrome actions;

  /// Paint-ready chrome for the arrow's clip box, or `null` without an arrow.
  final WebElementChrome? arrow;

  /// Paint-ready chrome for the arrow's `<svg>` — geometry, fill and stroke.
  final WebElementChrome? arrowShape;
}

/// Paint-ready chrome for Web `CoachMarkSpotlight`.
///
/// DOM shape:
///
/// ```text
/// root (<div aria-hidden>)          // absolute inset-0, lets presses through
///   ├─ opening (<div>)              // the clear box; ring and dim are shadows
///   └─ blockers (<div>) × n         // the parts that take presses
/// ```
class ResolvedCoachMarkSpotlight implements WebResolvedChrome {
  /// Creates a [ResolvedCoachMarkSpotlight].
  const ResolvedCoachMarkSpotlight({
    required this.root,
    required this.opening,
    required this.blockers,
  });

  /// Paint-ready chrome for the layer. Carries the dim itself when there is
  /// no target to leave clear.
  @override
  final WebElementChrome root;

  /// Paint-ready chrome for the clear box, or `null` without a target.
  final WebElementChrome? opening;

  /// Paint-ready chrome for each transparent box that takes presses: the four
  /// strips around the target, or the whole layer.
  final List<WebElementChrome> blockers;
}

// ═══════════════════════════════════════════════════
// Resolvers — entry points
// ═══════════════════════════════════════════════════

/// Resolves [ResolvedCoachMark] for the given [context].
///
/// Merge chain (the same as the Flutter twin):
///
/// ```text
/// CoreCoachMarkStyle.default*
///   → theme.coreComponentTheme.coachMark.style
///   → coachMarkStyle
/// ```
ResolvedCoachMark resolveCoachMark(
  BuildContext context, {
  required CoreCoachMarkArrowSide arrowSide,
  required bool hasLeadingAction,
  bool expanded = true,
  double? arrowOffset,
  CoreCoachMarkStyle? coachMarkStyle,
}) {
  // ─── Merge chain ──────────────────────────────────────
  final merged = resolveStyleChain(const CoreCoachMarkStyle(), [
    context.theme.coreComponentTheme?.coachMark?.style,
    coachMarkStyle,
  ]);

  // ─── Stage 1 — RESOLVE ────────────────────────────────
  // The card box is a composed `Popup`; its resolver emits all of it.
  final popup = resolvePopup(
    context,
    direction: expanded ? .vertical : .horizontal,
    popupStyle: CoreCoachMarkStyle.defaultPanelStyle.merge(merged.panelStyle),
  );
  final panelStyle = popup.style;
  final actionsPadding =
      merged.actionsPadding ?? CoreCoachMarkStyle.defaultActionsPadding;
  final actionsGapStyle = CoreCoachMarkStyle.defaultActionsGapStyle.merge(
    merged.actionsGapStyle,
  );
  final collapsedTextGapStyle = CoreCoachMarkStyle.defaultCollapsedTextGapStyle
      .merge(merged.collapsedTextGapStyle);
  final collapsedActionGapStyle = CoreCoachMarkStyle
      .defaultCollapsedActionGapStyle
      .merge(merged.collapsedActionGapStyle);
  final arrowWidth = merged.arrowWidth ?? CoreCoachMarkStyle.defaultArrowWidth;
  final arrowDepth = merged.arrowDepth ?? CoreCoachMarkStyle.defaultArrowDepth;
  final borderWidth = panelStyle.borderWidth!;

  // ─── Stage 2 — EMIT ───────────────────────────────────
  final stepLabelEmit = emitTypography(
    merged.stepLabelStyle,
    CoreCoachMarkStyle.defaultStepLabelStyle,
  );
  final titleEmit = emitTypography(
    expanded ? merged.titleStyle : merged.collapsedTitleStyle,
    expanded
        ? CoreCoachMarkStyle.defaultTitleStyle
        : CoreCoachMarkStyle.defaultCollapsedTitleStyle,
  );
  final descriptionEmit = emitTypography(
    merged.descriptionStyle,
    CoreCoachMarkStyle.defaultDescriptionStyle,
  );

  // ─── Local builders ───────────────────────────────────

  WebElementChrome buildText(Emit emit) {
    final raw = emit.inline;
    return WebElementChrome(
      // A long word breaks instead of being cut by the card's own clip.
      className: '${WebLayout.breakWords} ${emit.className}'.trim(),
      inlineStyles: raw == null || raw.isEmpty ? null : Styles(raw: raw),
    );
  }

  String rem(double px) => '${px / kRemDivisor}rem';

  /// The outer box: hugs the card and keeps the arrow's depth free on the
  /// arrow's edge. Pinned: it is the arrow's own footprint, so it must not
  /// move with a spacing step the arrow does not follow.
  Styles? buildRootInlineStyles() => arrowSide == .none
      ? null
      : Styles(
          raw: {
            switch (arrowSide) {
              .none || .top => 'padding-block-start',
              .bottom => 'padding-block-end',
              .start => 'padding-inline-start',
              .end => 'padding-inline-end',
            }: pinnedLengthCss(
              arrowDepth,
            ),
          },
        );

  /// The card box: the popup's own, with its width band held inside the
  /// viewport. A CSS `min-width` wins over every other width, so a stated
  /// one would push the card off a screen narrower than itself — where the
  /// Flutter card takes the width it is given.
  Styles buildPanelInlineStyles() {
    final maxWidth = panelStyle.maxWidth!;
    return Styles.combine([
      ?popup.root.inlineStyles,
      Styles(
        raw: {
          'min-width': 'min(${rem(panelStyle.minWidth!)}, 100vw)',
          if (maxWidth.isFinite) 'max-width': 'min(${rem(maxWidth)}, 100vw)',
          if (!expanded) 'gap': spaceCss(collapsedActionGapStyle.size!),
        },
      ),
    ]);
  }

  /// Where the arrow starts along its edge — `CoreCoachMarkArrowSide
  /// .arrowCenter` as CSS, since the card's size is only known in the
  /// browser. Both bounds fall back to the middle, so an edge too short for
  /// the arrow centres it.
  String buildArrowInset() {
    final half = rem(arrowWidth / 2);
    final middle = 'calc(50% - $half)';
    if (arrowOffset == null) return middle;
    final radius = panelStyle.borderRadius!;
    final corner = radiusCss(
      [
        radius.topLeft,
        radius.topRight,
        radius.bottomLeft,
        radius.bottomRight,
      ].reduce(math.max),
    );
    return 'clamp(min($corner, $middle), '
        'calc(${measuredPxCss(arrowOffset)} - $half), '
        'max(calc(100% - $corner - ${rem(arrowWidth)}), $middle))';
  }

  // The clip box shows the outer half of the diamond and the card's border
  // under its base, so no line runs between the card and its arrow.
  final reach = 'calc(${rem(arrowDepth)} + ${strokeWidthCss(borderWidth)})';
  final along = arrowSide.isHorizontalEdge;
  // The property that pins the arrow to its edge.
  final edge = switch (arrowSide) {
    .none || .top => 'inset-block-start',
    .bottom => 'inset-block-end',
    .start => 'inset-inline-start',
    .end => 'inset-inline-end',
  };

  WebElementChrome buildArrow() => WebElementChrome(
    className:
        '${WebLayout.absolute} ${WebLayout.overflowHidden} '
        '${WebLayout.pointerEventsNone}',
    inlineStyles: Styles(
      raw: {
        edge: '0',
        (along ? 'inset-inline-start' : 'inset-block-start'): buildArrowInset(),
        'width': along ? rem(arrowWidth) : reach,
        'height': along ? reach : rem(arrowWidth),
      },
    ),
  );

  WebElementChrome buildArrowShape() => WebElementChrome(
    className: WebLayout.absolute,
    inlineStyles: Styles(
      raw: {
        edge: '0',
        'width': rem(along ? arrowWidth : arrowDepth * 2),
        'height': rem(along ? arrowDepth * 2 : arrowWidth),
        'fill': panelStyle.backgroundColor!.toValue(),
        if (borderWidth > 0) ...{
          'stroke': panelStyle.borderColor!.toValue(),
          'stroke-width': strokeWidthCss(borderWidth),
        },
      },
    ),
  );

  return ResolvedCoachMark(
    root: WebElementChrome(
      className: '${WebLayout.relative} ${WebLayout.wFit}',
      inlineStyles: buildRootInlineStyles(),
    ),
    panel: WebElementChrome(
      className: expanded
          ? popup.root.className
          : '${popup.root.className} ${WebLayout.itemsCenter}',
      inlineStyles: buildPanelInlineStyles(),
    ),
    texts: WebElementChrome(
      // Beside the actions it takes what they leave, down to nothing, so a
      // long word wraps inside the card.
      className: [
        WebLayout.flex,
        WebLayout.flexCol,
        if (!expanded) ...[WebLayout.flex1, WebLayout.minWZero],
      ].join(' '),
      inlineStyles: Styles(
        raw: {
          'gap': spaceCss(
            expanded ? panelStyle.spacing! : collapsedTextGapStyle.size!,
          ),
        },
      ),
    ),
    stepLabel: buildText(stepLabelEmit),
    title: buildText(titleEmit),
    description: buildText(descriptionEmit),
    actions: WebElementChrome(
      className: [
        WebLayout.flexItemsCenter,
        WebLayout.flexWrap,
        if (hasLeadingAction)
          WebLayout.justifyBetween
        else
          WebLayout.justifyEnd,
      ].join(' '),
      inlineStyles: Styles(
        raw: {
          // Beside the texts there is no line above to keep away from.
          if (expanded) ...actionsPadding.toLogicalDeclarations('padding'),
          'gap': spaceCss(actionsGapStyle.size!),
        },
      ),
    ),
    arrow: arrowSide == .none ? null : buildArrow(),
    arrowShape: arrowSide == .none ? null : buildArrowShape(),
  );
}

/// Resolves [ResolvedCoachMarkSpotlight] for the given [context].
///
/// Merge chain (the same as the Flutter twin):
///
/// ```text
/// CoreCoachMarkSpotlightStyle.default*
///   → theme.coreComponentTheme.coachMark.spotlightStyle
///   → spotlightStyle
/// ```
ResolvedCoachMarkSpotlight resolveCoachMarkSpotlight(
  BuildContext context, {
  required bool targetEnabled,
  math.Rectangle<double>? target,
  CoreCoachMarkSpotlightStyle? spotlightStyle,
}) {
  // ─── Merge chain ──────────────────────────────────────
  final merged = resolveStyleChain(const CoreCoachMarkSpotlightStyle(), [
    context.theme.coreComponentTheme?.coachMark?.spotlightStyle,
    spotlightStyle,
  ]);

  final barrier =
      (merged.barrierColor ?? CoreCoachMarkSpotlightStyle.defaultBarrierColor)
          .scaleAlpha(
            merged.barrierOpacity ??
                CoreCoachMarkSpotlightStyle.defaultBarrierOpacity,
          )
          .toValue();
  final ringWidth =
      merged.ringWidth ?? CoreCoachMarkSpotlightStyle.defaultRingWidth;
  final ringColor =
      (merged.ringColor ?? CoreCoachMarkSpotlightStyle.defaultRingColor)
          .toValue();
  final padding =
      merged.targetPadding ?? CoreCoachMarkSpotlightStyle.defaultTargetPadding;
  final radius =
      merged.borderRadius ?? CoreCoachMarkSpotlightStyle.defaultBorderRadius;

  // ─── Local builders ───────────────────────────────────

  /// A transparent box that takes presses. The layer itself lets them
  /// through, so what no blocker covers — the target — stays usable.
  WebElementChrome buildBlocker(Map<String, String> box) => WebElementChrome(
    className: WebLayout.absolute,
    inlineStyles: Styles(raw: {...box, 'pointer-events': 'auto'}),
  );

  /// The dim and the ring are two spread shadows of the clear box: the first
  /// one is drawn on top, and the layer's own clip ends the second. The
  /// transparent outline is not seen — until a forced-colors mode, which
  /// drops shadows and repaints outlines, needs the ring.
  WebElementChrome buildOpening(math.Rectangle<double> clear) =>
      WebElementChrome(
        className: WebLayout.absolute,
        inlineStyles: Styles(
          raw: {
            'left': measuredPxCss(clear.left),
            'top': measuredPxCss(clear.top),
            'width': measuredPxCss(clear.width),
            'height': measuredPxCss(clear.height),
            'border-radius': radius.toValue(),
            'box-shadow': [
              if (ringWidth > 0)
                '0 0 0 ${strokeWidthCss(ringWidth)} $ringColor',
              '0 0 0 200vmax $barrier',
            ].join(', '),
            if (ringWidth > 0)
              'outline': '${strokeWidthCss(ringWidth)} solid transparent',
          },
        ),
      );

  const rootClassName =
      '${WebLayout.absoluteFull} ${WebLayout.overflowHidden} '
      '${WebLayout.pointerEventsNone}';
  final wholeLayer = buildBlocker(const {'inset': '0'});

  if (target == null) {
    return ResolvedCoachMarkSpotlight(
      root: WebElementChrome(
        className: rootClassName,
        inlineStyles: Styles(raw: {'background-color': barrier}),
      ),
      opening: null,
      blockers: [wholeLayer],
    );
  }

  final clear = math.Rectangle<double>(
    target.left - padding,
    target.top - padding,
    target.width + padding * 2,
    target.height + padding * 2,
  );
  // A target partly off the layer leaves no strip on that side.
  String length(double px) => measuredPxCss(math.max(0, px));
  final visibleTop = math.max<double>(0, clear.top);
  final band = {
    'top': length(clear.top),
    'height': length(clear.bottom - visibleTop),
  };

  return ResolvedCoachMarkSpotlight(
    root: const WebElementChrome(className: rootClassName),
    opening: buildOpening(clear),
    blockers: targetEnabled
        ? [
            buildBlocker({
              'top': '0',
              'left': '0',
              'right': '0',
              'height': length(clear.top),
            }),
            buildBlocker({
              'top': length(clear.bottom),
              'left': '0',
              'right': '0',
              'bottom': '0',
            }),
            buildBlocker({...band, 'left': '0', 'width': length(clear.left)}),
            buildBlocker({
              ...band,
              'left': length(clear.right),
              'right': '0',
            }),
          ]
        : [wholeLayer],
  );
}

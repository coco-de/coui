import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/base/web_element_chrome.dart';
import 'package:coui_web/src/base/web_layout.dart';
import 'package:coui_web/src/base/web_resolved_chrome.dart';
import 'package:coui_web/src/theme/coui_theme.dart';
import 'package:coui_web/src/util/core_to_css.dart';
import 'package:coui_web/src/util/web_constants.dart';
import 'package:jaspr/dom.dart' hide Gap, Position;
import 'package:jaspr/jaspr.dart' show BuildContext;

// ═══════════════════════════════════════════════════
// Resolved output
// ═══════════════════════════════════════════════════

/// Paint-ready chrome for Web `StepItem`.
///
/// DOM shape:
///
/// ```text
/// <tag>                                  // card only — id, classes, attributes
/// └─ OutlinedContainer (containerStyle)  // card only
/// └─ root (<div>)                        // flex row, centred, full width
///      ├─ Icon (status glyph, iconStyle) // no stepNumber
///      │  or OutlinedContainer (indicatorStyle)
///      │       └─ indicatorLabel (<span>) or Icon (indicatorIconStyle)
///      ├─ Gap (iconTitleGapStyle)
///      ├─ title (<span>)                 // flex-1, one line, ellipsis
///      │  or texts (<div>)               // description
///      │       ├─ title (<div>)
///      │       ├─ Gap (titleDescriptionGapStyle)
///      │       └─ description (<div>)    // wraps
///      ├─ Gap (titleTrailingGapStyle)    // when trailing
///      └─ trailing (<span>)              // when trailing, keeps its width
/// ```
///
/// `step_item.dart` reads each slot's `className` + `inlineStyles` straight
/// from `resolved.<slot>` — no merge / fallback / conversion in the widget
/// body. The glyph and the two gaps are composed `Icon` / `Gap`s fed the
/// nested slots raw; they resolve their own size and colour.
class ResolvedStepItem implements WebResolvedChrome {
  /// Creates a [ResolvedStepItem].
  const ResolvedStepItem({
    required this.root,
    required this.title,
    required this.trailing,
    required this.iconStyle,
    required this.iconTitleGapStyle,
    required this.titleTrailingGapStyle,
    required this.description,
    required this.indicatorLabel,
    required this.titleDescriptionGapStyle,
    required this.containerStyle,
    required this.indicatorStyle,
    required this.indicatorIconStyle,
  });

  /// Paint-ready chrome for the row `<div>` — `flex items-center w-full`,
  /// the minimum height and the padding inline.
  @override
  final WebElementChrome root;

  /// Paint-ready chrome for the title `<span>` — takes the space left, one
  /// line with an ellipsis; the role + status colour.
  final WebElementChrome title;

  /// Paint-ready chrome for the trailing-note `<span>` — keeps its width;
  /// the role + status colour.
  final WebElementChrome trailing;

  /// Nested [CoreIconStyle] slot — forwarded to the status glyph's
  /// `Icon(iconStyle: …)`: the size and the status colour.
  final CoreIconStyle iconStyle;

  /// Nested [CoreGapStyle] slot — forwarded to the `Gap` between the glyph
  /// and the title.
  final CoreGapStyle iconTitleGapStyle;

  /// Nested [CoreGapStyle] slot — forwarded to the `Gap` between the title
  /// and the trailing note.
  final CoreGapStyle titleTrailingGapStyle;

  /// Paint-ready chrome for the description `<div>` — wraps; the role +
  /// colour.
  final WebElementChrome description;

  /// Paint-ready chrome for the number `<span>` in the circle — the role +
  /// status colour.
  final WebElementChrome indicatorLabel;

  /// Nested [CoreGapStyle] slot — forwarded to the `Gap` between the title
  /// and the description.
  final CoreGapStyle titleDescriptionGapStyle;

  /// Nested [CoreOutlinedContainerStyle] slot — forwarded to the card around
  /// the row. `null` on a bare row, which draws none.
  final CoreOutlinedContainerStyle? containerStyle;

  /// Nested [CoreOutlinedContainerStyle] slot — forwarded to the numbered
  /// circle: its size and status fill.
  final CoreOutlinedContainerStyle indicatorStyle;

  /// Nested [CoreIconStyle] slot — forwarded to the check or cross in the
  /// circle.
  final CoreIconStyle indicatorIconStyle;
}

// ═══════════════════════════════════════════════════
// Resolver — entry point
// ═══════════════════════════════════════════════════

/// Resolves [ResolvedStepItem] for the given [context].
///
/// Merge chain (the same as the Flutter twin):
///
/// ```text
/// CoreStepItemStyle.defaultsFor(variant, status)   // defaults
///   → theme.coreComponentTheme.stepItem.style
///   → theme.coreComponentTheme.stepItem.variantStyles[variant]
///   → theme.coreComponentTheme.stepItem.statusStyles[status]
///   → stepItemStyle
/// ```
ResolvedStepItem resolveStepItem(
  BuildContext context, {
  required CoreStepStatus status,
  CoreStepItemVariant variant = .defaultVariant,
  bool titleWraps = false,
  CoreStepItemStyle? stepItemStyle,
}) {
  final stepItemTheme = context.theme.coreComponentTheme?.stepItem;

  // ─── Merge chain ──────────────────────────────────────
  // The status and the variant come straight from the widget — the theme only
  // answers how each looks (render-only.md (c)).
  final merged = resolveStyleChain(const CoreStepItemStyle(), [
    stepItemTheme?.style,
    stepItemTheme?.variantStyles?[variant],
    stepItemTheme?.statusStyles?[status],
    stepItemStyle,
  ]);

  // What this variant and status start from, every slot stated — except the
  // card box, which a bare row does not have.
  final defaults = CoreStepItemStyle.defaultsFor(
    variant: variant,
    status: status,
  );
  // Both layers together, for the slots handed on raw to a composed child.
  final settled = defaults.merge(merged);
  final minHeight = settled.minHeight!;
  final padding = settled.padding!;

  // ─── Stage 2 — EMIT ───────────────────────────────────
  // Typography + colour through the emit family: the role stays a class,
  // a token colour a class, a raw override inline.
  final titleEmit = emitTypography(merged.titleStyle, defaults.titleStyle!);
  final trailingEmit = emitTypography(
    merged.trailingStyle,
    defaults.trailingStyle!,
  );
  final descriptionEmit = emitTypography(
    merged.descriptionStyle,
    defaults.descriptionStyle!,
  );
  final indicatorLabelEmit = emitTypography(
    merged.indicatorLabelStyle,
    defaults.indicatorLabelStyle!,
  );

  // ─── Local builders ───────────────────────────────────

  /// The row's inline geometry. The minimum height is the row's own (not
  /// a control-ladder rung, so no `--coui-control-height-*` variable); the
  /// padding rides the spacing variables, so density moves it.
  Styles buildRootInlineStyles() => Styles(
    raw: {
      'min-height': '${minHeight / kRemDivisor}rem',
      ...padding.toLogicalDeclarations('padding'),
    },
  );

  /// The title `<span>`: takes the space left, one line with an ellipsis
  /// unless [titleWraps], plus the title role + status colour classes.
  String buildTitleClassName() => <String>[
    '${WebLayout.flex1} ${WebLayout.minWZero}',
    if (titleWraps) WebLayout.breakWords else WebLayout.truncate,
    titleEmit.className,
  ].where((cls) => cls.isNotEmpty).join(' ');

  /// The title's typography / colour overlays that came from a raw
  /// override (token values stay on classes and contribute nothing here).
  Styles? buildTitleInlineStyles() {
    final raw = titleEmit.inline;
    return raw == null || raw.isEmpty ? null : Styles(raw: raw);
  }

  /// The trailing `<span>`: keeps its width on one line, plus the trailing
  /// role + status colour classes.
  String buildTrailingClassName() => <String>[
    '${WebLayout.shrinkZero} ${WebLayout.whitespaceNowrap}',
    trailingEmit.className,
  ].where((cls) => cls.isNotEmpty).join(' ');

  /// The trailing note's raw-override typography / colour overlays.
  Styles? buildTrailingInlineStyles() {
    final raw = trailingEmit.inline;
    return raw == null || raw.isEmpty ? null : Styles(raw: raw);
  }

  /// The description's raw-override typography / colour overlays.
  Styles? buildDescriptionInlineStyles() {
    final raw = descriptionEmit.inline;
    return raw == null || raw.isEmpty ? null : Styles(raw: raw);
  }

  /// The number's raw-override typography / colour overlays.
  Styles? buildIndicatorLabelInlineStyles() {
    final raw = indicatorLabelEmit.inline;
    return raw == null || raw.isEmpty ? null : Styles(raw: raw);
  }

  return ResolvedStepItem(
    root: WebElementChrome(
      className: WebLayout.flexItemsCenterFull,
      inlineStyles: buildRootInlineStyles(),
    ),
    title: WebElementChrome(
      className: buildTitleClassName(),
      inlineStyles: buildTitleInlineStyles(),
    ),
    trailing: WebElementChrome(
      className: buildTrailingClassName(),
      inlineStyles: buildTrailingInlineStyles(),
    ),
    iconStyle: settled.iconStyle!,
    iconTitleGapStyle: settled.iconTitleGapStyle!,
    titleTrailingGapStyle: settled.titleTrailingGapStyle!,
    description: WebElementChrome(
      className: descriptionEmit.className,
      inlineStyles: buildDescriptionInlineStyles(),
    ),
    indicatorLabel: WebElementChrome(
      className: indicatorLabelEmit.className,
      inlineStyles: buildIndicatorLabelInlineStyles(),
    ),
    titleDescriptionGapStyle: settled.titleDescriptionGapStyle!,
    containerStyle: variant == .card ? settled.containerStyle : null,
    indicatorStyle: settled.indicatorStyle!,
    indicatorIconStyle: settled.indicatorIconStyle!,
  );
}

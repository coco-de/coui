import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Lays a form control beside its text so the control sits on the **first
/// line** — the row `Checkbox` and `Radio` share.
///
/// Centring the control against the whole text block floats it between the
/// lines, and pinning it to the top leaves it above the line it belongs to.
/// Instead the control takes a slot as tall as one line of
/// [firstLineStyle] and centres in it, so its position does not depend on how
/// many lines follow.
///
/// ```text
/// with a description — every slot on the first line
///   Row(start): prefix · control · content · trailing
/// label alone — the control on the label's first line, the row centred
///   Row(center): prefix · Row(start)[control · content] · trailing
/// ```
///
/// The second shape keeps a one-line row centred in extra height (a stated
/// `minHeight`, a [trailing] taller than the line).
class FirstLineRow extends StatelessWidget {
  /// Creates a [FirstLineRow].
  const FirstLineRow({
    required this.content,
    required this.control,
    required this.controlHeight,
    required this.firstLineStyle,
    required this.gap,
    required this.pinSlotsToFirstLine,
    super.key,
    this.prefix,
    this.trailing,
  });

  /// The text block — label, description or both.
  final Widget content;

  /// The box or ring.
  final Widget control;

  /// Height [control] is laid out at.
  final double controlHeight;

  /// Style of the first line of [content].
  final TextStyle firstLineStyle;

  /// Spacer between neighbouring slots.
  final Widget gap;

  /// Whether [prefix] and [trailing] stand on the first line too (a
  /// description is present) rather than centring on the row.
  final bool pinSlotsToFirstLine;

  /// Slot before the control.
  final Widget? prefix;

  /// Slot after the text.
  final Widget? trailing;

  /// Height the engine gives one line of [firstLineStyle] here — text scale
  /// and the engine's own rounding included, so it is measured rather than
  /// computed from the style.
  double _measureLine(BuildContext context) {
    final defaults = DefaultTextStyle.of(context);
    final painter = TextPainter(
      text: TextSpan(
        text: ' ',
        style: defaults.style.merge(firstLineStyle),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      textHeightBehavior:
          defaults.textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context),
    )..layout();
    final height = painter.height;
    painter.dispose();

    return height;
  }

  @override
  Widget build(BuildContext context) {
    final lineHeight = _measureLine(context);
    final slotHeight = math.max(lineHeight, controlHeight);

    // At least the first line tall, and centred in it; a taller slot grows.
    Widget onFirstLine(Widget child) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: slotHeight),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );

    final controlAndContent = [
      onFirstLine(control),
      gap,
      Flexible(
        // A control taller than the line pushes the text down to its middle.
        child: Padding(
          padding: EdgeInsets.only(top: (slotHeight - lineHeight) / 2),
          child: content,
        ),
      ),
    ];
    final prefix = this.prefix;
    final trailing = this.trailing;

    if (pinSlotsToFirstLine) {
      return Row(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          if (prefix != null) ...[onFirstLine(prefix), gap],
          ...controlAndContent,
          if (trailing != null) ...[gap, onFirstLine(trailing)],
        ],
      );
    }

    final body = Row(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: controlAndContent,
    );
    if (prefix == null && trailing == null) {
      // The factors keep the row hugging; a stated floor centres it, and a
      // stretched width leaves it at the start.
      return Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: body,
      );
    }

    return Row(
      mainAxisSize: .min,
      children: [
        if (prefix != null) ...[prefix, gap],
        Flexible(child: body),
        if (trailing != null) ...[gap, trailing],
      ],
    );
  }
}

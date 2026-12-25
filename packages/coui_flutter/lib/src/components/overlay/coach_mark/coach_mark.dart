import 'dart:math' as math;

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/services.dart';

/// A card that points at one control on the screen and explains it — one stop
/// of a product tour or an onboarding tutorial.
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
/// widget's size on [arrowSide], so a host lines up the arrow's tip, not the
/// card's edge, with the target.
///
/// With [expanded] `false` the card folds to one row — step label over title,
/// [trailingAction] beside them. Keep passing [description] and
/// [leadingAction]: they are left out until the card is expanded again, and
/// [trailingAction] keeps its state and its focus across the change.
///
/// The card does not place itself and draws no scrim. Put it over the page in
/// a `Stack` or an `Overlay`, above a [CoachMarkSpotlight].
///
/// It is announced as a dialog named by [title], and stays non-modal: it does
/// not take the focus or trap it, so the reader can still use the control it
/// points at. Move the focus into the card yourself when a tour starts from
/// the keyboard — `Escape` calls [onDismiss] only while focus is inside.
///
/// `CoachMark` is render-only — every colour / size / gap is pre-resolved by
/// [resolveCoachMark] into a [ResolvedCoachMark].
class CoachMark extends StatelessWidget
    implements CoreCoachMarkContract<Widget> {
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
  });

  @override
  final String title;

  @override
  final String? description;

  @override
  final String? stepLabel;

  @override
  final Widget? leadingAction;

  @override
  final Widget? trailingAction;

  @override
  final bool expanded;

  @override
  final CoreCoachMarkArrowSide arrowSide;

  @override
  final double? arrowOffset;

  @override
  final VoidCallback? onDismiss;

  @override
  final CoreCoachMarkStyle? coachMarkStyle;

  /// Returns a copy of this [CoachMark] with the given fields replaced.
  /// All fields default to this instance's current value when omitted.
  CoachMark copyWith({
    Key? key,
    String? title,
    String? description,
    String? stepLabel,
    Widget? leadingAction,
    Widget? trailingAction,
    bool? expanded,
    CoreCoachMarkArrowSide? arrowSide,
    double? arrowOffset,
    VoidCallback? onDismiss,
    CoreCoachMarkStyle? coachMarkStyle,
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
    );
  }

  /// The step label, title and description, one under the other.
  Widget _buildTexts(ResolvedCoachMark resolved) {
    final label = stepLabel;
    final details = expanded ? description : null;

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      spacing: resolved.textGap,
      children: [
        if (label != null) Text(label, style: resolved.stepLabelTextStyle),
        Text(title, style: resolved.titleTextStyle),
        if (details != null)
          Text(details, style: resolved.descriptionTextStyle),
      ],
    );
  }

  Widget _buildActions(ResolvedCoachMark resolved, Widget? leading) {
    final trailing = trailingAction;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: resolved.actionsMaxWidth),
      child: Padding(
        padding: resolved.actionsPadding,
        child: Wrap(
          // One action keeps its own end of the row: the quiet one the start,
          // the one that moves on the end.
          alignment: leading == null ? .end : .spaceBetween,
          crossAxisAlignment: .center,
          spacing: resolved.actionsGap,
          runSpacing: resolved.actionsGap,
          // Keyed, so the trailing action is the same element with and without
          // the leading one before it.
          children: [
            if (leading != null)
              CoUISemantics(
                key: const ValueKey('leading'),
                container: true,
                child: leading,
              ),
            if (trailing != null)
              CoUISemantics(
                key: const ValueKey('trailing'),
                container: true,
                child: trailing,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolved = resolveCoachMark(
      context,
      expanded: expanded,
      coachMarkStyle: coachMarkStyle,
    );
    final leading = expanded ? leadingAction : null;
    final dismiss = onDismiss;

    // One tree for both forms — only the direction and the numbers change —
    // so folding the card under a focused action does not drop the focus.
    Widget card = Popup(
      popupStyle: resolved.panelStyle,
      children: [
        Flex(
          direction: expanded ? .vertical : .horizontal,
          mainAxisSize: .min,
          crossAxisAlignment: expanded ? .stretch : .center,
          spacing: resolved.actionsLead,
          children: [
            Flexible(
              flex: expanded ? 0 : 1,
              fit: .tight,
              // The texts and each action are nodes of their own: a button
              // that opens no boundary would take the texts into its name.
              child: CoUISemantics(
                container: true,
                child: _buildTexts(resolved),
              ),
            ),
            if (leading != null || trailingAction != null)
              _buildActions(resolved, leading),
          ],
        ),
      ],
    );

    if (arrowSide != .none) {
      final depth = resolved.arrowDepth;
      final corners = resolved.cardBorderRadius;
      card = CustomPaint(
        foregroundPainter: _ArrowPainter(
          side: arrowSide,
          offset: arrowOffset,
          textDirection: Directionality.of(context),
          width: resolved.arrowWidth,
          depth: depth,
          cornerRadius: [
            corners.topLeft.x,
            corners.topRight.x,
            corners.bottomLeft.x,
            corners.bottomRight.x,
          ].reduce(math.max),
          color: resolved.arrowColor,
          borderColor: resolved.arrowBorderColor,
          borderWidth: resolved.arrowBorderWidth,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: arrowSide == .start ? depth : 0,
            top: arrowSide == .top ? depth : 0,
            end: arrowSide == .end ? depth : 0,
            bottom: arrowSide == .bottom ? depth : 0,
          ),
          child: card,
        ),
      );
    }

    if (dismiss != null) {
      card = CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): dismiss,
        },
        child: card,
      );
    }

    return CoUISemantics(
      role: .dialog,
      label: title,
      onDismiss: dismiss,
      container: true,
      explicitChildNodes: true,
      child: card,
    );
  }
}

/// Paints the arrow on the card's edge, in the card's own fill and border.
class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({
    required this.side,
    required this.offset,
    required this.textDirection,
    required this.width,
    required this.depth,
    required this.cornerRadius,
    required this.color,
    required this.borderColor,
    required this.borderWidth,
  });

  final CoreCoachMarkArrowSide side;
  final double? offset;
  final TextDirection textDirection;
  final double width;
  final double depth;
  final double cornerRadius;
  final Color color;
  final Color borderColor;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final isRtl = textDirection == .rtl;
    final edgeLength = side.isHorizontalEdge ? size.width : size.height;
    final fromStart = CoreCoachMarkArrowSide.arrowCenter(
      edgeLength: edgeLength,
      arrowWidth: width,
      cornerRadius: cornerRadius,
      offset: offset,
    );
    // The top and bottom edges run along the reading direction, so their
    // start is the right corner in a right-to-left locale.
    final center = side.isHorizontalEdge && isRtl
        ? edgeLength - fromStart
        : fromStart;

    // Each edge draws the same upright arrow — base on the x axis, tip at
    // -depth — turned to face out of that edge.
    final (origin, quarterTurns) = switch (side) {
      .none => (Offset.zero, 0),
      .top => (Offset(center, depth), 0),
      .bottom => (Offset(center, size.height - depth), 2),
      .start when !isRtl => (Offset(depth, center), 3),
      .end when isRtl => (Offset(depth, center), 3),
      .start || .end => (Offset(size.width - depth, center), 1),
    };

    canvas
      ..save()
      ..translate(origin.dx, origin.dy)
      ..rotate(quarterTurns * math.pi / 2);

    // The base reaches over the card's border so the line does not run
    // between the card and its arrow. An opaque arrow reaches one more pixel,
    // which hides the seam two antialiased edges leave between them; a
    // see-through one would show the overlap instead.
    final overlap = borderWidth + (color.a < 1 ? 0 : 1);
    final half = width / 2;
    canvas.drawPath(
      Path()
        ..moveTo(-half, overlap)
        ..lineTo(-half, 0)
        ..lineTo(0, -depth)
        ..lineTo(half, 0)
        ..lineTo(half, overlap)
        ..close(),
      Paint()..color = color,
    );
    if (borderWidth > 0) {
      // Centred on the slope, the stroke is pulled in by half its width so it
      // meets the card's own line, which is drawn inside the box.
      final inset = borderWidth / 2;
      canvas.drawPath(
        Path()
          ..moveTo(-half, inset)
          ..lineTo(0, inset - depth)
          ..lineTo(half, inset),
        Paint()
          ..color = borderColor
          ..style = .stroke
          ..strokeWidth = borderWidth,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      side != oldDelegate.side ||
      offset != oldDelegate.offset ||
      textDirection != oldDelegate.textDirection ||
      width != oldDelegate.width ||
      depth != oldDelegate.depth ||
      cornerRadius != oldDelegate.cornerRadius ||
      color != oldDelegate.color ||
      borderColor != oldDelegate.borderColor ||
      borderWidth != oldDelegate.borderWidth;
}

/// Chain sugar for merging a [CoreCoachMarkStyle] patch into
/// [CoachMark.coachMarkStyle] without hand-reconstructing every field.
/// Mirrors the Web `CoachMark.withStyle` extension so both platforms read
/// identically.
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

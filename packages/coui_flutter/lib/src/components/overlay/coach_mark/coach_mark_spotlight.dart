import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/rendering.dart';

/// A layer that dims everything except one rectangle and draws a ring around
/// it, so a [CoachMark] can explain a control the reader still sees and can
/// still press.
///
/// ```dart
/// Stack(
///   children: [
///     page,
///     Positioned.fill(
///       child: CoachMarkSpotlight(target: saveButtonRect),
///     ),
///     Positioned(left: 24, top: 120, child: coachMark),
///   ],
/// )
/// ```
///
/// The layer fills the box it is given and [target] is measured in that box:
/// convert the control's global rectangle with the layer's own
/// `RenderBox.globalToLocal`. Measure again when the page scrolls, resizes or
/// turns — the layer does not follow the control by itself.
///
/// Presses on the dimmed area never reach the page. Presses on the target do,
/// unless [targetEnabled] is `false`.
///
/// The dim says nothing to assistive technology. While there is a [target]
/// the reader may press, the page behind stays readable so the target can be
/// reached; otherwise the page behind is taken out of the semantics tree, as
/// a modal barrier does.
class CoachMarkSpotlight extends StatelessWidget
    implements CoreCoachMarkSpotlightContract<Rect> {
  /// Creates a [CoachMarkSpotlight].
  const CoachMarkSpotlight({
    this.target,
    this.targetEnabled = true,
    this.onBarrierPressed,
    this.spotlightStyle,
    super.key,
  });

  @override
  final Rect? target;

  @override
  final bool targetEnabled;

  @override
  final VoidCallback? onBarrierPressed;

  @override
  final CoreCoachMarkSpotlightStyle? spotlightStyle;

  @override
  Widget build(BuildContext context) {
    final resolved = resolveCoachMarkSpotlight(
      context,
      spotlightStyle: spotlightStyle,
    );
    final clearRect = target?.inflate(resolved.targetPadding);

    return BlockSemantics(
      blocking: !targetEnabled || target == null,
      child: _TargetPassThrough(
        opening: targetEnabled ? clearRect : null,
        child: GestureDetector(
          behavior: .opaque,
          excludeFromSemantics: true,
          onTap: onBarrierPressed ?? _swallow,
          child: CustomPaint(
            size: .infinite,
            painter: _SpotlightPainter(
              opening: clearRect == null
                  ? null
                  : resolved.borderRadius.toRRect(clearRect),
              barrierColor: resolved.barrierColor,
              ringColor: resolved.ringColor,
              ringWidth: resolved.ringWidth,
            ),
          ),
        ),
      ),
    );
  }

  static void _swallow() {
    // A press on the dim ends here even when nobody listens.
  }
}

/// Lets hits inside [opening] fall through to whatever is under the layer.
class _TargetPassThrough extends SingleChildRenderObjectWidget {
  const _TargetPassThrough({required this.opening, required super.child});

  final Rect? opening;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTargetPassThrough(opening);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTargetPassThrough renderObject,
  ) {
    renderObject.opening = opening;
  }
}

class _RenderTargetPassThrough extends RenderProxyBox {
  _RenderTargetPassThrough(this.opening);

  /// Read on every hit test, and nothing else — so changing it needs neither
  /// layout nor paint.
  Rect? opening;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (opening?.contains(position) ?? false) return false;

    return super.hitTest(result, position: position);
  }
}

/// Paints the dim with the opening cut out, and the ring outside it.
class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter({
    required this.opening,
    required this.barrierColor,
    required this.ringColor,
    required this.ringWidth,
  });

  final RRect? opening;
  final Color barrierColor;
  final Color ringColor;
  final double ringWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final barrier = Paint()..color = barrierColor;
    final hole = opening;
    if (hole == null) {
      canvas.drawRect(bounds, barrier);
      return;
    }

    // Clipped first: a target partly off the layer would otherwise have its
    // outside part filled by the even-odd rule.
    canvas
      ..save()
      ..clipRect(bounds)
      ..drawPath(
        Path()
          ..fillType = .evenOdd
          ..addRect(bounds)
          ..addRRect(hole),
        barrier,
      );
    if (ringWidth > 0) {
      canvas.drawRRect(
        hole.inflate(ringWidth / 2),
        Paint()
          ..color = ringColor
          ..style = .stroke
          ..strokeWidth = ringWidth,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpotlightPainter oldDelegate) =>
      opening != oldDelegate.opening ||
      barrierColor != oldDelegate.barrierColor ||
      ringColor != oldDelegate.ringColor ||
      ringWidth != oldDelegate.ringWidth;
}

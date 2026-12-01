import 'dart:math' as math;

import 'package:coui_core/coui_core.dart';

import 'mockup_inspection.dart';

typedef MockupPreviewSize = ({double width, double height, double canvasHeight});

MockupPreviewSize mockupPreviewSize(MockupInspection inspection) {
  final body = inspection.folds ? inspection.selection.resolve(foldAngle: 180) : inspection.viewport;
  final aspect = body.bodyHeight / body.bodyWidth;
  final width = inspection.previewWidth;
  final fitWidth = inspection.fitWidth;
  return (
    width: width,
    height: width * aspect,
    canvasHeight: (fitWidth * aspect + MockupInspection.canvasPadding).clamp(220.0, MockupInspection.maxCanvasHeight),
  );
}

/// Turns one live preview around its centre while the available space
/// changes from the previous orientation to the selected orientation.
class MockupRotationTransition {
  static const duration = Duration(milliseconds: CoreDuration.moderate);
  MockupPreviewSize? _from;
  double _startAngle = 0;
  double _progress = 1;
  bool get moving => _progress < 1;
  double get radians => _startAngle * (1 - _progress);

  MockupPreviewSize size(MockupPreviewSize target) {
    final from = _from;
    if (!moving || from == null) return target;
    double between(double a, double b) => a + (b - a) * _progress;
    return (
      width: between(from.width, target.width),
      height: between(from.height, target.height),
      canvasHeight: between(from.canvasHeight, target.canvasHeight),
    );
  }

  double scale(MockupPreviewSize target) {
    if (!moving) return 1;
    final box = size(target);
    final x = math.cos(radians).abs();
    final y = math.sin(radians).abs();
    return math.min(
      box.width / (target.width * x + target.height * y),
      box.height / (target.width * y + target.height * x),
    );
  }

  void begin(MockupPreviewSize previous, {required bool left}) {
    _from = size(previous);
    _startAngle = radians + (left ? math.pi / 2 : -math.pi / 2);
    _progress = 0;
  }

  void advance(double fraction) => _progress = CoreEasing.move.transform(fraction);
}

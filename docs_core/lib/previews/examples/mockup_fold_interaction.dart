import 'package:coui_core/coui_core.dart';

import 'mockup_inspection.dart';

/// Drives the inspector, slider and device from one displayed angle. A drag
/// owns the angle directly, while a posture button eases it to a named pose.
class MockupFoldInteraction {
  double? target;
  double _start = 0;
  MockupCapture? _destination;
  final _layouts = <MockupDisplay, MockupViewport>{};
  bool dragging = false;

  void stop() {
    target = null;
    _destination = null;
    dragging = false;
    _layouts.clear();
  }

  void _remember(MockupViewport view) {
    if (view.capture != null) _layouts[view.display] = view;
  }

  void beginDrag(MockupInspection inspection) {
    target = null;
    _destination = null;
    dragging = true;
    _remember(inspection.viewport);
  }

  void dragTo(MockupInspection inspection, double angle) {
    inspection.setAngle(angle);
    if (dragging) _remember(inspection.viewport);
  }

  /// Only the app's presentation is held between samples. The renderer and
  /// measurement table continue to receive the exact current condition.
  MockupInsets? appPadding(MockupInspection inspection) {
    final view = inspection.viewport;
    final previous = _layouts[view.display];
    if (view.capture != null ||
        previous == null ||
        previous.model != view.model ||
        previous.condition.rotation != view.condition.rotation ||
        previous.width != view.width ||
        previous.height != view.height) {
      return null;
    }
    final rect = previous.contentRect(inspection.fitSafeArea ? MockupContentFit.safeArea : MockupContentFit.fullScreen);
    return MockupInsets(
      left: rect.left,
      top: rect.top,
      right: view.width - rect.left - rect.width,
      bottom: view.height - rect.top - rect.height,
    );
  }

  void beginMove(MockupInspection inspection, double angle) {
    dragging = false;
    _remember(inspection.viewport);
    _start = inspection.angle;
    target = angle;
    _destination = inspection.postureCapture(angle);
    final capture = _destination;
    if (capture != null && capture.condition.display != inspection.viewport.display) {
      final other = MockupProfileSelection(model: inspection.model, condition: inspection.postureCondition(capture));
      _remember(other.resolve(foldAngle: angle));
    }
  }

  void advance(MockupInspection inspection, double progress) {
    final destination = _destination;
    final end = target;
    if (end == null) return;
    if (progress >= 1) {
      inspection.selectPosture(end);
      stop();
      return;
    }
    final angle = _start + (end - _start) * CoreMockupFoldableStyle.defaultCurve.transform(progress);
    final previousFace = inspection.condition.display;
    inspection.setAngle(angle);
    if (previousFace != inspection.condition.display &&
        destination?.condition.display == inspection.condition.display) {
      inspection.applyPostureCapture(destination!);
      inspection.setAngle(angle);
    }
  }
}

import 'dart:math' as math;

import 'package:coui_core/coui_core.dart';

import 'mockup_inspection.dart';

/// Drives the inspector, slider and device from one displayed angle. A drag
/// owns the angle directly, while a posture button eases it to a named pose.
class MockupFoldInteraction {
  double? target;
  double _start = 0;
  MockupCapture? _destination;
  bool dragging = false;
  Duration duration = CoreMockupFoldableStyle.defaultDuration;

  void stop() {
    target = null;
    _destination = null;
    dragging = false;
  }

  void beginDrag() {
    target = null;
    _destination = null;
    dragging = true;
  }

  void dragTo(MockupInspection inspection, double angle) {
    inspection.setSliderAngle(angle);
  }

  /// Extra clearance for a cover with exposed lenses and no layout reference.
  MockupInsets? appPadding(MockupInspection inspection) {
    final view = inspection.viewport;
    // The checkout can reserve room for its cameras even when a slider
    // stops between captures. Only the demo child gets this padding.
    if (inspection.fitSafeArea &&
        view.capture == null &&
        view.safeAreaReference == null &&
        view.model.horizontalHinge &&
        view.display == MockupDisplay.cover) {
      final cameras = view.cameraBounds;
      if (cameras.isNotEmpty) {
        // Use the smallest edge strip that contains every physical lens.
        double top = 0, bottom = 0, left = 0, right = 0;
        for (final camera in cameras) {
          top = math.max(top, camera.top + camera.height);
          bottom = math.max(bottom, view.height - camera.top);
          left = math.max(left, camera.left + camera.width);
          right = math.max(right, view.width - camera.left);
        }
        final least = math.min(math.min(top, bottom), math.min(left, right));
        // Allow the checkout control the same breathing room as its footer.
        const gap = 8.0;
        if (least == top) return MockupInsets(top: top + gap, right: 0, bottom: 0, left: 0);
        if (least == bottom) return MockupInsets(top: 0, right: 0, bottom: bottom + gap, left: 0);
        if (least == left) return MockupInsets(top: 0, right: 0, bottom: 0, left: left + gap);
        return MockupInsets(top: 0, right: right + gap, bottom: 0, left: 0);
      }
    }
    return null;
  }

  void beginMove(MockupInspection inspection, double angle) {
    dragging = false;
    _start = inspection.angle;
    target = angle;
    // Keep short adjustments responsive and allow a full sweep to settle.
    duration = inspection.model.displayCamera?.durationFor(angle - _start) ?? CoreMockupFoldableStyle.defaultDuration;
    _destination = inspection.postureCapture(angle);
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
    final curve = inspection.model.displayCamera?.curve ?? CoreMockupFoldableStyle.defaultCurve;
    final angle = _start + (end - _start) * curve.transform(progress);
    final previousFace = inspection.condition.display;
    inspection.setAngle(angle);
    if (previousFace != inspection.condition.display &&
        destination?.condition.display == inspection.condition.display) {
      inspection.applyPostureCapture(destination!);
      inspection.setAngle(angle);
    }
  }
}

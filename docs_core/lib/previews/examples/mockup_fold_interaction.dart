import 'dart:math' as math;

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
    // The checkout can reserve room for its cameras even when a slider
    // stops between captures. Only the demo child gets this padding.
    if (inspection.fitSafeArea &&
        view.capture == null &&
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

import 'dart:math' as math;

import 'package:coui_core/src/component/contracts/mockup/mockup_device_rect.dart';
import 'package:coui_core/src/component/contracts/mockup/mockup_profile.dart';

/// Independently selectable numeric guides on a profiled display.
enum MockupMeasurement {
  /// Width and height available for safe content.
  safeArea,

  /// Distances from the window edges to the safe area.
  insets,

  /// Bounds of recorded exclusion and reserved regions.
  displayCutout,

  /// Measured radius of each display corner.
  cornerRadius,
}

/// Screen-space bounds, label and preferred label centre, in native units.
typedef MockupMeasureMark = ({
  MockupMeasurement kind,
  CoreMockupDeviceRect bounds,
  String label,
  double x,
  double y,
});

/// Numeric display annotations use the same window origin as the live app.
extension MockupMeasurementGeometry on MockupViewport {
  /// Two decimal places at most, with precision retained until display.
  static String number(double value) =>
      value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

  /// The colour also identifies the annotation when several overlap.
  static int ink(MockupMeasurement kind) => switch (kind) {
    .safeArea => 0xff237746,
    .insets => 0xffad4908,
    .displayCutout => 0xff7442ac,
    .cornerRadius => 0xffa72c72,
  };

  /// Position badges inside the visible display, including at rounded corners.
  CoreMockupDeviceRect measurementBadge(MockupMeasureMark mark) {
    const height = 21.0;
    final width = math.min(this.width, 12 + mark.label.length * 8.5);
    return (
      left: (mark.x - width / 2).clamp(0, this.width - width).toDouble(),
      top: (mark.y - height / 2)
          .clamp(0, math.max(0.0, this.height - height))
          .toDouble(),
      width: width,
      height: height,
    );
  }

  /// Only render a label when its source geometry is known. The fold
  /// reference supplies safe layout, never a fabricated cutout rectangle.
  Iterable<MockupMeasureMark> measureMarks(
    Set<MockupMeasurement> selected,
  ) sync* {
    if (selected.isEmpty) return;
    final layout = safeAreaReference ?? this;
    final safe = layout.safeRect;
    final w = layout.window;
    final unitLabel = unit.name;
    String size(CoreMockupDeviceRect r) =>
        '${number(r.width)} × ${number(r.height)} $unitLabel';
    MockupMeasureMark mark(
      MockupMeasurement kind,
      CoreMockupDeviceRect rect,
      String label,
      double x,
      double y,
    ) => (kind: kind, bounds: rect, label: label, x: x, y: y);
    if (selected.contains(MockupMeasurement.safeArea) && safe != null) {
      yield mark(
        .safeArea,
        safe,
        size(safe),
        safe.left + safe.width / 2,
        safe.top + safe.height / 2,
      );
    }
    if (selected.contains(MockupMeasurement.insets) && safe != null) {
      final insets = layout.safeInsets!;
      for (final (value, x, y, horizontal) in [
        (insets.top, w.left + .32 * w.width, w.top, false),
        (insets.bottom, w.left + .32 * w.width, safe.top + safe.height, false),
        (insets.left, w.left, safe.top + .65 * safe.height, true),
        (
          insets.right,
          safe.left + safe.width,
          safe.top + .65 * safe.height,
          true,
        ),
      ]) {
        if (value <= 0) continue;
        final rect = (
          left: x,
          top: y,
          width: horizontal ? value : 0.0,
          height: horizontal ? 0.0 : value,
        );
        yield mark(
          .insets,
          rect,
          '${number(value)} $unitLabel',
          x + rect.width / 2,
          y + rect.height / 2,
        );
      }
    }
    if (selected.contains(MockupMeasurement.displayCutout)) {
      for (final region in regions.where(
        (r) => r.kind == .cutout || r.kind == .reserved,
      )) {
        final r = region.rect;
        yield mark(
          .displayCutout,
          r,
          size(r),
          r.left + r.width / 2,
          r.top > height / 2 ? r.top - 13 : r.top + r.height + 13,
        );
      }
    }
    if (selected.contains(MockupMeasurement.cornerRadius) &&
        (capture != null || condition.zoom == model.defaultCondition.zoom) &&
        (capture?.corners != null ||
            screen.corners != null ||
            screen.radius != null)) {
      final c = corners;
      for (final (radius, right, bottom) in [
        (c.topLeft, false, false),
        (c.topRight, true, false),
        (c.bottomRight, true, true),
        (c.bottomLeft, false, true),
      ]) {
        final x = right ? width - radius : 0.0;
        final y = bottom ? height - radius : 0.0;
        final inset = math.max<double>(radius, 16);
        var labelY = bottom ? height - inset : inset;
        // The camera glass is a separate 3D surface above the annotations.
        // Keep corner labels outside a recorded camera exclusion.
        for (final region in regions.where((entry) => entry.kind == .cutout)) {
          final cutout = region.rect;
          final cornerX = right ? width - inset : inset;
          if (cornerX >= cutout.left &&
              cornerX <= cutout.left + cutout.width &&
              labelY >= cutout.top &&
              labelY <= cutout.top + cutout.height) {
            labelY = bottom ? cutout.top - 40 : cutout.top + cutout.height + 40;
          }
        }
        yield mark(
          .cornerRadius,
          (left: x, top: y, width: radius, height: radius),
          'R ${number(radius)}',
          right ? width - inset : inset,
          labelY,
        );
      }
    }
  }
}

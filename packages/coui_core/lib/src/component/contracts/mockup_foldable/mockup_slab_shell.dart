/// Projected chassis for a folding device’s vector frame.
library;

import 'dart:math' as math;

import 'package:coui_core/src/component/contracts/mockup/mockup_device_rect.dart';
import 'package:coui_core/src/component/contracts/mockup/mockup_profile.dart';
import 'package:coui_core/src/component/contracts/mockup_foldable/mockup_fold.dart';

/// Coordinates in the folding stage after perspective division.
typedef MockupShellPoint = ({double x, double y});

/// A visible surface joining corresponding segments of the two face outlines.
/// The light value is the signed response to a top-left light, from -1 to 1.
typedef MockupShellWall = ({List<MockupShellPoint> points, double light});

/// An opaque silhouette under the live face and the lit walls of one slab.
typedef MockupSlabShell = ({
  List<MockupShellPoint> outline,
  List<MockupShellWall> walls,
});

/// Extrudes the measured rounded faces into a closed frame.
extension MockupFoldBodyGeometry on CoreMockupFoldPose {
  /// Reflection across the contiguous inner glass. This is visual material
  /// shading; measurement, content layout and hit testing use the flat window.
  ({double halfWidth, double shade, double highlight}) get crease {
    final amount = math.sin(turn / 2);
    return (
      halfWidth: width * .026 * amount,
      shade: .28 * amount,
      highlight: .20 * amount,
    );
  }

  /// Visible outline behind the fitted cover, in stage coordinates.
  /// A face-on cover hides both leaves. As it opens, the free edges separate
  /// in perspective and gradually expose the full half-width chassis.
  List<MockupShellPoint> backingClip({
    required CoreMockupDeviceRect coverBody,
    required MockupCorners coverCorners,
    required double coverUntil,
  }) {
    if (isFlat || !cover.visible || angle > 0 && angle >= coverUntil) {
      return const [];
    }
    final half = width / 2;
    final closed = _perimeter(
      coverBody.left,
      coverBody.width,
      coverBody.height,
      coverCorners,
    );
    final face = [
      for (final p in closed)
        CoreMockupFoldPose.project(cover.matrix, p.x, p.y + coverBody.top),
    ];
    if (angle == 0) return face;

    final reveal = angle / coverUntil;
    final inset = 1 - reveal;
    final edge = _perimeter(
      coverBody.left * inset,
      coverBody.width * inset + half * reveal,
      coverBody.height * inset + height * reveal,
      (
        topLeft: coverCorners.topLeft * inset,
        topRight: coverCorners.topRight * inset,
        bottomRight: coverCorners.bottomRight * inset,
        bottomLeft: coverCorners.bottomLeft * inset,
      ),
    );
    final points = [...face];
    for (final p in edge) {
      final y = p.y + coverBody.top * inset;
      final left = (x: half - p.x, y: y);
      final right = (x: half + p.x, y: y);
      for (final (matrix, point) in [
        (innerLeft.matrix, left),
        (innerRight.matrix, right),
      ]) {
        points
          ..add(CoreMockupFoldPose.project(matrix, point.x, point.y))
          ..add(_atDepth(matrix, point, -thickness));
      }
    }
    return _convexHull(points);
  }

  /// Projects the right and left slabs in paint order. Corners are the
  /// outer frame radii in stage units. All positions share the matrices that
  /// draw the content, including at an edge-on pose.
  List<MockupSlabShell> slabShells({
    required MockupCorners innerCorners,
    required MockupCorners coverCorners,
    CoreMockupDeviceRect? coverBody,
  }) {
    if (isFlat || width <= 0 || height <= 0 || thickness <= 0) return const [];
    final right = (
      topLeft: 0.0,
      topRight: innerCorners.topRight,
      bottomRight: innerCorners.bottomRight,
      bottomLeft: 0.0,
    );
    final left = (
      topLeft: innerCorners.topLeft,
      topRight: 0.0,
      bottomRight: 0.0,
      bottomLeft: innerCorners.bottomLeft,
    );
    // The outer screen is on the rear of the left leaf, horizontally mirrored
    // when expressed in the inner screen's coordinate system.
    final rear = (
      topLeft: coverCorners.topRight,
      topRight: coverCorners.topLeft,
      bottomRight: coverCorners.bottomLeft,
      bottomLeft: coverCorners.bottomRight,
    );
    return [
      _shell(width / 2, right, right, innerRight.matrix, yaw),
      _shell(0, left, rear, innerLeft.matrix, yaw + turn, coverBody: coverBody),
    ];
  }

  MockupSlabShell _shell(
    double x,
    MockupCorners frontCorners,
    MockupCorners rearCorners,
    List<double> matrix,
    double rotation, {
    CoreMockupDeviceRect? coverBody,
  }) {
    final front = _perimeter(x, width / 2, height, frontCorners);
    // The fitted lid need not fill half of the unfolded stage. Mirror its
    // actual frame about the hinge to attach each wall to its back surface.
    final rear = coverBody == null
        ? _perimeter(x, width / 2, height, rearCorners)
        : _perimeter(
            width / 2 - coverBody.left - coverBody.width,
            coverBody.width,
            coverBody.height,
            rearCorners,
            top: coverBody.top,
          );
    final frontFace = [
      for (final p in front) CoreMockupFoldPose.project(matrix, p.x, p.y),
    ];
    final backFace = [for (final p in rear) _atDepth(matrix, p, -thickness)];
    final walls = <MockupShellWall>[];
    for (var i = 0; i < front.length; i++) {
      final j = (i + 1) % front.length;
      final points = [frontFace[i], backFace[i], backFace[j], frontFace[j]];
      // A wall facing away is covered by its own slab. This also discards
      // repeated points at a square hinge corner.
      if (_twiceArea(points) <= 0.000001) continue;
      final dx = front[j].x - front[i].x + rear[j].x - rear[i].x;
      final dy = front[j].y - front[i].y + rear[j].y - rear[i].y;
      final length = math.sqrt(dx * dx + dy * dy);
      if (length == 0) continue;
      // Outward horizontal normals rotate with their slab. A small ambient
      // term keeps the front rail distinguishable from the vertical side.
      final light =
          (-.40 * dy * math.cos(rotation) +
                  .75 * dx -
                  .25 * dy * math.sin(rotation)) /
              length -
          .25;
      walls.add((points: points, light: light.clamp(-1, 1)));
    }
    return (outline: _convexHull([...frontFace, ...backFace]), walls: walls);
  }
}

List<MockupShellPoint> _perimeter(
  double x,
  double width,
  double height,
  MockupCorners c, {
  double top = 0,
}) {
  final limit = math.min(width, height) / 2;
  final points = <MockupShellPoint>[];
  void corner(double edgeX, double edgeY, double radius, int quadrant) {
    final r = radius.clamp(0.0, limit);
    final cx = edgeX + (quadrant == 0 || quadrant == 3 ? r : -r);
    final cy = edgeY + (quadrant < 2 ? r : -r);
    // Include both tangents to every arc. The following straight edge then
    // joins exact tangent points regardless of the radius at either end.
    const steps = 12;
    for (var step = 0; step <= steps; step++) {
      final a = math.pi + (quadrant + step / steps) * math.pi / 2;
      points.add((x: cx + r * math.cos(a), y: top + cy + r * math.sin(a)));
    }
  }

  corner(x, 0, c.topLeft, 0);
  corner(x + width, 0, c.topRight, 1);
  corner(x + width, height, c.bottomRight, 2);
  corner(x, height, c.bottomLeft, 3);
  return points;
}

MockupShellPoint _atDepth(List<double> m, MockupShellPoint p, double z) {
  final w = m[3] * p.x + m[7] * p.y + m[11] * z + m[15];
  return (
    x: (m[0] * p.x + m[4] * p.y + m[8] * z + m[12]) / w,
    y: (m[1] * p.x + m[5] * p.y + m[9] * z + m[13]) / w,
  );
}

double _cross(MockupShellPoint a, MockupShellPoint b, MockupShellPoint c) =>
    (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x);

double _twiceArea(List<MockupShellPoint> q) =>
    _cross(q[0], q[1], q[2]) + _cross(q[0], q[2], q[3]);

/// The projection of the convex, solid chassis covers the hull of its two
/// projected caps. Filling it once prevents AA cracks between wall segments.
List<MockupShellPoint> _convexHull(List<MockupShellPoint> points) {
  final sorted = points.toSet().toList()
    ..sort((a, b) => a.x == b.x ? a.y.compareTo(b.y) : a.x.compareTo(b.x));
  List<MockupShellPoint> half(Iterable<MockupShellPoint> path) {
    final hull = <MockupShellPoint>[];
    for (final p in path) {
      while (hull.length >= 2 &&
          _cross(hull[hull.length - 2], hull.last, p) <= 0) {
        hull.removeLast();
      }
      hull.add(p);
    }
    if (hull.isNotEmpty) hull.removeLast();
    return hull;
  }

  return [...half(sorted), ...half(sorted.reversed)];
}

/// Projected chassis for a folding device’s vector frame.
library;

import 'dart:math' as math;

import 'package:coui_core/src/component/contracts/mockup/mockup_device_rect.dart';
import 'package:coui_core/src/component/contracts/mockup/mockup_profile.dart';
import 'package:coui_core/src/component/contracts/mockup_foldable/mockup_fold.dart';

part 'mockup_optics.dart';

/// Coordinates in the folding stage after perspective division.
typedef MockupShellPoint = ({double x, double y});

/// A visible surface joining corresponding segments of the two face outlines.
/// The light value is the signed response to a top-left light, from -1 to 1.
typedef MockupShellWall = ({
  List<MockupShellPoint> points,
  double light,
  List<double> finishTints,
});

/// A satin finish across a projected side. The gradient is perpendicular
/// to the visible lip so it follows the thickness even on long, tilted edges.
extension MockupRailFinish on MockupShellWall {
  /// The middle of each rim, projected onto the normal to the front rim.
  ({MockupShellPoint start, MockupShellPoint end}) get gradientAxis {
    final front = points.first;
    final frontEnd = points.last;
    final back = points[points.length ~/ 2 - 1];
    final backEnd = points[points.length ~/ 2];
    final start = (
      x: (front.x + frontEnd.x) / 2,
      y: (front.y + frontEnd.y) / 2,
    );
    final dx = (back.x + backEnd.x) / 2 - start.x;
    final dy = (back.y + backEnd.y) / 2 - start.y;
    final nx = front.y - frontEnd.y;
    final ny = frontEnd.x - front.x;
    final lengthSquared = nx * nx + ny * ny;
    if (lengthSquared == 0) {
      return (start: start, end: (x: start.x + dx, y: start.y + dy));
    }
    final depth = (dx * nx + dy * ny) / lengthSquared;
    return (
      start: start,
      end: (x: start.x + depth * nx, y: start.y + depth * ny),
    );
  }

  /// Material stops from inner glass to outer shell.
  static const stops = [0.0, .32, .68, 1.0];
}

/// An opaque silhouette under the live face and the lit walls of one slab.
typedef MockupSlabShell = ({
  List<MockupShellPoint> outline,
  List<MockupShellWall> walls,
  List<MockupShellPoint> spine,
  List<MockupShellPoint> rearCamera,
  List<List<MockupShellPoint>> buttons,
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
    MockupCorners? fixedRailCorners,
    bool roundedRail = false,
    bool clamshell = false,
  }) {
    // The fitted-cover mask hides the small mismatch between the two screen
    // aspects only while the leaves are physically nested. At wider openings
    // the projected 3D rails and fittings supply their own silhouette.
    final revealEnd = clamshell
        ? 1.5 * coverUntil
        : roundedRail
        ? math.min(
            coverUntil,
            math.atan2(2 * thickness, width / 2) * 180 / math.pi,
          )
        : coverUntil;
    if (isFlat || !cover.visible || angle > 0 && angle >= revealEnd) {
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
    // Book keys sit on the fixed leaf. Its free edge can project beyond
    // the fitted cover even at rest. Keep that sidewall in the backing
    // mask, using the same bevel rings and tangents as the physical slab.
    if (!clamshell && roundedRail && fixedRailCorners != null) {
      final limit = math.min(half, height) / 2;
      final top = fixedRailCorners.topRight.clamp(0.0, limit);
      final bottom = height - fixedRailCorners.bottomRight.clamp(0.0, limit);
      for (final t in _kRoundedRailDepths) {
        final x = width + _railBulge(thickness, t);
        for (final y in [top, bottom]) {
          face.add(_atDepth(innerRight.matrix, (x: x, y: y), -t * thickness));
        }
      }
      if (angle == 0) return _convexHull(face);
    }
    if (angle == 0) return face;

    if (clamshell && coverBody.width > 0 && coverBody.height > 0) {
      // The cover glass fits within a half-stage. Once it faces the viewer,
      // its rounded hinge-side corners, not the square cut through the open
      // inner glass, define the top of the closed assembly.
      final t = ((angle - coverUntil) / (revealEnd - coverUntil)).clamp(
        0.0,
        1.0,
      );
      final hingeReveal = t * t * (3 - 2 * t);
      final opening = math.min<double>(1, angle / coverUntil);
      final depth = -2 * thickness * opening;
      final points = [...face];
      for (final p in closed) {
        final y = p.y + coverBody.top;
        final across = (p.x - coverBody.left) / coverBody.width;
        // The free edge lifts away independently of the nested hinge end.
        // By handoff it exposes the live inner glass under the moving lid.
        // Only the nested hinge needs a mask. Release the whole free-end
        // radius together, including the rounded metal outside the glass.
        final freeEnd = (2 * across).clamp(0.0, 1.0);
        final reveal = math.max(hingeReveal, freeEnd * opening);
        final lip = thickness * .32;

        final along = p.y / coverBody.height * height;
        final nested = _atDepth(cover.matrix, (x: p.x, y: y), depth);
        for (final (matrix, x) in [
          (innerLeft.matrix, half - across * half),
          (innerRight.matrix, half + across * half),
        ]) {
          for (final z in [0.0, -thickness]) {
            final opened = _atDepth(matrix, (
              x: x + (x < half ? -lip : lip) * across,
              y: along + lip * (2 * p.y / coverBody.height - 1),
            ), z);
            points.add((
              x: nested.x + reveal * (opened.x - nested.x),
              y: nested.y + reveal * (opened.y - nested.y),
            ));
          }
        }
      }
      return _convexHull(points);
    }
    final reveal = angle / revealEnd;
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

  /// Volume rocker and lock key in their leaf's frame, including at 180°.
  /// A book carries them on the fixed leaf's free edge. A clamshell carries
  /// them along the side of its moving lid, perpendicular to the hinge.
  List<List<MockupShellPoint>> sideButtonOutlines({
    bool clamshell = false,
    CoreMockupDeviceRect? coverBody,
    MockupViewport? innerViewport,
  }) {
    if (thickness <= 0 || width <= 0 || height <= 0) return const [];
    final matrix = clamshell ? innerLeft.matrix : innerRight.matrix;
    final length = clamshell ? width / 2 : height;
    final keys =
        innerViewport?.model.sideButtonLengths ??
        MockupProfile.defaultSideButtonLengths;
    final scale =
        innerViewport?.scaleForWidth(
          innerViewport.hasHorizontalHinge ? height : width,
        ) ??
        1.0;
    // The switch housing seats into the same rounded sidewall as the glass.
    // The lid's back surface can be inset from the inner panel's edge.
    MockupShellPoint projectKey(double along, double z, double rise) {
      final t = -z / thickness;
      final offset = _railBulge(thickness, t) + rise * thickness;
      return _atDepth(
        matrix,
        clamshell
            ? (x: along, y: (coverBody?.top ?? 0) * t - offset)
            : (x: width + offset, y: along),
        z,
      );
    }

    final depth = thickness * .52;
    final radius = depth / 2;
    final corners = (
      topLeft: radius,
      topRight: radius,
      bottomLeft: radius,
      bottomRight: radius,
    );
    return [
      for (final (start, end, extent) in [
        (0.39, 0.61, keys.volume),
        (0.61, 1.0, keys.lock),
      ])
        _convexHull([
          for (final p in _perimeter(
            0,
            depth,
            math.min(extent * scale, length * (end - start)),
            corners,
          ))
            for (final rise in [-.04, .38])
              projectKey(start * length + p.y, -thickness * .76 + p.x, rise),
        ]),
    ];
  }

  /// Projects the right and left slabs in paint order. Corners are the
  /// outer frame radii in stage units. All positions share the matrices that
  /// draw the content, including at an edge-on pose.
  List<MockupSlabShell> slabShells({
    required MockupCorners innerCorners,
    required MockupCorners coverCorners,
    CoreMockupDeviceRect? coverBody,
    bool roundedRail = false,
    bool rearCamera = false,
    bool sideButtons = false,
    MockupViewport? buttonViewport,
  }) {
    if ((isFlat && !roundedRail) ||
        width <= 0 ||
        height <= 0 ||
        thickness <= 0) {
      return const [];
    }
    // A key on the near wall must paint over that wall, but under the glass
    // and any nearer leaf. On the far wall only its exterior silhouette shows.
    final clamshell = buttonViewport?.model.horizontalHinge ?? false;
    final keyMatrix = clamshell ? innerLeft.matrix : innerRight.matrix;
    final mount = clamshell
        ? (x: width / 4, y: (coverBody?.top ?? 0) / 2)
        : (x: width, y: height / 2);
    final along = clamshell
        ? (x: mount.x + 1, y: mount.y)
        : (x: mount.x, y: mount.y + 1);
    final z = -thickness / 2;
    final nearKeys =
        buttonViewport != null &&
        _cross(
              _atDepth(keyMatrix, mount, z),
              _atDepth(keyMatrix, along, z),
              _atDepth(keyMatrix, mount, z + 1),
            ) >
            0;
    final keys = nearKeys || sideButtons
        ? sideButtonOutlines(
            innerViewport: buttonViewport,
            clamshell: clamshell,
            coverBody: coverBody,
          )
        : const <List<MockupShellPoint>>[];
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
      _shell(
        width / 2,
        right,
        right,
        innerRight.matrix,
        yaw,
        roundedRail: roundedRail,
        quarterTurns: buttonViewport?.foldPoseQuarterTurns ?? 0,
        hingeMount: coverBody,
        rearCamera: rearCamera,
        buttons: clamshell ? const [] : keys,
      ),
      _shell(
        0,
        left,
        rear,
        innerLeft.matrix,
        yaw + turn,
        coverBody: coverBody,
        buttons: clamshell ? keys : const [],
        roundedRail: roundedRail,
        quarterTurns: buttonViewport?.foldPoseQuarterTurns ?? 0,
      ),
    ];
  }

  MockupSlabShell _shell(
    double x,
    MockupCorners frontCorners,
    MockupCorners rearCorners,
    List<double> matrix,
    double rotation, {
    required int quarterTurns,
    required List<List<MockupShellPoint>> buttons,
    required bool roundedRail,
    CoreMockupDeviceRect? hingeMount,
    CoreMockupDeviceRect? coverBody,
    bool rearCamera = false,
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
    // Each ring has the same arc samples. Project the rounded lip and both
    // glass tangents from 3D so the bevel follows the corners in either axis.
    final levels = roundedRail ? _kRoundedRailDepths : const [0.0, 1.0];
    final rings = <List<MockupShellPoint>>[];
    final walls = <MockupShellWall>[];
    if (roundedRail) {
      // The front bevel rolls onto the face, up to its glass-side tangent.
      // Leave both hinge edges at the pivot so the open display has no seam.
      final lip = math.min(thickness * .20, math.min(width / 8, height / 8));
      final tangent = _perimeter(
        x == 0 ? lip : x,
        width / 2 - lip,
        height - 2 * lip,
        (
          topLeft: frontCorners.topLeft - lip,
          topRight: frontCorners.topRight - lip,
          bottomLeft: frontCorners.bottomLeft - lip,
          bottomRight: frontCorners.bottomRight - lip,
        ),
        top: lip,
      );
      rings.add([for (final p in tangent) _atDepth(matrix, p, 0)]);
    }
    for (final t in levels) {
      final bulge = roundedRail ? _railBulge(thickness, t) : 0.0;
      final ring = <MockupShellPoint>[];
      for (var i = 0; i < front.length; i++) {
        final normal = _arcNormals[i];
        final a = front[i];
        final b = rear[i];
        final px = a.x + t * (b.x - a.x) + bulge * normal.x;
        ring.add(
          _atDepth(matrix, (
            x: x == 0 ? math.min(width / 2, px) : math.max(width / 2, px),
            y: a.y + t * (b.y - a.y) + bulge * normal.y,
          ), -t * thickness),
        );
      }
      rings.add(ring);
    }
    final lightDirection = _stageKeyLight(quarterTurns);
    final cs = math.cos(rotation);
    final sn = math.sin(rotation);
    for (var i = 0; i < front.length; i++) {
      final j = (i + 1) % front.length;
      final dx = front[j].x - front[i].x + rear[j].x - rear[i].x;
      final dy = front[j].y - front[i].y + rear[j].y - rear[i].y;
      final length = math.sqrt(dx * dx + dy * dy);
      if (length == 0) continue;
      final diffuse =
          (-.40 * dy * math.cos(rotation) +
              .75 * dx -
              .25 * dy * math.sin(rotation)) /
          length;
      final light = (diffuse - .25).clamp(-1.0, 1.0);
      // Adjacent visible bands form one side of the rail. Paint it once,
      // from glass tangent to silhouette, with no internal polygon edges.
      int? firstRing;
      for (var band = 1; band <= rings.length; band++) {
        final visible =
            band < rings.length &&
            _twiceArea([
                  rings[band - 1][i],
                  rings[band][i],
                  rings[band][j],
                  rings[band - 1][j],
                ]) >
                .000001;
        if (visible) {
          firstRing ??= band - 1;
        } else if (firstRing != null) {
          walls.add((
            points: [
              for (var k = firstRing; k < band; k++) rings[k][i],
              for (var k = band - 1; k >= firstRing; k--) rings[k][j],
            ],
            light: roundedRail ? light : light * .6,
            // Sample the normal as it turns from the front lip onto the wall.
            // Diffuse metal and the reflected softbox use the same scene light.
            finishTints: [
              for (final arc in MockupRailFinish.stops)
                _metalTint(
                  dy / length,
                  -dx / length,
                  cs,
                  sn,
                  arc,
                  lightDirection,
                ),
            ],
          ));
          firstRing = null;
        }
      }
    }

    // CoUI industrial-design details in chassis coordinates. They sit
    // behind the solid frame and only their unoccluded silhouette is seen.
    final spine = <MockupShellPoint>[];
    if (roundedRail && x != 0) {
      // A joint on the bisector stays behind the two glass planes. Its
      // end caps are visible through the notch between the curved rails.
      final radius = thickness * .48;
      final cx = width / 2 - radius * math.sin(turn / 2);
      final cz = -radius * math.cos(turn / 2);
      final nested = math.sin(turn / 2);
      final capInset = math.min(thickness, height / 4) * nested;
      final top = (hingeMount?.top ?? 0) * nested + capInset;
      final bottom =
          height -
          (height - (hingeMount?.height ?? height) - (hingeMount?.top ?? 0)) *
              nested -
          capInset;
      // The back plate carries the hinge into the chassis. It bridges the
      // recess when the fitted cover glass ends short of the physical pivot.
      for (final y in [top, bottom]) {
        spine.add(
          _atDepth(matrix, (
            x: width / 2 + (hingeMount?.left ?? 0) + radius,
            y: y,
          ), -radius),
        );
      }
      for (var i = 0; i < 24; i++) {
        final a = 2 * math.pi * i / 24;
        for (final y in [top, bottom]) {
          spine.add(
            _atDepth(matrix, (
              x: cx + radius * math.cos(a),
              y: y,
            ), cz + radius * math.sin(a)),
          );
        }
      }
    }
    final camera = <MockupShellPoint>[];
    if (rearCamera) {
      final radius = math.min(height * .083, width * .072);
      final cx = width - radius - thickness * .08;
      final cy = height * .24;
      for (var i = 0; i < 40; i++) {
        final a = 2 * math.pi * i / 40;
        for (final depth in [1.0, 2.9]) {
          camera.add(
            _atDepth(matrix, (
              x: cx + radius * math.cos(a),
              y: cy + radius * math.sin(a),
            ), -thickness * depth),
          );
        }
      }
    }
    return (
      outline: _convexHull(rings.expand((r) => r).toList()),
      walls: walls,
      spine: _convexHull(spine),
      rearCamera: _convexHull(camera),
      buttons: buttons,
    );
  }
}

typedef _Light = ({double x, double y, double z});

// A broad studio light above and left of the viewer. Rotate it back into
// the fold stage to keep it fixed in the room when the device turns.
_Light _stageKeyLight(int quarterTurns) {
  const x = -.48;
  const y = -.64;
  final (lx, ly) = switch (quarterTurns % 4) {
    1 => (y, -x),
    2 => (-x, -y),
    3 => (-y, x),
    _ => (x, y),
  };
  return (x: lx, y: ly, z: .60);
}

double _metalTint(
  double edgeX,
  double edgeY,
  double cs,
  double sn,
  double arc,
  _Light light,
) {
  final tilt = arc * math.pi / 2;
  final side = math.sin(tilt);
  final front = math.cos(tilt);
  final nx = cs * edgeX * side + sn * front;
  final ny = edgeY * side;
  final nz = cs * front - sn * edgeX * side;
  final diffuse = nx * light.x + ny * light.y + nz * light.z;
  // Blinn halfway vector between the light and the front-facing camera.
  final halfway = (diffuse + nz) / math.sqrt(2 + 2 * light.z);
  final highlight = math.pow(math.max(0.0, halfway), 18);
  return -.30 + .36 * math.max(0.0, diffuse) + .60 * highlight;
}

double _railBulge(double thickness, double depthFraction) =>
    .32 * thickness * math.sin(depthFraction * math.pi);

const _kRoundedRailDepths = [0.0, .12, .32, .68, .88, 1.0];
const _kArcSteps = 12;

final _arcNormals = List<MockupShellPoint>.generate(4 * (_kArcSteps + 1), (
  index,
) {
  final quadrant = index ~/ (_kArcSteps + 1);
  final step = index % (_kArcSteps + 1);
  final a = math.pi + (quadrant + step / _kArcSteps) * math.pi / 2;
  return (x: math.cos(a), y: math.sin(a));
}, growable: false);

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
    for (var step = 0; step <= _kArcSteps; step++) {
      final a = math.pi + (quadrant + step / _kArcSteps) * math.pi / 2;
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

part of 'mockup_slab_shell.dart';

/// One visible face of a CoUI glass or lens mesh, projected into the stage.
typedef MockupOpticalFacet = ({List<MockupShellPoint> points, int rgb});

/// A soft reflection projected onto a single rounded glass surface.
typedef MockupGlassReflection = ({
  List<MockupShellPoint> outline,
  MockupShellPoint start,
  MockupShellPoint end,
  double opacity,
});

/// Optical parts in the paint order of their respective leaves.
typedef MockupFoldOptics = ({
  List<MockupOpticalFacet> rearCamera,
  List<MockupOpticalFacet> rightGlass,
  List<MockupOpticalFacet> leftGlass,
  List<MockupOpticalFacet> cover,
  MockupGlassReflection? rightReflection,
  MockupGlassReflection? leftReflection,
  MockupGlassReflection? coverReflection,
});

typedef _GlassFrame = ({
  CoreMockupDeviceRect screen,
  MockupCorners corners,
  List<CoreMockupDeviceRect> lenses,
});

/// Model-space geometry for the vector artwork. Depths are visual estimates
/// relative to the slab. They are independent of captured screen measurements.
extension MockupOpticsProjection on CoreMockupFoldPose {
  /// The screen and its inspection overlay stay on the image plane beneath the
  /// cover glass. Cylindrical camera barrels are mounted on the *outside*.
  MockupFoldOptics optics({
    required MockupViewport innerViewport,
    required MockupViewport coverViewport,
    required double coverWidth,
    required bool showCamera,
  }) {
    const empty = <MockupOpticalFacet>[];
    if (isFlat || thickness <= 0 || width <= 0 || height <= 0) {
      return (
        rearCamera: empty,
        rightGlass: empty,
        leftGlass: empty,
        cover: empty,
        rightReflection: null,
        leftReflection: null,
        coverReflection: null,
      );
    }
    final glassDepth = thickness * .10;
    final inner = _glassFrame(innerViewport, width, height);
    final lid = _glassFrame(coverViewport, coverWidth, height);
    final screen = inner.screen;
    final c = inner.corners;
    List<MockupShellPoint> innerEdge(bool right) {
      final half = width / 2;
      final x = right ? half : screen.left;
      final w = right ? screen.left + screen.width - half : half - x;
      return _perimeter(x, w, screen.height, (
        topLeft: right ? 0.0 : c.topLeft,
        bottomLeft: right ? 0.0 : c.bottomLeft,
        topRight: right ? c.topRight : 0.0,
        bottomRight: right ? c.bottomRight : 0.0,
      ), top: screen.top);
    }

    List<MockupOpticalFacet> innerGlass(CoreMockupFoldPart part, bool right) {
      if (!part.visible) return empty;
      final edge = innerEdge(right);
      final half = width / 2;
      // The folding glass is a continuous sheet. There is no cut wall at
      // the hinge, and the image plane meets the adjacent sheet at z = 0.
      final mesh = _OpticalMesh(part.matrix)
        ..glass(edge, glassDepth, base: -glassDepth, hinge: half);
      return mesh.faces;
    }

    final outer = _OpticalMesh(cover.matrix);
    final r = lid.screen;
    final coverEdge = _perimeter(
      r.left,
      r.width,
      r.height,
      lid.corners,
      top: r.top,
    );
    outer.glass(coverEdge, glassDepth);
    final flip = coverViewport.model.horizontalHinge;
    if (showCamera && flip) {
      for (final lens in lid.lenses) {
        outer.lens(lens, base: glassDepth, rise: thickness * .63);
      }
    }
    final rear = _OpticalMesh(innerRight.matrix);
    if (showCamera && !flip) {
      // The book's CoUI rear housing is on the outer side of the fixed leaf.
      final radius = math.min(height * .083, width * .072);
      rear.lens(
        (
          left: width - 2 * radius - thickness * .08,
          top: height * .24 - radius,
          width: radius * 2,
          height: radius * 2,
        ),
        base: -thickness,
        rise: -thickness * 1.9,
      );
    }
    final light = _stageKeyLight(innerViewport.foldPoseQuarterTurns);
    MockupGlassReflection? reflection(
      CoreMockupFoldPart part,
      List<MockupShellPoint> edge,
      double rotation,
      double depth,
    ) {
      if (!part.visible) return null;
      final sn = math.sin(rotation);
      final facing = math.cos(rotation);
      final strength = .22 * sn.abs() * math.max(0.0, facing);
      if (strength < .0001) return null;
      // The reflection sweeps across the finite glass as the reflected
      // viewing ray turns past the softbox. Clip it to this leaf's glass.
      final left = edge.map((p) => p.x).reduce(math.min);
      final right = edge.map((p) => p.x).reduce(math.max);
      final span = right - left;
      final center =
          (left + right) / 2 +
          span * (.65 * math.sin(2 * rotation) - light.x * .6);
      final y = (edge.first.y + edge[edge.length ~/ 2].y) / 2;
      final spread = .53 * span;
      return (
        outline: [for (final p in edge) _atDepth(part.matrix, p, depth)],
        start: _atDepth(part.matrix, (
          x: center - spread,
          y: y - spread * light.y * .4,
        ), depth),
        end: _atDepth(part.matrix, (
          x: center + spread,
          y: y + spread * light.y * .4,
        ), depth),
        opacity: strength,
      );
    }

    return (
      rightReflection: reflection(innerRight, innerEdge(true), yaw, 0),
      leftReflection: reflection(innerLeft, innerEdge(false), yaw + turn, 0),
      coverReflection: reflection(
        cover,
        coverEdge,
        yaw + turn - math.pi,
        glassDepth,
      ),
      rearCamera: rear.faces,
      rightGlass: innerGlass(innerRight, true),
      leftGlass: innerGlass(innerLeft, false),
      cover: outer.faces,
    );
  }
}

_GlassFrame _glassFrame(MockupViewport viewport, double width, double height) {
  final w = viewport.hasHorizontalHinge ? height : width;
  final h = viewport.hasHorizontalHinge ? width : height;
  final frame = viewport.fitFrame(w, h);
  final scale = frame.scale;
  final c = viewport.cornersInFoldPose;
  return (
    screen: viewport.rectInFoldPose(frame.screen, w, h),
    corners: (
      topLeft: c.topLeft * scale,
      topRight: c.topRight * scale,
      bottomLeft: c.bottomLeft * scale,
      bottomRight: c.bottomRight * scale,
    ),
    lenses: [
      for (final lens in viewport.cameraBounds)
        viewport.rectInFoldPose(
          (
            left: frame.screen.left + lens.left * scale,
            top: frame.screen.top + lens.top * scale,
            width: lens.width * scale,
            height: lens.height * scale,
          ),
          w,
          h,
        ),
    ],
  );
}

typedef _Vertex = ({double x, double y, double z});

class _OpticalMesh {
  _OpticalMesh(this.matrix);
  final List<double> matrix;
  final _faces = <({double depth, MockupOpticalFacet face})>[];

  List<MockupOpticalFacet> get faces {
    _faces.sort((a, b) => a.depth.compareTo(b.depth));
    return [for (final f in _faces) f.face];
  }

  void _face(
    List<_Vertex> vertices,
    int rgb, {
    List<MockupShellPoint>? aperture,
  }) {
    var points = <MockupShellPoint>[];
    var depth = 0.0;
    for (final p in vertices) {
      points.add(_atDepth(matrix, (x: p.x, y: p.y), p.z));
      depth +=
          matrix[2] * p.x + matrix[6] * p.y + matrix[10] * p.z + matrix[14];
    }
    var area = 0.0;
    for (var i = 1; i + 1 < points.length; i++) {
      area += _cross(points.first, points[i], points[i + 1]);
    }
    if (area <= .000001) return;
    // The recessed glass is seen only through the opening in the lip, even
    // where mean polygon depths alone cannot resolve the overlap.
    if (aperture != null) {
      points = _throughAperture(points, aperture);
      if (points.length < 3) return;
    }
    _faces.add((
      depth: depth / vertices.length,
      face: (points: points, rgb: rgb),
    ));
  }

  void glass(
    List<MockupShellPoint> edge,
    double depth, {
    double base = 0,
    double? hinge,
  }) {
    for (var i = 0; i < edge.length; i++) {
      final a = edge[i];
      final b = edge[(i + 1) % edge.length];
      if (hinge != null &&
          (a.x - hinge).abs() < .00001 &&
          (b.x - hinge).abs() < .00001) {
        continue;
      }
      _face([
        (x: a.x, y: a.y, z: base + depth),
        (x: a.x, y: a.y, z: base),
        (x: b.x, y: b.y, z: base),
        (x: b.x, y: b.y, z: base + depth),
      ], 0x42545b);
    }
  }

  void lens(
    CoreMockupDeviceRect box, {
    required double base,
    required double rise,
  }) {
    const segments = 40;
    List<_Vertex> ring(double radius, double level) => [
      for (var i = 0; i < segments; i++)
        (
          x:
              box.left +
              box.width *
                  (.5 + radius * .5 * math.cos(2 * math.pi * i / segments)),
          y:
              box.top +
              box.height *
                  (.5 +
                      radius *
                          .5 *
                          math.sin(2 * math.pi * i / segments) *
                          rise.sign),
          z: base + rise * level,
        ),
    ];
    // The lip surrounds a recessed lens. Each neighbouring pair of rings is
    // connected in 3D, including the annulus through which the optic is seen.
    final aperture = ring(
      .82,
      1,
    ).map((v) => _atDepth(matrix, (x: v.x, y: v.y), v.z)).toList();
    var previous = ring(.94, 0);
    for (final step in const [
      (radius: 1.0, level: .12, rgb: 0x383b40),
      (radius: 1.0, level: .82, rgb: 0x454950),
      (radius: .94, level: 1.0, rgb: 0x787e87),
      (radius: .82, level: 1.0, rgb: 0x4c5058),
      (radius: .78, level: .86, rgb: 0x242a32),
      (radius: .59, level: .88, rgb: 0x15222e),
      (radius: .44, level: .89, rgb: 0x0c141c),
    ]) {
      final next = ring(step.radius, step.level);
      for (var i = 0; i < segments; i++) {
        final j = (i + 1) % segments;
        final a = 2 * math.pi * (i + .5) / segments;
        final light = .84 + .16 * (math.cos(a) * matrix[10] - .6 * math.sin(a));
        int channel(int shift) =>
            (((step.rgb >> shift) & 255) * light).round().clamp(0, 255);
        _face(
          [
            next[i],
            previous[i],
            previous[j],
            next[j],
          ],
          channel(16) << 16 | channel(8) << 8 | channel(0),
          aperture: step.radius < .82 ? aperture : null,
        );
      }
      previous = next;
    }
    _face(previous, 0x080d14, aperture: aperture);
  }
}

// Intersect a projected optical face with its convex, front-facing opening.
List<MockupShellPoint> _throughAperture(
  List<MockupShellPoint> face,
  List<MockupShellPoint> rim,
) {
  var result = face;
  for (var i = 0; i < rim.length && result.isNotEmpty; i++) {
    final a = rim[i];
    final b = rim[(i + 1) % rim.length];
    if (result.every((point) => _cross(a, b, point) >= 0)) continue;
    final clipped = <MockupShellPoint>[];
    var previous = result.last;
    var previousSide = _cross(a, b, previous);
    for (final point in result) {
      final side = _cross(a, b, point);
      if ((previousSide >= 0) != (side >= 0)) {
        final t = previousSide / (previousSide - side);
        clipped.add((
          x: previous.x + t * (point.x - previous.x),
          y: previous.y + t * (point.y - previous.y),
        ));
      }
      if (side >= 0) clipped.add(point);
      previous = point;
      previousSide = side;
    }
    result = clipped;
  }
  return result;
}

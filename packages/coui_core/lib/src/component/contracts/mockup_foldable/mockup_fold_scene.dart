part of 'mockup_fold.dart';

/// Inspection views of a display mounted on the outside and a display spanning
/// the two inside leaves. The hinge angle is physical in both views.
final class CoreFoldDisplayCamera {
  /// Use active-display framing for this model.
  const CoreFoldDisplayCamera();

  /// Blend the camera aim over the approach to the display handoff.
  /// The camera is already turning outwards before the cover becomes live.
  double innerViewWeight(double angle, {double handoff = 45}) =>
      CoreMockupFold._smoothStep(handoff - 37, handoff + 21, angle);

  /// Camera rotation interpolated between cover tracking and an inside view
  /// that frames the two leaves equally. App activation is independent.
  double yaw(
    double angle,
    double turn,
    CoreMockupFoldScreen screen, {
    double handoff = 45,
  }) {
    final outside = .60 * angle * math.pi / 180;
    return outside +
        (-turn / 2 - outside) * innerViewWeight(angle, handoff: handoff);
  }

  /// The display emits its own light. Its glass reflects more at grazing
  /// incidence, independently of the metal rails' directional illumination.
  double glassShade(double tilt) =>
      math.pow(1 - math.cos(tilt).abs(), 5).toDouble();

  /// Cubic approximation of a damped hinge coming to rest at the preset.
  CoreCubicBezier get curve => (x1: .32, y1: 0, x2: .28, y2: 1);

  /// Preset duration for a travel distance in degrees.
  Duration durationFor(double degrees) => Duration(
    milliseconds: (260 + 720 * math.sqrt(degrees.abs().clamp(0, 180) / 180))
        .round(),
  );
}

/// A model-space scene operation. Translations and focal distances are in
/// stage units so the DOM can express them in rem and Canvas in logical px.
sealed class CoreFoldTransform {
  const CoreFoldTransform();
  List<double> get _matrix;
}

/// Translation in the coordinate system of the parent node.
final class CoreFoldTranslation extends CoreFoldTransform {
  const CoreFoldTranslation._(this.x, this.y, this.z);

  /// Horizontal displacement.
  final double x;

  /// Vertical displacement.
  final double y;

  /// Displacement towards the camera.
  final double z;
  @override
  List<double> get _matrix => _translation(x, y, z);
}

/// Rigid rotation around the vertical hinge axis.
final class CoreFoldRotation extends CoreFoldTransform {
  const CoreFoldRotation._(this.radians);

  /// Rotation in radians.
  final double radians;
  @override
  List<double> get _matrix => _turnAbout(0, radians);
}

/// Perspective projection from a finite camera distance.
final class CoreFoldPerspective extends CoreFoldTransform {
  const CoreFoldPerspective._(this.distance);

  /// Distance from the camera to the plane at unit magnification.
  final double distance;
  @override
  List<double> get _matrix => _perspective(0, 0, distance);
}

/// A surface inherits its parent's placement. The screen texture, shell and
/// hardware all use the same composed transform.
final class CoreFoldSceneNode {
  CoreFoldSceneNode._(this._parent, this._local);
  final CoreFoldSceneNode? _parent;
  final List<CoreFoldTransform> _local;

  /// Operations in outermost-to-innermost order.
  Iterable<CoreFoldTransform> get transforms sync* {
    if (_parent case final ancestor?) yield* ancestor.transforms;
    yield* _local;
  }

  /// Composed homogeneous matrix, in column-major order.
  late final List<double> matrix = _local.fold(
    _parent?.matrix ?? _translation(0, 0, 0),
    (m, operation) => _multiply(m, operation._matrix),
  );
}

/// A perspective camera observing two rigid leaves joined on one hinge.
/// The cover and walls are children of the leaf that physically carries them.
final class CoreMockupFoldScene {
  CoreMockupFoldScene._(
    double half,
    double height,
    double thickness,
    double distance,
    double depth,
    double trackX,
    double yaw,
    double turn, {
    required bool centerSilhouette,
  }) {
    final camera = <CoreFoldTransform>[
      CoreFoldTranslation._(half, height / 2, 0),
      CoreFoldPerspective._(distance),
      CoreFoldTranslation._(trackX - half, -height / 2, depth),
    ];
    List<CoreFoldTransform> joint(double radians) => [
      CoreFoldTranslation._(half, 0, 0),
      CoreFoldRotation._(radians),
      CoreFoldTranslation._(-half, 0, 0),
    ];
    final body = joint(yaw);
    final hinge = joint(turn);
    final coverMount = [
      CoreFoldTranslation._(half, 0, -thickness),
      const CoreFoldRotation._(math.pi),
    ];
    final leftMount = [
      CoreFoldTranslation._(0, 0, -thickness),
      const CoreFoldRotation._(-math.pi / 2),
    ];
    final rightMount = [
      CoreFoldTranslation._(2 * half, 0, 0),
      const CoreFoldRotation._(math.pi / 2),
    ];
    var offset = 0.0;
    if (centerSilhouette) {
      final r = CoreFoldSceneNode._(null, [...camera, ...body]);
      final l = CoreFoldSceneNode._(r, hinge);
      double at(CoreFoldSceneNode n, double x) =>
          CoreMockupFoldPose.project(n.matrix, x, 0).x;
      final c = CoreFoldSceneNode._(l, coverMount);
      final reach = [
        at(r, half),
        at(r, 2 * half),
        at(l, 0),
        at(CoreFoldSceneNode._(r, rightMount), thickness),
        at(CoreFoldSceneNode._(l, leftMount), 0),
        at(c, 0),
        at(c, half),
      ];
      offset = half - (reach.reduce(math.min) + reach.reduce(math.max)) / 2;
    }
    slide = offset;
    right = CoreFoldSceneNode._(null, [
      if (slide != 0) CoreFoldTranslation._(slide, 0, 0),
      ...camera,
      ...body,
    ]);
    left = CoreFoldSceneNode._(right, hinge);
    cover = CoreFoldSceneNode._(left, coverMount);
    leftEdge = CoreFoldSceneNode._(left, leftMount);
    rightEdge = CoreFoldSceneNode._(right, rightMount);
  }

  /// Fixed leaf's inner screen.
  late final CoreFoldSceneNode right;

  /// Moving leaf's inner screen.
  late final CoreFoldSceneNode left;

  /// Outer screen mounted on the moving leaf.
  late final CoreFoldSceneNode cover;

  /// Free edge of the moving leaf.
  late final CoreFoldSceneNode leftEdge;

  /// Free edge of the fixed leaf.
  late final CoreFoldSceneNode rightEdge;

  /// Horizontal offset when centring the projected silhouette.
  late final double slide;
}

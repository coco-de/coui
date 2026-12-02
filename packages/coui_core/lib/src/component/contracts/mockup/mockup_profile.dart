/// Offline measurements for a simulated app window. All rectangles use the
/// screen's top-left origin. Insets are relative to the selected window.
library;

import 'dart:math' as math;

import 'package:coui_core/src/component/contracts/mockup/mockup_device_rect.dart';
import 'package:coui_core/src/component/contracts/mockup_foldable/mockup_fold.dart';
import 'package:meta/meta.dart';

/// Which rectangle owns the child slot.
enum MockupContentFit {
  /// Use the complete app window, including obscured edges.
  fullScreen,

  /// Inset the app window once when a complete safe area is available.
  safeArea,
}

/// Physical display on the selected device.
enum MockupDisplay {
  /// Primary display of a single-screen device.
  main,

  /// Outward-facing display on the closed body.
  cover,

  /// Display spanning the open body.
  inner,
}

/// Interface orientation of this capture, including the direction of rotation.
enum MockupRotation {
  /// Upright portrait.
  portrait,

  /// Left landscape interface orientation.
  landscapeLeft,

  /// Right landscape interface orientation.
  landscapeRight,

  /// Inverted portrait.
  portraitUpsideDown,
}

/// Native logical coordinate unit.
enum MockupUnit {
  /// UIKit points.
  pt,

  /// Android density-independent pixels.
  dp,
}

/// Meaning of a screen-coordinate region.
enum MockupRegionKind {
  /// Bounds reported by the display cutout API.
  cutout,

  /// An identified camera exclusion.
  camera,

  /// An OS-reported exclusion whose artwork is unspecified.
  reserved,

  /// A physical hinge obscuring content.
  hinge,

  /// A fold or division region that can separate content.
  foldLine,

  /// An area reserved for system gestures.
  gesture,
}

/// Origin of a group of geometry values.
enum MockupSourceKind {
  /// Collected directly on a physical device.
  hardware,

  /// Collected from an Apple Simulator window.
  simulator,

  /// Collected from an Android Emulator window.
  emulator,

  /// Attributed numeric values from an external reference.
  publicReference,

  /// An explicitly approximate value.
  estimate,
}

/// Platform whose window rules apply.
enum MockupPlatform {
  /// UIKit windows.
  ios,

  /// Android WindowInsets.
  android,
}

/// Hardware form factor.
enum MockupDeviceKind {
  /// A single-screen handset.
  phone,

  /// A single-screen tablet.
  tablet,

  /// A device with cover and inner displays.
  foldable,
}

/// Logical radii in screen coordinates.
typedef MockupCorners = ({
  double topLeft,
  double topRight,
  double bottomRight,
  double bottomLeft,
});

/// Provenance for values collected together. [reference] is a capture ID
/// or public URL. [date] is the capture or reference observation date.
class MockupSource {
  /// Identify the origin of a set of observations.
  const MockupSource({
    required this.kind,
    required this.reference,
    required this.date,
    required this.version,
  });

  /// Classification of this record.
  final MockupSourceKind kind;

  /// Capture path or source URL.
  final String reference;

  /// ISO date of collection or reference observation.
  final String date;

  /// Geometry data revision.
  final String version;
}

/// Native display geometry shared by captures of the same screen.
class MockupDisplaySpec {
  /// Dimensions in portrait logical units, independent of window bounds.
  const MockupDisplaySpec({
    required this.width,
    required this.height,
    required this.scale,
    required this.source,
    this.radius,
    this.corners,
    this.cameraArtwork = const [],
  }) : assert(
         width > 0 && height > 0 && scale > 0,
         'Positive display geometry required.',
       );

  /// Screen width in portrait logical units.
  final double width;

  /// Screen height in portrait logical units.
  final double height;

  /// Physical pixels per logical unit at this display setting.
  final double scale;

  /// Provenance for the fields collected together.
  final MockupSource source;

  /// Uniform screen radius when available.
  final double? radius;

  /// Per-corner radii, when individually available.
  final MockupCorners? corners;

  /// Decorative lens bounds in upright screen coordinates. These belong to
  /// the vector frame and never contribute to observations or safe insets.
  final List<CoreMockupDeviceRect> cameraArtwork;

  /// Convert captured pixels into points or dp.
  double pixelsToLogical(double pixels) => pixels / scale;

  /// Convert points or dp into captured pixels.
  double logicalToPixels(double logical) => logical * scale;
}

/// Distances from the four edges of the app window in its logical units.
class MockupInsets {
  /// Store the four native edge distances before display scaling.
  const MockupInsets({
    required this.top,
    required this.right,
    required this.bottom,
    required this.left,
  }) : assert(
         top >= 0 && right >= 0 && bottom >= 0 && left >= 0,
         'Insets must be nonnegative.',
       );

  /// Distance from the top edge.
  final double top;

  /// Distance from the right edge.
  final double right;

  /// Distance from the bottom edge.
  final double bottom;

  /// Distance from the left edge.
  final double left;

  /// Take the larger distance on each independent edge.
  MockupInsets union(MockupInsets other) => MockupInsets(
    top: math.max(top, other.top),
    right: math.max(right, other.right),
    bottom: math.max(bottom, other.bottom),
    left: math.max(left, other.left),
  );
}

/// One exclusion, gesture strip or division in screen coordinates.
class MockupRegion {
  /// Describe a region using the screen’s top-left origin.
  const MockupRegion(this.kind, this.rect);

  /// Classification of this record.
  final MockupRegionKind kind;

  /// Bounding box in screen coordinates.
  final CoreMockupDeviceRect rect;

  /// Bounds supplied to a fold-aware child. A crease can have a measured
  /// visual band while the content remains continuous across its center.
  CoreMockupDeviceRect get foldBounds {
    if (kind != MockupRegionKind.foldLine) return rect;
    if (rect.height >= rect.width) {
      return (
        left: rect.left + rect.width / 2,
        top: rect.top,
        width: 0,
        height: rect.height,
      );
    }
    return (
      left: rect.left,
      top: rect.top + rect.height / 2,
      width: rect.width,
      height: 0,
    );
  }
}

/// Every axis participates in lookup. [windowMode] can identify a custom
/// split-screen or positioned window without reusing its fullscreen capture.
@immutable
class MockupCondition {
  /// Describe the precise environment requested for a window.
  const MockupCondition({
    required this.osBuild,
    required this.sdk,
    this.display = MockupDisplay.main,
    this.rotation = MockupRotation.portrait,
    this.zoom = 'default',
    this.navigation,
    this.bars = 'visible',
    this.windowMode = 'fullscreen',
    this.foldAngle,
    this.splitView = false,
    this.innerCamera = false,
    this.horizontalToolbar = false,
  });

  /// Display associated with the requested window.
  final MockupDisplay display;

  /// Interface orientation, including left or right landscape.
  final MockupRotation rotation;

  /// OS version and build identifier as reported by the source.
  final String osBuild;

  /// SDK or API level used by the measuring app.
  final String sdk;

  /// Display size or zoom setting.
  final String zoom;

  /// Navigation mode on platforms with selectable system navigation.
  final String? navigation;

  /// System UI visibility setting.
  final String bars;

  /// Identifier for the app window configuration.
  final String windowMode;

  /// Recorded hinge angle in degrees when applicable.
  final double? foldAngle;

  /// Whether the Duo window participates in Split View.
  final bool splitView;

  /// Whether the Duo inner camera is active.
  final bool innerCamera;

  /// Whether the Duo horizontal toolbar is enabled.
  final bool horizontalToolbar;

  /// Select another environment while keeping unspecified axes.
  MockupCondition copyWith({
    MockupDisplay? display,
    MockupRotation? rotation,
    String? osBuild,
    String? sdk,
    String? zoom,
    String? navigation,
    String? bars,
    String? windowMode,
    double? foldAngle,
    bool? splitView,
    bool? innerCamera,
    bool? horizontalToolbar,
  }) => MockupCondition(
    display: display ?? this.display,
    rotation: rotation ?? this.rotation,
    osBuild: osBuild ?? this.osBuild,
    sdk: sdk ?? this.sdk,
    zoom: zoom ?? this.zoom,
    navigation: navigation ?? this.navigation,
    bars: bars ?? this.bars,
    windowMode: windowMode ?? this.windowMode,
    foldAngle: foldAngle ?? this.foldAngle,
    splitView: splitView ?? this.splitView,
    innerCamera: innerCamera ?? this.innerCamera,
    horizontalToolbar: horizontalToolbar ?? this.horizontalToolbar,
  );

  Object get _key => (
    display,
    rotation,
    osBuild,
    sdk,
    zoom,
    navigation,
    bars,
    windowMode,
    foldAngle,
    splitView,
    innerCamera,
    horizontalToolbar,
  );

  @override
  bool operator ==(Object other) =>
      other is MockupCondition && other._key == _key;
  @override
  int get hashCode => _key.hashCode;
}

/// One condition and its observations. Nullable groups remain unmeasured.
class MockupCapture {
  /// Associate one exact condition with the values collected there.
  const MockupCapture({
    required this.id,
    required this.condition,
    required this.source,
    required this.window,
    this.screen,
    this.safeInsets,
    this.systemBars,
    this.cutoutInsets,
    this.regions,
    this.corners,
    this.windowCorners,
    this.foldAngleMeasured = true,
  });

  /// Stable identifier for this entry.
  final String id;

  /// Environment used for lookup.
  final MockupCondition condition;

  /// Provenance for the fields collected together.
  final MockupSource source;

  /// Window bounds relative to the screen origin.
  final CoreMockupDeviceRect window;

  /// Set for captures whose density or screen dimensions differ from default.
  final MockupDisplaySpec? screen;

  /// Safe area supplied directly by the platform.
  final MockupInsets? safeInsets;

  /// Visible system-bar insets reported by the app window.
  final MockupInsets? systemBars;

  /// Raw display-cutout insets, separate from the system bars.
  final MockupInsets? cutoutInsets;

  /// Null means the region list was never collected. An empty capture is [].
  final List<MockupRegion>? regions;

  /// Optional mask for a window that occupies only part of the screen.
  final MockupCorners? windowCorners;

  /// False when the angle is a preview preset for a reference screen.
  final bool foldAngleMeasured;

  /// Per-corner radii, when individually available.
  final MockupCorners? corners;
}

/// Versioned device geometry, available conditions and switching rules.
class MockupProfile {
  /// Define independently sized displays and their recorded windows.
  const MockupProfile({
    required this.id,
    required this.label,
    required this.platform,
    required this.kind,
    required this.displays,
    required this.defaultCondition,
    required this.captures,
    this.navigationModes = const [],
    this.displayCamera,
    this.coverUntil = CoreMockupFold.coverUntil,
    this.partialAngle = CoreMockupFold.halfOpen,
    this.innerRotationOffset = 0,
    this.horizontalHinge = false,
    this.sideButtonLengths = defaultSideButtonLengths,
  }) : assert(coverUntil >= 0 && coverUntil < 180, 'Invalid cover threshold.'),
       assert(
         partialAngle > coverUntil && partialAngle < 180,
         'Invalid partial opening preset.',
       );

  /// Stable identifier for this entry.
  final String id;

  /// Human-readable device name.
  final String label;

  /// Operating system family.
  final MockupPlatform platform;

  /// Classification of this record.
  final MockupDeviceKind kind;

  /// Native geometry indexed by display.
  final Map<MockupDisplay, MockupDisplaySpec> displays;

  /// Initial environment offered by the inspector.
  final MockupCondition defaultCondition;

  /// Versioned observations for exact matching.
  final List<MockupCapture> captures;

  /// Navigation options available for inspection.
  final List<String> navigationModes;

  /// Largest hinge angle that selects the cover display.
  final double coverUntil;

  /// Inspection camera framing for the active display, independent of captures.
  final CoreFoldDisplayCamera? displayCamera;

  /// Model-specific partial-opening preset in degrees.
  final double partialAngle;

  /// Whether the hinge runs across the upright cover, as on a clamshell.
  final bool horizontalHinge;

  /// Artwork lengths along the physical rail, in native logical display units.
  final ({double volume, double lock}) sideButtonLengths;

  /// Compact rocker and lock key used by default on folding frames.
  static const ({double volume, double lock}) defaultSideButtonLengths = (
    volume: 64,
    lock: 38,
  );

  /// Quarter turns from cover to inner coordinates for the same physical pose.
  final int innerRotationOffset;

  /// Translate the physical rotation when switching between differently
  /// mounted displays. A requested rotation on the same display is unchanged.
  MockupRotation rotationFor(MockupCondition condition, MockupDisplay display) {
    if (condition.display == display || innerRotationOffset == 0) {
      return condition.rotation;
    }
    const order = [
      MockupRotation.portrait,
      MockupRotation.landscapeLeft,
      MockupRotation.portraitUpsideDown,
      MockupRotation.landscapeRight,
    ];
    final delta = display == MockupDisplay.inner
        ? innerRotationOffset
        : -innerRotationOffset;
    return order[(order.indexOf(condition.rotation) + delta) % order.length];
  }
}

/// An environment independent of preview size, theme and inspection layers.
class MockupProfileSelection {
  /// Select an exact environment on a specific device.
  const MockupProfileSelection({
    required this.model,
    required this.condition,
    this.previewFoldSafeArea = false,
  });

  /// Allow the preview layout to use safe bounds from a compatible hinge
  /// angle. The current angle's measurement and hardware regions stay exact.
  final bool previewFoldSafeArea;

  /// Selected device profile.
  final MockupProfile model;

  /// Environment used for lookup.
  final MockupCondition condition;

  /// Resolve the active face and match its complete capture condition.
  MockupViewport resolve({double? foldAngle}) {
    var key = condition;
    if (foldAngle != null && model.kind == MockupDeviceKind.foldable) {
      final angle = CoreMockupFold.clampAngle(foldAngle);
      final display = angle <= model.coverUntil
          ? MockupDisplay.cover
          : MockupDisplay.inner;
      key = condition.copyWith(
        foldAngle: angle,
        display: display,
        rotation: model.rotationFor(condition, display),
      );
    }
    final spec = model.displays[key.display];
    if (spec == null) {
      throw ArgumentError.value(
        key.display,
        'display',
        'Unknown display for ${model.id}',
      );
    }
    final capture = model.captures
        .where((entry) => entry.condition == key)
        .singleOrNull;
    MockupViewport? reference;
    if (previewFoldSafeArea &&
        capture == null &&
        foldAngle != null &&
        model.kind == MockupDeviceKind.foldable) {
      var distance = double.infinity;
      for (final record in model.captures) {
        final angle = record.condition.foldAngle;
        if (angle == null ||
            record.condition != key.copyWith(foldAngle: angle)) {
          continue;
        }
        final screen = record.screen ?? spec;
        if (screen.width != spec.width ||
            screen.height != spec.height ||
            screen.scale != spec.scale) {
          continue;
        }
        final candidate = MockupViewport._(
          model,
          record.condition,
          screen,
          record,
        );
        if (candidate.safeRect == null) continue;
        final delta = (angle - foldAngle).abs();
        if (delta < distance || angle == condition.foldAngle) {
          reference = candidate;
          distance = delta;
          if (angle == condition.foldAngle) break;
        }
      }
    }
    return MockupViewport._(
      model,
      key,
      capture?.screen ?? spec,
      capture,
      reference,
    );
  }
}

/// Screen and window geometry resolved for one preview frame.
class MockupViewport {
  const MockupViewport._(
    this.model,
    this.condition,
    this.screen,
    this.capture, [
    this.safeAreaReference,
  ]);

  /// CoUI's vector frame surrounds the measured display in screen units.
  static const rail = 4.0;

  /// Selected device profile.
  final MockupProfile model;

  /// Environment used for lookup.
  final MockupCondition condition;

  /// Native geometry for the active display.
  final MockupDisplaySpec screen;

  /// Exact observation or null when this condition is unmeasured.
  final MockupCapture? capture;

  /// Source of preview-only window and safe-area geometry between poses.
  /// Null for exact observations and for conditions without a matching source.
  final MockupViewport? safeAreaReference;

  /// Display currently carrying the child.
  MockupDisplay get display => condition.display;

  /// Unit used by the raw window and region bounds.
  MockupUnit get unit =>
      model.platform == MockupPlatform.ios ? MockupUnit.pt : MockupUnit.dp;
  bool get _landscape =>
      condition.rotation == MockupRotation.landscapeLeft ||
      condition.rotation == MockupRotation.landscapeRight;

  /// Clockwise turns from the chassis (vertical hinge) into this display.
  int get foldPoseQuarterTurns {
    final rotation = model.rotationFor(condition, MockupDisplay.cover);
    final turns = switch (rotation) {
      MockupRotation.portrait => 0,
      MockupRotation.landscapeLeft => 1,
      MockupRotation.portraitUpsideDown => 2,
      MockupRotation.landscapeRight => 3,
    };
    return (turns + (model.horizontalHinge ? 1 : 0)) % 4;
  }

  /// Axis of the physical hinge in this oriented screen.
  bool get hasHorizontalHinge => foldPoseQuarterTurns.isOdd;

  /// Move a fitted face back to chassis coordinates before projecting it.
  CoreMockupDeviceRect rectInFoldPose(
    CoreMockupDeviceRect box,
    double width,
    double height,
  ) {
    var rect = box;
    var across = width;
    var along = height;
    for (var i = 0; i < foldPoseQuarterTurns; i++) {
      rect = (
        left: rect.top,
        top: across - rect.left - rect.width,
        width: rect.height,
        height: rect.width,
      );
      (across, along) = (along, across);
    }
    return rect;
  }

  /// Corner order of the fitted face before the physical device is rotated.
  MockupCorners get cornersInFoldPose {
    var c = corners;
    for (var i = 0; i < foldPoseQuarterTurns; i++) {
      c = (
        topLeft: c.topRight,
        topRight: c.bottomRight,
        bottomRight: c.bottomLeft,
        bottomLeft: c.topLeft,
      );
    }
    return c;
  }

  /// Oriented logical screen width.
  double get width => _landscape ? screen.height : screen.width;

  /// Oriented logical screen height.
  double get height => _landscape ? screen.width : screen.height;

  /// Uniform drawing fallback for screens with unspecified corner radii.
  double get radius => screen.radius ?? 0;

  /// Radii for the current screen orientation, independent of content insets.
  MockupCorners get corners {
    final measured = capture?.corners;
    if (measured != null) return measured;
    final c =
        screen.corners ??
        (
          topLeft: radius,
          topRight: radius,
          bottomRight: radius,
          bottomLeft: radius,
        );
    return switch (condition.rotation) {
      MockupRotation.portrait => c,
      MockupRotation.landscapeLeft => (
        topLeft: c.bottomLeft,
        topRight: c.topLeft,
        bottomRight: c.topRight,
        bottomLeft: c.bottomRight,
      ),
      MockupRotation.landscapeRight => (
        topLeft: c.topRight,
        topRight: c.bottomRight,
        bottomRight: c.bottomLeft,
        bottomLeft: c.topLeft,
      ),
      MockupRotation.portraitUpsideDown => (
        topLeft: c.bottomRight,
        topRight: c.bottomLeft,
        bottomRight: c.topLeft,
        bottomLeft: c.topRight,
      ),
    };
  }

  /// Window in screen coordinates, or the full display for an unknown capture.
  CoreMockupDeviceRect get window =>
      capture?.window ?? (left: 0, top: 0, width: width, height: height);

  /// Raw system-bar insets when collected.
  MockupInsets? get systemBars => capture?.systemBars;

  /// Native safe insets, or the Android per-edge union for a closed keyboard.
  MockupInsets? get safeInsets {
    final direct = capture?.safeInsets;
    if (direct != null || model.platform != MockupPlatform.android) {
      return direct;
    }
    final cutout = capture?.cutoutInsets;
    return cutout == null ? null : systemBars?.union(cutout);
  }

  /// Regions available to the renderer for this condition.
  List<MockupRegion> get regions => capture?.regions ?? const [];

  /// Camera silhouettes for painting. Captured camera geometry is already
  /// oriented. Static artwork rotates with its display at unmeasured poses.
  Iterable<CoreMockupDeviceRect> get cameraBounds sync* {
    final captured = regions.where(
      (region) => region.kind == MockupRegionKind.camera,
    );
    if (captured.isNotEmpty) {
      for (final region in captured) {
        yield region.rect;
      }
      return;
    }
    for (final r in screen.cameraArtwork) {
      yield switch (condition.rotation) {
        MockupRotation.portrait => r,
        MockupRotation.landscapeLeft => (
          left: screen.height - r.top - r.height,
          top: r.left,
          width: r.height,
          height: r.width,
        ),
        MockupRotation.landscapeRight => (
          left: r.top,
          top: screen.width - r.left - r.width,
          width: r.height,
          height: r.width,
        ),
        MockupRotation.portraitUpsideDown => (
          left: screen.width - r.left - r.width,
          top: screen.height - r.top - r.height,
          width: r.width,
          height: r.height,
        ),
      };
    }
  }

  /// Safe child rectangle including the window origin, when known.
  CoreMockupDeviceRect? get safeRect {
    final edges = safeInsets;
    if (edges == null) return null;
    final w = window;
    return (
      left: w.left + edges.left,
      top: w.top + edges.top,
      width: math.max<double>(0, w.width - edges.left - edges.right),
      height: math.max<double>(0, w.height - edges.top - edges.bottom),
    );
  }

  /// Nonoverlapping parts of the measured window outside its safe rectangle.
  Iterable<CoreMockupDeviceRect> get safeAreaMargins sync* {
    final safe = safeRect;
    if (safe == null) return;
    final w = window;
    final top = safe.top - w.top;
    final bottomY = safe.top + safe.height;
    final bottom = w.top + w.height - bottomY;
    final left = safe.left - w.left;
    final rightX = safe.left + safe.width;
    final right = w.left + w.width - rightX;
    if (top > 0) {
      yield (left: w.left, top: w.top, width: w.width, height: top);
    }
    if (bottom > 0) {
      yield (left: w.left, top: bottomY, width: w.width, height: bottom);
    }
    if (left > 0 && safe.height > 0) {
      yield (left: w.left, top: safe.top, width: left, height: safe.height);
    }
    if (right > 0 && safe.height > 0) {
      yield (left: rightX, top: safe.top, width: right, height: safe.height);
    }
  }

  /// Choose the child rectangle, falling back to the window if unmeasured.
  CoreMockupDeviceRect contentRect(MockupContentFit fit) =>
      fit == MockupContentFit.safeArea ? safeRect ?? window : window;

  /// CoUI frame dimensions in display units, independent of captured insets.
  double get frameRail => model.kind != MockupDeviceKind.foldable
      ? rail
      : model.horizontalHinge
      ? 8
      : 12;

  /// Dark seal between folding glass and the visible metal rim.
  double get glassSeal =>
      model.kind == MockupDeviceKind.foldable ? frameRail / 2 : 0;

  /// Native frame width, including the vector rail on both sides.
  double get bodyWidth => width + 2 * frameRail;

  /// Native frame height.
  double get bodyHeight => height + 2 * frameRail;

  /// Letterbox the frame and screen together in a display-stage rectangle.
  ({double scale, CoreMockupDeviceRect body, CoreMockupDeviceRect screen})
  fitFrame(double stageWidth, double stageHeight) {
    final scale = math.min(scaleForWidth(stageWidth), stageHeight / bodyHeight);
    final left = (stageWidth - bodyWidth * scale) / 2;
    final top = (stageHeight - bodyHeight * scale) / 2;
    final inset = frameRail * scale;
    return (
      scale: scale,
      body: (
        left: left,
        top: top,
        width: bodyWidth * scale,
        height: bodyHeight * scale,
      ),
      screen: (
        left: left + inset,
        top: top + inset,
        width: width * scale,
        height: height * scale,
      ),
    );
  }

  /// Scale used for screen, frame, and inspection layers at this body width.
  double scaleForWidth(double bodyWidth) => bodyWidth / this.bodyWidth;
}

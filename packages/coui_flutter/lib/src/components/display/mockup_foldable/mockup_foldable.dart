import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:coui_flutter/coui_flutter.dart';
import 'package:coui_flutter/src/components/display/mockup/profile_face.dart';
import 'package:flutter/rendering.dart'
    show PaintingContextCallback, RenderProxyBox;

/// Notifies a host that a rasterized screen is needed for the fold effect.
class MockupFoldMotionNotification extends Notification {
  /// True from the first hinge change until the debounced fade finishes.
  const MockupFoldMotionNotification({required this.active});

  /// Whether the glass is moving or its blur is settling.
  final bool active;
}

/// Unified cross-platform folding-device mockup.
///
/// Draws a device that folds down its middle around the caller's screen
/// content. Open, the content is on the inner screen, which spans both
/// halves; shut, it is on the cover screen on the back of the half that folds
/// over. How far the device is folded is the one value [foldAngle] — `180` is
/// open, `0` is shut, and [CoreMockupFold.halfOpen] holds it like a book — and
/// a change moves the device to the new angle.
///
/// The body is not drawn here. Open it is a [MockupDevice] tablet on its
/// side and its cover is a [MockupDevice] phone, both styled through the
/// nested slots of the single [mockupFoldableStyle]. The component keeps the
/// open body's size at every angle; shut, the device stands in its middle.
///
/// What the device adds to its two faces is its status island: where a slab
/// phone has a status bar across the top of its screen, this device keeps a
/// column at the screen's right edge — the cover's camera at its top
/// ([showCamera]), the clock and the status indicator under it
/// ([showStatus]). The content is laid out clear of that column, as it is
/// clear of the gesture bar ([showGestureBar]).
///
/// The content keeps its state when it moves between the two screens. On the
/// inner screen it reads the fold through `FoldScope.of(context)` — one fold
/// down the middle, flat or half opened.
///
/// While the inner screen is bent, at any angle short of flat, its content is
/// drawn from a picture of itself: it takes no input and no focus, and
/// assistive technology does not read it. The picture is taken again
/// whenever the content repaints. A repaint behind a repaint boundary of the
/// content's own — inside a scroll view, say — is not heard of here; such
/// content is caught up with when the device comes to rest and when this
/// widget is rebuilt.
///
/// Example:
/// ```dart
/// MockupFoldable(
///   foldAngle: CoreMockupFold.halfOpen,
///   child: Image.asset('screenshot.png'),
/// )
/// ```
class MockupFoldable extends StatefulWidget
    implements Mockup, CoreMockupFoldableContract<Widget> {
  /// Creates a [MockupFoldable].
  const MockupFoldable({
    required this.child,
    this.frameColor,
    this.profile,
    this.contentFit = .fullScreen,
    this.showSafeArea = false,
    this.measurements = const {},
    this.showCutouts = false,
    this.showHinge = false,
    this.showSystemBars = false,
    super.key,
    this.foldAngle = CoreMockupFoldableContract.defaultFoldAngle,
    this.width,
    this.showCamera = CoreMockupFoldableContract.defaultShowCamera,
    this.showStatus = CoreMockupFoldableContract.defaultShowStatus,
    this.showGestureBar = CoreMockupFoldableContract.defaultShowGestureBar,
    this.screenBrightness,
    this.mockupFoldableStyle,
  });

  /// Explicit colour of this instance’s frame.
  final CoreColor? frameColor;

  /// Selected model, display and measurement conditions.
  final MockupProfileSelection? profile;

  /// Placement of the child inside the selected window.
  final MockupContentFit contentFit;

  /// Draws the measured safe area.
  final bool showSafeArea;

  /// Numeric guides to draw on the active display.
  final Set<MockupMeasurement> measurements;

  /// Draws the measured camera and cutout regions.
  final bool showCutouts;

  /// Draws the fold line and hinge occlusion.
  final bool showHinge;

  /// Draws the raw system bar insets.
  final bool showSystemBars;

  @override
  final Widget child;

  @override
  final double foldAngle;

  @override
  final double? width;

  @override
  final bool showCamera;

  @override
  final bool showStatus;

  @override
  final bool showGestureBar;

  @override
  final CoreBrightness? screenBrightness;

  @override
  final CoreMockupFoldableStyle? mockupFoldableStyle;

  /// Returns a copy of this [MockupFoldable] with the given fields replaced.
  /// All fields default to this instance's current value when omitted.
  MockupFoldable copyWith({
    ValueGetter<CoreColor?>? frameColor,
    ValueGetter<MockupProfileSelection?>? profile,
    MockupContentFit? contentFit,
    bool? showSafeArea,
    Set<MockupMeasurement>? measurements,
    bool? showCutouts,
    bool? showHinge,
    bool? showSystemBars,
    Key? key,
    double? foldAngle,
    double? width,
    bool? showCamera,
    bool? showStatus,
    bool? showGestureBar,
    CoreBrightness? screenBrightness,
    CoreMockupFoldableStyle? mockupFoldableStyle,
    Widget? child,
  }) {
    return MockupFoldable(
      frameColor: frameColor == null ? this.frameColor : frameColor(),
      profile: profile == null ? this.profile : profile(),
      contentFit: contentFit ?? this.contentFit,
      showSafeArea: showSafeArea ?? this.showSafeArea,
      measurements: measurements ?? this.measurements,
      showCutouts: showCutouts ?? this.showCutouts,
      showHinge: showHinge ?? this.showHinge,
      showSystemBars: showSystemBars ?? this.showSystemBars,
      key: key ?? this.key,
      foldAngle: foldAngle ?? this.foldAngle,
      width: width ?? this.width,
      showCamera: showCamera ?? this.showCamera,
      showStatus: showStatus ?? this.showStatus,
      showGestureBar: showGestureBar ?? this.showGestureBar,
      screenBrightness: screenBrightness ?? this.screenBrightness,
      mockupFoldableStyle: mockupFoldableStyle ?? this.mockupFoldableStyle,
      child: child ?? this.child,
    );
  }

  @override
  State<MockupFoldable> createState() => _MockupFoldableState();
}

class _MockupFoldableState extends State<MockupFoldable>
    with TickerProviderStateMixin {
  /// Carries the content from one screen to the other with its state.
  final GlobalKey _contentKey = GlobalKey(debugLabel: 'MockupFoldable content');

  /// Holds the picture the bent inner screen is drawn from.
  final SnapshotController _snapshot = SnapshotController();

  /// Runs one move, 0 to 1, between [_from] and [_to].
  late final AnimationController _controller;
  Timer? _blurQuietTimer;
  late final _blurClock =
      AnimationController(
        vsync: this,
        duration: CoreMockupFold.blurFade,
        value: 1,
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _reportMotion(false);
      });
  late final ValueNotifier<double> _shownAngle;
  bool _motionActive = false;

  void _reportMotion(bool active) {
    if (_motionActive == active) return;
    _motionActive = active;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _motionActive == active) {
        MockupFoldMotionNotification(active: active).dispatch(context);
      }
    });
  }

  void _trackAngle(double angle) {
    if (_shownAngle.value == angle) return;
    _shownAngle.value = angle;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return;
    _reportMotion(true);
    _blurClock.stop();
    if (_blurClock.value != 0) _blurClock.value = 0;
    _blurQuietTimer?.cancel();
    _blurQuietTimer = Timer(CoreMockupFold.blurQuiet, _blurClock.forward);
  }

  late double _from;
  late double _to;
  Curve _curve = Curves.linear;

  /// The screen the content is on, and what it is told about the fold —
  /// the two things the angle decides that the faces are rebuilt for.
  late CoreMockupFoldScreen _activeScreen;
  late CoreFoldState _foldState;
  MockupViewport? _activeViewport;

  double get _coverUntil =>
      widget.profile?.model.coverUntil ?? CoreMockupFold.coverUntil;

  CoreMockupFoldScreen _screenAt(double angle) =>
      CoreMockupFold.activeScreen(angle, threshold: _coverUntil);

  /// The angle the device is drawn at right now.
  double get _angle => CoreMockupFold.clampAngle(
    _from + (_to - _from) * _curve.transform(_controller.value),
  );

  bool get _isBent => !CoreMockupFold.innerIsFlat(_angle);

  /// Semantic layout knob — the widget supplies the design-system
  /// `CoreMockupFoldableStyle.defaultWidth` fallback so the resolvers consume
  /// an already resolved value (the theme cannot override `width`). Single
  /// source of truth shared with the Web resolver.
  double get _width => widget.width ?? CoreMockupFoldableStyle.defaultWidth;

  ResolvedMockupFoldable _resolve({double angleTravel = 180}) =>
      resolveMockupFoldable(
        context,
        widgetWidth: _width,
        angleTravel: angleTravel,
        profile: widget.profile,
        frameColor: widget.frameColor,
        mockupFoldableStyle: widget.mockupFoldableStyle,
      );

  @override
  void initState() {
    super.initState();
    final angle = CoreMockupFold.clampAngle(widget.foldAngle);
    _shownAngle = ValueNotifier(angle);
    _from = angle;
    _to = angle;
    _activeScreen = _screenAt(angle);
    _activeViewport = widget.profile?.resolve(foldAngle: angle);
    _foldState = CoreMockupFold.foldState(angle);
    _snapshot.allowSnapshotting = !CoreMockupFold.innerIsFlat(angle);
    _controller = AnimationController(vsync: this, value: 1)
      ..addListener(_handleTick)
      ..addStatusListener(_handleStatus);
  }

  /// Follows the angle: which screen is live, whether the inner screen is
  /// drawn from a picture, and — when the content changes screen — a fresh
  /// picture, since the old one shows a screen the content has left or not
  /// yet reached.
  void _sync() {
    final angle = _angle;
    _trackAngle(angle);
    final screen = _screenAt(angle);
    final viewport = widget.profile?.resolve(foldAngle: angle);
    final state = CoreMockupFold.foldState(angle);
    _snapshot.allowSnapshotting = !CoreMockupFold.innerIsFlat(angle);
    if (screen == _activeScreen &&
        state == _foldState &&
        viewport?.capture == _activeViewport?.capture &&
        viewport?.safeAreaReference?.capture ==
            _activeViewport?.safeAreaReference?.capture) {
      return;
    }

    final moved = screen != _activeScreen;
    setState(() {
      _activeScreen = screen;
      _activeViewport = viewport;
      _foldState = state;
    });
    if (moved || widget.profile != null) _snapshot.clear();
  }

  void _handleTick() => _sync();

  /// The device has come to rest. A bent screen is drawn again from how its
  /// content looks now: a change that asked for no repaint of its own on the
  /// way — one behind a repaint boundary — is caught up with here.
  void _handleStatus(AnimationStatus status) {
    if (status != .completed) return;

    _from = _to;
    _sync();
    if (_isBent) _snapshot.clear();
  }

  /// Something in the open body asked to be painted again, so a picture of
  /// it is out of date: an image that finished loading, a label rewritten.
  void _handleRepaint() {
    if (mounted && _snapshot.allowSnapshotting) _snapshot.clear();
  }

  void _moveTo(double target) {
    // Read where the device is before the move is redefined.
    final shown = _angle;
    final resolved = _resolve(angleTravel: target - shown);
    if (resolved.duration == Duration.zero) {
      // No move: the device is at the angle at once. The picture is not of
      // the angle, so a caller stepping the angle itself — a slider — does
      // not have it taken again at every step.
      _controller.stop();
      _from = target;
      _to = target;
      _sync();

      return;
    }

    _from = shown;
    _to = target;
    _curve = resolved.curve;
    _controller.duration = resolved.duration;
    _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(MockupFoldable oldWidget) {
    super.didUpdateWidget(oldWidget);
    _activeScreen = _screenAt(_angle);
    _activeViewport = widget.profile?.resolve(foldAngle: _angle);
    final target = CoreMockupFold.clampAngle(widget.foldAngle);
    if (target != _to) {
      _moveTo(target);
    } else if (_isBent) {
      // Rebuilt for something other than the angle: a picture of the open
      // body is of the old build. What repaints says so itself; this also
      // reaches what repaints behind a repaint boundary, which says so to
      // nobody above it.
      _snapshot.clear();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if ((MediaQuery.maybeOf(context)?.disableAnimations ?? false) &&
        _motionActive) {
      _blurQuietTimer?.cancel();
      _blurClock.value = 1;
    }
    if (_controller.isAnimating && _resolve().duration == Duration.zero) {
      _moveTo(_to);
    }
    if (_isBent) _snapshot.clear();
  }

  @override
  void dispose() {
    _blurQuietTimer?.cancel();
    _shownAngle.dispose();
    _blurClock.dispose();
    _controller.dispose();
    _snapshot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resolved = _resolve();
    final onCover = _activeScreen == CoreMockupFoldScreen.cover;
    final content = KeyedSubtree(key: _contentKey, child: widget.child);

    // Both faces are built here, outside the animation, so a move redraws
    // where they stand without rebuilding what they are.
    //
    // Neither face draws a camera or a status bar of its own: this device's
    // are its status island, which each screen draws over its content
    // (`_Screen`) whether or not the content is on it.
    final profile = widget.profile;
    final innerFace = profile == null
        ? MockupDevice(
            frameColor: widget.frameColor,
            device: CoreMockupFoldableLayout.innerDevice,
            orientation: CoreMockupFoldableLayout.innerOrientation,
            width: resolved.innerDeviceWidth,
            showCamera: false,
            showStatusBar: false,
            showGestureBar: widget.showGestureBar,
            screenBrightness: widget.screenBrightness,
            mockupDeviceStyle: resolved.innerDeviceStyle,
            child: _Screen(
              screen: CoreMockupFoldScreen.inner,
              motionOverlay: onCover
                  ? null
                  : _FoldBlur(_blurClock, _shownAngle),
              foldState: _foldState,
              widgetWidth: _width,
              showCamera: widget.showCamera,
              showStatus: widget.showStatus,
              mockupFoldableStyle: widget.mockupFoldableStyle,
              child: onCover ? const SizedBox.shrink() : content,
            ),
          )
        : _profileFace(
            resolved,
            profile,
            onCover: false,
            active: !onCover,
            child: content,
          );
    final coverFace = profile == null
        ? MockupDevice(
            frameColor: widget.frameColor,
            // Both platforms use the same cover device and rotation.
            // ignore: avoid_redundant_argument_values
            device: CoreMockupFoldableLayout.coverDevice,
            // The same statement, for the way the cover is held.
            // ignore: avoid_redundant_argument_values
            orientation: CoreMockupFoldableLayout.coverOrientation,
            width: resolved.coverDeviceWidth,
            showCamera: false,
            showStatusBar: false,
            showGestureBar: widget.showGestureBar,
            screenBrightness: widget.screenBrightness,
            mockupDeviceStyle: resolved.coverDeviceStyle,
            child: _Screen(
              screen: CoreMockupFoldScreen.cover,
              motionOverlay: onCover
                  ? _FoldBlur(_blurClock, _shownAngle)
                  : null,
              widgetWidth: _width,
              showCamera: widget.showCamera,
              showStatus: widget.showStatus,
              mockupFoldableStyle: widget.mockupFoldableStyle,
              child: onCover ? content : const SizedBox.shrink(),
            ),
          )
        : _profileFace(
            resolved,
            profile,
            onCover: true,
            active: onCover,
            child: content,
          );

    final stage = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => _stage(
        resolved,
        CoreMockupFoldPose.compute(
          angle: _angle,
          width: resolved.poseWidth,
          height: resolved.poseHeight,
          thickness: resolved.thickness,
          perspective: resolved.perspective,
          coverUntil: _coverUntil,
          fadeScreens: profile == null,
          clamshell: profile?.model.horizontalHinge ?? false,
          displayCamera: profile?.model.displayCamera,
          book: profile != null && !profile.model.horizontalHinge,
        ),
        innerFace: resolved.quarterTurns != 0
            ? RotatedBox(quarterTurns: -resolved.quarterTurns, child: innerFace)
            : innerFace,
        coverFace: resolved.quarterTurns != 0
            ? RotatedBox(quarterTurns: -resolved.quarterTurns, child: coverFace)
            : coverFace,
      ),
    );
    final nativeStage = resolved.quarterTurns != 0
        ? RotatedBox(quarterTurns: resolved.quarterTurns, child: stage)
        : stage;
    final view = View.maybeOf(context);

    final sizedStage = SizedBox(
      width: resolved.width,
      height: resolved.height,
      // A picture is taken at the view's pixel ratio, which is read from a
      // `MediaQuery`. A `MockupDevice` draws without one above it, so this
      // does too.
      child: MediaQuery.maybeDevicePixelRatioOf(context) != null
          ? nativeStage
          : MediaQuery(
              data: view == null
                  ? const MediaQueryData()
                  : MediaQueryData.fromView(view),
              child: nativeStage,
            ),
    );
    return Align(
      alignment: Alignment.topCenter,
      child: profile == null
          ? sizedStage
          : FittedBox(fit: BoxFit.scaleDown, child: sizedStage),
    );
  }

  Widget _profileFace(
    ResolvedMockupFoldable resolved,
    MockupProfileSelection profile, {
    required bool onCover,
    required bool active,
    required Widget child,
  }) {
    final viewport = active
        ? _activeViewport!
        : profile.resolve(
            foldAngle: onCover ? CoreMockupFold.closed : CoreMockupFold.flat,
          );
    final chrome = resolveMockupDevice(
      context,
      device: onCover
          ? CoreMockupFoldableLayout.coverDevice
          : CoreMockupFoldableLayout.innerDevice,
      orientation: onCover
          ? CoreMockupFoldableLayout.coverOrientation
          : CoreMockupFoldableLayout.innerOrientation,
      widgetWidth: onCover
          ? resolved.coverDeviceWidth
          : resolved.innerDeviceWidth,
      mockupDeviceStyle: onCover
          ? resolved.coverDeviceStyle
          : resolved.innerDeviceStyle,
    );
    return MockupProfileFace(
      viewport: viewport,
      motionOverlay: active
          ? _FoldBlur(
              _blurClock,
              _shownAngle,
              turns: viewport.foldPoseQuarterTurns,
            )
          : null,
      active: active,
      standbyColor: active ? null : resolved.screenOffColor,
      foldState: onCover ? null : _foldState,
      width: onCover ? resolved.coverWidth : resolved.width,
      height: onCover ? resolved.coverHeight : resolved.height,
      chrome: chrome,
      frameColor: widget.frameColor,
      screenBrightness: widget.screenBrightness,
      contentFit: widget.contentFit,
      showCamera:
          widget.showCamera && !(onCover && profile.model.horizontalHinge),
      showStatus: widget.showStatus,
      showGestureBar: widget.showGestureBar,
      showCutouts: widget.showCutouts,
      showHinge: widget.showHinge,
      showSystemBars: widget.showSystemBars,
      showSafeArea: widget.showSafeArea,
      measurements: widget.measurements,
      child: active ? child : const SizedBox.shrink(),
    );
  }

  /// Paints each projected chassis immediately behind its screen half.
  /// The cover co-rotates over the left slab as its rear becomes visible.
  Widget _stage(
    ResolvedMockupFoldable resolved,
    CoreMockupFoldPose pose, {
    required Widget innerFace,
    required Widget coverFace,
  }) {
    final overflow = resolved.innerOverflow;
    final coverShade = pose.cover.shade * resolved.shadeOpacity;
    final profile = widget.profile;
    final innerViewport = profile?.resolve(foldAngle: CoreMockupFold.flat);
    final optics = profile == null
        ? null
        : pose.optics(
            innerViewport: innerViewport!,
            coverViewport: profile.resolve(foldAngle: CoreMockupFold.closed),
            coverWidth: resolved.poseCoverWidth,
            showCamera: widget.showCamera,
          );
    final shells = pose.slabShells(
      buttonViewport: innerViewport,
      roundedRail: widget.profile != null,
      coverBody: widget.profile?.model.horizontalHinge == true
          ? resolved.poseCoverBody
          : null,
      innerCorners: _radiiOf(resolved.innerBorderRadius),
      coverCorners: _radiiOf(resolved.coverBorderRadius),
    );

    return Stacks(
      // A half turned towards the viewer is drawn larger than the stage.
      clipBehavior: .none,
      children: [
        if (profile != null && !shells.any((slab) => slab.buttons.isNotEmpty))
          Position.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SideButtonPainter(
                  pose.sideButtonOutlines(
                    innerViewport: innerViewport,
                    clamshell: profile.model.horizontalHinge,
                    coverBody: resolved.poseCoverBody,
                  ),
                  Color.lerp(
                    resolved.edgeColor,
                    const Color(0xff0e1014),
                    .325,
                  )!,
                ),
              ),
            ),
          ),
        // The open body. Flat, it is painted as it is; bent, both halves are
        // painted from one picture of it, so the picture's box takes in what
        // the body paints outside its own.
        Position(
          key: const ValueKey('inner'),
          top: -overflow.top,
          left: -overflow.left,
          width: resolved.poseWidth + overflow.horizontal,
          height: resolved.poseHeight + overflow.vertical,
          child: IgnorePointer(
            ignoring: !pose.isFlat,
            child: ExcludeFocus(
              excluding: !pose.isFlat,
              // Bent, the body under the picture is still laid out flat, so
              // what it would tell assistive technology is where nothing is
              // painted. The Web twin hides its bent screen for the reason
              // it has (a subtree cannot be left readable and unfocusable
              // there), and the two say the same: the content is exposed on
              // a flat inner screen and on the cover, and not in between.
              child: ExcludeSemantics(
                excluding: !pose.isFlat,
                child: SnapshotWidget(
                  controller: _snapshot,
                  // A platform view under the screen is left out of the
                  // picture rather than stopping it from being taken.
                  mode: .forced,
                  painter: _InnerFacePainter(
                    pose: pose,
                    resolved: resolved,
                    shells: shells,
                    optics: optics,
                    clamshell: widget.profile?.model.horizontalHinge ?? false,
                    coverUntil: _coverUntil,
                  ),
                  autoresize: true,
                  child: _RepaintListener(
                    onRepaint: _handleRepaint,
                    child: Padding(padding: overflow, child: innerFace),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (pose.cover.visible)
          Position(
            key: const ValueKey('cover'),
            top: 0,
            left: 0,
            width: resolved.poseCoverWidth,
            height: resolved.poseHeight,
            child: Transform(
              transform: Matrix4.fromList(pose.cover.matrix),
              child: Stacks(
                clipBehavior: .none,
                children: [
                  coverFace,
                  if (pose.coverScreenDim > 0)
                    _veil(
                      resolved.coverScreenRect,
                      resolved.coverScreenBorderRadius,
                      _faded(resolved.screenOffColor, pose.coverScreenDim),
                    ),
                  if (coverShade > 0)
                    _veil(
                      resolved.coverBodyRect ??
                          Offset.zero &
                              Size(
                                resolved.poseCoverWidth,
                                resolved.poseHeight,
                              ),
                      resolved.coverBorderRadius,
                      // The shade's strength rides its own colour: the veil
                      // holds nothing else to dim.
                      resolved.shadeColor.withValues(
                        alpha: resolved.shadeColor.a * coverShade,
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (optics?.coverReflection case final light?)
          Position.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _GlassReflectionPainter(light)),
            ),
          ),
        if (pose.cover.visible && optics != null && optics.cover.isNotEmpty)
          Position.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _OpticsPainter(optics.cover)),
            ),
          ),
      ],
    );
  }

  /// A colour laid over [rect] that lets input through to what is under it.
  static Widget _veil(Rect rect, BorderRadius borderRadius, Color color) =>
      Position(
        top: rect.top,
        left: rect.left,
        width: rect.width,
        height: rect.height,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, borderRadius: borderRadius),
          ),
        ),
      );
}

class _SideButtonPainter extends CustomPainter {
  const _SideButtonPainter(this.buttons, this.color);
  final List<List<MockupShellPoint>> buttons;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final button in buttons) {
      canvas.drawPath(
        Path()..addPolygon([for (final p in button) Offset(p.x, p.y)], true),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SideButtonPainter old) =>
      old.buttons != buttons || old.color != color;
}

Path _shellPath(List<MockupShellPoint> points) =>
    Path()..addPolygon([for (final p in points) Offset(p.x, p.y)], true);

class _GlassReflectionPainter extends CustomPainter {
  const _GlassReflectionPainter(this.light);
  final MockupGlassReflection light;

  static void draw(Canvas canvas, MockupGlassReflection? light) {
    if (light == null || light.start == light.end) return;
    const white = Color(0xffffffff);
    canvas.drawPath(
      _shellPath(light.outline),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(light.start.x, light.start.y),
          Offset(light.end.x, light.end.y),
          [
            white.withValues(alpha: 0),
            white.withValues(alpha: light.opacity),
            white.withValues(alpha: 0),
          ],
          const [0, .5, 1],
        ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, light);

  @override
  bool shouldRepaint(_GlassReflectionPainter oldDelegate) =>
      light != oldDelegate.light;
}

class _OpticsPainter extends CustomPainter {
  const _OpticsPainter(this.faces);
  final List<MockupOpticalFacet> faces;

  static void draw(Canvas canvas, List<MockupOpticalFacet> faces) {
    final paint = Paint();
    for (final facet in faces) {
      paint.color = Color(0xff000000 | facet.rgb);
      final path = Path()
        ..addPolygon([for (final p in facet.points) Offset(p.x, p.y)], true);
      canvas.drawPath(path, paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, faces);

  @override
  bool shouldRepaint(_OpticsPainter old) => faces != old.faces;
}

MockupCorners _radiiOf(BorderRadius radii) => (
  topLeft: radii.topLeft.x,
  topRight: radii.topRight.x,
  bottomRight: radii.bottomRight.x,
  bottomLeft: radii.bottomLeft.x,
);

/// [color] at [share] of its own opacity.
Color _faded(Color color, double share) =>
    color.withValues(alpha: color.a * share);

/// Sample the blur in glass coordinates, before the two leaves are projected.
/// In each strip the filter reads the underlying image past its clip edges.
class _FoldBlur extends StatelessWidget {
  const _FoldBlur(this.fade, this.angle, {this.turns = 0});
  final Animation<double> fade;
  final ValueNotifier<double> angle;
  final int turns;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([fade, angle]),
    builder: (context, _) {
      if (fade.value >= 1) return const SizedBox.shrink();
      final sigma =
          CoreMockupFold.motionBlurSigma(angle.value) *
          (1 - Curves.easeOut.transform(fade.value));
      final horizontalHinge = turns.isOdd;
      final (side, alignment) = switch (turns) {
        1 => ('top', Alignment.topCenter),
        2 => ('right', Alignment.centerRight),
        3 => ('bottom', Alignment.bottomCenter),
        _ => ('left', Alignment.centerLeft),
      };
      const bands = CoreMockupFold.blurBands;
      return IgnorePointer(
        child: FractionallySizedBox(
          key: ValueKey('mockup.fold.blur.$side'),
          alignment: alignment,
          widthFactor: horizontalHinge ? 1 : .5,
          heightFactor: horizontalHinge ? .5 : 1,
          child: Flex(
            direction: horizontalHinge ? Axis.vertical : Axis.horizontal,
            textDirection: turns == 2 ? TextDirection.rtl : TextDirection.ltr,
            verticalDirection: turns == 3
                ? VerticalDirection.up
                : VerticalDirection.down,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < bands; i++)
                Expanded(
                  child: _strip(
                    sigma * CoreMockupFold.blurFalloff(1 - i / (bands - 1)),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  Widget _strip(double sigma) => sigma <= 0
      ? const SizedBox.expand()
      : ClipRect(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(
              sigmaX: sigma,
              sigmaY: sigma,
              tileMode: ui.TileMode.clamp,
            ),
            child: const SizedBox.expand(),
          ),
        );
}

/// What this device puts on a face's screen, inside the face's `MockupDevice`:
/// the content — clear of the status island, and told what the device's fold
/// is — and the island over it.
///
/// Sits inside the device's own `MediaQuery`, so the screen it measures is
/// the mockup's.
///
/// - **The fold.** On the inner screen one fold down its middle at
///   [foldState]; on the cover (a null [foldState]) none. It replaces
///   whatever folds the host device reports — they are folds of the page, not
///   of this screen.
/// - **The island.** The column at the screen's right edge is stated as the
///   screen's padding and consumed by a `SafeArea`, the way `MockupDevice`
///   keeps its child clear of its own bars — so content with a `SafeArea` of
///   its own does not keep clear of it twice. The island is resolved here,
///   from this screen's context: the screen may run in a brightness of its
///   own, and the island is drawn in the screen's colours.
///
/// The island is a picture of an operating system caught at one moment — it
/// carries no information of its own — so, like the device's status bar, it
/// takes no input, stays out of the semantics tree, keeps a fixed
/// left-to-right layout, and its clock does not follow the host's text scale.
class _Screen extends StatelessWidget {
  const _Screen({
    required this.screen,
    required this.widgetWidth,
    required this.showCamera,
    required this.showStatus,
    required this.child,
    this.motionOverlay,
    this.foldState,
    this.mockupFoldableStyle,
  });

  final Widget? motionOverlay;
  final CoreMockupFoldScreen screen;
  final CoreFoldState? foldState;
  final double widgetWidth;
  final bool showCamera;
  final bool showStatus;
  final CoreMockupFoldableStyle? mockupFoldableStyle;
  final Widget child;

  /// A part of the island in its box.
  static Widget _part(Key key, Rect rect, Widget child) => Position(
    key: key,
    top: rect.top,
    left: rect.left,
    width: rect.width,
    height: rect.height,
    child: child,
  );

  static Widget _island(ResolvedMockupFoldableIsland island) {
    final cameraRect = island.cameraRect;
    final clockRect = island.clockRect;
    final indicatorRect = island.indicatorRect;
    final ringPath = island.ringPath;
    final dotsPath = island.dotsPath;

    return IgnorePointer(
      child: ExcludeSemantics(
        child: Directionality(
          textDirection: .ltr,
          child: Stacks(
            children: [
              if (cameraRect != null)
                _part(
                  const ValueKey('islandCamera'),
                  cameraRect,
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: island.cameraColor,
                      shape: .circle,
                    ),
                  ),
                ),
              if (clockRect != null)
                _part(
                  const ValueKey('islandClock'),
                  clockRect,
                  // The words are centred on the box whatever size they
                  // come out at: one line, never wrapped and never cut.
                  OverflowBox(
                    minWidth: 0,
                    maxWidth: double.infinity,
                    minHeight: 0,
                    maxHeight: double.infinity,
                    child: Text(
                      island.clockText,
                      style: island.clockTextStyle,
                      maxLines: 1,
                      softWrap: false,
                      textScaler: .noScaling,
                    ),
                  ),
                ),
              if (indicatorRect != null && ringPath != null && dotsPath != null)
                _part(
                  const ValueKey('islandIndicator'),
                  indicatorRect,
                  CustomPaint(
                    painter: _IndicatorPainter(
                      ringPath: ringPath,
                      ringColor: island.ringColor,
                      dotsPath: dotsPath,
                      dotsColor: island.dotsColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final island = resolveMockupFoldableIsland(
      context,
      screen: screen,
      widgetWidth: widgetWidth,
      showCamera: showCamera,
      showStatus: showStatus,
      mockupFoldableStyle: mockupFoldableStyle,
    );
    final media = MediaQuery.of(context);
    final foldState = this.foldState;
    final padding = island?.contentPadding ?? EdgeInsets.zero;

    return MediaQuery(
      data: media.copyWith(
        padding: padding,
        viewPadding: padding,
        displayFeatures: [
          if (foldState != null)
            ui.DisplayFeature(
              // A screen that bends: a line with no width, the whole height.
              bounds: Rect.fromLTWH(
                media.size.width / 2,
                0,
                0,
                media.size.height,
              ),
              type: ui.DisplayFeatureType.fold,
              state: switch (foldState) {
                .flat => ui.DisplayFeatureState.postureFlat,
                .halfOpened => ui.DisplayFeatureState.postureHalfOpened,
                .unknown => ui.DisplayFeatureState.unknown,
              },
            ),
        ],
      ),
      child: Stacks(
        children: [
          Position.fill(child: SafeArea(child: child)),
          if (island != null) Position.fill(child: _island(island)),
          if (motionOverlay case final overlay?) Position.fill(child: overlay),
        ],
      ),
    );
  }
}

/// Says so whenever something under it asks to be painted again.
///
/// A picture does not notice that what it is of has changed. Every change
/// that needs paint walks up the render tree as a repaint request, and this
/// box stands in its way and passes the word on. A request stops at the first
/// repaint boundary it meets, so one made behind a boundary of its own — in a
/// scroll view — does not come this far.
class _RepaintListener extends SingleChildRenderObjectWidget {
  const _RepaintListener({required this.onRepaint, super.child});

  final VoidCallback onRepaint;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRepaintListener(onRepaint);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderRepaintListener renderObject,
  ) => renderObject.onRepaint = onRepaint;
}

class _RenderRepaintListener extends RenderProxyBox {
  _RenderRepaintListener(this.onRepaint);

  VoidCallback onRepaint;

  @override
  void markNeedsPaint() {
    onRepaint();
    super.markNeedsPaint();
  }
}

/// Paints the open body: as it is while it lies flat, and as two halves of
/// one picture — each under its own matrix — while it is bent.
class _InnerFacePainter extends SnapshotPainter {
  _InnerFacePainter({
    required this.pose,
    required this.resolved,
    required this.shells,
    required this.optics,
    required this.clamshell,
    required this.coverUntil,
  });

  final List<MockupSlabShell> shells;
  final MockupFoldOptics? optics;
  final bool clamshell;
  final double coverUntil;

  final CoreMockupFoldPose pose;
  final ResolvedMockupFoldable resolved;

  @override
  void paint(
    PaintingContext context,
    Offset offset,
    Size size,
    PaintingContextCallback painter,
  ) {
    painter(context, offset);
    // Keep the visible bevel above the interactive face at full extension.
    if (pose.isFlat && shells.isNotEmpty) {
      final overflow = resolved.innerOverflow;
      final canvas = context.canvas
        ..save()
        ..translate(offset.dx + overflow.left, offset.dy + overflow.top);
      for (final shell in shells) {
        _paintShell(canvas, shell);
      }
      canvas.restore();
    }
  }

  @override
  void paintSnapshot(
    PaintingContext context,
    Offset offset,
    Size size,
    ui.Image image,
    Size sourceSize,
    double pixelRatio,
  ) {
    final overflow = resolved.innerOverflow;
    // The picture's box in the stage's space, whose origin is the body's
    // top-left corner.
    final picture = Offset(-overflow.left, -overflow.top) & size;
    final canvas = context.canvas
      ..save()
      ..translate(offset.dx + overflow.left, offset.dy + overflow.top);
    // The hinge projects beyond the cover even when the slabs are nested.
    final spine = shells.firstOrNull?.spine;
    if (spine != null && spine.isNotEmpty) {
      canvas.drawPath(
        Path()..addPolygon([for (final p in spine) Offset(p.x, p.y)], true),
        Paint()
          ..color = Color.lerp(
            resolved.edgeColor,
            const Color(0xff17181b),
            .28,
          )!,
      );
    }
    final clip = pose.backingClip(
      coverBody: resolved.poseCoverBody,
      fixedRailCorners: _radiiOf(resolved.innerBorderRadius),
      roundedRail: resolved.coverBodyRect != null,
      clamshell: clamshell,
      coverCorners: _radiiOf(resolved.coverBorderRadius),
      coverUntil: coverUntil,
    );
    if (clip.isNotEmpty) {
      canvas.clipPath(
        Path()..addPolygon([for (final p in clip) Offset(p.x, p.y)], true),
      );
    }

    final layers = optics;
    if (layers != null) _OpticsPainter.draw(canvas, layers.rearCamera);
    final profiled = resolved.coverBodyRect != null;
    if (shells.isNotEmpty) {
      _paintBacking(canvas, shells.first);
      if (!profiled) _paintShell(canvas, shells.first);
    }
    _paintHalf(
      canvas,
      image,
      sourceSize,
      picture,
      pose.innerRight,
      Rect.fromLTRB(
        resolved.hingeX,
        picture.top,
        picture.right,
        picture.bottom,
      ),
    );
    if (profiled && shells.isNotEmpty) _paintShell(canvas, shells.first);
    if (layers != null) {
      _GlassReflectionPainter.draw(canvas, layers.rightReflection);
      _OpticsPainter.draw(canvas, layers.rightGlass);
      if (!pose.cover.visible) _OpticsPainter.draw(canvas, layers.cover);
    }
    if (shells.isNotEmpty) {
      _paintBacking(canvas, shells.last);
      if (!profiled) _paintShell(canvas, shells.last);
    }
    _paintHalf(
      canvas,
      image,
      sourceSize,
      picture,
      pose.innerLeft,
      Rect.fromLTRB(picture.left, picture.top, resolved.hingeX, picture.bottom),
    );
    if (profiled && shells.isNotEmpty) _paintShell(canvas, shells.last);
    if (layers != null) {
      _GlassReflectionPainter.draw(canvas, layers.leftReflection);
      _OpticsPainter.draw(canvas, layers.leftGlass);
    }
    canvas.restore();
  }

  void _paintBacking(Canvas canvas, MockupSlabShell shell) {
    final base = resolved.edgeColor;
    final paint = Paint()..color = base;
    final trim = Color.lerp(base, const Color(0xff0e1014), .65)!;
    if (shell.rearCamera.isNotEmpty) {
      canvas.drawPath(_shellPath(shell.rearCamera), Paint()..color = trim);
    }
    canvas.drawPath(_shellPath(shell.outline), paint);
  }

  void _paintShell(Canvas canvas, MockupSlabShell shell) {
    final base = resolved.edgeColor;
    final paint = Paint();
    for (final wall in shell.walls) {
      Color tint(double amount) => Color.lerp(
        base,
        (amount > 0 ? const Color(0xffffffff) : const Color(0xff000000))
            .withValues(alpha: base.a),
        amount.abs(),
      )!;
      if (resolved.coverBodyRect != null) {
        final axis = wall.gradientAxis;
        final start = Offset(axis.start.x, axis.start.y);
        final end = Offset(axis.end.x, axis.end.y);
        final colors = wall.finishTints.map(tint).toList();
        paint
          ..color = start == end ? colors.last : const Color(0xffffffff)
          ..shader = start == end
              ? null
              : ui.Gradient.linear(start, end, colors, MockupRailFinish.stops);
      } else {
        paint.color = tint(wall.light * .50);
      }
      canvas.drawPath(_shellPath(wall.points), paint);
    }
    for (final button in shell.buttons) {
      canvas.drawPath(
        _shellPath(button),
        Paint()..color = Color.lerp(base, const Color(0xff0e1014), .325)!,
      );
    }
  }

  void _paintHalf(
    Canvas canvas,
    ui.Image image,
    Size sourceSize,
    Rect picture,
    CoreMockupFoldPart part,
    Rect half,
  ) {
    if (!part.visible) return;

    final shade = part.shade * resolved.shadeOpacity;
    canvas
      ..save()
      ..transform(Float64List.fromList(part.matrix))
      // Not anti-aliased: the two halves meet on the hinge, and a soft edge
      // on each would let the page show through the seam.
      ..clipRect(half, doAntiAlias: false)
      ..drawImageRect(
        image,
        Offset.zero & sourceSize,
        picture,
        Paint()..filterQuality = .medium,
      );
    final crease = pose.crease;
    if (crease.halfWidth > 0) {
      final x = resolved.hingeX;
      final rect = Rect.fromLTRB(
        x - crease.halfWidth,
        resolved.innerScreenRect.top,
        x + crease.halfWidth,
        resolved.innerScreenRect.bottom,
      );
      final reflection = ui.Gradient.linear(
        rect.centerLeft,
        rect.centerRight,
        [
          const Color(0x00000000),
          Color.fromRGBO(0, 0, 0, crease.shade),
          Color.fromRGBO(0, 0, 0, crease.shade),
          Color.fromRGBO(255, 255, 255, crease.highlight),
          const Color(0x00ffffff),
        ],
        const [0, .42, .5, .6, 1],
      );
      canvas.drawRect(rect, Paint()..shader = reflection);
    }
    if (pose.innerScreenDim > 0) {
      canvas.drawRRect(
        resolved.innerScreenBorderRadius.toRRect(resolved.innerScreenRect),
        Paint()..color = _faded(resolved.screenOffColor, pose.innerScreenDim),
      );
    }
    if (shade > 0) {
      canvas.drawRRect(
        resolved.innerBorderRadius.toRRect(
          Offset.zero & Size(resolved.poseWidth, resolved.poseHeight),
        ),
        Paint()
          ..color = resolved.shadeColor.withValues(
            alpha: resolved.shadeColor.a * shade,
          ),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_InnerFacePainter oldPainter) =>
      oldPainter.pose != pose || !identical(oldPainter.resolved, resolved);
}

/// Fills the status indicator's two drawings — the ring with the glyph inside
/// it, then the dots that close the ring — each in its own colour. Both paths
/// are already sized to the box.
class _IndicatorPainter extends CustomPainter {
  const _IndicatorPainter({
    required this.ringPath,
    required this.ringColor,
    required this.dotsPath,
    required this.dotsColor,
  });

  final Path ringPath;
  final Color ringColor;
  final Path dotsPath;
  final Color dotsColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawPath(ringPath, Paint()..color = ringColor)
      ..drawPath(dotsPath, Paint()..color = dotsColor);
  }

  @override
  bool shouldRepaint(_IndicatorPainter oldDelegate) =>
      oldDelegate.ringPath != ringPath ||
      oldDelegate.ringColor != ringColor ||
      oldDelegate.dotsPath != dotsPath ||
      oldDelegate.dotsColor != dotsColor;
}

/// Chain sugar for merging a [CoreMockupFoldableStyle] patch into
/// [MockupFoldable.mockupFoldableStyle] without hand-reconstructing every
/// field. Mirrors the Web `MockupFoldable.withStyle` extension so both
/// platforms read identically.
///
/// Later `.withStyle(...)` calls in a chain win on conflicting fields
/// (matches `CoreMockupFoldableStyle.merge` right-side-wins semantics).
///
/// ```dart
/// MockupFoldable(child: screenshot).withStyle(
///   const CoreMockupFoldableStyle(duration: Duration.zero),
/// )
/// ```
extension MockupFoldableStyleChain on MockupFoldable {
  /// Returns a copy of this [MockupFoldable] with [patch] merged into
  /// [MockupFoldable.mockupFoldableStyle] (patch fields win on conflict).
  MockupFoldable withStyle(CoreMockupFoldableStyle patch) => copyWith(
    mockupFoldableStyle:
        (mockupFoldableStyle ?? const CoreMockupFoldableStyle()).merge(patch),
  );
}

import 'dart:async';

import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/base/fold_scope.dart';
import 'package:coui_web/src/base/ui_events.dart';
import 'package:coui_web/src/base/ui_stateful_component.dart';
import 'package:coui_web/src/base/web_element_chrome.dart';
import 'package:coui_web/src/components/display/mockup/mockup.dart';
import 'package:coui_web/src/components/display/mockup/profile_face.dart';
import 'package:coui_web/src/components/display/mockup_device/mockup_device.dart';
import 'package:coui_web/src/components/display/mockup_device/mockup_device_style.dart';
import 'package:coui_web/src/components/display/mockup_foldable/mockup_foldable_motion.dart';
import 'package:coui_web/src/components/display/mockup_foldable/mockup_foldable_style.dart';
import 'package:coui_web/src/components/text/text.dart';
import 'package:coui_web/src/overlay/coui_web_dom.dart';
import 'package:coui_web/src/util/core_to_css.dart' show pinnedLengthCss;
import 'package:jaspr/dom.dart' hide Gap, Position;
import 'package:jaspr/jaspr.dart' hide Text;

/// Unified cross-platform folding-device mockup for CoUI Web.
///
/// A device that folds down its middle, around the caller's screen content.
/// Open, the content is on the inner screen, which spans both halves; shut,
/// it is on the cover screen on the back of the half that folds over. How far
/// the device is folded is the one value [foldAngle], and what is drawn at it
/// — which screen is lit, where each half stands, what the content reads from
/// `FoldScope` — follows from the rules in `CoreMockupFold`, the ones the
/// Flutter twin reads. Uses [CoreMockupFoldableContract] from `coui_core` for
/// a consistent cross-platform API.
///
/// With a device profile, the two faces use the captured screens and a
/// rounded CoUI chassis whose projected side walls follow the fold. In the
/// decorative preview, both faces are [MockupDevice]s, styled
/// through the nested slots of the single [mockupFoldableStyle]. What it adds
/// to them is the status island — where a slab phone has a status bar across
/// the top of its screen, this device keeps a column at the screen's right
/// edge: the cover's camera at its top ([showCamera]), the clock and the
/// status indicator under it ([showStatus]). The content is laid out clear of
/// that column. The layout knob ([width]) stays flat on the widget, and the
/// component keeps that box at every angle.
///
/// A change of [foldAngle] moves the device to the new angle over the
/// style's `duration`, from wherever it is. The move is stepped frame by
/// frame in the browser. It is a jump when the duration is zero, when the
/// reader asked for reduced motion (which makes a jump of any transition,
/// the default duration among them), and on the server, which draws the
/// angle it was given. A caller that steps the angle itself — a slider —
/// states a zero duration, or the device trails every step.
///
/// While the inner screen is bent — at any angle short of flat — its two
/// halves stand in different planes, and one element cannot be drawn in two.
/// Each half is then a second rendering of the open body with [child] built
/// again, taken out of focus, pointer and assistive technology, while the
/// first stays mounted and hidden so what it holds keeps its state. A copy
/// is a build of its own: it shows what [child] is given, not what a
/// stateful [child] has come to hold since.
///
/// Example:
/// ```dart
/// MockupFoldable(
///   foldAngle: CoreMockupFold.halfOpen,
///   child: div([img(src: '/images/wallpaper.jpg')]),
/// )
/// ```
class MockupFoldable extends UiStatefulComponent
    implements Mockup, CoreMockupFoldableContract<Component> {
  /// Creates a [MockupFoldable].
  const MockupFoldable({
    required this.child,
    this.foldAngle = CoreMockupFoldableContract.defaultFoldAngle,
    this.width,
    this.showCamera = CoreMockupFoldableContract.defaultShowCamera,
    this.showStatus = CoreMockupFoldableContract.defaultShowStatus,
    this.showGestureBar = CoreMockupFoldableContract.defaultShowGestureBar,
    this.screenBrightness,
    this.profile,
    this.contentFit = MockupContentFit.fullScreen,
    this.showSafeArea = false,
    this.measurements = const {},
    this.showCutouts = false,
    this.showHinge = false,
    this.showSystemBars = false,
    this.frameColor,
    this.mockupFoldableStyle,
    super.id,
    super.classes,
    super.css,
    super.attributes,
    super.eventHandlers,
    super.key,
  });

  /// Preview condition. Its recorded rotation controls screen geometry.
  final MockupProfileSelection? profile;

  /// Bounds given to the child in the preview window.
  final MockupContentFit contentFit;

  /// Highlights the captured safe rectangle.
  final bool showSafeArea;

  /// Numeric guides to draw on the active display.
  final Set<MockupMeasurement> measurements;

  /// Highlights measured cutout and camera rectangles.
  final bool showCutouts;

  /// Highlights measured folds and occluding hinges.
  final bool showHinge;

  /// Highlights measured system bar insets.
  final bool showSystemBars;

  /// Explicit paint for this preview's outer frame.
  final CoreColor? frameColor;

  @override
  final Component child;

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
    String? id,
    String? classes,
    Styles? css,
    Map<String, String>? attributes,
    Map<String, List<UiEventHandler>>? eventHandlers,
    Key? key,
    Component? child,
    double? foldAngle,
    double? width,
    bool? showCamera,
    bool? showStatus,
    bool? showGestureBar,
    CoreBrightness? screenBrightness,
    CoreMockupFoldableStyle? mockupFoldableStyle,
  }) {
    return MockupFoldable(
      profile: profile == null ? this.profile : profile(),
      contentFit: contentFit ?? this.contentFit,
      showSafeArea: showSafeArea ?? this.showSafeArea,
      measurements: measurements ?? this.measurements,
      showCutouts: showCutouts ?? this.showCutouts,
      showHinge: showHinge ?? this.showHinge,
      showSystemBars: showSystemBars ?? this.showSystemBars,
      frameColor: frameColor == null ? this.frameColor : frameColor(),
      key: key ?? this.key,
      foldAngle: foldAngle ?? this.foldAngle,
      width: width ?? this.width,
      showCamera: showCamera ?? this.showCamera,
      showStatus: showStatus ?? this.showStatus,
      showGestureBar: showGestureBar ?? this.showGestureBar,
      screenBrightness: screenBrightness ?? this.screenBrightness,
      mockupFoldableStyle: mockupFoldableStyle ?? this.mockupFoldableStyle,
      id: id ?? this.id,
      classes: mergeClasses(this.classes, classes),
      css: css ?? this.css,
      attributes: attributes ?? userProvidedAttributes,
      eventHandlers: eventHandlers ?? this.eventHandlers,
      child: child ?? this.child,
    );
  }

  @override
  State<MockupFoldable> createState() => _MockupFoldableState();
}

/// What a face is built from. While none of it changes — every frame of a
/// move, bar the ones that cross a rule — the faces are the same components
/// as the frame before, and a frame only rewrites the styles around them.
typedef _FaceInputs = ({
  Component child,
  CoreColor? frameColor,
  MockupProfileSelection? profile,
  MockupCapture? capture,
  MockupCapture? safeAreaReference,
  double? profiledHeight,
  int quarterTurns,
  CoreColor screenOffColor,
  MockupContentFit contentFit,
  bool showSafeArea,
  Set<MockupMeasurement> measurements,
  bool showFoldBlur,
  bool showCutouts,
  bool showHinge,
  bool showSystemBars,
  bool showCamera,
  bool showStatus,
  bool showGestureBar,
  CoreMockupFoldableStyle islandStyle,
  CoreBrightness? screenBrightness,
  CoreMockupDeviceStyle innerDeviceStyle,
  CoreMockupDeviceStyle coverDeviceStyle,
  double width,
  double coverWidth,
  CoreMockupFoldScreen activeScreen,
  CoreFoldLayout foldLayout,
  CoreTextDirection direction,
  WebElementChrome holder,
});

/// The three bodies: the open body that holds the content while the inner
/// screen carries it, the open body drawn again for a half, and the cover.
typedef _Faces = ({Component live, Component copy, Component cover});

Component _foldBlur(int turns) {
  const bands = CoreMockupFold.blurBands;
  final horizontalHinge = turns.isOdd;
  final side = const ['left', 'top', 'right', 'bottom'][turns];
  Component strip(int i) {
    final falloff = CoreMockupFold.blurFalloff(1 - i / (bands - 1));
    final filter = 'blur(calc(var(--coui-fold-sigma,0px) * $falloff))';
    return div(
      const [],
      styles: Styles(
        raw: {
          'grid-area': horizontalHinge
              ? '${turns == 3 ? bands - i : i + 1} / 1'
              : '1 / ${turns == 2 ? bands - i : i + 1}',
          'backdrop-filter': filter,
          '-webkit-backdrop-filter': filter,
          'transition': 'backdrop-filter var(--coui-fold-fade,0ms) ease-out',
        },
      ),
    );
  }

  return div(
    [for (var i = 0; i < bands - 1; i++) strip(i)],
    attributes: {'aria-hidden': 'true', 'data-mockup-layer': 'fold-blur-$side'},
    styles: Styles(
      raw: {
        'position': 'absolute',
        side: '0',
        if (horizontalHinge) 'left': '0' else 'top': '0',
        'width': horizontalHinge ? '100%' : '50%',
        'height': horizontalHinge ? '50%' : '100%',
        'display': 'grid',
        if (horizontalHinge)
          'grid-template-rows': 'repeat($bands, 1fr)'
        else
          'grid-template-columns': 'repeat($bands, 1fr)',
        'pointer-events': 'none',
      },
    ),
  );
}

class _MockupFoldableState extends State<MockupFoldable> {
  /// Keeps the content one subtree as it moves between the inner screen and
  /// the cover, so what it holds is not built anew when the screen changes.
  final GlobalKey _contentKey = GlobalKey(debugLabel: 'MockupFoldable content');

  static int _nextRailId = 0;
  final int _railId = _nextRailId++;
  late final MockupFoldMotion _motion;
  Timer? _quiet;
  Timer? _fade;
  bool _showFoldBlur = false;
  late double _lastShownAngle;
  bool _blurring = false;

  void _trackAngle() {
    final angle = _motion.angle;
    if (angle == _lastShownAngle) return;
    _lastShownAngle = angle;
    _quiet?.cancel();
    _fade?.cancel();
    _showFoldBlur = _blurring = kMockupFoldHasFrames && !prefersReducedMotion;
    if (_blurring) {
      _quiet = Timer(CoreMockupFold.blurQuiet, () {
        if (!mounted) return;
        setState(() => _blurring = false);
        _fade = Timer(CoreMockupFold.blurFade, () {
          if (mounted) setState(() => _showFoldBlur = false);
        });
      });
    }
  }

  _FaceInputs? _faceInputs;
  _Faces? _faces;

  @override
  void initState() {
    super.initState();
    _motion = MockupFoldMotion(
      angle: component.foldAngle,
      now: mockupFoldClock,
      requestFrame: requestMockupFoldFrame,
      onFrame: _handleFrame,
    );
    _lastShownAngle = _motion.angle;
  }

  @override
  void didUpdateComponent(MockupFoldable oldComponent) {
    super.didUpdateComponent(oldComponent);
    // Rebuilt for something other than the angle: a move under way goes on.
    if (CoreMockupFold.clampAngle(component.foldAngle) == _motion.target) {
      return;
    }
    final runtime = _resolve(context).runtime;
    _motion.moveTo(
      component.foldAngle,
      // A host without frames would never arrive, so it does not set out.
      // The fold is a transition, so reduced motion makes it a jump.
      duration: kMockupFoldHasFrames
          ? CoreReducedMotion.resolve(
              runtime.duration,
              reduce: prefersReducedMotion,
            )
          : Duration.zero,
      curve: runtime.curve,
    );
    _trackAngle();
  }

  @override
  void dispose() {
    _quiet?.cancel();
    _fade?.cancel();
    _motion.dispose();
    super.dispose();
  }

  /// The move came to a frame: draw the angle it is at.
  void _handleFrame() {
    if (!mounted) return;
    // Honor a preference change made while this fold is already moving.
    if (_motion.isMoving && prefersReducedMotion) {
      _motion.moveTo(
        _motion.target,
        duration: Duration.zero,
        curve: CoreEasing.linear,
      );
    }
    _trackAngle();
    setState(() {});
  }

  ResolvedMockupFoldable _resolve(BuildContext context) {
    final width = component.width ?? CoreMockupFoldableStyle.defaultWidth;
    final profile = component.profile;
    return resolveMockupFoldable(
      context,
      // Semantic layout knob — the widget supplies the design-system
      // `CoreMockupFoldableStyle.defaultWidth` fallback so the resolver
      // consumes an already resolved value (the theme cannot override
      // `width`). Single source of truth shared with the Flutter resolver.
      widgetWidth: width,
      profile: profile,
      contentFit: component.contentFit,
      foldAngle: _motion.angle,
      angleTravel: component.foldAngle - _motion.angle,
      showCamera: component.showCamera,
      showStatus: component.showStatus,
      mockupFoldableStyle: component.mockupFoldableStyle,
      frameColor: component.frameColor,
    );
  }

  /// The faces for [inputs]: the ones of the frame before while nothing they
  /// are built from has changed. [inner] and [cover] are what the two screens
  /// hold, drawn from those same inputs — read only when the faces are built
  /// anew.
  _Faces _facesFor(
    _FaceInputs inputs, {
    required MockupViewport? activeViewport,
    required ResolvedMockupFoldableScreen inner,
    required ResolvedMockupFoldableScreen cover,
  }) {
    final kept = _faces;
    if (kept != null && _faceInputs == inputs) return kept;
    final onInner = inputs.activeScreen == CoreMockupFoldScreen.inner;

    /// [content] told what the screen it is on reads of the fold.
    Component onScreen(Component content, {Key? key}) => FoldLayoutScope(
      key: key,
      layout: inputs.foldLayout,
      direction: inputs.direction,
      child: content,
    );

    /// One of the two bodies around [content]: which device it is and how
    /// it is held is the shared layout's statement
    /// (`CoreMockupFoldableLayout`), the one the Flutter twin reads.
    ///
    /// Neither draws a camera or a status bar of its own: what this device
    /// shows of them is its island, which stands on the screen with the
    /// content.
    Component body(
      Component content, {
      required CoreMockupDevice device,
      required CoreMockupOrientation orientation,
      required double width,
      required CoreMockupDeviceStyle deviceStyle,
    }) {
      if (inputs.profile case final profile?) {
        final isInner = device == CoreMockupFoldableLayout.innerDevice;
        final active = isInner == onInner;
        final viewport = active
            ? activeViewport!
            : profile.resolve(
                foldAngle: isInner
                    ? CoreMockupFold.flat
                    : CoreMockupFold.closed,
              );
        final chrome = resolveMockupDevice(
          context,
          device: device,
          orientation: orientation,
          widgetWidth: width,
          frameColor: inputs.frameColor,
          mockupDeviceStyle: deviceStyle,
        );
        final face = profileFace(
          viewport: viewport,
          child: content,
          width: inputs.quarterTurns.isOdd ? inputs.profiledHeight! : width,
          availableHeight: inputs.quarterTurns.isOdd
              ? width
              : inputs.profiledHeight,
          active: active,
          standbyColor: active ? null : inputs.screenOffColor,
          chrome: chrome,
          frameColor: inputs.frameColor,
          contentFit: inputs.contentFit,
          showSafeArea: inputs.showSafeArea,
          measurements: inputs.measurements,
          motionOverlay: active && inputs.showFoldBlur
              ? _foldBlur(inputs.quarterTurns)
              : null,
          showCutouts: inputs.showCutouts,
          showStatusBar: inputs.showStatus,
          showHinge: inputs.showHinge,
          showSystemBars: inputs.showSystemBars,
          showCamera:
              inputs.showCamera && (isInner || !profile.model.horizontalHinge),
          showGestureBar: inputs.showGestureBar,
          screenBrightness: inputs.screenBrightness,
        );
        // Keep the keyed app at the same tree depth through every quarter
        // turn, including zero. A different wrapper can replace its inherited
        // FoldScope while Jaspr is reconciling the moved subtree.
        final nativeWidth = inputs.quarterTurns.isOdd
            ? inputs.profiledHeight!
            : width;
        final nativeHeight = inputs.quarterTurns.isOdd
            ? width
            : inputs.profiledHeight!;
        return div(
          styles: Styles(
            raw: {
              'width': pinnedLengthCss(width),
              'height': pinnedLengthCss(inputs.profiledHeight!),
              'position': 'relative',
            },
          ),
          [
            div(
              styles: Styles(
                raw: {
                  'position': 'absolute',
                  'top': '0',
                  'left': '0',
                  'width': pinnedLengthCss(nativeWidth),
                  'height': pinnedLengthCss(nativeHeight),
                  'transform-origin': '0 0',
                  'transform': _quarterTurn(
                    4 - inputs.quarterTurns,
                    nativeWidth,
                    nativeHeight,
                  ),
                },
              ),
              [face],
            ),
          ],
        );
      }
      return MockupDevice(
        device: device,
        orientation: orientation,
        width: width,
        showCamera: false,
        showStatusBar: false,
        showGestureBar: inputs.showGestureBar,
        screenBrightness: inputs.screenBrightness,
        mockupDeviceStyle: deviceStyle,
        frameColor: inputs.frameColor,
        child: content,
      );
    }

    /// The open body around [content].
    Component innerBody(Component content) => body(
      content,
      device: CoreMockupFoldableLayout.innerDevice,
      orientation: CoreMockupFoldableLayout.innerOrientation,
      width: inputs.width,
      deviceStyle: inputs.innerDeviceStyle,
    );

    /// What a screen holds: [content], or nothing.
    ///
    /// A screen that gives the content up keeps an empty holder — the device
    /// never puts another component where the content was. The content is
    /// one subtree moved between screens by a `GlobalKey`, and once Jaspr has
    /// moved a subtree it goes on treating it as updatable by any component:
    /// replaced in place it is handed a component of another type, removed
    /// from a list it is let go of as it should be.
    Component held(Component? content) => div(
      [?content],
      classes: inputs.holder.className,
      styles: inputs.holder.inlineStyles,
    );

    /// What a screen holds: [content] — or nothing — in the room the island
    /// leaves it, and the island over it. A screen keeps its island whether
    /// or not it carries the content.
    Component onto(ResolvedMockupFoldableScreen screen, Component? content) =>
        inputs.profile != null
        ? held(content)
        : div(
            [
              held(content),
              if (screen.island case final island?)
                div(
                  [for (final item in screen.islandItems) _islandItem(item)],
                  classes: island.className,
                  styles: island.inlineStyles,
                  // A picture of an operating system, not content.
                  attributes: _kPicture,
                ),
              if (content != null && inputs.showFoldBlur) _foldBlur(0),
            ],
            classes: screen.root.className,
            styles: screen.root.inlineStyles,
          );

    // One subtree, on whichever screen carries it.
    final content = onScreen(inputs.child, key: _contentKey);
    final faces = (
      live: innerBody(onto(inner, onInner ? content : null)),
      // The same content built again, not moved: it carries no key.
      copy: innerBody(onto(inner, onInner ? onScreen(inputs.child) : null)),
      cover: body(
        onto(cover, onInner ? null : content),
        device: CoreMockupFoldableLayout.coverDevice,
        orientation: CoreMockupFoldableLayout.coverOrientation,
        width: inputs.coverWidth,
        deviceStyle: inputs.coverDeviceStyle,
      ),
    );
    _faceInputs = inputs;
    _faces = faces;

    return faces;
  }

  @override
  Component build(BuildContext context) {
    final resolved = _resolve(context);
    final runtime = resolved.runtime;
    final faces = _facesFor(
      (
        child: component.child,
        frameColor: component.frameColor,
        profile: component.profile,
        capture: runtime.viewport?.capture,
        safeAreaReference: runtime.viewport?.safeAreaReference?.capture,
        profiledHeight: runtime.profiledHeight,
        quarterTurns: runtime.quarterTurns,
        screenOffColor: runtime.screenOffColor,
        contentFit: component.contentFit,
        showSafeArea: component.showSafeArea,
        measurements: component.measurements,
        showFoldBlur: _showFoldBlur,
        showCutouts: component.showCutouts,
        showHinge: component.showHinge,
        showSystemBars: component.showSystemBars,
        showCamera: component.showCamera,
        showStatus: component.showStatus,
        showGestureBar: component.showGestureBar,
        islandStyle: runtime.islandStyle,
        screenBrightness: component.screenBrightness,
        innerDeviceStyle: resolved.innerDeviceStyle,
        coverDeviceStyle: resolved.coverDeviceStyle,
        width: runtime.width,
        coverWidth: runtime.coverWidth,
        activeScreen: runtime.activeScreen,
        foldLayout: runtime.foldLayout,
        // The content keeps reading in the direction the page reads in.
        direction:
            context
                .dependOnInheritedComponentOfExactType<FoldLayoutScope>()
                ?.direction ??
            CoreTextDirection.ltr,
        holder: resolved.content,
      ),
      activeViewport: runtime.viewport,
      inner: resolved.innerScreen,
      cover: resolved.coverScreen,
    );
    final bent = !runtime.isFlat;
    final shell = resolved.shell;

    /// A half of the inner screen: the turned box, and in it the box that
    /// cuts it at the hinge. While the screen is bent the cut holds the open
    /// body drawn again, the dark of a screen going off, and the shade of a
    /// half turned from the viewer; while flat it holds nothing — the open
    /// body is drawn as it is.
    Component half(
      WebElementChrome turned,
      WebElementChrome cut,
      WebElementChrome shade,
    ) => div(
      [
        div(
          bent
              ? [faces.copy, _part(resolved.innerScrim), _part(shade)]
              : const [],
          classes: cut.className,
          styles: cut.inlineStyles,
        ),
      ],
      classes: turned.className,
      styles: turned.inlineStyles,
      attributes: _kCopy,
    );

    final optics = resolved.optics;
    Component projectedLayer(
      Map<String, String> attributes,
      List<Component> children,
    ) => Component.element(
      tag: 'svg',
      attributes: {
        'viewBox': '0 0 ${shell.width} ${shell.height}',
        'aria-hidden': 'true',
        ...attributes,
      },
      styles: const Styles(
        raw: {
          'position': 'absolute',
          'inset': '0',
          'width': '100%',
          'height': '100%',
          'overflow': 'visible',
          'pointer-events': 'none',
        },
      ),
      children: children,
    );
    Component mesh(
      List<MockupOpticalFacet> facets,
      String layer,
    ) => projectedLayer(
      {
        'data-mockup-mesh': layer,
        if (layer == 'rear-camera') 'data-mockup-hardware': layer,
      },
      [
        for (final facet in facets)
          Component.element(
            tag: 'polygon',
            attributes: {
              'points': _svgPoints(facet.points),
              'fill': '#${facet.rgb.toRadixString(16).padLeft(6, '0')}',
            },
          ),
      ],
    );
    Component reflection(MockupGlassReflection light, String side) {
      final id = 'coui-reflection-$_railId-$side';
      return projectedLayer(
        {'data-mockup-mesh': '$side-reflection'},
        [
          Component.element(
            tag: 'defs',
            children: [
              Component.element(
                tag: 'linearGradient',
                attributes: {
                  'id': id,
                  'gradientUnits': 'userSpaceOnUse',
                  'x1': '${light.start.x}',
                  'y1': '${light.start.y}',
                  'x2': '${light.end.x}',
                  'y2': '${light.end.y}',
                },
                children: [
                  for (final (offset, opacity) in [
                    (0, 0.0),
                    (.5, light.opacity),
                    (1, 0.0),
                  ])
                    Component.element(
                      tag: 'stop',
                      attributes: {
                        'offset': '$offset',
                        'stop-color': 'white',
                        'stop-opacity': '$opacity',
                      },
                    ),
                ],
              ),
            ],
          ),
          Component.element(
            tag: 'polygon',
            attributes: {
              'points': _svgPoints(light.outline),
              'fill': 'url(#$id)',
            },
          ),
        ],
      );
    }

    // A profiled leaf has an opaque backing behind its face and a visible
    // bevel above it. The interactive flat screen occupies the same opening.
    List<Component> leaf(MockupSlabShell? slab, Component face, String side) {
      final profiled = component.profile != null;
      final chassis = _shell(
        slab,
        shell.fill,
        shell.width,
        shell.height,
        gradientId: profiled ? 'coui-rail-$_railId-$side' : null,
      );
      if (!profiled) return [chassis, face];
      return [
        if (bent && slab != null)
          projectedLayer(
            const {'data-mockup-mesh': 'slab-base'},
            [
              Component.element(
                tag: 'polygon',
                attributes: {
                  'points': _svgPoints(slab.outline),
                  'fill': shell.fill,
                },
              ),
            ],
          ),
        face,
        chassis,
      ];
    }

    final backing = <Component>[
      if (optics != null && optics.rearCamera.isNotEmpty)
        mesh(optics.rearCamera, 'rear-camera'),
      ...leaf(
        shell.slabs.firstOrNull,
        half(resolved.rightHalf, resolved.rightHalfCut, resolved.rightShade),
        'r',
      ),
      if (optics?.rightReflection case final light?) reflection(light, 'right'),
      if (optics != null && optics.rightGlass.isNotEmpty)
        mesh(optics.rightGlass, 'right-glass'),
      if (optics != null &&
          !resolved.coverFacesViewer &&
          optics.cover.isNotEmpty)
        mesh(optics.cover, 'outer-glass'),
      ...leaf(
        shell.slabs.lastOrNull,
        half(resolved.leftHalf, resolved.leftHalfCut, resolved.leftShade),
        'l',
      ),
      if (optics?.leftReflection case final light?) reflection(light, 'left'),
      if (optics != null && optics.leftGlass.isNotEmpty)
        mesh(optics.leftGlass, 'left-glass'),
    ];
    final parts = <Component>[
      // Back to front: every part is absolute in the root, so DOM order is
      // paint order. That order holds at every angle — the only parts that
      // ever overlap are the cover and what lies under it.
      if (component.profile != null)
        projectedLayer(
          const {'data-mockup-layer': 'side-buttons'},
          [
            if (!shell.slabs.any((slab) => slab.buttons.isNotEmpty))
              for (final button in shell.buttons)
                Component.element(
                  tag: 'polygon',
                  attributes: {
                    'data-mockup-hardware': 'side-button',
                    'points': _svgPoints(button),
                    'fill': 'color-mix(in srgb, ${shell.fill} 67.5%, #0e1014)',
                  },
                ),
          ],
        ),
      div(
        [faces.live],
        classes: resolved.live.className,
        styles: resolved.live.inlineStyles,
        // Hidden but mounted while bent: out of focus and out of reach.
        attributes: bent ? _kInert : null,
      ),
      // The hinge is an external fitting. Only the nested slabs are
      // trimmed to the fitted cover when the device is closed.
      if (component.profile != null)
        projectedLayer(
          const {'data-mockup-layer': 'hinge'},
          [
            if (shell.slabs.firstOrNull?.spine case final spine?
                when bent && spine.isNotEmpty)
              Component.element(
                tag: 'polygon',
                attributes: {
                  'data-mockup-hardware': 'hinge',
                  'fill': 'color-mix(in srgb, ${shell.fill} 72%, #17181b)',
                  'points': _svgPoints(spine),
                },
              ),
          ],
        ),
      div(
        backing,
        classes: 'absolute left-0 top-0',
        attributes: const {'data-mockup-layer': 'backing'},
        styles: Styles(
          raw: {
            'width': '100%',
            'height': '100%',
            'pointer-events': 'none',
            'clip-path': ?resolved.backingClip,
          },
        ),
      ),
      div(
        [faces.cover, _part(resolved.coverScrim), _part(resolved.coverShade)],
        classes: resolved.cover.className,
        styles: resolved.cover.inlineStyles,
        attributes: runtime.activeScreen == CoreMockupFoldScreen.cover
            ? null
            : _kInert,
      ),
      if (optics?.coverReflection case final light?) reflection(light, 'cover'),
      if (optics != null &&
          resolved.coverFacesViewer &&
          optics.cover.isNotEmpty)
        mesh(optics.cover, 'outer-glass'),
    ];
    return div(
      component.profile != null
          ? [
              div(
                styles: Styles(
                  raw: {
                    'position': 'absolute',
                    'left': '0',
                    'top': '0',
                    'width': pinnedLengthCss(shell.width),
                    'height': pinnedLengthCss(shell.height),
                    'transform-origin': '0 0',
                    'transform': _quarterTurn(
                      runtime.quarterTurns,
                      shell.width,
                      shell.height,
                    ),
                  },
                ),
                parts,
              ),
            ]
          : parts,
      id: component.id,
      classes: component.rootClasses(resolved.root.className),
      styles: Styles.combine([
        ?resolved.root.inlineStyles,
        Styles(
          raw: {
            '--coui-fold-sigma': _blurring
                ? '${CoreMockupFold.motionBlurSigma(_motion.angle)}px'
                : '0px',
            '--coui-fold-fade': _blurring || prefersReducedMotion
                ? '0ms'
                : '${CoreMockupFold.blurFade.inMilliseconds}ms',
          },
        ),
        ?component.css,
      ]),
      attributes: component.componentAttributes,
      events: component.events,
    );
  }

  static String _quarterTurn(
    int turns,
    double width,
    double height,
  ) => switch (turns % 4) {
    0 => 'none',
    1 => 'translateX(${pinnedLengthCss(height)}) rotate(90deg)',
    2 =>
      'translate(${pinnedLengthCss(width)}, ${pinnedLengthCss(height)}) '
          'rotate(180deg)',
    _ => 'translateY(${pinnedLengthCss(width)}) rotate(-90deg)',
  };

  static String _svgPoints(List<MockupShellPoint> points) => points
      .map(
        (point) =>
            '${point.x.toStringAsFixed(4)},'
            '${point.y.toStringAsFixed(4)}',
      )
      .join(' ');

  /// Projected walls and their backing share the transformed face's stage.
  /// The backing closes antialiased joins between adjacent wall segments.
  static Component _shell(
    MockupSlabShell? slab,
    String fill,
    double width,
    double height, {
    String? gradientId,
  }) {
    Component polygon(
      List<MockupShellPoint> points,
      String color, {
      double? opacity,
      String? hardware,
    }) => Component.element(
      tag: 'polygon',
      attributes: {
        'points': _svgPoints(points),
        'fill': color,
        'data-mockup-hardware': ?hardware,
        if (opacity != null) 'fill-opacity': opacity.toStringAsFixed(4),
      },
    );
    return Component.element(
      tag: 'svg',
      classes: slab == null
          ? 'absolute left-0 top-0 hidden'
          : 'absolute left-0 top-0',
      attributes: {
        'data-mockup-layer': 'chassis',
        'aria-hidden': 'true',
        'focusable': 'false',
        'viewBox': '0 0 $width $height',
      },
      styles: const Styles(
        raw: {
          'position': 'absolute',
          'inset': '0',
          'width': '100%',
          'height': '100%',
          'overflow': 'visible',
          'pointer-events': 'none',
        },
      ),
      children: [
        if (slab != null) ...[
          if (slab.rearCamera.isNotEmpty)
            polygon(
              slab.rearCamera,
              'color-mix(in srgb, $fill 35%, #0e1014)',
              hardware: 'rear-camera',
            ),
          if (gradientId == null) polygon(slab.outline, fill),
          if (gradientId != null)
            Component.element(
              tag: 'defs',
              children: [
                for (final (index, wall) in slab.walls.indexed)
                  _railGradient('$gradientId-$index', wall, fill),
              ],
            ),
          for (final (index, wall) in slab.walls.indexed)
            if (gradientId != null)
              polygon(wall.points, 'url(#$gradientId-$index)')
            else
              polygon(
                wall.points,
                wall.light > 0 ? 'white' : 'black',
                opacity: wall.light.abs() * .50,
              ),
          for (final button in slab.buttons)
            polygon(
              button,
              'color-mix(in srgb, $fill 67.5%, #0e1014)',
              hardware: 'side-button',
            ),
        ],
      ],
    );
  }

  static Component _railGradient(String id, MockupShellWall wall, String fill) {
    final axis = wall.gradientAxis;
    return Component.element(
      tag: 'linearGradient',
      attributes: {
        'id': id,
        'gradientUnits': 'userSpaceOnUse',
        'x1': '${axis.start.x}',
        'y1': '${axis.start.y}',
        'x2': '${axis.end.x}',
        'y2': '${axis.end.y}',
      },
      children: [
        for (final (index, tint) in wall.finishTints.indexed)
          Component.element(
            tag: 'stop',
            attributes: {
              'offset': '${MockupRailFinish.stops[index]}',
              'stop-color':
                  'color-mix(in srgb, $fill, '
                  '${tint > 0 ? 'white' : 'black'} ${tint.abs() * 100}%)',
            },
          ),
      ],
    );
  }

  /// One flat part — an empty `<div>` wearing its slot chrome.
  static Component _part(WebElementChrome chrome) =>
      div(const [], classes: chrome.className, styles: chrome.inlineStyles);

  /// One part of the island: its text, its drawing, or the box its parts
  /// draw in — the three things a `MockupDevice` status bar item is, and
  /// drawn as that component draws them.
  static Component _islandItem(ResolvedMockupDeviceStatusItem item) {
    final content = item.content;
    final text = content.text;
    if (text != null) {
      return Component.element(
        tag: 'span',
        classes: item.root.className,
        styles: item.root.inlineStyles,
        // The span carries the role's typography and colour; `Text` sets
        // neither of its own, so it inherits them.
        children: [Text(text)],
      );
    }
    if (content.path case final path?) {
      return Component.element(
        tag: 'svg',
        classes: item.root.className,
        styles: item.root.inlineStyles,
        attributes: {'viewBox': content.viewBox!, ..._kPicture},
        children: [
          Component.element(
            tag: 'path',
            attributes: {
              'd': path,
              'fill': 'currentColor',
              'fill-rule': content.fillRule!,
            },
          ),
        ],
      );
    }

    return div(
      [for (final part in item.parts) _islandItem(part)],
      classes: item.root.className,
      styles: item.root.inlineStyles,
    );
  }
}

/// What takes a subtree out of focus, pointer and the accessibility tree.
const Map<String, String> _kInert = {'inert': ''};

/// A half holds a second rendering of what the hidden open body already
/// holds: a picture, to nobody's hand and read to nobody twice.
const Map<String, String> _kCopy = {'inert': '', 'aria-hidden': 'true'};

/// What keeps a drawing of the device's own from assistive technology: the
/// island is a picture of an operating system, as a `MockupDevice`'s status
/// bar is.
const Map<String, String> _kPicture = {'aria-hidden': 'true'};

/// Chain sugar mirroring the Flutter `MockupFoldable.withStyle` extension —
/// merges a [CoreMockupFoldableStyle] patch into
/// [MockupFoldable.mockupFoldableStyle] via the existing
/// [MockupFoldable.copyWith].
///
/// Later `.withStyle(...)` calls in a chain win on conflicting fields
/// (matches `CoreMockupFoldableStyle.merge` right-side-wins semantics).
extension MockupFoldableStyleChain on MockupFoldable {
  /// Returns a copy of this [MockupFoldable] with [patch] merged into
  /// [mockupFoldableStyle] (patch fields win on conflict).
  MockupFoldable withStyle(CoreMockupFoldableStyle patch) => copyWith(
    mockupFoldableStyle:
        (mockupFoldableStyle ?? const CoreMockupFoldableStyle()).merge(patch),
  );
}

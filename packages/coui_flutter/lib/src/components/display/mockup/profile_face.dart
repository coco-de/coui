import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/painting.dart' as painting;

/// Screen corners at native scale, expanded by [outset] for the outer frame.
BorderRadius profileRadius(MockupCorners corners, {double outset = 0}) {
  return BorderRadius.only(
    topLeft: Radius.circular(corners.topLeft + outset),
    topRight: Radius.circular(corners.topRight + outset),
    bottomRight: Radius.circular(corners.bottomRight + outset),
    bottomLeft: Radius.circular(corners.bottomLeft + outset),
  );
}

/// The screen and child are laid out at native size before the whole face is
/// fitted into its stage. Text, screen corners and overlays scale together.
class MockupProfileFace extends StatelessWidget {
  /// Builds a single measured display, fitted to the given slab.
  const MockupProfileFace({
    required this.viewport,
    required this.width,
    required this.chrome,
    required this.frameColor,
    required this.screenBrightness,
    required this.contentFit,
    required this.showCamera,
    required this.showStatus,
    required this.showGestureBar,
    required this.showCutouts,
    required this.showHinge,
    required this.showSystemBars,
    required this.showSafeArea,
    required this.measurements,
    required this.child,
    this.motionOverlay,
    super.key,
    this.height,
    this.active = true,
    this.standbyColor,
    this.foldState,
  });

  /// Current display geometry and matching measurement, when available.
  final MockupViewport viewport;

  /// Available stage width in display units.
  final double width;

  /// Available slab height on a folding device.
  final double? height;

  /// Whether this face can display measured system regions.
  final bool active;

  /// Glass fill behind physical lenses when the display is asleep.
  final Color? standbyColor;

  /// Resolved frame and screen fills.
  final ResolvedMockupDevice chrome;

  /// Explicit frame colour in the page theme.
  final CoreColor? frameColor;

  /// Preview brightness applied inside the screen mask.
  final CoreBrightness? screenBrightness;

  /// Which window rectangle holds the child.
  final MockupContentFit contentFit;

  /// Paint camera decoration in its measured bounds.
  final bool showCamera;

  /// Paint measured status bar decoration.
  final bool showStatus;

  /// Paint measured navigation chrome.
  final bool showGestureBar;

  /// Highlight camera and cutout bounds.
  final bool showCutouts;

  /// Highlight hinge occlusion and fold lines.
  final bool showHinge;

  /// Highlight raw system bar insets.
  final bool showSystemBars;

  /// Outline the measured safe rectangle.
  final bool showSafeArea;

  /// Numeric guides to draw on the active display.
  final Set<MockupMeasurement> measurements;

  /// Optional fold-motion paint above all guides on the active glass.
  final Widget? motionOverlay;

  /// Inner-screen fold posture reported to the child.
  final CoreFoldState? foldState;

  /// The one live subtree mounted on the active face.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = resolveOutlinedContainer(
      context,
      containerStyle: chrome.containerStyle,
    );
    final size = Size(viewport.bodyWidth, viewport.bodyHeight);
    final color = frameColor;
    final screen = Builder(builder: _screen);
    Widget glass = screenBrightness == null
        ? screen
        : BrightnessScope(brightness: screenBrightness!, child: screen);
    final seal = viewport.glassSeal;
    if (seal > 0) {
      glass = DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xff17181b),
          borderRadius: profileRadius(viewport.corners, outset: seal),
        ),
        child: Padding(padding: EdgeInsets.all(seal), child: glass),
      );
    }
    return SizedBox(
      width: width,
      height: height ?? width * size.height / size.width,
      child: FittedBox(
        child: SizedBox.fromSize(
          size: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color != null
                  ? theme.colorScheme.resolve(color).toValue()
                  : body.backgroundGradient == null
                  ? body.backgroundColor
                  : null,
              gradient: color == null ? body.backgroundGradient : null,
              borderRadius: profileRadius(
                viewport.corners,
                outset: viewport.frameRail,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(viewport.frameRail - seal),
              child: glass,
            ),
          ),
        ),
      ),
    );
  }

  Widget _screen(BuildContext context) {
    final layout = viewport.safeAreaReference ?? viewport;
    final bounds = _rect(layout.contentRect(contentFit));
    final window = _rect(layout.window);
    final windowCorners = layout.capture?.windowCorners;
    final colors = Theme.of(context).colorScheme;
    final background = colors.resolve(chrome.screenBackground).toValue();
    final barColor = colors.resolve(CoreColor.secondary).toValue();
    final hingeColor = colors.resolve(CoreColor.tertiary).toValue();
    final cutoutColor = colors.resolve(CoreColor.categoryPurple).toValue();
    final barChrome = colors
        .resolve(CoreColor.onSurface)
        .toValue()
        .withValues(alpha: .18);
    final fold = foldState;
    final foldRegions = viewport.regions.where(
      (r) => r.kind == .hinge || r.kind == .foldLine,
    );
    // A full-screen child consumes the measured insets through SafeArea.
    // The safe-area slot already applied them when positioning the child.
    final insets = contentFit == MockupContentFit.fullScreen
        ? layout.safeInsets
        : null;
    final padding = insets == null
        ? EdgeInsets.zero
        : EdgeInsets.fromLTRB(
            insets.left,
            insets.top,
            insets.right,
            insets.bottom,
          );
    final media = (MediaQuery.maybeOf(context) ?? const MediaQueryData())
        .copyWith(
          size: bounds.size,
          devicePixelRatio: viewport.screen.scale,
          padding: padding,
          viewPadding: padding,
          viewInsets: EdgeInsets.zero,
          systemGestureInsets: EdgeInsets.zero,
          displayFeatures: [
            if (fold != null)
              for (final (rect, type) in [
                for (final region in foldRegions)
                  (
                    _rect(region.foldBounds),
                    region.kind == .hinge
                        ? ui.DisplayFeatureType.hinge
                        : ui.DisplayFeatureType.fold,
                  ),
                if (foldRegions.isEmpty)
                  (
                    viewport.hasHorizontalHinge
                        ? Rect.fromLTWH(
                            0,
                            viewport.height / 2,
                            viewport.width,
                            0,
                          )
                        : Rect.fromLTWH(
                            viewport.width / 2,
                            0,
                            0,
                            viewport.height,
                          ),
                    ui.DisplayFeatureType.fold,
                  ),
              ])
                if (bounds.overlaps(rect))
                  ui.DisplayFeature(
                    bounds: bounds.intersect(rect).shift(-bounds.topLeft),
                    type: type,
                    state: fold == .flat
                        ? ui.DisplayFeatureState.postureFlat
                        : ui.DisplayFeatureState.postureHalfOpened,
                  ),
          ],
        );

    return ClipRRect(
      clipper: _ScreenMask(profileRadius(viewport.corners)),
      child: ColoredBox(
        color: standbyColor ?? background,
        child: Stacks(
          children: [
            _position(
              window,
              ClipRRect(
                clipper: windowCorners == null
                    ? null
                    : _ScreenMask(profileRadius(windowCorners)),
                child: Stacks(
                  children: [
                    _position(
                      bounds.shift(-window.topLeft),
                      ClipRect(
                        child: MediaQuery(data: media, child: child),
                      ),
                    ),
                    if (active && showSafeArea) ...[
                      for (final margin in layout.safeAreaMargins)
                        _overlay(
                          _rect(margin).shift(-window.topLeft),
                          BoxDecoration(
                            color: colors
                                .resolve(
                                  CoreColor.categoryOrange.scaleAlpha(
                                    CoreOpacity.opacity25,
                                  ),
                                )
                                .toValue(),
                          ),
                        ),
                      if (layout.safeRect case final safe?)
                        _overlay(
                          _rect(safe).shift(-window.topLeft),
                          BoxDecoration(
                            color: colors
                                .resolve(
                                  CoreColor.success.scaleAlpha(
                                    CoreOpacity.opacity16,
                                  ),
                                )
                                .toValue(),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            if (active) ...[
              for (final region in viewport.regions) ...[
                if (region.kind == .gesture && showSystemBars)
                  _overlay(
                    _rect(region.rect),
                    BoxDecoration(color: barColor.withValues(alpha: .18)),
                  ),
                if ((region.kind == .cutout ||
                        region.kind == .camera ||
                        region.kind == .reserved) &&
                    showCutouts)
                  _overlay(
                    _rect(region.rect),
                    BoxDecoration(
                      color: cutoutColor.withValues(
                        alpha: CoreOpacity.opacity25,
                      ),
                      border: Border.all(color: cutoutColor),
                    ),
                  ),
                if ((region.kind == .hinge || region.kind == .foldLine) &&
                    showHinge)
                  _overlay(
                    _visibleLine(_rect(region.rect)),
                    BoxDecoration(color: hingeColor.withValues(alpha: .6)),
                  ),
              ],
              if (layout.systemBars case final bars?)
                for (final (:rect, :visible) in [
                  if (bars.top > 0)
                    (
                      rect: Rect.fromLTWH(
                        window.left,
                        window.top,
                        window.width,
                        bars.top,
                      ),
                      visible: showStatus,
                    ),
                  if (bars.right > 0)
                    (
                      rect: Rect.fromLTWH(
                        window.right - bars.right,
                        window.top,
                        bars.right,
                        window.height,
                      ),
                      visible: showGestureBar,
                    ),
                  if (bars.bottom > 0)
                    (
                      rect: Rect.fromLTWH(
                        window.left,
                        window.bottom - bars.bottom,
                        window.width,
                        bars.bottom,
                      ),
                      visible: showGestureBar,
                    ),
                  if (bars.left > 0)
                    (
                      rect: Rect.fromLTWH(
                        window.left,
                        window.top,
                        bars.left,
                        window.height,
                      ),
                      visible: showGestureBar,
                    ),
                ]) ...[
                  if (visible) _overlay(rect, BoxDecoration(color: barChrome)),
                  if (showSystemBars)
                    _overlay(
                      rect,
                      BoxDecoration(color: barColor.withValues(alpha: .33)),
                    ),
                ],
            ],
            if (showCamera)
              for (final lens in viewport.cameraBounds)
                _overlay(
                  _rect(lens),
                  BoxDecoration(
                    color: chrome.cameraColor,
                    borderRadius: BorderRadius.circular(
                      _rect(lens).shortestSide / 2,
                    ),
                    border: viewport.screen.cameraArtwork.isEmpty
                        ? null
                        : Border.all(
                            color: const Color(0xff45474a),
                            width: lens.width * .07,
                          ),
                  ),
                ),
            if (active && measurements.isNotEmpty)
              _position(
                Rect.fromLTWH(0, 0, viewport.width, viewport.height),
                IgnorePointer(
                  child: CustomPaint(
                    painter: _MeasurementPainter(viewport, measurements),
                  ),
                ),
              ),
            if (motionOverlay case final overlay?)
              Position.fill(child: overlay),
          ],
        ),
      ),
    );
  }

  static Rect _rect(CoreMockupDeviceRect r) =>
      Rect.fromLTWH(r.left, r.top, r.width, r.height);
  static Rect _visibleLine(Rect r) =>
      Rect.fromLTWH(r.left, r.top, math.max(1, r.width), math.max(1, r.height));
  static Widget _position(Rect r, Widget child) => Position(
    left: r.left,
    top: r.top,
    width: r.width,
    height: r.height,
    child: child,
  );
  static Widget _overlay(Rect r, BoxDecoration paint) => _position(
    r,
    IgnorePointer(
      child: ExcludeSemantics(child: DecoratedBox(decoration: paint)),
    ),
  );
}

/// Flutter uses an explicit clipper for hit testing rounded corners. The
/// screen and any split-window mask therefore clip both painting and input.
class _ScreenMask extends CustomClipper<RRect> {
  const _ScreenMask(this.radius);
  final BorderRadius radius;

  @override
  RRect getClip(Size size) => radius.toRRect(Offset.zero & size);

  @override
  bool shouldReclip(_ScreenMask oldClipper) => oldClipper.radius != radius;
}

class _MeasurementPainter extends CustomPainter {
  const _MeasurementPainter(this.viewport, this.selected);

  final MockupViewport viewport;
  final Set<MockupMeasurement> selected;

  @override
  void paint(Canvas canvas, Size size) {
    for (final mark in viewport.measureMarks(selected)) {
      final ink = Color(MockupMeasurementGeometry.ink(mark.kind));
      final bounds = MockupProfileFace._rect(mark.bounds);
      final brush = Paint()..color = ink.withValues(alpha: .13);
      canvas.drawRect(bounds, brush);
      brush
        ..color = ink
        ..style = PaintingStyle.stroke;
      canvas.drawRect(bounds, brush);
      final badge = MockupProfileFace._rect(viewport.measurementBadge(mark));
      brush.style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(badge, const Radius.circular(3)),
        brush,
      );
      final label = painting.TextPainter(
        text: painting.TextSpan(
          text: mark.label,
          style: const painting.TextStyle(
            color: Color(0xffffffff),
            fontSize: 14,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      label.paint(
        canvas,
        badge.center - Offset(label.width / 2, label.height / 2),
      );
      label.dispose();
    }
  }

  @override
  bool shouldRepaint(_MeasurementPainter old) =>
      viewport != old.viewport || selected != old.selected;
}

import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/base/brightness_scope.dart';
import 'package:coui_web/src/components/display/mockup_device/mockup_device_style.dart';
import 'package:coui_web/src/components/infra/outlined_container/outlined_container.dart';
import 'package:coui_web/src/components/text/text.dart' show Text;
import 'package:coui_web/src/util/core_to_css.dart';
import 'package:jaspr/dom.dart' show Styles, div;
import 'package:jaspr/jaspr.dart' hide Text;

/// The open stage preserves the aspect of the inner body.
double profileFaceHeight(MockupViewport viewport, double width) =>
    viewport.scaleForWidth(width) * viewport.bodyHeight;

/// Mask used by both the screen and the shade above it.
CoreBorderRadius profileFaceRadius(
  MockupViewport viewport,
  double outset,
  double scale,
) {
  final corners = viewport.corners;
  return CoreBorderRadius.only(
    topLeft: (corners.topLeft + outset) * scale,
    topRight: (corners.topRight + outset) * scale,
    bottomLeft: (corners.bottomLeft + outset) * scale,
    bottomRight: (corners.bottomRight + outset) * scale,
  );
}

/// Physical corner geometry bypasses the theme's decorative radius tokens.
String profileCornerCss(CoreBorderRadius corners) => [
  corners.topLeft,
  corners.topRight,
  corners.bottomRight,
  corners.bottomLeft,
].map(pinnedLengthCss).join(' ');

/// Builds the measured face in its native coordinate system. The child,
/// mask, frame and overlays are all under the same CSS transform.
Component profileFace({
  required MockupViewport viewport,
  required Component child,
  required double width,
  required ResolvedMockupDevice chrome,
  required CoreColor? frameColor,
  required MockupContentFit contentFit,
  required bool showSafeArea,
  required Set<MockupMeasurement> measurements,
  required bool showCutouts,
  required bool showHinge,
  required bool showSystemBars,
  required bool showCamera,
  required bool showStatusBar,
  required bool showGestureBar,
  required CoreBrightness? screenBrightness,
  Component? motionOverlay,
  CoreColor? standbyColor,
  double? availableHeight,
  bool active = true,
}) {
  final rail = viewport.frameRail;
  final height = availableHeight ?? profileFaceHeight(viewport, width);
  final geometry = viewport.fitFrame(width, height);
  final layout = viewport.safeAreaReference ?? viewport;
  final window = layout.window;
  final decorationFill = CoreColor.onSurface.scaleAlpha(.18).toValue();
  final bars = layout.systemBars;
  final bounds = layout.contentRect(contentFit);
  final windowCorners = layout.capture?.windowCorners;
  CoreMockupDeviceRect inWindow(CoreMockupDeviceRect rect) => (
    left: rect.left - window.left,
    top: rect.top - window.top,
    width: rect.width,
    height: rect.height,
  );
  final screenChildren = <Component>[
    div(
      [
        div(
          [child],
          attributes: const {'data-mockup-layer': 'content'},
          styles: Styles(
            raw: {
              ..._box(inWindow(bounds)),
              'overflow': 'hidden',
            },
          ),
        ),
        if (active && showSafeArea) ...[
          for (final margin in layout.safeAreaMargins)
            _layer('safe-area-margin', inWindow(margin), {
              'background-color': CoreColor.categoryOrange
                  .scaleAlpha(CoreOpacity.opacity25)
                  .toValue(),
            }),
          if (layout.safeRect case final safe?)
            _layer('safe-area', inWindow(safe), {
              'background-color': CoreColor.success
                  .scaleAlpha(CoreOpacity.opacity16)
                  .toValue(),
            }),
        ],
      ],
      attributes: const {'data-mockup-layer': 'window'},
      styles: Styles(
        raw: {
          ..._box(window),
          'overflow': 'hidden',
          if (windowCorners != null)
            'border-radius': profileCornerCss(
              CoreBorderRadius.only(
                topLeft: windowCorners.topLeft,
                topRight: windowCorners.topRight,
                bottomRight: windowCorners.bottomRight,
                bottomLeft: windowCorners.bottomLeft,
              ),
            ),
        },
      ),
    ),
    if (active) ...[
      for (final region in viewport.regions) ...[
        if (region.kind == .gesture && showSystemBars)
          _layer('gesture', region.rect, {
            'background-color': decorationFill,
          }),
        if ((region.kind == .cutout ||
                region.kind == .camera ||
                region.kind == .reserved) &&
            showCutouts)
          _layer(region.kind.name, region.rect, {
            'background-color': CoreColor.categoryPurple
                .scaleAlpha(CoreOpacity.opacity25)
                .toValue(),
            'outline': '1px solid ${CoreColor.categoryPurple.toValue()}',
            'outline-offset': '-1px',
          }),
        if ((region.kind == .hinge || region.kind == .foldLine) && showHinge)
          _layer(region.kind.name, region.rect, {
            'background-color': CoreColor.tertiary.scaleAlpha(.6).toValue(),
            'min-width': pinnedLengthCss(1),
            'min-height': pinnedLengthCss(1),
          }),
      ],
      if (bars != null)
        for (final (side, rect) in _barRects(window, bars)) ...[
          if (side == 'top' ? showStatusBar : showGestureBar)
            _layer('bar-decoration', rect, {
              'background-color': decorationFill,
            }),
          if (showSystemBars)
            _layer('system-bar', rect, {
              'background-color': CoreColor.secondary.scaleAlpha(.33).toValue(),
            }),
        ],
    ],
    if (showCamera)
      for (final lens in viewport.cameraBounds)
        _layer('hardware', lens, {
          'background-color': 'black',
          'border-radius': '9999px',
          if (viewport.screen.cameraArtwork.isNotEmpty)
            'box-shadow':
                'inset 0 0 0 ${pinnedLengthCss(lens.width * .07)} #45474a',
        }),
    if (active)
      for (final mark in viewport.measureMarks(measurements))
        ..._measurement(viewport, mark),
    ?motionOverlay,
  ];
  final screen = div(
    screenChildren,
    classes: chrome.screen.className,
    attributes: const {'data-mockup-layer': 'screen'},
    styles: Styles.combine([
      ?chrome.screen.inlineStyles,
      Styles(
        raw: {
          ..._box((
            left: rail,
            top: rail,
            width: viewport.width,
            height: viewport.height,
          )),
          if (standbyColor != null) 'background-color': standbyColor.toValue(),
          if (viewport.glassSeal > 0)
            'box-shadow':
                '0 0 0 ${pinnedLengthCss(viewport.glassSeal)} #17181b',
          'border-radius': profileCornerCss(profileFaceRadius(viewport, 0, 1)),
          'overflow': 'hidden',
        },
      ),
    ]),
  );
  return div(
    [
      div(
        [
          OutlinedContainer(
            classes: chrome.frame.className,
            containerStyle: chrome.frameStyle,
            css: Styles(
              raw: {
                'border-radius': profileCornerCss(
                  profileFaceRadius(viewport, rail, 1),
                ),
                if (frameColor != null) ...{
                  'background-image': 'none',
                  'background-color': frameColor.toValue(),
                },
              },
            ),
          ),
          if (screenBrightness != null)
            BrightnessScope(brightness: screenBrightness, child: screen)
          else
            screen,
        ],
        styles: Styles(
          raw: {
            ..._box((
              left: geometry.body.left,
              top: geometry.body.top,
              width: viewport.bodyWidth,
              height: viewport.bodyHeight,
            )),
            'transform': 'scale(${geometry.scale})',
            'transform-origin': 'top left',
          },
        ),
      ),
    ],
    attributes: {'data-mockup-display': viewport.display.name},
    styles: Styles(
      raw: {
        'position': 'relative',
        'width': pinnedLengthCss(width),
        'height': pinnedLengthCss(height),
      },
    ),
  );
}

Map<String, String> _box(CoreMockupDeviceRect rect) => {
  'position': 'absolute',
  'left': pinnedLengthCss(rect.left),
  'top': pinnedLengthCss(rect.top),
  'width': pinnedLengthCss(rect.width),
  'height': pinnedLengthCss(rect.height),
};

Component _layer(
  String name,
  CoreMockupDeviceRect rect,
  Map<String, String> paint,
) => div(
  const [],
  attributes: {'aria-hidden': 'true', 'data-mockup-layer': name},
  styles: Styles(raw: {..._box(rect), 'pointer-events': 'none', ...paint}),
);

Iterable<(String, CoreMockupDeviceRect)> _barRects(
  CoreMockupDeviceRect window,
  MockupInsets bars,
) sync* {
  if (bars.top > 0) {
    yield (
      'top',
      (
        left: window.left,
        top: window.top,
        width: window.width,
        height: bars.top,
      ),
    );
  }
  if (bars.right > 0) {
    yield (
      'right',
      (
        left: window.left + window.width - bars.right,
        top: window.top,
        width: bars.right,
        height: window.height,
      ),
    );
  }
  if (bars.bottom > 0) {
    yield (
      'bottom',
      (
        left: window.left,
        top: window.top + window.height - bars.bottom,
        width: window.width,
        height: bars.bottom,
      ),
    );
  }
  if (bars.left > 0) {
    yield (
      'left',
      (
        left: window.left,
        top: window.top,
        width: bars.left,
        height: window.height,
      ),
    );
  }
}

Iterable<Component> _measurement(
  MockupViewport viewport,
  MockupMeasureMark mark,
) sync* {
  final rgb = MockupMeasurementGeometry.ink(mark.kind) & 0xffffff;
  final ink = '#${rgb.toRadixString(16).padLeft(6, '0')}';
  yield _layer('measurement-bounds', mark.bounds, {
    'box-sizing': 'border-box',
    'min-width': '1px',
    'min-height': '1px',
    'outline': '1px solid $ink',
    'outline-offset': '-1px',
    'background': '${ink}20',
  });
  yield div(
    [Text(mark.label)],
    attributes: {
      'data-mockup-measurement': mark.kind.name,
      'aria-hidden': 'true',
    },
    styles: Styles(
      raw: {
        ..._box(viewport.measurementBadge(mark)),
        'background': ink,
        'color': '#fff',
        'pointer-events': 'none',
        'white-space': 'nowrap',
        'border-radius': '3px',
        'text-align': 'center',
        'font': '600 14px/21px monospace',
      },
    ),
  );
}

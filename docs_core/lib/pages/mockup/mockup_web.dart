import 'package:coui_web/coui_web.dart';

import '../../previews/examples/web/mockup/mockup_checkout_screen.dart';
import '../../previews/examples/web/mockup/mockup_inspector_example.dart';
import '../../previews/props/web_prop_previews.dart';
import 'mockup_page.dart';

WebPropPreviewBuilder? get propPreview => _mockup;

final Map<String, Component Function()> demos = {
  'mockup/browser-anatomy': () => _window(
    const Mockup.browser(
      addressBar: mockupAddress,
      child: MockupCheckoutScreen(),
    ),
  ),
  'mockup/tablet': () => _deviceScene(genericPhoneWidth + genericDeviceGap + genericTabletWidth, [
    Mockup.device(width: genericPhoneWidth, useDeviceResolution: true, child: const MockupCheckoutScreen()),
    Mockup.device(
      width: genericTabletWidth,
      device: .tablet,
      useDeviceResolution: true,
      child: const MockupCheckoutScreen(),
    ),
  ]),
  'mockup/landscape': () => _deviceScene(genericLandscapeWidth, [
    Mockup.device(
      width: genericLandscapeWidth,
      orientation: .landscape,
      useDeviceResolution: true,
      child: const MockupCheckoutScreen(),
    ),
  ]),
  'mockup/app-window': () => _window(const Mockup.desktop(child: MockupCheckoutScreen())),
  'mockup/browser-in-device': () => Mockup.device(
    width: mockupPhoneWidth,
    profile: mockupPhoneProfile,
    contentFit: MockupContentFit.safeArea,
    child: const Mockup.browser(addressBar: mockupAddress, child: MockupCheckoutScreen()),
  ),
};

Component _mockup(Map<String, String> props, String? label) {
  final color = mockupFrameColor(props);
  return switch (props['mode']) {
    'desktop' => _window(Mockup.desktop(frameColor: color, child: const MockupCheckoutScreen())),
    'browser' => _window(
      Mockup.browser(addressBar: mockupAddress, frameColor: color, child: const MockupCheckoutScreen()),
    ),
    _ => MockupInspectorExample.playground(props: props, frameColor: color),
  };
}

/// Lay out both windows at desktop size and fit their rendered frame to the pane.
Component _window(Component child) => div(
  attributes: const {'data-mockup-window': ''},
  styles: const Styles(
    raw: {
      'width': '100%',
      'max-width': '440px',
      'aspect-ratio': '800 / 520',
      'container-type': 'inline-size',
      'overflow': 'clip',
      'overflow-clip-margin': '3px',
      'position': 'relative',
    },
  ),
  [
    div(
      styles: const Styles(
        raw: {
          'position': 'absolute',
          'inset': '0 auto auto 0',
          'width': '800px',
          'height': '520px',
          'transform-origin': 'top left',
          'transform': 'scale(tan(atan2(100cqw, 800px)))',
        },
      ),
      [child],
    ),
  ],
);

Component _deviceScene(double width, List<Component> devices) => div(
  styles: Styles(raw: {'width': '100%', 'max-width': '${width}px', 'container-type': 'inline-size'}),
  [
    div(
      styles: Styles(
        raw: {
          'display': 'flex',
          'align-items': 'flex-end',
          'gap': '${genericDeviceGap}px',
          'width': '${width}px',
          'zoom': 'min(1, tan(atan2(100cqw, ${width}px)))',
        },
      ),
      devices,
    ),
  ],
);

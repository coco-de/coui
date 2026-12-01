import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/examples/flutter/mockup/mockup_checkout_screen.dart';
import '../../previews/examples/flutter/mockup/mockup_inspector_example.dart';
import '../../previews/props/flutter_prop_previews.dart';
import 'mockup_page.dart';

FlutterPropPreviewBuilder? get propPreview => _mockup;

final Map<String, Widget Function()> demos = {
  'mockup/browser-anatomy': () => _windowPreview(
    const Mockup.browser(
      addressBar: mockupAddress,
      child: MockupCheckoutScreen(),
    ),
  ),
  'mockup/tablet': () => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: genericDeviceGap,
      children: [
        Mockup.device(width: genericPhoneWidth, useDeviceResolution: true, child: const MockupCheckoutScreen()),
        Mockup.device(
          width: genericTabletWidth,
          device: .tablet,
          useDeviceResolution: true,
          child: const MockupCheckoutScreen(),
        ),
      ],
    ),
  ),
  'mockup/landscape': () => FittedBox(
    fit: BoxFit.scaleDown,
    child: Mockup.device(
      width: genericLandscapeWidth,
      orientation: .landscape,
      useDeviceResolution: true,
      child: const MockupCheckoutScreen(),
    ),
  ),
  'mockup/app-window': () => _windowPreview(const Mockup.desktop(child: MockupCheckoutScreen())),
  'mockup/browser-in-device': () => Mockup.device(
    width: mockupPhoneWidth,
    profile: mockupPhoneProfile,
    contentFit: MockupContentFit.safeArea,
    child: const Mockup.browser(addressBar: mockupAddress, child: MockupCheckoutScreen()),
  ),
};

Widget _mockup(Map<String, String> props, String? label) {
  final color = mockupFrameColor(props);
  return switch (props['mode']) {
    'browser' => _windowPreview(
      Mockup.browser(
        addressBar: mockupAddress,
        frameColor: color,
        child: const MockupCheckoutScreen(),
      ),
    ),
    'desktop' => _windowPreview(Mockup.desktop(frameColor: color, child: const MockupCheckoutScreen())),
    _ => MockupInspectorExample.playground(props: props, frameColor: color),
  };
}

Widget _windowPreview(Widget window) => Center(
  widthFactor: 1,
  heightFactor: 1,
  child: SizedBox(
    width: 440,
    child: AspectRatio(
      aspectRatio: 800 / 520,
      child: FittedBox(child: SizedBox(width: 800, height: 520, child: window)),
    ),
  ),
);

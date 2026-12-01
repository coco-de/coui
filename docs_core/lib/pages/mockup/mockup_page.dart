/// Controls and snippets shared by the Flutter and Jaspr documentation.
library;

import 'package:coui_core/coui_core.dart';

import '../../previews/examples/mockup_inspection.dart';
import '../../shared/playground_spec.dart';
import '../../shared/size_spec.dart';

export '../../previews/examples/mockup_inspection.dart'
    show mockupAddress, mockupFoldableWidth, mockupModes, mockupPhoneWidth;

const String slug = 'mockup';
const String mockupPageTitle = 'CoUI 문서';

// Display the generic devices together at half their logical resolution.
// width is the outer body, so add the two rails and bezels to the screen.
double _deviceWidth(CoreMockupDevice device, {bool landscape = false}) {
  final style = CoreMockupDeviceStyle.defaultsByDevice[device]!;
  final reference = landscape ? style.landscapeSystemBarReferenceWidth! : style.systemBarReferenceWidth!;
  final inset = (style.railWidth ?? CoreMockupDeviceStyle.defaultRailWidth) + style.bezelWidth!;
  return reference / 2 + 2 * inset;
}

final genericPhoneWidth = _deviceWidth(CoreMockupDevice.phone);
final genericTabletWidth = _deviceWidth(CoreMockupDevice.tablet);
final genericLandscapeWidth = _deviceWidth(CoreMockupDevice.phone, landscape: true);
const double genericDeviceGap = 16;

final mockupPhoneProfile = MockupProfileSelection(
  model: MockupProfiles.iphone18ProMax,
  condition: MockupProfiles.iphone18ProMax.defaultCondition,
);

DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'mode': 'device'},
  controls: [
    DocsPlaygroundChoice(label: '프레임', prop: 'mode', options: mockupModes),
    DocsPlaygroundChoice(label: 'frameColor', prop: 'frameColor', options: ['기본', 'primary', '#475569']),
  ],
  code: _code,
);

DocsSizeSpec Function()? get sizeSpec => null;

CoreColor? mockupFrameColor(Map<String, String> props) => switch (props['frameColor']) {
  'primary' => const CoreColor.token(CoreColors.primary),
  '#475569' => const CoreColor(0xFF475569),
  _ => null,
};

String _code(Map<String, String> props, String? label) => MockupInspection.playground(props).code;

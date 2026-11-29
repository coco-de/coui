/// FocusOutline 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="focus-outline/...">` 가 읽는다. 같은 이름의 Web
/// 파일(`focus_outline_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// 링은 `focused` 값만으로 켜지므로 정지 화면에서도 그대로 보인다. 링은 자리를
/// 차지하지 않으므로, 장면의 칸 사이는 링이 겹치지 않을 만큼 띄운다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'focus_outline_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _focusOutline;

/// 장면 이름(`focus-outline/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'focus-outline/anatomy': () => _cardRing(focused: true),
  'focus-outline/shapes': () => _row([
    _captioned(CoreFocusOutlineShape.rectangle.name, _cardRing(focused: true)),
    _captioned(CoreFocusOutlineShape.circle.name, _avatarRing(focused: true)),
  ]),
  'focus-outline/radius': () => _row([
    _captioned(page.focusOutlineSquareCaption, _squareRing()),
    _captioned(page.focusOutlineMatchedCaption, _cardRing(focused: true)),
  ]),
  'focus-outline/states': () => _row([
    for (final focused in [false, true]) _captioned('focused: $focused', _cardRing(focused: focused)),
  ]),
};

Widget _focusOutline(Map<String, String> props, String? label) {
  final focused = page.focusOutlinePreviewFocused(props);
  return switch (page.focusOutlinePreviewShape(props)) {
    CoreFocusOutlineShape.rectangle => _cardRing(focused: focused),
    CoreFocusOutlineShape.circle => _avatarRing(focused: focused),
  };
}

/// 링으로 감싸는 카드.
Widget _card() => const Card(variant: CoreCardVariant.outlined, child: Text(page.focusOutlineCardLabel));

/// 카드의 모서리를 따라가는 링.
Widget _cardRing({required bool focused}) => FocusOutline(
  focused: focused,
  focusOutlineStyle: page.focusOutlineCardRingStyle,
  child: _card(),
);

/// `borderRadius` 를 주지 않아 모서리가 각진 링.
Widget _squareRing() => FocusOutline(focused: true, child: _card());

/// 원형 아바타를 감싸는 링.
Widget _avatarRing({required bool focused}) => FocusOutline(
  focused: focused,
  shape: CoreFocusOutlineShape.circle,
  child: const Avatar(initials: page.focusOutlineInitials, size: CoreComponentSize.lg),
);

/// 장면의 칸들을 나란히 놓는다. 아래 끝을 맞춰 이름이 한 줄에 선다.
Widget _row(List<Widget> children) => Wrap(
  alignment: WrapAlignment.center,
  crossAxisAlignment: WrapCrossAlignment.end,
  spacing: CoreSpace.space32,
  runSpacing: CoreSpace.space24,
  children: children,
);

/// 아래에 이름을 단 장면 조각.
Widget _captioned(String caption, Widget child) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [child, const Gap.space12(), Text(caption).labelSmall.onSurfaceVariant],
);

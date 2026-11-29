/// FocusOutline 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="focus-outline/...">` 가 읽는다. 같은 이름의 Flutter
/// 파일(`focus_outline_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// Web 의 `FocusOutline` 은 block `<div>` 라, 모든 미리보기는
/// `WebLayout.inlineFlex` 를 주어 링이 child 크기를 따르게 한다. 링은 `focused`
/// 값만으로 켜지므로 정지 화면에서도 그대로 보인다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'focus_outline_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _focusOutline;

/// 장면 이름(`focus-outline/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  // 구조 — 바깥 상자(래퍼)가 container 이고, 카드에 child 표지를 단다.
  'focus-outline/anatomy': () => _cardRing(focused: true, child: _card(attributes: const {'data-docs-part': 'child'})),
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

Component _focusOutline(Map<String, String> props, String? label) {
  final focused = page.focusOutlinePreviewFocused(props);
  return switch (page.focusOutlinePreviewShape(props)) {
    CoreFocusOutlineShape.rectangle => _cardRing(focused: focused),
    CoreFocusOutlineShape.circle => _avatarRing(focused: focused),
  };
}

/// 링으로 감싸는 카드.
Component _card({Map<String, String>? attributes}) => Card(
  variant: CoreCardVariant.outlined,
  attributes: attributes,
  child: const Text(page.focusOutlineCardLabel),
);

/// 카드의 모서리를 따라가는 링.
Component _cardRing({required bool focused, Component? child}) => FocusOutline(
  focused: focused,
  focusOutlineStyle: page.focusOutlineCardRingStyle,
  classes: WebLayout.inlineFlex,
  child: child ?? _card(),
);

/// `borderRadius` 를 주지 않아 모서리가 각진 링.
Component _squareRing() => FocusOutline(focused: true, classes: WebLayout.inlineFlex, child: _card());

/// 원형 아바타를 감싸는 링.
Component _avatarRing({required bool focused}) => FocusOutline(
  focused: focused,
  shape: CoreFocusOutlineShape.circle,
  classes: WebLayout.inlineFlex,
  child: Avatar(initials: page.focusOutlineInitials, size: CoreComponentSize.lg),
);

/// 장면의 칸들을 나란히 놓는다. 아래 끝을 맞춰 이름이 한 줄에 선다.
Component _row(List<Component> children) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-wrap': 'wrap',
      'justify-content': 'center',
      'align-items': 'flex-end',
      'gap': spaceCss(CoreSpace.space32),
    },
  ),
  children,
);

/// 아래에 이름을 단 장면 조각.
Component _captioned(String caption, Component child) => div(
  styles: Styles(
    raw: {'display': 'flex', 'flex-direction': 'column', 'align-items': 'center', 'gap': spaceCss(CoreSpace.space12)},
  ),
  [child, Text(caption).labelSmall.onSurfaceVariant],
);

/// Clickable 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="clickable/...">` · `<Card demo>` · `<Anatomy demo>` 가
/// 읽는다. 같은 이름의 Flutter 파일(`clickable_flutter.dart`)과 컴포넌트 ·
/// 속성 · 장면 이름이 같아야 한다.
///
/// 본문의 장면은 브라우저에서 깨어나지 않는 그림이다. 누른 횟수가 늘어나는
/// 것은 플레이그라운드에서만 보인다. 포커스 링은 키보드로 포커스를 옮겨야
/// 나타나므로, 상태 장면의 링은 `FocusOutline` 으로 그려 둔다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../page_kit_web.dart';
import 'clickable_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _clickable;

/// 장면 이름(`clickable/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'clickable/anatomy': () => Clickable(
    onPressed: () {},
    clickableStyle: page.kClickableCardStyle,
    child: _card(page.kClickableDemoLabel),
  ),
  'clickable/states': () => docsWebDemoRow([
    _captioned(
      page.kClickableRestCaption,
      Clickable(
        onPressed: () {},
        clickableStyle: page.kClickableCardStyle,
        child: _card(page.kClickableDemoLabel),
      ),
    ),
    _captioned(
      page.kClickableDisabledCaption,
      Clickable(
        onPressed: () {},
        enabled: false,
        clickableStyle: page.kClickableCardStyle,
        child: _card(page.kClickableDemoLabel),
      ),
    ),
    _captioned(
      page.kClickableFocusCaption,
      FocusOutline(
        focused: true,
        focusOutlineStyle: page.kClickableRingFigureStyle,
        child: _card(page.kClickableDemoLabel),
      ),
    ),
  ]),
  'clickable/related-button': () => Button(
    variant: CoreButtonVariant.outline,
    onPressed: () {},
    child: const Text(page.kClickableRelatedButtonLabel),
  ),
  'clickable/related-link': () => const Link(
    href: page.kClickableRelatedLinkHref,
    child: Text(page.kClickableRelatedLinkLabel),
  ),
  'clickable/related-focus-outline': () => FocusOutline(
    focused: true,
    focusOutlineStyle: page.kClickableRingFigureStyle,
    child: _card(page.kClickableRelatedRingLabel),
  ),
};

Component _clickable(Map<String, String> props, String? label) => _ClickCounter(
  label: label ?? page.kClickableCountLabel,
  enabled: page.clickablePreviewEnabled(props),
  focusOutline: page.clickablePreviewFocusOutline(props),
  clickableStyle: page.clickablePreviewStyle(props),
);

/// `Clickable` 이 감싸는 테두리 카드.
Component _card(String text) => Card(variant: CoreCardVariant.outlined, child: Text(text));

/// 아래에 설명을 단 장면 조각.
Component _captioned(String caption, Component child) => div(
  styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'align-items': 'center'}),
  [child, const Gap.space12(), Text(caption).labelSmall.onSurfaceVariant],
);

/// `onPressed` 가 불린 횟수를 카드의 글자로 보인다.
class _ClickCounter extends StatefulComponent {
  const _ClickCounter({
    required this.label,
    required this.enabled,
    required this.focusOutline,
    required this.clickableStyle,
  });

  final String label;
  final bool enabled;
  final bool focusOutline;
  final CoreClickableStyle clickableStyle;

  @override
  State<_ClickCounter> createState() => _ClickCounterState();
}

class _ClickCounterState extends State<_ClickCounter> {
  int _count = 0;

  @override
  Component build(BuildContext context) => Clickable(
    onPressed: () => setState(() => _count++),
    enabled: component.enabled,
    focusOutline: component.focusOutline,
    clickableStyle: component.clickableStyle,
    child: _card(page.clickableCountText(component.label, _count)),
  );
}

/// Clickable 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="clickable/...">` · `<Card demo>` · `<Anatomy demo>` 가
/// 읽는다. 같은 이름의 Web 파일(`clickable_web.dart`)과 컴포넌트 · 속성 · 장면
/// 이름이 같아야 한다.
///
/// 포커스 링은 키보드로 포커스를 옮겨야 나타나므로, 상태 장면의 링은
/// `FocusOutline` 으로 그려 둔다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../page_kit_flutter.dart';
import 'clickable_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _clickable;

/// 장면 이름(`clickable/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'clickable/anatomy': () => Clickable(
    onPressed: () {},
    clickableStyle: page.kClickableCardStyle,
    child: _card(page.kClickableDemoLabel),
  ),
  'clickable/states': () => docsFlutterDemoRow([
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

Widget _clickable(Map<String, String> props, String? label) => _ClickCounter(
  label: label ?? page.kClickableCountLabel,
  enabled: page.clickablePreviewEnabled(props),
  focusOutline: page.clickablePreviewFocusOutline(props),
  clickableStyle: page.clickablePreviewStyle(props),
);

/// `Clickable` 이 감싸는 테두리 카드.
Widget _card(String text) => Card(variant: CoreCardVariant.outlined, child: Text(text));

/// 아래에 설명을 단 장면 조각.
Widget _captioned(String caption, Widget child) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [child, const Gap.space12(), Text(caption).labelSmall.onSurfaceVariant],
);

/// `onPressed` 가 불린 횟수를 카드의 글자로 보인다.
class _ClickCounter extends StatefulWidget {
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
  Widget build(BuildContext context) => Clickable(
    onPressed: () => setState(() => _count++),
    enabled: widget.enabled,
    focusOutline: widget.focusOutline,
    clickableStyle: widget.clickableStyle,
    child: _card(page.clickableCountText(widget.label, _count)),
  );
}

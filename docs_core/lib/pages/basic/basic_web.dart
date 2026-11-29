/// Basic 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="basic/...">` 가 읽는다. 같은 이름의 Flutter 파일(`basic_flutter.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'basic_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _basic;

/// 장면 이름(`basic/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'basic/anatomy': () => _anatomySized(
    Basic(
      leading: _part('leading', const Icon(LucideIcons.user)),
      title: _part('title', Text(page.basicDemoTitle)),
      subtitle: _part('subtitle', Text(page.basicDemoSubtitle)),
      content: _part('content', Text(page.basicDemoContent)),
      trailingText: _part('trailing-text', Text(page.basicDemoValue)),
    ),
  ),
  'basic/end': () => _captionedStack([
    for (final end in page.BasicDemoEnd.values) (end.name, _sample(end: end, subtitle: false)),
  ]),
  'basic/list': () => _sized(
    _stretched([
      _listRow(LucideIcons.user, '프로필'),
      const Divider(),
      _listRow(LucideIcons.bell, '알림'),
      const Divider(),
      _listRow(LucideIcons.lock, '보안'),
    ]),
  ),
  'basic/align': () => _captionedStack([
    ('leadingAlignment: center (기본)', _aligned(CoreBasicAlignment.center)),
    ('leadingAlignment: topStart', _aligned(CoreBasicAlignment.topStart)),
  ]),
  'basic/related-listing': () => ListRow(children: [Text('알림'), Text('켜짐')]),
  'basic/related-card': () => Card(variant: CoreCardVariant.outlined, body: Text('카드 본문')),
};

Component _basic(Map<String, String> props, String? label) => _sized(
  _stretched([
    _sample(
      title: label,
      end: page.basicDemoEnd(props),
      leading: previewFlag(props, 'leading'),
      subtitle: previewFlag(props, 'subtitle'),
      content: previewFlag(props, 'content'),
    ),
  ]),
);

Basic _sample({
  String? title,
  page.BasicDemoEnd end = page.BasicDemoEnd.chevron,
  bool leading = true,
  bool subtitle = true,
  bool content = false,
}) => Basic(
  leading: leading ? const Icon(LucideIcons.user) : null,
  title: Text(title ?? page.basicDemoTitle),
  subtitle: subtitle ? Text(page.basicDemoSubtitle) : null,
  content: content ? Text(page.basicDemoContent) : null,
  trailingText: end == page.BasicDemoEnd.value ? Text(page.basicDemoValue) : null,
  trailing: end == page.BasicDemoEnd.button
      ? Button(
          variant: CoreButtonVariant.secondary,
          size: CoreComponentSize.sm,
          onPressed: () {},
          child: Text(page.basicDemoAction),
        )
      : null,
  showTrailingIcon: end != page.BasicDemoEnd.none,
);

Component _listRow(IconName icon, String title) => Basic(
  leading: Icon(icon),
  title: Text(title),
).contentPadding(const CoreEdgeInsets.symmetric(vertical: CoreSpace.space12));

/// 본문이 아이콘보다 높은 줄.
Component _aligned(CoreBasicAlignment alignment) => _stretched([
  Basic(
    leading: const Icon(LucideIcons.user),
    title: Text(page.basicDemoTitle),
    subtitle: Text(page.basicDemoSubtitle),
    content: Text(page.basicDemoContent),
    showTrailingIcon: false,
    basicStyle: CoreBasicStyle(leadingAlignment: alignment),
  ),
]);

/// Flutter 장면처럼 줄이 부모의 폭을 채우도록 세로로 쌓는다.
Component _stretched(List<Component> children) => div(
  styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'width': '100%'}),
  children,
);

/// 장면의 폭을 정한 상자.
Component _sized(Component child) => div(
  styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(page.basicDemoWidth)})'}),
  [child],
);

/// 위에 이름을 단 조각을 세로로 쌓는다.
Component _captionedStack(List<(String, Component)> entries) => _sized(
  div(
    styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space24)}),
    [
      for (final (caption, child) in entries)
        div(
          styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space8)}),
          [Text(caption).labelSmall.onSurfaceVariant, child],
        ),
    ],
  ),
);

/// 구조 그림이 부분을 찾는 표시.
Component _part(String name, Component child) => div(attributes: {'data-docs-part': name}, [child]);

/// 구조 그림의 상자. 구조 그림 영역은 자식 폭에 맞춰 줄어들어 퍼센트 폭이
/// 내용 폭이 되므로, 화면 폭을 기준으로 정한다.
Component _anatomySized(Component child) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'width': 'min(${pinnedLengthCss(page.basicDemoWidth)}, calc(100vw - ${pinnedLengthCss(CoreSpace.space128)}))',
    },
  ),
  [child],
);

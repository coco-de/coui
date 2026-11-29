/// PageHeader 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="page-header/...">` 가 읽는다. 같은 이름의 Flutter
/// 파일(`page_header_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'page_header_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _pageHeader;

/// 장면 이름(`page-header/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'page-header/anatomy': () => _anatomySized(_sample(marked: true)),
  'page-header/wrap': () => _captionedStack([
    ('부모 폭 360', _sized(_sample())),
    ('부모 폭 240', _sized(_sample(), width: page.pageHeaderNarrowWidth)),
    ('부모 폭 150', _sized(_sample(primary: page.pageHeaderDemoLongPrimary), width: page.pageHeaderNarrowestWidth)),
  ]),
  'page-header/related-panel-header': () =>
      PanelHeader(headingLevel: page.pageHeaderDemoHeadingLevel, title: Text('최근 파일')),
  'page-header/related-button': () => Button(onPressed: () {}, child: Text(page.pageHeaderDemoPrimary)),
};

Component _pageHeader(Map<String, String> props, String? label) => _sized(
  _sample(
    title: label,
    eyebrow: previewFlag(props, 'eyebrow'),
    description: previewFlag(props, 'description'),
    actions: page.pageHeaderDemoActions(props),
  ),
  width: previewFlag(props, 'narrow') ? page.pageHeaderNarrowWidth : page.pageHeaderDemoWidth,
);

Component _sample({
  String? title,
  bool eyebrow = true,
  bool description = true,
  page.PageHeaderDemoActions actions = page.PageHeaderDemoActions.two,
  String primary = page.pageHeaderDemoPrimary,
  bool marked = false,
}) {
  Component mark(String name, Component child) => marked ? _part(name, child) : child;
  Component text(String name, String value) => mark(name, Text(value));

  return PageHeader(
    headingLevel: page.pageHeaderDemoHeadingLevel,
    eyebrow: eyebrow ? text('eyebrow', page.pageHeaderDemoEyebrow) : null,
    title: text('title', title ?? page.pageHeaderDemoTitle),
    description: description ? text('description', page.pageHeaderDemoDescription) : null,
    actions: [
      if (actions == page.PageHeaderDemoActions.two)
        Button(variant: CoreButtonVariant.secondary, onPressed: () {}, child: Text(page.pageHeaderDemoSecondary)),
      if (actions != page.PageHeaderDemoActions.none) mark('actions', Button(onPressed: () {}, child: Text(primary))),
    ],
  );
}

/// 구조 블록이 번호를 붙일 표지. 글자 폭만 차지하는 `span` 이다.
Component _part(String name, Component child) => span(attributes: {'data-docs-part': name}, [child]);

/// 장면의 폭을 정한 상자.
Component _sized(Component child, {double width = page.pageHeaderDemoWidth}) => div(
  styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(width)})'}),
  [child],
);

/// 위에 이름을 단 조각을 세로로 쌓는다.
Component _captionedStack(List<(String, Component)> entries) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'align-items': 'center',
      'gap': spaceCss(CoreSpace.space24),
      'width': '100%',
    },
  ),
  [
    for (final (caption, child) in entries)
      div(
        styles: Styles(
          raw: {
            'display': 'flex',
            'flex-direction': 'column',
            'align-items': 'center',
            'gap': spaceCss(CoreSpace.space8),
            'width': '100%',
          },
        ),
        [Text(caption).labelSmall.onSurfaceVariant, child],
      ),
  ],
);

/// 구조 그림의 상자. 구조 그림 영역은 자식 폭에 맞춰 줄어들어 퍼센트 폭이
/// 내용 폭이 되므로, 화면 폭을 기준으로 정한다.
Component _anatomySized(Component child) => div(
  styles: Styles(
    raw: {
      'width':
          'min(${pinnedLengthCss(page.pageHeaderDemoWidth)}, calc(100vw - ${pinnedLengthCss(CoreSpace.space128)}))',
    },
  ),
  [child],
);

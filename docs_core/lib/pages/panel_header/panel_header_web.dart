/// PanelHeader 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="panel-header/...">` 가 읽는다. 같은 이름의 Flutter
/// 파일(`panel_header_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'panel_header_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _panelHeader;

/// 장면 이름(`panel-header/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'panel-header/anatomy': () => _anatomySized(_sample()),
  'panel-header/wrap': () => _captionedStack([
    ('부모 폭 360', _sized(_sample())),
    ('부모 폭 200', _sized(_sample(), width: page.panelHeaderNarrowWidth)),
  ]),
  // Web 의 header 칸은 머리를 글자 폭으로 잡아 행동이 아래로 내려가므로, child 에 함께 넣는다.
  'panel-header/in-card': () => _sized(
    Card(
      variant: CoreCardVariant.outlined,
      cardStyle: const CoreCardStyle(sizing: CoreCardSizing.expand),
      child: div([_sample(), Text('파일 3개')]),
    ),
  ),
  'panel-header/related-page-header': () => PageHeader(title: Text('프로젝트')),
  'panel-header/related-card': () => Card(variant: CoreCardVariant.outlined, body: Text('카드 본문')),
  'panel-header/related-button': () => Button(
    variant: CoreButtonVariant.plain,
    size: CoreComponentSize.sm,
    onPressed: () {},
    child: Text(page.panelHeaderDemoAction),
  ),
};

Component _panelHeader(Map<String, String> props, String? label) => _sized(
  _sample(title: label, action: previewFlag(props, 'action')),
  width: previewFlag(props, 'narrow') ? page.panelHeaderNarrowWidth : page.panelHeaderDemoWidth,
);

Component _sample({String? title, bool action = true}) => PanelHeader(
  headingLevel: page.panelHeaderDemoHeadingLevel,
  title: Text(title ?? page.panelHeaderDemoTitle),
  action: action
      ? Button(
          variant: CoreButtonVariant.plain,
          size: CoreComponentSize.sm,
          onPressed: () {},
          trailing: Icon(LucideIcons.chevronRight, iconStyle: CoreIconStyle(size: CoreIconSize.size14)),
          child: Text(page.panelHeaderDemoAction),
        )
      : null,
);

/// 장면의 폭을 정한 상자.
Component _sized(Component child, {double width = page.panelHeaderDemoWidth}) => div(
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
          'min(${pinnedLengthCss(page.panelHeaderDemoWidth)}, calc(100vw - ${pinnedLengthCss(CoreSpace.space128)}))',
    },
  ),
  [child],
);

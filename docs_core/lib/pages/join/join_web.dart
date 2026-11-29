/// Join 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="join/...">` 가 읽는다. 같은 이름의 Flutter 파일(`join_flutter.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'join_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _join;

/// 장면 이름(`join/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'join/anatomy': () => Join(
    children: [
      for (final (index, text) in page.joinDemoLabels.indexed)
        _button(
          text,
          attributes: {
            'data-docs-part': ['first', 'middle', 'last'][index],
          },
        ),
    ],
  ),
  'join/directions': () => _captionedStack([
    ('가로(기본)', Join(children: [for (final text in page.joinDemoLabels) _button(text)])),
    ('vertical: true', Join(vertical: true, children: [for (final text in page.joinDemoLabels) _button(text)])),
  ]),
  'join/input': () => Join(
    children: [
      div(
        styles: Styles(raw: {'width': pinnedLengthCss(page.joinDemoFieldWidth)}),
        [TextField(placeholder: Text(page.joinDemoPlaceholder))],
      ),
      _button('구독'),
    ],
  ),
  'join/radius': () => _captionedStack([
    ('radius0', Join(children: [for (final text in page.joinDemoLabels) _button(text)]).radius0),
    ('radius10(기본)', Join(children: [for (final text in page.joinDemoLabels) _button(text)])),
    ('radius9999', Join(children: [for (final text in page.joinDemoLabels) _button(text)]).radius9999),
  ]),
  'join/related-button': () => _button('저장'),
  'join/related-text-field': () => TextField(placeholder: Text('검색')),
};

Component _join(Map<String, String> props, String? label) => Join(
  vertical: page.joinDemoVertical(props),
  joinStyle: CoreJoinStyle(borderRadius: CoreBorderRadius.all(page.joinDemoRadius(props))),
  children: [for (final text in page.joinDemoLabels) _button(text)],
);

Button _button(String text, {Map<String, String>? attributes}) =>
    Button(variant: CoreButtonVariant.outline, onPressed: () {}, attributes: attributes, child: Text(text));

/// 위에 이름을 단 조각을 세로로 쌓는다.
Component _captionedStack(List<(String, Component)> entries) => div(
  styles: Styles(
    raw: {'display': 'flex', 'flex-direction': 'column', 'align-items': 'center', 'gap': spaceCss(CoreSpace.space24)},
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
          },
        ),
        [Text(caption).labelSmall.onSurfaceVariant, child],
      ),
  ],
);

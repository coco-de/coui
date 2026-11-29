/// Breakpoint 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="breakpoint/...">` 가 읽는다. 같은 이름의 Flutter 파일(`breakpoint_flutter.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'breakpoint_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _breakpoint;

/// 장면 이름(`breakpoint/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'breakpoint/related-media-query': () => div(
    styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(CoreSpace.space192)})'}),
    [MediaQueryVisibility(minWidth: 120, alternateChild: Text('좁음'), child: Text('120 이상인 자리'))],
  ),
};

Component _breakpoint(Map<String, String> props, String? label) {
  final result = page.breakpointDemoResult(props);

  return _readout([
    ('폭', '${page.breakpointDemoScreen(props).toInt()}'),
    ('breakpoint', result.breakpoint.name),
    ('tier', result.tier.name),
  ]);
}

/// 이름과 값을 한 줄씩 보인다.
Component _readout(List<(String, String)> rows) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'gap': spaceCss(CoreSpace.space8),
      'width': 'min(100%, ${pinnedLengthCss(page.breakpointDemoWidth)})',
    },
  ),
  [
    for (final (name, value) in rows)
      div(
        styles: Styles(raw: {'display': 'flex', 'justify-content': 'space-between'}),
        [Text(name).bodySmall.onSurfaceVariant, Text(value).labelLarge.onSurface],
      ),
  ],
);

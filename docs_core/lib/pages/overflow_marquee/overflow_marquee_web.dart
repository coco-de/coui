/// OverflowMarquee 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="overflow-marquee/...">` 가 읽는다. 같은 이름의 Flutter 파일(`overflow_marquee_flutter.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'overflow_marquee_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _overflowMarquee;

/// 장면 이름(`overflow-marquee/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'overflow-marquee/fit': () => div(
    styles: Styles(
      raw: {'display': 'flex', 'flex-direction': 'column', 'align-items': 'center', 'gap': spaceCss(CoreSpace.space24)},
    ),
    [
      _captioned('폭 안에 들어오면 멈춰 있음', OverflowMarquee(child: Text(page.overflowMarqueeDemoShort))),
      _captioned('폭을 넘으면 왕복', OverflowMarquee(child: Text(page.overflowMarqueeDemoText))),
    ],
  ),
};

Component _overflowMarquee(Map<String, String> props, String? label) {
  final direction = page.overflowMarqueeDemoDirection(props);
  final vertical = direction == CoreAxis.vertical;

  // 방향이 바뀌면 새로 만들어 측정을 처음부터 한다.
  return div(
    key: ValueKey(direction.name),
    styles: Styles(
      raw: {
        'width': 'min(100%, ${pinnedLengthCss(page.overflowMarqueeDemoWidth)})',
        if (vertical) 'height': pinnedLengthCss(page.overflowMarqueeDemoHeight),
      },
    ),
    [
      OverflowMarquee(
        direction: direction,
        pauseOnHover: previewFlag(props, 'pauseOnHover'),
        css: vertical ? Styles(raw: {'height': '100%'}) : null,
        child: vertical
            ? div(
                styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column'}),
                [for (final line in page.overflowMarqueeDemoLines) Text(line).bodyMedium.onSurface],
              )
            : Text(label ?? page.overflowMarqueeDemoText).bodyMedium.onSurface,
      ),
    ],
  );
}

/// 위에 설명을 단, 폭을 정한 조각.
Component _captioned(String caption, Component child) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'gap': spaceCss(CoreSpace.space8),
      'width': 'min(100%, ${pinnedLengthCss(page.overflowMarqueeDemoWidth)})',
    },
  ),
  [Text(caption).labelSmall.onSurfaceVariant, child],
);

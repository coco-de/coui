/// ScrollViewInterceptor 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가 읽는다. 같은 이름의 Flutter
/// 파일(`scrollview_flutter.dart`)과 컴포넌트 · 속성 이름이 같아야 한다.
///
/// Web 의 ScrollViewInterceptor 는 자기 `div` 에서 부모 쪽으로 올라가며 움직일
/// 상자를 찾는다. 그래서 목록 상자를 움직이도록 `ScrollArea` 안에 둔다 —
/// Flutter 쪽은 `ScrollArea` 를 바깥에서 감싼다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'scrollview_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _scrollViewInterceptor;

/// 장면 이름(`scrollview/<장면>`) → 장면. 이 페이지는 플레이그라운드만 그린다.
final Map<String, Component Function()> demos = {};

Component _scrollViewInterceptor(Map<String, String> props, String? label) {
  final enabled = page.demoEnabledOf(props);
  return div(
    styles: Styles(
      raw: {
        'display': 'flex',
        'flex-direction': 'column',
        'gap': spaceCss(CoreSpace.space8),
        'width': pinnedLengthCss(page.demoViewportWidth),
        'max-width': '100%',
      },
    ),
    [
      _frame(
        ScrollArea(
          scrollAreaStyle: const CoreScrollAreaStyle(maxHeight: page.demoViewportHeight),
          child: ScrollViewInterceptor(
            enabled: enabled,
            scrollViewInterceptorStyle: page.demoStyleOf(props),
            child: _list(),
          ),
        ),
      ),
      div(
        styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column'}),
        [
          Text(page.demoEnabledCaption(props)).labelSmall.onSurfaceVariant,
          Text(page.demoTuningCaption(props)).labelSmall.onSurfaceVariant,
        ],
      ),
    ],
  );
}

/// 테두리 친 상자 안에서 가장자리에 붙지 않는 세로 목록.
Component _list() => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'gap': spaceCss(CoreSpace.space8),
      'padding': spaceCss(CoreSpace.space12),
    },
  ),
  [for (var i = 1; i <= page.demoRowCount; i += 1) Text(page.demoRowLabel(i)).bodyMedium],
);

/// 스크롤 영역의 경계를 보이는 테두리.
Component _frame(Component child) {
  final line = const CoreColor.token(CoreColors.outlineVariant).toValue();
  return div(
    styles: Styles(
      raw: {
        'border-radius': radiusCss(CoreRadiusRole.control),
        'background-color': const CoreColor.token(CoreColors.surface).toValue(),
        'box-shadow': '0 0 0 ${strokeWidthCss(CoreStrokeWidth.stroke1)} $line',
      },
    ),
    [child],
  );
}

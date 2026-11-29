/// MediaQuery 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="media-query/...">` 가 읽는다. 같은 이름의 Flutter 파일(`media_query_flutter.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'media_query_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _mediaQuery;

/// 장면 이름(`media-query/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'media-query/range': () => div(
    styles: Styles(
      raw: {'display': 'flex', 'flex-direction': 'column', 'align-items': 'center', 'gap': spaceCss(CoreSpace.space16)},
    ),
    [
      for (final width in page.mediaQueryDemoParents)
        _parent(
          width,
          MediaQueryVisibility(
            minWidth: page.mediaQueryDemoMin,
            maxWidth: page.mediaQueryDemoMax,
            alternateChild: _label(page.mediaQueryDemoOutside),
            child: _label(page.mediaQueryDemoInside),
          ),
        ),
    ],
  ),
  'media-query/related-breakpoint': () => Text('mobile · tablet · desktop').bodyMedium.onSurface,
};

Component _mediaQuery(Map<String, String> props, String? label) => _parent(
  page.mediaQueryDemoParentWidth(props),
  MediaQueryVisibility(
    minWidth: page.mediaQueryDemoMinWidth(props),
    alternateChild: previewFlag(props, 'alternate', fallback: true) ? _label(page.mediaQueryDemoOutside) : null,
    child: _label(label ?? page.mediaQueryDemoInside),
  ),
);

/// 폭을 정한 부모. 폭이 보이도록 테두리를 두르고 위에 폭을 적는다.
Component _parent(double width, Component child) => div(
  styles: Styles(
    raw: {'display': 'flex', 'flex-direction': 'column', 'align-items': 'center', 'gap': spaceCss(CoreSpace.space4)},
  ),
  [
    Text('부모 폭 ${width.toInt()}').labelSmall.onSurfaceVariant,
    Frame(
      width: width,
      minHeight: CoreSpace.space48,
      borderColor: const CoreColor.token(CoreColors.outline),
      borderStyle: CoreFrameBorderStyle.dashed,
      child: child,
    ),
  ],
);

/// 가운데에 놓은 글.
Component _label(String text) => div(
  styles: Styles(raw: {'padding': spaceCss(CoreSpace.space12), 'text-align': 'center'}),
  [Text(text).bodyMedium.onSurface],
);

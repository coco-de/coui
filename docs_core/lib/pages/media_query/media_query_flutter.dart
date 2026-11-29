/// MediaQuery 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="media-query/...">` 가 읽는다. 같은 이름의 Web 파일(`media_query_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'media_query_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _mediaQuery;

/// 장면 이름(`media-query/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'media-query/range': () => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: CoreSpace.space16,
    children: [
      for (final width in page.mediaQueryDemoParents)
        _parent(
          width,
          const MediaQueryVisibility(
            minWidth: page.mediaQueryDemoMin,
            maxWidth: page.mediaQueryDemoMax,
            alternateChild: _Label(page.mediaQueryDemoOutside),
            child: _Label(page.mediaQueryDemoInside),
          ),
        ),
    ],
  ),
  'media-query/related-breakpoint': () => const Text('mobile · tablet · desktop').bodyMedium.onSurface,
};

Widget _mediaQuery(Map<String, String> props, String? label) => _parent(
  page.mediaQueryDemoParentWidth(props),
  MediaQueryVisibility(
    minWidth: page.mediaQueryDemoMinWidth(props),
    alternateChild: previewFlag(props, 'alternate', fallback: true) ? const _Label(page.mediaQueryDemoOutside) : null,
    child: _Label(label ?? page.mediaQueryDemoInside),
  ),
);

/// 폭을 정한 부모. 폭이 보이도록 테두리를 두르고 위에 폭을 적는다.
Widget _parent(double width, Widget child) => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: CoreSpace.space4,
  children: [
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
class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(CoreSpace.space12),
    child: Text(text, textAlign: TextAlign.center).bodyMedium.onSurface,
  );
}

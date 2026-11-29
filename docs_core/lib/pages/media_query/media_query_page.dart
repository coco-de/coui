/// MediaQuery 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `media_query_web.dart` · `media_query_flutter.dart` 가 그린다.
///
/// `parent` 는 부모의 폭만 바꾸는 미리보기 속성이라 코드에는 나오지 않는다.
library;

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/media-query.md`.
const String slug = 'media-query';

/// 범위 안에서 보이는 글.
const String mediaQueryDemoInside = '범위 안';

/// 범위 밖에서 보이는 글.
const String mediaQueryDemoOutside = '범위 밖';

/// 범위 장면의 최소 · 최대 폭(logical px).
const double mediaQueryDemoMin = 160;

/// 범위 장면의 최대 폭(logical px).
const double mediaQueryDemoMax = 240;

/// 범위 장면의 부모 폭(logical px). 범위 아래, 안, 위의 순서다.
const List<double> mediaQueryDemoParents = [120, 200, 280];

/// 속성에서 최소 폭을 읽는다.
double mediaQueryDemoMinWidth(Map<String, String> props) => double.tryParse(props['minWidth'] ?? '') ?? 200;

/// 속성에서 부모 폭을 읽는다.
double mediaQueryDemoParentWidth(Map<String, String> props) => double.tryParse(props['parent'] ?? '') ?? 200;

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'minWidth': '200', 'parent': '200'},
  controls: [
    // 부모 폭은 Flutter 칸이 좁아지는 두 칸 보기에도 그대로 들어가는 값만 둔다.
    DocsPlaygroundChoice(label: 'minWidth', prop: 'minWidth', options: ['120', '200'], segmented: true),
    DocsPlaygroundChoice(label: '부모 폭', prop: 'parent', options: ['160', '200'], segmented: true),
    DocsPlaygroundFlag(label: '대체 콘텐츠 빼기', on: {'alternate': 'false'}),
  ],
  code: _mediaQueryCode,
);

/// 크기 표. MediaQueryVisibility 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _mediaQueryCode(Map<String, String> props, String? label) => [
  'MediaQueryVisibility(',
  '  minWidth: ${mediaQueryDemoMinWidth(props).toInt()},',
  if (previewFlag(props, 'alternate', fallback: true)) "  alternateChild: Text('$mediaQueryDemoOutside'),",
  "  child: Text('${label ?? mediaQueryDemoInside}'),",
  ')',
].join('\n');

/// ResponsiveContainer 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `responsive_container_web.dart` · `responsive_container_flutter.dart`
/// 가 그린다. 이 폴더는 `tool/gen_page_registry.dart` 가 찾아 레지스트리에
/// 싣는다.
///
/// 가장 좁은 최대 폭 프리셋(640)도 문서의 무대보다 넓어, 폭을 비교하는
/// 미리보기는 넓은 부모를 [responsiveContainerFigureWidth] 폭으로 줄여 그린
/// 축척 그림이다. 속성은 셋이다: `maxWidth`(프리셋 이름) ·
/// `padding`(좌우 패딩, logical px) · `parentWidth`(컨테이너를 감싼 부모의 폭 —
/// 컨테이너의 속성이 아니다). 두 플랫폼 빌더와 코드가 같은 뜻으로 읽도록
/// 해석은 이 파일의 `responsiveContainerPreview…` 함수에 둔다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/responsive-container.md`.
const String slug = 'responsive-container';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => DocsPlaygroundSpec(
  initial: const {'maxWidth': 'lg', 'padding': '16', 'parentWidth': '1600'},
  controls: [
    DocsPlaygroundChoice(
      label: 'maxWidth',
      prop: 'maxWidth',
      options: [for (final preset in CoreResponsiveContainerMaxWidth.values) preset.name],
    ),
    DocsPlaygroundChoice(
      label: 'padding (좌우)',
      prop: 'padding',
      options: [for (final padding in responsiveContainerPreviewPaddings) '${padding.round()}'],
      segmented: true,
    ),
    DocsPlaygroundChoice(
      label: '부모 폭',
      prop: 'parentWidth',
      options: [for (final width in responsiveContainerParentWidths) '$width'],
      segmented: true,
    ),
  ],
  code: _responsiveContainerCode,
);

/// 크기 표. 크기 축이 없는 컴포넌트는 `null`.
///
/// 컨테이너에는 크기 단계(`CoreComponentSize`)가 없다 — 폭은 최대 폭
/// 프리셋과 부모가 정한다.
DocsSizeSpec Function()? get sizeSpec => null;

/// 플레이그라운드가 고르는 좌우 패딩(logical px).
const List<double> responsiveContainerPreviewPaddings = [
  CoreSpace.space0,
  CoreSpace.space16,
  CoreSpace.space64,
  CoreSpace.space128,
];

/// 플레이그라운드가 고르는 부모 폭(logical px).
const List<int> responsiveContainerParentWidths = [480, 960, 1600];

/// 축척 그림의 틀 폭(logical px) — 부모를 이 폭으로 줄여 그린다. 패딩 장면은
/// 줄이지 않고 이 폭의 부모를 실제 크기로 그린다.
const double responsiveContainerFigureWidth = 288;

/// 플레이그라운드의 child 상자가 그림에서 보이는 높이(logical px).
const double responsiveContainerPreviewBlockHeight = CoreSpace.space48;

/// 장면의 child 상자가 그림에서 보이는 높이(logical px).
const double responsiveContainerSceneBlockHeight = CoreSpace.space24;

/// 장면의 넓은 부모 폭(logical px). 가장 넓은 프리셋(1536)보다 넓다.
const int responsiveContainerSceneWideParent = 1600;

/// `parent` · `centered` 장면의 최대 폭 프리셋.
const CoreResponsiveContainerMaxWidth responsiveContainerSceneMaxWidth = CoreResponsiveContainerMaxWidth.md;

/// `responsive-container/parent` 장면의 두 부모 — 폭과 설명.
const List<(int, String)> responsiveContainerSceneParents = [
  (480, '부모 480 — 상한 768보다 좁아 부모 폭을 다 씁니다'),
  (responsiveContainerSceneWideParent, '부모 1600 — 768에서 멈추고 가운데에 놓입니다'),
];

/// `responsive-container/centered` 장면의 첫 그림 설명.
const String responsiveContainerSceneCenteredCaption = 'centered 생략(true) — 가운데';

/// `responsive-container/centered` 장면의 둘째 그림 설명.
const String responsiveContainerSceneStartCaption = 'centered: false — 왼쪽';

/// `responsive-container/padding` 장면의 그림 — 설명과 `padding` 값.
const List<(String, CoreEdgeInsets?)> responsiveContainerScenePaddings = [
  ('padding 생략 — 좌우 16', null),
  ('CoreEdgeInsets.zero — 패딩 없음', CoreEdgeInsets.zero),
  ('symmetric(horizontal: 48)', CoreEdgeInsets.symmetric(horizontal: CoreSpace.space48)),
  ('symmetric(vertical: 16) — 좌우는 0', CoreEdgeInsets.symmetric(vertical: CoreSpace.space16)),
];

/// 관련 컴포넌트 카드의 칸 이름. `ResponsiveRowColumn` 카드는 앞의 셋만 쓴다.
const List<String> responsiveContainerRelatedLabels = ['A', 'B', 'C', 'D', 'E', 'F'];

/// 관련 컴포넌트 카드 그림의 폭(logical px).
const double responsiveContainerRelatedWidth = 200;

/// 속성의 `maxWidth` → 프리셋. 없거나 모르는 값은 기본 프리셋.
CoreResponsiveContainerMaxWidth responsiveContainerPreviewMaxWidth(Map<String, String> props) =>
    CoreResponsiveContainerMaxWidth.values.asNameMap()[props['maxWidth']] ??
    CoreResponsiveContainerStyle.defaultMaxWidth;

/// 속성의 `padding` → 좌우 패딩. 없거나 모르는 값은 기본 패딩.
double responsiveContainerPreviewPadding(Map<String, String> props) {
  final px = double.tryParse(props['padding'] ?? '');
  return px != null && responsiveContainerPreviewPaddings.contains(px)
      ? px
      : CoreResponsiveContainerStyle.defaultHorizontalPadding.left;
}

/// 속성의 `parentWidth` → 부모 폭. 없거나 모르는 값은 가장 넓은 쪽.
int responsiveContainerPreviewParentWidth(Map<String, String> props) {
  final width = int.tryParse(props['parentWidth'] ?? '');
  return width != null && responsiveContainerParentWidths.contains(width)
      ? width
      : responsiveContainerParentWidths.last;
}

/// 프리셋 → 그림에 적는 이름. `lg(1024)` · `full(제한 없음)`.
String responsiveContainerPresetLabel(CoreResponsiveContainerMaxWidth preset) {
  final width = preset.maxWidth;
  return '${preset.name}(${width == null ? '제한 없음' : width.round()})';
}

/// 플레이그라운드 그림 위의 설명 — 고른 값 셋.
String responsiveContainerPreviewCaption(Map<String, String> props) =>
    '부모 ${responsiveContainerPreviewParentWidth(props)} · '
    'maxWidth ${responsiveContainerPresetLabel(responsiveContainerPreviewMaxWidth(props))} · '
    '좌우 패딩 ${responsiveContainerPreviewPadding(props).round()}';

/// 두 플랫폼이 함께 쓰는 코드. 기본값과 같은 `padding` 은 적지 않는다. 부모
/// 폭은 컨테이너의 속성이 아니라 코드에 나오지 않는다.
String _responsiveContainerCode(Map<String, String> props, String? label) {
  final preset = responsiveContainerPreviewMaxWidth(props);
  final padding = responsiveContainerPreviewPadding(props);
  return [
    'ResponsiveContainer(',
    '  maxWidth: CoreResponsiveContainerMaxWidth.${preset.name},',
    if (padding != CoreResponsiveContainerStyle.defaultHorizontalPadding.left)
      '  padding: ${_paddingExpression(padding)},',
    '  child: pageBody,',
    ')',
  ].join('\n');
}

/// 좌우 패딩 → 코드에 적는 Dart 식.
String _paddingExpression(double px) =>
    px == 0 ? 'CoreEdgeInsets.zero' : 'const CoreEdgeInsets.symmetric(horizontal: CoreSpace.space${px.round()})';

/// ResponsiveRowColumn 페이지 — 플레이그라운드와 두 플랫폼 장면이 함께 읽는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `responsive_row_column_web.dart` · `responsive_row_column_flutter.dart` 가
/// 그린다. 이 폴더는 `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// 방향은 속성이 아니라 화면 너비에서 나온다. 본문의 장면은 보는 창의 너비를
/// 따라 방향이 달라지지 않게 그린다.
///
/// - 가로 그림은 두 플랫폼 모두 `switchAt: mobile`(모든 너비에서 가로)이다.
/// - 세로 그림은 `switchAt` 을 비운다. Flutter 장면은 그 자리의 화면 너비를
///   [kResponsiveRowColumnNarrowWidth] 로 두고, 서버에서 그리는 Web 장면은 너비를
///   0 으로 읽어 세로가 된다.
///
/// 플레이그라운드는 실제 너비를 읽는다 — Web 칸은 브라우저 창, Flutter 칸은
/// 끼운 화면의 너비라 같은 `switchAt` 에서도 두 칸의 방향이 다를 수 있다. 그래서
/// 미리보기 아래에 고른 `switchAt` 의 전환 기준을 적는다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/responsive-row-column.md`.
const String slug = 'responsive-row-column';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'switchAt': 'tablet', 'spacing': '12', 'crossAxisAlignment': 'center'},
  controls: [
    DocsPlaygroundChoice(
      label: 'switchAt',
      prop: 'switchAt',
      options: ['mobile', 'tablet', 'desktop'],
      segmented: true,
    ),
    DocsPlaygroundChoice(label: 'spacing', prop: 'spacing', options: ['4', '8', '12', '16', '24'], segmented: true),
    DocsPlaygroundChoice(
      label: 'crossAxisAlignment',
      prop: 'crossAxisAlignment',
      options: ['start', 'center', 'end'],
      segmented: true,
    ),
  ],
  code: _responsiveRowColumnCode,
);

/// 크기 표. 크기 축이 없는 컴포넌트는 `null`.
DocsSizeSpec Function()? get sizeSpec => null;

/// 속성의 `switchAt`. 없거나 모르는 값은 컴포넌트의 기본값.
CoreBreakpointTier responsiveRowColumnPreviewSwitchAt(Map<String, String> props) =>
    CoreBreakpointTier.values.asNameMap()[props['switchAt']] ?? CoreResponsiveRowColumnContract.defaultSwitchAt;

/// 속성의 `spacing`(logical px). `CoreSpace` 의 단계가 아니면 컴포넌트의 기본값.
double responsiveRowColumnPreviewSpacing(Map<String, String> props) {
  final px = double.tryParse(props['spacing'] ?? '');
  return px != null && CoreSpace.steps.contains(px) ? px : CoreResponsiveRowColumnStyle.defaultSpacing;
}

/// 속성의 `crossAxisAlignment` — `start` · `center` · `end`. 그 밖의 값은 컴포넌트의 기본값.
CoreCrossAxisAlignment responsiveRowColumnPreviewCrossAxisAlignment(Map<String, String> props) =>
    switch (props['crossAxisAlignment']) {
      'start' => CoreCrossAxisAlignment.start,
      'end' => CoreCrossAxisAlignment.end,
      _ => CoreResponsiveRowColumnStyle.defaultCrossAxisAlignment,
    };

/// 플레이그라운드의 `responsiveRowColumnStyle`.
CoreResponsiveRowColumnStyle responsiveRowColumnPreviewStyle(Map<String, String> props) => CoreResponsiveRowColumnStyle(
  spacing: responsiveRowColumnPreviewSpacing(props),
  crossAxisAlignment: responsiveRowColumnPreviewCrossAxisAlignment(props),
);

/// 플레이그라운드 미리보기 아래의 전환 기준 — 두 플랫폼이 같은 글자를 그린다.
String responsiveRowColumnPreviewCaption(CoreBreakpointTier switchAt) {
  if (switchAt == CoreBreakpointTier.mobile) return '모든 너비에서 가로';
  return '너비 ${_minWidthOf(switchAt)} 이상이면 가로, 미만이면 세로';
}

/// 관련 컴포넌트의 `Breakpoint` 그림 글자 — 구간 이름과 시작 너비.
List<String> responsiveRowColumnTierLabels() => [
  for (final tier in CoreBreakpointTier.values) '${tier.name} · ${_minWidthOf(tier)}+',
];

/// 플레이그라운드와 장면이 늘어놓는 카드 — (값, 이름, 덧붙이는 줄).
/// 첫 카드만 한 줄이 더 있어 가로에서도 `crossAxisAlignment` 가 보인다.
const List<(String, String, String?)> kResponsiveRowColumnStats = [
  ('1,204', '조회수', '+38'),
  ('86', '좋아요', null),
  ('12', '댓글', null),
];

/// 세로 그림에서 Flutter 장면이 읽는 화면 너비(logical px) — `mobile` 구간.
const double kResponsiveRowColumnNarrowWidth = 375;

/// 플레이그라운드에서 ResponsiveRowColumn 을 담는 부모의 최대 폭(logical px).
const double kResponsiveRowColumnPlaygroundWidth = 320;

/// 장면의 점선 칸 폭(logical px) — 가로 그림.
const double kResponsiveRowColumnRowFrameWidth = 280;

/// 장면의 점선 칸 폭(logical px) — 세로 그림.
const double kResponsiveRowColumnColumnFrameWidth = 160;

/// 장면의 점선 칸 폭(logical px) — 주축 정렬 그림. 남는 폭이 있어야 차이가 보인다.
const double kResponsiveRowColumnMainAxisFrameWidth = 320;

/// 장면에서 ResponsiveRowColumn 이 받은 자리를 보이는 점선 칸.
const CoreOutlinedContainerStyle kResponsiveRowColumnFrameStyle = CoreOutlinedContainerStyle(
  borderStyle: CoreOutlinedContainerBorderStyle.dashed,
  padding: CoreEdgeInsets.all(CoreSpace.space8),
);

/// `directions` 장면의 두 설명.
const String kResponsiveRowColumnRowCaption = '구간이 switchAt 이상 — 가로';
const String kResponsiveRowColumnColumnCaption = '그보다 좁음 — 세로';

/// `cross-axis` 장면의 두 설명과 두 그림이 함께 쓰는 스타일.
const String kResponsiveRowColumnCrossRowCaption = '가로 — end는 아래쪽';
const String kResponsiveRowColumnCrossColumnCaption = '세로 — end는 오른쪽';
const CoreResponsiveRowColumnStyle kResponsiveRowColumnCrossEndStyle = CoreResponsiveRowColumnStyle(
  crossAxisAlignment: CoreCrossAxisAlignment.end,
);

/// `main-axis` 장면에 늘어놓는 값.
const List<CoreMainAxisAlignment> kResponsiveRowColumnMainAxisExamples = [
  CoreMainAxisAlignment.start,
  CoreMainAxisAlignment.center,
  CoreMainAxisAlignment.spaceBetween,
];

/// 관련 컴포넌트 카드 그림의 폭과 칸 높이(logical px).
const double kResponsiveRowColumnRelatedWidth = 160;
const double kResponsiveRowColumnRelatedTileHeight = 40;

/// 관련 컴포넌트의 `ResponsiveGrid` 그림 칸 글자.
const List<String> kResponsiveRowColumnGridCells = ['A', 'B', 'C', 'D'];

/// 관련 컴포넌트의 `ResponsiveContainer` 그림 — 칸 글자와, 좌우 여백이 보이는 점선 칸.
const String kResponsiveRowColumnContainerLabel = '본문';
const CoreOutlinedContainerStyle kResponsiveRowColumnContainerFrameStyle = CoreOutlinedContainerStyle(
  borderStyle: CoreOutlinedContainerBorderStyle.dashed,
  padding: CoreEdgeInsets.symmetric(vertical: CoreSpace.space8),
);

/// [tier] 가 시작하는 화면 너비.
int _minWidthOf(CoreBreakpointTier tier) => CoreBreakpointContract.defaultBoundaries[tier]!.minWidth.toInt();

String _responsiveRowColumnCode(Map<String, String> props, String? label) {
  final switchAt = responsiveRowColumnPreviewSwitchAt(props);
  final spacing = responsiveRowColumnPreviewSpacing(props).toInt();
  final crossAxisAlignment = responsiveRowColumnPreviewCrossAxisAlignment(props);
  return [
    'ResponsiveRowColumn(',
    '  switchAt: CoreBreakpointTier.${switchAt.name},',
    '  responsiveRowColumnStyle: const CoreResponsiveRowColumnStyle(',
    '    spacing: CoreSpace.space$spacing,',
    '    crossAxisAlignment: CoreCrossAxisAlignment.${crossAxisAlignment.name},',
    '  ),',
    '  children: [viewsCard, likesCard, commentsCard],',
    ')',
  ].join('\n');
}

/// ResponsiveGrid 페이지 — 플레이그라운드와 장면이 함께 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `responsive_grid_web.dart` · `responsive_grid_flutter.dart` 가
/// 그린다. 이 폴더는 `tool/gen_page_registry.dart` 가 찾아 레지스트리에
/// 싣는다.
///
/// 속성은 생성자의 이름을 그대로 쓴다 — `columns` · `cellSpacing` ·
/// `responsive`(ResponsiveGrid)와 `colSpan`(첫 칸을 감싸는 GridItem). 없거나
/// 모르는 값은 컴포넌트의 기본값(`null`)이다. 두 플랫폼 빌더와 코드가 같은
/// 뜻으로 읽도록 해석은 이 파일 한 곳에 둔다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/responsive-grid.md`.
const String slug = 'responsive-grid';

/// 플레이그라운드와 반응형 · span 장면의 부모 폭(logical px). 첫 breakpoint
/// 경계(`sm`, 640)보다 좁아, 기본 매핑의 반응형 그리드는 1열이 된다.
const double kResponsiveGridPreviewWidth = 320;

/// 구조 장면의 부모 폭(logical px) — 양옆에 구조 번호가 놓일 자리를 남긴다.
const double kResponsiveGridAnatomyWidth = CoreSpace.space256;

/// 관련 컴포넌트 카드 안의 부모 폭(logical px).
const double kResponsiveGridCardWidth = 208;

/// 높이를 정해 그리는 장면의 한 칸 높이(logical px).
const double kResponsiveGridCellHeight = CoreSpace.space40;

/// 구조 · 반응형 · span 장면의 `columns`.
const int kResponsiveGridSceneColumns = 3;

/// 구조 장면의 `cellSpacing`.
const double kResponsiveGridAnatomySpacing = CoreSpace.space12;

/// 반응형 · span 장면의 `cellSpacing`.
const double kResponsiveGridSceneSpacing = CoreSpace.space8;

/// 플레이그라운드의 칸 수.
const int kResponsiveGridPreviewCells = 6;

/// 구조 장면 — `GridItem` 으로 감싼 칸의 글자.
const String kResponsiveGridAnatomySpanLabel = 'colSpan: 2';

/// 구조 장면 — 감싸지 않은 칸들.
const List<String> kResponsiveGridAnatomyCells = ['A', 'B', 'C', 'D'];

/// `responsive-grid/responsive` 장면의 세 그리드 — 설명, `responsive`,
/// `breakpoints`. `columns` 는 셋 다 [kResponsiveGridSceneColumns] 이다.
const List<(String, bool?, Map<CoreBreakpoint, int>?)> kResponsiveGridModes = [
  ('기본값 — 폭이 640보다 좁아 1열', null, null),
  ('breakpoints: {xs: 2} — 2열', null, {CoreBreakpoint.xs: 2}),
  ('responsive: false — columns 그대로 3열', false, null),
];

/// `responsive-grid/responsive` 장면의 칸.
const List<String> kResponsiveGridModeCells = ['1', '2', '3'];

/// `responsive-grid/span` 장면의 칸 — 글자, `colSpan`, `rowSpan`. 번호는
/// `children` 의 순서다. 빈칸이 생기지 않는 배치라 두 플랫폼의 자리가 같다.
const List<(String, int?, int?)> kResponsiveGridSpanCells = [
  ('1 · colSpan 2', 2, null),
  ('2', null, null),
  ('3 · rowSpan 2', null, 2),
  ('4', null, null),
  ('5', null, null),
  ('6', null, null),
  ('7', null, null),
];

/// `responsive-grid/related-responsive-container` 장면의 글자.
const String kResponsiveGridContainerLabel = '본문';

/// `responsive-grid/related-responsive-row-column` 장면의 항목.
const List<String> kResponsiveGridRowColumnItems = ['항목 1', '항목 2'];

/// 속성의 `columns` — 1부터 12까지의 정수. 그 밖의 값은 `null`.
int? responsiveGridPreviewColumns(Map<String, String> props) {
  final columns = int.tryParse(props['columns'] ?? '');
  return columns != null && columns >= 1 && columns <= CoreResponsiveGridStyle.defaultColumns ? columns : null;
}

/// 속성의 `cellSpacing` — `CoreSpace` 의 단계. 그 밖의 값은 `null`.
double? responsiveGridPreviewCellSpacing(Map<String, String> props) {
  final spacing = double.tryParse(props['cellSpacing'] ?? '');
  return spacing != null && CoreSpace.steps.contains(spacing) ? spacing : null;
}

/// 속성의 `responsive` — `true` · `false`. 그 밖의 값은 `null`.
bool? responsiveGridPreviewResponsive(Map<String, String> props) => switch (props['responsive']) {
  'true' => true,
  'false' => false,
  _ => null,
};

/// 속성의 `colSpan` — `2` 면 첫 칸을 `GridItem` 으로 감싼다. 그 밖은 `null`.
int? responsiveGridPreviewColSpan(Map<String, String> props) => props['colSpan'] == '2' ? 2 : null;

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'columns': '3', 'cellSpacing': '8', 'responsive': 'false'},
  controls: [
    DocsPlaygroundChoice(label: 'columns', prop: 'columns', options: ['2', '3', '4'], segmented: true),
    DocsPlaygroundChoice(label: 'cellSpacing', prop: 'cellSpacing', options: ['4', '8', '16'], segmented: true),
    DocsPlaygroundFlag(label: '열 수 고정', on: {'responsive': 'false'}),
    DocsPlaygroundFlag(label: '첫 칸 colSpan 2', on: {'colSpan': '2'}),
  ],
  code: _responsiveGridCode,
  webCode: _responsiveGridWebCode,
);

/// 크기 표. 크기 축이 없는 컴포넌트는 `null`.
///
/// ResponsiveGrid 에는 크기 행(`defaultsBySize`)이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _responsiveGridCode(Map<String, String> props, String? label) => '$_flutterCell\n\n${_gridCode(props)}';

String _responsiveGridWebCode(Map<String, String> props, String? label) => '$_webCell\n\n${_gridCode(props)}';

/// Flutter 의 칸 — 그리드는 폭의 상한만 주므로 `SizedBox` 로 폭을 채운다.
const String _flutterCell = '''
Widget cell(String label) => SizedBox(
  width: double.infinity,
  child: Card(variant: CoreCardVariant.outlined, child: Text(label)).contentPadding(.all(CoreSpace.space8)),
);''';

/// Web 의 칸 — 기본 Card 는 내용 폭이라 `expand` 로 폭을 채운다.
const String _webCell = '''
Component cell(String label) => Card(
  variant: CoreCardVariant.outlined,
  cardStyle: const CoreCardStyle(sizing: CoreCardSizing.expand),
  child: Text(label),
).contentPadding(.all(CoreSpace.space8));''';

/// 두 플랫폼이 같이 쓰는 그리드 줄 — 칸을 만드는 `cell` 만 다르다.
String _gridCode(Map<String, String> props) {
  final columns = responsiveGridPreviewColumns(props);
  final cellSpacing = responsiveGridPreviewCellSpacing(props);
  final responsive = responsiveGridPreviewResponsive(props);
  final colSpan = responsiveGridPreviewColSpan(props);
  final first = colSpan == null ? 1 : 2;
  final lines = [
    if (columns != null) 'columns: $columns,',
    if (cellSpacing != null) 'cellSpacing: CoreSpace.space${cellSpacing.toInt()},',
    if (responsive != null) 'responsive: $responsive,',
    'children: [',
    if (colSpan != null) "  GridItem(colSpan: $colSpan, child: cell('1')),",
    "  for (var i = $first; i <= $kResponsiveGridPreviewCells; i++) cell('\$i'),",
    '],',
  ];
  return 'ResponsiveGrid(\n${lines.map((line) => '  $line').join('\n')}\n)';
}

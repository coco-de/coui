/// Table 페이지 — 플레이그라운드와 장면이 함께 읽는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `table_web.dart` · `table_flutter.dart` 가 그린다. 이 폴더는
/// `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// 플레이그라운드의 속성은 다섯이다: `columnWidth`(`flex` · `intrinsic` ·
/// `fixed` · `resizable`) · `footer` · `selected` ·
/// `rowAlternateBackgroundColor` · `outerBorderWidth`. 두 플랫폼 빌더와 코드가
/// 같은 뜻으로 읽도록 해석은 이 파일 한 곳에 둔다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/table.md`.
const String slug = 'table';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'columnWidth': 'flex'},
  controls: [
    DocsPlaygroundChoice(label: '열 크기', prop: 'columnWidth', options: ['flex', 'intrinsic', 'fixed', 'resizable']),
    DocsPlaygroundFlag(label: '푸터 행', on: {'footer': 'true'}),
    DocsPlaygroundFlag(label: '선택 행', on: {'selected': 'true'}),
    DocsPlaygroundFlag(label: '줄무늬', on: {'rowAlternateBackgroundColor': 'surfaceContainer'}),
    DocsPlaygroundFlag(label: '바깥 테두리', on: {'outerBorderWidth': '1'}),
  ],
  code: _tableCode,
);

/// 크기 표. 크기 축이 없는 컴포넌트는 `null` — `CoreTableStyle` 에는
/// `defaultsBySize` 가 없다.
DocsSizeSpec Function()? get sizeSpec => null;

// ── 장면이 함께 쓰는 글자 ────────────────────────────────

/// 팀원 한 사람 — 이름 · 담당 업무 · 활성 여부.
typedef TableMember = (String name, String task, bool active);

/// 표의 기본 머리글.
const List<String> kTableHeader = ['이름', '담당 업무', '상태'];

/// 표의 본문 행.
const List<TableMember> kTableMembers = [
  ('김코드', '디자인', true),
  ('이코드', '문서 작성', false),
  ('박코드', '모바일 앱', true),
];

/// 푸터 첫 칸의 글자.
const String kTableFooterLabel = '합계';

/// 푸터 둘째 칸의 글자 — [count] 는 본문 행 수.
String tableFooterValue(int count) => '$count명';

/// 활성 여부의 글자.
String tableStatusLabel(bool active) => active ? '활성' : '비활성';

/// 활성 여부의 Badge 색.
CoreBadgeTone tableStatusTone(bool active) => active ? CoreBadgeTone.primary : CoreBadgeTone.neutral;

// ── 장면의 크기 ─────────────────────────────────────

/// 장면의 폭(logical px). 부모가 더 좁으면 부모를 따른다.
const double kTableSceneWidth = 360;

// ── 플레이그라운드 속성 ───────────────────────────────

/// 속성 `columnWidth` 의 값.
enum TablePreviewColumns {
  /// 세 열이 폭을 나눠 갖는다.
  flex,

  /// 첫 열과 마지막 열은 내용 크기, 가운데 열은 flex.
  intrinsic,

  /// 모든 열이 같은 고정 크기.
  fixed,

  /// `ResizableTable` — 컨트롤러가 크기를 정한다.
  resizable,
}

/// 속성의 `columnWidth` — 없거나 모르는 값은 `flex`.
TablePreviewColumns tablePreviewColumns(Map<String, String> props) =>
    previewEnum(TablePreviewColumns.values, props['columnWidth'], TablePreviewColumns.flex);

/// 푸터 행을 두는가.
bool tablePreviewFooter(Map<String, String> props) => previewFlag(props, 'footer');

/// 본문 행 하나를 선택 상태로 두는가.
bool tablePreviewSelected(Map<String, String> props) => previewFlag(props, 'selected');

/// 선택 상태로 두는 본문 행의 순번(0부터).
const int kTablePreviewSelectedMember = 1;

bool _tablePreviewZebra(Map<String, String> props) => props['rowAlternateBackgroundColor'] == 'surfaceContainer';

bool _tablePreviewOuterBorder(Map<String, String> props) => props['outerBorderWidth'] == '1';

/// 속성 → `tableStyle`.
CoreTableStyle tablePreviewStyle(Map<String, String> props) => CoreTableStyle(
  outerBorderWidth: _tablePreviewOuterBorder(props) ? CoreStrokeWidth.stroke1 : null,
  rowAlternateBackgroundColor: _tablePreviewZebra(props) ? const CoreColor.token(CoreColors.surfaceContainer) : null,
);

/// `fixed` · `resizable` 의 열 폭(logical px). 세 열이 좁은 미리보기에 들어간다.
const double kTablePreviewColumnWidth = CoreSpace.space88;

/// `resizable` 의 처음 행 높이(logical px).
const double kTablePreviewRowHeight = CoreSpace.space56;

/// `resizable` 의 열 제약. `min` 을 늘 적는다.
const CoreConstrainedTableSize kTableColumnConstraint = CoreConstrainedTableSize(min: CoreSpace.space64);

/// `resizable` 의 행 제약. 위 끝은 다섯 행을 모두 늘려도 무대에 들어가는 값이다.
const CoreConstrainedTableSize kTableRowConstraint = CoreConstrainedTableSize(
  min: CoreSpace.space48,
  max: CoreSpace.space72,
);

/// 양끝 열만 내용 크기로 두는 열 지정.
const Map<int, CoreTableSize> kTableEdgeContentWidths = {0: CoreIntrinsicTableSize(), 2: CoreIntrinsicTableSize()};

/// 속성의 `columnWidth` → `defaultColumnWidth`.
CoreTableSize tablePreviewDefaultWidth(TablePreviewColumns columns) => columns == TablePreviewColumns.fixed
    ? const CoreFixedTableSize(kTablePreviewColumnWidth)
    : const CoreFlexTableSize();

/// 속성의 `columnWidth` → `columnWidths`.
Map<int, CoreTableSize>? tablePreviewColumnWidths(TablePreviewColumns columns) =>
    columns == TablePreviewColumns.intrinsic ? kTableEdgeContentWidths : null;

/// 고정 크기 세 열의 폭에 양옆 바깥 테두리를 더한 값(logical px).
const double kTablePreviewFixedFrameWidth = kTablePreviewColumnWidth * 3 + CoreStrokeWidth.stroke2;

/// 플레이그라운드에서 표를 담는 폭. 고정 크기 표는 두 플랫폼의 표 상자가
/// 같아지도록 열 폭의 합에 맞춘다.
double tablePreviewFrameWidth(TablePreviewColumns columns) => switch (columns) {
  TablePreviewColumns.fixed || TablePreviewColumns.resizable => kTablePreviewFixedFrameWidth,
  TablePreviewColumns.flex || TablePreviewColumns.intrinsic => kTableSceneWidth,
};

// ── `table/column-sizes` 장면 ─────────────────────────

/// 열 크기를 견주는 본문 행.
const List<String> kTableSizeRow = ['김코드', '디자인 시스템', '활성'];

/// 열 크기 세 가지 — 설명 · `defaultColumnWidth` · `columnWidths`.
const List<(String, CoreTableSize, Map<int, CoreTableSize>?)> kTableSizeCases = [
  ('flex 1 : 2 : 1', CoreFlexTableSize(), {1: CoreFlexTableSize(flex: 2)}),
  ('모든 열 80 고정', CoreFixedTableSize(CoreSpace.space80), null),
  ('양끝은 내용 크기, 가운데는 flex', CoreFlexTableSize(), kTableEdgeContentWidths),
];

// ── `table/span` 장면 ───────────────────────────────

/// 병합 장면의 머리글. 행을 병합하는 열을 맨 오른쪽에 둔다.
const List<String> kTableSpanHeader = ['이름', '담당 업무', '팀'];

/// 두 행에 걸친 칸의 글자.
const String kTableSpanTeam = '플랫폼';

// ── `table/states` 장면 ─────────────────────────────

/// 기본 · 선택 · 비활성 행의 셋째 칸 글자. 상태를 색과 글자로 함께 알린다.
const List<String> kTableStateLabels = ['기본', '선택됨', '비활성'];

// ── `table/scrollable` 장면 ──────────────────────────

/// 스크롤 장면의 열 수.
const int kTableScrollColumns = 6;

/// 스크롤 장면의 본문 행 수.
const int kTableScrollRows = 12;

/// 스크롤 장면의 높이(logical px). 세로 스크롤 뷰 안에서도 높이가 정해진다.
const double kTableScrollHeight = CoreSpace.space240;

/// 스크롤 장면의 열 폭(logical px).
const double kTableScrollColumnWidth = CoreSpace.space96;

/// 스크롤 장면의 행 높이(logical px).
const double kTableScrollRowHeight = CoreSpace.space48;

/// 첫 행과 첫 열을 고정한다.
const CoreFrozenTableData kTableScrollFrozen = CoreFrozenTableData(
  frozenRows: [CoreTableRef(0)],
  frozenColumns: [CoreTableRef(0)],
);

/// 스크롤 장면의 `tableStyle`. 고정 칸과 hover 의 바탕은 불투명한 색으로 둔다.
CoreTableStyle tableScrollStyle(double viewportWidth, double viewportHeight) => CoreTableStyle(
  viewportWidth: viewportWidth,
  viewportHeight: viewportHeight,
  frozenCellBackgroundColor: const CoreColor.token(CoreColors.surface),
  rowHoverColor: const CoreColor.token(CoreColors.surfaceContainer),
);

/// 스크롤 장면의 머리글 칸 글자 — [column] 은 0부터.
String tableScrollHeaderLabel(int column) => '${column + 1}열';

/// 스크롤 장면의 본문 칸 글자 — [row] 는 1부터, [column] 은 0부터.
String tableScrollCellLabel(int row, int column) => '$row행 · ${column + 1}열';

// ── `table/style` 장면 ──────────────────────────────

const CoreEdgeInsets _tableStylePadding = CoreEdgeInsets.symmetric(
  vertical: CoreSpace.space8,
  horizontal: CoreSpace.space12,
);

/// 바깥 테두리 · 머리글 바탕 · 안쪽 여백을 바꾼 `tableStyle`.
const CoreTableStyle kTableSceneStyle = CoreTableStyle(
  outerBorderWidth: CoreStrokeWidth.stroke1,
  borderRadius: CoreBorderRadius.all(CoreRadius.radius12),
  headerBackgroundColor: CoreColor.token(CoreColors.surfaceContainer),
  headerPadding: _tableStylePadding,
  cellPadding: _tableStylePadding,
);

// ── 코드 ─────────────────────────────────────────

const String _controllerCode = '''
// State 에서 한 번 만들고 dispose 합니다.
final controller = ResizableTableController(
  defaultColumnWidth: CoreSpace.space88,
  defaultRowHeight: CoreSpace.space56,
  defaultWidthConstraint: const CoreConstrainedTableSize(min: CoreSpace.space64),
  defaultHeightConstraint: const CoreConstrainedTableSize(
    min: CoreSpace.space48,
    max: CoreSpace.space72,
  ),
);
''';

String _tableCode(Map<String, String> props, String? label) {
  final columns = tablePreviewColumns(props);
  final resizable = columns == TablePreviewColumns.resizable;
  final styleLines = [
    if (_tablePreviewOuterBorder(props)) '    outerBorderWidth: CoreStrokeWidth.stroke1,',
    if (_tablePreviewZebra(props)) '    rowAlternateBackgroundColor: CoreColor.token(CoreColors.surfaceContainer),',
  ];
  return [
    if (resizable) _controllerCode,
    if (resizable) 'ResizableTable(\n  controller: controller,' else 'Table(',
    if (columns == TablePreviewColumns.fixed) '  defaultColumnWidth: const CoreFixedTableSize(CoreSpace.space88),',
    if (columns == TablePreviewColumns.intrinsic)
      '  columnWidths: const {0: CoreIntrinsicTableSize(), 2: CoreIntrinsicTableSize()},',
    if (styleLines.isNotEmpty) ...['  tableStyle: const CoreTableStyle(', ...styleLines, '  ),'],
    '  rows: [',
    _headerCode(),
    for (final (index, member) in kTableMembers.indexed)
      _memberCode(member, selected: tablePreviewSelected(props) && index == kTablePreviewSelectedMember),
    if (tablePreviewFooter(props)) _footerCode(),
    '  ],',
    ')',
  ].join('\n');
}

String _headerCode() => [
  '    CoreTableRowData.header(',
  '      cells: [',
  for (final title in kTableHeader) "        CoreTableCellData(child: Text('$title')),",
  '      ],',
  '    ),',
].join('\n');

String _memberCode(TableMember member, {required bool selected}) {
  final (name, task, active) = member;
  final tone = tableStatusTone(active).name;
  final status = tableStatusLabel(active);
  return [
    '    CoreTableRowData(',
    if (selected) '      selected: true,',
    '      cells: [',
    "        CoreTableCellData(child: Text('$name')),",
    "        CoreTableCellData(child: Text('$task')),",
    '        CoreTableCellData(',
    "          child: Badge(tone: CoreBadgeTone.$tone, child: Text('$status')),",
    '        ),',
    '      ],',
    '    ),',
  ].join('\n');
}

String _footerCode() {
  final total = tableFooterValue(kTableMembers.length);
  return [
    '    CoreTableRowData.footer(',
    '      cells: [',
    "        CoreTableCellData(child: Text('$kTableFooterLabel')),",
    "        CoreTableCellData(columnSpan: 2, child: Text('$total')),",
    '      ],',
    '    ),',
  ].join('\n');
}

/// Table 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="table/...">` 가 읽는다. 같은 이름의 Flutter 파일(`table_flutter.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// 본문의 Web 장면은 브라우저에서 실행되지 않는다 — hover 와 끌어서 크기 조절은
/// 플레이그라운드에서 움직인다. `table/scrollable` 의 스크롤과 고정 칸은
/// 브라우저의 스크롤과 `position: sticky` 라 정지 장면에서도 따라온다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'table_page.dart';

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _table;

/// 장면 이름(`table/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  // 구조 — 상자를 두르지 않고 표에 폭을 준다. 번호가 표 루트를 바로 가리키고,
  // 좁은 화면에서는 번호 자리를 남기고 줄어든다. 위 여백은 머리글 셀 위에 놓이는
  // 번호의 자리다.
  'table/anatomy': () => div(
    styles: Styles(raw: {'padding-top': spaceCss(CoreSpace.space24)}),
    [
      Table(
        css: const Styles(raw: {'width': 'min(22.5rem, calc(100vw - 8rem))'}),
        rows: _memberRows(count: 2, footer: true),
      ),
    ],
  ),
  'table/span': () => _frame(Table(rows: _spanRows())),
  'table/column-sizes': _columnSizes,
  'table/resizable': () => _frame(
    _ResizableScene(rows: _memberRows(count: 2)),
    width: kTablePreviewFixedFrameWidth,
  ),
  'table/states': () => _frame(Table(rows: _stateRows())),
  'table/scrollable': _scrollable,
  'table/style': () => _frame(Table(tableStyle: kTableSceneStyle, rows: _memberRows())),
};

Component _table(Map<String, String> props, String? label) {
  final columns = tablePreviewColumns(props);
  final rows = _memberRows(footer: tablePreviewFooter(props), selected: tablePreviewSelected(props));
  final style = tablePreviewStyle(props);

  return _frame(
    columns == TablePreviewColumns.resizable
        ? _ResizableScene(rows: rows, tableStyle: style)
        : Table(
            defaultColumnWidth: tablePreviewDefaultWidth(columns),
            columnWidths: tablePreviewColumnWidths(columns),
            tableStyle: style,
            rows: rows,
          ),
    width: tablePreviewFrameWidth(columns),
  );
}

/// 장면의 폭(logical px). 부모가 더 좁으면 부모를 따른다.
Component _frame(Component child, {double width = kTableSceneWidth}) => div(
  styles: Styles(raw: {'width': pinnedLengthCss(width), 'max-width': '100%', 'min-width': '0'}),
  [child],
);

CoreTableCellData<Component> _cell(String text, {bool enabled = true}) =>
    CoreTableCellData<Component>(enabled: enabled, child: Text(text));

CoreTableRowData<Component> _headerRow(List<String> titles) =>
    CoreTableRowData<Component>.header(cells: [for (final title in titles) _cell(title)]);

/// 첫 칸에 이름을, 나머지 두 열에 걸친 칸에 본문 행 수를 둔다.
CoreTableRowData<Component> _footerRow(int count) => CoreTableRowData<Component>.footer(
  cells: [
    _cell(kTableFooterLabel),
    CoreTableCellData<Component>(columnSpan: 2, child: Text(tableFooterValue(count))),
  ],
);

/// 팀원 표. [count] 가 없으면 팀원을 모두 싣는다.
List<CoreTableRowData<Component>> _memberRows({int? count, bool footer = false, bool selected = false}) {
  final members = kTableMembers.sublist(0, count);

  return [
    _headerRow(kTableHeader),
    for (final (index, (name, task, active)) in members.indexed)
      CoreTableRowData<Component>(
        selected: selected && index == kTablePreviewSelectedMember,
        cells: [
          _cell(name),
          _cell(task),
          CoreTableCellData<Component>(
            child: Badge(tone: tableStatusTone(active), child: Text(tableStatusLabel(active))),
          ),
        ],
      ),
    if (footer) _footerRow(members.length),
  ];
}

/// 행 병합 칸은 맨 오른쪽 열에 두고, 덮이는 다음 행에서는 그 칸을 적지 않는다.
List<CoreTableRowData<Component>> _spanRows() => [
  _headerRow(kTableSpanHeader),
  CoreTableRowData<Component>(
    cells: [
      _cell(kTableMembers[0].$1),
      _cell(kTableMembers[0].$2),
      const CoreTableCellData<Component>(rowSpan: 2, child: Text(kTableSpanTeam)),
    ],
  ),
  CoreTableRowData<Component>(cells: [_cell(kTableMembers[1].$1), _cell(kTableMembers[1].$2)]),
  _footerRow(2),
];

/// 기본 · 선택 · 비활성 행.
List<CoreTableRowData<Component>> _stateRows() => [
  _headerRow(kTableHeader),
  for (final (index, label) in kTableStateLabels.indexed)
    CoreTableRowData<Component>(
      selected: index == 1,
      cells: [
        for (final text in [kTableMembers[index].$1, kTableMembers[index].$2, label]) _cell(text, enabled: index != 2),
      ],
    ),
];

Component _columnSizes() => _frame(
  div(
    styles: const Styles(raw: {'display': 'flex', 'flex-direction': 'column'}),
    [
      for (final (index, (caption, defaultWidth, widths)) in kTableSizeCases.indexed) ...[
        if (index > 0) const Gap.space24(),
        Text(caption).labelSmall.onSurfaceVariant,
        const Gap.space8(),
        Table(
          defaultColumnWidth: defaultWidth,
          columnWidths: widths,
          rows: [
            _headerRow(kTableHeader),
            CoreTableRowData<Component>(cells: [for (final value in kTableSizeRow) _cell(value)]),
          ],
        ),
      ],
    ],
  ),
);

Component _scrollable() => div(
  styles: Styles(
    raw: {
      'width': pinnedLengthCss(kTableSceneWidth),
      'max-width': '100%',
      'min-width': '0',
      'height': pinnedLengthCss(kTableScrollHeight),
    },
  ),
  [
    ScrollableClient(
      diagonalDragBehavior: CoreDiagonalDragBehavior.free,
      builder: (context, offset, viewportSize, child) => Table(
        horizontalOffset: offset.dx,
        verticalOffset: offset.dy,
        defaultColumnWidth: const CoreFixedTableSize(kTableScrollColumnWidth),
        defaultRowHeight: const CoreFixedTableSize(kTableScrollRowHeight),
        frozenCells: kTableScrollFrozen,
        tableStyle: tableScrollStyle(viewportSize.width, viewportSize.height),
        rows: [
          _headerRow([for (var c = 0; c < kTableScrollColumns; c++) tableScrollHeaderLabel(c)]),
          for (var r = 1; r <= kTableScrollRows; r++)
            CoreTableRowData<Component>(
              cells: [for (var c = 0; c < kTableScrollColumns; c++) _cell(tableScrollCellLabel(r, c))],
            ),
        ],
      ),
    ),
  ],
);

/// `ResizableTable` 과 그 컨트롤러. 컨트롤러는 상태가 만들고 버린다.
class _ResizableScene extends StatefulComponent {
  const _ResizableScene({required this.rows, this.tableStyle});

  final List<CoreTableRowData<Component>> rows;
  final CoreTableStyle? tableStyle;

  @override
  State<_ResizableScene> createState() => _ResizableSceneState();
}

class _ResizableSceneState extends State<_ResizableScene> {
  final ResizableTableController _controller = ResizableTableController(
    defaultColumnWidth: kTablePreviewColumnWidth,
    defaultRowHeight: kTablePreviewRowHeight,
    defaultWidthConstraint: kTableColumnConstraint,
    defaultHeightConstraint: kTableRowConstraint,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Component build(BuildContext context) =>
      ResizableTable(controller: _controller, tableStyle: component.tableStyle, rows: component.rows);
}

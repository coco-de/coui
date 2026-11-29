/// Table 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="table/...">` 가 읽는다. 같은 이름의 Web 파일(`table_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// flex 열은 폭이 정해진 부모가 필요해 모든 표를 최대 폭 상자에 담는다. 문서의
/// 장면은 세로 스크롤 뷰 안에 놓이므로 `ScrollableClient` 장면은 높이를 정한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'table_page.dart';

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _table;

/// 장면 이름(`table/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'table/anatomy': () => _frame(Table(rows: _memberRows(count: 2, footer: true))),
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

Widget _table(Map<String, String> props, String? label) {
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

/// 장면의 최대 폭(logical px). 부모가 더 좁으면 부모를 따른다.
Widget _frame(Widget child, {double width = kTableSceneWidth}) => ConstrainedBox(
  constraints: BoxConstraints(maxWidth: width),
  child: child,
);

CoreTableCellData<Widget> _cell(String text, {bool enabled = true}) =>
    CoreTableCellData<Widget>(enabled: enabled, child: Text(text));

CoreTableRowData<Widget> _headerRow(List<String> titles) =>
    CoreTableRowData<Widget>.header(cells: [for (final title in titles) _cell(title)]);

/// 첫 칸에 이름을, 나머지 두 열에 걸친 칸에 본문 행 수를 둔다.
CoreTableRowData<Widget> _footerRow(int count) => CoreTableRowData<Widget>.footer(
  cells: [
    _cell(kTableFooterLabel),
    CoreTableCellData<Widget>(columnSpan: 2, child: Text(tableFooterValue(count))),
  ],
);

/// 팀원 표. [count] 가 없으면 팀원을 모두 싣는다.
List<CoreTableRowData<Widget>> _memberRows({int? count, bool footer = false, bool selected = false}) {
  final members = kTableMembers.sublist(0, count);

  return [
    _headerRow(kTableHeader),
    for (final (index, (name, task, active)) in members.indexed)
      CoreTableRowData<Widget>(
        selected: selected && index == kTablePreviewSelectedMember,
        cells: [
          _cell(name),
          _cell(task),
          CoreTableCellData<Widget>(
            child: Badge(tone: tableStatusTone(active), child: Text(tableStatusLabel(active))),
          ),
        ],
      ),
    if (footer) _footerRow(members.length),
  ];
}

/// 행 병합 칸은 맨 오른쪽 열에 두고, 덮이는 다음 행에서는 그 칸을 적지 않는다.
List<CoreTableRowData<Widget>> _spanRows() => [
  _headerRow(kTableSpanHeader),
  CoreTableRowData<Widget>(
    cells: [
      _cell(kTableMembers[0].$1),
      _cell(kTableMembers[0].$2),
      const CoreTableCellData<Widget>(rowSpan: 2, child: Text(kTableSpanTeam)),
    ],
  ),
  CoreTableRowData<Widget>(cells: [_cell(kTableMembers[1].$1), _cell(kTableMembers[1].$2)]),
  _footerRow(2),
];

/// 기본 · 선택 · 비활성 행.
List<CoreTableRowData<Widget>> _stateRows() => [
  _headerRow(kTableHeader),
  for (final (index, label) in kTableStateLabels.indexed)
    CoreTableRowData<Widget>(
      selected: index == 1,
      cells: [
        for (final text in [kTableMembers[index].$1, kTableMembers[index].$2, label]) _cell(text, enabled: index != 2),
      ],
    ),
];

Widget _columnSizes() => _frame(
  Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (index, (caption, defaultWidth, widths)) in kTableSizeCases.indexed) ...[
        if (index > 0) const Gap.space24(),
        Text(caption).labelSmall.onSurfaceVariant,
        const Gap.space8(),
        Table(
          defaultColumnWidth: defaultWidth,
          columnWidths: widths,
          rows: [
            _headerRow(kTableHeader),
            CoreTableRowData<Widget>(cells: [for (final value in kTableSizeRow) _cell(value)]),
          ],
        ),
      ],
    ],
  ),
);

Widget _scrollable() => _frame(
  SizedBox(
    height: kTableScrollHeight,
    child: ScrollableClient(
      primary: false,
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
            CoreTableRowData<Widget>(
              cells: [for (var c = 0; c < kTableScrollColumns; c++) _cell(tableScrollCellLabel(r, c))],
            ),
        ],
      ),
    ),
  ),
);

/// `ResizableTable` 과 그 컨트롤러. 컨트롤러는 상태가 만들고 버린다.
class _ResizableScene extends StatefulWidget {
  const _ResizableScene({required this.rows, this.tableStyle});

  final List<CoreTableRowData<Widget>> rows;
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
  Widget build(BuildContext context) =>
      ResizableTable(controller: _controller, tableStyle: widget.tableStyle, rows: widget.rows);
}

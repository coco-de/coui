import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;
import 'package:coui_flutter/coui_flutter.dart';
import 'package:material_ui/material_ui.dart' as material show SelectionArea;
import 'package:flutter/widgets.dart'
    as fw
    show Positioned, PositionedDirectional, Stack;

typedef TableDataLabels = ({
  String number,
  String retry,
  String refresh,
  String empty,
});

/// A typed table with lazy body rows and a pinned, interactive header.
class TableDataView<T, TSortField> extends StatefulWidget {
  const TableDataView({
    required this.items,
    required this.columns,
    this.isLoading = false,
    this.errorMessage,
    this.skeletonBuilder,
    this.emptyBuilder,
    this.onRetry,
    this.showNumberColumn = false,
    this.showCheckboxColumn = false,
    this.onSelectId,
    this.onSelectionChanged,
    this.onSelectAll,
    this.selectedItems = const {},
    this.currentPage = 1,
    this.pageSize = 20,
    this.enableTextSelection = true,
    this.selectionBuilder,
    // 정렬 관련
    this.sortState,
    this.onSortChanged,
    // 리사이즈 관련
    this.enableColumnResize = false,
    this.enableRowResize = false,
    this.resizeController,
    this.onColumnResized,
    this.onRowResized,
    // 컬럼 재정렬 관련
    this.enableColumnReorder = false,
    this.onColumnsReordered,
    // 컬럼 가시성 관련
    this.visibilityController,
    this.columnFits,
    // 행 클릭 관련
    this.onRowTap,
    // 레이아웃 관련
    this.expandColumnsToFill = false,
    this.headerHeight,
    this.rowHeight,
    this.headerBackgroundColor,
    this.labels,
    this.rowKey,
    this.toolbarBuilder,
    this.surfaceBuilder,
    this.footer,
    super.key,
  }) : assert(
         !showCheckboxColumn || onSelectId != null,
         'onSelectId is required when showCheckboxColumn is true',
       );

  final List<T> items;

  final List<TableColumnDef<T, TSortField>> columns;

  final bool isLoading;

  final String? errorMessage;

  final Widget Function(BuildContext context)? skeletonBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final VoidCallback? onRetry;

  final bool showNumberColumn;

  final bool showCheckboxColumn;

  final int? Function(T item)? onSelectId;

  final void Function(int itemId, {required bool selected})? onSelectionChanged;

  final void Function({required bool selected})? onSelectAll;

  final Set<int> selectedItems;

  final int currentPage;

  final int pageSize;

  final bool enableTextSelection;
  final Widget Function(Widget child)? selectionBuilder;

  // ===== 정렬 관련 =====

  final TableSortState<TSortField>? sortState;

  final void Function(TableSortState<TSortField> newState)? onSortChanged;

  // ===== 리사이즈 관련 =====

  /// Whether a column with [TableColumnDef.resizable] gets an edge in its
  /// header to drag its width.
  ///
  /// The edge is on the column's trailing side, which is the left in a right
  /// to left layout, and is drawn while the pointer is over it or dragging.
  /// A width stays between [TableColumnDef.minWidth] and
  /// [TableColumnDef.maxWidth]; when [expandColumnsToFill] has stretched the
  /// column past its maximum, it may still be dragged up to that stretched
  /// width.
  final bool enableColumnResize;

  final bool enableRowResize;

  /// Holds the widths set by dragging, by column index.
  ///
  /// A width already in it is where that column starts, so it can be kept and
  /// given back.
  final TableResizeController? resizeController;

  /// Called with the column index and its new width each time a drag changes
  /// that width; not when the pointer asks for the width it already has.
  final void Function(int columnIndex, double newWidth)? onColumnResized;

  final void Function(int rowIndex, double newHeight)? onRowResized;

  // ===== 컬럼 재정렬 관련 =====

  final bool enableColumnReorder;

  final void Function(List<int> newOrder)? onColumnsReordered;

  // ===== 컬럼 가시성 관련 =====

  final TableVisibilityController? visibilityController;

  /// Responsive visibility evaluated against the available table width.
  final bool Function(TableColumnDef<T, TSortField> column, double width)?
  columnFits;

  // ===== 행 클릭 관련 =====

  final void Function(T item)? onRowTap;

  // ===== 레이아웃 관련 =====

  /// Whether the columns stretch to fill the viewport when they are narrower.
  ///
  /// The grid then stays exactly as wide as the viewport. Dragging a column
  /// moves its own edge and the final column's, which takes up whatever the
  /// others leave and so has no edge of its own; the columns in between keep
  /// their width. When the columns are wider than the viewport the grid
  /// scrolls sideways instead, and every resizable column has an edge.
  final bool expandColumnsToFill;

  final double? headerHeight;

  final double? rowHeight;

  final Color? headerBackgroundColor;

  final TableDataLabels Function(BuildContext)? labels;
  final Object? Function(T)? rowKey;
  final Widget Function(
    BuildContext,
    TableVisibilityController,
    List<TableColumnDef<T, TSortField>>,
  )?
  toolbarBuilder;
  final Widget Function(BuildContext, Widget)? surfaceBuilder;
  final Widget? footer;

  @override
  State<TableDataView<T, TSortField>> createState() =>
      _DataViewState<T, TSortField>();
}

class _DataViewState<T, S> extends State<TableDataView<T, S>> {
  final _horizontal = ScrollController();
  final _visibility = TableVisibilityController();
  final _order = <Object>[];
  final _widths = <Object, double>{};
  final _heights = <Object, double>{};

  TableVisibilityController get visibility =>
      widget.visibilityController ?? _visibility;
  Object columnId(int index) => widget.columns[index].id ?? index;
  Object rowId(int index) {
    final item = widget.items[index];
    return widget.rowKey?.call(item) ?? widget.onSelectId?.call(item) ?? index;
  }

  @override
  void dispose() {
    _horizontal.dispose();
    _visibility.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = CoUILocalizations.of(context);
    final labels =
        widget.labels?.call(context) ??
        (
          number: '#',
          retry: localizations.tableRetry,
          refresh: localizations.tableRefresh,
          empty: localizations.tableEmpty,
        );
    Widget body;
    if (widget.isLoading) {
      body =
          widget.skeletonBuilder?.call(context) ??
          _LoadingRows(
            widths: [
              if (widget.showCheckboxColumn) 50,
              if (widget.showNumberColumn) 70,
              for (final column in widget.columns) column.width,
            ],
          );
    } else if (widget.errorMessage != null || widget.items.isEmpty) {
      final error = widget.errorMessage;
      body = error == null && widget.emptyBuilder != null
          ? widget.emptyBuilder!(context)
          : Center(
              key: Key(error == null ? 'empty_state' : 'error_message'),
              child: Column(
                mainAxisSize: .min,
                children: [
                  Text(error ?? labels.empty).bodyLarge,
                  if (widget.onRetry != null)
                    Button(
                      key: const Key('retry_button'),
                      onPressed: widget.onRetry,
                      child: Text(
                        error == null ? labels.refresh : labels.retry,
                      ),
                    ),
                ],
              ),
            );
    } else {
      body = ListenableBuilder(
        listenable: Listenable.merge([visibility, widget.resizeController]),
        builder: (context, _) => LayoutBuilder(
          builder: (context, bounds) => _grid(context, bounds, labels),
        ),
      );
      if (widget.enableTextSelection &&
          SelectionContainer.maybeOf(context) == null) {
        body =
            widget.selectionBuilder?.call(body) ??
            material.SelectionArea(child: body);
      }
    }
    body = widget.surfaceBuilder?.call(context, body) ?? body;
    if (widget.toolbarBuilder == null && widget.footer == null) return body;
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        if (widget.toolbarBuilder case final buildToolbar?)
          buildToolbar(context, visibility, widget.columns),
        Expanded(child: body),
        if (widget.footer case final footer?) footer,
      ],
    );
  }

  Widget _grid(
    BuildContext context,
    BoxConstraints bounds,
    TableDataLabels labels,
  ) {
    final scale = Theme.of(context).scaling;
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final headerHeight = widget.headerHeight ?? 42 * scale * textScale;
    final rowHeight = widget.rowHeight ?? 56 * scale * textScale;
    final byId = {
      for (var i = 0; i < widget.columns.length; i++) columnId(i): i,
    };
    assert(byId.length == widget.columns.length, 'Column IDs must be unique');
    _order.removeWhere((id) => !byId.containsKey(id));
    _order.addAll(byId.keys.where((id) => !_order.contains(id)).toList());
    final indices = [
      for (final id in _order)
        if (visibility.isColumnVisible(byId[id]!) &&
            (widget.columnFits?.call(
                  widget.columns[byId[id]!],
                  bounds.maxWidth,
                ) ??
                true))
          byId[id]!,
    ];
    final leading =
        ((widget.showNumberColumn ? 70 : 0) +
            (widget.showCheckboxColumn ? 50 : 0)) *
        scale;
    final baseWidth = indices.fold(
      0.0,
      (total, index) => total + widget.columns[index].width * scale,
    );
    final available = bounds.maxWidth - leading;
    // A fitted grid keeps all its actions in the viewport. A scrolling grid
    // can give enlarged text more room without sacrificing an action.
    final fits =
        widget.expandColumnsToFill &&
        bounds.hasBoundedWidth &&
        baseWidth > 0 &&
        baseWidth <= available;
    final columnScale = fits ? scale : scale * math.max(1.0, textScale);
    final ratio = fits ? available / baseWidth : 1.0;
    final layout = _layoutColumns(
      indices,
      available: fits ? available : null,
      columnScale: columnScale,
      ratio: ratio,
    );
    final widths = layout.widths;
    final width = leading + widths.values.fold(0.0, (a, b) => a + b);
    final theme = resolveTable(context);
    final pageIds = widget.showCheckboxColumn
        ? widget.items
              .map((item) => widget.onSelectId?.call(item))
              .whereType<int>()
              .toSet()
        : const <int>{};

    final selectedCount = pageIds.where(widget.selectedItems.contains).length;
    final bool? pageSelection = selectedCount == 0
        ? false
        : selectedCount == pageIds.length
        ? true
        : null;

    Widget cell(
      double w,
      double h,
      Widget child, {
      bool header = false,
      Alignment alignment = Alignment.center,
    }) => Semantics(
      container: true,
      role: header ? SemanticsRole.columnHeader : SemanticsRole.cell,
      child: SizedBox(
        width: w,
        height: h,
        child: Align(alignment: alignment, child: child),
      ),
    );

    final header = ColoredBox(
      color: widget.headerBackgroundColor ?? theme.frozenHeaderBackgroundColor,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: .row,
        child: Row(
          children: [
            if (widget.showCheckboxColumn)
              cell(
                50 * scale,
                headerHeight,
                Checkbox(
                  checked: pageSelection,
                  onChanged: widget.onSelectAll == null
                      ? null
                      : (v) => widget.onSelectAll!(selected: v == true),
                ),
                header: true,
              ),
            if (widget.showNumberColumn)
              cell(
                70 * scale,
                headerHeight,
                Text(labels.number).labelLarge,
                header: true,
              ),
            for (final i in indices)
              cell(
                widths[i]!,
                headerHeight,
                _heading(
                  i,
                  widths[i]!,
                  scale,
                  columnScale,
                  layout,
                  theme,
                  // A fitted grid ends in the column that takes up what the
                  // others leave, so that one has no edge to drag.
                  resizable:
                      widget.enableColumnResize &&
                      widget.columns[i].resizable &&
                      !(layout.available != null && i == indices.last),
                ),
                header: true,
              ),
          ],
        ),
      ),
    );
    Widget row(BuildContext context, int index) {
      final item = widget.items[index];
      final id = rowId(index);
      final selectedId = widget.onSelectId?.call(item);
      final selected = widget.selectedItems.contains(selectedId);
      final height =
          widget.resizeController?.getRowHeight(index) ??
          _heights[id] ??
          rowHeight;
      Widget result = Row(
        children: [
          if (widget.showCheckboxColumn)
            cell(
              50 * scale,
              height,
              Checkbox(
                checked: selected,
                onChanged:
                    selectedId == null || widget.onSelectionChanged == null
                    ? null
                    : (v) => widget.onSelectionChanged!(
                        selectedId,
                        selected: v == true,
                      ),
              ),
            ),
          if (widget.showNumberColumn)
            cell(
              70 * scale,
              height,
              Text(
                '${(widget.currentPage - 1) * widget.pageSize + index + 1}',
              ).bodyMedium,
            ),
          for (final i in indices)
            cell(
              widths[i]!,
              height,
              Padding(
                padding: .symmetric(horizontal: 8 * scale),
                child: widget.columns[i].cellBuilder(context, item),
              ),
              alignment: widget.columns[i].alignment,
            ),
        ],
      );
      if (widget.onRowTap != null) {
        result = FocusableActionDetector(
          includeFocusSemantics: false,
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onRowTap!(item);
                return null;
              },
            ),
          },
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: .opaque,
            onTap: () => widget.onRowTap!(item),
            child: result,
          ),
        );
      }
      if (widget.enableRowResize) {
        result = fw.Stack(
          children: [
            result,
            fw.Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 8,
              child: _ResizeGrip(
                change: (dy) {
                  final h = math.max(
                    32.0,
                    (widget.resizeController?.getRowHeight(index) ??
                            _heights[id] ??
                            height) +
                        dy,
                  );
                  widget.resizeController?.setRowHeight(index, h);
                  setState(() => _heights[id] = h);
                  widget.onRowResized?.call(
                    index,
                    widget.resizeController?.getRowHeight(index) ?? h,
                  );
                },
              ),
            ),
          ],
        );
      }
      return Semantics(
        key: ValueKey(id),
        container: true,
        explicitChildNodes: true,
        role: .row,
        onTap: widget.onRowTap == null ? null : () => widget.onRowTap!(item),
        selected: widget.showCheckboxColumn ? selected : null,
        child: _DataRowSurface(theme: theme, selected: selected, child: result),
      );
    }

    final contentHeight = bounds.hasBoundedHeight
        ? bounds.maxHeight
        : headerHeight +
              List.generate(
                widget.items.length,
                (i) =>
                    widget.resizeController?.getRowHeight(i) ??
                    _heights[rowId(i)] ??
                    rowHeight,
              ).fold(0.0, (a, b) => a + b);
    return SizedBox(
      height: contentHeight,
      width: bounds.hasBoundedWidth ? bounds.maxWidth : width,
      child: Scrollbar(
        controller: _horizontal,
        axis: .horizontal,
        child: SingleChildScrollView(
          controller: _horizontal,
          scrollDirection: .horizontal,
          child: SizedBox(
            width: width,
            child: CustomScrollView(
              slivers: [
                SliverSemantics(
                  container: true,
                  explicitChildNodes: true,
                  role: .table,
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _PinnedHeader(headerHeight, header),
                      ),
                      SliverList.builder(
                        itemCount: widget.items.length,
                        itemBuilder: row,
                        addSemanticIndexes: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Works out how wide every shown column is drawn.
  ///
  /// With no [available] width the grid is free: a column is as wide as it
  /// was given or dragged to, and the grid scrolls sideways when they add up
  /// to more than the viewport.
  ///
  /// With one the grid is fitted and must stay exactly as wide as the
  /// viewport. The final column takes up whatever the others leave, so
  /// dragging a column moves its own edge and the final column's and nothing
  /// in between.
  _ColumnLayout _layoutColumns(
    List<int> indices, {
    required double? available,
    required double columnScale,
    required double ratio,
  }) {
    final dragged = widget.resizeController?.columnWidths;
    double? chosen(int i) =>
        dragged != null ? dragged[i] : _widths[columnId(i)];
    final natural = {
      for (final i in indices) i: widget.columns[i].width * columnScale * ratio,
    };
    final lowest = {
      for (final i in indices)
        i: math.min(
          widget.columns[i].effectiveMinWidth * columnScale,
          natural[i]!,
        ),
    };
    final last = indices.lastOrNull;
    final others = [
      for (final i in indices)
        if (i != last) i,
    ];
    final Map<int, double> widths;
    if (available == null) {
      widths = {for (final i in indices) i: chosen(i) ?? natural[i]!};
    } else if (last == null || others.every((i) => chosen(i) == null)) {
      widths = natural;
    } else {
      // The final column keeps at least its lowest. A width set in a wider
      // viewport can ask for more than that leaves, so the others then give
      // way together, each down to its own lowest and no further.
      final asked = {for (final i in others) i: chosen(i) ?? natural[i]!};
      final slack = {
        for (final i in others) i: math.max<double>(0, asked[i]! - lowest[i]!),
      };
      final excess =
          asked.values.fold<double>(0, (sum, w) => sum + w) -
          (available - lowest[last]!);
      final room = slack.values.fold<double>(0, (sum, s) => sum + s);
      final cut = excess > 0 && room > 0
          ? math.min<double>(1, excess / room)
          : 0.0;
      final kept = {for (final i in others) i: asked[i]! - slack[i]! * cut};
      widths = {
        ...kept,
        last: math.max(
          lowest[last]!,
          available - kept.values.fold<double>(0, (sum, w) => sum + w),
        ),
      };
    }
    return _ColumnLayout(
      widths: widths,
      natural: natural,
      lowest: lowest,
      last: last,
      available: available,
    );
  }

  /// Applies a drag on column [index]: [raw] is the width the pointer asks
  /// for, which is held to the column's own limits and, in a fitted grid, to
  /// the room the other columns leave.
  void _resizeColumn(
    int index,
    double raw,
    double columnScale,
    _ColumnLayout layout,
  ) {
    final col = widget.columns[index];
    final min = col.effectiveMinWidth * columnScale;
    var max = col.maxWidth == null
        ? double.infinity
        : math.max(col.maxWidth! * columnScale, layout.natural[index]!);
    if (layout.room(index) case final room?) {
      max = math.min(max, math.max(room, min));
    }
    final next = raw.clamp(min, max);
    if (next == layout.widths[index]) return;
    widget.resizeController?.setColumnWidth(
      index,
      next,
      minWidth: min,
      maxWidth: max,
    );
    setState(() => _widths[columnId(index)] = next);
    widget.onColumnResized?.call(index, next);
  }

  Widget _heading(
    int index,
    double width,
    double scale,
    double columnScale,
    _ColumnLayout layout,
    ResolvedTable theme, {
    required bool resizable,
  }) {
    final col = widget.columns[index];
    final field = col.sortField;
    final direction = field == null
        ? TableSortDirection.none
        : widget.sortState?.getDirectionFor(field) ?? TableSortDirection.none;
    Widget heading = Padding(
      padding: .symmetric(horizontal: 8 * scale),
      child: Row(
        mainAxisAlignment: col.alignment.x > 0
            ? .end
            : col.alignment.x == 0
            ? .center
            : .start,
        children: [
          if (widget.enableColumnReorder)
            const Icon(
              LucideIcons.gripVertical,
              iconStyle: CoreIconStyle(size: 16),
            ),
          Flexible(
            child: Text(
              col.headerText,
              overflow: .ellipsis,
            ).labelLarge.semiBold,
          ),
          if (col.sortable && field != null)
            Icon(switch (direction) {
              .ascending => LucideIcons.arrowUp,
              .descending => LucideIcons.arrowDown,
              .none => LucideIcons.arrowUpDown,
            }, iconStyle: const CoreIconStyle(size: 16)),
        ],
      ),
    );
    if (col.sortable && field != null && widget.onSortChanged != null) {
      final localizations = CoUILocalizations.of(context);
      heading = Semantics(
        value: switch (direction) {
          .ascending => localizations.tableAscending,
          .descending => localizations.tableDescending,
          .none => localizations.tableUnsorted,
        },
        child: Clickable(
          onPressed: () => widget.onSortChanged!(
            (widget.sortState ?? TableSortState<S>()).toggle(field),
          ),
          child: heading,
        ),
      );
    }
    if (widget.enableColumnReorder) {
      final id = columnId(index);
      final dragChild = heading;
      heading = DragTarget<_ColumnDrag>(
        onWillAcceptWithDetails: (d) =>
            identical(d.data.owner, this) && d.data.id != id,
        onAcceptWithDetails: (d) {
          final from = d.data.id;
          setState(() {
            final target = _order.indexOf(id);
            _order.remove(from);
            _order.insert(target, from);
          });
          final ids = [
            for (var n = 0; n < widget.columns.length; n++) columnId(n),
          ];
          widget.onColumnsReordered?.call(_order.map(ids.indexOf).toList());
        },
        builder: (_, __, ___) => Draggable<_ColumnDrag>(
          data: _ColumnDrag(this, id),
          axis: Axis.horizontal,
          feedback: Text(col.headerText).labelLarge,
          child: dragChild,
        ),
      );
    }
    if (!resizable) return heading;
    // The edge being dragged is the column's trailing one, which is the left
    // edge when the text runs right to left.
    return fw.Stack(
      fit: StackFit.expand,
      children: [
        fw.PositionedDirectional(
          start: 0,
          end: 8,
          top: 0,
          bottom: 0,
          child: heading,
        ),
        fw.PositionedDirectional(
          end: 0,
          top: 0,
          bottom: 0,
          width: 8,
          child: _ColumnGrip(
            key: Key('column_resizer_$index'),
            width: width,
            theme: theme,
            onResize: (next) => _resizeColumn(index, next, columnScale, layout),
          ),
        ),
      ],
    );
  }
}

/// The widths one frame of the grid is drawn with.
class _ColumnLayout {
  const _ColumnLayout({
    required this.widths,
    required this.natural,
    required this.lowest,
    required this.last,
    required this.available,
  });

  /// What each shown column is drawn at, by its index in the column list.
  final Map<int, double> widths;

  /// What each would be had the user dragged nothing.
  final Map<int, double> natural;

  /// The narrowest each may be squeezed to so that another can grow.
  final Map<int, double> lowest;

  /// The column drawn last, which a fitted grid lets take up what is left.
  final int? last;

  /// The viewport width the columns must add up to, or null when the grid is
  /// free to scroll sideways instead.
  final double? available;

  /// The widest column [index] can be drawn in a fitted grid, or null in a
  /// free one: what the columns between it and the end leave once the final
  /// column has its lowest.
  double? room(int index) {
    final total = available;
    final end = last;
    if (total == null || end == null) return null;
    var taken = lowest[end]!;
    for (final entry in widths.entries) {
      if (entry.key != index && entry.key != end) taken += entry.value;
    }
    return total - taken;
  }
}

class _ColumnDrag {
  const _ColumnDrag(this.owner, this.id);
  final Object owner;
  final Object id;
}

class _ResizeGrip extends StatelessWidget {
  const _ResizeGrip({required this.change});
  final ValueChanged<double> change;
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.resizeRow,
    child: GestureDetector(
      excludeFromSemantics: true,
      behavior: .opaque,
      onVerticalDragUpdate: (d) => change(d.delta.dy),
    ),
  );
}

/// The drag edge of a resizable column header.
///
/// It draws the resizer line while the pointer is over it or dragging, and
/// turns the pointer's travel since the drag began into a width.
class _ColumnGrip extends StatefulWidget {
  const _ColumnGrip({
    required this.width,
    required this.theme,
    required this.onResize,
    super.key,
  });

  /// How wide the column is now; a drag is measured from this.
  final double width;
  final ResolvedTable theme;
  final ValueChanged<double> onResize;

  @override
  State<_ColumnGrip> createState() => _ColumnGripState();
}

class _ColumnGripState extends State<_ColumnGrip> {
  bool _hovered = false;
  bool _dragging = false;
  double _startWidth = 0;
  double _startX = 0;

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final color = _dragging
        ? theme.resizerDragColor
        : _hovered
        ? theme.resizerHoverColor
        : Colors.transparent;
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        excludeFromSemantics: true,
        behavior: .opaque,
        onHorizontalDragStart: (details) => setState(() {
          _dragging = true;
          _startWidth = widget.width;
          _startX = details.globalPosition.dx;
        }),
        onHorizontalDragUpdate: (details) {
          final travel = details.globalPosition.dx - _startX;
          widget.onResize(
            _startWidth +
                (Directionality.of(context) == .rtl ? -travel : travel),
          );
        },
        onHorizontalDragEnd: (_) => setState(() => _dragging = false),
        onHorizontalDragCancel: () => setState(() => _dragging = false),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: SizedBox(
            width: math.min(theme.resizerThickness, 8),
            height: double.infinity,
            child: ColoredBox(
              key: const Key('column_resizer_line'),
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class _PinnedHeader extends SliverPersistentHeaderDelegate {
  _PinnedHeader(this.maxExtent, this.child);
  @override
  final double maxExtent;
  @override
  double get minExtent => maxExtent;
  final Widget child;
  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => child;
  @override
  bool shouldRebuild(_PinnedHeader old) =>
      old.child != child || old.maxExtent != maxExtent;
}

class _DataRowSurface extends StatefulWidget {
  const _DataRowSurface({
    required this.theme,
    required this.selected,
    required this.child,
  });
  final ResolvedTable theme;
  final bool selected;
  final Widget child;
  @override
  State<_DataRowSurface> createState() => _DataRowSurfaceState();
}

class _DataRowSurfaceState extends State<_DataRowSurface> {
  bool hovered = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => hovered = true),
    onExit: (_) => setState(() => hovered = false),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: widget.selected
            ? widget.theme.rowSelectedColor
            : hovered
            ? widget.theme.rowHoverColor
            : widget.theme.rowBackgroundColor,
        border: Border(
          bottom: BorderSide(
            width: widget.theme.borderWidth,
            color: widget.theme.borderColor,
          ),
        ),
      ),
      child: widget.child,
    ),
  );
}

class _LoadingRows extends StatelessWidget {
  const _LoadingRows({required this.widths});
  final List<double> widths;

  @override
  Widget build(BuildContext context) {
    final scale = Theme.of(context).scaling;
    return ListView.builder(
      key: const Key('loading_indicator'),
      shrinkWrap: true,
      itemCount: 6,
      itemBuilder: (context, row) => SizedBox(
        height: (row == 0 ? 42 : 56) * scale,
        child: Row(
          children: [
            for (final width in widths)
              Expanded(
                flex: math.max(1, width.round()),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8 * scale),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: row == 0 ? 0.45 : 0.7,
                      child: const Skeleton(height: 12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

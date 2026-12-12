// A row drawn smaller than the pointer floor
// (`CoreSortableStyle.itemTouchTargetSize`, 24 by default) accepts a
// pointer around itself, up to the floor and centred on the row: a drag or
// a long press there lifts a row without a handle, a mouse there shows the
// row's hover, and a tap there reaches a control drawn to the row's edge.
// Nothing moves — every row keeps its size and the gaps keep theirs — and
// `trailing` accepts a pointer only where it is drawn. Each press lands in a
// gap between rows: the list turns away a pointer outside its own box before
// a row sees it. Where two regions overlap, the later row takes the pointer
// (`TouchTarget`'s stated cost).
import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;

/// What a list and its content reported.
final class _Log {
  final List<int> starts = [];
  final List<String> reorders = [];
  final List<String> taps = [];
}

/// The chrome that leaves a row exactly the size of its content.
const CoreSortableStyle _kBare = CoreSortableStyle(
  itemPadding: CoreEdgeInsets.zero,
  itemBorderWidth: 0,
  itemMinHeight: 0,
);

const Key _kTrailing = Key('trailing');

Key _rowKey(int index) => Key('row $index');

/// Pumps a list of [count] rows of [rowSize] — a tap target filling the
/// row, or a [Button] when [button] — with no handle, [spacing] apart.
///
/// A `null` width in [rowSize] leaves the row the width the layout gives
/// it. [listWidth] and [listHeight] bound the list, so a row the list
/// stretches across — a vertical list's width, a horizontal one's height —
/// can be drawn small.
Future<_Log> _pump(
  WidgetTester tester, {
  required Size rowSize,
  required double spacing,
  CoreSortableAxis axis = .vertical,
  int? columns,
  double? listWidth,
  double? listHeight,
  double? itemTouchTargetSize,
  int count = 3,
  bool reorderable = true,
  bool button = false,
  bool handles = false,
  Size? trailing,
  CoreSortableDragActivation dragActivation = .longPress,
  ThemeData theme = const ThemeData(),
}) async {
  final log = _Log();
  Widget content(int index) {
    final width = rowSize.width.isFinite ? rowSize.width : double.infinity;
    if (button) {
      return material.SizedBox(
        key: _rowKey(index),
        width: width,
        height: rowSize.height,
        child: Button(
          onPressed: () => log.taps.add('button $index'),
          child: material.Text('$index'),
        ),
      );
    }

    return material.GestureDetector(
      key: _rowKey(index),
      behavior: material.HitTestBehavior.opaque,
      onTap: () => log.taps.add('row $index'),
      child: material.SizedBox(width: width, height: rowSize.height),
    );
  }

  final list = Sortable(
    axis: axis,
    columns: columns,
    itemCount: count,
    dragActivation: dragActivation,
    onReorderStart: log.starts.add,
    onReorder: reorderable
        ? (from, to) => log.reorders.add('$from → $to')
        : null,
    sortableStyle: _kBare.merge(
      CoreSortableStyle(
        itemSpacing: spacing,
        itemTouchTargetSize: itemTouchTargetSize,
      ),
    ),
    itemBuilder: (context, index, dragHandle, removeButton) => handles
        ? material.Row(
            mainAxisSize: .min,
            children: [dragHandle, content(index)],
          )
        : content(index),
    trailing: trailing == null
        ? null
        : material.GestureDetector(
            key: _kTrailing,
            behavior: material.HitTestBehavior.opaque,
            onTap: () => log.taps.add('trailing'),
            child: material.SizedBox(
              width: trailing.width.isFinite ? trailing.width : null,
              height: trailing.height,
            ),
          ),
  );

  await tester.pumpWidget(
    material.MaterialApp(
      home: material.Scaffold(
        body: Theme(
          data: theme,
          child: material.Padding(
            padding: const .all(40),
            child: material.Align(
              alignment: .topLeft,
              child: listWidth == null && listHeight == null
                  ? list
                  : material.SizedBox(
                      width: listWidth,
                      height: listHeight,
                      child: list,
                    ),
            ),
          ),
        ),
      ),
    ),
  );
  // Rows measure themselves after the first frame, and a row without a
  // handle is found then too.
  await tester.pump();

  return log;
}

Finder _rowBox(int index) => find
    .ancestor(
      of: find.byKey(_rowKey(index)),
      matching: find.byType(material.AnimatedContainer),
    )
    .first;

/// The box a row draws.
Rect _row(WidgetTester tester, int index) => tester.getRect(_rowBox(index));

/// The fill a row draws.
Color? _fillOf(WidgetTester tester, int index) =>
    (tester.widget<material.AnimatedContainer>(_rowBox(index)).decoration!
            as material.BoxDecoration)
        .color;

Rect _list(WidgetTester tester) => tester.getRect(find.byType(Sortable));

/// Presses [at] for as long as a long press takes, then lets go.
Future<void> _longPressAt(WidgetTester tester, Offset at) async {
  final gesture = await tester.startGesture(at);
  await tester.pump(CoreSortableContract.longPressDelay);
  await gesture.up();
  await tester.pumpAndSettle();
}

Future<void> _tapAt(WidgetTester tester, Offset at) async {
  await tester.tapAt(at);
  await tester.pumpAndSettle();
}

typedef _Layout = ({
  String name,
  CoreSortableAxis axis,
  int? columns,
  int count,
  double? listWidth,
  double? listHeight,
  // A point [distance] past the first row's edge, in the gap after it.
  Offset Function(Rect row, double distance) past,
});

/// 12×12 rows, 24 apart, on every layout the list has. A vertical list is
/// held 12 wide and a horizontal one 12 tall — each stretches its rows
/// across — and a two-column grid 48 wide (two 12-wide columns and the
/// gap).
final List<_Layout> _kSmallRows = [
  (
    name: 'vertical',
    axis: .vertical,
    columns: null,
    count: 3,
    listWidth: 12,
    listHeight: null,
    past: (row, distance) => row.bottomCenter + Offset(0, distance),
  ),
  (
    name: 'horizontal',
    axis: .horizontal,
    columns: null,
    count: 3,
    listWidth: null,
    listHeight: 12,
    past: (row, distance) => row.centerRight + Offset(distance, 0),
  ),
  (
    name: 'grid',
    axis: .grid,
    columns: null,
    count: 3,
    listWidth: 300,
    listHeight: null,
    past: (row, distance) => row.centerRight + Offset(distance, 0),
  ),
  (
    name: 'grid with columns, across',
    axis: .grid,
    columns: 2,
    count: 4,
    listWidth: 48,
    listHeight: null,
    past: (row, distance) => row.centerRight + Offset(distance, 0),
  ),
  (
    name: 'grid with columns, down',
    axis: .grid,
    columns: 2,
    count: 4,
    listWidth: 48,
    listHeight: null,
    past: (row, distance) => row.bottomCenter + Offset(0, distance),
  ),
];

void main() {
  group('Sortable itemTouchTargetSize: the default floor (24)', () {
    for (final layout in _kSmallRows) {
      Future<_Log> pump(WidgetTester tester) => _pump(
        tester,
        rowSize: const Size(12, 12),
        spacing: 24,
        axis: layout.axis,
        columns: layout.columns,
        count: layout.count,
        listWidth: layout.listWidth,
        listHeight: layout.listHeight,
      );

      testWidgets('a 12×12 ${layout.name} row lifts on a long press 5 past '
          'it', (tester) async {
        final log = await pump(tester);

        await _longPressAt(tester, layout.past(_row(tester, 0), 5));

        expect(log.starts, [0]);
      });

      testWidgets('a 12×12 ${layout.name} row lifts nothing 7 past it', (
        tester,
      ) async {
        final log = await pump(tester);

        await _longPressAt(tester, layout.past(_row(tester, 0), 7));

        expect(log.starts, isEmpty);
      });

      testWidgets('a 12×12 ${layout.name} list lays out as it draws', (
        tester,
      ) async {
        await pump(tester);

        for (var index = 0; index < layout.count; index += 1) {
          expect(_row(tester, index).size, const Size(12, 12));
        }
        final first = _row(tester, 0);
        final next = _row(tester, 1);
        // The row after the first in each layout's own flow.
        switch (layout.axis) {
          case .vertical:
            expect(next.top - first.bottom, 24);
            expect(_list(tester).size, const Size(12, 12 * 3 + 24 * 2));
          case .horizontal:
            expect(next.left - first.right, 24);
            expect(_list(tester).size, const Size(12 * 3 + 24 * 2, 12));
          case .grid:
            expect(next.left - first.right, 24);
            if (layout.columns != null) {
              expect(_row(tester, 2).top - first.bottom, 24);
              expect(_list(tester).size, const Size(48, 12 * 2 + 24));
            }
        }
      });
    }

    testWidgets('a long press 5 before the next row lifts that row', (
      tester,
    ) async {
      final log = await _pump(
        tester,
        rowSize: const Size(12, 12),
        spacing: 24,
        listWidth: 12,
      );

      await _longPressAt(
        tester,
        _row(tester, 1).topCenter - const Offset(0, 5),
      );

      expect(log.starts, [1]);
    });

    testWidgets('a drag from 5 past a row lifts it and carries it', (
      tester,
    ) async {
      final log = await _pump(
        tester,
        rowSize: const Size(12, 12),
        spacing: 24,
        listWidth: 12,
        dragActivation: .immediate,
      );
      final from = _row(tester, 0).bottomCenter + const Offset(0, 5);

      final gesture = await tester.startGesture(from);
      for (var step = 0; step < 4; step += 1) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump();
      }
      expect(log.starts, [0]);
      // Past the middle of the last row — the grab point sits outside the
      // row, and the row still lands where its own centre does.
      for (var step = 0; step < 4; step += 1) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(log.reorders, ['0 → 2']);
    });

    testWidgets('a drag from 7 past a row lifts nothing', (tester) async {
      final log = await _pump(
        tester,
        rowSize: const Size(12, 12),
        spacing: 24,
        listWidth: 12,
        dragActivation: .immediate,
      );
      final from = _row(tester, 0).bottomCenter + const Offset(0, 7);

      final gesture = await tester.startGesture(from);
      for (var step = 0; step < 4; step += 1) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(log.starts, isEmpty);
    });

    testWidgets('a mouse 5 past a row shows its hover, 7 past does not', (
      tester,
    ) async {
      await _pump(
        tester,
        rowSize: const Size(12, 12),
        spacing: 24,
        listWidth: 12,
      );
      final row = _row(tester, 0);
      final idle = _fillOf(tester, 0);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: row.bottomCenter + const Offset(0, 7));
      await tester.pumpAndSettle();
      expect(_fillOf(tester, 0), idle);

      await mouse.moveTo(row.bottomCenter + const Offset(0, 5));
      await tester.pumpAndSettle();
      expect(_fillOf(tester, 0), isNot(idle));
      expect(_fillOf(tester, 1), idle);

      await mouse.removePointer();
    });

    testWidgets('where two regions overlap the later row takes the pointer', (
      tester,
    ) async {
      // 12-tall rows 4 apart: each region reaches 6 past its row, so the
      // next row's region covers the whole gap and the last 2 of this row
      // too. The cost `TouchTarget` states — a list that packs small rows
      // this close lowers `itemTouchTargetSize`.
      final log = await _pump(
        tester,
        rowSize: const Size(12, 12),
        spacing: 4,
        listWidth: 12,
      );
      final first = _row(tester, 0);

      await _tapAt(tester, first.bottomCenter - const Offset(0, 3));
      await _tapAt(tester, first.bottomCenter - const Offset(0, 1));
      await _tapAt(tester, first.bottomCenter + const Offset(0, 2));

      expect(log.taps, ['row 0', 'row 1', 'row 1']);
    });

    testWidgets('a floor of 0 reaches nothing past the row', (tester) async {
      final log = await _pump(
        tester,
        rowSize: const Size(12, 12),
        spacing: 4,
        listWidth: 12,
        itemTouchTargetSize: 0,
      );
      final first = _row(tester, 0);

      await _tapAt(tester, first.bottomCenter - const Offset(0, 1));
      await _tapAt(tester, first.bottomCenter + const Offset(0, 1));
      await _longPressAt(tester, first.bottomCenter + const Offset(0, 1));

      expect(log.taps, ['row 0']);
      expect(log.starts, isEmpty);
    });

    testWidgets('a tap 5 past a row reaches what the row holds', (
      tester,
    ) async {
      final log = await _pump(
        tester,
        rowSize: const Size(12, 12),
        spacing: 24,
        listWidth: 12,
      );

      await _tapAt(tester, _row(tester, 0).bottomCenter + const Offset(0, 5));
      await _tapAt(tester, _row(tester, 0).bottomCenter + const Offset(0, 7));

      expect(log.taps, ['row 0']);
      expect(log.starts, isEmpty);
    });

    testWidgets('a list that cannot reorder reaches out the same way', (
      tester,
    ) async {
      final log = await _pump(
        tester,
        rowSize: const Size(12, 12),
        spacing: 24,
        listWidth: 12,
        reorderable: false,
      );

      await _tapAt(tester, _row(tester, 0).bottomCenter + const Offset(0, 5));
      await _tapAt(tester, _row(tester, 0).bottomCenter + const Offset(0, 7));

      expect(log.taps, ['row 0']);
      expect(_row(tester, 0).size, const Size(12, 12));
    });

    testWidgets('a row with a handle still lifts by the handle only', (
      tester,
    ) async {
      final log = await _pump(
        tester,
        rowSize: const Size(12, 12),
        spacing: 24,
        handles: true,
      );
      final row = _row(tester, 0);
      expect(row.height, lessThan(CoreTouchTarget.minimum));

      // Under the handle, in the region below the row.
      final handle = tester.getRect(find.byType(DragHandle).first);
      await _longPressAt(tester, Offset(handle.center.dx, row.bottom + 2));

      expect(log.starts, isEmpty);
    });

    testWidgets('a 40-tall row is past the floor and gains nothing', (
      tester,
    ) async {
      final log = await _pump(
        tester,
        rowSize: const Size.fromHeight(40),
        spacing: 24,
        listWidth: 300,
      );
      final row = _row(tester, 0);

      await _longPressAt(tester, row.bottomCenter + const Offset(0, 1));
      await _tapAt(tester, row.bottomCenter + const Offset(0, 1));

      expect(log.starts, isEmpty);
      expect(log.taps, isEmpty);
      expect(row.size, const Size(300, 40));

      // Its own box still is the row.
      await _longPressAt(tester, row.bottomCenter - const Offset(0, 1));
      expect(log.starts, [0]);
    });

    testWidgets('trailing accepts a pointer where it is drawn only', (
      tester,
    ) async {
      final log = await _pump(
        tester,
        rowSize: const Size.fromHeight(12),
        spacing: 24,
        listWidth: 300,
        trailing: const Size.fromHeight(12),
      );
      final tile = tester.getRect(find.byKey(_kTrailing));

      // 5 above the tile is 19 below the last row — past its region too.
      await _tapAt(tester, tile.topCenter - const Offset(0, 5));
      await _longPressAt(tester, tile.topCenter - const Offset(0, 5));

      expect(log.taps, isEmpty);
      expect(log.starts, isEmpty);
      expect(tile.size, const Size(300, 12));
      expect(tile.top - _row(tester, 2).bottom, 24);

      await _tapAt(tester, tile.topCenter + const Offset(0, 1));
      expect(log.taps, ['trailing']);
    });

    testWidgets('trailing keeps its own box when the last row reaches into '
        'it', (tester) async {
      // 4 between the last row and the tile, and the row reaches 6: its
      // region covers the tile's first 2, but the tile is the later child
      // and answers for its own box (the Web differs — see the docs).
      final log = await _pump(
        tester,
        rowSize: const Size.fromHeight(12),
        spacing: 4,
        listWidth: 300,
        trailing: const Size.fromHeight(12),
      );
      final tile = tester.getRect(find.byKey(_kTrailing));

      await _tapAt(tester, tile.topCenter + const Offset(0, 1));
      await _tapAt(tester, tile.topCenter - const Offset(0, 2));

      expect(log.taps, ['trailing', 'row 2']);
    });
  });

  group('Sortable itemTouchTargetSize: a stated floor (48)', () {
    Future<_Log> pump(WidgetTester tester) => _pump(
      tester,
      rowSize: const Size.fromHeight(36),
      spacing: 12,
      listWidth: 300,
      itemTouchTargetSize: 48,
      button: true,
    );

    testWidgets('a long press 5 below a 36-tall row lifts it', (tester) async {
      final log = await pump(tester);

      await _longPressAt(
        tester,
        _row(tester, 0).bottomCenter + const Offset(0, 5),
      );

      expect(log.starts, [0]);
      expect(log.taps, isEmpty);
    });

    testWidgets('a tap 5 below a 36-tall row presses the button in it', (
      tester,
    ) async {
      final log = await pump(tester);

      await _tapAt(tester, _row(tester, 0).bottomCenter + const Offset(0, 5));

      expect(log.taps, ['button 0']);
      expect(log.starts, isEmpty);
    });

    testWidgets('two rows 12 apart split the gap between them', (
      tester,
    ) async {
      final log = await pump(tester);
      final first = _row(tester, 0);

      // Each row reaches 6 into the 12 between them: 7 below the first row
      // is 5 above the second.
      await _tapAt(tester, first.bottomCenter + const Offset(0, 5));
      await _tapAt(tester, first.bottomCenter + const Offset(0, 7));

      expect(log.taps, ['button 0', 'button 1']);
    });

    testWidgets('the rows lay out as they draw', (tester) async {
      await pump(tester);

      for (var index = 0; index < 3; index += 1) {
        expect(_row(tester, index).size, const Size(300, 36));
      }
      expect(_row(tester, 1).top - _row(tester, 0).bottom, 12);
      expect(_list(tester).size, const Size(300, 36 * 3 + 12 * 2));
    });
  });

  group('Sortable itemTouchTargetSize: resolved', () {
    testWidgets('falls back to the floor and scales with the theme', (
      tester,
    ) async {
      Future<double> resolve(ThemeData theme, {double? size}) async {
        await tester.pumpWidget(
          material.MaterialApp(
            home: Theme(data: theme, child: const material.Placeholder()),
          ),
        );

        return resolveSortable(
          tester.element(find.byType(material.Placeholder)),
          sortableStyle: CoreSortableStyle(itemTouchTargetSize: size),
        ).itemTouchTargetSize;
      }

      expect(await resolve(const ThemeData()), CoreTouchTarget.minimum);
      expect(await resolve(const ThemeData(), size: 48), 48);
      expect(
        await resolve(const ThemeData(scaling: 2)),
        CoreTouchTarget.minimum * 2,
      );
      expect(await resolve(const ThemeData(scaling: 2), size: 30), 60);
    });

    testWidgets('a scaled floor reaches as far as the scale', (tester) async {
      // 12-tall rows, 48 apart at scaling 2; the floor is 48 — 18 each way.
      final log = await _pump(
        tester,
        rowSize: const Size(12, 12),
        spacing: 24,
        listWidth: 12,
        theme: const ThemeData(scaling: 2),
      );
      final row = _row(tester, 0);
      expect(_row(tester, 1).top - row.bottom, 48);

      await _longPressAt(tester, row.bottomCenter + const Offset(0, 17));
      expect(log.starts, [0]);

      await _longPressAt(tester, row.bottomCenter + const Offset(0, 19));
      expect(log.starts, [0]);
    });
  });
}

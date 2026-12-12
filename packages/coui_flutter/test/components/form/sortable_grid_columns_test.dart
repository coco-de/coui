// A `.grid` Sortable wraps its items onto rows. Without `columns` each item
// keeps its own width and a row takes as many as fit — the Web twin's
// `flex-wrap`. With `columns` the columns share the list's width evenly — the
// Web twin's `repeat(n, minmax(0, 1fr))` — so a thumbnail grid fills its rows
// edge to edge. These tests read the laid-out rects back.
import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;

const double _kWidth = 320;

Widget _app(Widget child, {double width = _kWidth}) => material.MaterialApp(
  home: material.Scaffold(
    body: material.Align(
      alignment: .topLeft,
      child: material.SizedBox(
        width: width,
        child: Theme(data: const ThemeData(), child: child),
      ),
    ),
  ),
);

Widget _tile(BuildContext context, int index, Widget handle, Widget? remove) =>
    material.SizedBox(height: 40, child: material.Text('T$index'));

Sortable _grid({int itemCount = 7, int? columns, CoreSortableAxis? axis}) =>
    Sortable(
      itemCount: itemCount,
      axis: axis ?? .grid,
      columns: columns,
      onReorder: (_, _) {},
      itemBuilder: _tile,
    );

/// A grid without columns whose items are [widths] wide — on rows with no
/// padding or border, so a row is exactly as wide as its item.
Sortable _sized(List<double> widths) => Sortable(
  itemCount: widths.length,
  axis: .grid,
  onReorder: (_, _) {},
  sortableStyle: const CoreSortableStyle(
    itemPadding: CoreEdgeInsets.zero,
    itemBorderWidth: 0,
  ),
  itemBuilder: (context, index, handle, remove) => material.SizedBox(
    width: widths[index],
    height: 40,
    child: material.Text('T$index'),
  ),
);

Rect _tileRect(WidgetTester tester, int index) => tester.getRect(
  find
      .ancestor(
        of: find.text('T$index'),
        matching: find.byType(material.AnimatedContainer),
      )
      .first,
);

void main() {
  group('Sortable grid columns', () {
    testWidgets('shares the width evenly across the columns', (tester) async {
      await tester.pumpWidget(_app(_grid(columns: 3)));

      final first = _tileRect(tester, 0);
      final second = _tileRect(tester, 1);
      final third = _tileRect(tester, 2);
      final gap = second.left - first.right;
      expect(gap, greaterThan(0));

      for (var i = 0; i < 7; i += 1) {
        expect(
          _tileRect(tester, i).width,
          moreOrLessEquals((_kWidth - gap * 2) / 3),
          reason: 'tile $i',
        );
      }
      // A full row ends flush with the list.
      expect(first.left, 0);
      expect(third.right, moreOrLessEquals(_kWidth));
    });

    testWidgets('starts a new row every column count', (tester) async {
      await tester.pumpWidget(_app(_grid(columns: 3)));

      final tops = [for (var i = 0; i < 7; i += 1) _tileRect(tester, i).top];
      expect(tops[1], tops[0]);
      expect(tops[2], tops[0]);
      expect(tops[3], greaterThan(_tileRect(tester, 0).bottom));
      expect(tops[4], tops[3]);
      expect(tops[5], tops[3]);
      expect(tops[6], greaterThan(_tileRect(tester, 3).bottom));
      // The fourth tile opens its row under the first.
      expect(_tileRect(tester, 3).left, _tileRect(tester, 0).left);
    });

    testWidgets('a single column is the whole width', (tester) async {
      await tester.pumpWidget(_app(_grid(itemCount: 2, columns: 1)));

      expect(_tileRect(tester, 0).width, moreOrLessEquals(_kWidth));
      expect(_tileRect(tester, 1).top, greaterThan(_tileRect(tester, 0).top));
    });

    testWidgets('a pointer drag reorders across a row', (tester) async {
      final calls = <(int, int)>[];
      await tester.pumpWidget(
        _app(
          Sortable(
            itemCount: 6,
            axis: .grid,
            columns: 3,
            onReorder: (from, to) => calls.add((from, to)),
            itemBuilder: _tile,
          ),
        ),
      );
      await tester.pump();

      final gesture = await tester.startGesture(_tileRect(tester, 0).center);
      await tester.pump(const Duration(milliseconds: 16));
      final travel = _tileRect(tester, 4).center - _tileRect(tester, 0).center;
      for (var step = 1; step <= 8; step += 1) {
        await gesture.moveTo(_tileRect(tester, 0).center + travel * (step / 8));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(calls, [(0, 4)]);
    });
  });

  group('Sortable grid without columns (the default)', () {
    testWidgets('keeps each item its own width, a row taking as many as fit', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_sized([90, 90, 90, 90, 90, 90, 90])));

      // Three 90-wide items and their two gaps fit the 320 list; the fourth
      // opens the next row under the first.
      final first = _tileRect(tester, 0);
      final second = _tileRect(tester, 1);
      final gap = second.left - first.right;
      expect(gap, greaterThan(0));
      for (var i = 0; i < 7; i += 1) {
        expect(_tileRect(tester, i).width, moreOrLessEquals(90), reason: '$i');
      }
      expect(second.top, first.top);
      expect(_tileRect(tester, 2).top, first.top);
      expect(_tileRect(tester, 2).left, moreOrLessEquals(second.right + gap));
      expect(_tileRect(tester, 3).top, greaterThan(first.bottom));
      expect(_tileRect(tester, 3).left, first.left);
      expect(
        _tileRect(tester, 6).top,
        greaterThan(_tileRect(tester, 3).bottom),
      );
      // Nothing divides the width, so nothing measures it.
      expect(
        find.descendant(
          of: find.byType(Sortable),
          matching: find.byType(material.LayoutBuilder),
        ),
        findsNothing,
      );
    });

    testWidgets(
      'an item wider than the list is held to it, on a row of its own',
      (
        tester,
      ) async {
        await tester.pumpWidget(_app(_sized([400, 90])));

        expect(tester.takeException(), isNull);
        final wide = _tileRect(tester, 0);
        expect(wide.width, moreOrLessEquals(_kWidth));
        expect(_tileRect(tester, 1).top, greaterThan(wide.bottom));
        expect(_tileRect(tester, 1).width, moreOrLessEquals(90));
      },
    );

    testWidgets('defaults to no columns', (tester) async {
      final sortable = _grid();
      expect(sortable.columns, isNull);
      expect(sortable.copyWith(columns: 4).columns, 4);
      expect(sortable.copyWith(columns: 4).copyWith().columns, 4);
    });
  });

  group('Sortable columns elsewhere', () {
    testWidgets('a vertical list ignores them', (tester) async {
      await tester.pumpWidget(
        _app(_grid(itemCount: 3, columns: 3, axis: .vertical)),
      );

      expect(_tileRect(tester, 0).width, moreOrLessEquals(_kWidth));
      expect(_tileRect(tester, 1).top, greaterThan(_tileRect(tester, 0).top));
    });

    testWidgets('an unbounded width leaves the items their own width', (
      tester,
    ) async {
      await tester.pumpWidget(
        material.MaterialApp(
          home: material.Scaffold(
            body: Theme(
              data: const ThemeData(),
              child: material.SingleChildScrollView(
                scrollDirection: .horizontal,
                child: _grid(itemCount: 3, columns: 3),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_tileRect(tester, 0).width, lessThan(_kWidth / 3));
    });

    test('at least one column', () {
      expect(() => _grid(columns: 0), throwsAssertionError);
    });
  });
}

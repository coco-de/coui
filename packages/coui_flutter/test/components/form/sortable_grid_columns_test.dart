// A `.grid` Sortable wraps its items onto rows — but its row box takes the
// width it is given, so without `columns` a bounded Flutter grid stacks one
// item to a line (today's layout, kept). With `columns` the columns share the
// list's width evenly — the Web twin's `repeat(n, minmax(0, 1fr))` — so a
// thumbnail grid fills its rows edge to edge. These tests read the laid-out
// rects back.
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
    testWidgets("keeps today's layout: one item to a line", (tester) async {
      await tester.pumpWidget(_app(_grid(itemCount: 3)));

      // The row box takes the width it is given, so a bounded grid without
      // columns stacks — the layout `columns` exists to replace.
      for (var i = 0; i < 3; i += 1) {
        expect(_tileRect(tester, i).width, moreOrLessEquals(_kWidth));
      }
      expect(_tileRect(tester, 1).top, greaterThan(_tileRect(tester, 0).top));
      expect(
        find.descendant(
          of: find.byType(Sortable),
          matching: find.byType(material.LayoutBuilder),
        ),
        findsNothing,
      );
    });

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

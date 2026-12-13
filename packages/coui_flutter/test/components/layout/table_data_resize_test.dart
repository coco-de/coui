import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

/// Two columns, 200 and 100 wide, in a 1000-wide viewport: fitted, they are
/// drawn 666.67 and 333.33 wide. Only the first one can be dragged. A third
/// column, also 100 wide, makes them 500, 250 and 250.
const _viewport = 1000.0;
const double _firstFitted = _viewport * 200 / 300;

void main() {
  const grip = Key('column_resizer_0');
  const line = Key('column_resizer_line');

  Future<void> open(
    WidgetTester tester, {
    TextDirection direction = TextDirection.ltr,
    double width = _viewport,
    bool fill = true,
    bool enable = true,
    bool lastResizable = false,
    int columns = 2,
    TableResizeController? controller,
    void Function(int index, double width)? onResized,
    ValueChanged<TableSortState<String>>? onSort,
  }) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      CoUIApp(
        theme: const ThemeData(),
        home: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              height: 400,
              child: Table.data<int, String>(
                items: const [1, 2],
                expandColumnsToFill: fill,
                enableColumnResize: enable,
                resizeController: controller,
                onColumnResized: onResized,
                sortState: const TableSortState<String>(),
                onSortChanged: onSort,
                columns: [
                  TableColumnDef<int, String>(
                    id: 'first',
                    headerText: 'First',
                    width: 200,
                    sortable: true,
                    sortField: 'first',
                    resizable: true,
                    minWidth: 100,
                    cellBuilder: (_, item) => Text('first $item'),
                  ),
                  if (columns > 1)
                    TableColumnDef<int, String>(
                      id: 'second',
                      headerText: 'Second',
                      width: 100,
                      resizable: columns > 2 || lastResizable,
                      cellBuilder: (_, item) => Text('second $item'),
                    ),
                  if (columns > 2)
                    TableColumnDef<int, String>(
                      id: 'third',
                      headerText: 'Third',
                      width: 100,
                      resizable: lastResizable,
                      cellBuilder: (_, item) => Text('third $item'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Drags by [dx] measured from where the drag is recognised, so the touch
  /// slop does not eat into the distance.
  Future<void> dragBy(
    WidgetTester tester,
    double dx, {
    Key edge = grip,
  }) async {
    final pointer = await tester.startGesture(
      tester.getCenter(find.byKey(edge)),
    );
    await pointer.moveBy(Offset(dx.sign * 30, 0));
    await tester.pump();
    await pointer.moveBy(Offset(dx, 0));
    await tester.pump();
    await pointer.up();
    await tester.pumpAndSettle();
  }

  Finder table() => find.byType(TableDataView<int, String>);

  /// How wide the first column is, read off its drag edge. The edge is at the
  /// column's trailing side, so a right-to-left grid measures from the right.
  double firstWidth(WidgetTester tester, {bool rtl = false}) {
    final edge = tester.getRect(find.byKey(grip));
    return rtl ? _viewport - edge.left : edge.right;
  }

  /// Where column [index]'s trailing edge is, from the grid's leading side.
  double edgeOf(WidgetTester tester, int index) =>
      tester.getRect(find.byKey(Key('column_resizer_$index'))).right;

  double gridWidth(WidgetTester tester) => tester
      .getSize(
        find
            .descendant(of: table(), matching: find.byType(CustomScrollView))
            .first,
      )
      .width;

  Color lineColor(WidgetTester tester) =>
      tester.widget<ColoredBox>(find.byKey(line)).color;

  group('in a fitted grid', () {
    testWidgets('the boundary follows the pointer and the grid stays full', (
      tester,
    ) async {
      await open(tester);
      expect(firstWidth(tester), closeTo(_firstFitted, 0.5));

      await dragBy(tester, -300);
      expect(firstWidth(tester), closeTo(_firstFitted - 300, 0.5));
      expect(gridWidth(tester), _viewport);
      // The second column took the room instead of leaving a gap.
      expect(
        tester.getTopLeft(find.text('Second')).dx,
        closeTo(_firstFitted - 300 + 8, 0.5),
      );

      await dragBy(tester, 100);
      expect(firstWidth(tester), closeTo(_firstFitted - 200, 0.5));
      expect(gridWidth(tester), _viewport);
    });

    testWidgets('a column stops at its minimum and at what the rest need', (
      tester,
    ) async {
      await open(tester);
      await dragBy(tester, -2000);
      expect(firstWidth(tester), 100);

      await dragBy(tester, 2000);
      // The second column is squeezed to the default minimum of 50, no more.
      expect(firstWidth(tester), _viewport - 50);
      expect(gridWidth(tester), _viewport);
    });

    testWidgets('the final column has no edge to drag', (tester) async {
      await open(tester, lastResizable: true);
      expect(find.byKey(grip), findsOneWidget);
      expect(find.byKey(const Key('column_resizer_1')), findsNothing);
    });

    testWidgets('a lone column fills the grid and has no edge', (tester) async {
      await open(tester, columns: 1);
      expect(find.byKey(grip), findsNothing);
    });

    testWidgets('a width kept from a wider viewport gives way together', (
      tester,
    ) async {
      final controller = TableResizeController(columnWidths: {0: 900});
      await open(tester, width: 400, controller: controller);
      // 400 wide leaves 350 once the second column has its minimum of 50.
      expect(firstWidth(tester), 350);
      expect(gridWidth(tester), 400);
      // What was kept is not overwritten by showing it smaller.
      expect(controller.columnWidths[0], 900);
    });

    testWidgets('a middle column moves only its own edge and the last one', (
      tester,
    ) async {
      await open(tester, columns: 3);
      expect(edgeOf(tester, 0), closeTo(500, 0.5));
      expect(edgeOf(tester, 1), closeTo(750, 0.5));

      await dragBy(tester, 100, edge: const Key('column_resizer_1'));
      // The column before it did not move, the edge went where the pointer
      // went, and the last column gave up the same distance.
      expect(edgeOf(tester, 0), closeTo(500, 0.5));
      expect(edgeOf(tester, 1), closeTo(850, 0.5));
      expect(gridWidth(tester), _viewport);
      expect(find.byKey(const Key('column_resizer_2')), findsNothing);
    });

    testWidgets('the first column leaves the one after it its width', (
      tester,
    ) async {
      await open(tester, columns: 3);
      await dragBy(tester, -100);
      expect(edgeOf(tester, 0), closeTo(400, 0.5));
      // The middle column kept its 250 and only moved over.
      expect(edgeOf(tester, 1), closeTo(650, 0.5));
      expect(gridWidth(tester), _viewport);

      // Pulled as far as it goes it stops where the last column is at its
      // lowest, not where the middle one would have to give way.
      await dragBy(tester, 2000);
      expect(edgeOf(tester, 0), closeTo(_viewport - 250 - 50, 0.5));
      expect(edgeOf(tester, 1), closeTo(_viewport - 50, 0.5));
    });

    testWidgets('right to left: the edge is on the left and a drag follows', (
      tester,
    ) async {
      await open(tester, direction: TextDirection.rtl);
      expect(firstWidth(tester, rtl: true), closeTo(_firstFitted, 0.5));
      // The first column sits at the right, so its edge is its left side.
      expect(
        tester.getRect(find.byKey(grip)).left,
        closeTo(_viewport - _firstFitted, 0.5),
      );

      await dragBy(tester, -100);
      expect(firstWidth(tester, rtl: true), closeTo(_firstFitted + 100, 0.5));

      await dragBy(tester, 250);
      expect(firstWidth(tester, rtl: true), closeTo(_firstFitted - 150, 0.5));
      expect(gridWidth(tester), _viewport);
    });
  });

  group('in a grid that scrolls', () {
    testWidgets('only the dragged column changes and the grid grows', (
      tester,
    ) async {
      final resized = <(int, double)>[];
      await open(
        tester,
        fill: false,
        onResized: (index, width) => resized.add((index, width)),
      );
      expect(firstWidth(tester), 200);
      expect(gridWidth(tester), 300);

      await dragBy(tester, 100);
      expect(firstWidth(tester), 300);
      expect(gridWidth(tester), 400);
      expect(resized.last, (0, 300.0));
      // Nothing takes up the slack here: the grid scrolls instead.
      expect(tester.getTopLeft(find.text('Second')).dx, closeTo(300 + 8, 0.5));
    });

    testWidgets('the final column can be dragged too', (tester) async {
      await open(tester, fill: false, lastResizable: true);
      expect(find.byKey(const Key('column_resizer_1')), findsOneWidget);
    });
  });

  group('the drag edge', () {
    testWidgets('is drawn only while hovered or dragged', (tester) async {
      await open(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await tester.pump();
      expect(lineColor(tester), const Color(0x00000000));

      await mouse.moveTo(tester.getCenter(find.byKey(grip)));
      await tester.pump();
      final shown = lineColor(tester);
      expect(shown, isNot(const Color(0x00000000)));
      expect(
        tester.getSize(find.byKey(line)).width,
        lessThanOrEqualTo(8),
      );

      await mouse.down(tester.getCenter(find.byKey(grip)));
      await mouse.moveBy(const Offset(-30, 0));
      await tester.pump();
      await mouse.moveBy(const Offset(-20, 0));
      await tester.pump();
      expect(lineColor(tester), isNot(const Color(0x00000000)));
      await mouse.up();

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(lineColor(tester), const Color(0x00000000));
    });

    testWidgets('does not take over the header: a tap still sorts', (
      tester,
    ) async {
      final sorts = <TableSortState<String>>[];
      await open(tester, onSort: sorts.add);
      await dragBy(tester, -100);
      expect(sorts, isEmpty);

      await tester.tap(find.text('First'));
      await tester.pumpAndSettle();
      expect(sorts, hasLength(1));
    });

    testWidgets('is absent unless the table turns resizing on', (tester) async {
      await open(tester, enable: false);
      expect(find.byKey(grip), findsNothing);
    });
  });

  group('reporting', () {
    testWidgets('reports each new width and keeps the controller in step', (
      tester,
    ) async {
      final controller = TableResizeController(columnWidths: {0: 400});
      final resized = <(int, double)>[];
      await open(
        tester,
        controller: controller,
        onResized: (index, width) => resized.add((index, width)),
      );
      // The width handed in is where it starts, and the grid is still full.
      expect(firstWidth(tester), 400);
      expect(gridWidth(tester), _viewport);

      await dragBy(tester, 50);
      expect(resized, [(0, 450.0)]);
      expect(controller.columnWidths[0], 450);

      await dragBy(tester, 2000);
      expect(resized.last, (0, _viewport - 50));
      expect(resized, hasLength(2));

      // Already as wide as it can get: there is nothing new to report.
      await dragBy(tester, 100);
      expect(resized, hasLength(2));
    });
  });
}

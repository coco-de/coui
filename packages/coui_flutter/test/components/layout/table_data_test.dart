import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a fitted table keeps the final column visible with large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      CoUIApp(
        theme: const ThemeData(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: SizedBox(
              width: 700,
              child: Table.data<int, void>(
                items: const [1],
                expandColumnsToFill: true,
                columns: [
                  for (final label in ['Title', 'Description', 'Action'])
                    TableColumnDef(
                      headerText: label,
                      width: 230,
                      cellBuilder: (_, item) => Text('row $item'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Action').hitTestable(), findsOneWidget);
  });

  testWidgets('loading rows paint visible placeholders for each column', (
    tester,
  ) async {
    await tester.pumpWidget(
      CoUIApp(
        theme: const ThemeData(),
        home: Table.data<String, void>(
          items: const [],
          isLoading: true,
          columns: [
            TableColumnDef(
              headerText: 'Value',
              width: 100,
              cellBuilder: (_, item) => Text(item),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    final placeholder = find.byType(Skeleton).first;
    expect(tester.getSize(placeholder).width, greaterThan(0));
    expect(tester.getSize(placeholder).height, greaterThan(0));
  });

  testWidgets('builds visible rows on demand and pins the column header', (
    tester,
  ) async {
    final built = <int>{};
    final rows = List.generate(100, (index) => index);
    await tester.pumpWidget(
      CoUIApp(
        theme: const ThemeData(),
        home: Table.data<int, String>(
          items: rows,
          columns: [
            TableColumnDef(
              headerText: 'Value',
              width: 160,
              cellBuilder: (_, item) {
                built.add(item);
                return Text('Row $item');
              },
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(built, contains(0));
    expect(built.length, lessThan(rows.length));
    final header = tester.getTopLeft(find.text('Value'));
    final scrollable = find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    final position = tester.state<ScrollableState>(scrollable).position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('Row 99'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Value')), header);
  });

  testWidgets('advances the sort cycle and selects IDs on the current page', (
    tester,
  ) async {
    var sort = const TableSortState<String>();
    var pageSelected = false;
    await tester.pumpWidget(
      CoUIApp(
        theme: const ThemeData(),
        home: StatefulBuilder(
          builder: (_, update) => Table.data<int, String>(
            items: const [3, 4],
            selectedItems: const {1, 3},
            showCheckboxColumn: true,
            onSelectId: (item) => item,
            onSelectAll: ({required selected}) => pageSelected = selected,
            columns: [
              TableColumnDef(
                headerText: 'Value',
                width: 160,
                sortable: true,
                sortField: 'value',
                cellBuilder: (_, item) => Text('$item'),
              ),
            ],
            sortState: sort,
            onSortChanged: (next) => update(() => sort = next),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final expected in [
      TableSortDirection.ascending,
      TableSortDirection.descending,
      TableSortDirection.none,
    ]) {
      await tester.tap(find.text('Value'));
      await tester.pumpAndSettle();
      expect(sort.direction, expected);
    }
    final checks = find.byType(Checkbox);
    expect(tester.widget<Checkbox>(checks.first).checked, isNull);
    expect(tester.widget<Checkbox>(checks.at(1)).checked, true);
    await tester.tap(checks.first);
    expect(pageSelected, true);
  });

  testWidgets('windowed pagination sends absolute page numbers', (
    tester,
  ) async {
    var page = 6;
    const keys = (
      first: Key('first'),
      previous: Key('previous'),
      current: Key('current'),
      next: Key('next'),
      last: Key('last'),
    );
    await tester.pumpWidget(
      CoUIApp(
        theme: const ThemeData(),
        home: Center(
          child: StatefulBuilder(
            builder: (_, update) => Pagination(
              page: page,
              totalPages: 12,
              maxPages: 3,
              windowed: true,
              controlKeys: keys,
              onPageChanged: (p) => update(() => page = p),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);
    expect(find.text('8'), findsNothing);
    for (final (key, target) in [
      (keys.next, 7),
      (keys.previous, 6),
      (keys.last, 12),
      (keys.first, 1),
    ]) {
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
      expect(page, target);
    }
  });
}

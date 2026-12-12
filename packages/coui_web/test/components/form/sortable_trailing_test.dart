// `trailing` follows the last row in the same flow without being one — the
// "add" tile at the end of a page grid. The server tests pin the markup the
// page gets: a direct child of the list after the rows, a list item still,
// but none of a row's classes, styles, index or handle. The browser tests
// drive the list's own engine, the way its drag sources do, to show the
// tile is never measured, never moved aside and never a place to land, and
// that it keeps its state as items come and go. `itemRunSpacing` is the
// grid's `row-gap`; the last group pins the markup of a list that sets
// neither, which is the markup it always had.
import 'package:coui_web/coui_web.dart';
import 'package:html/dom.dart' as html;
import 'package:jaspr_test/jaspr_test.dart';
import 'package:jaspr_test/server_test.dart' as server;

import '../../helpers/pump_with_theme.dart';

const _kTrailing = '[data-sortable-trailing]';

typedef _Layout = ({String name, CoreSortableAxis axis, int? columns});

const List<_Layout> _kLayouts = [
  (name: 'vertical', axis: .vertical, columns: null),
  (name: 'horizontal', axis: .horizontal, columns: null),
  (name: 'grid', axis: .grid, columns: null),
  (name: 'grid with columns', axis: .grid, columns: 3),
];

Component _sortable({
  int itemCount = 3,
  CoreSortableAxis axis = .grid,
  int? columns = 3,
  bool reorderable = true,
  bool handles = true,
  bool trailing = true,
  CoreSortableStyle? sortableStyle,
}) => Sortable(
  itemCount: itemCount,
  axis: axis,
  columns: columns,
  onReorder: reorderable ? (_, _) {} : null,
  sortableStyle: sortableStyle,
  itemBuilder: (index, handle, remove) => div([
    if (handles) handle,
    Component.text('Page $index'),
  ]),
  trailing: trailing ? const button([Component.text('Add page')]) : null,
);

Future<html.Element> _list(
  server.ServerTester tester,
  Component sortable, {
  ThemeData? theme,
}) async {
  tester.pumpComponent(CoUIWeb(theme: theme ?? .coui, child: sortable));
  final response = await tester.request('/');

  return response.document!.querySelector('[role="list"]')!;
}

/// The cells the list owns — `<style>` takes no part in the layout.
List<html.Element> _cellsOf(html.Element list) =>
    list.children.where((child) => child.localName != 'style').toList();

ThemeData _themeWith(CoreSortableStyle style) => ThemeData(
  coreComponentTheme: CoreComponentTheme(
    sortable: CoreSortableTheme(style: style),
  ),
);

/// What a list reported, in order.
final class _Log {
  final List<String> events = [];
}

/// Holds the add tile's own state, so a test can tell whether the list
/// kept it or built a new one.
class _AddTile extends StatefulComponent {
  const _AddTile();

  @override
  State<_AddTile> createState() => _AddTileState();
}

class _AddTileState extends State<_AddTile> {
  @override
  Component build(BuildContext context) =>
      const button([Component.text('Add page')]);
}

/// A list the test can grow, reorderable or not.
class _Harness extends StatefulComponent {
  const _Harness({
    required this.log,
    this.reorderable = true,
    this.columns,
    this.axis = CoreSortableContract.defaultAxis,
  });

  final _Log log;
  final bool reorderable;
  final int? columns;
  final CoreSortableAxis axis;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  int count = 3;

  void add() => setState(() => count += 1);

  @override
  Component build(BuildContext context) => Sortable(
    itemCount: count,
    axis: component.axis,
    columns: component.columns,
    onReorderStart: (index) => component.log.events.add('start $index'),
    onReorderEnd: (index) => component.log.events.add('end $index'),
    onReorder: component.reorderable
        ? (from, to) => component.log.events.add('reorder $from $to')
        : null,
    itemBuilder: (index, handle, remove) => div([
      Component.text('Page $index'),
    ]),
    trailing: const _AddTile(),
  );
}

_HarnessState _harness() =>
    (find.byType(_Harness).evaluate().single as StatefulElement).state
        as _HarnessState;

Finder get _trailingFinder => find.byComponentPredicate(
  (c) =>
      c is DomComponent &&
      (c.attributes?.containsKey('data-sortable-trailing') ?? false),
);

DomComponent _trailingElement() =>
    _trailingFinder.evaluate().single.component as DomComponent;

DragScopeController _controller() =>
    (find.byType(DragScope).evaluate().single.component as DragScope)
        .controller!;

/// Lays the three rows out as the browser would, 48 tall and 8 apart — the
/// tile after them would start at 168, and nothing measures it.
void _measure(DragScopeController controller) {
  for (var i = 0; i < 3; i++) {
    controller.registry.measureItem(
      CoreDragId('$i'),
      CoreDragRect(left: 0, top: i * 56.0, width: 300, height: 48),
    );
  }
}

Future<_Log> _pump(
  ComponentTester tester, {
  bool reorderable = true,
  int? columns,
  CoreSortableAxis axis = CoreSortableContract.defaultAxis,
}) async {
  final log = _Log();
  pumpWithTheme(
    tester,
    _Harness(
      log: log,
      reorderable: reorderable,
      columns: columns,
      axis: axis,
    ),
  );
  // The rows that placed no handle are found once the frame is done.
  await tester.pump();

  return log;
}

void main() {
  group('Sortable trailing markup (server)', () {
    for (final layout in _kLayouts) {
      for (final reorderable in [true, false]) {
        final kind = reorderable ? 'reorderable' : 'fixed';

        server.testServer(
          'a $kind ${layout.name} list puts it after the rows',
          (
            tester,
          ) async {
            final list = await _list(
              tester,
              _sortable(
                axis: layout.axis,
                columns: layout.columns,
                reorderable: reorderable,
              ),
            );
            final cells = _cellsOf(list);

            // A cell of the list itself, after the three rows.
            expect(cells, hasLength(4));
            final tile = cells.last;
            expect(tile.localName, 'div');
            expect(tile.attributes['role'], 'listitem');
            expect(tile.attributes['data-sortable-trailing'], '');
            // None of a row's chrome, position or keyboard stop.
            for (final name in [
              'class',
              'id',
              'data-index',
              'tabindex',
              'data-sortable-row',
            ]) {
              expect(tile.attributes.containsKey(name), isFalse, reason: name);
            }
            // A row centres what is shorter than the line, as the Flutter
            // twin's `Row` does; the other axes leave it a plain cell.
            expect(
              tile.attributes['style'],
              layout.axis == .horizontal ? 'align-self: center' : isNull,
            );
            // The caller's own content, as given.
            expect(tile.children.single.outerHtml, '<button>Add page</button>');
            // The rows before it are the rows, each at its own index — the
            // list item itself, or the one inside the drag source around it.
            for (final (index, cell) in cells.take(3).indexed) {
              final row = cell.attributes.containsKey('data-index')
                  ? cell
                  : cell.querySelector('[data-index]')!;
              expect(row.attributes['data-index'], '$index');
              expect(
                cell.attributes.containsKey('data-sortable-trailing'),
                isFalse,
              );
            }
            expect(list.querySelectorAll('[data-index]'), hasLength(3));
          },
        );
      }
    }

    server.testServer('the handles count the items only', (tester) async {
      final list = await _list(tester, _sortable());
      final handles = list.querySelectorAll('[data-sortable-handle]');

      expect(handles, hasLength(3));
      for (final (index, handle) in handles.indexed) {
        expect(
          handle.attributes['aria-label'],
          'Reorder item ${index + 1} of 3',
        );
      }
      expect(
        list.querySelector(_kTrailing)!.querySelector('[tabindex]'),
        isNull,
      );
    });

    server.testServer('a list without one renders no trailing element', (
      tester,
    ) async {
      final list = await _list(tester, _sortable(trailing: false));

      expect(list.querySelector(_kTrailing), isNull);
      expect(_cellsOf(list), hasLength(3));
    });
  });

  group('Sortable itemRunSpacing (server)', () {
    server.testServer('is the row gap of a grid, after the gap', (
      tester,
    ) async {
      const style = CoreSortableStyle(itemSpacing: 28, itemRunSpacing: 24);
      final wrapping = await _list(
        tester,
        _sortable(columns: null, sortableStyle: style),
      );
      expect(
        wrapping.attributes['style'],
        'gap: var(--coui-space-28); row-gap: var(--coui-space-24)',
      );

      final columned = await _list(tester, _sortable(sortableStyle: style));
      expect(
        columned.attributes['style'],
        'gap: var(--coui-space-28); row-gap: var(--coui-space-24); '
        'grid-template-columns: repeat(3, minmax(0, 1fr))',
      );
    });

    server.testServer('a grid that spaces its rows like its items adds none', (
      tester,
    ) async {
      final same = await _list(
        tester,
        _sortable(
          sortableStyle: const CoreSortableStyle(
            itemSpacing: 12,
            itemRunSpacing: 12,
          ),
        ),
      );
      expect(same.attributes['style'], isNot(contains('row-gap')));
      expect(same.attributes['style'], contains('gap: var(--coui-space-12)'));
    });

    for (final axis in const <CoreSortableAxis>[.vertical, .horizontal]) {
      server.testServer('a ${axis.name} list ignores it', (tester) async {
        final list = await _list(
          tester,
          _sortable(
            axis: axis,
            columns: null,
            sortableStyle: const CoreSortableStyle(itemRunSpacing: 24),
          ),
        );

        expect(list.attributes['style'], 'gap: var(--coui-space-8)');
      });
    }

    server.testServer('a theme sets it, and the instance wins', (tester) async {
      final theme = _themeWith(const CoreSortableStyle(itemRunSpacing: 24));

      final themed = await _list(
        tester,
        _sortable(columns: null),
        theme: theme,
      );
      expect(
        themed.attributes['style'],
        'gap: var(--coui-space-8); row-gap: var(--coui-space-24)',
      );

      final overridden = await _list(
        tester,
        _sortable(
          columns: null,
          sortableStyle: const CoreSortableStyle(itemRunSpacing: 16),
        ),
        theme: theme,
      );
      expect(
        overridden.attributes['style'],
        'gap: var(--coui-space-8); row-gap: var(--coui-space-16)',
      );
    });
  });

  group('Sortable without either (server, the default)', () {
    const expected = <String, ({String classes, String style})>{
      'vertical': (
        classes: 'flex flex-col w-full',
        style: 'gap: var(--coui-space-8)',
      ),
      'horizontal': (classes: 'flex w-full', style: 'gap: var(--coui-space-8)'),
      'grid': (
        classes: 'flex flex-wrap w-full',
        style: 'gap: var(--coui-space-8)',
      ),
      'grid with columns': (
        classes: 'grid w-full',
        style:
            'gap: var(--coui-space-8); '
            'grid-template-columns: repeat(3, minmax(0, 1fr))',
      ),
    };

    for (final layout in _kLayouts) {
      for (final reorderable in [true, false]) {
        final kind = reorderable ? 'reorderable' : 'fixed';

        server.testServer('a $kind ${layout.name} list renders as it always '
            'has', (tester) async {
          final list = await _list(
            tester,
            _sortable(
              axis: layout.axis,
              columns: layout.columns,
              reorderable: reorderable,
              trailing: false,
            ),
          );

          expect(list.attributes['class'], expected[layout.name]!.classes);
          expect(list.attributes['style'], expected[layout.name]!.style);
          expect(_cellsOf(list), hasLength(3));
          expect(list.querySelector(_kTrailing), isNull);
        });
      }
    }
  });

  group('Sortable trailing in the browser', () {
    testComponents('is never measured, never moved aside, never landed on', (
      tester,
    ) async {
      final log = await _pump(tester);
      final controller = _controller();
      _measure(controller);
      final resting = _trailingElement();

      controller.runtime
        ..pointerDown(
          const CoreDragId('0'),
          position: const CoreDragPoint(150, 24),
        )
        ..pointerMove(const CoreDragPoint(150, 30))
        // Over where the tile is, past the last row.
        ..pointerMove(const CoreDragPoint(150, 190));
      await tester.pump();

      // The rows open the gap; the tile stays as it was rendered at rest.
      expect(_trailingElement().styles, resting.styles);
      expect(_trailingElement().styles, isNull);
      // Only the rows are drag sources the engine can measure and move.
      expect(
        controller.registry.itemIds,
        unorderedEquals(const [
          CoreDragId('0'),
          CoreDragId('1'),
          CoreDragId('2'),
        ]),
      );

      controller.runtime.pointerUp();
      await tester.pump();
      // The commit frame's transition hold.
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(log.events, ['start 0', 'reorder 0 2', 'end 2']);
    });

    testComponents('is not a drag source, a keyboard stop or a press target', (
      tester,
    ) async {
      await _pump(tester);

      expect(
        find.ancestor(of: _trailingFinder, matching: find.byType(DragItem)),
        findsNothing,
      );
      final tile = _trailingElement();
      expect(tile.events, isNull);
      expect(tile.attributes?.containsKey('tabindex'), isFalse);
      // The rows without a handle became tab stops once the frame was
      // done; the tile did not.
      final rows = find
          .byComponentPredicate(
            (c) =>
                c is DomComponent &&
                (c.attributes?.containsKey('data-sortable-row') ?? false),
          )
          .evaluate();
      expect(rows, hasLength(3));
    });

    for (final reorderable in [true, false]) {
      final kind = reorderable ? 'reorderable' : 'fixed';

      testComponents('a $kind list keeps its state as items are added', (
        tester,
      ) async {
        await _pump(tester, reorderable: reorderable, columns: 3, axis: .grid);
        final before =
            (find.byType(_AddTile).evaluate().single as StatefulElement).state;

        _harness().add();
        await tester.pump();

        expect(
          (find.byType(_AddTile).evaluate().single as StatefulElement).state,
          same(before),
        );
        expect(find.text('Page 3'), findsOneComponent);
      });
    }
  });
}

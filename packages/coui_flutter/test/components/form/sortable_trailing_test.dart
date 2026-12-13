// `trailing` is what follows the last item in the same flow without being
// one of the items — the "add" tile at the end of a page grid. These tests
// read back where it is laid out on every axis, then drive the list with
// real pointers and keys to show it stays out of the reorder: never lifted,
// never moved aside, never a place to land, never a stop of the keyboard
// reorder, never counted. `itemRunSpacing` spaces a grid's rows apart on
// their own. The last group pins that a list setting neither lays out as it
// did before either existed.
import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;

const double _kWidth = 320;

/// A tile's row height — the list's default floor (its 40-tall content
/// sits inside it).
const double _kRow = CoreSortableStyle.defaultItemMinHeight;

/// The default gap between items, and between a grid's rows.
const double _kGap = CoreSortableStyle.defaultItemSpacing;

/// The width of one of three columns across [_kWidth].
const double _kColumn = (_kWidth - _kGap * 2) / 3;

const Key _kAdd = Key('add');

/// Collects the sentences spoken through the platform announcement channel.
List<String> _announcements() {
  final spoken = <String>[];

  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockDecodedMessageHandler<Object?>(
        SystemChannels.accessibility,
        (message) async {
          if (message case {
            'type': 'announce',
            'data': final Map<Object?, Object?> data,
          }) {
            spoken.add(data['message']! as String);
          }

          return null;
        },
      );
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );

  return spoken;
}

/// What the list and the tile after it reported, in order.
final class _Log {
  final List<String> events = [];
}

/// Pages with no handle — the whole page is the grab surface — that apply
/// their own reorders, and an "add" tile after the last one that adds a
/// page.
class _Pages extends StatefulWidget {
  const _Pages({
    required this.log,
    required this.count,
    required this.axis,
    required this.columns,
    required this.dragActivation,
    required this.trailing,
    required this.reorderable,
    required this.sortableStyle,
    this.handles = false,
    super.key,
  });

  final _Log log;
  final int count;
  final CoreSortableAxis axis;
  final int? columns;
  final CoreSortableDragActivation dragActivation;
  final bool trailing;
  final bool reorderable;
  final CoreSortableStyle? sortableStyle;

  /// Whether each page places its drag handle.
  final bool handles;

  @override
  State<_Pages> createState() => _PagesState();
}

class _PagesState extends State<_Pages> {
  late final List<String> pages = [
    for (var i = 0; i < widget.count; i += 1) 'P$i',
  ];

  void _add() {
    widget.log.events.add('add');
    setState(() => pages.add('P${pages.length}'));
  }

  @override
  Widget build(BuildContext context) => Sortable(
    itemCount: pages.length,
    axis: widget.axis,
    columns: widget.columns,
    dragActivation: widget.dragActivation,
    sortableStyle: widget.sortableStyle,
    onReorderStart: (index) => widget.log.events.add('start $index'),
    onReorderEnd: (index) => widget.log.events.add('end $index'),
    onReorder: widget.reorderable
        ? (from, to) {
            widget.log.events.add('reorder $from $to');
            setState(() => pages.insert(to, pages.removeAt(from)));
          }
        : null,
    itemBuilder: (context, index, dragHandle, removeButton) =>
        material.SizedBox(
          width: widget.axis == .horizontal ? 40 : null,
          height: 40,
          child: widget.handles
              ? material.Row(
                  children: [dragHandle, material.Text(pages[index])],
                )
              : material.Text(pages[index]),
        ),
    trailing: widget.trailing ? _AddTile(onAdd: _add) : null,
  );
}

/// The tile after the last page. Stateful and focusable, so a test can tell
/// whether the list kept it or built a new one.
class _AddTile extends StatefulWidget {
  const _AddTile({required this.onAdd});

  final void Function() onAdd;

  @override
  State<_AddTile> createState() => _AddTileState();
}

class _AddTileState extends State<_AddTile> {
  final FocusNode focusNode = FocusNode(debugLabel: 'Add');

  @override
  void dispose() {
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: focusNode,
    child: material.GestureDetector(
      key: _kAdd,
      behavior: material.HitTestBehavior.opaque,
      onTap: widget.onAdd,
      child: const material.SizedBox(
        height: _kRow,
        child: material.Text('Add'),
      ),
    ),
  );
}

Widget _app(Widget child, {ThemeData theme = const ThemeData()}) =>
    material.MaterialApp(
      home: Builder(
        builder: (context) => material.MediaQuery(
          data: material.MediaQuery.of(
            context,
          ).copyWith(supportsAnnounce: true),
          child: material.Scaffold(
            body: material.Align(
              alignment: .topLeft,
              child: material.SizedBox(
                width: _kWidth,
                child: Theme(data: theme, child: child),
              ),
            ),
          ),
        ),
      ),
    );

/// Pumps a fresh list — a page grid of three columns with a long press to
/// lift and the add tile after it, unless told otherwise.
Future<_Log> _pump(
  WidgetTester tester, {
  int count = 5,
  CoreSortableAxis axis = .grid,
  int? columns = 3,
  CoreSortableDragActivation dragActivation = .longPress,
  bool trailing = true,
  bool reorderable = true,
  bool handles = false,
  CoreSortableStyle? sortableStyle,
  ThemeData theme = const ThemeData(),
}) async {
  final log = _Log();
  await tester.pumpWidget(
    _app(
      _Pages(
        // A new list every pump, not the last one rebuilt.
        key: UniqueKey(),
        log: log,
        count: count,
        axis: axis,
        columns: columns,
        dragActivation: dragActivation,
        trailing: trailing,
        reorderable: reorderable,
        sortableStyle: sortableStyle,
        handles: handles,
      ),
      theme: theme,
    ),
  );
  // Rows measure themselves after the first frame, and a row with no
  // handle is found then too.
  await tester.pump();

  return log;
}

/// Where the page at [index] is laid out — its row's box.
Rect _pageRect(WidgetTester tester, int index) => tester.getRect(
  find
      .ancestor(
        of: find.text('P$index'),
        matching: find.byType(material.AnimatedContainer),
      )
      .first,
);

Rect _addRect(WidgetTester tester) => tester.getRect(find.byKey(_kAdd));

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

String? _focusedLabel() => FocusManager.instance.primaryFocus?.debugLabel;

/// The focus labels Tab visits, [count] presses in a row.
Future<List<String?>> _tabThrough(WidgetTester tester, int count) async {
  final visited = <String?>[];
  for (var i = 0; i < count; i += 1) {
    await _press(tester, LogicalKeyboardKey.tab);
    visited.add(_focusedLabel());
  }

  return visited;
}

/// Lifts the page at [from] with a long press and carries it to [to] a few
/// steps at a time, calling [onStep] after each, then lets go.
Future<void> _longPressDrag(
  WidgetTester tester, {
  required Offset from,
  required Offset to,
  void Function(int step)? onStep,
}) async {
  final gesture = await tester.startGesture(from);
  await tester.pump(CoreSortableContract.longPressDelay);
  const steps = 8;
  for (var step = 1; step <= steps; step += 1) {
    await gesture.moveTo(from + (to - from) * (step / steps));
    await tester.pump(const Duration(milliseconds: 16));
    onStep?.call(step);
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

/// What stands between the list's layout and [finder]'s widget, outermost
/// first.
List<Type> _slot(WidgetTester tester, Finder finder) {
  final chain = <Type>[];
  tester.element(finder).visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is Flex || widget is Wrap) return false;
    chain.add(widget.runtimeType);

    return true;
  });

  return chain.reversed.toList();
}

/// The children the list lays out along its axis.
List<Widget> _laidOut(WidgetTester tester) {
  final layout = find
      .descendant(
        of: find.byType(Sortable),
        matching: find.byWidgetPredicate(
          (widget) => widget is Flex || widget is Wrap,
        ),
      )
      .first;

  return switch (tester.widget(layout)) {
    final Flex flex => flex.children,
    final Wrap wrap => wrap.children,
    _ => const [],
  };
}

typedef _Layout = ({String name, CoreSortableAxis axis, int? columns});

const List<_Layout> _kLayouts = [
  (name: 'vertical', axis: .vertical, columns: null),
  (name: 'horizontal', axis: .horizontal, columns: null),
  (name: 'grid', axis: .grid, columns: null),
  (name: 'grid with columns', axis: .grid, columns: 3),
];

void main() {
  group('Sortable trailing — layout', () {
    for (final layout in _kLayouts) {
      testWidgets('a ${layout.name} list puts it where the next item goes', (
        tester,
      ) async {
        // Where a fourth page would be...
        await _pump(
          tester,
          count: 4,
          axis: layout.axis,
          columns: layout.columns,
          trailing: false,
        );
        final next = _pageRect(tester, 3);

        // ...is where the tile after three pages is.
        await _pump(
          tester,
          count: 3,
          axis: layout.axis,
          columns: layout.columns,
        );
        final add = _addRect(tester);

        if (layout.axis == .horizontal) {
          // A row centres what is shorter than the line — the item's box
          // fills the line, the tile keeps its own height.
          expect(add.left, moreOrLessEquals(next.left));
          expect(add.center.dy, moreOrLessEquals(next.center.dy));
        } else {
          expect(add.topLeft, offsetMoreOrLessEquals(next.topLeft));
          expect(add.height, next.height);
        }
        // The stack stretches it like a row, and a column gives it the
        // column's width; on the other axes it keeps its own.
        if (layout.axis == .vertical || layout.columns != null) {
          expect(add.width, moreOrLessEquals(next.width));
        }
        expect(_laidOut(tester), hasLength(4));
      });
    }

    testWidgets('wraps onto a new row the way an item does', (tester) async {
      await _pump(tester, count: 6);

      expect(
        _addRect(tester).topLeft,
        offsetMoreOrLessEquals(const Offset(0, (_kRow + _kGap) * 2)),
      );
      expect(_addRect(tester).width, moreOrLessEquals(_kColumn));
    });

    testWidgets('a list that cannot reorder lays it out the same way', (
      tester,
    ) async {
      await _pump(tester, reorderable: false);

      expect(
        _addRect(tester).topLeft,
        offsetMoreOrLessEquals(
          const Offset((_kColumn + _kGap) * 2, _kRow + _kGap),
        ),
      );
      expect(_addRect(tester).width, moreOrLessEquals(_kColumn));
    });

    testWidgets('goes in bare — none of the item chrome around it', (
      tester,
    ) async {
      // No row box, hover region or drag source: only the key that keeps
      // it in place, or the column it is given.
      await _pump(tester, count: 3, axis: .vertical, columns: null);
      expect(_slot(tester, find.byType(_AddTile)), [KeyedSubtree]);

      await _pump(tester);
      expect(_slot(tester, find.byType(_AddTile)), [SizedBox]);

      await _pump(tester, reorderable: false);
      expect(_slot(tester, find.byType(_AddTile)), [SizedBox]);
      // Nor the rows' text style.
      expect(
        DefaultTextStyle.of(tester.element(find.text('Add'))).style,
        DefaultTextStyle.of(tester.element(find.byType(Sortable))).style,
      );
    });

    testWidgets('keeps its state when the item count changes', (
      tester,
    ) async {
      for (final layout in _kLayouts) {
        final log = await _pump(
          tester,
          axis: layout.axis,
          columns: layout.columns,
          count: 2,
        );
        final before = tester.state<_AddTileState>(find.byType(_AddTile));
        before.focusNode.requestFocus();
        await tester.pump();

        await tester.tap(find.byKey(_kAdd));
        await tester.pumpAndSettle();

        expect(log.events, ['add'], reason: layout.name);
        expect(find.text('P2'), findsOneWidget, reason: layout.name);
        expect(
          tester.state<_AddTileState>(find.byType(_AddTile)),
          same(before),
          reason: layout.name,
        );
        expect(_focusedLabel(), 'Add', reason: layout.name);
      }
    });
  });

  group('Sortable trailing — out of the reorder', () {
    testWidgets('a long-press drag never moves it, and a drop on it lands on '
        'the nearest item', (tester) async {
      final log = await _pump(tester);
      final add = _addRect(tester);

      await _longPressDrag(
        tester,
        from: _pageRect(tester, 0).center,
        to: add.center,
        onStep: (step) => expect(_addRect(tester), add, reason: 'step $step'),
      );

      // The tile sits under the third page's cell and beside the fifth;
      // the third page's centre is the nearer, so that is where the drop
      // lands — not on the tile, which would be a sixth position.
      expect(log.events, ['start 0', 'reorder 0 2', 'end 2']);
      expect(_addRect(tester), add);
    });

    for (final axis in const <CoreSortableAxis>[.vertical, .horizontal]) {
      testWidgets('a ${axis.name} drop past the last item lands on it', (
        tester,
      ) async {
        final log = await _pump(tester, count: 3, axis: axis, columns: null);
        final add = _addRect(tester);
        final far = axis == .vertical
            ? add.bottomCenter + const Offset(0, -1)
            : add.centerRight + const Offset(-1, 0);

        await _longPressDrag(
          tester,
          from: _pageRect(tester, 0).center,
          to: far,
          onStep: (step) => expect(_addRect(tester), add, reason: 'step $step'),
        );

        expect(log.events, ['start 0', 'reorder 0 2', 'end 2']);
      });
    }

    testWidgets('a long press on it lifts nothing', (tester) async {
      final log = await _pump(tester);
      final add = _addRect(tester);

      final gesture = await tester.startGesture(add.center);
      await tester.pump(CoreSortableContract.longPressDelay * 2);
      await gesture.moveBy(const Offset(0, -(_kRow + _kGap)));
      await tester.pump(const Duration(milliseconds: 16));

      expect(log.events, isEmpty);
      expect(_addRect(tester), add);
      // Nothing floats a copy of it.
      expect(find.text('Add'), findsOneWidget);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(log.events, isEmpty);
    });

    testWidgets('a tap on it reaches it, and the new item goes before it', (
      tester,
    ) async {
      final log = await _pump(tester);

      await tester.tap(find.byKey(_kAdd));
      await tester.pumpAndSettle();

      expect(log.events, ['add']);
      expect(
        _pageRect(tester, 5).topLeft,
        offsetMoreOrLessEquals(
          const Offset((_kColumn + _kGap) * 2, _kRow + _kGap),
        ),
      );
      expect(
        _addRect(tester).topLeft,
        offsetMoreOrLessEquals(const Offset(0, (_kRow + _kGap) * 2)),
      );
    });
  });

  group('Sortable trailing — keyboard', () {
    testWidgets('the handles name their place among the items only', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        count: 3,
        axis: .vertical,
        columns: null,
        handles: true,
      );

      expect(find.bySemanticsLabel('Reorder item 1 of 3'), findsOneWidget);
      expect(find.bySemanticsLabel('Reorder item 3 of 3'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('of 4')), findsNothing);
      // The handles, then what the tile holds.
      expect(await _tabThrough(tester, 4), [
        'Sortable handle 0',
        'Sortable handle 1',
        'Sortable handle 2',
        'Add',
      ]);

      semantics.dispose();
    });

    testWidgets('Tab reaches it after the rows, as its own content', (
      tester,
    ) async {
      final log = await _pump(tester, count: 3, axis: .vertical, columns: null);

      expect(await _tabThrough(tester, 4), [
        'Sortable row 0',
        'Sortable row 1',
        'Sortable row 2',
        'Add',
      ]);

      // Its keys are its own: Space on it picks nothing up.
      await _press(tester, LogicalKeyboardKey.space);
      await _press(tester, LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(log.events, isEmpty);
    });

    testWidgets('End carries an item to the last item, counting items only', (
      tester,
    ) async {
      final spoken = _announcements();
      final log = await _pump(tester, count: 3, axis: .vertical, columns: null);

      await _press(tester, LogicalKeyboardKey.tab);
      await _press(tester, LogicalKeyboardKey.space);
      await _press(tester, LogicalKeyboardKey.end);
      await _press(tester, LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(log.events, ['start 0', 'reorder 0 2', 'end 2']);
      expect(spoken, hasLength(3));
      expect(spoken[0], contains('Picked up item 1 of 3'));
      expect(spoken[1], contains('Moved to position 3 of 3'));
      expect(spoken[2], contains('Dropped at position 3 of 3'));
      expect(_focusedLabel(), 'Sortable row 2');
    });

    testWidgets('an arrow past the last item stays on it', (tester) async {
      final spoken = _announcements();
      final log = await _pump(tester, count: 3, axis: .vertical, columns: null);

      await _tabThrough(tester, 3);
      expect(_focusedLabel(), 'Sortable row 2');
      await _press(tester, LogicalKeyboardKey.space);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      await _press(tester, LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(log.events, ['start 2', 'end 2']);
      expect(spoken, hasLength(2));
      expect(spoken.first, contains('Picked up item 3 of 3'));
      expect(spoken.last, contains('Dropped at position 3 of 3'));
    });

    testWidgets('a grid cell above the tile is a wall, not a way onto it', (
      tester,
    ) async {
      final spoken = _announcements();
      // Four pages in three columns: the tile is the second cell of the
      // second row, under the second page.
      final log = await _pump(tester, count: 4);
      expect(
        _addRect(tester).topLeft,
        offsetMoreOrLessEquals(const Offset(_kColumn + _kGap, _kRow + _kGap)),
      );

      await _tabThrough(tester, 2);
      expect(_focusedLabel(), 'Sortable row 1');
      await _press(tester, LogicalKeyboardKey.space);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      await _press(tester, LogicalKeyboardKey.end);
      await _press(tester, LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(log.events, ['start 1', 'reorder 1 3', 'end 3']);
      expect(spoken, hasLength(3));
      expect(spoken[0], contains('Picked up item 2 of 4'));
      expect(spoken[1], contains('Moved to position 4 of 4'));
      expect(spoken[2], contains('Dropped at position 4 of 4'));
    });
  });

  group('Sortable itemRunSpacing', () {
    testWidgets('spaces the rows of a grid apart on their own', (
      tester,
    ) async {
      await _pump(
        tester,
        count: 6,
        sortableStyle: const CoreSortableStyle(
          itemSpacing: 28,
          itemRunSpacing: 24,
        ),
      );

      final first = _pageRect(tester, 0);
      // Between the items of a row: the item spacing, and only it comes out
      // of the width the columns share.
      expect(_pageRect(tester, 1).left - first.right, moreOrLessEquals(28));
      expect(first.width, moreOrLessEquals((_kWidth - 28 * 2) / 3));
      // Between the rows: the run spacing.
      expect(_pageRect(tester, 3).top - first.bottom, moreOrLessEquals(24));
      // The tile after the last row keeps both.
      expect(_addRect(tester).top - _pageRect(tester, 3).bottom, 24);
      expect(_addRect(tester).left, 0);

      final wrap = tester.widget<Wrap>(find.byType(Wrap));
      expect(wrap.spacing, 28);
      expect(wrap.runSpacing, 24);
    });

    testWidgets('spaces the lines of a grid without columns', (tester) async {
      await _pump(
        tester,
        count: 12,
        columns: null,
        sortableStyle: const CoreSortableStyle(itemRunSpacing: 24),
      );

      // The items keep their own width, so a line takes as many as fit and
      // the next line starts the run spacing below.
      final first = _pageRect(tester, 0);
      final second = _pageRect(tester, 1);
      expect(second.top, first.top);
      expect(second.left - first.right, moreOrLessEquals(_kGap));
      final nextLine = [
        for (var i = 2; i < 12; i += 1) _pageRect(tester, i),
      ].firstWhere((rect) => rect.top > first.top);
      expect(nextLine.left, first.left);
      expect(nextLine.top - first.bottom, moreOrLessEquals(24));
      expect(tester.widget<Wrap>(find.byType(Wrap)).spacing, _kGap);
    });

    for (final axis in const <CoreSortableAxis>[.vertical, .horizontal]) {
      testWidgets('a ${axis.name} list ignores it', (tester) async {
        await _pump(
          tester,
          count: 3,
          axis: axis,
          columns: null,
          sortableStyle: const CoreSortableStyle(itemRunSpacing: 24),
        );

        final first = _pageRect(tester, 0);
        final second = _pageRect(tester, 1);
        expect(
          axis == .vertical
              ? second.top - first.bottom
              : second.left - first.right,
          moreOrLessEquals(_kGap),
        );
      });
    }

    testWidgets('a theme sets it, and the instance wins', (tester) async {
      const theme = ThemeData(
        coreComponentTheme: CoreComponentTheme(
          sortable: CoreSortableTheme(
            style: CoreSortableStyle(itemRunSpacing: 24),
          ),
        ),
      );
      await _pump(tester, count: 4, theme: theme);
      expect(
        _pageRect(tester, 3).top - _pageRect(tester, 0).bottom,
        moreOrLessEquals(24),
      );

      await _pump(
        tester,
        count: 4,
        theme: theme,
        sortableStyle: const CoreSortableStyle(itemRunSpacing: 16),
      );
      expect(
        _pageRect(tester, 3).top - _pageRect(tester, 0).bottom,
        moreOrLessEquals(16),
      );
    });

    testWidgets('scales with the theme like the item spacing', (tester) async {
      await _pump(
        tester,
        count: 4,
        theme: const ThemeData(scaling: 2),
        sortableStyle: const CoreSortableStyle(itemRunSpacing: 12),
      );

      expect(
        _pageRect(tester, 3).top - _pageRect(tester, 0).bottom,
        moreOrLessEquals(24),
      );
      expect(
        _pageRect(tester, 1).left - _pageRect(tester, 0).right,
        moreOrLessEquals(_kGap * 2),
      );
    });
  });

  group('Sortable without either (the default)', () {
    for (final reorderable in [true, false]) {
      final kind = reorderable ? 'reorderable' : 'fixed';

      testWidgets('a $kind vertical list lays out as it always has', (
        tester,
      ) async {
        await _pump(
          tester,
          count: 3,
          axis: .vertical,
          columns: null,
          trailing: false,
          reorderable: reorderable,
        );

        expect(tester.getSize(find.byType(Sortable)), const Size(320, 160));
        for (var i = 0; i < 3; i += 1) {
          expect(
            _pageRect(tester, i),
            Rect.fromLTWH(0, (_kRow + _kGap) * i, _kWidth, _kRow),
          );
        }
        expect(_laidOut(tester), hasLength(3));
        expect(find.byType(_AddTile), findsNothing);
      });

      testWidgets('a $kind grid lays out as it always has', (tester) async {
        await _pump(
          tester,
          trailing: false,
          reorderable: reorderable,
        );

        expect(tester.getSize(find.byType(Sortable)), const Size(320, 104));
        for (var i = 0; i < 5; i += 1) {
          final rect = _pageRect(tester, i);
          expect(rect.left, moreOrLessEquals((_kColumn + _kGap) * (i % 3)));
          expect(rect.top, (_kRow + _kGap) * (i ~/ 3));
          expect(rect.width, moreOrLessEquals(_kColumn));
        }
        expect(_laidOut(tester), hasLength(5));
        // One gap for both directions.
        final wrap = tester.widget<Wrap>(find.byType(Wrap));
        expect(wrap.runSpacing, wrap.spacing);
        expect(wrap.spacing, _kGap);
      });

      testWidgets('a $kind row and a wrapping grid add nothing either', (
        tester,
      ) async {
        await _pump(
          tester,
          count: 3,
          axis: .horizontal,
          columns: null,
          trailing: false,
          reorderable: reorderable,
        );
        expect(
          _pageRect(tester, 1).left - _pageRect(tester, 0).right,
          moreOrLessEquals(_kGap),
        );
        expect(_laidOut(tester), hasLength(3));

        await _pump(
          tester,
          count: 3,
          columns: null,
          trailing: false,
          reorderable: reorderable,
        );
        // Three items, each as wide as its label, share one line of the list.
        expect(tester.getSize(find.byType(Sortable)), const Size(320, _kRow));
        expect(_pageRect(tester, 2).top, _pageRect(tester, 0).top);
        expect(_laidOut(tester), hasLength(3));
        final wrap = tester.widget<Wrap>(find.byType(Wrap));
        expect(wrap.runSpacing, wrap.spacing);
      });
    }

    testWidgets('a list keeps trailing through copyWith', (tester) async {
      final sortable = Sortable(
        itemCount: 1,
        itemBuilder: (context, index, handle, remove) => handle,
      );
      expect(sortable.trailing, isNull);

      const tile = material.SizedBox(key: _kAdd);
      expect(sortable.copyWith(trailing: tile).trailing, same(tile));
      expect(
        sortable.copyWith(trailing: tile).copyWith().trailing,
        same(tile),
      );
      expect(
        sortable
            .copyWith(trailing: tile)
            .withStyle(const CoreSortableStyle(itemRunSpacing: 24))
            .trailing,
        same(tile),
      );
    });
  });
}

// An item builder that places no `dragHandle` leaves the keyboard nothing to
// focus — unless the row itself takes the handle's place. These tests press
// real keys on such rows and read back where focus goes (the row, then what
// the row holds, then the next row), the order the list committed, and the
// sentences a screen reader hears.
import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;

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

/// What the list and the rows' own content reported.
class _Log {
  final List<(int, int)> reorders = [];
  final List<String> events = [];
  final List<(String, LogicalKeyboardKey)> childKeys = [];
}

/// Rows with no handle, each holding a focusable child of its own, that
/// apply their own reorders.
class _Rows extends StatefulWidget {
  const _Rows({
    required this.log,
    this.handles = false,
    this.enabled = true,
    this.axis = CoreSortableContract.defaultAxis,
    this.columns,
  });

  final _Log log;

  /// Whether the item builder places the handle after all.
  final bool handles;
  final bool enabled;
  final CoreSortableAxis axis;
  final int? columns;

  @override
  State<_Rows> createState() => _RowsState();
}

class _RowsState extends State<_Rows> {
  final List<String> items = ['Alpha', 'Bravo', 'Charlie'];

  @override
  Widget build(BuildContext context) => Sortable(
    itemCount: items.length,
    axis: widget.axis,
    columns: widget.columns,
    enabled: widget.enabled,
    onReorderStart: (index) => widget.log.events.add('start $index'),
    onReorderEnd: (index) => widget.log.events.add('end $index'),
    onReorder: (from, to) {
      widget.log.reorders.add((from, to));
      widget.log.events.add('reorder $from $to');
      setState(() => items.insert(to, items.removeAt(from)));
    },
    itemBuilder: (context, index, dragHandle, removeButton) => material.Row(
      mainAxisSize: .min,
      children: [
        if (widget.handles) dragHandle,
        material.Text(items[index]),
        // Each copy of the content owns its node — the lifted copy a drag
        // floats is built from the same builder.
        Focus(
          debugLabel: 'Open ${items[index]}',
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent) {
              widget.log.childKeys.add((items[index], event.logicalKey));
            }

            return KeyEventResult.ignored;
          },
          child: const material.SizedBox(width: 24, height: 24),
        ),
      ],
    ),
  );
}

Future<_Log> _pump(
  WidgetTester tester, {
  bool handles = false,
  bool enabled = true,
}) async {
  final log = _Log();
  await tester.pumpWidget(_app(log, handles: handles, enabled: enabled));
  // Rows measure themselves after the first frame, and a row with no
  // handle is found then too.
  await tester.pump();

  return log;
}

Widget _app(
  _Log log, {
  bool handles = false,
  bool enabled = true,
  CoreSortableAxis axis = CoreSortableContract.defaultAxis,
  int? columns,
  double width = 300,
}) => material.MaterialApp(
  home: Builder(
    builder: (context) => material.MediaQuery(
      data: material.MediaQuery.of(context).copyWith(supportsAnnounce: true),
      child: material.Scaffold(
        body: material.SizedBox(
          width: width,
          child: Theme(
            data: const ThemeData(),
            child: _Rows(
              log: log,
              handles: handles,
              enabled: enabled,
              axis: axis,
              columns: columns,
            ),
          ),
        ),
      ),
    ),
  ),
);

List<String> _order(WidgetTester tester) =>
    tester.state<_RowsState>(find.byType(_Rows)).items.toList();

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

/// The focus rings drawn right now, by whether each is lit.
Iterable<FocusOutline> _litRings(WidgetTester tester) => tester
    .widgetList<FocusOutline>(find.byType(FocusOutline))
    .where((ring) => ring.focused);

void main() {
  group('Sortable row without a handle', () {
    testWidgets('is a tab stop ahead of the content it holds', (tester) async {
      await _pump(tester);

      expect(await _tabThrough(tester, 6), [
        'Sortable row 0',
        'Open Alpha',
        'Sortable row 1',
        'Open Bravo',
        'Sortable row 2',
        'Open Charlie',
      ]);

      // And back the same way.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await _press(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.pump();
      expect(_focusedLabel(), 'Sortable row 2');
    });

    testWidgets('lights its ring only while it holds focus itself', (
      tester,
    ) async {
      await _pump(tester);

      await _press(tester, LogicalKeyboardKey.tab);
      final lit = _litRings(tester).toList();
      expect(lit, hasLength(1));
      expect(
        find.ancestor(
          of: find.text('Alpha'),
          matching: find.byWidget(lit.single),
        ),
        findsOneWidget,
      );

      // Focus on the content inside the row is the content's to show.
      await _press(tester, LogicalKeyboardKey.tab);
      expect(_focusedLabel(), 'Open Alpha');
      expect(_litRings(tester), isEmpty);
    });

    testWidgets('carries the hint that says how to move it', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester);

      final hint = CoUILocalizations.of(
        tester.element(find.byType(Sortable)),
      ).sortableHandleHint;
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.hint == hint,
        ),
        findsNWidgets(3),
      );

      semantics.dispose();
    });

    testWidgets('Space, two arrows, Space moves the item two places', (
      tester,
    ) async {
      final spoken = _announcements();
      final log = await _pump(tester);

      await _press(tester, LogicalKeyboardKey.tab);
      await _press(tester, LogicalKeyboardKey.space);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      await _press(tester, LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(log.reorders, [(0, 2)]);
      expect(_order(tester), ['Bravo', 'Charlie', 'Alpha']);
      expect(log.events, ['start 0', 'reorder 0 2', 'end 2']);
      expect(spoken.first, contains('Picked up item 1 of 3'));
      expect(spoken.last, contains('Dropped at position 3 of 3'));
      // The item moved, so focus follows it to the row it now is.
      expect(_focusedLabel(), 'Sortable row 2');
      // The content inside the row saw none of it.
      expect(log.childKeys, isEmpty);
    });

    testWidgets('Escape puts the item back where it was', (tester) async {
      final spoken = _announcements();
      final log = await _pump(tester);

      await _press(tester, LogicalKeyboardKey.tab);
      await _press(tester, LogicalKeyboardKey.enter);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      await _press(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(log.reorders, isEmpty);
      expect(_order(tester), ['Alpha', 'Bravo', 'Charlie']);
      expect(log.events, ['start 0', 'end 0']);
      expect(spoken.last, contains('Returned to position 1 of 3'));
      expect(_focusedLabel(), 'Sortable row 0');
    });

    testWidgets('leaves the keys pressed on its content to the content', (
      tester,
    ) async {
      final log = await _pump(tester);

      await _tabThrough(tester, 2);
      expect(_focusedLabel(), 'Open Alpha');
      await _press(tester, LogicalKeyboardKey.space);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();

      expect(log.childKeys, [
        ('Alpha', LogicalKeyboardKey.space),
        ('Alpha', LogicalKeyboardKey.arrowDown),
      ]);
      expect(log.events, isEmpty);
      expect(_order(tester), ['Alpha', 'Bravo', 'Charlie']);
    });

    testWidgets('a carried item is put back when focus leaves its row', (
      tester,
    ) async {
      final log = await _pump(tester);

      await _press(tester, LogicalKeyboardKey.tab);
      await _press(tester, LogicalKeyboardKey.space);
      await _press(tester, LogicalKeyboardKey.arrowDown);
      // Into the row's own content: the next arrow would no longer reach it.
      await _press(tester, LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(_focusedLabel(), 'Open Alpha');
      expect(log.events, ['start 0', 'end 0']);
      expect(log.reorders, isEmpty);
    });

    testWidgets('steps a row of columns by the column count', (tester) async {
      final log = _Log();
      await tester.pumpWidget(
        _app(log, axis: .grid, columns: 3, width: 600),
      );
      await tester.pump();

      await _press(tester, LogicalKeyboardKey.tab);
      await _press(tester, LogicalKeyboardKey.space);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _press(tester, LogicalKeyboardKey.arrowRight);
      await _press(tester, LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(log.reorders, [(0, 2)]);
    });

    testWidgets('a disabled list offers no row to focus', (tester) async {
      await _pump(tester, enabled: false);

      final visited = await _tabThrough(tester, 3);
      expect(visited, isNot(contains(startsWith('Sortable'))));
    });
  });

  group('Sortable row with a handle (the default)', () {
    testWidgets('stays out of the tab order — the handle is the stop', (
      tester,
    ) async {
      await _pump(tester, handles: true);

      final visited = await _tabThrough(tester, 6);
      expect(visited, [
        'Sortable handle 0',
        'Open Alpha',
        'Sortable handle 1',
        'Open Bravo',
        'Sortable handle 2',
        'Open Charlie',
      ]);
      // Nor does the list wrap a row it leaves to the handle.
      expect(
        find.descendant(
          of: find.byType(Sortable),
          matching: find.byType(FocusTraversalGroup),
        ),
        findsNothing,
      );
    });

    testWidgets('takes the keyboard once its handle is taken away', (
      tester,
    ) async {
      final log = _Log();
      await tester.pumpWidget(_app(log, handles: true));
      await tester.pump();
      await tester.pumpWidget(_app(log));
      await tester.pump();

      await _press(tester, LogicalKeyboardKey.tab);
      expect(_focusedLabel(), 'Sortable row 0');

      // And gives it back to the handle when the handle returns.
      await tester.pumpWidget(_app(log, handles: true));
      await tester.pump();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      await _press(tester, LogicalKeyboardKey.tab);
      expect(_focusedLabel(), 'Sortable handle 0');
    });
  });
}

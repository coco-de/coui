// `dragActivation: .longPress` is what lets a row without a handle be the
// grab surface: a short tap has to reach the row's content, a swipe has to
// reach the scroll view around it, and only a press that rests picks the
// item up — after which the same finger carries it. These tests press real
// pointers and replay the long-press table the Core contract and the Web
// tracker replay too, so the three cannot disagree on when an item lifts.
import 'dart:convert';
import 'dart:io';

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/gestures.dart'
    show
        PointerDeviceKind,
        kLongPressTimeout,
        kPrecisePointerHitSlop,
        kTouchSlop;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;

/// The long-press table shared with Core and the Web press tracker.
const String _kVectorsPath =
    '../coui_core/test/fixtures/sortable_long_press_vectors.json';

/// What a list reported, in the order it reported it.
class _Log {
  final List<int> starts = [];
  final List<int> ends = [];
  final List<(int, int)> reorders = [];
  final List<String> taps = [];
  final List<String> events = [];
}

/// A list of tiles with no handle — the whole tile is the grab surface —
/// that applies its own reorders, so a test reads the order it committed.
/// Laid along [CoreSortableAxis.horizontal] the tiles are a row of swatches.
class _Tiles extends StatefulWidget {
  const _Tiles({
    required this.log,
    this.dragActivation = CoreSortableDragActivation.longPress,
    this.axis = CoreSortableContract.defaultAxis,
  });

  final _Log log;
  final CoreSortableDragActivation dragActivation;
  final CoreSortableAxis axis;

  @override
  State<_Tiles> createState() => _TilesState();
}

class _TilesState extends State<_Tiles> {
  final List<String> items = ['A', 'B', 'C', 'D', 'E', 'F'];

  @override
  Widget build(BuildContext context) => Sortable(
    axis: widget.axis,
    itemCount: items.length,
    dragActivation: widget.dragActivation,
    onReorderStart: (index) {
      widget.log.starts.add(index);
      widget.log.events.add('start $index');
    },
    onReorderEnd: (index) {
      widget.log.ends.add(index);
      widget.log.events.add('end $index');
    },
    onReorder: (from, to) {
      widget.log.reorders.add((from, to));
      widget.log.events.add('reorder $from $to');
      setState(() => items.insert(to, items.removeAt(from)));
    },
    itemBuilder: (context, index, dragHandle, removeButton) =>
        material.GestureDetector(
          behavior: material.HitTestBehavior.opaque,
          onTap: () => widget.log.taps.add(items[index]),
          child: material.SizedBox(
            width: widget.axis == .horizontal ? 56 : null,
            height: 64,
            child: material.Text(items[index]),
          ),
        ),
  );
}

/// Hosts [child] — when it [scrolls], in a scroll view that runs along
/// [axis], narrower than a row of six swatches.
Widget _app(
  Widget child, {
  bool scrolls = false,
  CoreSortableAxis axis = CoreSortableContract.defaultAxis,
}) => material.MaterialApp(
  home: material.Scaffold(
    body: material.SizedBox(
      width: 300,
      height: scrolls ? 240 : 600,
      child: Theme(
        data: const ThemeData(),
        child: scrolls
            ? material.ListView(
                scrollDirection: axis == .horizontal ? .horizontal : .vertical,
                children: [child],
              )
            : material.Align(alignment: .topLeft, child: child),
      ),
    ),
  ),
);

Rect _tileRect(WidgetTester tester, String text) => tester.getRect(
  find
      .ancestor(
        of: find.text(text),
        matching: find.byType(material.AnimatedContainer),
      )
      .first,
);

List<String> _order(WidgetTester tester) =>
    tester.state<_TilesState>(find.byType(_Tiles)).items.toList();

Future<_Log> _pumpTiles(
  WidgetTester tester, {
  bool scrolls = false,
  CoreSortableDragActivation dragActivation =
      CoreSortableDragActivation.longPress,
  CoreSortableAxis axis = CoreSortableContract.defaultAxis,
}) async {
  final log = _Log();
  await tester.pumpWidget(
    _app(
      _Tiles(log: log, dragActivation: dragActivation, axis: axis),
      scrolls: scrolls,
      axis: axis,
    ),
  );
  // Rows measure themselves after the first frame, and a row without a
  // handle is found then too.
  await tester.pump();

  return log;
}

/// Carries the item under [gesture] down — or, [across], to the right — by
/// [distance], a few steps at a time, the way a finger travels.
Future<void> _travel(
  WidgetTester tester,
  TestGesture gesture,
  double distance, {
  bool across = false,
}) async {
  const steps = 8;
  final step = across
      ? Offset(distance / steps, 0)
      : Offset(0, distance / steps);
  for (var count = 0; count < steps; count += 1) {
    await gesture.moveBy(step);
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  group('Sortable dragActivation: longPress', () {
    test('rests as long as Flutter calls a long press, within its slops', () {
      expect(CoreSortableContract.longPressDelay, kLongPressTimeout);
      expect(CoreSortableContract.longPressTouchSlop, kTouchSlop);
      expect(CoreSortableContract.longPressMouseSlop, kPrecisePointerHitSlop);
    });

    final table =
        jsonDecode(File(_kVectorsPath).readAsStringSync())
            as Map<String, Object?>;
    final presses = (table['presses']! as List).cast<Map<String, Object?>>();
    for (final press in presses) {
      testWidgets('press: ${press['name']}', (tester) async {
        final log = await _pumpTiles(tester);
        final events = (press['events']! as List).cast<Map<String, Object?>>();
        final origin = _tileRect(tester, 'A').topLeft;
        Offset at(Map<String, Object?> event) =>
            origin +
            Offset(
              (event['x']! as num).toDouble(),
              (event['y']! as num).toDouble(),
            );

        final mouse = press['pointer'] == 'mouse';
        final gesture = await tester.createGesture(
          kind: mouse ? PointerDeviceKind.mouse : PointerDeviceKind.touch,
        );
        final down = events.first;
        if (mouse) await gesture.addPointer(location: at(down));
        var now = down['at']! as int;
        var held = true;
        await gesture.down(at(down));
        for (final event in events.skip(1)) {
          final when = event['at']! as int;
          await tester.pump(Duration(milliseconds: when - now));
          now = when;
          switch (event['kind']) {
            case 'move':
              await gesture.moveTo(at(event));
            case 'up':
              await gesture.up();
              held = false;
            case 'cancel':
              await gesture.cancel();
              held = false;
          }
        }
        await tester.pump(
          Duration(milliseconds: (press['until']! as int) - now),
        );

        expect(log.starts.isNotEmpty, press['lifts'], reason: '${log.events}');

        if (held) await gesture.up();
        if (mouse) await gesture.removePointer();
        await tester.pumpAndSettle();
      });
    }

    testWidgets('a short tap reaches the tile and lifts nothing', (
      tester,
    ) async {
      final log = await _pumpTiles(tester);

      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();

      expect(log.taps, ['B']);
      expect(log.starts, isEmpty);
      expect(log.reorders, isEmpty);
    });

    testWidgets('a long press lifts the tile and the same finger carries it', (
      tester,
    ) async {
      final log = await _pumpTiles(tester);
      final pitch = _tileRect(tester, 'B').top - _tileRect(tester, 'A').top;

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await tester.pump(CoreSortableContract.longPressDelay);
      expect(log.starts, [0], reason: 'lifted while the finger rests');

      await _travel(tester, gesture, pitch * 1.3);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(log.reorders, [(0, 1)]);
      expect(_order(tester), ['B', 'A', 'C', 'D', 'E', 'F']);
      // The caller hears the drop after the reorder it asked for, at the
      // position the item landed — and the tile was never tapped.
      expect(log.events, ['start 0', 'reorder 0 1', 'end 1']);
      expect(log.taps, isEmpty);
    });

    testWidgets('a tile let go where it lifted ends where it started', (
      tester,
    ) async {
      final log = await _pumpTiles(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('C')),
      );
      await tester.pump(CoreSortableContract.longPressDelay);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(log.events, ['start 2', 'end 2']);
      expect(log.taps, isEmpty);
    });

    testWidgets('a swipe scrolls the list around the tiles', (tester) async {
      final log = await _pumpTiles(tester, scrolls: true);
      final scrollable = tester.state<material.ScrollableState>(
        find.byType(material.Scrollable),
      );

      await tester.drag(find.text('B'), const Offset(0, -120));
      await tester.pumpAndSettle();

      expect(scrollable.position.pixels, greaterThan(0));
      expect(log.starts, isEmpty);
      expect(_order(tester), ['A', 'B', 'C', 'D', 'E', 'F']);
    });

    testWidgets('a long press inside a scroll view still starts the drag', (
      tester,
    ) async {
      final log = await _pumpTiles(tester, scrolls: true);
      final scrollable = tester.state<material.ScrollableState>(
        find.byType(material.Scrollable),
      );
      final pitch = _tileRect(tester, 'B').top - _tileRect(tester, 'A').top;

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await tester.pump(CoreSortableContract.longPressDelay);
      await _travel(tester, gesture, pitch * 1.3);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(log.reorders, [(0, 1)]);
      expect(scrollable.position.pixels, 0, reason: 'the drag, not a scroll');
    });

    testWidgets('a lifted tile can be put back by a cancelled pointer', (
      tester,
    ) async {
      final log = await _pumpTiles(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await tester.pump(CoreSortableContract.longPressDelay);
      await _travel(tester, gesture, 80);
      await gesture.cancel();
      await tester.pumpAndSettle();

      expect(log.events, ['start 0', 'end 0']);
      expect(_order(tester), ['A', 'B', 'C', 'D', 'E', 'F']);
    });
  });

  group('Sortable dragActivation: longPress, a row of swatches', () {
    // The other layout the issue names: one horizontal row of colour
    // swatches in a horizontal scroll view, reordered by a long press.
    testWidgets('a swipe scrolls the row around the swatches', (tester) async {
      final log = await _pumpTiles(tester, scrolls: true, axis: .horizontal);
      final scrollable = tester.state<material.ScrollableState>(
        find.byType(material.Scrollable),
      );

      await tester.drag(find.text('B'), const Offset(-120, 0));
      await tester.pumpAndSettle();

      expect(scrollable.position.pixels, greaterThan(0));
      expect(log.starts, isEmpty);
      expect(_order(tester), ['A', 'B', 'C', 'D', 'E', 'F']);
    });

    testWidgets('a long press carries a swatch along the row', (tester) async {
      final log = await _pumpTiles(tester, scrolls: true, axis: .horizontal);
      final scrollable = tester.state<material.ScrollableState>(
        find.byType(material.Scrollable),
      );
      final pitch = _tileRect(tester, 'B').left - _tileRect(tester, 'A').left;

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await tester.pump(CoreSortableContract.longPressDelay);
      expect(log.starts, [0], reason: 'lifted while the finger rests');

      await _travel(tester, gesture, pitch * 1.3, across: true);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(log.events, ['start 0', 'reorder 0 1', 'end 1']);
      expect(_order(tester), ['B', 'A', 'C', 'D', 'E', 'F']);
      expect(scrollable.position.pixels, 0, reason: 'the drag, not a scroll');
      expect(log.taps, isEmpty);
    });
  });

  group('Sortable dragActivation: immediate (the default)', () {
    test('is what a list gets unless told otherwise', () {
      final sortable = Sortable(
        itemCount: 1,
        itemBuilder: (context, index, dragHandle, removeButton) => dragHandle,
      );
      expect(sortable.dragActivation, CoreSortableDragActivation.immediate);
      expect(sortable.onReorderStart, isNull);
      expect(sortable.onReorderEnd, isNull);

      void start(int index) {}
      void end(int index) {}
      final copy = sortable.copyWith(
        dragActivation: .longPress,
        onReorderStart: start,
        onReorderEnd: end,
      );
      expect(copy.dragActivation, CoreSortableDragActivation.longPress);
      expect(copy.onReorderStart, start);
      expect(copy.onReorderEnd, end);
      // An empty copy keeps what it was given.
      expect(copy.copyWith().dragActivation, copy.dragActivation);
      expect(copy.copyWith().onReorderStart, start);
      expect(copy.copyWith().onReorderEnd, end);
    });

    testWidgets('a pressed tile lifts as soon as it moves', (tester) async {
      final log = await _pumpTiles(
        tester,
        dragActivation: CoreSortableContract.defaultDragActivation,
      );
      final pitch = _tileRect(tester, 'B').top - _tileRect(tester, 'A').top;

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await tester.pump(const Duration(milliseconds: 16));
      await _travel(tester, gesture, pitch * 1.3);
      expect(log.starts, [0], reason: 'no rest asked for');
      await gesture.up();
      await tester.pumpAndSettle();

      expect(log.reorders, [(0, 1)]);
    });
  });
}

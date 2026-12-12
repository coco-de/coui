// A Sortable whose `dragActivation` is `longPress` lifts an item only after a
// press has rested — Flutter judges the press with the framework's delayed
// drag recognizer, the Web with its own pointer-events tracker — so what the
// two have to agree on lives here as one delay, two slops and one predicate,
// pinned by a table the Flutter and Web tests replay too (see the table's own
// comment for what is in it). This file pins the Core half: the constants,
// the predicate, and that the table says what the rules say, so changing a
// constant fails here before it fails anywhere else.
import 'dart:convert';
import 'dart:io';

import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

/// The vector table shared with the Flutter Sortable test and the Web
/// press-tracker test.
const String kSortableLongPressVectorsPath =
    'test/fixtures/sortable_long_press_vectors.json';

double _n(Map<String, Object?> map, String key) =>
    (map[key]! as num).toDouble();

List<Map<String, Object?>> _listOf(Map<String, Object?> table, String key) =>
    (table[key]! as List).cast<Map<String, Object?>>();

/// Whether [press] lifts the item, read straight off the rules:
///
/// * the press starts at its `down` and lifts the item once the delay has
///   passed;
/// * it stops counting if, before then, the pointer is released or taken
///   (`up`, `cancel`) or drifts past the slop of its kind (`move`) — and it
///   does not come back if the pointer does;
/// * once the item is up, nothing that follows puts the lift back.
bool _liftsByTheRules(Map<String, Object?> press, {required int delayMs}) {
  final events = _listOf(press, 'events');
  final down = events.first;
  if (down['kind'] != 'down') return false;
  final mouse = press['pointer'] == 'mouse';
  final liftsAt = (down['at']! as int) + delayMs;
  if ((press['until']! as int) < liftsAt) return false;
  for (final event in events.skip(1)) {
    if ((event['at']! as int) >= liftsAt) break;
    switch (event['kind']) {
      case 'up' || 'cancel':
        return false;
      case 'move'
          when CoreSortableContract.exceedsLongPressSlop(
            mouse: mouse,
            originX: _n(down, 'x'),
            originY: _n(down, 'y'),
            x: _n(event, 'x'),
            y: _n(event, 'y'),
          ):
        return false;
    }
  }

  return true;
}

void main() {
  final table =
      jsonDecode(File(kSortableLongPressVectorsPath).readAsStringSync())
          as Map<String, Object?>;

  group('CoreSortableContract long press', () {
    test('rests for CoreDuration.slow — Flutter’s long-press hold', () {
      expect(
        CoreSortableContract.longPressDelay,
        const Duration(milliseconds: CoreDuration.slow),
      );
      expect(
        table['delayMs'],
        CoreSortableContract.longPressDelay.inMilliseconds,
      );
    });

    test('allows a touch kTouchSlop and a mouse kPrecisePointerHitSlop', () {
      expect(CoreSortableContract.longPressTouchSlop, 18);
      expect(CoreSortableContract.longPressMouseSlop, 1);
      expect(table['touchSlop'], CoreSortableContract.longPressTouchSlop);
      expect(table['mouseSlop'], CoreSortableContract.longPressMouseSlop);
    });

    test('keeps today’s pick-up unless told otherwise', () {
      expect(
        CoreSortableContract.defaultDragActivation,
        CoreSortableDragActivation.immediate,
      );
    });

    for (final drift in _listOf(table, 'drift')) {
      test('drift: ${drift['name']}', () {
        final origin = (drift['origin']! as List).cast<num>();
        final point = (drift['point']! as List).cast<num>();
        expect(
          CoreSortableContract.exceedsLongPressSlop(
            mouse: drift['pointer'] == 'mouse',
            originX: origin[0].toDouble(),
            originY: origin[1].toDouble(),
            x: point[0].toDouble(),
            y: point[1].toDouble(),
          ),
          drift['exceeds'],
        );
      });
    }

    for (final press in _listOf(table, 'presses')) {
      test('press: ${press['name']}', () {
        expect(
          _liftsByTheRules(press, delayMs: table['delayMs']! as int),
          press['lifts'],
        );
      });
    }

    test('the table covers both outcomes for both pointer kinds', () {
      final presses = _listOf(table, 'presses');
      for (final pointer in ['touch', 'mouse']) {
        final outcomes = {
          for (final press in presses)
            if (press['pointer'] == pointer) press['lifts'],
        };
        expect(outcomes, {true, false}, reason: pointer);
      }
    });
  });
}

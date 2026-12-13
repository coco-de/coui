// A long-press Sortable on the Web times the press itself — `SortablePress` —
// because the engine's own delayed activation lifts an item on the first
// move after the delay: a finger that rests would never lift anything, and
// one that travels first would lift the item halfway through a scroll. When
// a press lifts its item is the shared table's
// (`sortable_long_press_vectors.json`): the Core test pins it to the Core
// constants, the Flutter test replays it as real pointer events on the
// framework's delayed recognizer, and this file replays it on the tracker
// with a manual clock — so a change on one platform fails the others.
//
// The tracker's two verdicts become engine calls through `liftHeldItem` and
// `releaseHeldItem`, pinned here against a real engine. The DOM half — the
// listeners, `pointerType`, the cancelable touch events — needs a browser.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart';
import 'package:coui_web/src/components/form/sortable/sortable_press.dart';
import 'package:test/test.dart';

/// The long-press table shared with Core and the Flutter Sortable test.
const String _kVectorsPath =
    '../coui_core/test/fixtures/sortable_long_press_vectors.json';

/// A clock wound by hand: a timer fires when the clock is advanced to it, in
/// the order they fall due.
final class _ManualClock {
  int _now = 0;
  final List<_ManualTimer> _timers = [];

  /// The clock a [SortablePress] is given.
  Timer start(Duration delay, void Function() callback) {
    final timer = _ManualTimer(_now + delay.inMilliseconds, callback);
    _timers.add(timer);

    return timer;
  }

  /// How many timers are waiting to fire.
  int get pending => _timers.where((timer) => timer.isActive).length;

  void advanceTo(int target) {
    while (true) {
      final due =
          _timers
              .where((timer) => timer.isActive && timer.dueAt <= target)
              .toList()
            ..sort((left, right) => left.dueAt.compareTo(right.dueAt));
      if (due.isEmpty) break;
      _now = due.first.dueAt;
      due.first.fire();
    }
    _now = target;
  }
}

final class _ManualTimer implements Timer {
  _ManualTimer(this.dueAt, this._callback);

  final int dueAt;
  final void Function() _callback;
  bool _active = true;

  void fire() {
    _active = false;
    _callback();
  }

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;

  @override
  void cancel() => _active = false;
}

/// A press on a manual clock, and what it reported.
final class _Rig {
  _Rig({this.claims = true}) {
    press = SortablePress(
      onHeld: () {
        held += 1;

        return claims;
      },
      onDrift: () => drifts += 1,
      startTimer: clock.start,
    );
  }

  /// Whether the item claims the press — what `onHeld` answers.
  final bool claims;
  final clock = _ManualClock();
  late final SortablePress press;
  int held = 0;
  int drifts = 0;
}

double _n(Map<String, Object?> map, String key) =>
    (map[key]! as num).toDouble();

List<Map<String, Object?>> _listOf(Map<String, Object?> table, String key) =>
    (table[key]! as List).cast<Map<String, Object?>>();

const _kId = CoreDragId('0');
const _kOther = CoreDragId('1');
const _kOrigin = CoreDragPoint(60, 24);

/// An engine with two items, the first pressed with the long-press delay —
/// what the item's drag source does when a press lands on it.
({CoreDragRuntime runtime, List<CoreDragId> started}) _pressedEngine() {
  final started = <CoreDragId>[];
  final runtime = CoreDragRuntime(
    onDragStart: (event) => started.add(event.session.activeId),
  );
  runtime.registry
    ..registerItem(_kId)
    ..registerItem(_kOther)
    ..measureItem(
      _kId,
      const CoreDragRect(left: 0, top: 0, width: 300, height: 48),
    )
    ..measureItem(
      _kOther,
      const CoreDragRect(left: 0, top: 56, width: 300, height: 48),
    );
  runtime.pointerDown(
    _kId,
    position: _kOrigin,
    constraint: const CoreDragActivationConstraint(
      delay: CoreSortableContract.longPressDelay,
    ),
  );

  return (runtime: runtime, started: started);
}

void main() {
  final table =
      jsonDecode(File(_kVectorsPath).readAsStringSync())
          as Map<String, Object?>;

  group('SortablePress replays the shared table', () {
    for (final press in _listOf(table, 'presses')) {
      test('press: ${press['name']}', () {
        final rig = _Rig();
        final mouse = press['pointer'] == 'mouse';
        for (final event in _listOf(press, 'events')) {
          rig.clock.advanceTo(event['at']! as int);
          switch (event['kind']) {
            case 'down':
              rig.press.down(_n(event, 'x'), _n(event, 'y'), mouse: mouse);
            case 'move':
              rig.press.move(_n(event, 'x'), _n(event, 'y'));
            case 'up':
              rig.press.up();
            case 'cancel':
              rig.press.cancel();
          }
        }
        rig.clock.advanceTo(press['until']! as int);

        expect(rig.held, press['lifts'] == true ? 1 : 0);
      });
    }

    for (final drift in _listOf(table, 'drift')) {
      test('drift: ${drift['name']}', () {
        final rig = _Rig();
        final origin = (drift['origin']! as List).cast<num>();
        final point = (drift['point']! as List).cast<num>();
        rig.press
          ..down(
            origin[0].toDouble(),
            origin[1].toDouble(),
            mouse: drift['pointer'] == 'mouse',
          )
          ..move(point[0].toDouble(), point[1].toDouble());

        expect(rig.drifts, drift['exceeds'] == true ? 1 : 0);
        expect(rig.press.holding, drift['exceeds'] != true);
      });
    }
  });

  group('SortablePress', () {
    test('holds from the press until it lifts, then owns the release', () {
      final rig = _Rig();

      rig.press.down(0, 0, mouse: false);
      expect(rig.press.holding, isTrue);
      expect(rig.press.lifted, isFalse);

      rig.clock.advanceTo(CoreSortableContract.longPressDelay.inMilliseconds);
      expect(rig.held, 1);
      expect(rig.press.holding, isFalse);
      expect(rig.press.lifted, isTrue);

      // The same finger carries the item; moving no longer counts as drift.
      rig.press.move(200, 200);
      expect(rig.drifts, 0);

      // The release window outlasts the release, then lets the row go.
      rig.press.up();
      expect(rig.press.lifted, isTrue);
      rig.clock.advanceTo(
        CoreSortableContract.longPressDelay.inMilliseconds +
            kSortablePressReleaseWindow.inMilliseconds,
      );
      expect(rig.press.lifted, isFalse);
      expect(rig.clock.pending, 0);
    });

    test('a press the item never claimed lifts nothing', () {
      final rig = _Rig(claims: false);

      rig.press.down(0, 0, mouse: true);
      rig.clock.advanceTo(1000);

      expect(rig.held, 1);
      expect(rig.press.lifted, isFalse);
      // Its release is the page's.
      rig.press.up();
      expect(rig.clock.pending, 0);
    });

    test('a new press forgets the last one at once', () {
      final rig = _Rig();

      rig.press.down(0, 0, mouse: false);
      rig.clock.advanceTo(600);
      rig.press.cancel();
      expect(rig.press.lifted, isTrue);

      rig.press.down(0, 0, mouse: false);
      expect(rig.press.lifted, isFalse);
      expect(rig.press.holding, isTrue);
    });

    test('a drifted press reports once and stops listening', () {
      final rig = _Rig();

      rig.press
        ..down(0, 0, mouse: false)
        ..move(0, 30)
        ..move(0, 60);
      rig.clock.advanceTo(1000);

      expect(rig.drifts, 1);
      expect(rig.held, 0);
    });

    test('dispose stops the hold', () {
      final rig = _Rig();

      rig.press
        ..down(0, 0, mouse: false)
        ..dispose();
      rig.clock.advanceTo(1000);

      expect(rig.held, 0);
      expect(rig.clock.pending, 0);
    });
  });

  group('liftHeldItem', () {
    test('lifts the pending item where the press went down', () {
      final engine = _pressedEngine();

      expect(liftHeldItem(engine.runtime, _kId), isTrue);
      expect(engine.started, [_kId]);
      expect(engine.runtime.session!.pointer, _kOrigin);
    });

    test('finds an item the engine already lifted on a move', () {
      final engine = _pressedEngine();
      engine.runtime.pointerMove(
        _kOrigin,
        elapsed: CoreSortableContract.longPressDelay,
      );

      expect(liftHeldItem(engine.runtime, _kId), isTrue);
      expect(engine.started, [_kId], reason: 'lifted once');
    });

    test('lifts nothing the press did not land on', () {
      final engine = _pressedEngine();

      expect(liftHeldItem(engine.runtime, _kOther), isFalse);
      expect(engine.started, isEmpty);
      expect(liftHeldItem(CoreDragRuntime(), _kId), isFalse);
    });
  });

  group('releaseHeldItem', () {
    test('lets the pending item go without a word to anyone', () {
      final engine = _pressedEngine();

      releaseHeldItem(engine.runtime, _kId);
      expect(engine.runtime.isIdle, isTrue);

      // So the first move after the delay lifts nothing.
      engine.runtime.pointerMove(
        _kOrigin,
        elapsed: CoreSortableContract.longPressDelay,
      );
      expect(engine.started, isEmpty);
    });

    test('leaves a running drag and another item alone', () {
      final engine = _pressedEngine();

      releaseHeldItem(engine.runtime, _kOther);
      expect(engine.runtime.isIdle, isFalse);

      liftHeldItem(engine.runtime, _kId);
      releaseHeldItem(engine.runtime, _kId);
      expect(engine.runtime.session?.activeId, _kId);
    });
  });
}

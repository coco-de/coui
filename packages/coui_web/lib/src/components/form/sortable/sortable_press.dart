/// The press that lifts an item of a `Sortable` whose `dragActivation` is
/// `longPress`, on the Web.
///
/// The engine's own delayed activation (`CoreDragActivationConstraint`
/// with a `delay`) lifts an item on the first pointer move after the delay,
/// so a finger that rests and never moves would never lift anything, and a
/// finger that travels before the delay would lift the item the moment the
/// delay passed, in the middle of a scroll. Flutter's delayed drag
/// recognizer does neither: the item lifts when the delay is up, and a press
/// that travels past the slop first is not a press. This class is that
/// recognizer for the Web — it times the press and judges its drift with
/// the delay, the slops and the predicate `CoreSortableContract` states, and
/// the host turns its two verdicts into engine calls.
///
/// [SortablePress] decides; the host owns the DOM and the engine. It knows
/// nothing of events, pointer ids or elements, so the table the Core
/// contract and the Flutter Sortable replay
/// (`packages/coui_core/test/fixtures/sortable_long_press_vectors.json`)
/// replays against this class with a manual clock.
library;

import 'dart:async';

import 'package:coui_core/coui_core.dart';

/// Starts a one-shot timer — [Timer.new] in the browser, a manual clock in a
/// test.
typedef SortablePressTimer =
    Timer Function(Duration delay, void Function() callback);

/// How long after a lifted press ends the press still owns the release —
/// the touch-end, and a `contextmenu` a touchscreen sends as the finger
/// lifts. It only has to outlast the dispatch of that release.
const Duration kSortablePressReleaseWindow = Duration(
  milliseconds: CoreDuration.fast,
);

/// Tracks one press on a long-press `Sortable` item and says when it has
/// rested long enough to lift the item.
///
/// Feed it what the pointer does ([down], [move], [up], [cancel]). When the
/// press has rested for [CoreSortableContract.longPressDelay] it asks
/// [onHeld] to lift the item, once; when it drifts past the slop of its
/// kind first it calls [onDrift], once, and lets the press go.
class SortablePress {
  /// Creates a press tracker.
  SortablePress({
    required this.onHeld,
    required this.onDrift,
    SortablePressTimer? startTimer,
  }) : _startTimer = startTimer ?? Timer.new;

  /// The press has rested for the long-press delay: lift the item, and
  /// answer whether an item lifted — a press the item never claimed (one
  /// that landed off a handle the item narrows its grab to) lifts nothing.
  final bool Function() onHeld;

  /// The press travelled past the slop before the delay was up: it is a
  /// scroll or a drag of something else, and lifts nothing.
  final void Function() onDrift;

  final SortablePressTimer _startTimer;

  Timer? _hold;
  Timer? _release;
  double _originX = 0;
  double _originY = 0;
  bool _mouse = false;
  bool _lifted = false;

  /// Whether a press is resting and has not lifted its item yet.
  bool get holding => _hold != null;

  /// Whether the current press lifted its item — until the release window
  /// after the press ends, or the next [down].
  ///
  /// While it holds, the press owns the pointer: the page must not scroll
  /// under the item, and the release is not a tap.
  bool get lifted => _lifted;

  /// A primary pointer went down at ([x], [y]) — a mouse when [mouse].
  void down(double x, double y, {required bool mouse}) {
    _stop();
    _forget();
    _originX = x;
    _originY = y;
    _mouse = mouse;
    _hold = _startTimer(CoreSortableContract.longPressDelay, _handleHeld);
  }

  /// The pointer is at ([x], [y]).
  void move(double x, double y) {
    if (_hold == null) return;
    final drifted = CoreSortableContract.exceedsLongPressSlop(
      mouse: _mouse,
      originX: _originX,
      originY: _originY,
      x: x,
      y: y,
    );
    if (!drifted) return;
    _stop();
    onDrift();
  }

  /// The pointer was released.
  void up() => _end();

  /// The system took the pointer (`pointercancel`).
  void cancel() => _end();

  /// Stops every timer.
  void dispose() {
    _stop();
    _forget();
  }

  void _handleHeld() {
    _hold = null;
    _lifted = onHeld();
  }

  void _end() {
    _stop();
    if (!_lifted) return;
    _release?.cancel();
    _release = _startTimer(kSortablePressReleaseWindow, _forget);
  }

  void _stop() {
    _hold?.cancel();
    _hold = null;
  }

  void _forget() {
    _release?.cancel();
    _release = null;
    _lifted = false;
  }
}

/// Lifts the item [id] of [runtime] that a press has held for the
/// long-press delay, and answers whether it is up.
///
/// The press went down on the item and the item's drag source started a
/// pending session for it; with no move since, the engine is still waiting
/// for one. A move to where the press went down, stamped with the delay,
/// is the one it is waiting for — the item lifts where the finger rests,
/// as Flutter's delayed recognizer lifts it. The engine may have got
/// there first, on a move after the delay; the item is up all the same. A
/// press the item never claimed — one off the handle of an item that has
/// one — finds no session for it, and lifts nothing.
bool liftHeldItem(CoreDragRuntime runtime, CoreDragId id) {
  if (runtime.state case CoreDragPending(
    :final pendingId,
    :final origin,
  ) when pendingId == id) {
    runtime.pointerMove(origin, elapsed: CoreSortableContract.longPressDelay);
  }

  return runtime.session?.activeId == id;
}

/// Lets go of the item [id] of [runtime] that a press drifted away from
/// before the long-press delay was up.
///
/// The pending session would otherwise lift the item on the first move
/// after the delay — in the middle of the scroll the drift has become.
/// A session already running, or one for another item, is left alone.
void releaseHeldItem(CoreDragRuntime runtime, CoreDragId id) {
  if (runtime.state case CoreDragPending(
    :final pendingId,
  ) when pendingId == id) {
    runtime.cancel();
  }
}

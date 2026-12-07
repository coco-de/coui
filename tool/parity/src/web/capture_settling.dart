import 'dart:async';
import 'dart:js_interop';

import 'package:universal_web/web.dart' as web;

// Observation deadline, independent of product animation timing tokens.
const _kCaptureSettlingTimeout = Duration(seconds: 3);

/// Waits for actual finite document animations before an initial capture read.
///
/// Completion is followed by two animation frames and a fresh enumeration. One
/// deadline covers all completions and rescans. Cancellation rejects the wait;
/// paused, infinite, or non-document-timeline animations are not settled here.
/// This never changes animation state, styles, or an already cached sample.
Future<void> settleFiniteCaptureAnimations({
  Duration timeout = _kCaptureSettlingTimeout,
}) async {
  if (timeout <= Duration.zero) {
    throw ArgumentError.value(timeout, 'timeout', 'Must be positive');
  }
  final clock = Stopwatch()..start();

  Duration remaining() {
    final value = timeout - clock.elapsed;
    if (value <= Duration.zero) {
      throw TimeoutException('DOCS_CAPTURE_SETTLING_TIMED_OUT', timeout);
    }
    return value;
  }

  while (true) {
    final animations = _activeFiniteAnimations();
    if (animations.isNotEmpty) {
      await Future.wait(
        animations.map((animation) => animation.finished.toDart),
        eagerError: true,
      ).timeout(remaining());
    }
    await _twoFrames().timeout(remaining());
    if (_activeFiniteAnimations().isEmpty) return;
  }
}

List<web.Animation> _activeFiniteAnimations() {
  final active = <web.Animation>[];
  for (final animation in web.document.getAnimations().toDart) {
    final state = animation.playState;
    if (!animation.pending && (state == 'idle' || state == 'finished')) {
      continue;
    }
    if (state == 'paused' && !animation.pending ||
        !animation.playbackRate.isFinite ||
        animation.playbackRate == 0) {
      throw StateError('DOCS_CAPTURE_SETTLING_NONSETTLING_ANIMATION');
    }
    final effect = animation.effect;
    if (effect == null ||
        !identical(animation.timeline, web.document.timeline)) {
      throw StateError('DOCS_CAPTURE_SETTLING_UNSUPPORTED_TIMELINE');
    }
    final endTime = effect.getComputedTiming().endTime;
    if (!endTime.isA<JSNumber>() ||
        !(endTime as JSNumber).toDartDouble.isFinite) {
      throw StateError('DOCS_CAPTURE_SETTLING_NONFINITE_ANIMATION');
    }
    active.add(animation);
  }
  return active;
}

Future<void> _twoFrames() async {
  for (var i = 0; i < 2; i++) {
    final frame = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => frame.complete()).toJS);
    await frame.future;
  }
}

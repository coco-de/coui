import 'dart:async';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:jaspr/client.dart';
import 'package:universal_web/web.dart' as web;

import '../../../src/model/property_field.dart';
import '../../../src/source/docs_capture_surface.dart';
import '../../../src/web/capture_settling.dart';
import '../../../src/web/docs_capture_sample.dart';
import '../../../src/web/docs_capture_surface.dart';
import 'docs_measurement_frame_controls.dart';

const _kReadinessOrdinaryBudget = Duration(seconds: 1);
const _kReadinessDeadlineBudget = Duration(milliseconds: 200);
const _kReadinessShortFinite = Duration(milliseconds: 120);
const _kReadinessLongFinite = Duration(seconds: 2);

/// Reuses the real runtimeCaptureApp frame branch and its one normal return.
/// The existing frame fixture metadata remains synthetic and unpaired.
final class DocsButtonFrameOwnerFixture {
  final DocsMeasurementFrameFixture frame = DocsMeasurementFrameFixture();
  Component get app => frame.app;
  late final AppBinding binding;
  bool _attached = false;
  WebDocsCaptureSurface? _surface;
  WebDocsCaptureSample? _sample;
  List<web.Element> _sampleAncestors = const [];

  WebDocsCaptureSurface _bind() => WebDocsCaptureSurface.bindMeasurementFrame(
    contract: DocsCaptureSurface(
      frame.input.scene,
      sourceComponent:
          frame.input.frameCase.originalRequest.descriptor['component']!
              as String,
    ),
    witness: frame.currentWitness,
  );

  Future<Map<String, Object?>> ready() async {
    if (!_attached) {
      frame.binding = binding;
      _attached = true;
    }
    await frame.ready();
    final surface = _bind();
    final sample = WebDocsCaptureSample.read(surface);
    surface.requireCurrent();
    sample.requireCurrent();
    _surface = surface;
    _sample = sample;
    _sampleAncestors = _ancestorChain(surface.geometry.node);
    return {
      'entryKind': surface.entryKind.name,
      'actualRuntimeCaptureAppBranch': true,
      'normalSelectionFactoryCalls': frame.input.normalSelectionFactoryCalls,
      'sameMountedOriginalReturn':
          identical(
            surface.componentElement,
            frame.currentWitness.returnElement,
          ) &&
          identical(surface.button, frame.input.originalReturn),
      'selectedGeometryIsFrame': identical(
        surface.geometry,
        frame.currentWitness.frame,
      ),
      'actualTextLeaf': surface.textLeaf.node.data,
      'originalLabel': frame.input.scene.selections.single.label,
      'fieldCount': sample.values.length + sample.unproved.length,
      'expectedFieldCount': PropertyField.values.length,
      'cachedSampleRaw': sample.raw,
      'sourceAuthenticated': false,
      'pairEligible': false,
      'wholePaintExtentProved': surface.layoutBoundsProveWholePaintExtent,
    };
  }

  /// Passive raw readback; a stale cached sample remains retained unchanged.
  Map<String, Object?> diagnostics() {
    final surface = _surface;
    final sample = _sample;
    if (surface == null || sample == null) throw StateError('Ready required');
    surface.requireCurrent();
    final currentAncestors = _ancestorChain(surface.geometry.node);
    String? cachedError;
    Map<String, Object?>? cachedChangeDiagnostics;
    try {
      sample.requireCurrent();
    } on Object catch (error) {
      cachedError = '$error';
      if (error is WebDocsCaptureSampleChangedError) {
        cachedChangeDiagnostics = error.diagnostics;
      }
    }
    Map<String, Object?>? freshRaw;
    String? freshError;
    try {
      freshRaw = WebDocsCaptureSample.read(surface).raw;
    } on Object catch (error) {
      freshError = '$error';
    }
    surface.requireCurrent();
    return {
      'ownerStillCurrent': true,
      'cachedSampleRaw': sample.raw,
      'freshSampleRaw': freshRaw,
      'freshSampleReadError': freshError,
      'cachedSampleRequireCurrent': {
        'passed': cachedError == null,
        'error': cachedError,
        'sampleChangeDiagnostics': ?cachedChangeDiagnostics,
      },
      'ancestorIdentities': {
        'cachedLength': _sampleAncestors.length,
        'currentLength': currentAncestors.length,
        'sameLength': _sampleAncestors.length == currentAncestors.length,
        'byIndex': [
          for (var i = 0; i < _sampleAncestors.length; i++)
            {
              'index': i,
              'identical':
                  i < currentAncestors.length &&
                  identical(_sampleAncestors[i], currentAncestors[i]),
              'cachedLocalName': _sampleAncestors[i].localName,
              'currentLocalName': i < currentAncestors.length
                  ? currentAncestors[i].localName
                  : null,
            },
        ],
      },
      'normalSelectionFactoryCalls': frame.input.normalSelectionFactoryCalls,
    };
  }

  /// Separate synthetic helper controls; the original 19 roster is unchanged.
  Future<Map<String, Object?>> _readinessControl(String control) async {
    final surface = _surface;
    final sample = _sample;
    if (surface == null || sample == null) throw StateError('Ready required');
    // Setup failures cannot count as expected helper rejection.
    surface.requireCurrent();
    sample.requireCurrent();
    final callsBefore = frame.input.normalSelectionFactoryCalls;
    if (callsBefore != 1) {
      throw StateError('One original factory call required');
    }
    final deadline = control == 'readiness-deadline';
    final infinite = control == 'readiness-infinite';
    final noAnimation = control == 'readiness-no-animation';
    final budget = deadline
        ? _kReadinessDeadlineBudget
        : _kReadinessOrdinaryBudget;
    final duration = deadline ? _kReadinessLongFinite : _kReadinessShortFinite;
    double? preflightMilliseconds;
    if (deadline) {
      // A throttled two-RAF setup must not masquerade as animation timeout.
      final preflight = Stopwatch()..start();
      await _frames();
      preflightMilliseconds = _readinessElapsed(preflight);
      if (preflight.elapsed >= _kReadinessDeadlineBudget) {
        throw StateError('Two-frame deadline-control setup was too slow');
      }
      surface.requireCurrent();
      sample.requireCurrent();
    }
    web.Element? sentinel;
    web.Animation? animation;
    Map<String, Object?>? beforeWait;
    Map<String, Object?>? afterWait;
    Map<String, Object?>? cleanup;
    bool? connectedBeforeWait;
    num? remainingBefore;
    bool? naturalFinished;
    bool? stillActiveAfterTimeout;
    String? helperError;
    String? helperErrorType;
    String? helperErrorCode;
    var outcome = 'completed';
    var activeBefore = 0;
    var activeAfter = 0;
    final helperClock = Stopwatch();
    try {
      if (!noAnimation) {
        final body = web.document.body;
        if (body == null) throw StateError('Actual document body required');
        final node = web.document.createElement('div');
        sentinel = node;
        body.appendChild(node);
        final effect = node.animate(
          <JSObject>[
            {'opacity': 0}.jsify()! as JSObject,
            {'opacity': 1}.jsify()! as JSObject,
          ].toJS,
          web.KeyframeAnimationOptions(
            duration: duration.inMilliseconds.toJS,
            iterations: infinite ? double.infinity : 1,
          ),
        );
        animation = effect;
        // This is only the sentinel's actual native ready promise.
        await effect.ready.toDart.timeout(_kReadinessOrdinaryBudget);
        connectedBeforeWait = node.isConnected;
        beforeWait = _readinessAnimationFacts(effect);
        if (!connectedBeforeWait ||
            beforeWait['documentTimeline'] != true ||
            !_readinessActive(beforeWait)) {
          throw StateError('Actual active connected sentinel required');
        }
        if (infinite) {
          if (beforeWait['endTime'] != 'Infinity' ||
              beforeWait['endTimeFinite'] != false) {
            throw StateError('Actual infinite sentinel endTime required');
          }
        } else {
          final end = _readinessFiniteTime(beforeWait, 'endTime');
          final current = _readinessFiniteTime(beforeWait, 'currentTime');
          remainingBefore = end - current;
          if (remainingBefore <= 0 ||
              deadline && remainingBefore <= budget.inMilliseconds) {
            throw StateError('Actual remaining finite duration required');
          }
        }
      }
      activeBefore = _readinessActiveAnimationCount();
      if (noAnimation && activeBefore != 0 ||
          !noAnimation && activeBefore == 0) {
        throw StateError('Actual animation precondition was not established');
      }
      // All setup/currentness checks above remain outside expected catches.
      helperClock.start();
      if (deadline) {
        try {
          await settleFiniteCaptureAnimations(timeout: budget);
        } on TimeoutException catch (error) {
          outcome = 'deadlineRejected';
          helperError = '$error';
          helperErrorType = 'TimeoutException';
        }
        if (outcome != 'deadlineRejected') {
          throw StateError('Finite sentinel did not exercise the deadline');
        }
      } else if (infinite) {
        try {
          await settleFiniteCaptureAnimations(timeout: budget);
        } on Object catch (error) {
          if (error is! StateError ||
              error.message != 'DOCS_CAPTURE_SETTLING_NONFINITE_ANIMATION') {
            rethrow;
          }
          outcome = 'infiniteRejected';
          helperError = '$error';
          helperErrorType = 'StateError';
          helperErrorCode = error.message;
        }
        if (outcome != 'infiniteRejected') {
          throw StateError('Infinite sentinel was not explicitly rejected');
        }
      } else {
        await settleFiniteCaptureAnimations(timeout: budget);
      }
      helperClock.stop();
      activeAfter = _readinessActiveAnimationCount();
      final effect = animation;
      if (effect != null) {
        afterWait = _readinessAnimationFacts(effect);
        if (deadline) {
          stillActiveAfterTimeout =
              _readinessActive(afterWait) &&
              _readinessFiniteTime(afterWait, 'currentTime') <
                  _readinessFiniteTime(afterWait, 'endTime');
          if (!stillActiveAfterTimeout) {
            throw StateError('Deadline sentinel finished or was canceled');
          }
        } else if (!infinite) {
          naturalFinished =
              afterWait['playState'] == 'finished' &&
              afterWait['pending'] == false &&
              _readinessFiniteTime(afterWait, 'currentTime') >=
                  _readinessFiniteTime(afterWait, 'endTime') &&
              _readinessElapsed(helperClock) >= remainingBefore!;
          if (!naturalFinished || activeAfter != 0) {
            throw StateError('Actual natural finite completion required');
          }
        } else if (!_readinessActive(afterWait)) {
          throw StateError('Infinite sentinel changed before test cleanup');
        }
      } else if (activeAfter != 0) {
        throw StateError('No-animation helper returned with active effects');
      }
    } finally {
      helperClock.stop();
      final effect = animation;
      final node = sentinel;
      if (effect != null) {
        // Consume only our cleanup cancellation; helper outcome was separate.
        effect.finished.toDart.ignore();
        effect.cancel();
      }
      if (node != null) {
        node.parentNode?.removeChild(node);
        cleanup = {
          'cancelRequested': effect != null,
          'playStateAfterCancel': effect?.playState,
          'connectedAfterRemove': node.isConnected,
        };
      }
    }
    if (sentinel?.isConnected ?? false) {
      throw StateError('Sentinel cleanup incomplete');
    }
    if (!identical(_surface, surface) || !identical(_sample, sample)) {
      throw StateError('Readiness control replaced the original cache');
    }
    surface.requireCurrent();
    sample.requireCurrent();
    if (frame.input.normalSelectionFactoryCalls != callsBefore) {
      throw StateError('Readiness control replayed the normal factory');
    }
    return {
      'readinessControl': control,
      'helperOutcome': outcome,
      'helperError': helperError,
      'helperErrorType': helperErrorType,
      'helperErrorCode': helperErrorCode,
      'helperElapsedMilliseconds': _readinessElapsed(helperClock),
      'timeoutMilliseconds': budget.inMilliseconds,
      'activeAnimationCountBeforeWait': activeBefore,
      'activeAnimationCountAfterWait': activeAfter,
      'remainingFiniteBeforeWaitMilliseconds': remainingBefore,
      'naturalFinished': naturalFinished,
      'sentinelStillActiveAfterTimeout': stillActiveAfterTimeout,
      'twoFramePreflightElapsedMilliseconds': preflightMilliseconds,
      'sentinel': {
        'created': sentinel != null,
        'durationMilliseconds': noAnimation ? null : duration.inMilliseconds,
        'iterations': noAnimation ? null : (infinite ? 'Infinity' : 1),
        'connectedBeforeWait': connectedBeforeWait,
        'beforeWait': beforeWait,
        'afterWait': afterWait,
        'cleanup': cleanup,
      },
      'healthyCachedBaselineBeforeControl': true,
      'cachedSurfaceReferenceRetained': identical(_surface, surface),
      'cachedSampleReferenceRetained': identical(_sample, sample),
      'cachedSampleHealthyAfterCleanup': true,
      'normalSelectionFactoryCalls': frame.input.normalSelectionFactoryCalls,
      'sourceAuthenticated': false,
      'pairEligible': false,
    };
  }

  String _reject(
    void Function() action, {
    void Function(WebDocsCaptureSampleChangedError error)? onSampleChanged,
  }) {
    try {
      action();
    } on Object catch (error) {
      if (error is! StateError ||
          !(error.message.startsWith('DOCS_CAPTURE_SURFACE_') ||
              error.message.startsWith('DOCS_CAPTURE_SAMPLE_') ||
              error.message.startsWith('DOCS_MEASUREMENT_FRAME_'))) {
        rethrow;
      }
      if (error is WebDocsCaptureSampleChangedError) {
        onSampleChanged?.call(error);
      }
      return error.message;
    }
    throw StateError('Foreign mutation was accepted by the original owner');
  }

  Future<Map<String, Object?>> mutateAndReject(String mutation) async {
    if (const {
      'readiness-no-animation',
      'readiness-finite',
      'readiness-deadline',
      'readiness-infinite',
    }.contains(mutation)) {
      return await _readinessControl(mutation);
    }
    final surface = _surface;
    final sample = _sample;
    if (surface == null || sample == null) throw StateError('Ready required');
    // A spontaneous stale read cannot pass as evidence for a later mutation.
    surface.requireCurrent();
    sample.requireCurrent();
    if (mutation == 'documentation-getters') {
      return {
        'mutation': mutation,
        'inputRejected': _reject(() => surface.input),
        'captureRejected': _reject(() => surface.captureElement),
        'normalSelectionFactoryCalls': frame.input.normalSelectionFactoryCalls,
      };
    }
    if (mutation == 'consumed-padding') {
      final node = surface.paint.node;
      final originalAttributes = node.outerHTML;
      final css = web.window.getComputedStyle(node);
      final top = double.parse(
        css.getPropertyValue('padding-top').replaceFirst('px', ''),
      );
      final bottom = double.parse(
        css.getPropertyValue('padding-bottom').replaceFirst('px', ''),
      );
      if (bottom <= 1) throw StateError('Safe actual bottom inset required');
      // Negative-only stylesheet. It is outside the capture and never supplies
      // positive sample values. Keep total padding to preserve frame geometry.
      final style = web.document.createElement('style')
        ..textContent =
            'button { padding-top: ${top + 1}px !important; '
            'padding-bottom: ${bottom - 1}px !important; }';
      web.document.head!.appendChild(style);
      try {
        await _frames();
        await settleFiniteCaptureAnimations();
        surface.requireCurrent();
        if (node.outerHTML != originalAttributes ||
            double.parse(
                  web.window
                      .getComputedStyle(node)
                      .getPropertyValue('padding-top')
                      .replaceFirst('px', ''),
                ) ==
                top) {
          throw StateError('Isolated used padding change was not established');
        }
        Map<String, Object?>? sampleChangeDiagnostics;
        final reason = _reject(
          sample.requireCurrent,
          onSampleChanged: (error) {
            sampleChangeDiagnostics = error.diagnostics;
          },
        );
        return {
          'mutation': mutation,
          'ownerStillCurrent': true,
          'cachedActualSampleRejected': true,
          'reason': reason,
          'sampleChangeDiagnostics': sampleChangeDiagnostics,
        };
      } finally {
        style.parentNode!.removeChild(style);
        await _frames();
        await settleFiniteCaptureAnimations();
        surface.requireCurrent();
        sample.requireCurrent();
      }
    }
    if (const [
      'same-valued-return',
      'reparent-seat',
      'duplicate-mount',
    ].contains(mutation)) {
      await frame.mutateAndReject(mutation);
    } else {
      switch (mutation) {
        case 'equal-text':
          final text = surface.button.child as coui.Text;
          surface.textElement.update(coui.Text(text.data));
        case 'cloned-root-dom':
          final node = surface.geometry.node;
          node.parentNode!.replaceChild(node.cloneNode(true), node);
        case 'foreign-text-leaf':
          final node = surface.textLeaf.node;
          node.parentNode!.replaceChild(node.cloneNode(true), node);
        case 'extra-root-attribute':
          surface.geometry.node.setAttribute('data-foreign-owner', 'true');
        default:
          throw ArgumentError.value(mutation);
      }
    }
    return {
      'mutation': mutation,
      'cachedRejected': true,
      'cachedReason': _reject(sample.requireCurrent),
      'freshRejected': true,
      'freshReason': _reject(_bind),
      'normalSelectionFactoryCalls': frame.input.normalSelectionFactoryCalls,
    };
  }
}

Future<void> _frames() async {
  for (var i = 0; i < 2; i++) {
    final done = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => done.complete()).toJS);
    await done.future;
  }
}

List<web.Element> _ancestorChain(web.Element first) {
  final nodes = <web.Element>[];
  for (web.Element? node = first; node != null; node = node.parentElement) {
    nodes.add(node);
  }
  return List.unmodifiable(nodes);
}

// These facts belong only to synthetic test-owned public animations.
Map<String, Object?> _readinessAnimationFacts(web.Animation animation) {
  final effect = animation.effect;
  if (effect == null) throw StateError('Actual sentinel effect required');
  final endTime = _readinessTime(effect.getComputedTiming().endTime);
  return {
    'playState': animation.playState,
    'pending': animation.pending,
    'currentTime': _readinessTime(animation.currentTime),
    'endTime': endTime,
    'endTimeFinite': endTime is num && endTime.isFinite,
    'documentTimeline': identical(animation.timeline, web.document.timeline),
  };
}

Object? _readinessTime(JSAny? value) {
  if (value == null) return null;
  if (!value.isA<JSNumber>()) {
    throw StateError('Numeric animation time required');
  }
  final number = (value as JSNumber).toDartDouble;
  if (number.isFinite) return number;
  if (number == double.infinity) return 'Infinity';
  if (number == double.negativeInfinity) return '-Infinity';
  return 'NaN';
}

num _readinessFiniteTime(Map<String, Object?> facts, String name) {
  final value = facts[name];
  if (value is! num || !value.isFinite) {
    throw StateError('Actual finite sentinel $name required');
  }
  return value;
}

bool _readinessActive(Map<String, Object?> facts) =>
    facts['pending'] == true || facts['playState'] == 'running';

int _readinessActiveAnimationCount() => web.document
    .getAnimations()
    .toDart
    .where(
      (animation) =>
          animation.pending ||
          animation.playState != 'idle' && animation.playState != 'finished',
    )
    .length;

double _readinessElapsed(Stopwatch clock) =>
    clock.elapsedMicroseconds / Duration.microsecondsPerMillisecond;

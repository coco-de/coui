import 'dart:async';
import 'dart:js_interop';

import 'package:universal_web/web.dart' as web;

import '../../../src/model/property_field.dart';
import '../../../src/web/docs_capture_context.dart';
import '../../../src/web/docs_capture_sample.dart';
import 'docs_button_surface_controls.dart';

/// Normal factory once; external styles are negative-only inputs.
final class DocsButtonContextFixture {
  final DocsButtonSurfaceFixture owner = DocsButtonSurfaceFixture();
  WebDocsCaptureContext? _context;
  int? _initialWidth;
  int? _initialHeight;
  double? _initialDpr;

  WebDocsCaptureContext get context {
    final value = _context;
    if (value == null) throw StateError('Ready must precede context use');
    return value;
  }

  Future<Map<String, Object?>> ready() async {
    final ownerEvidence = await owner.ready();
    await web.document.fonts.ready.toDart;
    await _frames();
    final sample = WebDocsCaptureSample.read(owner.currentWitness);
    final value = WebDocsCaptureContext.read(sample: sample)..requireCurrent();
    _context = value;
    _initialWidth = web.window.innerWidth;
    _initialHeight = web.window.innerHeight;
    _initialDpr = web.window.devicePixelRatio;
    return {
      'owner': ownerEvidence,
      'facts': value.raw,
      'checkpoint': value.checkpoint,
      'limitations': WebDocsCaptureContext.limitations,
      'scalarFieldCount': sample.values.length + sample.unproved.length,
      'requestedFieldCount': PropertyField.values.length,
      'sameOriginalWitness': identical(sample.surface, owner.currentWitness),
      'sourceAuthenticated': false,
      'pairEligible': false,
    };
  }

  Future<Map<String, Object?>> afterFrames() async {
    context.requireCurrent();
    await _frames();
    context.requireCurrent();
    return {'stillCurrent': true, 'capturedCheckpoint': context.checkpoint};
  }

  Map<String, Object?> mutateAndReject(String mutation) {
    final value = context..requireCurrent();
    if (mutation == 'cloned-root-dom') {
      final source = owner.mutateAndReject(mutation);
      final result = _reject(value);
      return {...result, 'originalSourceGuard': source};
    }
    final body = web.document.body;
    if (body == null || !body.contains(value.sample.surface.geometry.node)) {
      throw StateError('The actual body ancestor is required');
    }
    final input = switch (mutation) {
      'ancestor-direction' => 'direction: rtl;',
      'context-only-direction' => 'direction: rtl;',
      'ancestor-writing-mode' => 'writing-mode: vertical-rl;',
      'ancestor-transform' => 'transform: translateX(17px);',
      _ => throw ArgumentError.value(mutation),
    };
    final original = body.getAttribute('style');
    late final Map<String, Object?> result;
    try {
      // This is a real external negative input, never positive capture CSS.
      body.setAttribute('style', '${original ?? ''}; $input');
      if (mutation == 'context-only-direction') {
        // This negative must leave the original scalar genuinely current.
        value.sample.requireCurrent();
      }
      result = _reject(value);
      if (mutation == 'context-only-direction' &&
          result['rejectionOrigin'] != 'context') {
        throw StateError('The context-only negative used another guard');
      }
    } finally {
      if (original == null) {
        body.removeAttribute('style');
      } else {
        body.setAttribute('style', original);
      }
    }
    if (body.getAttribute('style') != original) {
      throw StateError('External ancestor input was not restored');
    }
    value.requireCurrent();
    return {
      ...result,
      'mutation': mutation,
      'externalInputRestored': true,
      if (mutation == 'context-only-direction') 'scalarRemainedCurrent': true,
    };
  }

  /// Root changes the real owned page viewport between ready and this call.
  /// Calling without a genuine height-only change is a setup error.
  Map<String, Object?> rejectAfterHeightOnlyChange() {
    final value = context;
    if (web.window.innerWidth != _initialWidth ||
        web.window.innerHeight == _initialHeight ||
        web.window.devicePixelRatio != _initialDpr) {
      throw StateError(
        'This control requires a real height-only viewport change',
      );
    }
    return {
      ..._reject(value),
      'widthUnchanged': true,
      'heightChanged': true,
      'dprUnchanged': true,
    };
  }
}

Map<String, Object?> _reject(WebDocsCaptureContext value) {
  try {
    value.requireCurrent();
  } on Object catch (error) {
    if (error is! StateError ||
        (error.message != 'DOCS_CAPTURE_CONTEXT_CHANGED' &&
            error.message != 'DOCS_CAPTURE_SAMPLE_CHANGED' &&
            !error.message.startsWith('DOCS_CAPTURE_SURFACE_') &&
            !error.message.startsWith('CLIENT_PLAYGROUND_SOURCE_CHANGED:'))) {
      rethrow;
    }
    return {
      'rejected': true,
      'reason': '$error',
      'rejectionOrigin': error.message == 'DOCS_CAPTURE_CONTEXT_CHANGED'
          ? 'context'
          : error.message == 'DOCS_CAPTURE_SAMPLE_CHANGED'
          ? 'scalar-sample'
          : 'original-owner-route',
    };
  }
  throw StateError('Changed actual context was accepted');
}

Future<void> _frames() async {
  for (var i = 0; i < 2; i++) {
    final done = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => done.complete()).toJS);
    await done.future;
  }
}

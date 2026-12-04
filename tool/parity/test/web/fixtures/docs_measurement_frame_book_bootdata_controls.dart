import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart';
import 'package:universal_web/web.dart' as web;

import '../../../src/web/docs_measurement_frame_book_bootdata.dart';
import '../../../src/web/runtime_capture_entry.dart' show runtimeCaptureApp;
import 'docs_measurement_frame_controls.dart';

/// Synthetic book metadata with the genuine normal renderer and return.
/// These controls exercise the helper/runtime function, not entrypoint main.
final class DocsMeasurementFrameBookBootdataControls {
  DocsMeasurementFrameBookBootdataControls() {
    try {
      fixture = DocsMeasurementFrameFixture(runtimeConfigTransform: _transform);
    } on Object {
      dispose();
      rethrow;
    }
  }

  late final DocsMeasurementFrameFixture fixture;
  late final Map<String, Object?> referenceConfig;
  late final Map<String, Object?> originalInlineConfig;
  late final web.Element payload;
  final List<web.Element> _ownedPayloads = [];

  Component get app => fixture.app;
  AppBinding get binding => fixture.binding;
  set binding(AppBinding value) => fixture.binding = value;

  Map<String, Object?> _transform(Map<String, Object?> inline) {
    if (web.document.getElementById(kDocsMeasurementFrameBookElementId) !=
            null ||
        web.document
                .querySelectorAll(
                  'script[type="$kDocsMeasurementFrameBookPayloadType"]',
                )
                .length !=
            0) {
      throw StateError('Fresh bootdata control document required.');
    }
    originalInlineConfig = _copy(inline);
    final frame = (inline['docsMeasurementFrame']! as Map)
        .cast<String, Object?>();
    final raw = utf8.encode('\n${jsonEncode(frame['book'])}\n');
    final data = createDocsMeasurementFrameBookBootdata(raw);
    final head = web.document.head;
    if (head == null) throw StateError('Normal document HEAD is required.');
    head.insertAdjacentHTML('beforeend', data.html.toJS);
    final installed = web.document.getElementById(
      kDocsMeasurementFrameBookElementId,
    );
    if (installed == null) {
      throw StateError('Actual emitted payload was not parsed.');
    }
    payload = installed;
    _ownedPayloads.add(installed);
    referenceConfig = {
      ...inline,
      'docsMeasurementFrame': {
        'schemaVersion': 1,
        'bookRef': data.bookRef,
        'descriptor': frame['descriptor'],
      },
    };
    return resolveDocsMeasurementFrameBookBootdata(referenceConfig);
  }

  Future<Map<String, Object?>> ready() async {
    final value = await fixture.ready();
    resolveDocsMeasurementFrameBookBootdata(referenceConfig);
    if (value['normalSelectionFactoryCalls'] != 1 ||
        value['actualRuntimeCaptureAppBranch'] != true) {
      throw StateError(
        'Healthy actual normal runtime/factory baseline required.',
      );
    }
    return {
      ...value,
      'transport': 'embeddedBase64',
      'helperWholeBookValidated': true,
      'actualRuntimeMainExecutedByControl': false,
      'bookMetadataIsSynthetic': true,
    };
  }

  Future<Map<String, Object?>> rejectDOM(String mutation) async {
    // Healthy actual mount AND valid payload are established outside the catch.
    await ready();
    final parent = payload.parentNode;
    final next = payload.nextSibling;
    if (parent == null) throw StateError('Actual payload parent required.');
    void restorePosition() => parent.insertBefore(payload, next);
    late final void Function() restore;
    switch (mutation) {
      case 'missing':
        payload.remove();
        restore = restorePosition;
      case 'duplicate':
        final duplicate = web.document.createElement('script')
          ..setAttribute('id', kDocsMeasurementFrameBookElementId)
          ..setAttribute('type', kDocsMeasurementFrameBookPayloadType)
          ..textContent = payload.textContent;
        parent.appendChild(duplicate);
        restore = () => parent.removeChild(duplicate);
      case 'body':
        final body = web.document.body;
        if (body == null) throw StateError('Actual normal body required.');
        body.appendChild(payload);
        restore = restorePosition;
      case 'attributes':
        payload.setAttribute('data-loader-control-extra', '1');
        restore = () => payload.removeAttribute('data-loader-control-extra');
      case 'type':
        final original = payload.getAttribute('type')!;
        payload.setAttribute('type', 'application/json');
        restore = () => payload.setAttribute('type', original);
      default:
        throw ArgumentError.value(mutation, 'mutation');
    }
    return await _rejectBeforeRuntime(referenceConfig, restore: restore);
  }

  Future<Map<String, Object?>> rejectConfiguration(String mutation) async {
    await ready(); // Real normal baseline outside the rejection catch.
    final candidate = _copy(referenceConfig);
    final frame = (candidate['docsMeasurementFrame']! as Map)
        .cast<String, Object?>();
    switch (mutation) {
      case 'dual':
        frame['book'] =
            (originalInlineConfig['docsMeasurementFrame']! as Map)['book'];
      case 'unknown':
        (frame['bookRef']! as Map)['url'] = 'https://foreign.invalid/book.json';
      default:
        throw ArgumentError.value(mutation, 'mutation');
    }
    candidate['docsMeasurementFrame'] = frame;
    return await _rejectBeforeRuntime(candidate, restore: () {});
  }

  Future<Map<String, Object?>> _rejectBeforeRuntime(
    Map<String, Object?> candidate, {
    required void Function() restore,
  }) async {
    var runtimeBoundaryReached = false;
    String? helperError;
    try {
      final resolved = resolveDocsMeasurementFrameBookBootdata(candidate);
      runtimeBoundaryReached = true;
      runtimeCaptureApp(resolved);
    } on FormatException catch (error) {
      helperError = error.message;
    } finally {
      restore();
    }
    if (helperError == null || runtimeBoundaryReached) {
      throw StateError(
        'Expected bootdata-helper rejection before runtime factory.',
      );
    }
    final healthyAfter = await ready();
    return {
      'healthyActualBaselineBeforeMutation': true,
      'rejectedBeforeRuntimeCaptureApp': true,
      'rejectionOrigin': 'bootdata-helper',
      'actualError': helperError,
      'runtimeBoundaryReached': runtimeBoundaryReached,
      'healthyActualBaselineAfterExactRestoration': true,
      'normalSelectionFactoryCalls':
          healthyAfter['normalSelectionFactoryCalls'],
      'actualRuntimeMainExecutedByControl': false,
      'sourceAuthenticated': false,
      'pairEligible': false,
    };
  }

  void dispose() {
    for (final node in _ownedPayloads) {
      node.remove();
    }
    _ownedPayloads.clear();
  }
}

Map<String, Object?> _copy(Object? value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, Object?>();

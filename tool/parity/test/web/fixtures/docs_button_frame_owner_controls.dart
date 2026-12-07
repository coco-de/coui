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
        await settleFiniteCaptureAnimations(timeout: const Duration(seconds: 3));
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
        await settleFiniteCaptureAnimations(timeout: const Duration(seconds: 3));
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

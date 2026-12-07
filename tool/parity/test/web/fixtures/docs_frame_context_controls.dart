import 'dart:async';
import 'dart:js_interop';

import 'package:jaspr/client.dart';
import 'package:universal_web/web.dart' as web;

import '../../../src/model/docs_surface_capture_request.dart';
import '../../../src/model/docs_surface_context_audit.dart';
import '../../../src/model/property_field.dart';
import '../../../src/source/docs_capture_surface.dart';
import '../../../src/web/capture_settling.dart';
import '../../../src/web/docs_capture_context.dart';
import '../../../src/web/docs_capture_sample.dart';
import '../../../src/web/docs_capture_surface.dart';
import '../../../src/web/docs_measurement_frame.dart';
import 'docs_measurement_frame_controls.dart';

/// Synthetic request metadata around two independent normal client mounts.
/// It does not execute runtimeCaptureApp/main or a production collector.
final class DocsFrameContextFixture {
  DocsFrameContextFixture() {
    app = Component.fragment([original.app, foreign.app]);
  }

  final DocsMeasurementFrameFixture original = DocsMeasurementFrameFixture(
    runtimeBranch: false,
  );
  final DocsMeasurementFrameFixture foreign = DocsMeasurementFrameFixture(
    runtimeBranch: false,
  );
  late final Component app;
  late final AppBinding binding;
  WebDocsMeasurementFrameWitness? _witness;
  WebDocsMeasurementFrameWitness? _foreignWitness;
  WebDocsCaptureSample? _sample;
  WebDocsCaptureSample? _foreignSample;
  WebDocsCaptureContext? _context;

  WebDocsMeasurementFrameWitness _bind(DocsMeasurementFrameFixture fixture) {
    final root = binding.rootElement;
    if (root == null) {
      throw StateError('Actual mounted root required');
    }
    final matches = <Element>[];
    void visit(Element element) {
      if (identical(element.component, fixture.stage)) {
        matches.add(element);
      }
      element.visitChildren(visit);
    }

    visit(root);
    if (matches.length != 1) {
      throw StateError('One actual mount of each retained input required');
    }
    return WebDocsMeasurementFrameWitness.bind(
      input: fixture.input,
      frameElement: matches.single,
    );
  }

  WebDocsCaptureSample _read(WebDocsMeasurementFrameWitness witness) {
    final surface = WebDocsCaptureSurface.bindMeasurementFrame(
      contract: DocsCaptureSurface(
        witness.input.scene,
        sourceComponent:
            witness.input.frameCase.originalRequest.descriptor['component']!
                as String,
      ),
      witness: witness,
    );
    return WebDocsCaptureSample.read(surface);
  }

  Future<Map<String, Object?>> ready() async {
    await web.document.fonts.ready.toDart;
    await _frames();
    await settleFiniteCaptureAnimations();
    final witness = _bind(original);
    final foreignWitness = _bind(foreign);
    final sample = _read(witness);
    final foreignSample = _read(foreignWitness);
    witness.requireCurrent();
    foreignWitness.requireCurrent();
    sample.requireCurrent();
    foreignSample.requireCurrent();
    final context = WebDocsCaptureContext.readMeasurementFrame(
      sample: sample,
      witness: witness,
    )..requireFor(sample);
    _witness = witness;
    _foreignWitness = foreignWitness;
    _sample = sample;
    _foreignSample = foreignSample;
    _context = context;
    final record = _record(sample, witness);
    final row = _audit(record, context);
    final decoded = DocsSurfaceContextAuditRow.fromJson(
      row.toJson(),
      request: original.input.frameCase.originalRequest,
      sourceRecord: record,
    ).toJson();
    return {
      'normalSelectionFactoryCalls': original.input.normalSelectionFactoryCalls,
      'foreignNormalSelectionFactoryCalls':
          foreign.input.normalSelectionFactoryCalls,
      'independentCurrentMounts': !identical(
        witness.returnElement,
        foreignWitness.returnElement,
      ),
      'sampleFieldCount': sample.values.length + sample.unproved.length,
      'expectedFieldCount': PropertyField.values.length,
      'documentationPathReason': _rejectState(
        () => WebDocsCaptureContext.read(sample: sample),
        'DOCS_CAPTURE_SURFACE_NORMAL_DOCUMENTATION_REQUIRED',
      ),
      'context': context.raw,
      'checkpoint': context.checkpoint,
      'audit': decoded,
      'actualRuntimeCaptureAppBranch': false,
      'syntheticRequestMetadata': true,
      'sourceAuthenticated': false,
      'pairEligible': false,
      'cropCorrespondenceProved': false,
      'wholePaintExtentProved': false,
    };
  }

  DocsSurfaceCaptureRecord _record(
    WebDocsCaptureSample sample,
    WebDocsMeasurementFrameWitness witness,
  ) {
    sample.requireCurrent();
    witness.requireCurrent();
    return witness.input.frameCase.originalRequest.sampled(
      platform: 'web',
      values: sample.values,
      unproved: sample.unproved,
      raw: sample.raw,
      ownerEvidence: {
        'entryKind': sample.surface.entryKind.name,
        'actualReturnMatchesWitness': identical(
          sample.surface.componentElement,
          witness.returnElement,
        ),
        // A real fixture identity fact, not a nonce or source proof.
        'frameInputIsOriginalFixture': identical(witness.input, original.input),
      },
      actualPhase: 'synthetic-fixture-after-fonts-frames-finite-settlement',
    );
  }

  DocsSurfaceContextAuditRow _audit(
    DocsSurfaceCaptureRecord record,
    WebDocsCaptureContext context,
  ) => DocsSurfaceContextAuditRow(
    request: original.input.frameCase.originalRequest,
    sourceRecord: record,
    platform: 'web',
    status: DocsContextAuditStatus.sampled,
    context: DocsSurfaceContextFacts(
      platform: 'web',
      origin: 'synthetic-fixture-actual-authored-frame-context',
      facts: context.raw,
      checkpoint: context.checkpoint,
      limitations: WebDocsCaptureContext.limitations,
    ),
    reason: null,
  );

  Future<Map<String, Object?>> check(String command) async {
    final witness = _witness;
    final foreignWitness = _foreignWitness;
    final sample = _sample;
    final foreignSample = _foreignSample;
    final context = _context;
    if (witness == null ||
        foreignWitness == null ||
        sample == null ||
        foreignSample == null ||
        context == null) {
      throw StateError('Healthy ready required');
    }
    // Both real mounts and the original cache are healthy outside any catch.
    witness.requireCurrent();
    foreignWitness.requireCurrent();
    sample.requireCurrent();
    foreignSample.requireCurrent();
    context.requireCurrent();
    if (command == 'foreign-frame') {
      final reason = _rejectState(() {
        WebDocsCaptureContext.readMeasurementFrame(
          sample: sample,
          witness: foreignWitness,
        );
      }, 'DOCS_CAPTURE_CONTEXT_FOREIGN_FRAME');
      return {'command': command, 'reason': reason, 'bothMountsHealthy': true};
    }
    if (command == 'foreign-sample') {
      final reason = _rejectState(
        () => context.requireFor(foreignSample),
        'DOCS_CAPTURE_CONTEXT_FOREIGN_SAMPLE',
      );
      return {'command': command, 'reason': reason, 'bothMountsHealthy': true};
    }
    if (command == 'foreign-record') {
      final record = _record(sample, witness);
      final foreignRecord = _record(foreignSample, foreignWitness);
      final row = _audit(record, context);
      if (docsSurfaceJsonSha256(record.toJson()) ==
          docsSurfaceJsonSha256(foreignRecord.toJson())) {
        throw StateError('Distinct actual fixture record references required');
      }
      try {
        DocsSurfaceContextAuditRow.fromJson(
          row.toJson(),
          request: original.input.frameCase.originalRequest,
          sourceRecord: foreignRecord,
        );
      } on FormatException catch (error) {
        if (error.message != 'Context audit source/reference changed.') {
          rethrow;
        }
        return {
          'command': command,
          'reason': error.message,
          'bothMountsHealthy': true,
          'scope': 'record-value-reference mismatch, not source authentication',
        };
      }
      throw StateError('Foreign actual record reference was accepted');
    }
    if (command != 'inherited-word-break') {
      throw ArgumentError.value(command);
    }
    final body = web.document.body;
    if (body == null) {
      throw StateError('Actual body required');
    }
    final originalStyle = body.getAttribute('style');
    String wordBreak() => web.window
        .getComputedStyle(sample.surface.text.node)
        .getPropertyValue('word-break')
        .trim();
    final before = wordBreak();
    final changed = before == 'break-all' ? 'normal' : 'break-all';
    body.setAttribute(
      'style',
      '${originalStyle ?? ''}; word-break: $changed !important;',
    );
    late final Map<String, Object?> result;
    try {
      await _frames();
      witness.requireCurrent();
      sample.requireCurrent();
      final after = wordBreak();
      if (before == after) {
        throw StateError('Actual inherited change required');
      }
      final reason = _rejectState(
        context.requireCurrent,
        'DOCS_CAPTURE_CONTEXT_CHANGED',
      );
      result = {
        'command': command,
        'reason': reason,
        'sampleStillCurrentAfterMutation': true,
        'before': before,
        'after': after,
      };
    } finally {
      if (originalStyle == null) {
        body.removeAttribute('style');
      } else {
        body.setAttribute('style', originalStyle);
      }
      await _frames();
    }
    if (body.getAttribute('style') != originalStyle) {
      throw StateError('Exact body style restoration required');
    }
    sample.requireCurrent();
    context.requireCurrent();
    return result;
  }
}

String _rejectState(void Function() read, String expected) {
  try {
    read();
  } on Object catch (error) {
    if (error is! StateError || error.message != expected) {
      rethrow;
    }
    return error.message;
  }
  throw StateError('Expected exact context rejection was not reached');
}

Future<void> _frames() async {
  for (var i = 0; i < 2; i++) {
    final done = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => done.complete()).toJS);
    await done.future;
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart';
import 'package:universal_web/web.dart' as web;

import '../../../src/model/docs_measurement_frame.dart';
import '../../../src/model/docs_measurement_frame_context_request.dart';
import '../../../src/model/docs_surface_capture_request.dart';
import '../../../src/model/docs_surface_context_audit.dart';
import '../../../src/model/matrix_entry.dart';
import '../../../src/model/property_field.dart';
import '../../../src/web/capture_settling.dart';
import '../../../src/web/docs_capture_sample.dart';
import '../../../src/web/docs_measurement_frame.dart';
import '../../../src/web/docs_measurement_frame_context_read.dart';
import 'docs_measurement_frame_controls.dart';

/// Synthetic metadata around unchanged normal factories and real client mounts.
/// This fixture never calls runtimeCaptureApp/main, a collector or a listener.
final class DocsMeasurementFrameContextReadFixture {
  DocsMeasurementFrameContextReadFixture() {
    final inputs = [original, unsupported];
    final requests = [
      for (final fixture in inputs) fixture.input.frameCase.originalRequest,
    ];
    final entries = [
      for (final request in requests) MatrixEntry.fromJson(request.descriptor),
    ];
    // Explicitly synthetic unit input, not a byte hash of a real manifest.
    final manifestSha256 = 'e' * 64;
    final frames = DocsMeasurementFrameBook(
      originalBook: DocsSurfaceCaptureBook(
        manifestSha256: manifestSha256,
        captureId: requests.first.captureId,
        requests: requests,
      ),
      originalEntries: entries,
      actualManifestSha256: manifestSha256,
      scenesByVariant: {
        for (final fixture in inputs) fixture.scene.reference: fixture.scene,
      },
      recipe: original.input.frameCase.recipe,
    );
    book = DocsMeasurementFrameContextBook(
      frameBook: frames,
      originalEntries: entries,
      actualManifestSha256: manifestSha256,
      captureId: 'SYNTHETIC-web-frame-context-assembly-controls',
    );
    request = book.requestFor(entries.first);
    unsupportedRequest = book.requestFor(entries.last);
    // The foreign mount has equal original input values, a different actual
    // input/return/Element, and is not an extra row in this two-entry book.
    request.requireFrameCase(foreign.input.frameCase);
    app = Component.fragment([original.app, foreign.app, unsupported.app]);
  }

  final DocsMeasurementFrameFixture original = DocsMeasurementFrameFixture(
    runtimeBranch: false,
  );
  final DocsMeasurementFrameFixture foreign = DocsMeasurementFrameFixture(
    runtimeBranch: false,
  );
  final DocsMeasurementFrameFixture unsupported = DocsMeasurementFrameFixture(
    tall: true,
    runtimeBranch: false,
  );
  late final DocsMeasurementFrameContextBook book;
  late final DocsMeasurementFrameContextRequest request;
  late final DocsMeasurementFrameContextRequest unsupportedRequest;
  late final Component app;
  late final AppBinding binding;
  WebDocsMeasurementFrameContextRead? _read;
  WebDocsMeasurementFrameContextRead? _foreignRead;
  WebDocsMeasurementFrameWitness? _unsupportedWitness;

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

  Future<Map<String, Object?>> ready() async {
    if (_read != null) {
      throw StateError('Initial cache must not be replaced');
    }
    await web.document.fonts.ready.toDart;
    await _frames();
    await settleFiniteCaptureAnimations();
    final witness = _bind(original);
    final foreignWitness = _bind(foreign);
    final unsupportedWitness = _bind(unsupported)..requireCurrent();
    final read = WebDocsMeasurementFrameContextRead.read(
      request: request,
      witness: witness,
      actualPhase: 'fixture-original-after-fonts-frames-finite-settlement',
    )..requireFor(witness);
    final other = WebDocsMeasurementFrameContextRead.read(
      request: request,
      witness: foreignWitness,
      actualPhase: 'fixture-foreign-after-fonts-frames-finite-settlement',
    )..requireFor(foreignWitness);
    read.requireCurrent();
    other.requireCurrent();
    if (identical(witness.returnElement, foreignWitness.returnElement) ||
        identical(witness.input, foreignWitness.input) ||
        docsSurfaceJsonSha256(read.sample.raw) !=
            docsSurfaceJsonSha256(other.sample.raw)) {
      throw StateError(
        'Independent current mounts with equal raw values required',
      );
    }
    final source = DocsSurfaceCaptureRecord.fromJson(
      read.record.sourceRecord.toJson(),
      request: request.surfaceRequest,
    );
    final audit = DocsSurfaceContextAuditRow.fromJson(
      read.record.audit.toJson(),
      request: request.surfaceRequest,
      sourceRecord: source,
    );
    _read = read;
    _foreignRead = other;
    _unsupportedWitness = unsupportedWitness;
    return {
      'normalFactoryCalls': [
        original.input.normalSelectionFactoryCalls,
        foreign.input.normalSelectionFactoryCalls,
        unsupported.input.normalSelectionFactoryCalls,
      ],
      'independentEqualValuedMountsHealthy': true,
      'sampleFieldCount':
          read.sample.values.length + read.sample.unproved.length,
      'expectedFieldCount': PropertyField.values.length,
      'sourceRecord': source.toJson(),
      'audit': audit.toJson(),
      'fullFixtureBook': book
          .completeAudit(
            platform: 'web',
            records: {request.key: read.record},
          )
          .toJson(),
      'originalFixtureKeys': book.requests.map((r) => r.key).toList(),
      'actualRuntimeCaptureAppBranch': false,
      'syntheticRequestMetadata': true,
      'durablePublicationProved': false,
      'sourceAuthenticated': false,
      'pairEligible': false,
      'sharedFrameProved': false,
      'constraintCorrespondenceProved': false,
      'cropCorrespondenceProved': false,
      'wholePaintExtentProved': false,
    };
  }

  Future<Map<String, Object?>> check(String command) async {
    final read = _read;
    final other = _foreignRead;
    final unsupportedWitness = _unsupportedWitness;
    if (read == null || other == null || unsupportedWitness == null) {
      throw StateError('Healthy initial read required');
    }
    // Each baseline is genuine and outside every expected-error catch.
    read.requireCurrent();
    other.requireCurrent();
    unsupportedWitness.requireCurrent();
    final oldRecord = jsonEncode(read.record.sourceRecord.toJson());
    final oldAudit = jsonEncode(read.record.audit.toJson());
    switch (command) {
      case 'foreign-equal-witness':
        final witnessReason = _rejectState(
          () => read.requireFor(other.witness),
          'DOCS_FRAME_CONTEXT_FOREIGN_WITNESS',
        );
        final sampleReason = _rejectState(
          () => read.context.requireFor(other.sample),
          'DOCS_CAPTURE_CONTEXT_FOREIGN_SAMPLE',
        );
        if (docsSurfaceJsonSha256(read.record.sourceRecord.toJson()) ==
            docsSurfaceJsonSha256(other.record.sourceRecord.toJson())) {
          throw StateError('Different actual read-phase references required');
        }
        final recordReason = _rejectFormat(
          () => DocsSurfaceContextAuditRow.fromJson(
            read.record.audit.toJson(),
            request: request.surfaceRequest,
            sourceRecord: other.record.sourceRecord,
          ),
          'Context audit source/reference changed.',
        );
        read.requireCurrent();
        other.requireCurrent();
        return {
          'command': command,
          'reason': witnessReason,
          'sampleReason': sampleReason,
          'recordReason': recordReason,
          'bothMountsHealthy': true,
          'equalRawValues': true,
          'recordScope':
              'Value-reference mismatch includes distinct honest read phases; '
              'not authentication.',
        };
      case 'unsupported-normal-return':
        final reason = unsupportedRequest.unsupportedReason;
        if (reason == null || !unsupportedRequest.frameCase.supportsFrame) {
          throw StateError('Real frame-capable non-Button boundary required');
        }
        final code = _rejectState(
          () => WebDocsMeasurementFrameContextRead.read(
            request: unsupportedRequest,
            witness: unsupportedWitness,
            actualPhase: 'fixture-unsupported-attempt-after-healthy-mount',
          ),
          'DOCS_FRAME_CONTEXT_UNSUPPORTED: $reason',
        );
        final unread = unsupportedRequest.unread(
          platform: 'web',
          status: DocsContextAuditStatus.unsupported,
          reason: reason,
        );
        final complete = book.completeAudit(
          platform: 'web',
          records: {request.key: read.record, unsupportedRequest.key: unread},
        );
        return {
          'command': command,
          'reason': code,
          'unsupportedFrameStillCurrent': true,
          'unsupportedReadEvent': unread.sourceRecord.readEvent,
          'auditBook': complete.toJson(),
        };
      case 'foreign-frame-case':
        return {
          'command': command,
          'reason': _rejectFormat(
            () => WebDocsMeasurementFrameContextRead.read(
              request: unsupportedRequest,
              witness: read.witness,
              actualPhase: 'fixture-mismatched-declaration-attempt',
            ),
            'Frame context case changed.',
          ),
          'bothMountsHealthy': true,
        };
      case 'inherited-word-break':
        return await _wordBreak(read, oldRecord, oldAudit);
      case 'consumed-padding':
        return await _padding(read, oldRecord, oldAudit);
      case 'stale-text-leaf':
        final leaf = read.surface.textLeaf.node;
        final oldText = leaf.data;
        late final String reason;
        try {
          leaf.data = '$oldText!';
          if (leaf.data == oldText) {
            throw StateError('Actual leaf mutation required');
          }
          reason = _rejectState(
            read.requireCurrent,
            'DOCS_CAPTURE_SURFACE_TEXT_LEAF_CHANGED',
          );
          _unchanged(read, oldRecord, oldAudit);
        } finally {
          leaf.data = oldText;
        }
        read.requireCurrent();
        return {
          'command': command,
          'reason': reason,
          'rejectionOrigin': 'upstream-retained-text-owner',
          'historicalRecordUnchanged': true,
          'originalCacheHealthyAfterExactRestore': true,
        };
      default:
        throw ArgumentError.value(command);
    }
  }
}

Future<Map<String, Object?>> _wordBreak(
  WebDocsMeasurementFrameContextRead read,
  String oldRecord,
  String oldAudit,
) async {
  final body = web.document.body;
  if (body == null) {
    throw StateError('Actual body required');
  }
  final oldStyle = body.getAttribute('style');
  String wordBreak() => web.window
      .getComputedStyle(read.surface.text.node)
      .getPropertyValue('word-break')
      .trim();
  final before = wordBreak();
  final changed = before == 'break-all' ? 'normal' : 'break-all';
  body.setAttribute(
    'style',
    '${oldStyle ?? ''}; word-break: $changed !important;',
  );
  late final Map<String, Object?> result;
  try {
    await _frames();
    read.witness.requireCurrent();
    read.sample.requireCurrent();
    final after = wordBreak();
    if (before == after) {
      throw StateError('Actual inherited context change required');
    }
    final reason = _rejectState(
      read.requireCurrent,
      'DOCS_CAPTURE_CONTEXT_CHANGED',
    );
    _unchanged(read, oldRecord, oldAudit);
    result = {
      'command': 'inherited-word-break',
      'reason': reason,
      'rejectionOrigin': 'context-after-healthy-witness-and-sample',
      'sampleStillCurrentAfterMutation': true,
      'before': before,
      'after': after,
      'historicalRecordUnchanged': true,
    };
  } finally {
    if (oldStyle == null) {
      body.removeAttribute('style');
    } else {
      body.setAttribute('style', oldStyle);
    }
    await _frames();
  }
  if (body.getAttribute('style') != oldStyle) {
    throw StateError('Exact original body attribute required');
  }
  read.requireCurrent();
  return {...result, 'originalCacheHealthyAfterExactRestore': true};
}

Future<Map<String, Object?>> _padding(
  WebDocsMeasurementFrameContextRead read,
  String oldRecord,
  String oldAudit,
) async {
  final head = web.document.head;
  if (head == null) {
    throw StateError('Actual head required');
  }
  final node = read.surface.paint.node;
  final oldAttributes = node.outerHTML;
  final rawPaint = (read.sample.raw['paint']! as Map).cast<String, Object?>();
  final top = double.parse(
    (rawPaint['padding-top']! as String).replaceFirst('px', ''),
  );
  final bottom = double.parse(
    (rawPaint['padding-bottom']! as String).replaceFirst('px', ''),
  );
  if (!top.isFinite || !bottom.isFinite || bottom <= 1) {
    throw StateError('Actual finite padding with safe bottom inset required');
  }
  // Negative-only stylesheet; unchanged authored attributes and total inset.
  // This never supplies a positive value or changes the production renderer.
  final style = web.document.createElement('style')
    ..textContent =
        'button { padding-top: ${top + 1}px !important; '
        'padding-bottom: ${bottom - 1}px !important; }';
  head.appendChild(style);
  late final Map<String, Object?> result;
  try {
    await _frames();
    await settleFiniteCaptureAnimations();
    read.witness.requireCurrent();
    read.surface.requireCurrent();
    final after = web.window
        .getComputedStyle(node)
        .getPropertyValue('padding-top')
        .trim();
    if (node.outerHTML != oldAttributes ||
        double.parse(after.replaceFirst('px', '')) == top) {
      throw StateError('Isolated actual CSS padding mutation required');
    }
    Map<String, Object?>? diagnostics;
    final reason = _rejectState(
      read.requireCurrent,
      'DOCS_CAPTURE_SAMPLE_CHANGED',
      onSampleChanged: (error) => diagnostics = error.diagnostics,
    );
    final comparison = diagnostics;
    if (comparison == null) {
      throw StateError('Exact comparison diagnostics required');
    }
    final cached = (jsonDecode(comparison['cachedRawJson']! as String) as Map)
        .cast<String, Object?>();
    final current = (jsonDecode(comparison['currentRawJson']! as String) as Map)
        .cast<String, Object?>();
    final cachedPaint = (cached['paint']! as Map).cast<String, Object?>();
    final currentPaint = (current['paint']! as Map).cast<String, Object?>();
    if (cachedPaint['padding-top'] != rawPaint['padding-top'] ||
        currentPaint['padding-top'] == cachedPaint['padding-top']) {
      throw StateError(
        'Caught sample comparison must contain actual padding delta',
      );
    }
    _unchanged(read, oldRecord, oldAudit);
    result = {
      'command': 'consumed-padding',
      'reason': reason,
      'rejectionOrigin': 'sample-after-healthy-retained-owner',
      'ownerStillCurrentAfterMutation': true,
      'sampleChangeDiagnostics': diagnostics,
      'historicalRecordUnchanged': true,
    };
  } finally {
    style.parentNode!.removeChild(style);
    await _frames();
    await settleFiniteCaptureAnimations();
  }
  read.requireCurrent();
  return {...result, 'originalCacheHealthyAfterExactRestore': true};
}

void _unchanged(
  WebDocsMeasurementFrameContextRead read,
  String oldRecord,
  String oldAudit,
) {
  if (jsonEncode(read.record.sourceRecord.toJson()) != oldRecord ||
      jsonEncode(read.record.audit.toJson()) != oldAudit) {
    throw StateError(
      'A failed live guard must not rewrite the historical record',
    );
  }
}

String _rejectState(
  void Function() operation,
  String expected, {
  void Function(WebDocsCaptureSampleChangedError)? onSampleChanged,
}) {
  try {
    operation();
  } on Object catch (error) {
    if (error is! StateError || error.message != expected) {
      rethrow;
    }
    if (error is WebDocsCaptureSampleChangedError) {
      onSampleChanged?.call(error);
    }
    return error.message;
  }
  throw StateError('Expected exact rejection was not reached: $expected');
}

String _rejectFormat(void Function() operation, String expected) {
  try {
    operation();
  } on FormatException catch (error) {
    if (error.message != expected) {
      rethrow;
    }
    return error.message;
  }
  throw StateError('Expected exact value-link rejection was not reached');
}

Future<void> _frames() async {
  for (var i = 0; i < 2; i++) {
    final done = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => done.complete()).toJS);
    await done.future;
  }
}

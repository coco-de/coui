import 'dart:convert';

import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_variant_row_surface_capture.dart';
import '../../../../tool/parity/src/source/docs_variant_row_surface.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_context.dart';
import 'docs_variant_row_surface.dart';

/// A completed selected read survives a later body-context failure.
final class NativeDocsVariantRowSurfaceContextFailure implements Exception {
  const NativeDocsVariantRowSurfaceContextFailure(
    this.packet,
    this.cause,
    this.causeStack,
  );

  final DocsVariantRowSurfacePacket packet;
  final Object cause;
  final StackTrace causeStack;

  @override
  String toString() => 'Ordinary Native context read failed: $cause';
}

/// Two explicit phases: seal the actual source, then read partial context.
/// The caller can durably retain [sourceRecord] before the context operation.
/// This performs no mount, settle, file write, raster or factory replay.
final class NativeDocsVariantRowSurfaceCaptureRead {
  NativeDocsVariantRowSurfaceCaptureRead._(
    this.body,
    this.selectedRead,
    this.actualPhase,
  );

  factory NativeDocsVariantRowSurfaceCaptureRead.read({
    required NativeDocsVariantRowBodyWitness body,
    required String actualPhase,
  }) {
    final held = _reads[body];
    if (held != null) {
      if (held.actualPhase != actualPhase) {
        throw StateError('DOCS_VARIANT_CAPTURE_READ_PHASE_CHANGED');
      }
      held.requireFor(body);
      return held;
    }
    body.requireCurrent();
    final surface = NativeDocsVariantRowSurface.bind(
      recipe: DocsVariantRowSurfaceRecipe(
        bodyCase: body.input.bodyCase,
        scene: body.input.scene,
      ),
      body: body,
    );
    final selected = surface.read(actualPhase: actualPhase);
    final result = NativeDocsVariantRowSurfaceCaptureRead._(
      body,
      selected,
      actualPhase,
    );
    _reads[body] = result;
    return result;
  }

  /// Adopts the exact already completed protected read, without binding a new
  /// surface, replaying a factory or reading selected source a second time.
  factory NativeDocsVariantRowSurfaceCaptureRead.fromCompletedRead({
    required NativeDocsVariantRowBodyWitness body,
    required NativeDocsVariantRowSurfaceRead selectedRead,
  }) {
    if (!identical(selectedRead.surface.body, body)) {
      throw StateError('DOCS_VARIANT_CAPTURE_FOREIGN_COMPLETED_READ');
    }
    final phase = selectedRead.record.readEvent?['actualPhase'];
    if (phase is! String || phase.isEmpty) {
      throw StateError('DOCS_VARIANT_CAPTURE_COMPLETED_PHASE_REQUIRED');
    }
    selectedRead.requireFor(
      selectedRead.surface,
      body.input.bodyCase.originalRequest,
    );
    body.requireCurrent();
    final held = _reads[body];
    if (held != null) {
      if (!identical(held.selectedRead, selectedRead) ||
          held.actualPhase != phase) {
        throw StateError('DOCS_VARIANT_CAPTURE_FOREIGN_COMPLETED_READ');
      }
      held.requireFor(body);
      return held;
    }
    final result = NativeDocsVariantRowSurfaceCaptureRead._(
      body,
      selectedRead,
      phase,
    )..requireFor(body);
    _reads[body] = result;
    return result;
  }

  static final _reads = Expando<NativeDocsVariantRowSurfaceCaptureRead>();

  final NativeDocsVariantRowBodyWitness body;
  final NativeDocsVariantRowSurfaceRead selectedRead;
  final String actualPhase;
  DocsVariantRowSurfacePacket? _packet;
  NativeDocsVariantRowSurfaceContextFailure? _contextFailure;
  String? _checkpointJson;
  NativeDocsNormalCaptureContext? _normalContext;

  /// The original completed source, available even after unmount or failure.
  DocsSurfaceCaptureRecord get sourceRecord => selectedRead.record;

  /// A historical result, not a claim that its owners are still current.
  DocsVariantRowSurfacePacket? get retainedPacket => _packet;

  void requireFor(NativeDocsVariantRowBodyWitness actual) {
    if (!identical(actual, body)) {
      throw StateError('DOCS_VARIANT_CAPTURE_FOREIGN_WITNESS');
    }
    body.requireCurrent();
    selectedRead.requireFor(
      selectedRead.surface,
      body.input.bodyCase.originalRequest,
    );
    body.requireCurrent();
    _normalContext?.requireFor(actualBody: body, selectedRead: selectedRead);
  }

  /// Reads only the already-owned stage/return/context facts, once.
  /// A failed attempt is terminal for this source; it never rebaselines.
  DocsVariantRowSurfacePacket readContext({
    required Map<String, Object?> checkpoint,
    NativeDocsNormalCaptureContext? normalContext,
  }) {
    final serialized = jsonEncode(checkpoint);
    if (_checkpointJson != null && _checkpointJson != serialized) {
      throw StateError('DOCS_VARIANT_CAPTURE_CHECKPOINT_CHANGED');
    }
    if (_checkpointJson != null && !identical(normalContext, _normalContext)) {
      throw StateError('DOCS_VARIANT_CAPTURE_CONTEXT_OWNER_CHANGED');
    }
    _checkpointJson = serialized;
    _normalContext = normalContext;
    final failure = _contextFailure;
    if (failure != null) throw failure;
    final held = _packet;
    if (held != null) {
      requireFor(body);
      return held;
    }
    // sourceRecord was sealed by the first phase, before this catch boundary.
    try {
      requireFor(body);
      final bodyRow = body.read(checkpoint: checkpoint);
      final consumedContext = normalContext?.read(
        selectedRead: selectedRead,
        checkpoint: {
          ...checkpoint,
          'frameId': null,
          'sourceProofId': null,
        },
      );
      requireFor(body);
      final packet = (
        sourceRecord: sourceRecord,
        audit: docsVariantRowSurfaceContextAudit(
          bodyCase: body.input.bodyCase,
          sourceRecord: sourceRecord,
          bodyRow: bodyRow,
          platform: 'flutter',
          consumedContext: consumedContext,
        ),
      );
      requireFor(body);
      return _packet = packet;
    } on Object catch (error, stack) {
      final packet = (
        sourceRecord: sourceRecord,
        audit: docsVariantRowSurfaceContextAudit(
          bodyCase: body.input.bodyCase,
          sourceRecord: sourceRecord,
          bodyRow: null,
          platform: 'flutter',
          reason: 'Actual body context failed after source read: $error',
        ),
      );
      _packet = packet;
      final retained = NativeDocsVariantRowSurfaceContextFailure(
        packet,
        error,
        stack,
      );
      _contextFailure = retained;
      throw retained;
    }
  }
}

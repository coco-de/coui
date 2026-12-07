import '../../../../tool/parity/src/model/docs_measurement_frame_context_request.dart';
import '../../../../tool/parity/src/model/docs_surface_context_audit.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import 'docs_capture_context.dart';
import 'docs_capture_padding.dart';
import 'docs_capture_sample.dart';
import 'docs_capture_surface.dart';
import 'docs_measurement_frame.dart';

/// A real source read remains accessible if later assembly/currentness fails.
/// This exception is not a completed context result or a source proof.
final class NativeDocsMeasurementFrameContextReadFailure implements Exception {
  const NativeDocsMeasurementFrameContextReadFailure(
    this.record,
    this.cause,
    this.causeStack,
  );
  final DocsMeasurementFrameContextRecord record;
  final Object cause;
  final StackTrace causeStack;
  @override
  String toString() => 'Native frame context assembly failed: $cause';
}

/// Synchronous opt-in assembly only.
/// It performs no mount, settle, raster or file operation.
/// The caller supplies its genuine current frame and actual local read phase.
final class NativeDocsMeasurementFrameContextRead {
  NativeDocsMeasurementFrameContextRead._(
    this.request,
    this.witness,
    this.surface,
    this.padding,
    this.sample,
    this.context,
    this.record,
  );

  factory NativeDocsMeasurementFrameContextRead.read({
    required DocsMeasurementFrameContextRequest request,
    required NativeDocsMeasurementFrameWitness witness,
    required String actualPhase,
  }) {
    request.requireFrameCase(witness.fixture.frameCase);
    witness.requireCurrent();
    if (request.unsupportedReason != null) {
      throw StateError(
        'DOCS_FRAME_CONTEXT_UNSUPPORTED: ${request.unsupportedReason}',
      );
    }
    final scene = witness.fixture.scene;
    request.frameCase.requireScene(scene);
    final surface = NativeDocsCaptureSurface.bindMeasurementFrame(
      contract: DocsCaptureSurface(
        scene,
        sourceComponent:
            request.surfaceRequest.descriptor['component']! as String,
      ),
      witness: witness,
    );
    final padding = NativeDocsCapturePadding.bind(surface: surface);
    final sample = NativeDocsCaptureSample.read(surface, padding: padding)
      ..requireCurrent();
    witness.requireCurrent();
    final source = request.surfaceRequest.sampled(
      platform: 'flutter',
      values: sample.values,
      unproved: sample.unproved,
      raw: sample.raw,
      ownerEvidence: {
        'entryKind': surface.entryKind.name,
        'originalRequestValueSha256': request.frameCase.originalRequest.sha256,
        'frameCaseValueSha256': request.frameCase.caseSha256,
        'companionRequestValueSha256': request.sha256,
        'normalFactoryCalls': witness.fixture.normalFactoryCalls,
        'originalSelection': witness.fixture.selection.toJson(),
        'actualOriginalReturnRetained':
            identical(surface.componentElement, witness.returnElement) &&
            identical(surface.button, witness.fixture.originalReturn),
        'sameSurfacePadding': identical(padding.surface, surface),
        'componentAttached': surface.geometry.attached,
        'paintAttached': surface.paint.attached,
        'textAttached': surface.text.attached,
        'layoutBoundsProveWholePaintExtent': false,
        'expandedConstraintProvenanceProved': false,
      },
      actualPhase: actualPhase,
    );
    try {
      sample.requireCurrent();
      final context = NativeDocsCaptureContext.read(sample)..requireFor(sample);
      sample.requireCurrent();
      witness.requireCurrent();
      final record = (
        sourceRecord: source,
        audit: request.audit(
          platform: 'flutter',
          sourceRecord: source,
          context: context.facts,
          status: DocsContextAuditStatus.sampled,
          reason: null,
        ),
      );
      return NativeDocsMeasurementFrameContextRead._(
        request,
        witness,
        surface,
        padding,
        sample,
        context,
        record,
      )..requireCurrent();
    } on Object catch (error, stack) {
      throw NativeDocsMeasurementFrameContextReadFailure(
        (
          sourceRecord: source,
          audit: request.audit(
            platform: 'flutter',
            sourceRecord: source,
            context: null,
            status: DocsContextAuditStatus.sampled,
            reason:
                'Actual assembly/currentness failed after source read: $error',
          ),
        ),
        error,
        stack,
      );
    }
  }

  final DocsMeasurementFrameContextRequest request;
  final NativeDocsMeasurementFrameWitness witness;
  final NativeDocsCaptureSurface surface;
  final NativeDocsCapturePadding padding;
  final NativeDocsCaptureSample sample;
  final NativeDocsCaptureContext context;
  final DocsMeasurementFrameContextRecord record;

  void requireFor(NativeDocsMeasurementFrameWitness actualWitness) {
    if (!identical(witness, actualWitness)) {
      throw StateError('DOCS_FRAME_CONTEXT_FOREIGN_WITNESS');
    }
    requireCurrent();
  }

  void requireCurrent() {
    request.requireFrameCase(witness.fixture.frameCase);
    witness.requireCurrent();
    sample.requireCurrent();
    context.requireFor(sample);
    sample.requireCurrent();
    witness.requireCurrent();
  }
}

import '../model/docs_measurement_frame_context_request.dart';
import '../model/docs_surface_context_audit.dart';
import '../source/docs_capture_surface.dart';
import 'docs_capture_context.dart';
import 'docs_capture_sample.dart';
import 'docs_capture_surface.dart';
import 'docs_measurement_frame.dart';

/// Keeps the actual source read if a later context/currentness operation fails.
/// This is neither a durable packet nor a completed context result.
final class WebDocsMeasurementFrameContextReadFailure implements Exception {
  const WebDocsMeasurementFrameContextReadFailure(
    this.record,
    this.cause,
    this.causeStack,
  );

  final DocsMeasurementFrameContextRecord record;
  final Object cause;
  final StackTrace causeStack;

  @override
  String toString() => 'Web frame context assembly failed: $cause';
}

/// Synchronous opt-in assembly from one retained, current normal frame mount.
/// No factory, mount, readiness wait, transport, raster or file operation
/// occurs.
final class WebDocsMeasurementFrameContextRead {
  WebDocsMeasurementFrameContextRead._(
    this.request,
    this.witness,
    this.surface,
    this.sample,
    this.context,
    this.record,
  );

  factory WebDocsMeasurementFrameContextRead.read({
    required DocsMeasurementFrameContextRequest request,
    required WebDocsMeasurementFrameWitness witness,
    required String actualPhase,
  }) {
    request.requireFrameCase(witness.input.frameCase);
    witness.requireCurrent();
    if (request.unsupportedReason != null) {
      throw StateError(
        'DOCS_FRAME_CONTEXT_UNSUPPORTED: ${request.unsupportedReason}',
      );
    }
    final scene = witness.input.scene;
    request.frameCase.requireScene(scene);
    final surface = WebDocsCaptureSurface.bindMeasurementFrame(
      contract: DocsCaptureSurface(
        scene,
        sourceComponent:
            request.surfaceRequest.descriptor['component']! as String,
      ),
      witness: witness,
    );
    // Web padding is the actual selected paint node's CSSOM padding channel
    // already read and guarded by this sample, not a separate witness or input.
    final sample = WebDocsCaptureSample.read(surface)..requireCurrent();
    witness.requireCurrent();
    final raw = sample.raw;
    final source = request.surfaceRequest.sampled(
      platform: 'web',
      values: sample.values,
      unproved: sample.unproved,
      raw: raw,
      ownerEvidence: {
        'entryKind': surface.entryKind.name,
        'originalRequestValueSha256': request.frameCase.originalRequest.sha256,
        'frameCaseValueSha256': request.frameCase.caseSha256,
        'companionRequestValueSha256': request.sha256,
        'normalSelectionFactoryCalls':
            witness.input.normalSelectionFactoryCalls,
        'originalSelection': scene.selections.single.toJson(),
        'actualOriginalReturnRetained':
            identical(surface.componentElement, witness.returnElement) &&
            identical(surface.button, witness.input.originalReturn),
        'paddingOrigin': 'Actual selected paint CSSOM in raw.paint.padding-*.',
        'componentConnected': surface.geometry.node.isConnected,
        'paintConnected': surface.paint.node.isConnected,
        'textConnected': surface.text.node.isConnected,
        'textLeafConnected': surface.textLeaf.node.isConnected,
        'layoutBoundsProveWholePaintExtent': false,
        'constraintCorrespondenceProved': false,
      },
      actualPhase: actualPhase,
    );
    // Retain source before the next failure-prone context operation. A later
    // failure must not erase this actual event or become an unsupported row.
    try {
      sample.requireCurrent();
      final context = WebDocsCaptureContext.readMeasurementFrame(
        sample: sample,
        witness: witness,
      )..requireFor(sample);
      sample.requireCurrent();
      witness.requireCurrent();
      final record = (
        sourceRecord: source,
        audit: request.audit(
          platform: 'web',
          sourceRecord: source,
          context: DocsSurfaceContextFacts(
            platform: 'web',
            origin: 'actual-retained-authored-frame-web-context-unpaired',
            facts: context.raw,
            checkpoint: context.checkpoint,
            limitations: WebDocsCaptureContext.limitations,
          ),
          status: DocsContextAuditStatus.sampled,
          reason: null,
        ),
      );
      return WebDocsMeasurementFrameContextRead._(
        request,
        witness,
        surface,
        sample,
        context,
        record,
      )..requireCurrent();
    } on Object catch (error, stack) {
      throw WebDocsMeasurementFrameContextReadFailure(
        (
          sourceRecord: source,
          audit: request.audit(
            platform: 'web',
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
  final WebDocsMeasurementFrameWitness witness;
  final WebDocsCaptureSurface surface;
  final WebDocsCaptureSample sample;
  final WebDocsCaptureContext context;
  final DocsMeasurementFrameContextRecord record;

  void requireFor(WebDocsMeasurementFrameWitness actualWitness) {
    if (!identical(witness, actualWitness)) {
      throw StateError('DOCS_FRAME_CONTEXT_FOREIGN_WITNESS');
    }
    requireCurrent();
  }

  void requireCurrent() {
    request.requireFrameCase(witness.input.frameCase);
    witness.requireCurrent();
    sample.requireCurrent();
    context.requireFor(sample);
    sample.requireCurrent();
    witness.requireCurrent();
  }
}

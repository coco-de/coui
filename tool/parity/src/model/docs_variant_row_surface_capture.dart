import 'docs_normal_capture_context.dart';
import 'docs_surface_capture_request.dart';
import 'docs_surface_context_audit.dart';
import 'docs_surface_packet.dart';
import 'docs_variant_row_body.dart';

const _kUninferredContext =
    'No additional locale, generation, clock or font-file fact is inferred.';

/// The ordinary-body packet uses the existing source/audit DTOs unchanged.
typedef DocsVariantRowSurfacePacket = DocsSurfacePacketRecord;

/// Partial diagnostics copied only from this actual retained body read.
/// No rectangle is interpreted as constraints or a shared raster frame.
DocsSurfaceContextAuditRow docsVariantRowSurfaceContextAudit({
  required DocsVariantRowBodyCase bodyCase,
  required DocsSurfaceCaptureRecord sourceRecord,
  required DocsVariantRowBodyRow? bodyRow,
  required String platform,
  String? reason,
  DocsNormalCaptureContextReceipt? consumedContext,
}) {
  consumedContext?.requireFor(
    request: bodyCase.originalRequest,
    sourceRecord: sourceRecord,
    bodyCaseValueSha256: bodyCase.caseSha256,
  );
  final source = DocsSurfaceCaptureRecord.fromJson(
    sourceRecord.toJson(),
    request: bodyCase.originalRequest,
  );
  if (source.readEvent == null || source.observation.platform != platform) {
    throw const FormatException('Actual selected source read required.');
  }
  DocsSurfaceContextFacts? context;
  if (bodyRow != null) {
    if (!identical(bodyRow.bodyCase, bodyCase)) {
      throw StateError('DOCS_VARIANT_SURFACE_FOREIGN_BODY_CONTEXT');
    }
    final checked = DocsVariantRowBodyRow.fromJson(
      bodyRow.toJson(),
      bodyCase: bodyCase,
      expectedPlatform: platform,
    );
    final event = checked.bodyReadEvent;
    if (event == null) {
      throw const FormatException('Actual ordinary body context required.');
    }
    final facts = Map<String, Object?>.from(event['bodyFacts']! as Map);
    context = DocsSurfaceContextFacts(
      platform: platform,
      origin: consumedContext == null
          ? 'actual-original-variant-row-body-$platform-partial-v1'
          : 'actual-original-variant-row-body-$platform-consumed-context-v1',
      facts: {
        'bodyCaseValueSha256': bodyCase.caseSha256,
        'bodyReadEventValueSha256': docsSurfaceJsonSha256(event),
        'stage': facts['stage'],
        'selectedReturn': facts['selectedReturn'],
        'context': facts['context'],
        'scope': 'partial-actual-body-facts-not-authored-frame-context',
        'consumedNormalContext': ?consumedContext?.toJson(),
      },
      checkpoint: Map<String, Object?>.from(event['checkpoint']! as Map),
      limitations: const [
        'Only the actual body stage, retained return and context were read.',
        'No incoming constraint, shared frame or cross-engine rule is proved.',
        _kUninferredContext,
        'No source authentication, shared case, crop or pair proof.',
      ],
    );
  }
  return DocsSurfaceContextAuditRow(
    request: bodyCase.originalRequest,
    sourceRecord: source,
    platform: platform,
    status: DocsContextAuditStatus.sampled,
    context: context,
    reason:
        reason ??
        (context == null ? 'Source retained; body context unavailable.' : null),
  );
}

/// Completes the original ordered roster without replacing a historical read.
/// A later failure may coexist with a retained source; it never erases it.
List<DocsVariantRowSurfacePacket> completeDocsVariantRowSurfacePackets({
  required DocsVariantRowBodyBook book,
  required String platform,
  required Map<String, DocsVariantRowSurfacePacket> records,
  required Map<String, String> failures,
}) {
  final keys = book.cases.map((bodyCase) => bodyCase.key).toSet();
  if (!keys.containsAll(records.keys) || !keys.containsAll(failures.keys)) {
    throw const FormatException('Foreign ordinary collector row.');
  }
  return List.unmodifiable([
    for (final bodyCase in book.cases)
      _complete(
        bodyCase,
        platform,
        records[bodyCase.key],
        failures[bodyCase.key],
      ),
  ]);
}

DocsVariantRowSurfacePacket _complete(
  DocsVariantRowBodyCase bodyCase,
  String platform,
  DocsVariantRowSurfacePacket? retained,
  String? failure,
) {
  final request = bodyCase.originalRequest;
  if (retained != null) {
    if (!bodyCase.supportsBody) {
      throw const FormatException(
        'Unsupported body cannot have a source read.',
      );
    }
    final source = DocsSurfaceCaptureRecord.fromJson(
      retained.sourceRecord.toJson(),
      request: request,
    );
    if (source.readEvent == null || source.observation.platform != platform) {
      throw const FormatException('Actual ordinary source event required.');
    }
    return (
      sourceRecord: source,
      audit: DocsSurfaceContextAuditRow.fromJson(
        retained.audit.toJson(),
        request: request,
        sourceRecord: source,
      ),
    );
  }
  final reason =
      failure ??
      bodyCase.unsupportedReason ??
      'Original ordinary selected row was not attempted.';
  final status = !bodyCase.supportsBody
      ? DocsContextAuditStatus.unsupported
      : failure == null
      ? DocsContextAuditStatus.unattempted
      : DocsContextAuditStatus.notCompleted;
  final source = request.unproved(platform: platform, reason: reason);
  return (
    sourceRecord: source,
    audit: DocsSurfaceContextAuditRow(
      request: request,
      sourceRecord: source,
      platform: platform,
      status: status,
      context: null,
      reason: reason,
    ),
  );
}

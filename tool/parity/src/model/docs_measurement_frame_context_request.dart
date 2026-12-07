import 'package:coui_core/coui_core.dart' show CoreButtonShape;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/shared/preview_props.dart' show previewEnum;

import '../source/docs_capture_surface.dart';
import 'docs_measurement_frame.dart';
import 'docs_surface_capture_request.dart';
import 'docs_surface_context_audit.dart';
import 'docs_surface_observation.dart';
import 'matrix_entry.dart';

typedef DocsMeasurementFrameContextRecord = ({
  DocsSurfaceCaptureRecord sourceRecord,
  DocsSurfaceContextAuditRow audit,
});

/// A distinct unpaired declaration around the unchanged selected-surface DTO.
/// Input value links are not source authentication or a shared-case identity.
final class DocsMeasurementFrameContextBook {
  factory DocsMeasurementFrameContextBook({
    required DocsMeasurementFrameBook frameBook,
    required Iterable<MatrixEntry> originalEntries,
    required String actualManifestSha256,
    required String captureId,
  }) {
    final original = DocsMeasurementFrameBook.fromJson(frameBook.toJson())
      ..requireOriginal(
        entries: originalEntries,
        actualManifestSha256: actualManifestSha256,
      );
    if (captureId.trim().isEmpty ||
        captureId == original.originalBook.captureId) {
      throw const FormatException(
        'A distinct companion capture ID is required.',
      );
    }
    final requests = [
      for (final frameCase in original.cases)
        DocsMeasurementFrameContextRequest._(frameCase, captureId),
    ];
    return DocsMeasurementFrameContextBook._(
      original,
      DocsSurfaceCaptureBook(
        manifestSha256: actualManifestSha256,
        captureId: captureId,
        requests: requests.map((request) => request.surfaceRequest).toList(),
      ),
      List.unmodifiable(requests),
    );
  }

  factory DocsMeasurementFrameContextBook.fromJson(
    Object? value, {
    required DocsMeasurementFrameBook frameBook,
    required Iterable<MatrixEntry> originalEntries,
    required String actualManifestSha256,
  }) {
    final wire = _object(value);
    if (wire['schemaVersion'] is! int || wire['schemaVersion'] != 1) {
      throw const FormatException('Unknown frame context book version.');
    }
    final captureId = wire['captureId'];
    if (captureId is! String) {
      throw const FormatException('Missing companion capture ID.');
    }
    final rows = wire['requests'];
    if (rows is! List || rows.length != frameBook.cases.length) {
      throw const FormatException('Missing original frame context requests.');
    }
    // The value-digest codec intentionally equates integral int/double values.
    // Run the existing typed/closed decoders before comparing declaration values.
    // Validate the original wire; do not replace it with normalized JSON.
    for (final row in rows) {
      DocsSurfaceCaptureRequest.fromJson(_object(row)['surfaceRequest']);
    }
    final actual = DocsMeasurementFrameContextBook(
      frameBook: frameBook,
      originalEntries: originalEntries,
      actualManifestSha256: actualManifestSha256,
      captureId: captureId,
    );
    _same(wire, actual.toJson(), 'Frame context declaration changed.');
    return actual;
  }

  DocsMeasurementFrameContextBook._(
    this.frameBook,
    this.surfaceBook,
    this.requests,
  );

  static const quantity = 'docs-authored-frame-context-companion-v1';
  final DocsMeasurementFrameBook frameBook;
  final DocsSurfaceCaptureBook surfaceBook;
  final List<DocsMeasurementFrameContextRequest> requests;

  DocsMeasurementFrameContextRequest requestFor(MatrixEntry entry) {
    frameBook.caseFor(entry);
    final matches = requests.where((request) => request.key == entry.key);
    if (matches.length != 1) {
      throw const FormatException('Unknown original companion entry.');
    }
    matches.single.surfaceRequest.requireEntry(entry);
    return matches.single;
  }

  /// Missing rows stay unattempted; only the caller can record an actual skip.
  DocsSurfaceContextAuditBook completeAudit({
    required String platform,
    required Map<String, DocsMeasurementFrameContextRecord> records,
  }) {
    final keys = requests.map((request) => request.key).toSet();
    if (!keys.containsAll(records.keys)) {
      throw const FormatException('Foreign companion result key.');
    }
    final rows = <DocsSurfaceContextAuditRow>[];
    for (final request in requests) {
      final record =
          records[request.key] ??
          request.unread(
            platform: platform,
            status: DocsContextAuditStatus.unattempted,
            reason: 'No selected frame-context read was attempted.',
          );
      rows.add(
        DocsSurfaceContextAuditRow.fromJson(
          record.audit.toJson(),
          request: request.surfaceRequest,
          sourceRecord: record.sourceRecord,
        ),
      );
    }
    return DocsSurfaceContextAuditBook(
      requests: surfaceBook,
      platform: platform,
      rows: rows,
    );
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'quantityId': quantity,
    'captureId': surfaceBook.captureId,
    'manifestSha256': surfaceBook.manifestSha256,
    'originalFrameBookValueSha256': docsSurfaceJsonSha256(frameBook.toJson()),
    'originalRequestBookValueSha256': docsSurfaceJsonSha256(
      frameBook.originalBook.toJson(),
    ),
    'requests': requests.map((request) => request.toJson()).toList(),
    'sourceAuthenticated': false,
    'pairEligible': false,
    'sharedFrameProved': false,
    'constraintCorrespondenceProved': false,
    'cropCorrespondenceProved': false,
    'wholePaintExtentProved': false,
  };
}

final class DocsMeasurementFrameContextRequest {
  DocsMeasurementFrameContextRequest._(this.frameCase, String captureId) {
    final original = frameCase.originalRequest;
    final identity = original.identity.toJson();
    final context = original.context.toJson();
    surfaceRequest = DocsSurfaceCaptureRequest(
      captureId: captureId,
      descriptor: original.descriptor,
      identity: DocsSurfaceIdentity(
        quantityId: DocsCaptureSurface.quantity,
        recipeVersion: 1,
        sceneValueSha256: identity['sceneValueSha256']! as String,
        descriptorSha256: identity['descriptorSha256']! as String,
        sourceHead: identity['sourceHead']! as String,
        sourceTree: identity['sourceTree']! as String,
        sharedCaseId: null,
        sharedCaseSha256: null,
      ),
      context: DocsSurfaceContext(
        themeMode: context['themeMode']! as String,
        style: context['style']! as String,
        interactionCase: context['interactionCase']! as String,
        semanticCheckpoint: 'actual-authored-frame-selected-component-read',
        settlingPolicy: 'caller-frame-barrier-platform-unpaired-v1',
        constraintPolicyId: 'authored-measurement-frame-unpaired-v1',
        constraintParameters: {
          'frameQuantityId': DocsMeasurementFrameRecipe.quantity,
          'frameCaseId': frameCase.caseId,
          'frameCaseValueSha256': frameCase.caseSha256,
          'frameRecipeValueSha256': frameCase.recipe.sha256,
          'correspondenceProved': false,
        },
      ),
      dependencies: original.dependencies,
    );
  }

  final DocsMeasurementFrameCase frameCase;
  late final DocsSurfaceCaptureRequest surfaceRequest;
  String get key => surfaceRequest.key;
  String get sha256 => docsSurfaceJsonSha256(toJson());
  DocsScene get scene => DocsScene.fromJson(
    _object(frameCase.toJson()['originalScene']),
  );

  String? get unsupportedReason {
    if (!frameCase.supportsFrame) return frameCase.unsupportedReason;
    final contract = DocsCaptureSurface(
      scene,
      sourceComponent: surfaceRequest.descriptor['component']! as String,
    );
    if (!contract.supportsButtonPlayground) {
      return 'This companion only implements normal Button props roles.';
    }
    // The normal props factory uses this same public declaration rule:
    // non-rectangle shapes select an Icon child, not the plain Text recipe.
    final shape = previewEnum(
      CoreButtonShape.values,
      contract.selection!.props['shape'],
      CoreButtonShape.rectangle,
    );
    return shape == CoreButtonShape.rectangle
        ? null
        : 'The normal icon-only Button has no implemented plain Text recipe.';
  }

  void requireFrameCase(DocsMeasurementFrameCase actual) {
    _same(frameCase.toJson(), actual.toJson(), 'Frame context case changed.');
  }

  DocsSurfaceContextAuditRow audit({
    required String platform,
    required DocsSurfaceCaptureRecord sourceRecord,
    required DocsSurfaceContextFacts? context,
    required DocsContextAuditStatus status,
    required String? reason,
  }) => DocsSurfaceContextAuditRow(
    request: surfaceRequest,
    sourceRecord: sourceRecord,
    platform: platform,
    status: status,
    context: context,
    reason: reason,
  );

  DocsMeasurementFrameContextRecord unread({
    required String platform,
    required DocsContextAuditStatus status,
    required String reason,
  }) {
    if (status == DocsContextAuditStatus.sampled ||
        (status == DocsContextAuditStatus.unsupported &&
            unsupportedReason == null)) {
      throw const FormatException('Unread companion progress is inconsistent.');
    }
    final record = surfaceRequest.unproved(platform: platform, reason: reason);
    return (
      sourceRecord: record,
      audit: audit(
        platform: platform,
        sourceRecord: record,
        context: null,
        status: status,
        reason: reason,
      ),
    );
  }

  Map<String, Object?> toJson() => {
    'key': key,
    'originalDescriptor': frameCase.originalRequest.descriptor,
    'originalRequestValueSha256': frameCase.originalRequest.sha256,
    'frameCaseId': frameCase.caseId,
    'frameCaseValueSha256': frameCase.caseSha256,
    'frameRecipeValueSha256': frameCase.recipe.sha256,
    'surfaceRequest': surfaceRequest.toJson(),
    'unsupportedReason': unsupportedReason,
    'sourceAuthenticated': false,
    'pairEligible': false,
  };
}

Map<String, Object?> _object(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('Expected a string-keyed companion object.');
  }
  return Map<String, Object?>.from(value);
}

void _same(Object? expected, Object? actual, String message) {
  if (docsSurfaceJsonSha256(expected) != docsSurfaceJsonSha256(actual)) {
    throw FormatException(message);
  }
}

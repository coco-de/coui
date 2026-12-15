import 'dart:convert';

import '../source/docs_original_button_role.dart';
import 'docs_original_button_role_capture.dart';
import 'docs_surface_capture_request.dart';

/// Original input identity only, never a replacement manifest or source proof.
const kOriginalButtonRoleManifestByteSha256 =
    'fa61ce0c628c81360971893027bed15283a72dd42873b6214acaa59ebb41d6cb';

/// One predeclared contiguous window after the complete original90 is checked.
final class DocsOriginalButtonRoleBatchRange {
  factory DocsOriginalButtonRoleBatchRange({
    required List<DocsOriginalButtonRoleCase> fullCases,
    required String fullCaseBookByteSha256,
    required String originalManifestByteSha256,
    required String sourceHead,
    required String sourceTree,
    required int startInclusive,
    required int endExclusive,
  }) {
    if (fullCases.length != 90 ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(fullCaseBookByteSha256) ||
        originalManifestByteSha256 != kOriginalButtonRoleManifestByteSha256 ||
        !RegExp(r'^[0-9a-f]{40}$').hasMatch(sourceHead) ||
        !RegExp(r'^[0-9a-f]{40}$').hasMatch(sourceTree)) {
      throw const FormatException(
        'Complete original90 input identity required.',
      );
    }
    requireOriginalVariantRowRoleCohort(fullCases);
    for (final roleCase in fullCases) {
      roleCase.requireCurrent();
      final identity = roleCase.originalRequest.identity.toJson();
      if (identity['sourceHead'] != sourceHead ||
          identity['sourceTree'] != sourceTree) {
        throw const FormatException('Batch source head/tree changed.');
      }
    }
    if (startInclusive < 0 ||
        startInclusive % 30 != 0 ||
        endExclusive != startInclusive + 30 ||
        endExclusive > 90) {
      throw const FormatException(
        'An aligned original30 half-open range required.',
      );
    }
    return DocsOriginalButtonRoleBatchRange._(
      List.unmodifiable(fullCases.map((c) => jsonEncode(c.toJson()))),
      fullCaseBookByteSha256,
      originalManifestByteSha256,
      sourceHead,
      sourceTree,
      startInclusive,
      endExclusive,
    );
  }

  DocsOriginalButtonRoleBatchRange._(
    this._caseLiterals,
    this.fullCaseBookByteSha256,
    this.originalManifestByteSha256,
    this.sourceHead,
    this.sourceTree,
    this.startInclusive,
    this.endExclusive,
  );

  /// No options preserves every existing default cohort and output path.
  static DocsOriginalButtonRoleBatchRange? optional({
    required String? start,
    required String? end,
    required List<DocsOriginalButtonRoleCase> fullCases,
    required String fullCaseBookByteSha256,
    required String originalManifestByteSha256,
    required String sourceHead,
    required String sourceTree,
  }) {
    if (start == null && end == null) {
      return null;
    }
    final decimal = RegExp(r'^(0|[1-9][0-9]*)$');
    if (start == null ||
        end == null ||
        !decimal.hasMatch(start) ||
        !decimal.hasMatch(end)) {
      throw const FormatException(
        'Both explicit decimal batch endpoints required.',
      );
    }
    return DocsOriginalButtonRoleBatchRange(
      fullCases: fullCases,
      fullCaseBookByteSha256: fullCaseBookByteSha256,
      originalManifestByteSha256: originalManifestByteSha256,
      sourceHead: sourceHead,
      sourceTree: sourceTree,
      startInclusive: int.parse(start),
      endExclusive: int.parse(end),
    );
  }

  final List<String> _caseLiterals;
  final String fullCaseBookByteSha256;
  final String originalManifestByteSha256;
  final String sourceHead;
  final String sourceTree;
  final int startInclusive;
  final int endExclusive;

  List<int> get globalIndices => List.unmodifiable([
    for (var index = startInclusive; index < endExclusive; index++) index,
  ]);

  DocsOriginalButtonRoleCase _case(int index) =>
      DocsOriginalButtonRoleCase.fromJson(jsonDecode(_caseLiterals[index]));

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': 'original-docs-button-role-batch-range-v1',
    'fullCaseBookByteSha256': fullCaseBookByteSha256,
    'originalManifestByteSha256': originalManifestByteSha256,
    'sourceHead': sourceHead,
    'sourceTree': sourceTree,
    'fullOriginalEntryCount': 90,
    'startInclusive': startInclusive,
    'endExclusive': endExclusive,
    'expectedEntryCount': 30,
    'plannedGlobalIndices': globalIndices,
    'plannedOriginalEntryKeys': [
      for (final index in globalIndices) _case(index).originalKey,
    ],
  };
}

/// File-backed historical data only. This never certifies a live producer EOF.
/// Actual JSON rows are validated with the existing DTO and retained unchanged.
final class DocsOriginalButtonRoleCaptureBatch {
  factory DocsOriginalButtonRoleCaptureBatch({
    required DocsOriginalButtonRoleBatchRange range,
    required String platform,
    required String terminal,
    required String? failure,
    required List<int> captureBytes,
    required String captureFileMode,
  }) {
    if (!const {'web', 'flutter'}.contains(platform) ||
        !const {'running', 'completed', 'failed'}.contains(terminal) ||
        (terminal == 'failed'
            ? failure == null || failure.trim().isEmpty
            : failure != null) ||
        !RegExp(r'^0o[0-7]{3,4}$').hasMatch(captureFileMode)) {
      throw const FormatException(
        'Closed batch terminal/platform/file mode required.',
      );
    }
    final rows = jsonDecode(utf8.decode(captureBytes));
    if (rows is! List ||
        rows.length > 30 ||
        (terminal == 'completed' && rows.length != 30)) {
      throw const FormatException('Actual batch capture prefix required.');
    }
    for (final (offset, row) in rows.indexed) {
      // Parse only transport data, not the live scene/owner used by a producer.
      // Sealed history remains serializable after live owner retirement.
      final capture = DocsOriginalButtonRoleCapture.fromJson(
        row,
        roleCase: range._case(range.startInclusive + offset),
        platform: platform,
      );
      for (final record in capture.records.values) {
        final owner = record.readEvent?['ownerEvidence'];
        if (record.readEvent != null &&
            (owner is! Map ||
                unproved.keys.any((key) => owner[key] != false))) {
          throw const FormatException(
            'Batch record cannot grant source authority.',
          );
        }
      }
    }
    final metadata = {
      'schemaVersion': 1,
      'kind': 'original-docs-button-role-capture-batch-v1',
      'range': range.toJson(),
      'platform': platform,
      'terminal': terminal,
      'failure': failure,
      'capturedEntryCount': rows.length,
      'capturedGlobalIndices': [
        for (var offset = 0; offset < rows.length; offset++)
          range.startInclusive + offset,
      ],
      'capturedOriginalEntryKeys': [
        for (var offset = 0; offset < rows.length; offset++)
          range._case(range.startInclusive + offset).originalKey,
      ],
      'capturesRef': {
        'fileName': 'captures.json',
        'sha256': docsSurfaceBytesSha256(captureBytes),
        'bytes': captureBytes.length,
        'mode': captureFileMode,
      },
      ...unproved,
    };
    return DocsOriginalButtonRoleCaptureBatch._(
      range,
      platform,
      terminal,
      rows.length,
      jsonEncode(metadata),
      jsonEncode(rows),
    );
  }

  factory DocsOriginalButtonRoleCaptureBatch.fromJson(
    Object? metadata, {
    required List<DocsOriginalButtonRoleCase> fullCases,
    required String fullCaseBookByteSha256,
    required String originalManifestByteSha256,
    required String sourceHead,
    required String sourceTree,
    required String platform,
    required List<int> captureBytes,
    required String captureFileMode,
  }) {
    if (metadata is! Map ||
        metadata['range'] is! Map ||
        metadata['terminal'] is! String ||
        metadata['failure'] != null && metadata['failure'] is! String) {
      throw const FormatException('Closed original batch metadata required.');
    }
    final rawRange = metadata['range']! as Map;
    if (rawRange['startInclusive'] is! int ||
        rawRange['endExclusive'] is! int) {
      throw const FormatException('Integer batch endpoints required.');
    }
    final range = DocsOriginalButtonRoleBatchRange(
      fullCases: fullCases,
      fullCaseBookByteSha256: fullCaseBookByteSha256,
      originalManifestByteSha256: originalManifestByteSha256,
      sourceHead: sourceHead,
      sourceTree: sourceTree,
      startInclusive: rawRange['startInclusive']! as int,
      endExclusive: rawRange['endExclusive']! as int,
    );
    final result = DocsOriginalButtonRoleCaptureBatch(
      range: range,
      platform: platform,
      terminal: metadata['terminal']! as String,
      failure: metadata['failure'] as String?,
      captureBytes: captureBytes,
      captureFileMode: captureFileMode,
    );
    if (docsSurfaceJsonSha256(metadata) !=
        docsSurfaceJsonSha256(result.toJson())) {
      throw const FormatException(
        'Batch provenance/file/actual capture roster changed.',
      );
    }
    return result;
  }

  DocsOriginalButtonRoleCaptureBatch._(
    this.range,
    this.platform,
    this.terminal,
    this.capturedEntryCount,
    this._metadataLiteral,
    this._captureLiteral,
  );

  static const unproved = <String, bool>{
    'sourceAuthenticated': false,
    'sharedCaseAuthenticated': false,
    'sharedFrameProved': false,
    'constraintCorrespondenceProved': false,
    'textScaleEquivalenceProved': false,
    'cropCorrespondenceProved': false,
    'wholePaintExtentProved': false,
    'pairEligible': false,
  };
  final DocsOriginalButtonRoleBatchRange range;
  final String platform;
  final String terminal;
  final int capturedEntryCount;
  final String _metadataLiteral;
  final String _captureLiteral;

  Map<String, Object?> toJson() =>
      (jsonDecode(_metadataLiteral) as Map).cast<String, Object?>();

  List<Object?> get captureRows =>
      (jsonDecode(_captureLiteral) as List).cast<Object?>();
}

/// Reassembles actual data in declared original order, with no fabricated rows.
/// The resulting array is input to the unchanged ordinary numeric comparator.
List<Object?> aggregateDocsOriginalButtonRoleBatches({
  required List<DocsOriginalButtonRoleCase> fullCases,
  required String fullCaseBookByteSha256,
  required String originalManifestByteSha256,
  required String sourceHead,
  required String sourceTree,
  required String platform,
  required List<DocsOriginalButtonRoleCaptureBatch> batches,
}) {
  if (batches.length != 3) {
    throw const FormatException('Three complete original30 batches required.');
  }
  final ordered = [...batches]
    ..sort((a, b) => a.range.startInclusive.compareTo(b.range.startInclusive));
  final result = <Object?>[];
  var next = 0;
  for (final batch in ordered) {
    final expected = DocsOriginalButtonRoleBatchRange(
      fullCases: fullCases,
      fullCaseBookByteSha256: fullCaseBookByteSha256,
      originalManifestByteSha256: originalManifestByteSha256,
      sourceHead: sourceHead,
      sourceTree: sourceTree,
      startInclusive: next,
      endExclusive: next + 30,
    );
    if (batch.terminal != 'completed' ||
        batch.capturedEntryCount != 30 ||
        batch.platform != platform ||
        docsSurfaceJsonSha256(batch.range.toJson()) !=
            docsSurfaceJsonSha256(expected.toJson())) {
      throw const FormatException(
        'Gap, overlap, partial batch or input epoch mismatch.',
      );
    }
    result.addAll(batch.captureRows);
    next = batch.range.endExclusive;
  }
  if (next != 90 || result.length != 90) {
    throw const FormatException('Exact original90 coverage required.');
  }
  return List.unmodifiable(result);
}

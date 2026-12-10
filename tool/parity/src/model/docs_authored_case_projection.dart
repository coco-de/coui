import 'dart:convert';

import 'docs_authored_variant_row_case.dart';
import 'docs_surface_capture_request.dart';

/// Historical data from a known invocation. JSON cannot create its live stage.
final class DocsAuthoredCaseProjection {
  DocsAuthoredCaseProjection({
    required this.authoredCase,
    required this.runId,
    required this.platform,
    required this.sourceSha256,
    required Map<String, Object?> actualSemanticDeclaration,
    required this.normalSceneFactoryCalls,
  }) {
    if (!authoredCase.supported ||
        runId.trim().isEmpty ||
        !const {'flutter', 'web'}.contains(platform) ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(sourceSha256) ||
        normalSceneFactoryCalls != 1) {
      throw const FormatException(
        'Exact original authored-case data required.',
      );
    }
    authoredCase.requireSemanticFacts(actualSemanticDeclaration);
  }

  factory DocsAuthoredCaseProjection.fromJson(
    Object? value, {
    required DocsAuthoredVariantRowCase authoredCase,
  }) {
    if (value is! Map<String, Object?> ||
        value['runId'] is! String ||
        value['platform'] is! String ||
        value['sourceSha256'] is! String ||
        value['semanticDeclaration'] is! Map<String, Object?> ||
        value['normalSceneFactoryCalls'] is! int) {
      throw const FormatException('Literal authored-case projection required.');
    }
    final result = DocsAuthoredCaseProjection(
      authoredCase: authoredCase,
      runId: value['runId']! as String,
      platform: value['platform']! as String,
      sourceSha256: value['sourceSha256']! as String,
      actualSemanticDeclaration:
          value['semanticDeclaration']! as Map<String, Object?>,
      normalSceneFactoryCalls: value['normalSceneFactoryCalls']! as int,
    );
    if (docsSurfaceJsonSha256(result.toJson()) !=
        docsSurfaceJsonSha256(value)) {
      throw const FormatException(
        'Changed or unknown authored-case projection.',
      );
    }
    return result;
  }

  static const namespace = 'docs-authored-variant-row-case-v1';
  final DocsAuthoredVariantRowCase authoredCase;
  final String runId;
  final String platform;
  final String sourceSha256;
  final int normalSceneFactoryCalls;

  String get sha256 => docsSurfaceJsonSha256(toJson());

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': 'historical-docs-authored-case-projection',
    'namespace': namespace,
    'scope': 'accepted-normal-return-authored-case-only',
    'runId': runId,
    'originalKey': authoredCase.key,
    'slot': authoredCase.slot,
    'platform': platform,
    'authoredCaseSha256': authoredCase.sha256,
    'requestSha256': authoredCase.request.sha256,
    'sourceSha256': sourceSha256,
    'normalEntry': platform == 'flutter'
        ? 'renderFlutterScene'
        : 'renderWebScene',
    'normalSceneFactoryCalls': normalSceneFactoryCalls,
    // The current normal stage does not instrument its internal props builder.
    'internalPropsFactoryCalls': 'unobserved',
    'semanticDeclaration': authoredCase.semanticDeclaration,
    ...kDocsAuthoredCaseUnprovedGates,
  };

  /// A literal guard acknowledgment is still data. Root must call its retained
  /// same-session guard and hold the actual invocation, never load this later.
  Map<String, Object?> currentnessAcknowledgment() => {
    'schemaVersion': 1,
    'kind': 'historical-docs-authored-case-currentness',
    'namespace': namespace,
    'runId': runId,
    'originalKey': authoredCase.key,
    'slot': authoredCase.slot,
    'platform': platform,
    'authoredCaseSha256': authoredCase.sha256,
    'projectionValueSha256': sha256,
    // Byte correlation with the actual returned literal, never authority.
    'projectionLiteralSha256': docsSurfaceBytesSha256(
      utf8.encode(jsonEncode(toJson())),
    ),
    ...kDocsAuthoredCaseUnprovedGates,
  };
}

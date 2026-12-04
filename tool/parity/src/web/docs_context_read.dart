import '../model/docs_surface_capture_request.dart';
import '../model/docs_surface_context_audit.dart';

/// Validates a separately persisted actual read, not a source authenticator.
final class DocsContextRead {
  const DocsContextRead(this.context, this.reason);
  final DocsSurfaceContextFacts? context;
  final String? reason;
}

DocsSurfaceCaptureRecord validateDocsContextSourceRead(
  Object? value, {
  required DocsSurfaceCaptureRequest request,
}) {
  final packet = _packet(value, request, const {
    'schemaVersion',
    'requestValueSha256',
    'sourceRecord',
  });
  final record = DocsSurfaceCaptureRecord.fromJson(
    packet['sourceRecord'],
    request: request,
  );
  if (record.readEvent == null || record.observation.platform != 'web') {
    throw const FormatException('An actual Web source read is required.');
  }
  return record;
}

DocsContextRead validateDocsContextRead(
  Object? value, {
  required DocsSurfaceCaptureRequest request,
  required DocsSurfaceCaptureRecord sourceRecord,
}) {
  final packet = _packet(value, request, const {
    'schemaVersion',
    'requestValueSha256',
    'sourceRecord',
    'context',
    'reason',
  });
  final actual = DocsSurfaceCaptureRecord.fromJson(
    packet['sourceRecord'],
    request: request,
  );
  if (actual.readEvent == null ||
      sourceRecord.readEvent == null ||
      docsSurfaceJsonSha256(actual.toJson()) !=
          docsSurfaceJsonSha256(sourceRecord.toJson())) {
    throw const FormatException('Context and original source record differ.');
  }
  if (packet['context'] == null) {
    final reason = packet['reason'];
    if (reason is! String || reason.isEmpty) {
      throw const FormatException('An unavailable context needs its reason.');
    }
    return DocsContextRead(null, reason);
  }
  if (packet['reason'] != null) {
    throw const FormatException('An available context cannot claim failure.');
  }
  final facts = DocsSurfaceContextFacts.fromJson(packet['context']);
  if (facts.platform != 'web' || sourceRecord.observation.platform != 'web') {
    throw const FormatException('Context and source platform differ.');
  }
  return DocsContextRead(facts, null);
}

Map<String, Object?> _packet(
  Object? value,
  DocsSurfaceCaptureRequest request,
  Set<String> keys,
) {
  if (value is! Map ||
      value.length != keys.length ||
      !keys.every(value.containsKey) ||
      value['schemaVersion'] is! int ||
      value['schemaVersion'] != 1 ||
      value['requestValueSha256'] != request.sha256) {
    throw const FormatException('A closed original context read is required.');
  }
  return Map<String, Object?>.from(value);
}

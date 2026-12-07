import 'dart:convert';

import 'docs_measurement_frame.dart';
import 'docs_measurement_frame_context_request.dart';
import 'docs_surface_capture_request.dart';
import 'matrix_entry.dart';

const kDocsFrameContextBooksElementId = '__COUI_DOCS_FRAME_CONTEXT_BOOKS_V1__';
const kDocsFrameContextBooksPayloadType =
    'application/vnd.coui.docs-frame-context-books+json';

/// Allocation bound per WHOLE literal file, never permission to subset a book.
const int kDocsFrameContextMaximumFileBytes = 16 * 1024 * 1024;
const _kNames = ['manifest', 'frameBook', 'companionBook'];

/// Explicit new-root declaration and verified complete literal input files.
/// Byte SHA and typed value digests are different encodings, neither is auth.
final class DocsMeasurementFrameContextTransport {
  DocsMeasurementFrameContextTransport._(
    this.entries,
    this.frameBook,
    this.companionBook,
    this.request,
    this.literalBytes,
  );

  factory DocsMeasurementFrameContextTransport.decode({
    required Map<String, Object?> config,
    required Object? head,
  }) {
    _closed(config, {'docsMeasurementFrameContext'});
    final declaration = _map(config['docsMeasurementFrameContext']);
    _closed(declaration, {'schemaVersion', 'books', 'descriptor'});
    _version(declaration['schemaVersion']);
    final references = _map(declaration['books']);
    _closed(references, _kNames.toSet());
    final payload = _map(head);
    _closed(payload, {
      'schemaVersion',
      'manifestBase64',
      'frameBookBase64',
      'companionBookBase64',
    });
    _version(payload['schemaVersion']);
    final bytes = <String, List<int>>{};
    for (final name in _kNames) {
      final reference = _map(references[name]);
      _closed(reference, {'sha256', 'bytes'});
      final sha = reference['sha256'];
      final length = reference['bytes'];
      final encoded = payload['${name}Base64'];
      if (sha is! String ||
          !RegExp(r'^[0-9a-f]{64}$').hasMatch(sha) ||
          length is! int ||
          length <= 0 ||
          length > kDocsFrameContextMaximumFileBytes ||
          encoded is! String ||
          encoded.length != 4 * ((length + 2) ~/ 3) ||
          !RegExp(r'^[A-Za-z0-9+/]*={0,2}$').hasMatch(encoded)) {
        throw const FormatException(
          'Invalid bounded whole context-book input.',
        );
      }
      final decoded = base64.decode(encoded);
      if (decoded.length != length ||
          base64.encode(decoded) != encoded ||
          docsSurfaceBytesSha256(decoded) != sha) {
        throw FormatException(
          'Literal context input length/SHA changed: $name',
        );
      }
      bytes[name] = List<int>.unmodifiable(decoded);
    }
    final entries = _manifest(bytes['manifest']!);
    final manifestSha = docsSurfaceBytesSha256(bytes['manifest']!);
    final frames = DocsMeasurementFrameBook.fromJson(
      jsonDecode(utf8.decode(bytes['frameBook']!)),
    )..requireOriginal(entries: entries, actualManifestSha256: manifestSha);
    final companion = DocsMeasurementFrameContextBook.fromJson(
      jsonDecode(utf8.decode(bytes['companionBook']!)),
      frameBook: frames,
      originalEntries: entries,
      actualManifestSha256: manifestSha,
    );
    final descriptor = _map(declaration['descriptor']);
    final entry = MatrixEntry.fromJson(descriptor);
    _same(
      descriptor,
      entry.toJson(),
      'Original descriptor round trip changed.',
    );
    final request = companion.requestFor(entry);
    request.frameCase.requireScene(request.scene);
    return DocsMeasurementFrameContextTransport._(
      List.unmodifiable(entries),
      frames,
      companion,
      request,
      Map.unmodifiable(bytes),
    );
  }

  final List<MatrixEntry> entries;
  final DocsMeasurementFrameBook frameBook;
  final DocsMeasurementFrameContextBook companionBook;
  final DocsMeasurementFrameContextRequest request;
  final Map<String, List<int>> literalBytes;

  Map<String, Object?> get eventRequest => {
    'schemaVersion': 1,
    'quantityId': DocsMeasurementFrameContextBook.quantity,
    'key': request.key,
    'companionBookValueSha256': docsSurfaceJsonSha256(companionBook.toJson()),
    'companionRequestValueSha256': request.sha256,
  };

  void requireEventRequest(Object? value) {
    final actual = _map(value);
    _closed(actual, {
      'schemaVersion',
      'quantityId',
      'key',
      'companionBookValueSha256',
      'companionRequestValueSha256',
    });
    _version(actual['schemaVersion']);
    _same(actual, eventRequest, 'Frame context event request changed.');
  }
}

/// Creates a data-only HEAD node from the exact retained bytes.
/// Every file/link/whole roster is decoded before any HTML is returned.
({Map<String, Object?> books, String html})
createDocsMeasurementFrameContextBooksBootdata({
  required List<int> manifest,
  required List<int> frameBook,
  required List<int> companionBook,
}) {
  final files = {
    'manifest': manifest,
    'frameBook': frameBook,
    'companionBook': companionBook,
  };
  for (final file in files.values) {
    if (file.isEmpty ||
        file.length > kDocsFrameContextMaximumFileBytes ||
        file.any((byte) => byte < 0 || byte > 255)) {
      throw const FormatException('Invalid whole context input file bytes.');
    }
  }
  final references = <String, Object?>{
    for (final item in files.entries)
      item.key: Map<String, Object?>.unmodifiable({
        'sha256': docsSurfaceBytesSha256(item.value),
        'bytes': item.value.length,
      }),
  };
  final payload = {
    'schemaVersion': 1,
    for (final item in files.entries)
      '${item.key}Base64': base64.encode(item.value),
  };
  final entries = _manifest(manifest);
  DocsMeasurementFrameContextTransport.decode(
    config: {
      'docsMeasurementFrameContext': {
        'schemaVersion': 1,
        'books': references,
        'descriptor': entries.first.toJson(),
      },
    },
    head: payload,
  );
  return (
    books: Map.unmodifiable(references),
    html:
        '<script id="$kDocsFrameContextBooksElementId" '
        'type="$kDocsFrameContextBooksPayloadType">'
        '${jsonEncode(payload)}</script>',
  );
}

List<MatrixEntry> _manifest(List<int> bytes) {
  final envelope = _map(jsonDecode(utf8.decode(bytes)));
  _closed(envelope, {'entries'});
  final rows = envelope['entries'];
  if (rows is! List || rows.isEmpty) {
    throw const FormatException(
      'A nonempty whole original manifest is required.',
    );
  }
  final entries = <MatrixEntry>[];
  final keys = <String>{};
  for (final row in rows) {
    final descriptor = _map(row);
    final entry = MatrixEntry.fromJson(descriptor);
    _same(descriptor, entry.toJson(), 'Original manifest entry changed.');
    if (!keys.add(entry.key)) {
      throw const FormatException('Duplicate original manifest key.');
    }
    entries.add(entry);
  }
  return entries;
}

Map<String, Object?> _map(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('Expected a context-transport object.');
  }
  return Map<String, Object?>.from(value);
}

void _closed(Map<String, Object?> value, Set<String> keys) {
  if (value.length != keys.length || !keys.containsAll(value.keys)) {
    throw const FormatException('Unknown or missing context-transport fields.');
  }
}

void _version(Object? value) {
  if (value is! int || value != 1) {
    throw const FormatException('Unknown context-transport version.');
  }
}

void _same(Object? left, Object? right, String message) {
  if (docsSurfaceJsonSha256(left) != docsSurfaceJsonSha256(right)) {
    throw FormatException(message);
  }
}

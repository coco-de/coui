import 'dart:convert';
import 'dart:typed_data';

import 'docs_normal_capture_context.dart';
import 'docs_surface_capture_request.dart';
import 'docs_variant_row_body.dart';
import 'matrix_entry.dart';

/// Independent ordinary-body namespace; it is not an authored frame.
const kDocsVariantRowSurfaceQuantity =
    'docs-original-variant-row-selected-surface-v1-unpaired';
const kDocsVariantRowSurfaceEvent =
    'coui-docs-original-variant-row-selected-surface-v1-read';
const kDocsVariantRowSurfaceHeadId =
    'coui-docs-original-variant-row-surface-books-v1';
const kDocsVariantRowSurfaceHeadType =
    'application/vnd.coui.docs-variant-row-surface-books+json';

/// Actual ordinary harness policy, independent of canonical still captures.
const kDocsVariantRowSurfaceHarnessPolicy = <String, Object?>{
  'schemaVersion': 1,
  'animationPolicy': 'normal-with-real-finite-animation-settlement',
  'animationFreezeCss': '',
  'caretStyle': '',
};

/// Emits complete exact input bytes, without a renderer or a factory call.
({Map<String, Object?> books, String html})
createDocsVariantRowSurfaceBootdata({
  required List<int> manifest,
  required List<int> bodyBook,
}) {
  Map<String, Object?> raw(List<int> bytes) => {
    'sha256': docsSurfaceBytesSha256(bytes),
    'byteLength': bytes.length,
    'base64': base64Encode(bytes),
  };
  final head = <String, Object?>{
    'schemaVersion': 1,
    'quantityId': kDocsVariantRowSurfaceQuantity,
    'manifest': raw(manifest),
    'bodyBook': raw(bodyBook),
  };
  Map<String, Object?> reference(String name) => {
    'kind': 'embeddedBase64',
    'elementId': kDocsVariantRowSurfaceHeadId,
    'slot': name,
    'sha256': (head[name]! as Map)['sha256'],
    'byteLength': (head[name]! as Map)['byteLength'],
  };
  final books = <String, Object?>{
    'manifest': reference('manifest'),
    'bodyBook': reference('bodyBook'),
  };
  return (
    books: books,
    html:
        '<script id="$kDocsVariantRowSurfaceHeadId" '
        'type="$kDocsVariantRowSurfaceHeadType">'
        '${jsonEncode(head)}</script>',
  );
}

/// Closed whole-roster transport. Hashes declare inputs, not authentication.
final class DocsVariantRowSurfaceTransport {
  DocsVariantRowSurfaceTransport._(
    this.book,
    this.bodyCase,
    this.books, [
    this.contextProfile,
  ]);

  factory DocsVariantRowSurfaceTransport.decode({
    required Map<String, Object?> config,
    required Object? head,
  }) => DocsVariantRowSurfaceTransport._decode(
    config: config,
    head: head,
    contextMode: false,
  );

  /// Separate closed route; the original route never infers this mode.
  factory DocsVariantRowSurfaceTransport.decodeContext({
    required Map<String, Object?> config,
    required Object? head,
  }) => DocsVariantRowSurfaceTransport._decode(
    config: config,
    head: head,
    contextMode: true,
  );

  factory DocsVariantRowSurfaceTransport._decode({
    required Map<String, Object?> config,
    required Object? head,
    required bool contextMode,
  }) {
    final namespace = contextMode
        ? 'docsVariantRowContext'
        : 'docsVariantRowSurface';
    _closed(config, {namespace});
    final value = _object(config[namespace]);
    _closed(value, {
      'schemaVersion',
      'books',
      'descriptor',
      'harnessPolicy',
      if (contextMode) 'contextProfile',
    });
    final DocsNormalCaptureProfile? profile;
    if (contextMode) {
      final name = value['contextProfile'];
      if (name is! String) {
        throw const FormatException(
          'Explicit normal context profile required.',
        );
      }
      profile = DocsNormalCaptureProfile.fromName(name);
    } else {
      profile = null;
    }
    final policy = _object(value['harnessPolicy']);
    if (policy['schemaVersion'] is! int || policy['schemaVersion'] != 1) {
      throw const FormatException('Unknown ordinary harness policy version.');
    }
    _same(policy, kDocsVariantRowSurfaceHarnessPolicy);
    if (value['schemaVersion'] is! int || value['schemaVersion'] != 1) {
      throw const FormatException('Unknown ordinary runtime config.');
    }
    final envelope = _object(head);
    _closed(envelope, const {
      'schemaVersion',
      'quantityId',
      'manifest',
      'bodyBook',
    });
    if (envelope['schemaVersion'] is! int ||
        envelope['schemaVersion'] != 1 ||
        envelope['quantityId'] != kDocsVariantRowSurfaceQuantity) {
      throw const FormatException('Wrong ordinary book namespace.');
    }
    final refs = _object(value['books']);
    _closed(refs, const {'manifest', 'bodyBook'});
    Uint8List bytes(String name) {
      final raw = _object(envelope[name]);
      final ref = _object(refs[name]);
      _closed(raw, const {'sha256', 'byteLength', 'base64'});
      _closed(ref, const {'kind', 'elementId', 'slot', 'sha256', 'byteLength'});
      if (ref['kind'] != 'embeddedBase64' ||
          ref['elementId'] != kDocsVariantRowSurfaceHeadId ||
          ref['slot'] != name ||
          raw['base64'] is! String ||
          raw['byteLength'] is! int ||
          ref['byteLength'] is! int ||
          (raw['byteLength']! as int) <= 0 ||
          ref['byteLength'] != raw['byteLength'] ||
          ref['sha256'] != raw['sha256']) {
        throw const FormatException('Closed exact ordinary book ref required.');
      }
      final result = base64Decode(raw['base64']! as String);
      if (base64Encode(result) != raw['base64'] ||
          result.length != raw['byteLength'] ||
          docsSurfaceBytesSha256(result) != raw['sha256']) {
        throw const FormatException('Ordinary input bytes changed.');
      }
      return result;
    }

    final manifest = bytes('manifest');
    final rawManifest = _object(jsonDecode(utf8.decode(manifest)));
    _closed(rawManifest, const {'entries'});
    final originals = rawManifest['entries'];
    if (originals is! List || originals.isEmpty) {
      throw const FormatException('Whole original manifest required.');
    }
    final entries = <MatrixEntry>[];
    for (final original in originals) {
      final row = _object(original);
      final entry = MatrixEntry.fromJson(row);
      _same(row, entry.toJson());
      entries.add(entry);
    }
    final book =
        DocsVariantRowBodyBook.fromJson(
          jsonDecode(utf8.decode(bytes('bodyBook'))),
        )..requireOriginal(
          entries: entries,
          actualManifestSha256: docsSurfaceBytesSha256(manifest),
        );
    final descriptor = _object(value['descriptor']);
    final entry = MatrixEntry.fromJson(descriptor);
    _same(descriptor, entry.toJson());
    final bodyCase = book.caseFor(entry);
    _same(bodyCase.originalRequest.descriptor, descriptor);
    final first = book.cases.first.originalRequest.identity.toJson();
    for (final row in book.cases) {
      final identity = row.originalRequest.identity.toJson();
      if (identity['sourceHead'] != first['sourceHead'] ||
          identity['sourceTree'] != first['sourceTree']) {
        throw const FormatException('Mixed ordinary source epochs.');
      }
      if (profile != null) {
        DocsNormalCaptureProfile.fromRequest(row.originalRequest);
      }
    }
    return DocsVariantRowSurfaceTransport._(
      book,
      bodyCase,
      Map.unmodifiable(refs),
      profile,
    );
  }

  final DocsVariantRowBodyBook book;
  final DocsVariantRowBodyCase bodyCase;
  final Map<String, Object?> books;
  final DocsNormalCaptureProfile? contextProfile;
  String get bookValueSha256 => docsSurfaceJsonSha256(book.toJson());
  Map<String, Object?> get eventRequest => {
    'schemaVersion': 1,
    'quantityId': kDocsVariantRowSurfaceQuantity,
    'key': bodyCase.key,
    'bodyBookValueSha256': bookValueSha256,
    'bodyCaseValueSha256': bodyCase.caseSha256,
  };

  void requireEventRequest(Map<String, Object?> actual) {
    _closed(actual, eventRequest.keys.toSet());
    _same(actual, eventRequest);
  }
}

Map<String, Object?> _object(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('String-keyed ordinary object required.');
  }
  return Map<String, Object?>.from(value);
}

void _closed(Map<String, Object?> value, Set<String> keys) {
  if (value.length != keys.length || !value.keys.toSet().containsAll(keys)) {
    throw const FormatException('Unknown or missing ordinary fields.');
  }
}

void _same(Object? actual, Object? expected) {
  if (docsSurfaceJsonSha256(actual) != docsSurfaceJsonSha256(expected)) {
    throw const FormatException('Ordinary declaration changed.');
  }
}

/// Explicit whole-book bootdata for the new authored frame quantity only.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:universal_web/web.dart' as web;

import '../model/docs_measurement_frame.dart';
import '../model/docs_surface_capture_request.dart';

const kDocsMeasurementFrameBookElementId =
    'coui-docs-measurement-frame-book-v1';
const kDocsMeasurementFrameBookPayloadType =
    'application/vnd.coui.docs-measurement-frame-book.base64';

/// Explicit transport allocation bound, not a measurement/style criterion.
const int kDocsMeasurementFrameBookMaximumBytes = 16 * 1024 * 1024;

/// Used only by an explicit normal HTML producer, before client execution.
/// The payload preserves the entire original raw file, not re-encoded JSON.
({Map<String, Object?> bookRef, String html})
createDocsMeasurementFrameBookBootdata(List<int> rawBytes) {
  if (rawBytes.isEmpty ||
      rawBytes.length > kDocsMeasurementFrameBookMaximumBytes ||
      rawBytes.any((byte) => byte < 0 || byte > 255)) {
    throw const FormatException('Invalid bounded whole-frame-book bytes.');
  }
  final bytes = Uint8List.fromList(rawBytes);
  DocsMeasurementFrameBook.fromJson(jsonDecode(utf8.decode(bytes)));
  final reference = Map<String, Object?>.unmodifiable({
    'kind': 'embeddedBase64',
    'elementId': kDocsMeasurementFrameBookElementId,
    'sha256': docsSurfaceBytesSha256(bytes),
    'byteLength': bytes.length,
  });
  final encoded = base64.encode(bytes);
  final html =
      '<script id="$kDocsMeasurementFrameBookElementId" '
      'type="$kDocsMeasurementFrameBookPayloadType">$encoded</script>';
  return (bookRef: reference, html: html);
}

/// Ordinary and existing inline configurations keep their direct main path.
bool hasDocsMeasurementFrameBookReference(Map<String, Object?> config) {
  final frame = config['docsMeasurementFrame'];
  return frame is Map && frame.containsKey('bookRef');
}

/// Pure byte/ref validation is also usable by future VM transport controls.
/// Successful decode is data integrity, not source authentication.
DocsMeasurementFrameBook decodeDocsMeasurementFrameBookBootdata({
  required Map<String, Object?> bookRef,
  required String encoded,
}) {
  final byteLength = _requireReference(bookRef);
  final encodedLength = 4 * ((byteLength + 2) ~/ 3);
  if (encoded.length != encodedLength ||
      !RegExp(r'^[A-Za-z0-9+/]*={0,2}$').hasMatch(encoded)) {
    throw const FormatException('Invalid whole-frame-book base64 payload.');
  }
  final bytes = base64.decode(encoded);
  if (bytes.length != byteLength ||
      base64.encode(bytes) != encoded ||
      docsSurfaceBytesSha256(bytes) != bookRef['sha256']) {
    throw const FormatException('Whole-frame-book length or raw SHA changed.');
  }
  return DocsMeasurementFrameBook.fromJson(jsonDecode(utf8.decode(bytes)));
}

/// Consumes exactly one closed, non-executable HEAD node before Jaspr mounts.
/// This does no fetch, await, factory call, style write or browser mutation.
Map<String, Object?> resolveDocsMeasurementFrameBookBootdata(
  Map<String, Object?> config,
) {
  final frame = _map(config['docsMeasurementFrame']);
  _keys(frame, {'schemaVersion', 'bookRef', 'descriptor'});
  if (frame['schemaVersion'] is! int ||
      frame['schemaVersion'] != 1 ||
      frame['descriptor'] is! Map) {
    throw const FormatException('Invalid closed frame bootdata config.');
  }
  final reference = _map(frame['bookRef']);
  _requireReference(reference);
  final byId = web.document.querySelectorAll(
    '[id="$kDocsMeasurementFrameBookElementId"]',
  );
  final byType = web.document.querySelectorAll(
    'script[type="$kDocsMeasurementFrameBookPayloadType"]',
  );
  final element = web.document.getElementById(
    kDocsMeasurementFrameBookElementId,
  );
  if (byId.length != 1 ||
      byType.length != 1 ||
      element == null ||
      !identical(byId.item(0), element) ||
      !identical(byType.item(0), element) ||
      !identical(element.parentNode, web.document.head) ||
      !identical(element.ownerDocument, web.document) ||
      element.namespaceURI != 'http://www.w3.org/1999/xhtml' ||
      element.localName != 'script' ||
      element.attributes.length != 2 ||
      element.getAttribute('id') != kDocsMeasurementFrameBookElementId ||
      element.getAttribute('type') != kDocsMeasurementFrameBookPayloadType ||
      element.childNodes.length != 1 ||
      element.childNodes.item(0)?.nodeType != 3) {
    throw const FormatException(
      'One exact HEAD frame-book payload is required.',
    );
  }
  final payload = element.textContent;
  if (payload == null) {
    throw const FormatException('Whole-frame-book text payload is required.');
  }
  final book = decodeDocsMeasurementFrameBookBootdata(
    bookRef: reference,
    encoded: payload,
  );
  // Complete typed-book projection only. No subset, source relabel or fallback.
  // The unchanged runtime adapter performs its descriptor/scene checks before
  // constructing the normal selection factory input.
  return Map<String, Object?>.unmodifiable({
    ...config,
    'docsMeasurementFrame': {
      'schemaVersion': 1,
      'book': book.toJson(),
      'descriptor': frame['descriptor'],
    },
  });
}

int _requireReference(Map<String, Object?> reference) {
  _keys(reference, {'kind', 'elementId', 'sha256', 'byteLength'});
  final sha = reference['sha256'];
  final byteLength = reference['byteLength'];
  if (reference['kind'] != 'embeddedBase64' ||
      reference['elementId'] != kDocsMeasurementFrameBookElementId ||
      sha is! String ||
      !RegExp(r'^[0-9a-f]{64}$').hasMatch(sha) ||
      byteLength is! int ||
      byteLength <= 0 ||
      byteLength > kDocsMeasurementFrameBookMaximumBytes) {
    throw const FormatException(
      'Invalid closed embedded whole-book reference.',
    );
  }
  return byteLength;
}

Map<String, Object?> _map(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('Expected a string-keyed frame bootdata map.');
  }
  return Map<String, Object?>.from(value);
}

void _keys(Map<String, Object?> value, Set<String> expected) {
  if (value.length != expected.length ||
      !value.keys.toSet().containsAll(expected)) {
    throw const FormatException('Unknown or dual frame bootdata fields.');
  }
}

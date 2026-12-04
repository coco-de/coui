// Actual compiled JS -> dartify metadata boundary. No DOM, normal factory,
// sampler, capture or source-authentication claim is made by this control.
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/matrix_entry.dart';

@JS('globalThis')
external JSObject get _global;
@JS('console.log')
external void _log(JSString value);

Object? _input(String key) => _global.getProperty<JSAny?>(key.toJS).dartify();

void main() {
  final rawBook = _input('__DOCS_SURFACE_BOUNDARY_BOOK__');
  final rawManifest = _input('__DOCS_SURFACE_BOUNDARY_MANIFEST__');
  final rawBytes = _input('__DOCS_SURFACE_BOUNDARY_MANIFEST_BYTES__');
  if (rawManifest is! Map ||
      rawManifest['entries'] is! List ||
      rawBytes is! List) {
    throw const FormatException('Original boundary-control inputs required.');
  }
  final book = DocsSurfaceCaptureBook.fromJson(rawBook);
  final entries = [
    for (final raw in rawManifest['entries']! as List)
      MatrixEntry.fromJson(Map<String, Object?>.from(raw as Map)),
  ];
  book.requireEntries(
    entries,
    actualManifestSha256: docsSurfaceBytesSha256(rawBytes.cast<int>()),
  );
  if (docsSurfaceJsonSha256(rawBook) != docsSurfaceJsonSha256(book.toJson())) {
    throw StateError('Generic JS map changed canonical JSON data.');
  }
  var rejected = false;
  try {
    docsSurfaceJsonSha256(<Object?, Object?>{17: 'not a JSON key'});
  } on FormatException {
    rejected = true;
  }
  if (!rejected) {
    throw StateError('Non-string key was not rejected.');
  }
  _log(
    jsonEncode({
      'kind':
          'Actual JS dartify decoder boundary on original retained metadata',
      'requests': book.requests.length,
      'orderedFullDescriptors': true,
      'canonicalDataPreserved': true,
      'nonStringKeyRejected': rejected,
      'originalBookSourceHead': book.requests.first.identity
          .toJson()['sourceHead'],
      'sourceAuthenticatedEligible': false,
      'producerExecution': false,
    }).toJS,
  );
}

import 'dart:convert';

/// Separate opt-in metadata; legacy runtime payload/reply/receipt stay closed.
const kDocsSurfaceHeadRequest = '__COUI_DOCS_SURFACE_CAPTURE_REQUEST_V1__';

String docsSurfaceRequestHeadScript(Map<String, Object?> declaration) {
  final json = jsonEncode(declaration).replaceAll('<', r'\u003c');
  return '<script>Object.defineProperty('
      'globalThis,${jsonEncode(kDocsSurfaceHeadRequest)},'
      '{value:$json,writable:false,configurable:false});</script>';
}

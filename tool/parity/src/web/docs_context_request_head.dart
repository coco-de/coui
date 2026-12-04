import 'dart:convert';

const kDocsContextHeadRequest = '__COUI_DOCS_CONTEXT_AUDIT_REQUEST_V1__';
const kDocsContextReadFilename = 'docs-context-read.v1.json';
const kDocsContextSourceReadFilename = 'docs-context-source-read.v1.json';

/// Independent opt-in declaration; it adds no legacy config or receipt keys.
String docsContextRequestHeadScript(String requestValueSha256) {
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(requestValueSha256)) {
    throw const FormatException('An original request digest is required.');
  }
  final json = jsonEncode({
    'schemaVersion': 1,
    'requestValueSha256': requestValueSha256,
  });
  return '<script>Object.defineProperty('
      'globalThis,${jsonEncode(kDocsContextHeadRequest)},'
      '{value:$json,writable:false,configurable:false});</script>';
}

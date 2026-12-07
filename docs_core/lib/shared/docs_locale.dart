/// Explicit language paths take precedence over browser preferences. During
/// static rendering and in native previews, the source documents are Korean.
library;

String get docsLanguageCode {
  final uri = Uri.base;
  return (uri.scheme == 'http' || uri.scheme == 'https') && uri.pathSegments.firstOrNull == 'en' ? 'en' : 'ko';
}

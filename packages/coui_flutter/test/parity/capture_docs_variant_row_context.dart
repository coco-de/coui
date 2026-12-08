import 'dart:io';

import '../../../../tool/parity/src/model/docs_normal_capture_context.dart';
import 'capture_docs_variant_row_surface.dart'
    show registerNativeVariantSurfaceCapture;
import 'parity_capture_binding.dart';

const Set<String> _kEnvironmentNames = {
  'PARITY_VARIANT_CONTEXT_MANIFEST',
  'PARITY_VARIANT_CONTEXT_MANIFEST_SHA256',
  'PARITY_VARIANT_CONTEXT_BOOK',
  'PARITY_VARIANT_CONTEXT_BOOK_SHA256',
  'PARITY_VARIANT_CONTEXT_SOURCE_HEAD',
  'PARITY_VARIANT_CONTEXT_SOURCE_TREE',
  'PARITY_VARIANT_CONTEXT_OUT',
  'PARITY_VARIANT_CONTEXT_PROFILE',
};

/// The sibling entry has its own eight required inputs and no ambient mode.
Map<String, String> requireNativeVariantContextEnvironment(
  Map<String, String> environment,
) {
  if (environment.keys.any(
    (name) =>
        name.startsWith('PARITY_VARIANT_CONTEXT_') &&
        !_kEnvironmentNames.contains(name),
  )) {
    throw const FormatException('Unknown normal-context Native input.');
  }
  if (_kEnvironmentNames.any(
    (name) => environment[name] == null || environment[name]!.isEmpty,
  )) {
    throw const FormatException(
      'All eight PARITY_VARIANT_CONTEXT inputs are required.',
    );
  }
  DocsNormalCaptureProfile.fromName(
    environment['PARITY_VARIANT_CONTEXT_PROFILE']!,
  );
  return Map<String, String>.unmodifiable({
    for (final name in _kEnvironmentNames) name: environment[name]!,
  });
}

/// Run explicitly with Flutter's test driver and supplied genuine input files.
/// The default test discovery does not invoke this non-test entry.
void main() {
  ParityCaptureBinding();
  final env = requireNativeVariantContextEnvironment(Platform.environment);
  registerNativeVariantSurfaceCapture(
    manifestPath: env['PARITY_VARIANT_CONTEXT_MANIFEST']!,
    manifestSha256: env['PARITY_VARIANT_CONTEXT_MANIFEST_SHA256']!,
    bodyBookPath: env['PARITY_VARIANT_CONTEXT_BOOK']!,
    bodyBookSha256: env['PARITY_VARIANT_CONTEXT_BOOK_SHA256']!,
    sourceHead: env['PARITY_VARIANT_CONTEXT_SOURCE_HEAD']!,
    sourceTree: env['PARITY_VARIANT_CONTEXT_SOURCE_TREE']!,
    outputPath: env['PARITY_VARIANT_CONTEXT_OUT']!,
    contextProfile: DocsNormalCaptureProfile.fromName(
      env['PARITY_VARIANT_CONTEXT_PROFILE']!,
    ),
  );
}

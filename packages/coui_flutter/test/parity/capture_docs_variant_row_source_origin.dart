import 'dart:io';

import '../../../../tool/parity/src/model/docs_normal_capture_context.dart';
import 'capture_docs_variant_row_surface.dart'
    show registerNativeVariantSourceOriginCapture;
import 'native_live_source_root_actor.dart';
import 'parity_capture_binding.dart';

const _kEnvironmentNames = {
  'PARITY_VARIANT_ORIGIN_MANIFEST',
  'PARITY_VARIANT_ORIGIN_MANIFEST_SHA256',
  'PARITY_VARIANT_ORIGIN_BOOK',
  'PARITY_VARIANT_ORIGIN_BOOK_SHA256',
  'PARITY_VARIANT_ORIGIN_SOURCE_HEAD',
  'PARITY_VARIANT_ORIGIN_SOURCE_TREE',
  'PARITY_VARIANT_ORIGIN_OUT',
  'PARITY_VARIANT_ORIGIN_PROFILE',
  'PARITY_VARIANT_ORIGIN_ROOT_CONFIG',
  'PARITY_VARIANT_ORIGIN_ROOT_CONFIG_SHA256',
};

/// A separate closed opt-in namespace.
/// Old seven/eight-input entries stay exact.
Map<String, String> requireNativeVariantSourceOriginEnvironment(
  Map<String, String> environment,
) {
  if (environment.keys.any(
    (name) =>
        name.startsWith('PARITY_VARIANT_ORIGIN_') &&
        !_kEnvironmentNames.contains(name),
  )) {
    throw const FormatException('Unknown Native source-origin input.');
  }
  if (_kEnvironmentNames.any(
    (name) => environment[name] == null || environment[name]!.isEmpty,
  )) {
    throw const FormatException(
      'All ten PARITY_VARIANT_ORIGIN inputs are required.',
    );
  }
  DocsNormalCaptureProfile.fromName(
    environment['PARITY_VARIANT_ORIGIN_PROFILE']!,
  );
  return Map<String, String>.unmodifiable({
    for (final name in _kEnvironmentNames) name: environment[name],
  });
}

/// Explicit producer only; default `*_test.dart` discovery does not invoke it.
void main() {
  ParityCaptureBinding();
  final env = requireNativeVariantSourceOriginEnvironment(Platform.environment);
  registerNativeVariantSourceOriginCapture(
    manifestPath: env['PARITY_VARIANT_ORIGIN_MANIFEST']!,
    manifestSha256: env['PARITY_VARIANT_ORIGIN_MANIFEST_SHA256']!,
    bodyBookPath: env['PARITY_VARIANT_ORIGIN_BOOK']!,
    bodyBookSha256: env['PARITY_VARIANT_ORIGIN_BOOK_SHA256']!,
    sourceHead: env['PARITY_VARIANT_ORIGIN_SOURCE_HEAD']!,
    sourceTree: env['PARITY_VARIANT_ORIGIN_SOURCE_TREE']!,
    outputPath: env['PARITY_VARIANT_ORIGIN_OUT']!,
    contextProfile: DocsNormalCaptureProfile.fromName(
      env['PARITY_VARIANT_ORIGIN_PROFILE']!,
    ),
    rootConfiguration: NativeDocsLiveSourceRootConfiguration.readSourceOrigin(
      path: env['PARITY_VARIANT_ORIGIN_ROOT_CONFIG']!,
      sha256: env['PARITY_VARIANT_ORIGIN_ROOT_CONFIG_SHA256']!,
    ),
  );
}

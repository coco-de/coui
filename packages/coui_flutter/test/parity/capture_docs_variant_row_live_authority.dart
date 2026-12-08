import 'dart:io';

import '../../../../tool/parity/src/model/docs_normal_capture_context.dart';
import 'capture_docs_variant_row_surface.dart'
    show registerNativeVariantLiveSourceCapture;
import 'native_live_source_root_actor.dart';
import 'parity_capture_binding.dart';

const _kEnvironmentNames = {
  'PARITY_VARIANT_LIVE_MANIFEST',
  'PARITY_VARIANT_LIVE_MANIFEST_SHA256',
  'PARITY_VARIANT_LIVE_BOOK',
  'PARITY_VARIANT_LIVE_BOOK_SHA256',
  'PARITY_VARIANT_LIVE_SOURCE_HEAD',
  'PARITY_VARIANT_LIVE_SOURCE_TREE',
  'PARITY_VARIANT_LIVE_OUT',
  'PARITY_VARIANT_LIVE_PROFILE',
  'PARITY_VARIANT_LIVE_ROOT_CONFIG',
  'PARITY_VARIANT_LIVE_ROOT_CONFIG_SHA256',
};

/// A separate closed opt-in namespace; old seven/eight-input entries stay exact.
Map<String, String> requireNativeVariantLiveSourceEnvironment(
  Map<String, String> environment,
) {
  if (environment.keys.any(
    (name) =>
        name.startsWith('PARITY_VARIANT_LIVE_') &&
        !_kEnvironmentNames.contains(name),
  )) {
    throw const FormatException('Unknown Native live-source input.');
  }
  if (_kEnvironmentNames.any(
    (name) => environment[name] == null || environment[name]!.isEmpty,
  )) {
    throw const FormatException(
      'All ten PARITY_VARIANT_LIVE inputs are required.',
    );
  }
  DocsNormalCaptureProfile.fromName(
    environment['PARITY_VARIANT_LIVE_PROFILE']!,
  );
  return Map<String, String>.unmodifiable({
    for (final name in _kEnvironmentNames) name: environment[name],
  });
}

/// Explicit producer only; default `*_test.dart` discovery does not invoke it.
void main() {
  ParityCaptureBinding();
  final env = requireNativeVariantLiveSourceEnvironment(Platform.environment);
  registerNativeVariantLiveSourceCapture(
    manifestPath: env['PARITY_VARIANT_LIVE_MANIFEST']!,
    manifestSha256: env['PARITY_VARIANT_LIVE_MANIFEST_SHA256']!,
    bodyBookPath: env['PARITY_VARIANT_LIVE_BOOK']!,
    bodyBookSha256: env['PARITY_VARIANT_LIVE_BOOK_SHA256']!,
    sourceHead: env['PARITY_VARIANT_LIVE_SOURCE_HEAD']!,
    sourceTree: env['PARITY_VARIANT_LIVE_SOURCE_TREE']!,
    outputPath: env['PARITY_VARIANT_LIVE_OUT']!,
    contextProfile: DocsNormalCaptureProfile.fromName(
      env['PARITY_VARIANT_LIVE_PROFILE']!,
    ),
    rootConfiguration: NativeDocsLiveSourceRootConfiguration.read(
      path: env['PARITY_VARIANT_LIVE_ROOT_CONFIG']!,
      sha256: env['PARITY_VARIANT_LIVE_ROOT_CONFIG_SHA256']!,
    ),
  );
}

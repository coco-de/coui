import 'dart:io';

import '../../../../tool/parity/src/model/docs_normal_capture_context.dart';
import 'capture_docs_variant_row_surface.dart'
    show registerNativeVariantAuthoredCaseCapture;
import 'native_live_source_root_actor.dart';
import 'parity_capture_binding.dart';

const _kEnvironmentNames = {
  'PARITY_VARIANT_CASE_MANIFEST',
  'PARITY_VARIANT_CASE_MANIFEST_SHA256',
  'PARITY_VARIANT_CASE_BOOK',
  'PARITY_VARIANT_CASE_BOOK_SHA256',
  'PARITY_VARIANT_CASE_SOURCE_HEAD',
  'PARITY_VARIANT_CASE_SOURCE_TREE',
  'PARITY_VARIANT_CASE_OUT',
  'PARITY_VARIANT_CASE_PROFILE',
  'PARITY_VARIANT_CASE_ROOT_CONFIG',
  'PARITY_VARIANT_CASE_ROOT_CONFIG_SHA256',
  'PARITY_VARIANT_CASE_CASE_BOOK',
  'PARITY_VARIANT_CASE_CASE_BOOK_SHA256',
};

const _kRasterEnvironment = 'PARITY_VARIANT_CASE_SELECTED_ROOT_RASTER';
const _kViewportFrameEnvironment = {
  'PARITY_VARIANT_CASE_VIEWPORT_FRAME_SPEC',
  'PARITY_VARIANT_CASE_VIEWPORT_FRAME_SPEC_SHA256',
};

/// A separate closed opt-in namespace.
/// Old seven/eight-input entries stay exact.
Map<String, String> requireNativeVariantAuthoredCaseEnvironment(
  Map<String, String> environment,
) {
  if (environment.keys.any(
    (name) =>
        name.startsWith('PARITY_VARIANT_CASE_') &&
        !_kEnvironmentNames.contains(name) &&
        name != _kRasterEnvironment &&
        !_kViewportFrameEnvironment.contains(name),
  )) {
    throw const FormatException('Unknown Native authored-case input.');
  }
  if (_kEnvironmentNames.any(
    (name) => environment[name] == null || environment[name]!.isEmpty,
  )) {
    throw const FormatException(
      'All twelve PARITY_VARIANT_CASE inputs are required.',
    );
  }
  DocsNormalCaptureProfile.fromName(
    environment['PARITY_VARIANT_CASE_PROFILE']!,
  );
  if (environment.containsKey(_kRasterEnvironment) &&
      environment[_kRasterEnvironment] != '1') {
    throw const FormatException(
      'Explicit selected-root raster opt-in required.',
    );
  }
  final frameInputs = _kViewportFrameEnvironment.where(environment.containsKey);
  if (frameInputs.isNotEmpty &&
      (frameInputs.length != _kViewportFrameEnvironment.length ||
          frameInputs.any((name) => environment[name]!.isEmpty) ||
          environment.containsKey(_kRasterEnvironment))) {
    throw const FormatException(
      'Complete exclusive whole-viewport input required.',
    );
  }
  return Map<String, String>.unmodifiable({
    for (final name in _kEnvironmentNames) name: environment[name],
    if (environment.containsKey(_kRasterEnvironment))
      _kRasterEnvironment: environment[_kRasterEnvironment],
    for (final name in frameInputs) name: environment[name],
  });
}

/// Explicit producer only; default `*_test.dart` discovery does not invoke it.
void main() {
  ParityCaptureBinding();
  final env = requireNativeVariantAuthoredCaseEnvironment(Platform.environment);
  registerNativeVariantAuthoredCaseCapture(
    manifestPath: env['PARITY_VARIANT_CASE_MANIFEST']!,
    manifestSha256: env['PARITY_VARIANT_CASE_MANIFEST_SHA256']!,
    bodyBookPath: env['PARITY_VARIANT_CASE_BOOK']!,
    bodyBookSha256: env['PARITY_VARIANT_CASE_BOOK_SHA256']!,
    sourceHead: env['PARITY_VARIANT_CASE_SOURCE_HEAD']!,
    sourceTree: env['PARITY_VARIANT_CASE_SOURCE_TREE']!,
    outputPath: env['PARITY_VARIANT_CASE_OUT']!,
    authoredCasePath: env['PARITY_VARIANT_CASE_CASE_BOOK']!,
    authoredCaseSha256: env['PARITY_VARIANT_CASE_CASE_BOOK_SHA256']!,
    selectedRootRaster: env[_kRasterEnvironment] == '1',
    viewportFrameSpecPath: env['PARITY_VARIANT_CASE_VIEWPORT_FRAME_SPEC'],
    viewportFrameSpecSha256:
        env['PARITY_VARIANT_CASE_VIEWPORT_FRAME_SPEC_SHA256'],
    contextProfile: DocsNormalCaptureProfile.fromName(
      env['PARITY_VARIANT_CASE_PROFILE']!,
    ),
    rootConfiguration: NativeDocsLiveSourceRootConfiguration.readSourceOrigin(
      path: env['PARITY_VARIANT_CASE_ROOT_CONFIG']!,
      sha256: env['PARITY_VARIANT_CASE_ROOT_CONFIG_SHA256']!,
    ),
  );
}

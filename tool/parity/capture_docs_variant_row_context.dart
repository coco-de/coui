#!/usr/bin/env dart

import 'dart:io';

import 'capture_docs_variant_row_surface.dart'
    show runDocsVariantRowSurfaceCapture;
import 'src/cli/flags.dart';
import 'src/model/docs_normal_capture_context.dart';

/// Explicit profile producer; old eleven-flag main remains unchanged.
Future<void> main(List<String> args) async {
  try {
    final selected = parseDocsNormalCaptureArguments(args);
    if (await runDocsVariantRowSurfaceCapture(
      selected.arguments,
      contextProfile: selected.profile,
    )) {
      exitCode = ParityExitCode.infraFailed;
    }
  } on Object catch (error) {
    stderr.writeln('[capture_docs_variant_row_context] $error');
    exitCode = ParityExitCode.infraFailed;
  }
}

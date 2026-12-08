#!/usr/bin/env dart

import 'dart:io';

import 'docs_surface_request.dart' show writeDocsSurfaceRequests;
import 'src/cli/flags.dart';
import 'src/model/docs_normal_capture_context.dart';

/// Explicit additive author; the original author's strict flags stay intact.
void main(List<String> args) {
  try {
    final selected = parseDocsNormalCaptureArguments(args);
    writeDocsSurfaceRequests(
      selected.arguments,
      contextProfile: selected.profile,
    );
  } on Object catch (error) {
    stderr.writeln('[docs_variant_row_context_request] $error');
    exitCode = ParityExitCode.infraFailed;
  }
}

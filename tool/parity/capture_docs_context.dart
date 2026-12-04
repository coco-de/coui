#!/usr/bin/env dart

/// Explicit context companion capture.
/// Ordinary capture CLI defaults stay fixed.
library;

import 'dart:io';

import 'src/cli/ego_capture_driver.dart';
import 'src/cli/flags.dart';

Future<void> main(List<String> args) async {
  final path = parseFlags(args)['docs-context-observations'];
  if (path == null || path.isEmpty) {
    stderr.writeln('--docs-context-observations=NEW_EXTERNAL_DIR is required.');
    exitCode = ParityExitCode.infraFailed;
    return;
  }
  await runEgoCapture(args, docsContextAuditOut: Directory(path));
}

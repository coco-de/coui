#!/usr/bin/env dart

/// Captures normally while retaining its actual first client compilation.
library;

import 'dart:convert';
import 'dart:io';

import 'package:docs_core/markdown/repo_root.dart' show findRepoRoot;

import 'src/cli/ego_capture_driver.dart';
import 'src/cli/flags.dart';
import 'src/model/matrix_entry.dart';
import 'src/web/runtime_capture.dart';

Future<void> main(List<String> args) async {
  try {
    final flags = parseFlags(args);
    const requiredPaths = ['runtime-artifacts', 'manifest', 'out', 'work'];
    if (requiredPaths.any((key) => flags[key]?.isNotEmpty != true)) {
      throw ArgumentError(
        '--runtime-artifacts=NEW_EXTERNAL_DIR, --manifest, --out and --work '
        'are required alongside the ordinary capture flags.',
      );
    }
    final decoded =
        jsonDecode(File(flags['manifest']!).readAsStringSync()) as Map;
    final entries = [
      for (final raw in decoded['entries'] as List)
        MatrixEntry.fromJson((raw as Map).cast<String, Object?>()),
    ];
    if (!entries.any(requiresClientCapture)) {
      throw ArgumentError(
        'This mode requires a manifest with an actual client-capture entry. '
        'It does not compile an unused substitute for server-only captures.',
      );
    }
    final contextPath = flags['docs-context-observations'];
    if (contextPath?.isEmpty == true) {
      throw ArgumentError('--docs-context-observations must be nonempty.');
    }
    requestRuntimeCaptureArtifactRetention(
      sourceRoot: findRepoRoot(),
      outputDirectory: Directory(flags['runtime-artifacts']!),
      additionalDisjointPaths: [
        for (final key in [
          'manifest',
          'out',
          'work',
          'box-observations',
          'docs-surface-observations',
          'docs-surface-request-book',
          'docs-context-observations',
        ])
          if (flags[key]?.isNotEmpty == true) flags[key]!,
      ],
    );
    await runEgoCapture(
      args,
      docsContextAuditOut: contextPath == null ? null : Directory(contextPath),
    );
  } on Object catch (error) {
    stderr.writeln('Runtime compiler-artifact capture failed: $error');
    exitCode = ParityExitCode.infraFailed;
  }
}

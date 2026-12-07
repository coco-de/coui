#!/usr/bin/env dart

import 'dart:convert';
import 'dart:io';

import 'package:docs_core/markdown/repo_root.dart';

import 'docs_measurement_frame_request.dart' show newDocsMeasurementFrameOutput;
import 'src/cli/flags.dart';
import 'src/model/docs_measurement_frame.dart';
import 'src/model/docs_measurement_frame_context_request.dart';
import 'src/model/docs_surface_capture_request.dart';
import 'src/model/matrix_entry.dart';

void main(List<String> args) {
  try {
    _generate(args);
  } on Object catch (error) {
    stderr.writeln('[docs_measurement_frame_context_request] $error');
    exitCode = ParityExitCode.infraFailed;
  }
}

void _generate(List<String> args) {
  const names = {
    'manifest',
    'manifest-sha256',
    'frame-book',
    'frame-book-sha256',
    'source-head',
    'source-tree',
    'capture-id',
    'out',
  };
  final flags = parseFlags(args);
  if (args.length != names.length ||
      flags.length != names.length ||
      !flags.keys.toSet().containsAll(names) ||
      flags.values.any((value) => value.trim().isEmpty) ||
      args.any((arg) => !arg.startsWith('--') || !arg.contains('='))) {
    throw ArgumentError(
      'Exactly the eight named --key=value inputs are required.',
    );
  }
  final root = findRepoRoot();
  final head = flags['source-head']!;
  final tree = flags['source-tree']!;
  _requireSource(root, head, tree);
  final manifest = File(flags['manifest']!);
  final frameFile = File(flags['frame-book']!);
  final output = newDocsMeasurementFrameContextOutput(
    sourceRoot: root,
    manifest: manifest,
    frameBook: frameFile,
    outputPath: flags['out']!,
  );
  for (final input in [manifest, frameFile]) {
    if (FileSystemEntity.typeSync(input.path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw const FileSystemException('Expected regular original input files.');
    }
  }
  final manifestBytes = manifest.readAsBytesSync();
  final frameBytes = frameFile.readAsBytesSync();
  if (docsSurfaceBytesSha256(manifestBytes) != flags['manifest-sha256'] ||
      docsSurfaceBytesSha256(frameBytes) != flags['frame-book-sha256']) {
    throw const FormatException(
      'Original manifest/frame-book byte SHA changed.',
    );
  }
  final decoded = jsonDecode(utf8.decode(manifestBytes));
  if (decoded is! Map || decoded.length != 1 || decoded['entries'] is! List) {
    throw const FormatException('Expected the complete original manifest.');
  }
  final entries = <MatrixEntry>[];
  for (final raw in decoded['entries']! as List) {
    if (raw is! Map || raw.keys.any((key) => key is! String)) {
      throw const FormatException('Expected full original descriptors.');
    }
    final entry = MatrixEntry.fromJson(Map<String, Object?>.from(raw));
    if (docsSurfaceJsonSha256(entry.toJson()) != docsSurfaceJsonSha256(raw)) {
      throw const FormatException('Original descriptor cannot be reduced.');
    }
    entries.add(entry);
  }
  final frameBook = DocsMeasurementFrameBook.fromJson(
    jsonDecode(utf8.decode(frameBytes)),
  );
  for (final request in frameBook.originalBook.requests) {
    final identity = request.identity.toJson();
    if (identity['sourceHead'] != head || identity['sourceTree'] != tree) {
      throw const FormatException('Original request belongs to another epoch.');
    }
  }
  final book = DocsMeasurementFrameContextBook(
    frameBook: frameBook,
    originalEntries: entries,
    actualManifestSha256: flags['manifest-sha256']!,
    captureId: flags['capture-id']!,
  );
  _requireSource(root, head, tree);
  if (docsSurfaceBytesSha256(manifest.readAsBytesSync()) !=
          flags['manifest-sha256'] ||
      docsSurfaceBytesSha256(frameFile.readAsBytesSync()) !=
          flags['frame-book-sha256']) {
    throw const FormatException('Original inputs changed during declaration.');
  }
  output.parent.createSync(recursive: true);
  output.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(book.toJson())}\n',
    flush: true,
  );
  _requireSource(root, head, tree);
  final supportedCount = book.requests
      .where((request) => request.unsupportedReason == null)
      .length;
  stdout.writeln(
    '[docs_measurement_frame_context_request] '
    '${book.requests.length} original rows; '
    '$supportedCount '
    'plain Button context declarations; no mounted read or authentication.',
  );
}

/// Reuses the existing fresh, input-disjoint and source-disjoint output guard.
File newDocsMeasurementFrameContextOutput({
  required Directory sourceRoot,
  required File manifest,
  required File frameBook,
  required String outputPath,
}) => newDocsMeasurementFrameOutput(
  sourceRoot: sourceRoot,
  manifest: manifest,
  originalBook: frameBook,
  outputPath: outputPath,
);

void _requireSource(Directory root, String head, String tree) {
  String git(List<String> args) {
    final result = Process.runSync('git', args, workingDirectory: root.path);
    if (result.exitCode != 0) {
      throw ProcessException('git', args, '${result.stderr}', result.exitCode);
    }
    return (result.stdout as String).trim();
  }

  if (!RegExp(r'^[0-9a-f]{40}$').hasMatch(head) ||
      !RegExp(r'^[0-9a-f]{40}$').hasMatch(tree) ||
      git(['rev-parse', 'HEAD']) != head ||
      git(['rev-parse', 'HEAD^{tree}']) != tree ||
      git(['status', '--porcelain', '--untracked-files=all']).isNotEmpty) {
    throw const FormatException(
      'Exact current clean source head/tree required.',
    );
  }
}

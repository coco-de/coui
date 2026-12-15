#!/usr/bin/env dart

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/cli/docs_original_button_role_inputs.dart';
import 'src/model/docs_original_button_role_batch.dart';
import 'src/model/docs_surface_capture_request.dart';
import 'src/source/docs_original_button_role.dart';

/// Combines three original30 data batches for the existing standard comparator.
/// This CLI never renders, samples, fills missing captures or grants pairing.
void main(List<String> args) {
  try {
    const uniqueNames = {
      'cases',
      'manifest',
      'manifest-sha256',
      'source-head',
      'source-tree',
      'platform',
      'out',
    };
    final flags = <String, String>{};
    final batchFiles = <String>[];
    for (final argument in args) {
      final match = RegExp(r'^--([^=]+)=(.+)$').firstMatch(argument);
      if (match == null) {
        throw const FormatException(
          'Explicit aggregation file flags required.',
        );
      }
      final name = match[1]!;
      final value = match[2]!;
      if (name == 'batch') {
        batchFiles.add(p.normalize(p.absolute(value)));
      } else if (!uniqueNames.contains(name) || flags.containsKey(name)) {
        throw const FormatException('Unknown or duplicate aggregation flag.');
      } else {
        flags[name] = value;
      }
    }
    if (flags.keys.toSet().difference(uniqueNames).isNotEmpty ||
        !flags.keys.toSet().containsAll(uniqueNames) ||
        batchFiles.length != 3 ||
        batchFiles.toSet().length != 3) {
      throw const FormatException(
        'All input flags and three unique batches required.',
      );
    }
    final inputs = <_InputFile>[];
    _InputFile read(String path) {
      final input = _InputFile.read(File(p.absolute(path)));
      inputs.add(input);
      return input;
    }

    final caseInput = read(flags['cases']!);
    final manifestInput = read(flags['manifest']!);
    final caseSha = docsSurfaceBytesSha256(caseInput.bytes);
    final manifestSha = docsSurfaceBytesSha256(manifestInput.bytes);
    final rawCases = jsonDecode(utf8.decode(caseInput.bytes));
    final manifest = jsonDecode(utf8.decode(manifestInput.bytes));
    if (rawCases is! List ||
        rawCases.length != 90 ||
        manifestSha != flags['manifest-sha256'] ||
        manifestSha != kOriginalButtonRoleManifestByteSha256 ||
        manifest is! Map ||
        manifest['entries'] is! List ||
        (manifest['entries']! as List).length != 20370) {
      throw const FormatException(
        'Original90 and unchanged full20370 inputs required.',
      );
    }
    final cases = rawCases.map(DocsOriginalButtonRoleCase.fromJson).toList();
    originalButtonRoleEntries(cases: cases, manifest: manifest);
    final batches = <DocsOriginalButtonRoleCaptureBatch>[];
    for (final path in batchFiles) {
      final metadataInput = read(path);
      // The fixed sibling name has no caller-controlled path authority.
      final captureInput = read(p.join(p.dirname(path), 'captures.json'));
      batches.add(
        DocsOriginalButtonRoleCaptureBatch.fromJson(
          jsonDecode(utf8.decode(metadataInput.bytes)),
          fullCases: cases,
          fullCaseBookByteSha256: caseSha,
          originalManifestByteSha256: manifestSha,
          sourceHead: flags['source-head']!,
          sourceTree: flags['source-tree']!,
          platform: flags['platform']!,
          captureBytes: captureInput.bytes,
          captureFileMode: captureInput.mode,
        ),
      );
    }
    final result = aggregateDocsOriginalButtonRoleBatches(
      fullCases: cases,
      fullCaseBookByteSha256: caseSha,
      originalManifestByteSha256: manifestSha,
      sourceHead: flags['source-head']!,
      sourceTree: flags['source-tree']!,
      platform: flags['platform']!,
      batches: batches,
    );
    for (final input in inputs) {
      input.requireUnchanged();
    }
    File(flags['out']!)
      ..createSync(exclusive: true)
      ..writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(result)}\n',
        flush: true,
      );
    stdout.writeln('Aggregated90 original entries; pairEligible=false.');
  } on Object catch (error) {
    stderr.writeln('[aggregate_docs_original_button_role_batches] $error');
    exitCode = 2;
  }
}

final class _InputFile {
  _InputFile._(this.file, this.bytes, this.stat);

  factory _InputFile.read(File file) {
    if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw const FormatException('Regular aggregation input file required.');
    }
    final before = file.statSync();
    final bytes = file.readAsBytesSync();
    return _InputFile._(file, bytes, before)..requireUnchanged();
  }

  final File file;
  final List<int> bytes;
  final FileStat stat;

  String get mode {
    final digits = (stat.mode & 0xFFF).toRadixString(8).padLeft(3, '0');
    return '0o$digits';
  }

  void requireUnchanged() {
    final after = file.statSync();
    if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file ||
        after.mode != stat.mode ||
        after.size != stat.size ||
        after.modified != stat.modified ||
        docsSurfaceBytesSha256(file.readAsBytesSync()) !=
            docsSurfaceBytesSha256(bytes)) {
      throw StateError('Original batch input changed during aggregation.');
    }
  }
}

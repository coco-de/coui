import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/cli/docs_surface_output.dart';
import 'src/cli/flags.dart';
import 'src/model/docs_authored_variant_row_case.dart';
import 'src/model/docs_surface_capture_request.dart';
import 'src/model/docs_variant_row_body.dart';

/// Declaration author only. No normal factory, verifier or live stage is run.
void main(List<String> arguments) {
  const names = {'source-root', 'body-book', 'body-book-sha256', 'out'};
  final flags = parseFlags(arguments);
  if (arguments.length != names.length ||
      flags.length != names.length ||
      !flags.keys.toSet().containsAll(names) ||
      arguments.any((a) => !a.startsWith('--') || !a.contains('=')) ||
      flags.values.any((value) => value.trim().isEmpty)) {
    throw ArgumentError('Exact authored-case author flags required.');
  }
  final root = Directory(flags['source-root']!).absolute;
  final input = File(flags['body-book']!).absolute;
  if (!p.isAbsolute(flags['source-root']!) ||
      !p.isAbsolute(flags['body-book']!) ||
      FileSystemEntity.typeSync(input.path, followLinks: false) !=
          FileSystemEntityType.file) {
    throw const FormatException(
      'Absolute owned source and regular input required.',
    );
  }
  final raw = input.readAsBytesSync();
  final expected = flags['body-book-sha256']!;
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(expected) ||
      docsSurfaceBytesSha256(raw) != expected) {
    throw const FormatException('Original literal body book changed.');
  }
  final original = DocsVariantRowBodyBook.fromJson(
    jsonDecode(utf8.decode(raw)),
  );
  final requests = original.originalBook.requests;
  if (requests.isEmpty) {
    throw const FormatException('Whole original book required.');
  }
  final identity = requests.first.identity.toJson();
  String git(List<String> args) {
    final result = Process.runSync(
      'git',
      args,
      workingDirectory: root.path,
      environment: {...Platform.environment, 'GIT_OPTIONAL_LOCKS': '0'},
    );
    if (result.exitCode != 0) {
      throw StateError('Current source Git read failed.');
    }
    return (result.stdout as String).trim();
  }

  void requireCurrentInputs() {
    if (git(['rev-parse', 'HEAD']) != identity['sourceHead'] ||
        git(['rev-parse', 'HEAD^{tree}']) != identity['sourceTree'] ||
        git(['status', '--porcelain=v1', '--untracked-files=all']).isNotEmpty ||
        FileSystemEntity.typeSync(input.path, followLinks: false) !=
            FileSystemEntityType.file ||
        docsSurfaceBytesSha256(input.readAsBytesSync()) != expected) {
      throw StateError('Current original epoch/input changed.');
    }
    for (final request in requests) {
      final actual = request.identity.toJson();
      if (actual['sourceHead'] != identity['sourceHead'] ||
          actual['sourceTree'] != identity['sourceTree'] ||
          actual['sharedCaseId'] != null ||
          actual['sharedCaseSha256'] != null ||
          request.dependencies.length != 17) {
        throw const FormatException('Original request epoch/fields changed.');
      }
    }
    for (final source in original.sources.values) {
      final file = File(p.join(root.path, source.repoPath));
      if (!p.isWithin(root.path, file.absolute.path) ||
          FileSystemEntity.typeSync(file.path, followLinks: false) !=
              FileSystemEntityType.file) {
        throw const FormatException(
          'Normal authored origin must stay regular.',
        );
      }
      final bytes = file.readAsBytesSync();
      if (bytes.length != source.bytes ||
          docsSurfaceBytesSha256(bytes) != source.sha256) {
        throw StateError('Normal authored origin changed.');
      }
    }
  }

  requireCurrentInputs();
  final book = DocsAuthoredVariantRowCaseBook(original: original);
  final supported = book.rows.where((row) => row.supported).toList();
  if (book.rows.length != 280 ||
      supported.length != 70 ||
      jsonEncode(supported.map((row) => row.slot).toList()) !=
          jsonEncode(List.generate(70, (index) => index + 20))) {
    throw const FormatException(
      'Whole280/original70+210 authored roster required.',
    );
  }
  final bytes = utf8.encode('${jsonEncode(book.toJson())}\n');
  DocsAuthoredVariantRowCaseBook.fromJson(
    jsonDecode(utf8.decode(bytes)),
    original: original,
  );
  requireCurrentInputs();
  final output = prepareDocsSurfaceOutputDirectory(
    output: Directory(flags['out']!).absolute,
    canonicalOutput: Directory(p.join(root.path, 'test/parity/captured')),
    sourceRoot: root,
    requestBook: input,
    additionalDisjointDirectories: [input.parent],
  )..createSync(recursive: true);
  File(
    p.join(output.path, 'authored-case-book.json'),
  ).writeAsBytesSync(bytes, flush: true);
  File(p.join(output.path, 'authored-case-inputs.json')).writeAsStringSync(
    '${jsonEncode({
      'kind': 'current-original-authored-case-declaration-inputs',
      'sourceHead': identity['sourceHead'],
      'sourceTree': identity['sourceTree'],
      'originalBodyBookLiteralSha256': expected,
      'authoredCaseBookLiteralSha256': docsSurfaceBytesSha256(bytes),
      'originalRows': 280,
      'supportedRows': 70,
      'unsupportedRows': 210,
      'fieldsPerOriginalRequest': 17,
      'renderersInvoked': false,
      'declarationsOnly': true,
      ...kDocsAuthoredCaseUnprovedGates,
    })}\n',
    flush: true,
  );
  requireCurrentInputs();
}

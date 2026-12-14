// Separate internal opt-in. It never builds or changes the default captures.
import 'dart:convert';
import 'dart:io';

import 'src/cli/flags.dart';
import 'src/model/matrix_entry.dart';
import 'src/web/normal_playground_bundle.dart';
import 'src/web/normal_playground_bundle_capture.dart';

Future<void> main(List<String> args) async {
  final flags = parseFlags(args);
  final action = flags['action'];
  final required = switch (action) {
    'input' => {
      'action',
      'source-root',
      'source-head',
      'source-tree',
      'manifest',
      'manifest-sha256',
      'out',
    },
    'index' => {'action', 'build-dir', 'build-control', 'input', 'out'},
    'capture' => {
      'action',
      'build-dir',
      'index',
      'out',
      'space',
      'page',
      'ego-helper',
      'ego-helper-sha256',
    },
    _ => throw ArgumentError(
      'Explicit input, index or capture action required.',
    ),
  };
  if (args.length != required.length ||
      flags.length != required.length ||
      !flags.keys.toSet().containsAll(required) ||
      flags.values.any((value) => value.isEmpty)) {
    throw ArgumentError('Only the exact explicit action inputs are accepted.');
  }
  switch (action) {
    case 'input':
      prepareNormalPlaygroundBuildInput(
        sourceRoot: Directory(flags['source-root']!),
        manifest: File(flags['manifest']!),
        manifestSHA256: flags['manifest-sha256']!,
        sourceHead: flags['source-head']!,
        sourceTree: flags['source-tree']!,
        output: File(flags['out']!),
      );
    case 'index':
      indexCompletedNormalPlaygroundBundle(
        directory: Directory(flags['build-dir']!),
        buildControl: Directory(flags['build-control']!),
        originalInput: File(flags['input']!),
        output: File(flags['out']!),
      );
    case 'capture':
      final bundle = CompletedNormalPlaygroundBundle.open(
        directory: Directory(flags['build-dir']!),
        index: File(flags['index']!),
      );
      final entry = MatrixEntry.fromJson(
        (bundle.input['descriptor']! as Map).cast(),
      );
      final workDir = Directory(flags['out']!);
      final result = await captureEgoNormalPlaygroundBundle(
        bundle: bundle,
        entry: entry,
        workDir: workDir,
        space: int.parse(flags['space']!),
        page: flags['page']!,
        egoHelper: File(flags['ego-helper']!),
        egoHelperSHA256: flags['ego-helper-sha256']!,
      );
      File('${workDir.path}/completed-normal-playground.json')
        ..createSync(exclusive: true)
        ..writeAsStringSync(jsonEncode(result), flush: true);
  }
}

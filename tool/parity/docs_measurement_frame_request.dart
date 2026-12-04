#!/usr/bin/env dart

// Contract rejections follow the existing request CLI's infrastructure exit.
// ignore_for_file: avoid_catching_errors

/// Declares a separate frame quantity from a fresh, unchanged original book.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:path/path.dart' as p;

import 'src/cli/flags.dart';
import 'src/model/docs_measurement_frame.dart';
import 'src/model/docs_surface_capture_request.dart';
import 'src/model/matrix_entry.dart';

void main(List<String> args) {
  try {
    _generate(args);
  } on FormatException catch (error) {
    _fail(error);
  } on ArgumentError catch (error) {
    _fail(error);
  } on StateError catch (error) {
    _fail(error);
  } on FileSystemException catch (error) {
    _fail(error);
  } on ProcessException catch (error) {
    _fail(error);
  }
}

void _fail(Object error) {
  stderr.writeln('[docs_measurement_frame_request] $error');
  exitCode = ParityExitCode.infraFailed;
}

void _generate(List<String> args) {
  const names = {
    'manifest',
    'manifest-sha256',
    'request-book',
    'source-head',
    'source-tree',
    'out',
  };
  final flags = parseFlags(args);
  if (args.length != names.length ||
      flags.length != names.length ||
      !flags.keys.toSet().containsAll(names) ||
      flags.values.any((value) => value.trim().isEmpty) ||
      args.any((arg) => !arg.startsWith('--') || !arg.contains('='))) {
    throw ArgumentError(
      'Required: --manifest=PATH --manifest-sha256=SHA256 '
      '--request-book=PATH --source-head=HEAD '
      '--source-tree=TREE --out=NEW_PATH',
    );
  }
  final root = findRepoRoot();
  final head = flags['source-head']!;
  final tree = flags['source-tree']!;
  _requireSource(root, head, tree);
  final manifest = File(flags['manifest']!);
  final originalBookFile = File(flags['request-book']!);
  final output = newDocsMeasurementFrameOutput(
    sourceRoot: root,
    manifest: manifest,
    originalBook: originalBookFile,
    outputPath: flags['out']!,
  );
  final manifestBytes = manifest.readAsBytesSync();
  final originalBookBytes = originalBookFile.readAsBytesSync();
  final manifestSha = sha256.convert(manifestBytes).toString();
  if (manifestSha != flags['manifest-sha256']) {
    throw const FormatException('Original manifest digest changed.');
  }
  final decoded = jsonDecode(utf8.decode(manifestBytes));
  if (decoded is! Map || decoded.length != 1 || decoded['entries'] is! List) {
    throw const FormatException('Expected the original manifest envelope.');
  }
  final entries = <MatrixEntry>[];
  for (final raw in decoded['entries']! as List) {
    if (raw is! Map || raw.keys.any((key) => key is! String)) {
      throw const FormatException('Expected an original full descriptor.');
    }
    final descriptor = raw.cast<String, Object?>();
    final entry = MatrixEntry.fromJson(descriptor);
    if (docsSurfaceJsonSha256(descriptor) !=
        docsSurfaceJsonSha256(entry.toJson())) {
      throw const FormatException('Original descriptor cannot be reduced.');
    }
    entries.add(entry);
  }
  final originalBook = DocsSurfaceCaptureBook.fromJson(
    jsonDecode(utf8.decode(originalBookBytes)),
  )..requireEntries(entries, actualManifestSha256: manifestSha);
  if (originalBook.requests.any((request) {
    final identity = request.identity.toJson();
    return identity['sourceHead'] != head || identity['sourceTree'] != tree;
  })) {
    throw const FormatException(
      'A fresh original book at this source is required.',
    );
  }
  final scenes = <String, DocsScene>{};
  final byComponent = <String, List<DocsScene>>{};
  for (final entry in entries) {
    final matches = byComponent
        .putIfAbsent(
          entry.component,
          () => readDocsScenes(
            entry.component,
            contentDir: '${root.path}/docs_core/content/components',
          ),
        )
        .where((scene) => scene.reference == entry.variant)
        .toList();
    if (matches.length != 1) {
      throw const FormatException(
        'Expected one actual original document scene.',
      );
    }
    scenes[entry.variant] = matches.single;
  }
  DocsMeasurementSource source(String path, String symbol) =>
      DocsMeasurementSource(
        repoPath: path,
        sha256: sha256
            .convert(File(p.join(root.path, path)).readAsBytesSync())
            .toString(),
        symbol: symbol,
      );
  final recipe = DocsMeasurementFrameRecipe.closedV1(
    widthContractSource: source(
      'tool/parity/src/model/capture_surface.dart',
      'kCaptureAvailableWidthPx',
    ),
    framePolicySource: source(
      'tool/parity/src/model/docs_measurement_frame.dart',
      'DocsMeasurementFrameRecipe.closedV1',
    ),
    backdropTokenSource: source(
      'packages/coui_core/lib/src/color/core_color_token.dart',
      'CoreColors.surfaceContainer',
    ),
    platformInputs: {
      'flutter': DocsMeasurementPlatformInputs(
        selectionFactory: source(
          'docs_core/lib/internal/preview/flutter_selection.dart',
          'renderFlutterSelection',
        ),
        themeOrigin: source(
          'packages/coui_core/lib/src/theme/core_theme_presets.dart',
          'CoreThemePresets',
        ),
        localeOrigin: source(
          'packages/coui_flutter/test/parity/capture_localizations.dart',
          'captureLocalizations',
        ),
        surfaceStyleOrigin: source(
          'packages/coui_flutter/lib/src/theme/apply_surface_style.dart',
          'applySurfaceStyle',
        ),
        backdropResolver: source(
          'packages/coui_flutter/test/parity/docs_measurement_frame.dart',
          'NativeDocsMeasurementFrame',
        ),
      ),
      'web': DocsMeasurementPlatformInputs(
        selectionFactory: source(
          'docs_core/lib/internal/preview/web_selection.dart',
          'renderWebSelection',
        ),
        themeOrigin: source(
          'packages/coui_web/lib/src/coui_web.dart',
          'CoUIWeb',
        ),
        localeOrigin: source(
          'docs_core/lib/internal/preview/web_playground_view.dart',
          'buildWebPlaygroundRoot',
        ),
        surfaceStyleOrigin: source(
          'tool/parity/src/web/offline_tailwind_harness.dart',
          'buildOfflineTailwindHarnessHtml',
        ),
        backdropResolver: source(
          'tool/parity/src/web/docs_measurement_frame.dart',
          'WebDocsMeasurementFrame',
        ),
      ),
    },
  );
  final book = DocsMeasurementFrameBook(
    originalBook: originalBook,
    originalEntries: entries,
    actualManifestSha256: manifestSha,
    scenesByVariant: scenes,
    recipe: recipe,
  );
  DocsMeasurementFrameBook.fromJson(book.toJson()).requireOriginal(
    entries: entries,
    actualManifestSha256: manifestSha,
  );
  _requireSource(root, head, tree);
  if (sha256.convert(manifest.readAsBytesSync()).toString() != manifestSha ||
      sha256.convert(originalBookFile.readAsBytesSync()).toString() !=
          sha256.convert(originalBookBytes).toString()) {
    throw const FormatException(
      'Original inputs changed during frame declaration.',
    );
  }
  output.parent.createSync(recursive: true);
  output.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(book.toJson())}\n',
    flush: true,
  );
  _requireSource(root, head, tree);
  stdout.writeln(
    '[docs_measurement_frame_request] ${book.cases.length} original rows, '
    '${book.cases.where((c) => c.supportsFrame).length} '
    'props frame declarations; '
    'no component read, source authentication or shared-frame proof.',
  );
}

/// Validates the destination without creating a directory or modifying a file.
/// Normalize before finding an ancestor: a missing segment followed by `..`
/// must not make an eventual source path appear to be outside the checkout.
File newDocsMeasurementFrameOutput({
  required Directory sourceRoot,
  required File manifest,
  required File originalBook,
  required String outputPath,
}) {
  final output = File(p.normalize(p.absolute(outputPath)));
  if (FileSystemEntity.typeSync(output.path, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw const FileSystemException('Output must be a new owned path.');
  }
  var ancestor = output.parent;
  while (!ancestor.existsSync()) {
    ancestor = ancestor.parent;
  }
  final physicalRoot = sourceRoot.resolveSymbolicLinksSync();
  final physicalAncestor = ancestor.resolveSymbolicLinksSync();
  if (p.equals(physicalRoot, physicalAncestor) ||
      p.isWithin(physicalRoot, physicalAncestor) ||
      p.equals(output.path, p.normalize(manifest.absolute.path)) ||
      p.equals(output.path, p.normalize(originalBook.absolute.path))) {
    throw const FileSystemException(
      'Frame book output must be separate from source and inputs.',
    );
  }
  return output;
}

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
      'A clean exact current source head/tree is required.',
    );
  }
}

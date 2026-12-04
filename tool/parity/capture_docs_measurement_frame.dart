#!/usr/bin/env dart

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:path/path.dart' as p;

import 'src/cli/docs_surface_output.dart';
import 'src/cli/flags.dart';
import 'src/model/docs_measurement_frame.dart';
import 'src/model/docs_surface_capture_request.dart';
import 'src/model/matrix_entry.dart';
import 'src/web/ego_docs_measurement_frame_backend.dart';
import 'src/web/ego_docs_measurement_frame_result.dart';
import 'src/web/local_fonts.dart';
import 'src/web/local_icons.dart';
import 'src/web/offline_tailwind_harness.dart';

Future<void> main(List<String> args) async {
  try {
    await _capture(_Plan.open(args));
  } on Object catch (error) {
    stderr.writeln('[capture_docs_measurement_frame] $error');
    exitCode = ParityExitCode.infraFailed;
  }
}

Future<void> _capture(_Plan plan) async {
  final run = _Run(plan);
  String? current;
  try {
    // Full ordered roster exists before assets, compiler or browser operations.
    run.publish();
    final theme = ThemeConfig.defaults();
    final tailwind = loadVendoredTailwindScript();
    final fonts = buildLocalFontFaceCss();
    final icons = buildLocalIconifyHeadHtml();
    run.terminal = 'running';
    for (final entry in plan.entries) {
      final frameCase = plan.book.caseFor(entry);
      if (!frameCase.supportsFrame) continue;
      current = entry.key;
      plan.requireInputsAndSource();
      run.attemptedSupported.add(entry.key);
      run.rows[entry.key] = frameCase.unread(
        platform: 'web',
        status: DocsMeasurementFrameReadStatus.notCompleted,
        reason: 'Authored-frame capture started; no actual read has completed.',
      );
      run.publish();
      final work = Directory(p.join(plan.work.path, entry.key));
      try {
        final result = await captureEgoMeasurementFrame(
          entry: entry,
          book: plan.book,
          originalFrameBookBytes: plan.frameBytes,
          scene: plan.scenesByKey[entry.key]!,
          space: plan.space,
          page: plan.page,
          workDir: work,
          themeConfig: theme,
          vendoredTailwindScript: tailwind,
          fontFaceCss: fonts,
          iconifyHeadHtml: icons,
          retainReadBeforePng: (row) {
            // In-memory first, then durable row/ledger.
            run
              ..retainRead(row)
              ..writeRow(entry.key)
              ..publish();
          },
        );
        run.applyResult(entry, result, work);
      } on WebDocsMeasurementFrameCaptureFailure catch (error) {
        run.workerMayStillBeRunning[entry.key] = error.workerMayStillBeRunning;
        run.recover(entry, work, result: error.result);
        rethrow;
      } on Object {
        run.recover(entry, work);
        rethrow;
      }
    }
    current = null;
    run
      ..checkInputsAtEOF()
      ..terminal = 'completed'
      ..publish();
  } on Object catch (error, stack) {
    if (current != null) run.failures[current] = '$error';
    run
      ..terminal = 'failed'
      ..terminalError = '$error'
      ..checkInputsAfterFailure()
      ..writeReadRowsAfterFailure();
    try {
      run.publish();
    } on Object catch (publicationError) {
      stderr.writeln(
        'Primary capture error: $error; '
        'aggregate publication also failed: $publicationError',
      );
    }
    Error.throwWithStackTrace(error, stack);
  }
}

final class _Plan {
  _Plan({
    required this.root,
    required this.manifest,
    required this.frameBookFile,
    required this.manifestSha,
    required this.frameBookSha,
    required this.frameBytes,
    required this.head,
    required this.tree,
    required this.entries,
    required this.book,
    required this.scenesByKey,
    required this.output,
    required this.work,
    required this.space,
    required this.page,
  });

  factory _Plan.open(List<String> args) {
    const names = {
      'manifest',
      'manifest-sha256',
      'frame-book',
      'frame-book-sha256',
      'source-head',
      'source-tree',
      'out',
      'work',
      'space',
      'page',
    };
    final flags = parseFlags(args);
    if (args.length != names.length ||
        flags.length != names.length ||
        !names.every(flags.containsKey) ||
        flags.values.any((v) => v.trim().isEmpty) ||
        args.any((arg) => !arg.startsWith('--') || !arg.contains('='))) {
      throw ArgumentError(
        'Required: --manifest=ABS --manifest-sha256=SHA '
        '--frame-book=ABS --frame-book-sha256=SHA --source-head=HEAD '
        '--source-tree=TREE --out=NEW_ABS_DIR --work=NEW_ABS_DIR '
        '--space=OWNED_ID --page=OWNED_LABEL. No filters or legacy flags.',
      );
    }
    final space = int.tryParse(flags['space']!);
    if (space == null || space <= 0 || flags['page']!.trim() != flags['page']) {
      throw const FormatException(
        'Explicit existing agent space/page required.',
      );
    }
    File input(String name) {
      final path = flags[name]!;
      if (!p.isAbsolute(path) ||
          FileSystemEntity.typeSync(path, followLinks: false) !=
              FileSystemEntityType.file) {
        throw FormatException(
          'Absolute original regular input required: $name',
        );
      }
      return File(p.normalize(path));
    }

    final root = Directory(findRepoRoot().resolveSymbolicLinksSync());
    final manifest = input('manifest');
    final frameBookFile = input('frame-book');
    final manifestBytes = manifest.readAsBytesSync();
    final frameBytes = frameBookFile.readAsBytesSync();
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(flags['manifest-sha256']!) ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(flags['frame-book-sha256']!) ||
        docsSurfaceBytesSha256(manifestBytes) != flags['manifest-sha256'] ||
        docsSurfaceBytesSha256(frameBytes) != flags['frame-book-sha256']) {
      throw const FormatException(
        'Actual manifest/frame-book byte SHA changed.',
      );
    }
    final raw = jsonDecode(utf8.decode(manifestBytes));
    if (raw is! Map || raw.length != 1 || raw['entries'] is! List) {
      throw const FormatException('Whole original manifest envelope required.');
    }
    final entries = <MatrixEntry>[];
    for (final value in raw['entries']! as List) {
      if (value is! Map || value.keys.any((key) => key is! String)) {
        throw const FormatException('Full original descriptor required.');
      }
      final original = value.cast<String, Object?>();
      final entry = MatrixEntry.fromJson(original);
      if (docsSurfaceJsonSha256(entry.toJson()) !=
              docsSurfaceJsonSha256(original) ||
          p.basename(entry.key) != entry.key ||
          entry.key.contains(r'\') ||
          entry.key == '.' ||
          entry.key == '..') {
        throw const FormatException(
          'Original descriptor/key cannot be reduced.',
        );
      }
      entries.add(entry);
    }
    if (entries.isEmpty) throw const FormatException('Empty original roster.');
    final book =
        DocsMeasurementFrameBook.fromJson(jsonDecode(utf8.decode(frameBytes)))
          ..requireOriginal(
            entries: entries,
            actualManifestSha256: flags['manifest-sha256']!,
          );
    final scenes = <String, DocsScene>{};
    final parsed = <String, List<DocsScene>>{};
    for (final entry in entries) {
      final matches = parsed
          .putIfAbsent(
            entry.component,
            () => readDocsScenes(
              entry.component,
              contentDir: p.join(root.path, 'docs_core/content/components'),
            ),
          )
          .where((scene) => scene.reference == entry.variant)
          .toList();
      if (matches.length != 1) {
        throw StateError('Actual original scene is not unique.');
      }
      book.caseFor(entry).requireScene(matches.single);
      scenes[entry.key] = matches.single;
    }
    if (!p.isAbsolute(flags['out']!) || !p.isAbsolute(flags['work']!)) {
      throw const FormatException(
        'Output/work must be fresh absolute directories.',
      );
    }
    final pending = _Plan(
      root: root,
      manifest: manifest,
      frameBookFile: frameBookFile,
      manifestSha: flags['manifest-sha256']!,
      frameBookSha: flags['frame-book-sha256']!,
      frameBytes: frameBytes,
      head: flags['source-head']!,
      tree: flags['source-tree']!,
      entries: entries,
      book: book,
      scenesByKey: scenes,
      output: Directory(flags['out']!),
      work: Directory(flags['work']!),
      space: space,
      page: flags['page']!,
    )..requireInputsAndSource();
    final output = prepareDocsSurfaceOutputDirectory(
      output: pending.output,
      canonicalOutput: Directory(p.join(root.path, 'test/parity/captured')),
      sourceRoot: root,
      requestBook: frameBookFile,
      additionalDisjointDirectories: [
        manifest.parent,
        frameBookFile.parent,
        pending.work,
      ],
    );
    final work = prepareDocsSurfaceOutputDirectory(
      output: pending.work,
      canonicalOutput: Directory(p.join(root.path, 'test/parity/captured')),
      sourceRoot: root,
      requestBook: frameBookFile,
      additionalDisjointDirectories: [
        manifest.parent,
        frameBookFile.parent,
        output,
      ],
    );
    return _Plan(
      root: root,
      manifest: manifest,
      frameBookFile: frameBookFile,
      manifestSha: pending.manifestSha,
      frameBookSha: pending.frameBookSha,
      frameBytes: frameBytes,
      head: pending.head,
      tree: pending.tree,
      entries: entries,
      book: book,
      scenesByKey: scenes,
      output: output,
      work: work,
      space: space,
      page: flags['page']!,
    );
  }

  final Directory root;
  final File manifest;
  final File frameBookFile;
  final String manifestSha;
  final String frameBookSha;
  final Uint8List frameBytes;
  final String head;
  final String tree;
  final List<MatrixEntry> entries;
  final DocsMeasurementFrameBook book;
  final Map<String, DocsScene> scenesByKey;
  final Directory output;
  final Directory work;
  final int space;
  final String page;

  void requireInputsAndSource() {
    String git(List<String> args) {
      final result = Process.runSync('git', args, workingDirectory: root.path);
      if (result.exitCode != 0) throw StateError('Source Git read failed.');
      return (result.stdout as String).trim();
    }

    if (!RegExp(r'^[a-f0-9]{40}$').hasMatch(head) ||
        !RegExp(r'^[a-f0-9]{40}$').hasMatch(tree) ||
        git(['rev-parse', 'HEAD']) != head ||
        git(['rev-parse', 'HEAD^{tree}']) != tree ||
        git(['status', '--porcelain', '--untracked-files=all']).isNotEmpty ||
        FileSystemEntity.typeSync(manifest.path, followLinks: false) !=
            FileSystemEntityType.file ||
        FileSystemEntity.typeSync(frameBookFile.path, followLinks: false) !=
            FileSystemEntityType.file ||
        docsSurfaceBytesSha256(manifest.readAsBytesSync()) != manifestSha ||
        docsSurfaceBytesSha256(frameBookFile.readAsBytesSync()) !=
            frameBookSha) {
      throw StateError(
        'Fresh original inputs or current clean source changed.',
      );
    }
    for (final request in book.originalBook.requests) {
      final id = request.identity.toJson();
      if (id['sourceHead'] != head || id['sourceTree'] != tree) {
        throw StateError('Original request belongs to another source epoch.');
      }
    }
    final origins = [
      book.recipe.widthContractSource,
      book.recipe.framePolicySource,
      book.recipe.backdropTokenSource,
      for (final input in book.recipe.platformInputs.values) ...[
        input.selectionFactory,
        input.themeOrigin,
        input.localeOrigin,
        input.surfaceStyleOrigin,
        input.backdropResolver,
      ],
    ];
    for (final origin in origins) {
      final file = File(p.join(root.path, origin.repoPath));
      if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
              FileSystemEntityType.file ||
          docsSurfaceBytesSha256(file.readAsBytesSync()) != origin.sha256) {
        throw StateError(
          'Predeclared source origin changed: ${origin.repoPath}',
        );
      }
    }
  }
}

final class _Run {
  _Run(this.plan) {
    for (final frameCase in plan.book.cases) {
      rows[frameCase.key] = frameCase.unread(
        platform: 'web',
        status: frameCase.supportsFrame
            ? DocsMeasurementFrameReadStatus.unattempted
            : DocsMeasurementFrameReadStatus.unsupported,
        reason:
            frameCase.unsupportedReason ??
            'Original supported row was not attempted.',
      );
    }
  }
  final _Plan plan;
  final rows = <String, DocsMeasurementFrameRow>{};
  final failures = <String, String>{};
  final recoveryErrors = <String, String>{};
  final workerMayStillBeRunning = <String, bool>{};
  final rowPublicationErrors = <String, String>{};
  final attemptedSupported = <String>[];
  String terminal = 'initialized';
  String? terminalError;
  String inputEOFStatus = 'notChecked';
  String? inputEOFError;

  void retainRead(DocsMeasurementFrameRow row) {
    final key = row.frameCase.key;
    final previous = rows[key];
    if (row.frameReadStatus != DocsMeasurementFrameReadStatus.read ||
        previous == null) {
      throw const FormatException('Actual original frame read required.');
    }
    if (previous.frameReadStatus == DocsMeasurementFrameReadStatus.read) {
      if (docsSurfaceJsonSha256(previous.frameReadEvent) !=
          docsSurfaceJsonSha256(row.frameReadEvent)) {
        throw const FormatException(
          'A second different frame event cannot replace the first.',
        );
      }
      return; // Keep an already written PNG and the original actual read.
    }
    rows[key] = row;
  }

  void applyResult(
    MatrixEntry entry,
    WebDocsMeasurementFrameCaptureResult result,
    Directory work,
  ) {
    final read = result.readRow;
    if (read != null) retainRead(read);
    if (read == null || !result.validatedCurrentBeforeAndAfterScreenshot) {
      if (read != null &&
          result.pngAttempted &&
          rows[entry.key]!.framePngStatus !=
              DocsMeasurementFramePngStatus.written) {
        rows[entry.key] = rows[entry.key]!.withPngOutcome(
          status: DocsMeasurementFramePngStatus.failed,
          reason: 'Actual frame PNG/currentness failed: ${result.captureError}',
        );
      }
      writeRow(entry.key);
      publish();
      return;
    }
    if (rows[entry.key]!.framePngStatus !=
        DocsMeasurementFramePngStatus.written) {
      try {
        final bytes = result.readOriginalRawPng(
          File(p.join(work.path, 'frame.png')),
        );
        final metadata = result.rawPngMetadata!;
        final name = '${entry.key}.web.measurement-frame.v1.png';
        final written = rows[entry.key]!.withPngOutcome(
          status: DocsMeasurementFramePngStatus.written,
          reason: null,
          artifact: {
            'relativePath': name,
            'sha256': docsSurfaceBytesSha256(bytes),
            'bytes': bytes.length,
            'pixelWidth': metadata['pixelWidth'],
            'pixelHeight': metadata['pixelHeight'],
          },
        );
        // Validate metadata first; commit written only after real bytes.
        File(
          p.join(plan.output.path, name),
        ).writeAsBytesSync(bytes, flush: true);
        rows[entry.key] = written;
      } on Object catch (error) {
        if (rows[entry.key]!.framePngStatus !=
            DocsMeasurementFramePngStatus.written) {
          rows[entry.key] = rows[entry.key]!.withPngOutcome(
            status: DocsMeasurementFramePngStatus.failed,
            reason: 'Actual raw PNG validation/publication failed: $error',
          );
        }
        rethrow;
      }
    }
    writeRow(entry.key); // Later IO failure cannot erase the written state.
    publish();
  }

  void recover(
    MatrixEntry entry,
    Directory work, {
    WebDocsMeasurementFrameCaptureResult? result,
  }) {
    try {
      if (result != null) {
        applyResult(entry, result, work);
        return;
      }
      final read = File(p.join(work.path, 'frame-read.json'));
      final instructions = File(p.join(work.path, 'frame-instructions.json'));
      if (FileSystemEntity.typeSync(read.path, followLinks: false) ==
              FileSystemEntityType.file &&
          FileSystemEntity.typeSync(instructions.path, followLinks: false) ==
              FileSystemEntityType.file) {
        final input = (jsonDecode(instructions.readAsStringSync()) as Map)
            .cast<String, Object?>();
        final url = input['url'];
        if (url is! String) {
          throw const FormatException(
            'Actual original work harness URL required.',
          );
        }
        final uri = Uri.tryParse(url);
        if (uri == null ||
            uri.scheme != 'file' ||
            uri.host.isNotEmpty ||
            uri.query.isNotEmpty ||
            uri.path !=
                File(
                  p.join(work.path, '${entry.key}.html'),
                ).absolute.uri.path) {
          throw const FormatException(
            'Actual original work harness URL required.',
          );
        }
        retainRead(
          decodeWebDocsMeasurementFrameReadPacket(
            jsonDecode(read.readAsStringSync()),
            frameCase: plan.book.caseFor(entry),
            expectedHarnessURL: url,
          ),
        );
        writeRow(entry.key);
        publish();
      }
    } on Object catch (error) {
      recoveryErrors[entry.key] = '$error';
      stderr.writeln('Independent frame-read recovery also failed: $error');
    }
  }

  void checkInputsAtEOF() {
    try {
      plan.requireInputsAndSource();
      inputEOFStatus = 'unchanged';
    } on Object catch (error) {
      inputEOFStatus = 'failed';
      inputEOFError = '$error';
      rethrow;
    }
  }

  void checkInputsAfterFailure() {
    if (inputEOFStatus != 'notChecked') return;
    try {
      checkInputsAtEOF();
    } on Object catch (error) {
      stderr.writeln('Controlled-failure source EOF also failed: $error');
    }
  }

  List<DocsMeasurementFrameRow> complete() => plan.book.completeRows(
    platform: 'web',
    rows: rows,
    captureFailures: failures,
  );
  void writeRow(String key) {
    final row = complete().singleWhere((row) => row.frameCase.key == key);
    if (row.frameReadStatus != DocsMeasurementFrameReadStatus.read) return;
    _atomic(
      File(p.join(plan.output.path, '$key.web.measurement-frame.v1.json')),
      row.toJson(),
    );
  }

  void writeReadRowsAfterFailure() {
    for (final row in rows.values) {
      if (row.frameReadStatus != DocsMeasurementFrameReadStatus.read) continue;
      try {
        writeRow(row.frameCase.key);
      } on Object catch (error) {
        rowPublicationErrors[row.frameCase.key] = '$error';
        stderr.writeln(
          'Primary capture error retained; row publication also failed: $error',
        );
      }
    }
  }

  void publish() => _atomic(
    File(p.join(plan.output.path, 'frame-producer-progress.json')),
    {
      'schemaVersion': 1,
      'kind': 'authored-Web-frame-producer-progress',
      'sourceHead': plan.head,
      'sourceTree': plan.tree,
      'manifestPath': plan.manifest.path,
      'manifestSha256': plan.manifestSha,
      'frameBookPath': plan.frameBookFile.path,
      'frameBookSha256': plan.frameBookSha,
      'terminalState': terminal,
      'terminalError': terminalError,
      'sourceInputEOFStatus': inputEOFStatus,
      'sourceInputEOFError': inputEOFError,
      'originalEntries': plan.entries.length,
      'attemptedSupported': attemptedSupported,
      'captureFailures': failures,
      'recoveryErrors': recoveryErrors,
      'workerMayStillBeRunning': workerMayStillBeRunning,
      'rowPublicationErrors': rowPublicationErrors,
      'rows': complete().map((row) => row.toJson()).toList(),
      'sourceAuthenticated': false,
      'pairEligible': false,
      'sharedFrameProved': false,
      'wholePaintExtentProved': false,
      'cropCorrespondenceProved': false,
      'scope':
          'new finite authored-frame PNG/facts; all17 component fields unproved',
    },
  );
}

void _atomic(File destination, Object? value) {
  File('${destination.path}.pending')
    ..writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(value)}\n',
      flush: true,
    )
    ..renameSync(destination.path);
}

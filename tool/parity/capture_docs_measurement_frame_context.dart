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
import 'src/model/docs_measurement_frame_context_request.dart';
import 'src/model/docs_measurement_frame_context_transport.dart';
import 'src/model/docs_surface_capture_request.dart';
import 'src/model/docs_surface_context_audit.dart';
import 'src/model/matrix_entry.dart';
import 'src/model/property_field.dart';
import 'src/web/ego_docs_measurement_frame_context_backend.dart';
import 'src/web/local_fonts.dart';
import 'src/web/local_icons.dart';
import 'src/web/offline_tailwind_harness.dart';
import 'src/web/runtime_capture.dart';

Future<void> main(List<String> args) async {
  try {
    if (await _capture(_Plan.open(args))) exitCode = ParityExitCode.infraFailed;
  } on Object catch (error) {
    stderr.writeln('[capture_docs_measurement_frame_context] $error');
    exitCode = ParityExitCode.infraFailed;
  }
}

Future<bool> _capture(_Plan plan) async {
  final run = _Run(plan);
  String? current;
  try {
    run.publish(); // Complete roster before any runtime/compiler/browser work.
    final boot = createDocsMeasurementFrameContextBooksBootdata(
      manifest: plan.manifest.readAsBytesSync(),
      frameBook: plan.frameBytes,
      companionBook: plan.companionBytes,
    );
    final runtime = await loadRuntimeCaptureScript();
    final theme = ThemeConfig.defaults();
    final tailwind = loadVendoredTailwindScript();
    final fonts = buildLocalFontFaceCss();
    final icons = buildLocalIconifyHeadHtml();
    List<String> originalFieldOrder(
      DocsMeasurementFrameContextRequest request,
    ) {
      final seen = <String>{};
      final order = <String>[];
      for (final probe
          in request.surfaceRequest.descriptor['probes']! as List) {
        for (final raw in (probe as Map)['fields']! as List) {
          final field = raw as String;
          if (seen.add(field)) order.add(field);
        }
      }
      if (order.length != PropertyField.values.length ||
          !order.toSet().containsAll(
            PropertyField.values.map((field) => field.name),
          )) {
        throw const FormatException(
          'Whole original descriptor field order required.',
        );
      }
      return order;
    }

    final roster = [
      for (final request in plan.companion.requests)
        <String, Object?>{
          'key': request.key,
          'request': request.toJson(),
          'fieldOrder': originalFieldOrder(request),
          'unsupportedReason': request.unsupportedReason,
        },
    ];
    run.terminal = 'running';
    for (var index = 0; index < plan.entries.length; index++) {
      final entry = plan.entries[index];
      final request = plan.companion.requestFor(entry);
      if (request.unsupportedReason != null) continue;
      current = entry.key;
      plan.requireInputsAndSource();
      request.frameCase.requireScene(plan.scenesByKey[entry.key]!);
      run
        ..markAttempt(request)
        ..publish();
      final suffix = docsSurfaceBytesSha256(
        utf8.encode(entry.key),
      ).substring(0, 16);
      final name = '${index.toString().padLeft(6, '0')}-$suffix';
      final result = await captureEgoMeasurementFrameContext(
        entry: entry,
        book: plan.companion,
        bookReferences: boot.books,
        wholeBooksHeadHtml: boot.html,
        runtimeScript: runtime,
        space: plan.space,
        page: plan.page,
        workDir: Directory(p.join(plan.work.path, name)),
        packetDirectory: Directory(p.join(plan.output.path, 'packets', name)),
        protectedPaths: [
          plan.root.path,
          plan.manifest.path,
          plan.frameBookFile.path,
          plan.companionFile.path,
          plan.work.path,
          p.join(plan.root.path, 'test/parity/captured'),
        ],
        roster: roster,
        themeConfig: theme,
        vendoredTailwindScript: tailwind,
        fontFaceCss: fonts,
        iconifyHeadHtml: icons,
        retainRecord: (record) => run.retain(entry.key, record),
      );
      if (result.record != null) run.retain(entry.key, result.record!);
      run.execution[entry.key] = {
        'attempted': true,
        'workerExitCode': result.workerExitCode,
        'cleanupComplete': result.cleanupComplete,
        'logsComplete': result.logsComplete,
        'workerOutcome': result.raw,
        'operationSucceeded': result.succeeded,
      };
      if (!result.succeeded) {
        final publication = result.raw['packetOutcome'];
        final failure = publication is Map
            ? publication['clientError'] ?? result.raw['captureError']
            : result.raw['captureError'];
        run.failures[entry.key] = '$failure';
        if (!result.mayContinueAfterSourceError) {
          throw StateError(
            'Integrity/IO/cleanup/unknown failure stops further rows: ${entry.key}',
          );
        }
      }
      // Continuing is limited to a distinct row after actual cleanup AND a
      // fresh source/input check, never a retry or style exclusion.
      plan.requireInputsAndSource();
      run.publish();
    }
    current = null;
    run.checkInputs();
    run.terminal = run.failures.isEmpty
        ? 'completed'
        : 'completedWithSourceErrors';
    run.publish();
    return run.failures.isNotEmpty;
  } on Object catch (error, stack) {
    if (current != null) run.failures.putIfAbsent(current, () => '$error');
    if (current != null) {
      run.execution[current] = {
        ...run.execution[current]!,
        'failure': '$error',
        'stopFurtherRows': true,
        if (error is WebFrameContextWorkerFailure) ...{
          'workerMayStillBeRunning': error.workerMayStillBeRunning,
          'logDrainObserved': error.logDrainObserved,
          'resultReadError': error.resultReadError,
        },
      };
    }
    run
      ..terminal = 'failed'
      ..terminalError = '$error';
    try {
      run.checkInputs();
    } on Object catch (checkError) {
      stderr.writeln('Input EOF also failed: $checkError');
    }
    try {
      run.publish();
    } on Object catch (writeError) {
      stderr.writeln('Failure ledger also failed: $writeError');
    }
    Error.throwWithStackTrace(error, stack);
  }
}

final class _Plan {
  _Plan({
    required this.root,
    required this.manifest,
    required this.frameBookFile,
    required this.companionFile,
    required this.companionBytes,
    required this.companionSha,
    required this.companion,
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
      'companion-book',
      'companion-book-sha256',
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
        '--frame-book=ABS --frame-book-sha256=SHA '
        '--companion-book=ABS --companion-book-sha256=SHA --source-head=HEAD '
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
    final companionFile = input('companion-book');
    final companionBytes = companionFile.readAsBytesSync();
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(flags['manifest-sha256']!) ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(flags['frame-book-sha256']!) ||
        docsSurfaceBytesSha256(manifestBytes) != flags['manifest-sha256'] ||
        docsSurfaceBytesSha256(frameBytes) != flags['frame-book-sha256'] ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(flags['companion-book-sha256']!) ||
        docsSurfaceBytesSha256(companionBytes) !=
            flags['companion-book-sha256']) {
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
    final companion = DocsMeasurementFrameContextBook.fromJson(
      jsonDecode(utf8.decode(companionBytes)),
      frameBook: book,
      originalEntries: entries,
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
      companionFile: companionFile,
      companionBytes: companionBytes,
      companionSha: flags['companion-book-sha256']!,
      companion: companion,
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
      requestBook: companionFile,
      additionalDisjointDirectories: [
        manifest.parent,
        frameBookFile.parent,
        companionFile.parent,
        pending.work,
      ],
    );
    final work = prepareDocsSurfaceOutputDirectory(
      output: pending.work,
      canonicalOutput: Directory(p.join(root.path, 'test/parity/captured')),
      sourceRoot: root,
      requestBook: companionFile,
      additionalDisjointDirectories: [
        manifest.parent,
        frameBookFile.parent,
        companionFile.parent,
        output,
      ],
    );
    return _Plan(
      root: root,
      manifest: manifest,
      frameBookFile: frameBookFile,
      companionFile: companionFile,
      companionBytes: companionBytes,
      companionSha: flags['companion-book-sha256']!,
      companion: companion,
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
  final File companionFile;
  final Uint8List companionBytes;
  final String companionSha;
  final DocsMeasurementFrameContextBook companion;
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
        FileSystemEntity.typeSync(companionFile.path, followLinks: false) !=
            FileSystemEntityType.file ||
        docsSurfaceBytesSha256(companionFile.readAsBytesSync()) !=
            companionSha ||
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
    Directory(p.join(plan.output.path, 'collector-ledgers')).createSync();
    Directory(p.join(plan.output.path, 'packets')).createSync();
    for (final request in plan.companion.requests) {
      records[request.key] = request.unread(
        platform: 'web',
        status: request.unsupportedReason == null
            ? DocsContextAuditStatus.unattempted
            : DocsContextAuditStatus.unsupported,
        reason:
            request.unsupportedReason ??
            'Original supported row was not attempted.',
      );
      execution[request.key] = {'attempted': false};
    }
  }
  final _Plan plan;
  final records = <String, DocsMeasurementFrameContextRecord>{};
  final execution = <String, Map<String, Object?>>{};
  final failures = <String, String>{};
  final publicationFailures = <String, String>{};
  int _revision = 0;
  Map<String, Object?>? _previous;
  String terminal = 'initialized';
  String? terminalError;
  String inputEOF = 'notChecked';
  String? inputEOFError;

  void markAttempt(DocsMeasurementFrameContextRequest request) {
    records[request.key] = request.unread(
      platform: 'web',
      status: DocsContextAuditStatus.notCompleted,
      reason:
          'Actual row attempt started; no completed source record acquired.',
    );
    execution[request.key] = {'attempted': true};
  }

  void retain(String key, DocsMeasurementFrameContextRecord record) {
    final request = plan.companion.requests.singleWhere(
      (request) => request.key == key,
    );
    final checked = DocsSurfaceContextAuditRow.fromJson(
      record.audit.toJson(),
      request: request.surfaceRequest,
      sourceRecord: record.sourceRecord,
    );
    if (record.sourceRecord.readEvent == null ||
        checked.toJson()['sourceReadStatus'] != 'sampled') {
      throw const FormatException('Actual sampled source record required.');
    }
    final prior = records[key];
    if (prior?.sourceRecord.readEvent != null &&
        (docsSurfaceJsonSha256(prior!.sourceRecord.toJson()) !=
                docsSurfaceJsonSha256(record.sourceRecord.toJson()) ||
            docsSurfaceJsonSha256(prior.audit.toJson()) !=
                docsSurfaceJsonSha256(record.audit.toJson()))) {
      throw const FormatException(
        'Historical source/context record cannot be replaced.',
      );
    }
    records[key] = record;
  }

  void checkInputs() {
    try {
      plan.requireInputsAndSource();
      inputEOF = 'unchanged';
    } on Object catch (error) {
      inputEOF = 'failed';
      inputEOFError = '$error';
      rethrow;
    }
  }

  void publish() {
    for (final path in [
      plan.output.path,
      p.join(plan.output.path, 'collector-ledgers'),
    ]) {
      if (FileSystemEntity.typeSync(path, followLinks: false) !=
              FileSystemEntityType.directory ||
          Directory(path).resolveSymbolicLinksSync() != path) {
        throw StateError('Owned collector directory path changed.');
      }
    }
    final previous = _previous;
    if (previous != null) {
      final file = File(previous['path']! as String);
      if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
              FileSystemEntityType.file ||
          docsSurfaceBytesSha256(file.readAsBytesSync()) !=
              previous['sha256'] ||
          file.lengthSync() != previous['bytes'] ||
          '0o${(file.statSync().mode & 0x1ff).toRadixString(8)}' !=
              previous['mode']) {
        throw StateError('Previous collector revision changed.');
      }
    }
    final name = 'collector-${(_revision++).toString().padLeft(6, '0')}.json';
    final file = File(p.join(plan.output.path, 'collector-ledgers', name));
    final payload = {
      'schemaVersion': 1,
      'quantityId': 'docs-frame-context-collector-v1-unpaired',
      'captureId': plan.companion.surfaceBook.captureId,
      'sourceHead': plan.head,
      'sourceTree': plan.tree,
      'manifestSha256': plan.manifestSha,
      'frameBookSha256': plan.frameBookSha,
      'companionBookSha256': plan.companionSha,
      'previousLedgerRef': _previous,
      'terminalState': terminal,
      'terminalError': terminalError,
      'sourceInputEOFStatus': inputEOF,
      'sourceInputEOFError': inputEOFError,
      'auditBook': plan.companion
          .completeAudit(platform: 'web', records: records)
          .toJson(),
      'executionRows': [
        for (final entry in plan.entries)
          {'key': entry.key, ...execution[entry.key]!},
      ],
      'failures': failures,
      'publicationFailures': publicationFailures,
      'sourceAuthenticated': false,
      'pairEligible': false,
      'PNGAttempted': false,
      'sharedFrameProved': false,
      'constraintCorrespondenceProved': false,
      'cropCorrespondenceProved': false,
      'wholePaintExtentProved': false,
    };
    try {
      file
        ..createSync(exclusive: true)
        ..writeAsStringSync('${jsonEncode(payload)}\n', flush: true);
      File('${file.path}.committed')
        ..createSync(exclusive: true)
        ..writeAsStringSync('complete', flush: true);
      final bytes = file.readAsBytesSync();
      _previous = {
        'path': file.absolute.path,
        'sha256': docsSurfaceBytesSha256(bytes),
        'bytes': bytes.length,
        'mode': '0o${(file.statSync().mode & 0x1ff).toRadixString(8)}',
      };
    } on Object catch (error) {
      publicationFailures[file.path] = '$error';
      rethrow;
    }
  }
}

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
import 'src/model/docs_normal_capture_context.dart';
import 'src/model/docs_surface_capture_request.dart';
import 'src/model/docs_variant_row_body.dart';
import 'src/model/docs_variant_row_surface_capture.dart';
import 'src/model/docs_variant_row_surface_transport.dart';
import 'src/model/matrix_entry.dart';
import 'src/model/property_field.dart';
import 'src/web/ego_docs_surface_packet_backend.dart';
import 'src/web/ego_docs_variant_row_surface_backend.dart';
import 'src/web/local_fonts.dart';
import 'src/web/local_icons.dart';
import 'src/web/offline_tailwind_harness.dart';
import 'src/web/runtime_capture.dart';

/// Separate opt-in ordinary-body producer; the authored-frame CLI is unchanged.
Future<void> main(List<String> args) async {
  try {
    if (await _capture(_Plan.open(args))) exitCode = ParityExitCode.infraFailed;
  } on Object catch (error) {
    stderr.writeln('[capture_docs_variant_row_surface] $error');
    exitCode = ParityExitCode.infraFailed;
  }
}

/// One execution core for the old entry and the explicit context sibling.
Future<bool> runDocsVariantRowSurfaceCapture(
  List<String> args, {
  required DocsNormalCaptureProfile contextProfile,
}) => _capture(_Plan.open(args, contextProfile: contextProfile));

Future<bool> _capture(_Plan plan) async {
  final run = _Run(plan);
  String? current;
  try {
    run.publish();
    final boot = createDocsVariantRowSurfaceBootdata(
      manifest: plan.manifestBytes,
      bodyBook: plan.bodyBytes,
    );
    requestRuntimeCaptureArtifactRetention(
      sourceRoot: plan.root,
      outputDirectory: plan.compiler,
      additionalDisjointPaths: [
        plan.output.path,
        plan.work.path,
        plan.manifest.parent.path,
        plan.bodyFile.parent.path,
      ],
    );
    final runtime = await loadRuntimeCaptureScript();
    final theme = ThemeConfig.defaults();
    final tailwind = loadVendoredTailwindScript();
    final fonts = buildLocalFontFaceCss();
    final icons = buildLocalIconifyHeadHtml();
    final roster = [
      for (final bodyCase in plan.book.cases)
        <String, Object?>{
          'key': bodyCase.key,
          'request': bodyCase.originalRequest.toJson(),
          'fieldOrder': _fieldOrder(bodyCase.originalRequest),
          'unsupportedReason': bodyCase.unsupportedReason,
        },
    ];
    run.terminal = 'running';
    for (var index = 0; index < plan.entries.length; index++) {
      final entry = plan.entries[index];
      final bodyCase = plan.book.caseFor(entry);
      if (!bodyCase.supportsBody) continue;
      current = entry.key;
      plan.requireInputsAndSource();
      run
        ..markAttempt(entry.key)
        ..publish();
      final suffix = docsSurfaceBytesSha256(
        utf8.encode(entry.key),
      ).substring(0, 16);
      final name = '${index.toString().padLeft(6, '0')}-$suffix';
      final result = await captureEgoVariantRowSurface(
        entry: entry,
        book: plan.book,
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
          plan.bodyFile.path,
          plan.work.path,
          plan.compiler.path,
          p.join(plan.root.path, 'test/parity/captured'),
        ],
        roster: roster,
        themeConfig: theme,
        vendoredTailwindScript: tailwind,
        fontFaceCss: fonts,
        iconifyHeadHtml: icons,
        retainRecord: (packet) => run.retain(entry.key, packet),
        contextProfile: plan.contextProfile,
      );
      if (result.record case final packet?) run.retain(entry.key, packet);
      run.execution[entry.key] = {
        'attempted': true,
        'workerExitCode': result.workerExitCode,
        'cleanupComplete': result.cleanupComplete,
        'logsComplete': result.logsComplete,
        'workerOutcome': result.raw,
        'operationSucceeded': result.succeeded,
      };
      if (!result.succeeded) {
        final outcome = result.raw['packetOutcome'];
        final failure = outcome is Map
            ? outcome['clientError'] ?? result.raw['captureError']
            : result.raw['captureError'];
        run.failures[entry.key] = '$failure';
        if (!result.mayContinueAfterSourceError) {
          throw StateError('Integrity/IO/cleanup failure stops further rows.');
        }
      }
      plan.requireInputsAndSource();
      run
        ..pending.remove(entry.key)
        ..publish();
    }
    current = null;
    run.checkInputs();
    run.terminal = run.failures.isEmpty
        ? 'completed'
        : 'completedWithSourceErrors';
    run.publish();
    return run.failures.isNotEmpty;
  } on Object catch (error, stack) {
    if (current != null) {
      run.failures.putIfAbsent(current, () => '$error');
      run.execution[current] = {
        ...?run.execution[current],
        'failure': '$error',
        'stopFurtherRows': true,
        if (error is DocsPacketWorkerFailure) ...{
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

List<String> _fieldOrder(DocsSurfaceCaptureRequest request) {
  final seen = <String>{};
  final order = <String>[];
  for (final probe in request.descriptor['probes']! as List) {
    for (final value in (probe as Map)['fields']! as List) {
      final field = value as String;
      if (seen.add(field)) order.add(field);
    }
  }
  if (order.length != PropertyField.values.length ||
      !order.toSet().containsAll(PropertyField.values.map((f) => f.name))) {
    throw const FormatException('All original fields must remain in order.');
  }
  return order;
}

/// Exact original eleven-flag contract, before any filesystem access.
Map<String, String> parseDocsVariantRowSurfaceArguments(List<String> args) {
  const names = {
    'manifest',
    'manifest-sha256',
    'body-book',
    'body-book-sha256',
    'source-head',
    'source-tree',
    'out',
    'work',
    'compiler-out',
    'space',
    'page',
  };
  final flags = parseFlags(args);
  if (args.length != names.length ||
      flags.length != names.length ||
      !names.every(flags.containsKey) ||
      flags.values.any((v) => v.trim().isEmpty) ||
      args.any((v) => !v.startsWith('--') || !v.contains('='))) {
    throw ArgumentError(
      'Required ordinary-only flags: --manifest=ABS '
      '--manifest-sha256=SHA --body-book=ABS --body-book-sha256=SHA '
      '--source-head=HEAD --source-tree=TREE --out=NEW_ABS '
      '--work=NEW_ABS --compiler-out=NEW_ABS --space=OWNED_ID '
      '--page=OWNED_LABEL. No filters or legacy flags.',
    );
  }
  return flags;
}

final class _Plan {
  _Plan({
    required this.root,
    required this.manifest,
    required this.bodyFile,
    required this.manifestBytes,
    required this.bodyBytes,
    required this.manifestSha,
    required this.bodySha,
    required this.head,
    required this.tree,
    required this.entries,
    required this.book,
    required this.scenes,
    required this.output,
    required this.work,
    required this.compiler,
    required this.space,
    required this.page,
    required this.inputRefs,
    this.contextProfile,
  });

  factory _Plan.open(
    List<String> args, {
    DocsNormalCaptureProfile? contextProfile,
  }) {
    final flags = parseDocsVariantRowSurfaceArguments(args);
    final space = int.tryParse(flags['space']!);
    if (space == null || space <= 0 || flags['page']!.trim() != flags['page']) {
      throw const FormatException('Existing owned space/page required.');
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
    final bodyFile = input('body-book');
    final manifestBytes = manifest.readAsBytesSync();
    final bodyBytes = bodyFile.readAsBytesSync();
    final manifestSha = flags['manifest-sha256']!;
    final bodySha = flags['body-book-sha256']!;
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(manifestSha) ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(bodySha) ||
        docsSurfaceBytesSha256(manifestBytes) != manifestSha ||
        docsSurfaceBytesSha256(bodyBytes) != bodySha) {
      throw const FormatException('Literal ordinary input SHA changed.');
    }
    final raw = jsonDecode(utf8.decode(manifestBytes));
    if (raw is! Map || raw.length != 1 || raw['entries'] is! List) {
      throw const FormatException('Whole original manifest required.');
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
        throw const FormatException('Original descriptor cannot be reduced.');
      }
      entries.add(entry);
    }
    if (entries.isEmpty) throw const FormatException('Empty original roster.');
    final book = DocsVariantRowBodyBook.fromJson(
      jsonDecode(utf8.decode(bodyBytes)),
    )..requireOriginal(entries: entries, actualManifestSha256: manifestSha);
    if (contextProfile != null) {
      for (final row in book.cases) {
        DocsNormalCaptureProfile.fromRequest(row.originalRequest);
      }
    }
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
    for (final name in ['out', 'work', 'compiler-out']) {
      if (!p.isAbsolute(flags[name]!)) {
        throw FormatException('Fresh absolute output required: $name');
      }
    }
    final pending = _Plan(
      root: root,
      manifest: manifest,
      bodyFile: bodyFile,
      manifestBytes: manifestBytes,
      bodyBytes: bodyBytes,
      manifestSha: manifestSha,
      bodySha: bodySha,
      head: flags['source-head']!,
      tree: flags['source-tree']!,
      entries: entries,
      book: book,
      scenes: scenes,
      output: Directory(p.normalize(flags['out']!)),
      work: Directory(p.normalize(flags['work']!)),
      compiler: Directory(p.normalize(flags['compiler-out']!)),
      space: space,
      page: flags['page']!,
      inputRefs: [_inputRef(manifest), _inputRef(bodyFile)],
      contextProfile: contextProfile,
    )..requireInputsAndSource();
    // Validate all three destinations before creating any of them.
    final destinations = [pending.output, pending.work, pending.compiler];
    final validated = <Directory>[];
    for (final destination in destinations) {
      validated.add(
        validateDocsSurfaceOutputDirectory(
          output: destination,
          canonicalOutput: Directory(p.join(root.path, 'test/parity/captured')),
          sourceRoot: root,
          requestBook: bodyFile,
          additionalDisjointDirectories: [
            manifest.parent,
            bodyFile.parent,
            ...destinations.where((other) => !identical(other, destination)),
          ],
        ),
      );
    }
    validated[0].createSync(recursive: true);
    validated[1].createSync(recursive: true);
    return _Plan(
      root: root,
      manifest: manifest,
      bodyFile: bodyFile,
      manifestBytes: manifestBytes,
      bodyBytes: bodyBytes,
      manifestSha: manifestSha,
      bodySha: bodySha,
      head: pending.head,
      tree: pending.tree,
      entries: entries,
      book: book,
      scenes: scenes,
      output: validated[0],
      work: validated[1],
      compiler: validated[2],
      space: space,
      page: pending.page,
      inputRefs: pending.inputRefs,
      contextProfile: contextProfile,
    );
  }

  final Directory root;
  final File manifest;
  final File bodyFile;
  final Uint8List manifestBytes;
  final Uint8List bodyBytes;
  final String manifestSha;
  final String bodySha;
  final String head;
  final String tree;
  final List<MatrixEntry> entries;
  final DocsVariantRowBodyBook book;
  final DocsNormalCaptureProfile? contextProfile;
  final Map<String, DocsScene> scenes;
  final Directory output;
  final Directory work;
  final Directory compiler;
  final int space;
  final String page;
  final List<Map<String, Object?>> inputRefs;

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
        git(['status', '--porcelain', '--untracked-files=all']).isNotEmpty) {
      throw StateError('Current clean source epoch changed.');
    }
    if (inputRefs[0]['sha256'] != manifestSha ||
        inputRefs[1]['sha256'] != bodySha) {
      throw StateError('Literal input changed before its retained reference.');
    }
    for (final ref in inputRefs) {
      if (jsonEncode(_inputRef(File(ref['path']! as String))) !=
          jsonEncode(ref)) {
        throw StateError('Literal ordinary input changed.');
      }
    }
    for (final bodyCase in book.cases) {
      final identity = bodyCase.originalRequest.identity.toJson();
      if (identity['sourceHead'] != head || identity['sourceTree'] != tree) {
        throw StateError('Ordinary request belongs to another source epoch.');
      }
      bodyCase.requireScene(scenes[bodyCase.key]!);
    }
    for (final entry in kDocsVariantRowBodySourcePaths.entries) {
      final expected = book.sources[entry.key]!;
      final file = File(p.join(root.path, entry.value));
      if (expected.repoPath != entry.value ||
          FileSystemEntity.typeSync(file.path, followLinks: false) !=
              FileSystemEntityType.file) {
        throw StateError('Original normal origin changed: ${entry.key}');
      }
      final bytes = file.readAsBytesSync();
      if (bytes.length != expected.bytes ||
          docsSurfaceBytesSha256(bytes) != expected.sha256) {
        throw StateError('Original normal origin changed: ${entry.key}');
      }
    }
  }
}

Map<String, Object?> _inputRef(File file) {
  if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
      FileSystemEntityType.file) {
    throw StateError('Original input must remain a regular file.');
  }
  final before = file.statSync();
  final bytes = file.readAsBytesSync();
  final after = file.statSync();
  if (before.size != after.size ||
      before.mode != after.mode ||
      before.modified != after.modified) {
    throw StateError('Original input changed during its read.');
  }
  return {
    'path': file.path,
    'sha256': docsSurfaceBytesSha256(bytes),
    'bytes': bytes.length,
    'mode': '0o${(before.mode & 0xfff).toRadixString(8)}',
  };
}

final class _Run {
  _Run(this.plan) {
    Directory(p.join(plan.output.path, 'collector-ledgers')).createSync();
    Directory(p.join(plan.output.path, 'packets')).createSync();
    for (final entry in plan.entries) {
      execution[entry.key] = {'attempted': false};
    }
  }
  final _Plan plan;
  final records = <String, DocsVariantRowSurfacePacket>{};
  final pending = <String>{};
  final attempted = <String>[];
  final execution = <String, Map<String, Object?>>{};
  final failures = <String, String>{};
  final publicationFailures = <String, String>{};
  final _history = <Map<String, Object?>>[];
  int _revision = 0;
  String terminal = 'initialized';
  String? terminalError;
  String inputEOF = 'notChecked';
  String? inputEOFError;

  void markAttempt(String key) {
    if (attempted.contains(key)) throw StateError('A row cannot be retried.');
    attempted.add(key);
    pending.add(key);
    execution[key] = {'attempted': true};
  }

  void retain(String key, DocsVariantRowSurfacePacket packet) {
    final checked = completeDocsVariantRowSurfacePackets(
      book: plan.book,
      platform: 'web',
      records: {key: packet},
      failures: const {},
    )[plan.book.cases.indexWhere((row) => row.key == key)];
    final prior = records[key];
    if (prior != null &&
        (docsSurfaceJsonSha256(prior.sourceRecord.toJson()) !=
                docsSurfaceJsonSha256(checked.sourceRecord.toJson()) ||
            docsSurfaceJsonSha256(prior.audit.toJson()) !=
                docsSurfaceJsonSha256(checked.audit.toJson()))) {
      throw StateError('Historical ordinary packet cannot be replaced.');
    }
    records[key] = checked;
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
        throw StateError('Owned collector directory changed.');
      }
    }
    for (final expected in _history) {
      final marker = File('${expected['path']}.committed');
      if (FileSystemEntity.typeSync(marker.path, followLinks: false) !=
              FileSystemEntityType.file ||
          marker.readAsStringSync() != 'complete' ||
          jsonEncode(_inputRef(File(expected['path']! as String))) !=
              jsonEncode(expected)) {
        throw StateError('Immutable collector history changed.');
      }
    }
    final complete = completeDocsVariantRowSurfacePackets(
      book: plan.book,
      platform: 'web',
      records: records,
      failures: {
        for (final key in pending) key: 'Actual attempt has not completed.',
        ...failures,
      },
    );
    final payload = {
      'schemaVersion': 1,
      'quantityId': 'docs-original-variant-row-surface-collector-v1-unpaired',
      'captureId': plan.book.originalBook.captureId,
      'sourceHead': plan.head,
      'sourceTree': plan.tree,
      'manifestSha256': plan.manifestSha,
      'bodyBookSha256': plan.bodySha,
      'harnessPolicy': kDocsVariantRowSurfaceHarnessPolicy,
      'normalContextProfile': ?plan.contextProfile?.toJson(),
      'literalInputRefs': plan.inputRefs,
      'previousLedgerRef': _history.isEmpty ? null : _history.last,
      'terminalState': terminal,
      'terminalError': terminalError,
      'sourceInputEOFStatus': inputEOF,
      'sourceInputEOFError': inputEOFError,
      'originalEntries': plan.entries.map((entry) => entry.toJson()).toList(),
      'originalBodyBook': plan.book.toJson(),
      'packets': [
        for (final packet in complete)
          {
            'sourceRecord': packet.sourceRecord.toJson(),
            'audit': packet.audit.toJson(),
          },
      ],
      'executionRows': [
        for (final entry in plan.entries)
          {
            'key': entry.key,
            ...execution[entry.key]!,
          },
      ],
      'attemptedKeys': attempted,
      'failures': failures,
      'publicationFailures': publicationFailures,
      'PNGAttempted': false,
      'sourceAuthenticated': false,
      'pairEligible': false,
      'sharedFrameProved': false,
      'constraintCorrespondenceProved': false,
      'cropCorrespondenceProved': false,
      'wholePaintExtentProved': false,
      'fixtureEquivalenceProved': false,
    };
    final name = 'collector-${(_revision++).toString().padLeft(6, '0')}.json';
    final file = File(p.join(plan.output.path, 'collector-ledgers', name));
    try {
      file
        ..createSync(exclusive: true)
        ..writeAsStringSync('${jsonEncode(payload)}\n', flush: true);
      final ref = _inputRef(file);
      File('${file.path}.committed')
        ..createSync(exclusive: true)
        ..writeAsStringSync('complete', flush: true);
      _history.add(ref);
    } on Object catch (error) {
      publicationFailures[file.path] = '$error';
      rethrow;
    }
  }
}

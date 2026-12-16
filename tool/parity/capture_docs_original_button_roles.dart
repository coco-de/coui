#!/usr/bin/env dart

import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:path/path.dart' as p;

import 'src/cli/docs_original_button_role_inputs.dart';
import 'src/cli/docs_surface_output.dart';
import 'src/model/docs_original_button_role_batch.dart';
import 'src/model/docs_original_button_role_capture.dart';
import 'src/model/docs_scene_frame_context.dart';
import 'src/model/docs_surface_capture_request.dart';
import 'src/source/docs_original_button_role.dart';
import 'src/web/ego_docs_original_button_role_backend.dart';
import 'src/web/local_fonts.dart';
import 'src/web/local_icons.dart';
import 'src/web/offline_tailwind_harness.dart';
import 'src/web/runtime_capture.dart';

/// Explicit internal Ego producer using original entry descriptors and roles.
/// Outputs sampled statuses, not a source-authenticated parity verdict.
Future<void> main(List<String> args) async {
  try {
    await _capture(args);
  } on Object catch (error) {
    stderr.writeln('[capture_docs_original_button_roles] $error');
    exitCode = 2;
  }
}

/// Closed CLI parsing kept separate from source and browser side effects.
Map<String, String> parseDocsOriginalButtonRoleCaptureFlags(List<String> args) {
  const names = {
    'cases',
    'manifest',
    'manifest-sha256',
    'source-root',
    'source-head',
    'source-tree',
    'out',
    'work',
    'compiler-out',
    'space',
    'page',
    'ego-helper',
    'ego-helper-sha256',
    'context-profile',
    'batch-start',
    'batch-end',
    'source-origin',
  };
  final flags = <String, String>{};
  for (final argument in args) {
    final match = RegExp(r'^--([^=]+)=(.+)$').firstMatch(argument);
    if (match == null ||
        !names.contains(match[1]) ||
        flags.containsKey(match[1])) {
      throw const FormatException(
        'Unique original role capture flags required.',
      );
    }
    flags[match[1]!] = match[2]!;
  }
  if (!flags.keys.toSet().containsAll(
    names.difference({
      'context-profile',
      'batch-start',
      'batch-end',
      'source-origin',
    }),
  )) {
    throw const FormatException('Missing original role capture input.');
  }
  if (flags.containsKey('source-origin') &&
      !const {'true', 'false'}.contains(flags['source-origin'])) {
    throw const FormatException('Original role source-origin must be boolean.');
  }
  return flags;
}

Future<void> _capture(List<String> args) async {
  final flags = parseDocsOriginalButtonRoleCaptureFlags(args);
  final sourceOrigin = flags['source-origin'] == 'true';
  final source = Directory(flags['source-root']!).resolveSymbolicLinksSync();
  if (source != findRepoRoot().resolveSymbolicLinksSync()) {
    throw const FormatException('This checkout must be the declared source.');
  }
  String git(List<String> arguments) {
    final result = Process.runSync('git', arguments, workingDirectory: source);
    if (result.exitCode != 0) throw StateError('Source Git read failed.');
    return (result.stdout as String).trim();
  }

  void requireSource() {
    if (git(['rev-parse', 'HEAD']) != flags['source-head'] ||
        git(['rev-parse', 'HEAD^{tree}']) != flags['source-tree'] ||
        git(['status', '--porcelain', '--untracked-files=all']).isNotEmpty) {
      throw StateError('Original role capture source changed.');
    }
  }

  requireSource();
  final caseFile = File(flags['cases']!);
  final manifest = File(flags['manifest']!);
  final caseBytes = caseFile.readAsBytesSync();
  final manifestBytes = manifest.readAsBytesSync();
  if (docsSurfaceBytesSha256(manifestBytes) != flags['manifest-sha256']) {
    throw const FormatException('Original manifest byte SHA changed.');
  }
  final rawCases = jsonDecode(utf8.decode(caseBytes));
  final rawManifest = jsonDecode(utf8.decode(manifestBytes));
  if (rawCases is! List || rawCases.isEmpty) {
    throw const FormatException('Original case array required.');
  }
  final cases = rawCases.map(DocsOriginalButtonRoleCase.fromJson).toList();
  final entries = originalButtonRoleEntries(
    cases: cases,
    manifest: rawManifest,
  );
  for (final (index, c) in cases.indexed) {
    c.originalRequest.requireEntry(entries[index]);
    final identity = c.originalRequest.identity.toJson();
    final scene = resolveDocsScene(
      entries[index].component,
      entries[index].variant,
    );
    if (identity['sourceHead'] != flags['source-head'] ||
        identity['sourceTree'] != flags['source-tree'] ||
        docsSurfaceJsonSha256(scene.toJson()) !=
            docsSurfaceJsonSha256(c.scene.toJson())) {
      throw const FormatException(
        'Original source/scene case correspondence changed.',
      );
    }
  }
  // Every original90 entry has already passed the existing source/scene and
  // complete-manifest checks above. Batch flags never hide unselected inputs.
  final batchRange = DocsOriginalButtonRoleBatchRange.optional(
    start: flags['batch-start'],
    end: flags['batch-end'],
    fullCases: cases,
    fullCaseBookByteSha256: docsSurfaceBytesSha256(caseBytes),
    originalManifestByteSha256: flags['manifest-sha256']!,
    sourceHead: flags['source-head']!,
    sourceTree: flags['source-tree']!,
  );
  if (batchRange != null &&
      (rawManifest is! Map ||
          rawManifest['entries'] is! List ||
          (rawManifest['entries']! as List).length != 20370)) {
    throw const FormatException(
      'Original full20370 manifest required in batch mode.',
    );
  }
  final selectedIndices =
      batchRange?.globalIndices ??
      [
        for (var index = 0; index < cases.length; index++) index,
      ];
  final helper = File(flags['ego-helper']!);
  final helperSha = docsSurfaceBytesSha256(helper.readAsBytesSync());
  if (helperSha != flags['ego-helper-sha256']) {
    throw const FormatException('Actual Ego helper byte SHA changed.');
  }
  final space = int.parse(flags['space']!);
  if (space <= 0 || flags['page']!.isEmpty) {
    throw const FormatException('Owned Ego space/page required.');
  }
  final profile = flags.containsKey('context-profile')
      ? DocsSceneFrameContextProfile.fromName(flags['context-profile']!)
      : null;
  final output = Directory(p.absolute(flags['out']!));
  final work = Directory(p.absolute(flags['work']!));
  final compiler = Directory(p.absolute(flags['compiler-out']!));
  for (final directory in [output, work, compiler]) {
    validateDocsSurfaceOutputDirectory(
      output: directory,
      canonicalOutput: directory.path == output.path ? work : output,
      sourceRoot: Directory(source),
      requestBook: caseFile,
      additionalDisjointDirectories: [
        manifest.parent,
        if (directory.path != compiler.path) compiler,
        if (directory.path == compiler.path) work,
      ],
    );
  }
  requestRuntimeCaptureArtifactRetention(
    sourceRoot: Directory(source),
    outputDirectory: compiler,
    additionalDisjointPaths: [
      output.path,
      work.path,
      caseFile.path,
      manifest.path,
    ],
  );
  output.createSync(recursive: true);
  work.createSync(recursive: true);
  final captures = <String, DocsOriginalButtonRoleCapture>{};
  final sourceOrigins = <String, Map<String, Object?>>{};
  final sourceOriginHistories = <String, Map<String, Object?>>{};
  final completedSourceOriginGroups = <String>{};
  String? failure;
  void requireInputs() {
    requireSource();
    if (docsSurfaceBytesSha256(caseFile.readAsBytesSync()) !=
            docsSurfaceBytesSha256(caseBytes) ||
        docsSurfaceBytesSha256(manifest.readAsBytesSync()) !=
            flags['manifest-sha256'] ||
        docsSurfaceBytesSha256(helper.readAsBytesSync()) != helperSha) {
      throw StateError('Capture input bytes changed.');
    }
  }

  void publish(String terminal) {
    final rows = batchRange != null
        ? [
            for (final index in selectedIndices)
              if (captures[cases[index].originalKey] case final captured?)
                captured.toJson(),
          ]
        : [
            for (final c in cases)
              (captures[c.originalKey] ??
                      DocsOriginalButtonRoleCapture.complete(
                        roleCase: c,
                        platform: 'web',
                        records: {},
                        failures: {
                          for (final role in c.roles)
                            role.role:
                                failure ??
                                'Original role not attempted before '
                                    'capture stopped.',
                        },
                      ))
                  .toJson(),
          ];
    final captureFile = File(p.join(output.path, 'captures.json'));
    final captureBytes = utf8.encode(
      '${const JsonEncoder.withIndent('  ').convert(rows)}\n',
    );
    captureFile.writeAsBytesSync(captureBytes, flush: true);
    if (batchRange != null) {
      final mode = (captureFile.statSync().mode & 0xFFF)
          .toRadixString(8)
          .padLeft(3, '0');
      final batch = DocsOriginalButtonRoleCaptureBatch(
        range: batchRange,
        platform: 'web',
        terminal: terminal,
        failure: failure,
        captureBytes: captureBytes,
        captureFileMode: '0o$mode',
      );
      File(p.join(output.path, 'batch.json')).writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(batch.toJson())}\n',
        flush: true,
      );
    }
    File(p.join(output.path, 'run.json')).writeAsStringSync(
      jsonEncode({
        'schemaVersion': 1,
        'terminal': terminal,
        'failure': failure,
        'sourceHead': flags['source-head'],
        'sourceTree': flags['source-tree'],
        'manifestSha256': flags['manifest-sha256'],
        'caseBytesSha256': docsSurfaceBytesSha256(caseBytes),
        'completedEntryCount': captures.length,
        'expectedEntryCount': selectedIndices.length,
        if (batchRange != null) 'batch': batchRange.toJson(),
        'sourceAuthenticated': false,
        'sharedCaseAuthenticated': false,
        'sharedFrameProved': false,
        'constraintCorrespondenceProved': false,
        'textScaleEquivalenceProved': false,
        'cropCorrespondenceProved': false,
        'wholePaintExtentProved': false,
        'pairEligible': false,
      }),
      flush: true,
    );
    if (sourceOrigin) {
      final expectedRoles = selectedIndices.fold<int>(
        0,
        (count, index) => count + cases[index].roles.length,
      );
      final completed = sourceOrigins.entries
          .where(
            (entry) =>
                completedSourceOriginGroups.contains(entry.key) &&
                entry.value['groupComplete'] == true,
          )
          .length;
      final acceptedRoles = sourceOrigins.entries
          .where(
            (entry) => completedSourceOriginGroups.contains(entry.key),
          )
          .fold<int>(
            0,
            (count, entry) =>
                count +
                (entry.value['roles']! as List)
                    .where(
                      (row) => (row as Map)['status'] == 'accepted',
                    )
                    .length,
          );
      final cohortComplete =
          terminal == 'completed' &&
          completed == selectedIndices.length &&
          acceptedRoles == expectedRoles;
      final completedKeys = completedSourceOriginGroups;
      final historyByKey = sourceOriginHistories;
      const historyKind =
          'normal-docs-original-button-role-source-origin-'
          'history-summary';
      File(p.join(output.path, 'source-origin.json')).writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert({
          'schemaVersion': 2,
          'kind': 'normal-docs-original-button-role-source-origin-summary',
          'platform': 'web',
          'terminal': terminal,
          'failure': failure,
          'expectedEntryCount': selectedIndices.length,
          'completedEntryCount': completed,
          'expectedRoleCount': expectedRoles,
          'acceptedRoleCount': acceptedRoles,
          'groupComplete': cohortComplete,
          'entries': [
            for (final index in selectedIndices)
              if (completedKeys.contains(cases[index].originalKey))
                if (sourceOrigins[cases[index].originalKey] case final value?) {
                    'originalKey': cases[index].originalKey,
                    'diagnostics': value,
                  },
          ],
          'historicalOnly': true,
          'sourceAuthenticated': false,
          'sharedCaseAuthenticated': false,
          'sharedFrameProved': false,
          'constraintCorrespondenceProved': false,
          'textScaleEquivalenceProved': false,
          'cropCorrespondenceProved': false,
          'wholePaintExtentProved': false,
          'pairEligible': false,
        })}\n',
        flush: true,
      );
      File(p.join(output.path, 'source-origin-history.json')).writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert({
          'schemaVersion': 2,
          'kind': historyKind,
          'platform': 'web',
          'terminal': terminal,
          'failure': failure,
          'expectedEntryCount': selectedIndices.length,
          'expectedRoleCount': expectedRoles,
          'retainedEntryCount': sourceOriginHistories.length,
          'retainedRoleCount': sourceOriginHistories.values.fold<int>(
            0,
            (count, value) => count + (value['roles']! as List).where(
                  (row) => (row as Map)['retainedSourceLiteral'] is String,
                ).length,
          ),
          'entries': [
            for (final index in selectedIndices)
              if (historyByKey[cases[index].originalKey] case final value?) {
                  'originalKey': cases[index].originalKey,
                  'history': value,
                },
          ],
          'historicalOnly': true,
          'groupComplete': false,
          'sourceAuthenticated': false,
          'sharedCaseAuthenticated': false,
          'sharedFrameProved': false,
          'constraintCorrespondenceProved': false,
          'textScaleEquivalenceProved': false,
          'cropCorrespondenceProved': false,
          'wholePaintExtentProved': false,
          'pairEligible': false,
        })}\n',
        flush: true,
      );
    }
  }

  publish('running');
  try {
    final theme = ThemeConfig.defaults();
    final tailwind = loadVendoredTailwindScript();
    final fonts = buildLocalFontFaceCss();
    final icons = buildLocalIconifyHeadHtml();
    for (final index in selectedIndices) {
      final c = cases[index];
      requireInputs();
      final caseWork = Directory(
        p.join(work.path, index.toString().padLeft(6, '0')),
      );
      void retainSourceOrigin() {
        if (!sourceOrigin) return;
        for (final (name, target) in [
          ('source-origin-history.json', sourceOriginHistories),
          ('source-origin.json', sourceOrigins),
        ]) {
          final diagnostic = File(p.join(caseWork.path, name));
          if (!diagnostic.existsSync()) continue;
          final raw = jsonDecode(diagnostic.readAsStringSync());
          if (raw is! Map<String, Object?>) {
            throw const FormatException('Source-origin object required.');
          }
          target[c.originalKey] = raw;
        }
      }

      late final DocsOriginalButtonRoleCapture capture;
      try {
        capture = await captureDocsOriginalButtonRoles(
          roleCase: c,
          entry: entries[index],
          space: space,
          page: flags['page']!,
          workDir: caseWork,
          themeConfig: theme,
          vendoredTailwindScript: tailwind,
          fontFaceCss: fonts,
          iconifyHeadHtml: icons,
          egoHelper: helper,
          egoHelperSha256: helperSha,
          contextProfile: profile,
          originalButtonRoleSourceOrigin: sourceOrigin,
        );
      } on Object catch (error, stack) {
        if (error is DocsOriginalButtonRoleCaptureFailure) {
          if (error.capture case final historical?) {
            captures[c.originalKey] = DocsOriginalButtonRoleCapture.fromJson(
              historical.toJson(),
              roleCase: c,
              platform: 'web',
            );
          }
        }
        try {
          retainSourceOrigin();
        } on Object catch (historyError) {
          stderr.writeln(
            'Failed source-origin history retention: $historyError',
          );
        }
        Error.throwWithStackTrace(error, stack);
      }
      // Completed historical data is retained before any later source check.
      captures[c.originalKey] = capture;
      retainSourceOrigin();
      if (sourceOrigin) completedSourceOriginGroups.add(c.originalKey);
      publish('running');
      requireInputs();
    }
    publish('completed');
  } on Object catch (error, stack) {
    failure = '$error';
    try {
      publish('failed');
    } on Object catch (publicationError) {
      stderr.writeln('Failed diagnostic publication: $publicationError');
    }
    Error.throwWithStackTrace(error, stack);
  }
}

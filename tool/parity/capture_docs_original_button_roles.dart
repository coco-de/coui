#!/usr/bin/env dart

import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:path/path.dart' as p;

import 'src/cli/docs_original_button_role_inputs.dart';
import 'src/cli/docs_surface_output.dart';
import 'src/model/docs_original_button_role_capture.dart';
import 'src/model/docs_scene_frame_context.dart';
import 'src/model/docs_surface_capture_request.dart';
import 'src/source/docs_original_button_role.dart';
import 'src/web/ego_docs_original_button_role_backend.dart';
import 'src/web/local_fonts.dart';
import 'src/web/local_icons.dart';
import 'src/web/offline_tailwind_harness.dart';
import 'src/web/runtime_capture_artifacts.dart';

/// Explicit internal Ego producer. Inputs are original entries, never role keys.
/// Outputs sampled statuses, not a source-authenticated parity verdict.
Future<void> main(List<String> args) async {
  try {
    await _capture(args);
  } on Object catch (error) {
    stderr.writeln('[capture_docs_original_button_roles] $error');
    exitCode = 2;
  }
}

Future<void> _capture(List<String> args) async {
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
  if (!flags.keys.toSet().containsAll(names.difference({'context-profile'}))) {
    throw const FormatException('Missing original role capture input.');
  }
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
    final rows = [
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
                          'Original role not attempted before capture stopped.',
                  },
                ))
            .toJson(),
    ];
    File(p.join(output.path, 'captures.json')).writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(rows)}\n',
      flush: true,
    );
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
        'expectedEntryCount': cases.length,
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
  }

  publish('running');
  try {
    final theme = ThemeConfig.defaults();
    final tailwind = loadVendoredTailwindScript();
    final fonts = buildLocalFontFaceCss();
    final icons = buildLocalIconifyHeadHtml();
    for (final (index, c) in cases.indexed) {
      requireInputs();
      late final DocsOriginalButtonRoleCapture capture;
      try {
        capture = await captureDocsOriginalButtonRoles(
          roleCase: c,
          entry: entries[index],
          space: space,
          page: flags['page']!,
          workDir: Directory(
            p.join(work.path, index.toString().padLeft(6, '0')),
          ),
          themeConfig: theme,
          vendoredTailwindScript: tailwind,
          fontFaceCss: fonts,
          iconifyHeadHtml: icons,
          egoHelper: helper,
          egoHelperSha256: helperSha,
          contextProfile: profile,
        );
      } on DocsOriginalButtonRoleCaptureFailure catch (error) {
        if (error.capture case final historical?) {
          captures[c.originalKey] = DocsOriginalButtonRoleCapture.fromJson(
            historical.toJson(),
            roleCase: c,
            platform: 'web',
          );
        }
        rethrow;
      }
      // Completed historical data is retained before any later source check.
      captures[c.originalKey] = capture;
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

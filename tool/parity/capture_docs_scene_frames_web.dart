// Internal opt-in driver; existing capture CLIs and defaults are unchanged.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:path/path.dart' as p;

import 'src/cli/flags.dart';
import 'src/model/docs_scene_frame_context.dart';
import 'src/model/docs_surface_capture_request.dart' show docsSurfaceJsonSha256;
import 'src/report/docs_scene_frame_pair.dart';
import 'src/web/docs_logical_frame_raster.dart';
import 'src/web/local_fonts.dart';
import 'src/web/local_icons.dart';
import 'src/web/offline_tailwind_harness.dart';
import 'src/web/runtime_capture.dart';
import 'src/web/runtime_capture_artifacts.dart'
    show validateRuntimeCaptureArtifactOutput;

const _kBrowserSoftCap = Duration(seconds: 240);

const Map<String, bool> _kUnproved = {
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
};

/// Checks the retained normal producer result, not a new source capability.
/// The existing capture already performed held-node guards and remote release.
void requireDocsSceneWebExport({
  required DocsSceneFramePairCase originalCase,
  required Map<String, Object?> raw,
  required String originalPngPath,
  required Uint8List pngBytes,
  DocsSceneFrameContextProfile? contextProfile,
}) {
  final png = raw['originalPNG'];
  final cleanupErrors = raw['cleanupErrors'];
  final context = raw['declaredContext'];
  final incoming = context is Map ? context['incomingEnvironment'] : null;
  final restored = context is Map
      ? context['afterRestorationEnvironment']
      : null;
  final setup = context is Map ? context['afterSetupEnvironment'] : null;
  final host = context is Map ? context['frameHost'] : null;
  final viewport = raw['before'] is Map
      ? (raw['before']! as Map)['viewport']
      : null;
  final contextValid = contextProfile == null
      ? raw['metricsOrCSSMutation'] == false && context == null
      : raw['metricsOrCSSMutation'] == true &&
            context is Map &&
            docsSurfaceJsonSha256(context['profile']) ==
                docsSurfaceJsonSha256(contextProfile.toJson()) &&
            incoming is Map &&
            incoming.keys.toSet().containsAll(const {
              'width',
              'height',
              'outerWidth',
              'outerHeight',
              'dpr',
              'offline',
              'mobile',
              'touchPoints',
              'screen',
              'visual',
            }) &&
            restored is Map &&
            docsSurfaceJsonSha256(incoming) ==
                docsSurfaceJsonSha256(restored) &&
            setup is Map &&
            setup['width'] == contextProfile.logicalWidth &&
            setup['height'] == contextProfile.logicalHeight &&
            setup['dpr'] == contextProfile.devicePixelRatio &&
            host is Map &&
            host['documentLanguage'] == contextProfile.localeTag &&
            host['direction'] == contextProfile.textDirection &&
            viewport is Map &&
            viewport['width'] == contextProfile.logicalWidth &&
            viewport['height'] == contextProfile.logicalHeight &&
            viewport['dpr'] == contextProfile.devicePixelRatio &&
            context['profileConsumed'] == true &&
            context['incomingObservableEnvironmentRestored'] == true &&
            context['hiddenOverrideIdentityProved'] == false &&
            context['imageOrCSSSubstitutionNeverApplied'] == true;
  if (raw['captureComplete'] != true ||
      raw['failure'] != null ||
      raw['entryKey'] != originalCase.originalEntry.key ||
      raw['sceneTag'] != originalCase.sceneTag ||
      raw['logicalUnitId'] != originalCase.logicalUnitId ||
      raw['componentFieldsRead'] != false ||
      raw['paddingQuantityRead'] != false ||
      !contextValid ||
      _kUnproved.keys.any((key) => raw[key] != false) ||
      cleanupErrors is! List ||
      cleanupErrors.isNotEmpty ||
      png is! Map ||
      png['path'] != originalPngPath ||
      png['bytes'] != pngBytes.length ||
      png['sha256'] != sha256.convert(pngBytes).toString()) {
    throw StateError('Failed, late or foreign original frame result.');
  }
}

/// A partial or interrupted write remains evidence, never the final index.
void publishDocsSceneWebIndex({
  required File index,
  required Map<String, Object?> metadata,
}) {
  final pending = File('${index.path}.pending');
  if (p.basename(index.path) != 'index.json' ||
      FileSystemEntity.typeSync(index.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
    throw StateError('The final Web index must be fresh.');
  }
  pending
    ..createSync(exclusive: true)
    ..writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(metadata),
      flush: true,
    );
  if (FileSystemEntity.typeSync(index.path, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw StateError('The final Web index appeared before publication.');
  }
  pending.renameSync(index.path);
}

Future<void> main(List<String> args) async {
  final flags = parseFlags(args);
  const requiredFlags = {
    'source-root',
    'source-head',
    'source-tree',
    'manifest',
    'manifest-sha256',
    'out',
    'captured-dir',
    'space',
    'page',
    'ego-helper',
    'ego-helper-sha256',
  };
  final acceptedFlags = {
    ...requiredFlags,
    'context-profile',
    'owned-child-layout',
    'ssr-button-paint-roots',
    'client-button-paint-roots',
  };
  final optionalFlagCount =
      (flags.containsKey('context-profile') ? 1 : 0) +
      (flags.containsKey('owned-child-layout') ? 1 : 0) +
      (flags.containsKey('ssr-button-paint-roots') ? 1 : 0) +
      (flags.containsKey('client-button-paint-roots') ? 1 : 0);
  if (args.length != requiredFlags.length + optionalFlagCount ||
      flags.keys.toSet().difference(acceptedFlags).isNotEmpty ||
      requiredFlags.difference(flags.keys.toSet()).isNotEmpty ||
      flags.values.any((value) => value.isEmpty) ||
      !RegExp(r'^[0-9a-f]{40}$').hasMatch(flags['source-head']!) ||
      !RegExp(r'^[0-9a-f]{40}$').hasMatch(flags['source-tree']!) ||
      !RegExp(r'^[0-9a-f]{64}$').hasMatch(flags['manifest-sha256']!) ||
      !RegExp(r'^[0-9a-f]{64}$').hasMatch(flags['ego-helper-sha256']!) ||
      (flags.containsKey('owned-child-layout') &&
          flags['owned-child-layout'] != 'true') ||
      (flags.containsKey('ssr-button-paint-roots') &&
          flags['ssr-button-paint-roots'] != 'true') ||
      (flags.containsKey('client-button-paint-roots') &&
          flags['client-button-paint-roots'] != 'true') ||
      (flags.containsKey('client-button-paint-roots') &&
          (flags.containsKey('owned-child-layout') ||
              flags.containsKey('ssr-button-paint-roots'))) ||
      (flags.containsKey('owned-child-layout') &&
          flags.containsKey('ssr-button-paint-roots'))) {
    throw ArgumentError('All eleven explicit opt-in flags are required.');
  }
  final contextName = flags['context-profile'];
  final contextProfile = contextName == null
      ? null
      : DocsSceneFrameContextProfile.fromName(contextName);
  final root = Directory(flags['source-root']!).resolveSymbolicLinksSync();
  final helper = File(flags['ego-helper']!).absolute;
  final manifest = File(flags['manifest']!).absolute;
  final space = int.parse(flags['space']!);
  final page = flags['page']!;
  if (space <= 0 || page.isEmpty) {
    throw ArgumentError('An actual owned browser page is required.');
  }
  void requireInputs() {
    if (Directory.current.resolveSymbolicLinksSync() != root ||
        findRepoRoot().resolveSymbolicLinksSync() != root) {
      throw StateError('Run from the declared genuine source checkout.');
    }
    String git(List<String> argv) {
      final result = Process.runSync('git', ['-C', root, ...argv]);
      if (result.exitCode != 0) {
        throw StateError('Source Git observation failed: ${result.stderr}');
      }
      return (result.stdout as String).trim();
    }

    final pathHead = Platform.environment['PATH']
        ?.split(
          Platform.isWindows ? ';' : ':',
        )
        .first;
    if (git(['rev-parse', 'HEAD']) != flags['source-head'] ||
        git(['rev-parse', 'HEAD^{tree}']) != flags['source-tree'] ||
        git(['status', '--porcelain']).isNotEmpty ||
        helper.uri.pathSegments.last != 'ego-browser' ||
        pathHead != helper.parent.path ||
        sha256.convert(helper.readAsBytesSync()).toString() !=
            flags['ego-helper-sha256'] ||
        sha256.convert(manifest.readAsBytesSync()).toString() !=
            flags['manifest-sha256']) {
      throw StateError(
        'Declared source, manifest or Ego launch input changed.',
      );
    }
  }

  requireInputs();
  for (final entry in {
    'docs_core': 'docs_core/lib/internal/preview/scenes.dart',
    'coui_web': 'packages/coui_web/lib/coui_web.dart',
  }.entries) {
    final library = entry.key == 'docs_core'
        ? 'internal/preview/scenes.dart'
        : 'coui_web.dart';
    final resolved = await Isolate.resolvePackageUri(
      Uri.parse('package:${entry.key}/$library'),
    );
    if (resolved == null ||
        resolved.scheme != 'file' ||
        File.fromUri(resolved).resolveSymbolicLinksSync() !=
            File(p.join(root, entry.value)).resolveSymbolicLinksSync()) {
      throw StateError('Capture packages must resolve to this checkout.');
    }
  }
  final plan = prepareDocsSceneFramePairPlan(
    manifest: (jsonDecode(manifest.readAsStringSync()) as Map).cast(),
    buttonScenes: readDocsScenes('button'),
  );
  void requireScene(DocsSceneFramePairCase originalCase) {
    final current = resolveDocsScene(
      'button',
      originalCase.originalEntry.variant,
    );
    if (docsSurfaceJsonSha256(current.toJson()) !=
        docsSurfaceJsonSha256(originalCase.originalScene.toJson())) {
      throw StateError('The full original normal scene/body changed.');
    }
  }

  plan.cases.forEach(requireScene);
  final requestedOut = Directory(flags['out']!);
  final requestedCaptured = Directory(flags['captured-dir']!);
  if (!p.isAbsolute(requestedOut.path) ||
      !p.isAbsolute(requestedCaptured.path) ||
      requestedOut.path.split(Platform.pathSeparator).contains('..') ||
      requestedCaptured.path.split(Platform.pathSeparator).contains('..') ||
      FileSystemEntity.typeSync(
            requestedCaptured.path,
            followLinks: false,
          ) !=
          FileSystemEntityType.directory) {
    throw StateError('Fresh raw and existing shared PNG paths are required.');
  }
  final captured = Directory(requestedCaptured.resolveSymbolicLinksSync());
  if (p.equals(root, captured.path) ||
      p.isWithin(root, captured.path) ||
      p.isWithin(captured.path, root)) {
    throw StateError('Shared PNG output must be outside the source checkout.');
  }
  final out = validateRuntimeCaptureArtifactOutput(
    outputDirectory: requestedOut,
    sourceRoot: Directory(root),
    additionalDisjointPaths: [captured.path],
  );
  // Validate all cases before O1, browser work or output creation.
  requireInputs();
  out.createSync(recursive: true);
  final documentDirs = [
    for (final (index, originalCase) in plan.cases.indexed)
      Directory('${out.path}/${index + 1}-${originalCase.sceneTag}'),
  ];
  final records = <Map<String, Object?>>[];
  final cleanupErrors = <String>[];
  final metadata = <String, Object?>{
    'sourceHead': flags['source-head'],
    'sourceTree': flags['source-tree'],
    'manifestSHA256': flags['manifest-sha256'],
    'manifestEntries': plan.originalEntries.length,
    if (flags['owned-child-layout'] == 'true')
      'ownedChildLayoutDiagnosticRequested': true,
    if (flags['ssr-button-paint-roots'] == 'true')
      'ssrButtonPaintRootsDiagnosticRequested': true,
    if (flags['client-button-paint-roots'] == 'true')
      'clientButtonPaintRootsDiagnosticRequested': true,
    if (contextProfile != null)
      'declaredSceneFrameContext': contextProfile.toJson(),
    'predeclaredCases': [
      for (final c in plan.cases)
        {
          'descriptor': c.originalEntry.toJson(),
          'scene': c.originalScene.toJson(),
          'probeRole': c.probeRole,
          'logicalUnitId': c.logicalUnitId,
        },
    ],
    'entryKeysAndProbeRolesAreCorrelationOnly': true,
    'runtimeOptimization': 'O1-existing-canonical-loader',
    'SSRJavaScriptExecutionClaimed': false,
    'browserSoftSeconds': 240,
    'parentHardSecondsRequired': 300,
    'parentCleanupSecondsRequired': 60,
    'records': records,
    'cleanupErrors': cleanupErrors,
    ..._kUnproved,
  };
  Object? primary;
  Timer? timer;
  Directory? active;
  var expired = false;
  Future<void> phase(String name, Map<String, Object?> data) async {
    stdout.writeln(jsonEncode({'phase': name, ...data}));
    await stdout.flush();
  }

  try {
    requestRuntimeCaptureArtifactRetention(
      sourceRoot: Directory(root),
      outputDirectory: Directory('${out.path}/runtime-compile'),
      additionalDisjointPaths: [
        captured.path,
        ...documentDirs.map((dir) => dir.path),
      ],
    );
    await phase('runtime-O1-prewarm-begin', {
      'UTC': DateTime.now().toUtc().toIso8601String(),
    });
    final script = await loadRuntimeCaptureScript();
    metadata['prewarmedJavaScriptSHA256'] = sha256
        .convert(utf8.encode(script))
        .toString();
    metadata['runtimeArtifactsManifest'] =
        '${out.path}/runtime-compile/runtime-capture-artifacts.v1.json';
    await phase('runtime-O1-prewarm-end', {
      'UTC': DateTime.now().toUtc().toIso8601String(),
      'artifacts': metadata['runtimeArtifactsManifest'],
    });
    final theme = ThemeConfig.defaults();
    final tailwind = loadVendoredTailwindScript(repoRoot: root);
    final fonts = buildLocalFontFaceCss(repoRoot: root);
    final icons = buildLocalIconifyHeadHtml(repoRoot: root);
    final deadline = DateTime.now().add(_kBrowserSoftCap);
    await phase('browser-six-begin', {
      'UTC': DateTime.now().toUtc().toIso8601String(),
      'softSeconds': 240,
    });
    timer = Timer(_kBrowserSoftCap, () {
      expired = true;
      primary ??= StateError('Browser soft cap reached.');
      final current = active;
      if (current != null && current.existsSync()) {
        try {
          File('${current.path}/cancel.json').writeAsStringSync(
            '{"reason":"browser-soft-cap"}',
            flush: true,
          );
        } on Object catch (error) {
          metadata['cancelWriteFailure'] = error.toString();
          cleanupErrors.add(error.toString());
        }
      }
    });
    for (final (index, originalCase) in plan.cases.indexed) {
      if (primary != null || expired) {
        records.add({
          'sceneTag': originalCase.sceneTag,
          'status': 'not-attempted-after-failure',
          ..._kUnproved,
        });
        continue;
      }
      final work = documentDirs[index];
      active = work;
      try {
        requireInputs();
        requireScene(originalCase);
        final remaining = deadline.difference(DateTime.now()).inMilliseconds;
        if (remaining <= 0) {
          throw StateError('Browser soft cap reached.');
        }
        final third = remaining ~/ 3;
        final timeout = third < 1
            ? 1
            : third > 30000
            ? 30000
            : third;
        final raw = await captureEgoDocsLogicalFrame(
          entry: originalCase.originalEntry,
          normalVariantRow: originalCase.sceneTag == 'VariantRow',
          contextProfile: contextProfile,
          ownedChildLayout:
              flags['owned-child-layout'] == 'true' &&
              const {'SizeSpec', 'Card'}.contains(originalCase.sceneTag),
          ssrButtonPaintRoots:
              flags['ssr-button-paint-roots'] == 'true' &&
              const {'SizeSpec', 'Card'}.contains(originalCase.sceneTag),
          clientButtonPaintRoots:
              flags['client-button-paint-roots'] == 'true' &&
              const {'SizeSpec', 'Card'}.contains(originalCase.sceneTag),
          space: space,
          page: page,
          workDir: work,
          themeConfig: theme,
          vendoredTailwindScript: tailwind,
          fontFaceCss: fonts,
          iconifyHeadHtml: icons,
          sourceManifest: manifest,
          timeoutMs: timeout,
        );
        if (expired || !DateTime.now().isBefore(deadline)) {
          throw StateError('Late original frame result.');
        }
        requireInputs();
        requireScene(originalCase);
        final originalPng = File('${work.path}/frame.png');
        final bytes = originalPng.readAsBytesSync();
        requireDocsSceneWebExport(
          originalCase: originalCase,
          raw: raw,
          originalPngPath: originalPng.path,
          pngBytes: bytes,
          contextProfile: contextProfile,
        );
        if (expired || !DateTime.now().isBefore(deadline)) {
          throw StateError('Late original frame result before export.');
        }
        final exported = plan.exportOriginalPng(
          originalCase: originalCase,
          platform: .web,
          entryKey: originalCase.originalEntry.key,
          probeRole: originalCase.probeRole,
          actualSceneTag: raw['sceneTag']! as String,
          actualLogicalUnitId: raw['logicalUnitId']! as String,
          pngBytes: bytes,
          capturedDir: captured,
        );
        if (expired || !DateTime.now().isBefore(deadline)) {
          throw StateError('Late original PNG export.');
        }
        records.add({
          'sceneTag': originalCase.sceneTag,
          'status': 'exported',
          'logicalUnitId': raw['logicalUnitId'],
          'failure': null,
          'cleanupErrors': raw['cleanupErrors'],
          'entryKey': originalCase.originalEntry.key,
          'probeRole': originalCase.probeRole,
          'rawResult': '${work.path}/result.json',
          if (flags['owned-child-layout'] == 'true' &&
              const {'SizeSpec', 'Card'}.contains(originalCase.sceneTag))
            'ownedChildLayoutDiagnostic':
                '${work.path}/owned-child-layout.json',
          if (flags['ssr-button-paint-roots'] == 'true' &&
              const {'SizeSpec', 'Card'}.contains(originalCase.sceneTag))
            'ssrButtonPaintRootsDiagnostic':
                '${work.path}/button-paint-roots.json',
          if (flags['client-button-paint-roots'] == 'true' &&
              const {'SizeSpec', 'Card'}.contains(originalCase.sceneTag))
            'clientButtonPaintRootsDiagnostic':
                '${work.path}/client-button-paint-roots.json',
          if (contextProfile != null) 'declaredContext': raw['declaredContext'],
          'originalPNG': originalPng.path,
          'exportedPNG': exported.path,
          'bytes': bytes.length,
          'sha256': sha256.convert(bytes).toString(),
          'runtimeEmbeddingRequired':
              (flags['client-button-paint-roots'] == 'true' &&
                  const {'SizeSpec', 'Card'}.contains(originalCase.sceneTag)) ||
              requiresClientCapture(originalCase.originalEntry),
          ..._kUnproved,
        });
      } on Object catch (error) {
        primary ??= error;
        records.add({
          'sceneTag': originalCase.sceneTag,
          'status': 'failed',
          'workDirectory': work.path,
          'failure': error.toString(),
          ..._kUnproved,
        });
      } finally {
        active = null;
      }
    }
    if (primary == null) {
      requireInputs();
      plan.cases.forEach(requireScene);
      if (expired || !DateTime.now().isBefore(deadline)) {
        throw StateError('Late final Web producer checks.');
      }
    }
  } on Object catch (error) {
    primary ??= error;
  } finally {
    timer?.cancel();
  }
  for (var index = records.length; index < plan.cases.length; index++) {
    records.add({
      'sceneTag': plan.cases[index].sceneTag,
      'status': 'not-attempted-after-failure',
      ..._kUnproved,
    });
  }
  metadata['failure'] = primary?.toString();
  metadata['exportedWebPngCount'] = records
      .where((row) => row['status'] == 'exported')
      .length;
  metadata['wholeLibraryParityClaimed'] = false;
  try {
    publishDocsSceneWebIndex(
      index: File('${out.path}/index.json'),
      metadata: metadata,
    );
  } on Object catch (error) {
    primary ??= error;
    stderr.writeln('Index IO: $error');
  }
  if (primary != null) {
    stderr.writeln(primary);
    exitCode = 1;
  }
}

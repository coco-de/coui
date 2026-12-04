@Tags(['parity'])
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'package:path/path.dart' as p;

import '../../../../tool/parity/src/cli/docs_surface_output.dart';
import '../../../../tool/parity/src/model/capture_clock.dart';
import '../../../../tool/parity/src/model/capture_surface.dart';
import '../../../../tool/parity/src/model/docs_measurement_frame.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/model/parity_theme.dart';
import 'capture_host.dart';
import 'capture_localizations.dart';
import 'capture_motion_host.dart';
import 'docs_measurement_frame.dart';
import 'integer_capture.dart';
import 'parity_capture_binding.dart';
import 'parity_fonts.dart';
import 'parity_page_background.dart';

const _envNames = {
  'PARITY_FRAME_MANIFEST',
  'PARITY_FRAME_MANIFEST_SHA256',
  'PARITY_FRAME_BOOK',
  'PARITY_FRAME_BOOK_SHA256',
  'PARITY_FRAME_SOURCE_HEAD',
  'PARITY_FRAME_SOURCE_TREE',
  'PARITY_FRAME_OUT',
};

void main() {
  ParityCaptureBinding();
  final values = {for (final key in _envNames) key: Platform.environment[key]};
  if (values.values.every((value) => value == null || value.isEmpty)) {
    testWidgets(
      'no authored-frame capture requested',
      (_) async {},
      skip: true,
    );
    return;
  }
  if (values.values.any((value) => value == null || value.isEmpty)) {
    throw const FormatException('Partial authored-frame opt-in is invalid.');
  }
  final plan = _Plan.open({for (final e in values.entries) e.key: e.value!});
  final run = _Run(plan)..publish(); // Complete initial unattempted roster.
  setUpAll(() async {
    try {
      await loadParityFonts();
      final cache = Directory(p.join(plan.output.path, 'normal-icon-input'))
        ..createSync();
      File(
        p.join(
          plan.root.path,
          'tool/parity/vendor/iconify/lucide-1.2.121.json',
        ),
      ).copySync(p.join(cache.path, 'lucide.json'));
      coui.IconResolver.instance.cacheDir = cache.path;
      await coui.IconResolver.instance.loadFromDisk();
    } on Object catch (error, stack) {
      run
        ..terminal = 'setup-failed'
        ..terminalError = '$error'
        ..checkInputsAfterFailure();
      try {
        run.publish();
      } on Object catch (ledgerError) {
        stderr.writeln('Frame setup publication also failed: $ledgerError');
      }
      Error.throwWithStackTrace(error, stack);
    }
  });
  tearDownAll(coui.IconResolver.instance.clearMemoryCache);
  testWidgets('original ordered authored-frame roster', (tester) async {
    run.terminal = 'running';
    String? current;
    try {
      for (final entry in plan.entries) {
        current = entry.key;
        final frameCase = plan.book.caseFor(entry);
        if (!frameCase.supportsFrame) {
          run.rows[entry.key] = frameCase.unread(
            platform: 'flutter',
            status: DocsMeasurementFrameReadStatus.unsupported,
            reason: frameCase.unsupportedReason!,
          );
          continue;
        }
        run.attemptedSupported.add(entry.key);
        await withClock(
          Clock.fixed(kCaptureNow),
          () => _capture(tester, plan, run, entry, frameCase),
        );
      }
      current = null;
      run
        ..checkInputsAtEOF()
        ..terminal = 'completed'
        ..publish();
    } on Object catch (error, stack) {
      if (current != null) {
        run.failures[current] = '$error';
      }
      run
        ..terminal = 'failed'
        ..terminalError = '$error'
        ..checkInputsAfterFailure();
      try {
        run.publish();
      } on Object catch (ledgerError) {
        stderr.writeln('Frame publication also failed: $ledgerError');
      }
      Error.throwWithStackTrace(error, stack);
    }
  });
}

Future<void> _capture(
  WidgetTester tester,
  _Plan plan,
  _Run run,
  MatrixEntry entry,
  DocsMeasurementFrameCase frameCase,
) async {
  final originalPhysicalSize = tester.view.physicalSize;
  final actualDpr = tester.view.devicePixelRatio;
  if (actualDpr <= 0 ||
      originalPhysicalSize.width / actualDpr != kCaptureAvailableWidthPx) {
    throw StateError('Original logical capture width must remain unchanged.');
  }
  tester.view.physicalSize = Size(originalPhysicalSize.width, 1200 * actualDpr);
  addTearDown(() => tester.view.physicalSize = originalPhysicalSize);
  final key = GlobalKey();
  final frame = NativeDocsMeasurementFrame.create(
    frameCase: frameCase,
    scene: plan.scenesByKey[entry.key]!,
    key: key,
  ); // One factory call.
  final dark = entry.theme == ParityTheme.dark;
  coui.ThemeData styled(coui.CoreThemeData core) => coui.applySurfaceStyle(
    coui.ThemeData.fromCore(core),
    surfaceStyle: entry.surfaceStyle,
    highContrast: false,
    devicePixelRatio: 1,
  );
  final light = styled(coui.CoreThemePresets.light);
  final night = styled(coui.CoreThemePresets.dark);
  final active = dark ? night : light;
  final content = IconTheme.merge(
    data: active.iconTheme.medium.copyWith(
      color: active.colorScheme.onSurface.toValue(),
    ),
    child: coui.AppBrightnessThemes(
      light: light,
      dark: night,
      child: frame.widget,
    ),
  );
  final app = captureLocalizations(
    child: coui.Theme(
      data: active,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: material.Material(
          color: material.Colors.transparent,
          textStyle: active.typography.bodyMedium
              .toValue(theme: active)
              .copyWith(color: active.colorScheme.onSurface.toValue()),
          child: Overlay(
            key: ValueKey(entry.key),
            initialEntries: [
              OverlayEntry(
                builder: (_) => captureHost(
                  child: ColoredBox(
                    color: parityPageBackground(dark: dark),
                    child: captureMotionHost(
                      component: entry.component,
                      child: content,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpWidget(app); // One mount, no integer-width rebuilding.
  final pumps = await tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 3),
  );
  final engineError = tester.takeException();
  if (engineError != null) {
    throw StateError('Frame mount/layout failed: $engineError');
  }
  final witness = frame.bind(hostElement: key.currentContext! as Element);
  final row = witness.read(
    checkpoint: {
      'origin':
          'actual normal settlement barrier before frame raster acquisition',
      'pumpAndSettleReturnedPumps': pumps,
      'schedulerPhase': tester.binding.schedulerPhase.name,
      'hasScheduledFrame': tester.binding.hasScheduledFrame,
      'transientCallbackCount': tester.binding.transientCallbackCount,
      'rasterPixelRatio': 1,
    },
  );
  // Durable real event before any PNG await/write.
  run
    ..rows[entry.key] = row
    ..writeRow(row)
    ..publish();
  ui.Image? image;
  try {
    final boundary = witness.pngBoundary;
    witness.requireCurrent();
    image = await tester.runAsync(() => rasterizeAtChromeHeight(boundary));
    final actualImage = image;
    if (actualImage == null) {
      throw StateError('No actual frame raster returned.');
    }
    witness.requireCurrent();
    final data = await tester.runAsync(
      () => actualImage.toByteData(format: ui.ImageByteFormat.png),
    );
    if (data == null) {
      throw StateError('Frame PNG encoding returned no bytes.');
    }
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    if (bytes.isEmpty) {
      throw StateError('Actual frame PNG is empty.');
    }
    final name = '${entry.key}.flutter.measurement-frame.v1.png';
    // Validate prospective metadata before writing, but do not publish written
    // status until the actual synchronous PNG write has completed successfully.
    final written = row.withPngOutcome(
      status: DocsMeasurementFramePngStatus.written,
      reason: null,
      artifact: {
        'relativePath': name,
        'sha256': docsSurfaceBytesSha256(bytes),
        'bytes': bytes.length,
        'pixelWidth': actualImage.width,
        'pixelHeight': actualImage.height,
      },
    );
    File(p.join(plan.output.path, name)).writeAsBytesSync(bytes, flush: true);
    run.rows[entry.key] = written;
  } on Object catch (error) {
    run.rows[entry.key] = row.withPngOutcome(
      status: DocsMeasurementFramePngStatus.failed,
      reason: 'Frame raster/currentness/encode/write failed: $error',
    );
    // Outer failure handler republishes the complete roster and actual read.
    rethrow;
  } finally {
    image?.dispose();
  }
  // PNG bytes are already written. Later JSON I/O failure must not relabel it.
  run.writeRow(run.rows[entry.key]!);
  run.publish();
}

final class _Plan {
  _Plan(
    this.root,
    this.manifest,
    this.frameBookFile,
    this.manifestSha,
    this.frameBookSha,
    this.head,
    this.tree,
    this.entries,
    this.book,
    this.scenesByKey,
    this.output,
  );
  factory _Plan.open(Map<String, String> env) {
    File absoluteFile(String key) {
      final name = env[key]!;
      if (!p.isAbsolute(name) ||
          FileSystemEntity.typeSync(name, followLinks: false) !=
              FileSystemEntityType.file) {
        throw FormatException(
          'Expected an absolute original regular file: $key',
        );
      }
      return File(name);
    }

    final root = findRepoRoot();
    final manifest = absoluteFile('PARITY_FRAME_MANIFEST');
    final frameBookFile = absoluteFile('PARITY_FRAME_BOOK');
    final manifestBytes = manifest.readAsBytesSync();
    final frameBytes = frameBookFile.readAsBytesSync();
    if (docsSurfaceBytesSha256(manifestBytes) !=
            env['PARITY_FRAME_MANIFEST_SHA256'] ||
        docsSurfaceBytesSha256(frameBytes) != env['PARITY_FRAME_BOOK_SHA256']) {
      throw const FormatException(
        'Actual manifest/frame-book byte SHA changed.',
      );
    }
    final raw = jsonDecode(utf8.decode(manifestBytes));
    if (raw is! Map || raw.length != 1 || raw['entries'] is! List) {
      throw const FormatException(
        'Expected the whole original manifest envelope.',
      );
    }
    final entries = <MatrixEntry>[];
    for (final value in raw['entries']! as List) {
      final original = (value as Map).cast<String, Object?>();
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
    final book =
        DocsMeasurementFrameBook.fromJson(
          jsonDecode(utf8.decode(frameBytes)),
        )..requireOriginal(
          entries: entries,
          actualManifestSha256: env['PARITY_FRAME_MANIFEST_SHA256']!,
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
    final outputName = env['PARITY_FRAME_OUT']!;
    if (!p.isAbsolute(outputName)) {
      throw const FormatException('Output must be absolute.');
    }
    // Verify source/inputs BEFORE creating output. Rechecked on controlled EOF.
    final pending = _Plan(
      root,
      manifest,
      frameBookFile,
      env['PARITY_FRAME_MANIFEST_SHA256']!,
      env['PARITY_FRAME_BOOK_SHA256']!,
      env['PARITY_FRAME_SOURCE_HEAD']!,
      env['PARITY_FRAME_SOURCE_TREE']!,
      entries,
      book,
      scenes,
      Directory(outputName),
    )..requireInputsAndSource();
    final legacy = [
      'PARITY_OUT',
      'PARITY_DOCS_SURFACE_OBSERVATIONS_OUT',
      'PARITY_DOCS_SURFACE_CONTEXT_OUT',
    ];
    final output = prepareDocsSurfaceOutputDirectory(
      output: Directory(outputName),
      canonicalOutput: Directory(p.join(root.path, 'test/parity/captured')),
      sourceRoot: root,
      requestBook: frameBookFile,
      additionalDisjointDirectories: [
        manifest.parent,
        for (final key in legacy)
          if (Platform.environment[key]?.isNotEmpty ?? false)
            Directory(Platform.environment[key]!),
      ],
    );
    return _Plan(
      root,
      manifest,
      frameBookFile,
      pending.manifestSha,
      pending.frameBookSha,
      pending.head,
      pending.tree,
      entries,
      book,
      scenes,
      output,
    );
  }

  final Directory root;
  final File manifest;
  final File frameBookFile;
  final String manifestSha;
  final String frameBookSha;
  final String head;
  final String tree;
  final List<MatrixEntry> entries;
  final DocsMeasurementFrameBook book;
  final Map<String, DocsScene> scenesByKey;
  final Directory output;

  void requireInputsAndSource() {
    String git(List<String> args) {
      final result = Process.runSync('git', args, workingDirectory: root.path);
      if (result.exitCode != 0) {
        throw StateError('Source Git check failed.');
      }
      return (result.stdout as String).trim();
    }

    if (!RegExp(r'^[0-9a-f]{40}$').hasMatch(head) ||
        !RegExp(r'^[0-9a-f]{40}$').hasMatch(tree) ||
        git(['rev-parse', 'HEAD']) != head ||
        git(['rev-parse', 'HEAD^{tree}']) != tree ||
        git(['status', '--porcelain', '--untracked-files=all']).isNotEmpty ||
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
        throw StateError('Frame request belongs to another source epoch.');
      }
    }
    final sources = [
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
    for (final source in sources) {
      final file = File(p.join(root.path, source.repoPath));
      if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
              FileSystemEntityType.file ||
          docsSurfaceBytesSha256(file.readAsBytesSync()) != source.sha256) {
        throw StateError(
          'Predeclared recipe/source origin changed: ${source.repoPath}',
        );
      }
    }
  }
}

final class _Run {
  _Run(this.plan);
  final _Plan plan;
  final rows = <String, DocsMeasurementFrameRow>{};
  final failures = <String, String>{};
  final attemptedSupported = <String>[];
  String terminal = 'initialized';
  String? terminalError;
  String inputEOFStatus = 'notChecked';
  String? inputEOFError;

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
    if (inputEOFStatus != 'notChecked') {
      return;
    }
    try {
      checkInputsAtEOF();
    } on Object catch (error) {
      // The original setup/capture error remains primary and is rethrown by
      // its caller. This distinct input check failure is retained separately.
      stderr.writeln('Frame controlled-failure input EOF check failed: $error');
    }
  }

  void writeRow(DocsMeasurementFrameRow row) => _atomic(
    File(
      p.join(
        plan.output.path,
        '${row.frameCase.key}.flutter.measurement-frame.v1.json',
      ),
    ),
    row.toJson(),
  );

  void publish() {
    final complete = plan.book.completeRows(
      platform: 'flutter',
      rows: rows,
      captureFailures: failures,
    );
    _atomic(File(p.join(plan.output.path, 'frame-producer-progress.json')), {
      'schemaVersion': 1,
      'kind': 'authored-Native-frame-producer-progress',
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
      'rows': complete.map((r) => r.toJson()).toList(),
      'sourceAuthenticated': false,
      'pairEligible': false,
      'sharedFrameProved': false,
      'wholePaintExtentProved': false,
      'cropCorrespondenceProved': false,
      'scope':
          'new finite authored-frame PNG/facts; all17 component fields unproved',
    });
  }
}

void _atomic(File destination, Object? value) {
  File('${destination.path}.pending')
    ..writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(value)}\n',
      flush: true,
    )
    ..renameSync(destination.path);
}

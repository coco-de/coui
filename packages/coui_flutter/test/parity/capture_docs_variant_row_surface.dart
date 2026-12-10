import 'dart:convert';
import 'dart:io';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:flutter/widgets.dart' show Element, Size, SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../../../tool/parity/src/cli/docs_surface_output.dart';
import '../../../../tool/parity/src/model/docs_normal_capture_context.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_variant_row_body.dart';
import '../../../../tool/parity/src/model/docs_variant_row_surface_capture.dart';
import '../../../../tool/parity/src/model/docs_variant_row_viewport_frame.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/source/docs_shared_variant_row_case.dart';
import '../helpers/test_app.dart';
import 'capture_host.dart';
import 'capture_localizations.dart';
import 'docs_selected_root_raster.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_context.dart';
import 'docs_variant_row_live_read_authority.dart';
import 'docs_variant_row_surface_capture.dart';
import 'docs_variant_row_viewport_frame.dart';
import 'native_docs_authored_case_input.dart';
import 'native_live_source_root_actor.dart';
import 'parity_capture_binding.dart';
import 'parity_fonts.dart';

const _kSettlePump = Duration(milliseconds: 100);
const _kSettleDeadline = Duration(seconds: 3);
const _kNativeLocaleLimitation =
    'Normal Native locale policy is retained; no common locale is invented.';
const _kHiddenFontLimitation =
    'No prior hidden font/cache identity or OS font configuration is proved.';

const Set<String> _kEnvironmentNames = {
  'PARITY_VARIANT_SURFACE_MANIFEST',
  'PARITY_VARIANT_SURFACE_MANIFEST_SHA256',
  'PARITY_VARIANT_SURFACE_BOOK',
  'PARITY_VARIANT_SURFACE_BOOK_SHA256',
  'PARITY_VARIANT_SURFACE_SOURCE_HEAD',
  'PARITY_VARIANT_SURFACE_SOURCE_TREE',
  'PARITY_VARIANT_SURFACE_OUT',
};

/// This explicit producer has no implicit/default invocation or skipped mode.
/// Run this non-`*_test.dart` file explicitly with `flutter test <this-file>`.
Map<String, String> requireNativeVariantSurfaceEnvironment(
  Map<String, String> environment,
) {
  if (environment.keys.any(
    (name) =>
        name.startsWith('PARITY_VARIANT_SURFACE_') &&
        !_kEnvironmentNames.contains(name),
  )) {
    throw const FormatException('Unknown ordinary Native capture input.');
  }
  if (_kEnvironmentNames.any(
    (name) => environment[name] == null || environment[name]!.isEmpty,
  )) {
    throw const FormatException(
      'All seven PARITY_VARIANT_SURFACE inputs are required.',
    );
  }
  return Map<String, String>.unmodifiable({
    for (final name in _kEnvironmentNames) name: environment[name],
  });
}

void main() {
  ParityCaptureBinding();
  final env = requireNativeVariantSurfaceEnvironment(Platform.environment);
  registerNativeVariantSurfaceCapture(
    manifestPath: env['PARITY_VARIANT_SURFACE_MANIFEST']!,
    manifestSha256: env['PARITY_VARIANT_SURFACE_MANIFEST_SHA256']!,
    bodyBookPath: env['PARITY_VARIANT_SURFACE_BOOK']!,
    bodyBookSha256: env['PARITY_VARIANT_SURFACE_BOOK_SHA256']!,
    sourceHead: env['PARITY_VARIANT_SURFACE_SOURCE_HEAD']!,
    sourceTree: env['PARITY_VARIANT_SURFACE_SOURCE_TREE']!,
    outputPath: env['PARITY_VARIANT_SURFACE_OUT']!,
  );
}

/// One framework driver shared by explicit, independently closed entries.
/// A null profile preserves the original ordinary capture host and wire data.
void registerNativeVariantSurfaceCapture({
  required String manifestPath,
  required String manifestSha256,
  required String bodyBookPath,
  required String bodyBookSha256,
  required String sourceHead,
  required String sourceTree,
  required String outputPath,
  DocsNormalCaptureProfile? contextProfile,
}) => _registerNativeVariantSurfaceCapture(
  manifestPath: manifestPath,
  manifestSha256: manifestSha256,
  bodyBookPath: bodyBookPath,
  bodyBookSha256: bodyBookSha256,
  sourceHead: sourceHead,
  sourceTree: sourceTree,
  outputPath: outputPath,
  contextProfile: contextProfile,
);

/// Only this named opt-in installs a Root-owned live control lane.
void registerNativeVariantLiveSourceCapture({
  required String manifestPath,
  required String manifestSha256,
  required String bodyBookPath,
  required String bodyBookSha256,
  required String sourceHead,
  required String sourceTree,
  required String outputPath,
  required DocsNormalCaptureProfile contextProfile,
  required NativeDocsLiveSourceRootConfiguration rootConfiguration,
}) => _registerNativeVariantSurfaceCapture(
  manifestPath: manifestPath,
  manifestSha256: manifestSha256,
  bodyBookPath: bodyBookPath,
  bodyBookSha256: bodyBookSha256,
  sourceHead: sourceHead,
  sourceTree: sourceTree,
  outputPath: outputPath,
  contextProfile: contextProfile,
  rootConfiguration: rootConfiguration,
);

/// Fixed sibling entry; it reuses the same normal producer and sole factory.
void registerNativeVariantSourceOriginCapture({
  required String manifestPath,
  required String manifestSha256,
  required String bodyBookPath,
  required String bodyBookSha256,
  required String sourceHead,
  required String sourceTree,
  required String outputPath,
  required DocsNormalCaptureProfile contextProfile,
  required NativeDocsLiveSourceRootConfiguration rootConfiguration,
}) => _registerNativeVariantSurfaceCapture(
  manifestPath: manifestPath,
  manifestSha256: manifestSha256,
  bodyBookPath: bodyBookPath,
  bodyBookSha256: bodyBookSha256,
  sourceHead: sourceHead,
  sourceTree: sourceTree,
  outputPath: outputPath,
  contextProfile: contextProfile,
  rootConfiguration: rootConfiguration,
  rootLane: _NativeCaptureRootLane.sourceOrigin,
);

/// New fixed quantity, reusing the normal full original producer.
void registerNativeVariantAuthoredCaseCapture({
  required String manifestPath,
  required String manifestSha256,
  required String bodyBookPath,
  required String bodyBookSha256,
  required String sourceHead,
  required String sourceTree,
  required String outputPath,
  required DocsNormalCaptureProfile contextProfile,
  required NativeDocsLiveSourceRootConfiguration rootConfiguration,
  required String authoredCasePath,
  required String authoredCaseSha256,
  bool selectedRootRaster = false,
  String? viewportFrameSpecPath,
  String? viewportFrameSpecSha256,
}) => _registerNativeVariantSurfaceCapture(
  manifestPath: manifestPath,
  manifestSha256: manifestSha256,
  bodyBookPath: bodyBookPath,
  bodyBookSha256: bodyBookSha256,
  sourceHead: sourceHead,
  sourceTree: sourceTree,
  outputPath: outputPath,
  contextProfile: contextProfile,
  rootConfiguration: rootConfiguration,
  rootLane: _NativeCaptureRootLane.authoredCase,
  authoredCasePath: authoredCasePath,
  authoredCaseSha256: authoredCaseSha256,
  selectedRootRaster: selectedRootRaster,
  viewportFrameSpecPath: viewportFrameSpecPath,
  viewportFrameSpecSha256: viewportFrameSpecSha256,
);

enum _NativeCaptureRootLane { live, sourceOrigin, authoredCase }

void _registerNativeVariantSurfaceCapture({
  required String manifestPath,
  required String manifestSha256,
  required String bodyBookPath,
  required String bodyBookSha256,
  required String sourceHead,
  required String sourceTree,
  required String outputPath,
  DocsNormalCaptureProfile? contextProfile,
  NativeDocsLiveSourceRootConfiguration? rootConfiguration,
  _NativeCaptureRootLane rootLane = _NativeCaptureRootLane.live,
  String? authoredCasePath,
  String? authoredCaseSha256,
  bool selectedRootRaster = false,
  String? viewportFrameSpecPath,
  String? viewportFrameSpecSha256,
}) {
  if (selectedRootRaster && rootLane != _NativeCaptureRootLane.authoredCase) {
    throw const FormatException(
      'Selected-root raster requires authored-case lane.',
    );
  }
  if ((viewportFrameSpecPath == null) != (viewportFrameSpecSha256 == null) ||
      (viewportFrameSpecPath != null &&
          (selectedRootRaster ||
              rootLane != _NativeCaptureRootLane.authoredCase))) {
    throw const FormatException(
      'Whole-viewport frame requires its own authored-case mode.',
    );
  }
  final plan = _Plan.open(
    {
      'PARITY_VARIANT_SURFACE_MANIFEST': manifestPath,
      'PARITY_VARIANT_SURFACE_MANIFEST_SHA256': manifestSha256,
      'PARITY_VARIANT_SURFACE_BOOK': bodyBookPath,
      'PARITY_VARIANT_SURFACE_BOOK_SHA256': bodyBookSha256,
      'PARITY_VARIANT_SURFACE_SOURCE_HEAD': sourceHead,
      'PARITY_VARIANT_SURFACE_SOURCE_TREE': sourceTree,
      'PARITY_VARIANT_SURFACE_OUT': outputPath,
    },
    contextProfile: contextProfile,
    rootConfiguration: rootConfiguration,
    authoredCasePath: authoredCasePath,
    authoredCaseSha256: authoredCaseSha256,
    viewportFrameSpecPath: viewportFrameSpecPath,
    viewportFrameSpecSha256: viewportFrameSpecSha256,
  );
  testWidgets(
    rootConfiguration != null
        ? 'whole original Root-controlled live-source selected-surface roster'
        : contextProfile == null
        ? 'whole original ordinary selected-surface roster'
        : 'whole original declared normal-context selected-surface roster',
    (tester) async {
      final run = _Run(plan);
      final incomingSize = tester.view.physicalSize;
      final incomingDpr = tester.view.devicePixelRatio;
      final resolver = coui.IconResolver.instance;
      final incomingIconDirectory = resolver.cacheDir;
      Object? primary;
      StackTrace? primaryStack;
      try {
        run.publish(); // Full original roster before setup or a normal factory.
        if (rootConfiguration != null) {
          final registry = DocsSharedVariantRowCaseRegistry(
            book: plan.book,
            scenesByVariant: {
              for (final bodyCase in plan.book.cases)
                bodyCase.originalRequest.descriptor['variant']! as String:
                    plan.scenes[bodyCase.key]!,
            },
          );
          run.live = await tester.runAsync(
            () => switch (rootLane) {
              _NativeCaptureRootLane.live =>
                NativeDocsLiveSourceCapturePort.connect(
                  configuration: rootConfiguration,
                  registry: registry,
                  originalEntries: plan.entries,
                ),
              _NativeCaptureRootLane.sourceOrigin =>
                NativeDocsLiveSourceCapturePort.connectSourceOrigin(
                  configuration: rootConfiguration,
                  registry: registry,
                  originalEntries: plan.entries,
                ),
              _NativeCaptureRootLane.authoredCase =>
                NativeDocsLiveSourceCapturePort.connectAuthoredCase(
                  configuration: rootConfiguration,
                  registry: registry,
                  originalEntries: plan.entries,
                  authoredCaseInput: plan.authoredCaseInput!,
                  selectedRootRaster: selectedRootRaster,
                  viewportFrameInput: plan.viewportFrameInput,
                ),
            },
          );
          if (run.live == null) {
            final Object? error = tester.takeException();
            if (error != null) {
              Error.throwWithStackTrace(error, StackTrace.current);
            }
            throw StateError('Native Root channel did not open.');
          }
          run.publish();
        }
        if (contextProfile != null) {
          tester.view
            ..physicalSize = Size(
              contextProfile.logicalWidth * contextProfile.devicePixelRatio,
              contextProfile.logicalHeight * contextProfile.devicePixelRatio,
            )
            ..devicePixelRatio = contextProfile.devicePixelRatio;
        }
        await tester.runAsync(() async {
          await loadParityFonts();
          final icons = Directory(p.join(plan.output.path, 'normal-icon-input'))
            ..createSync();
          File(
            p.join(
              plan.root.path,
              'tool/parity/vendor/iconify/lucide-1.2.121.json',
            ),
          ).copySync(p.join(icons.path, 'lucide.json'));
          resolver.cacheDir = icons.path;
          await resolver.loadFromDisk();
        });
        final setupError = tester.takeException();
        if (setupError != null) {
          throw StateError('Normal font/icon setup failed: $setupError');
        }
        run.terminal = 'running';
        for (var index = 0; index < plan.entries.length; index++) {
          final entry = plan.entries[index];
          final bodyCase = plan.book.caseFor(entry);
          if (!bodyCase.supportsBody) continue;
          plan.requireInputsAndSource();
          final mayContinue = await _capture(
            tester,
            run,
            entry,
            index,
            selectedRootRaster: selectedRootRaster,
          );
          run.publish();
          if (!mayContinue) {
            throw StateError(
              'IO/input/cleanup failure stops the ordinary roster: ${entry.key}',
            );
          }
        }
        run.terminal = run.failures.isEmpty
            ? 'completed'
            : 'completedWithSourceErrors';
      } on Object catch (error, stack) {
        primary = error;
        primaryStack = stack;
        run
          ..terminal = 'failed'
          ..terminalError = '$error';
      } finally {
        try {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle(
            _kSettlePump,
            EnginePhase.sendSemanticsUpdate,
            _kSettleDeadline,
          );
          final error = tester.takeException();
          if (error != null) {
            throw StateError('Final normal unmount failed: $error');
          }
          resolver
            ..clearMemoryCache()
            ..cacheDir = incomingIconDirectory;
          if (contextProfile != null) {
            tester.view
              ..physicalSize = incomingSize
              ..devicePixelRatio = incomingDpr;
            await tester.pumpAndSettle(
              _kSettlePump,
              EnginePhase.sendSemanticsUpdate,
              _kSettleDeadline,
            );
            final restoreError = tester.takeException();
            if (restoreError != null) {
              throw StateError('Native view restoration failed: $restoreError');
            }
          }
          if (tester.view.physicalSize != incomingSize ||
              tester.view.devicePixelRatio != incomingDpr ||
              resolver.cacheDir != incomingIconDirectory) {
            throw StateError('Incoming observable Native state changed.');
          }
          run.cleanup = {
            'normalEmptyRootPumped': true,
            if (contextProfile == null) 'viewMetricsUnchanged': true,
            if (contextProfile != null) 'viewMetricsRestored': true,
            if (contextProfile != null)
              'hiddenViewOverrideIdentityProved': false,
            'iconCacheDirectoryRestored': true,
            'ownedProcessIconMemoryCleared': true,
            'fontRegistryRestorationClaimed': false,
          };
        } on Object catch (error, stack) {
          run.cleanupError = '$error';
          primary ??= error;
          primaryStack ??= stack;
          run.terminal = 'failed';
        } finally {
          // The public directory is restored even if the normal unmount fails.
          resolver.cacheDir = incomingIconDirectory;
          if (contextProfile != null &&
              (tester.view.physicalSize != incomingSize ||
                  tester.view.devicePixelRatio != incomingDpr)) {
            tester.view
              ..physicalSize = incomingSize
              ..devicePixelRatio = incomingDpr;
          }
        }
        try {
          plan.requireInputsAndSource();
          run.inputEOF = 'unchanged';
        } on Object catch (error, stack) {
          run
            ..inputEOF = 'failed'
            ..inputEOFError = '$error';
          primary ??= error;
          primaryStack ??= stack;
          run.terminal = 'failed';
        }
        try {
          run.publish();
        } on Object catch (error, stack) {
          stderr.writeln('Native final ledger publication failed: $error');
          primary ??= error;
          primaryStack ??= stack;
        }
        final live = run.live;
        if (live != null) {
          try {
            await live.finishAfterCleanup(
              tester,
              producerEOF: {
                'terminal': run.terminal,
                'terminalError': run.terminalError,
                'inputEOFStatus': run.inputEOF,
                'inputEOFError': run.inputEOFError,
                'cleanup': run.cleanup,
                'cleanupError': run.cleanupError,
                'frameworkDriverCount': 1,
                'PNGAttempted': false,
                'sourceAuthenticated': false,
                'pairEligible': false,
              },
            );
          } on Object catch (error, stack) {
            run
              ..rootControlError = '$error'
              ..terminal = 'failed';
            primary ??= error;
            primaryStack ??= stack;
          } finally {
            try {
              await live.dispose(tester, cause: primary);
            } on Object catch (error, stack) {
              run
                ..rootControlError ??= '$error'
                ..terminal = 'failed';
              primary ??= error;
              primaryStack ??= stack;
            }
          }
          try {
            run.publish();
          } on Object catch (error, stack) {
            stderr.writeln(
              'Native Root final history publication failed: $error',
            );
            primary ??= error;
            primaryStack ??= stack;
          }
        }
      }
      if (primary != null) {
        Error.throwWithStackTrace(primary, primaryStack!);
      }
      if (run.failures.isNotEmpty) {
        fail('Ordinary source errors were retained: ${run.failures}');
      }
    },
    timeout: rootConfiguration == null
        ? const Timeout(Duration(minutes: 8))
        : Timeout(
            rootConfiguration.remaining() + rootConfiguration.cleanupDuration,
          ),
  );
}

Future<bool> _capture(
  WidgetTester tester,
  _Run run,
  MatrixEntry entry,
  int index, {
  bool selectedRootRaster = false,
}) async {
  final plan = run.plan;
  NativeDocsVariantRowBody? input;
  NativeDocsVariantRowSurfaceCaptureRead? read;
  NativeDocsVariantRowLiveReadDelegate? liveDelegate;
  Element? stageElement;
  Element? returnElement;
  Object? failure;
  String? cleanupError;
  String? inputError;
  var publicationFailed = false;
  var cleanupComplete = false;
  var controlComplete = run.live == null;
  String? rootControlError;
  final stem = index.toString().padLeft(6, '0');
  run.attempted.add(entry.key);
  try {
    final bodyCase = plan.book.caseFor(entry);
    final live = run.live;
    if (live != null) {
      liveDelegate = await live.startCase(
        tester,
        originalKey: entry.key,
        slot: index,
      );
      plan.requireInputsAndSource();
    }
    input =
        liveDelegate?.createOriginalInput() ??
        NativeDocsVariantRowBody.create(
          bodyCase: bodyCase,
          scene: plan.scenes[entry.key]!,
        );
    final theme = coui.ThemeData.fromCore(
      entry.theme.name == 'dark'
          ? coui.CoreThemePresets.dark
          : coui.CoreThemePresets.light,
    );
    final profile = plan.contextProfile;
    final rasterBoundary = selectedRootRaster
        ? NativeDocsSelectedRootRasterBoundary(child: input.stage)
        : null;
    final content = captureHost(child: rasterBoundary ?? input.stage);
    final host = profile == null
        ? null
        : NativeDocsNormalCaptureHost(profile: profile, child: content);
    final originalApp = captureLocalizations(
      child: buildTestApp(
        host ?? content,
        theme: theme,
        surfaceStyle: entry.surfaceStyle,
      ),
    );
    final frameBoundary = plan.viewportFrameSpec == null
        ? null
        : NativeDocsVariantRowViewportBoundary(child: originalApp);
    await tester.pumpWidget(frameBoundary ?? originalApp);
    final pumps = await tester.pumpAndSettle(
      _kSettlePump,
      EnginePhase.sendSemanticsUpdate,
      _kSettleDeadline,
    );
    final engineError = tester.takeException();
    if (engineError != null) {
      throw StateError('Normal mount failed: $engineError');
    }
    stageElement = tester.element(find.byWidget(input.stage));
    final witness = input.bind(stageElement: stageElement);
    returnElement = witness.returnElement;
    final normalContext = host == null
        ? null
        : NativeDocsNormalCaptureContext.bind(
            host: host,
            hostElement: tester.element(find.byWidget(host)),
            body: witness,
          );
    normalContext?.requireCurrent();
    if (liveDelegate == null) {
      read = NativeDocsVariantRowSurfaceCaptureRead.read(
        body: witness,
        actualPhase: 'actual-normal-Native-VariantRow-selected-read',
      );
      // Complete raw source publication is synchronous and precedes context.
      run.rawSources[entry.key] = run.writeNew(
        p.join('raw-source', '$stem.json'),
        read.sourceRecord.toJson(),
      );
      run.records[entry.key] = (
        sourceRecord: read.sourceRecord,
        audit: docsVariantRowSurfaceContextAudit(
          bodyCase: bodyCase,
          sourceRecord: read.sourceRecord,
          bodyRow: null,
          platform: 'flutter',
          reason: 'Actual source sealed; body context not attempted yet.',
        ),
      );
    } else {
      liveDelegate.registerMountedBody(witness);
      if (frameBoundary != null) {
        liveDelegate.registerViewportFrame(
          NativeDocsVariantRowViewportFrame.bind(
            input: plan.viewportFrameInput!,
            surface: liveDelegate.currentSurface,
            boundary: frameBoundary,
            boundaryElement: tester.element(find.byWidget(frameBoundary)),
          ),
        );
      }
      if (rasterBoundary != null) {
        liveDelegate.registerSelectedRootRaster(
          boundary: rasterBoundary,
          boundaryElement: tester.element(find.byWidget(rasterBoundary)),
        );
      }
      final source = liveDelegate.readActualSource(
        actualPhase: 'actual-normal-Native-VariantRow-selected-read',
      );
      // Retain completed source before fallible raw IO or context adoption.
      run.records[entry.key] = (
        sourceRecord: source,
        audit: docsVariantRowSurfaceContextAudit(
          bodyCase: bodyCase,
          sourceRecord: source,
          bodyRow: null,
          platform: 'flutter',
          reason: 'Actual source sealed; body context not attempted yet.',
        ),
      );
      live!.preparePending(
        publishRawSource: (literal) {
          run.rawSources[entry.key] = run.writeLiteralNew(
            p.join('raw-source', '$stem.json'),
            literal,
          );
        },
      );
      read = liveDelegate.completedReadForContext();
    }
    final checkpoint = <String, Object?>{
      'phase': 'normal-Native-body-after-pumpAndSettle',
      'pumpAndSettleReturnedPumps': pumps,
      'schedulerPhase': tester.binding.schedulerPhase.name,
      'hasScheduledFrame': tester.binding.hasScheduledFrame,
      'transientCallbackCount': tester.binding.transientCallbackCount,
      'sceneFactoryCalls': input.sceneFactoryCalls,
      'rasterAcquisitionPerformed': false,
    };
    final packet = liveDelegate == null
        ? read.readContext(normalContext: normalContext, checkpoint: checkpoint)
        : liveDelegate.readContext(
            normalContext: normalContext!,
            checkpoint: checkpoint,
          );
    run.records[entry.key] = packet;
    run.packets[entry.key] = run.writeNew(p.join('packets', '$stem.json'), {
      'sourceRecord': packet.sourceRecord.toJson(),
      'audit': packet.audit.toJson(),
    });
    read.requireFor(witness);
    if (live != null) {
      await live.awaitRootDecisionAndRelease(tester);
      controlComplete = true;
    }
  } on Object catch (error) {
    failure = error;
    publicationFailed = error is _PublicationFailure;
    run.failures[entry.key] = '$error';
    if (error is NativeDocsVariantRowSurfaceContextFailure) {
      run.records[entry.key] = error.packet;
    } else if (read != null && read.retainedPacket != null) {
      run.records[entry.key] = read.retainedPacket!;
    } else if (read != null) {
      run.records[entry.key] = (
        sourceRecord: read.sourceRecord,
        audit: docsVariantRowSurfaceContextAudit(
          bodyCase: plan.book.caseFor(entry),
          sourceRecord: read.sourceRecord,
          bodyRow: null,
          platform: 'flutter',
          reason: 'Source completed; later operation failed: $error',
        ),
      );
    } else if (liveDelegate?.retainedSourceRecord != null) {
      final source = liveDelegate!.retainedSourceRecord!;
      run.records[entry.key] = (
        sourceRecord: source,
        audit: docsVariantRowSurfaceContextAudit(
          bodyCase: plan.book.caseFor(entry),
          sourceRecord: source,
          bodyRow: null,
          platform: 'flutter',
          reason:
              'Source completed; later live control operation failed: $error',
        ),
      );
    }
    if (run.live != null) {
      try {
        await run.live!.reportFailure(tester, error);
        controlComplete = true;
      } on Object catch (controlError) {
        rootControlError = '$controlError';
      }
    }
  } finally {
    try {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle(
        _kSettlePump,
        EnginePhase.sendSemanticsUpdate,
        _kSettleDeadline,
      );
      final error = tester.takeException();
      if (error != null) throw StateError('Normal row unmount failed: $error');
      if (stageElement?.mounted == true || returnElement?.mounted == true) {
        throw StateError('Original normal owners remain mounted.');
      }
      cleanupComplete = true;
    } on Object catch (error) {
      cleanupError = '$error';
      run.failures.putIfAbsent(entry.key, () => '$error');
    }
    if (run.live != null && liveDelegate != null && cleanupComplete) {
      try {
        await run.live!.confirmNormalUnmount(tester);
      } on Object catch (error) {
        rootControlError ??= '$error';
        controlComplete = false;
        run.failures.putIfAbsent(entry.key, () => '$error');
      }
    }
    try {
      plan.requireInputsAndSource();
    } on Object catch (error) {
      inputError = '$error';
      run.failures.putIfAbsent(entry.key, () => '$error');
    }
    run.execution[entry.key] = {
      'attempted': true,
      'sceneFactoryCalls': input?.sceneFactoryCalls,
      'sourceReadCompleted': read != null,
      'sourceError': failure == null ? null : '$failure',
      'publicationFailed': publicationFailed,
      'normalUnmountComplete': cleanupComplete,
      'originalStageObserved': stageElement != null,
      'originalReturnObserved': returnElement != null,
      'observedOriginalOwnersUnmounted':
          cleanupComplete && stageElement != null && returnElement != null,
      'cleanupError': cleanupError,
      'inputEOFError': inputError,
      if (run.live != null) 'rootControlError': rootControlError,
      'noRasterOrPNG': plan.viewportFrameSpec == null,
    };
  }
  return !publicationFailed &&
      cleanupComplete &&
      inputError == null &&
      controlComplete;
}

final class _Plan {
  _Plan(
    this.root,
    this.manifest,
    this.bodyFile,
    this.manifestSha,
    this.bodySha,
    this.head,
    this.tree,
    this.entries,
    this.book,
    this.scenes,
    this.output,
    this.inputRefs,
    this.contextProfile,
    this.rootConfiguration, {
    this.authoredCaseInput,
    this.viewportFrameInput,
  });

  factory _Plan.open(
    Map<String, String> env, {
    DocsNormalCaptureProfile? contextProfile,
    NativeDocsLiveSourceRootConfiguration? rootConfiguration,
    String? authoredCasePath,
    String? authoredCaseSha256,
    String? viewportFrameSpecPath,
    String? viewportFrameSpecSha256,
  }) {
    File input(String key) {
      final path = env[key]!;
      if (!p.isAbsolute(path) ||
          FileSystemEntity.typeSync(path, followLinks: false) !=
              FileSystemEntityType.file) {
        throw FormatException('Absolute original regular file required: $key');
      }
      return File(path);
    }

    final root = findRepoRoot();
    final manifest = input('PARITY_VARIANT_SURFACE_MANIFEST');
    final bodyFile = input('PARITY_VARIANT_SURFACE_BOOK');
    final manifestSha = env['PARITY_VARIANT_SURFACE_MANIFEST_SHA256']!;
    final bodySha = env['PARITY_VARIANT_SURFACE_BOOK_SHA256']!;
    if (rootConfiguration != null) {
      if (contextProfile == null) {
        throw const FormatException(
          'Live Native capture requires normal context.',
        );
      }
      rootConfiguration.requireFor(
        head: env['PARITY_VARIANT_SURFACE_SOURCE_HEAD']!,
        tree: env['PARITY_VARIANT_SURFACE_SOURCE_TREE']!,
        manifest: manifestSha,
        book: bodySha,
        contextProfile: contextProfile,
      );
      final controls = [
        rootConfiguration.file.resolveSymbolicLinksSync(),
        p.join(
          Directory(
            p.dirname(rootConfiguration.socketPath),
          ).resolveSymbolicLinksSync(),
          p.basename(rootConfiguration.socketPath),
        ),
      ];
      for (final path in controls) {
        for (final protected in [root, manifest.parent, bodyFile.parent]) {
          final directory = protected.resolveSymbolicLinksSync();
          if (p.equals(directory, path) || p.isWithin(directory, path)) {
            throw const FormatException('Root control paths must be external.');
          }
        }
      }
    }
    if (docsSurfaceBytesSha256(manifest.readAsBytesSync()) != manifestSha ||
        docsSurfaceBytesSha256(bodyFile.readAsBytesSync()) != bodySha) {
      throw const FormatException('Original input byte SHA changed.');
    }
    final raw = jsonDecode(manifest.readAsStringSync());
    if (raw is! Map ||
        raw.length != 1 ||
        !raw.containsKey('entries') ||
        raw['entries'] is! List) {
      throw const FormatException('Whole original manifest required.');
    }
    final entries = <MatrixEntry>[];
    for (final value in raw['entries']! as List) {
      final original = (value as Map).cast<String, Object?>();
      final entry = MatrixEntry.fromJson(original);
      if (docsSurfaceJsonSha256(entry.toJson()) !=
          docsSurfaceJsonSha256(original)) {
        throw const FormatException('Original descriptor cannot be reduced.');
      }
      entries.add(entry);
    }
    final book = DocsVariantRowBodyBook.fromJson(
      jsonDecode(bodyFile.readAsStringSync()),
    )..requireOriginal(entries: entries, actualManifestSha256: manifestSha);
    if (contextProfile != null) {
      for (final bodyCase in book.cases) {
        if (!identical(
          DocsNormalCaptureProfile.fromRequest(bodyCase.originalRequest),
          contextProfile,
        )) {
          throw const FormatException('Original context profile changed.');
        }
      }
    }
    if ((authoredCasePath == null) != (authoredCaseSha256 == null)) {
      throw const FormatException('Complete authored-case input required.');
    }
    final authoredCaseInput = authoredCasePath == null
        ? null
        : NativeDocsAuthoredCaseInput.read(
            path: authoredCasePath,
            sha256: authoredCaseSha256!,
            original: book,
          );
    File? viewportFrameFile;
    NativeDocsVariantRowViewportFrameInput? viewportFrameInput;
    if (viewportFrameSpecPath != null) {
      viewportFrameInput = NativeDocsVariantRowViewportFrameInput.read(
        path: viewportFrameSpecPath,
        sha256: viewportFrameSpecSha256!,
      );
      viewportFrameFile = viewportFrameInput.file;
      for (final bodyCase in book.cases) {
        viewportFrameInput.spec.requireRequest(bodyCase.originalRequest);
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
    final outputName = env['PARITY_VARIANT_SURFACE_OUT']!;
    if (!p.isAbsolute(outputName)) {
      throw const FormatException('Output must be absolute.');
    }
    final pending = _Plan(
      root,
      manifest,
      bodyFile,
      manifestSha,
      bodySha,
      env['PARITY_VARIANT_SURFACE_SOURCE_HEAD']!,
      env['PARITY_VARIANT_SURFACE_SOURCE_TREE']!,
      entries,
      book,
      scenes,
      Directory(outputName),
      [
        _inputRef(manifest),
        _inputRef(bodyFile),
        if (rootConfiguration != null) _inputRef(rootConfiguration.file),
        if (authoredCaseInput != null) _inputRef(authoredCaseInput.file),
        if (viewportFrameInput != null) viewportFrameInput.ref,
      ],
      contextProfile,
      rootConfiguration,
      authoredCaseInput: authoredCaseInput,
      viewportFrameInput: viewportFrameInput,
    )..requireInputsAndSource();
    final output = prepareDocsSurfaceOutputDirectory(
      output: pending.output,
      canonicalOutput: Directory(p.join(root.path, 'test/parity/captured')),
      sourceRoot: root,
      requestBook: bodyFile,
      additionalDisjointDirectories: [
        manifest.parent,
        bodyFile.parent,
        if (authoredCaseInput != null) authoredCaseInput.file.parent,
        if (viewportFrameFile != null) viewportFrameFile.parent,
        if (rootConfiguration != null) rootConfiguration.file.parent,
        if (rootConfiguration != null)
          Directory(p.dirname(rootConfiguration.socketPath)),
      ],
    );
    return _Plan(
      root,
      manifest,
      bodyFile,
      manifestSha,
      bodySha,
      pending.head,
      pending.tree,
      entries,
      book,
      scenes,
      output,
      pending.inputRefs,
      contextProfile,
      rootConfiguration,
      authoredCaseInput: authoredCaseInput,
      viewportFrameInput: viewportFrameInput,
    );
  }

  final Directory root;
  final File manifest;
  final File bodyFile;
  final String manifestSha;
  final String bodySha;
  final String head;
  final String tree;
  final List<MatrixEntry> entries;
  final DocsVariantRowBodyBook book;
  final Map<String, DocsScene> scenes;
  final Directory output;
  final List<Map<String, Object?>> inputRefs;
  final DocsNormalCaptureProfile? contextProfile;
  final NativeDocsLiveSourceRootConfiguration? rootConfiguration;
  final NativeDocsAuthoredCaseInput? authoredCaseInput;
  final NativeDocsVariantRowViewportFrameInput? viewportFrameInput;
  DocsVariantRowViewportFrameSpec? get viewportFrameSpec =>
      viewportFrameInput?.spec;

  void requireInputsAndSource() {
    rootConfiguration?.requireCurrent();
    authoredCaseInput?.requireCurrent();
    viewportFrameInput?.requireCurrent();
    String git(List<String> args) {
      final result = Process.runSync('git', args, workingDirectory: root.path);
      if (result.exitCode != 0) throw StateError('Source Git check failed.');
      return (result.stdout as String).trim();
    }

    if (!RegExp(r'^[0-9a-f]{40}$').hasMatch(head) ||
        !RegExp(r'^[0-9a-f]{40}$').hasMatch(tree) ||
        git(['rev-parse', 'HEAD']) != head ||
        git(['rev-parse', 'HEAD^{tree}']) != tree ||
        git(['status', '--porcelain', '--untracked-files=all']).isNotEmpty ||
        docsSurfaceBytesSha256(manifest.readAsBytesSync()) != manifestSha ||
        docsSurfaceBytesSha256(bodyFile.readAsBytesSync()) != bodySha) {
      throw StateError('Fresh current clean source or literal inputs changed.');
    }
    for (final expected in inputRefs) {
      final actual = _inputRef(File(expected['path']! as String));
      if (jsonEncode(actual) != jsonEncode(expected)) {
        throw StateError('Literal input bytes/mode/type changed.');
      }
    }
    for (final bodyCase in book.cases) {
      final identity = bodyCase.originalRequest.identity.toJson();
      if (identity['sourceHead'] != head || identity['sourceTree'] != tree) {
        throw StateError('Original ordinary request belongs to another epoch.');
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
      before.modified != after.modified ||
      FileSystemEntity.typeSync(file.path, followLinks: false) !=
          FileSystemEntityType.file) {
    throw StateError('Original input changed during its read.');
  }
  return {
    'path': file.path,
    'sha256': docsSurfaceBytesSha256(bytes),
    'bytes': bytes.length,
    'mode': '0o${(before.mode & 0xfff).toRadixString(8)}',
  };
}

final class _PublicationFailure implements Exception {
  const _PublicationFailure(this.cause);
  final Object cause;
  @override
  String toString() => 'Native ordinary publication failed: $cause';
}

final class _Run {
  _Run(this.plan);
  final _Plan plan;
  final records = <String, DocsVariantRowSurfacePacket>{};
  final failures = <String, String>{};
  final execution = <String, Map<String, Object?>>{};
  final rawSources = <String, Map<String, Object?>>{};
  final packets = <String, Map<String, Object?>>{};
  final attempted = <String>[];
  int revision = 0;
  String terminal = 'initialized';
  String? terminalError;
  String inputEOF = 'notChecked';
  String? inputEOFError;
  Map<String, Object?>? cleanup;
  String? cleanupError;
  String? rootControlError;
  NativeDocsLiveSourceCapturePort? live;

  Map<String, Object?> writeLiteralNew(String name, String literal) {
    final file = File(p.join(plan.output.path, name));
    try {
      file.parent.createSync(recursive: true);
      file.createSync(exclusive: true);
      final bytes = utf8.encode(literal);
      file.writeAsBytesSync(bytes, flush: true);
      final actual = file.readAsBytesSync();
      if (docsSurfaceBytesSha256(actual) != docsSurfaceBytesSha256(bytes)) {
        throw StateError('New live-source literal publication bytes changed.');
      }
      return {
        'path': file.path,
        'sha256': docsSurfaceBytesSha256(actual),
        'bytes': actual.length,
        'mode': '0o${(file.statSync().mode & 0xfff).toRadixString(8)}',
      };
    } on Object catch (error) {
      throw _PublicationFailure(error);
    }
  }

  Map<String, Object?> writeNew(String name, Object value) {
    final file = File(p.join(plan.output.path, name));
    try {
      file.parent.createSync(recursive: true);
      file.createSync(exclusive: true);
      final bytes = utf8.encode('${jsonEncode(value)}\n');
      file.writeAsBytesSync(bytes, flush: true);
      final actual = file.readAsBytesSync();
      if (docsSurfaceBytesSha256(actual) != docsSurfaceBytesSha256(bytes)) {
        throw StateError('New ordinary publication bytes changed.');
      }
      return {
        'path': file.path,
        'sha256': docsSurfaceBytesSha256(actual),
        'bytes': actual.length,
        'mode': '0o${(file.statSync().mode & 0xfff).toRadixString(8)}',
      };
    } on Object catch (error) {
      throw _PublicationFailure(error);
    }
  }

  void publish() {
    final complete = completeDocsVariantRowSurfacePackets(
      book: plan.book,
      platform: 'flutter',
      records: records,
      failures: failures,
    );
    final name = 'ledger-${revision.toString().padLeft(6, '0')}.json';
    revision++;
    writeNew(name, {
      'schemaVersion': 1,
      'kind': plan.rootConfiguration != null
          ? 'ordinary-Native-VariantRow-live-source-record-producer'
          : plan.contextProfile == null
          ? 'ordinary-Native-VariantRow-selected-record-producer'
          : 'ordinary-Native-VariantRow-context-record-producer',
      if (plan.contextProfile != null)
        'contextProfile': plan.contextProfile!.toJson(),
      'sourceHead': plan.head,
      'sourceTree': plan.tree,
      'manifestSha256': plan.manifestSha,
      'bodyBookSha256': plan.bodySha,
      'literalInputRefs': plan.inputRefs,
      'terminal': terminal,
      'terminalError': terminalError,
      'inputEOFStatus': inputEOF,
      'inputEOFError': inputEOFError,
      'originalEntries': plan.entries.map((entry) => entry.toJson()).toList(),
      'originalBodyBook': plan.book.toJson(),
      'packets': [
        for (final packet in complete)
          {
            'sourceRecord': packet.sourceRecord.toJson(),
            'audit': packet.audit.toJson(),
          },
      ],
      'attemptedKeys': attempted,
      'rawSourcePublications': rawSources,
      'packetPublications': packets,
      'execution': execution,
      'failures': failures,
      'cleanup': cleanup,
      'cleanupError': cleanupError,
      if (plan.rootConfiguration != null) 'rootControlHistory': live?.history(),
      if (plan.rootConfiguration != null) 'rootControlError': rootControlError,
      'frameworkDriverCount': 1,
      'rowCountIsFrameworkTestCount': false,
      'PNGAttempted': false,
      'sourceAuthenticated': false,
      'pairEligible': false,
      'sharedFrameProved': false,
      'cropCorrespondenceProved': false,
      'wholePaintExtentProved': false,
      'limitations': [
        if (plan.contextProfile == null)
          _kNativeLocaleLimitation
        else
          'Declared normal locale consumed locally; pairing remains unproved.',
        'Font registration and owned icon memory belong to this fresh process.',
        _kHiddenFontLimitation,
        'Actual local field partitions are retained, never filled to a count.',
      ],
    });
  }
}

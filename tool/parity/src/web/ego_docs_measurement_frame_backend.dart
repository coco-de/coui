import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart' show findRepoRoot;
import 'package:path/path.dart' as p;

import '../model/capture_motion.dart';
import '../model/capture_surface.dart';
import '../model/docs_measurement_frame.dart';
import '../model/docs_surface_capture_request.dart';
import '../model/matrix_entry.dart';
import '../model/network_image_fixture.dart';
import 'docs_measurement_frame_book_bootdata.dart';
import 'ego_capture_backend.dart';
import 'ego_docs_measurement_frame_result.dart';
import 'runtime_capture.dart';
import 'web_capture_backend.dart';

/// Failure preserves any already parsed worker result; callers also recover the
/// standalone read packet. A pending worker is not an exited/cleaned-up worker.
final class WebDocsMeasurementFrameCaptureFailure implements Exception {
  const WebDocsMeasurementFrameCaptureFailure({
    required this.cause,
    required this.result,
    required this.workerMayStillBeRunning,
    required this.resultReadError,
  });

  final Object cause;
  final WebDocsMeasurementFrameCaptureResult? result;
  final bool workerMayStillBeRunning;
  final String? resultReadError;

  @override
  String toString() =>
      'Authored Web frame capture failed: $cause; '
      'workerMayStillBeRunning=$workerMayStillBeRunning; '
      'resultReadError=$resultReadError';
}

/// New finite authored-frame quantity. No legacy probe, SSR docs return,
/// selected-component owner inference, canonical output or WebCaptureResult.
Future<WebDocsMeasurementFrameCaptureResult> captureEgoMeasurementFrame({
  required MatrixEntry entry,
  required DocsMeasurementFrameBook book,
  required Uint8List originalFrameBookBytes,
  required DocsScene scene,
  required int space,
  required String page,
  required Directory workDir,
  required ThemeConfig themeConfig,
  required String vendoredTailwindScript,
  required String fontFaceCss,
  required String iconifyHeadHtml,
  required void Function(DocsMeasurementFrameRow row) retainReadBeforePng,
  int timeoutMs = 30000,
}) async {
  final frameCase = book.caseFor(entry)..requireScene(scene);
  if (!frameCase.supportsFrame ||
      space <= 0 ||
      page.isEmpty ||
      timeoutMs <= 0) {
    throw const FormatException(
      'Actual supported frame and owned page required.',
    );
  }
  if (FileSystemEntity.typeSync(workDir.path, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw StateError('Authored-frame work path must be fresh: ${workDir.path}');
  }
  final decoded = DocsMeasurementFrameBook.fromJson(
    jsonDecode(utf8.decode(originalFrameBookBytes)),
  );
  if (docsSurfaceJsonSha256(decoded.toJson()) !=
      docsSurfaceJsonSha256(book.toJson())) {
    throw const FormatException('Actual complete frame-book bytes changed.');
  }
  final boot = createDocsMeasurementFrameBookBootdata(originalFrameBookBytes);
  workDir.createSync(recursive: true);
  // Direct normal head builder: never prepareWebCaptureHarness/SSR replay.
  final script = await loadRuntimeCaptureScript();
  final html = writeHarnessFile(
    entry: entry,
    bodyHtml: '<script>$script</script>',
    themeConfig: themeConfig,
    vendoredTailwindScript: vendoredTailwindScript,
    fontFaceCss: fontFaceCss,
    iconifyHeadHtml: iconifyHeadHtml,
    harnessDir: workDir,
  );
  final normalHtml = html.readAsStringSync();
  if (normalHtml.split('</head>').length != 2) {
    throw StateError('Exactly one normal harness head required.');
  }
  html.writeAsStringSync(
    normalHtml.replaceFirst('</head>', '${boot.html}</head>'),
  );
  final runtimePayload = <String, Object?>{
    'key': entry.key,
    'component': entry.component,
    'variant': entry.variant,
    'width': kCaptureAvailableWidthPx,
    'scene': scene.toJson(),
    'docsMeasurementFrame': {
      'schemaVersion': 1,
      'bookRef': boot.bookRef,
      'descriptor': entry.toJson(),
    },
  };
  final url = html.absolute.uri.replace(fragment: jsonEncode(runtimePayload));
  final read = File(p.join(workDir.path, 'frame-read.json'));
  final geometry = File(p.join(workDir.path, 'frame-geometry.json'));
  final clips = File(p.join(workDir.path, 'frame-clips.json'));
  final rawPng = File(p.join(workDir.path, 'frame.png'));
  final resultFile = File(p.join(workDir.path, 'frame-worker-result.json'));
  final cancel = File(p.join(workDir.path, 'cancel.json'));
  final cleanup = File(p.join(workDir.path, 'cleanup.json'));
  final softDeadline = DateTime.now().add(
    Duration(milliseconds: timeoutMs * 3),
  );
  final instructions = File(p.join(workDir.path, 'frame-instructions.json'))
    ..writeAsStringSync(
      jsonEncode({
        'space': space,
        'page': page,
        'url': '$url',
        'width': kCaptureAvailableWidthPx,
        'timeoutMs': timeoutMs,
        'softDeadlineEpochMs': softDeadline.millisecondsSinceEpoch,
        'cleanupCallTimeoutMs': 2000,
        'cancelPath': cancel.absolute.path,
        'imagePatterns': kCaptureImageRequestPatterns,
        'networkImageBase64': base64Encode(loadParityNetworkImageBytes()),
        'runtimeReady': _frameReady(entry.key),
        'fixedTime': kFixedTimeCaptureComponents.contains(entry.component),
        'frameRequest': {
          'schemaVersion': 1,
          'quantityId': DocsMeasurementFrameRecipe.quantity,
          'key': entry.key,
          'caseId': frameCase.caseId,
          'caseValueSha256': frameCase.caseSha256,
        },
        'scripts': {
          'iconify': kCaptureIconifyReadyScript,
          'fonts': kCaptureFontsReadyScript,
          'images': kCaptureImageDecodeScript,
          'initialAnimation': kCaptureInitialAnimationScript,
          'twoFrames': kCaptureTwoFramesScript,
        },
        'readPath': read.absolute.path,
        'geometryPath': geometry.absolute.path,
        'clipsPath': clips.absolute.path,
        'pngPath': rawPng.absolute.path,
        'resultPath': resultFile.absolute.path,
        'cleanupPath': cleanup.absolute.path,
      }),
      flush: true,
    );
  final workerFile = File(
    p.join(
      findRepoRoot().path,
      'tool/parity/src/web/ego_docs_measurement_frame_worker.mjs',
    ),
  );
  final worker = workerFile.readAsStringSync().replaceAll(
    '__INSTRUCTIONS__',
    jsonEncode(instructions.absolute.path),
  );
  final process = await Process.start('ego-browser', ['nodejs']);
  var exited = false;
  unawaited(
    process.exitCode.then((_) {
      exited = true;
    }),
  );
  // These futures catch their own errors. Do not join them if the supervisor
  // reports a pending child; actual outer process liveness remains unproved.
  final stdoutLog = _saveLog(
    process.stdout,
    File(p.join(workDir.path, 'worker.stdout.log')),
  );
  final stderrLog = _saveLog(
    process.stderr,
    File(p.join(workDir.path, 'worker.stderr.log')),
  );
  WebDocsMeasurementFrameCaptureResult? result;
  String? resultReadError;
  void readExistingResult() {
    if (FileSystemEntity.typeSync(resultFile.path, followLinks: false) !=
        FileSystemEntityType.file) {
      return;
    }
    try {
      result = WebDocsMeasurementFrameCaptureResult.fromJson(
        jsonDecode(resultFile.readAsStringSync()),
        frameCase: frameCase,
        expectedHarnessURL: '$url',
        expectedReadPath: read.absolute.path,
        expectedPngPath: rawPng.absolute.path,
      );
    } on Object catch (error) {
      resultReadError = '$error';
    }
  }

  try {
    process.stdin.write(worker);
    await process.stdin.close();
    var delivered = false;
    final outcome = await superviseEgoCaptureWorker(
      process: process,
      entry: entry,
      geometry: geometry,
      clips: clips,
      cancel: cancel,
      cleanup: cleanup,
      receipt: File(p.join(workDir.path, 'parent-control.json')),
      softDeadline: softDeadline,
      terminationMode: EgoWorkerTerminationMode.termOnly,
      geometryResponse: (state) {
        if (delivered) {
          throw StateError('Only one current frame read is allowed.');
        }
        if (FileSystemEntity.typeSync(read.path, followLinks: false) !=
            FileSystemEntityType.file) {
          throw const FormatException('Actual regular read packet required.');
        }
        final row = decodeWebDocsMeasurementFrameReadPacket(
          jsonDecode(read.readAsStringSync()),
          frameCase: frameCase,
          expectedHarnessURL: '$url',
        );
        delivered = true;
        // Callback retains the row in memory before any filesystem work.
        // Its durable row/ledger write must finish before the clip is answered.
        retainReadBeforePng(row);
        return egoDocsMeasurementFrameClip(state, frameCase: frameCase);
      },
    );
    final logErrors = await Future.wait([stdoutLog, stderrLog]);
    readExistingResult();
    final actual = result;
    if (outcome.exitCode != 0 ||
        outcome.cancelled ||
        outcome.hardKilled ||
        actual == null ||
        actual.captureError != null ||
        !actual.cleanupComplete ||
        !actual.validatedCurrentBeforeAndAfterScreenshot ||
        logErrors.any((error) => error != null)) {
      throw StateError(
        'Worker outcome=${outcome.exitCode}; cancelled=${outcome.cancelled}; '
        'hardKilled=${outcome.hardKilled}; logErrors=$logErrors; '
        'captureError=${actual?.captureError}; '
        'cleanupComplete=${actual?.cleanupComplete}',
      );
    }
    return actual;
  } on EgoWorkerCleanupIncomplete catch (error) {
    readExistingResult();
    throw WebDocsMeasurementFrameCaptureFailure(
      cause: error,
      result: result,
      workerMayStillBeRunning: !error.workerExitObserved,
      resultReadError: resultReadError,
    );
  } on Object catch (error) {
    readExistingResult();
    throw WebDocsMeasurementFrameCaptureFailure(
      cause: error,
      result: result,
      workerMayStillBeRunning: !exited,
      resultReadError: resultReadError,
    );
  }
}

Future<String?> _saveLog(Stream<List<int>> source, File destination) async {
  IOSink? sink;
  try {
    sink = destination.openWrite();
    await for (final chunk in source) {
      sink.add(chunk);
      // Retain each received diagnostic chunk while a child is still pending.
      // This is ordinary process-exit retention, not a power-loss guarantee.
      await sink.flush();
    }
    await sink.close();
    return null;
  } on Object catch (error) {
    try {
      await sink?.close();
    } on Object catch (closeError) {
      return '$error; log close also failed: $closeError';
    }
    return '$error';
  }
}

String _frameReady(String key) =>
    '''
() => {
  const nodes=Array.from(document.querySelectorAll('[data-parity-key][data-docs-measurement-quantity]'))
    .filter(n=>n.getAttribute('data-parity-key')===${jsonEncode(key)} &&
      n.getAttribute('data-docs-measurement-quantity')===${jsonEncode(DocsMeasurementFrameRecipe.quantity)});
  return nodes.length===1 && nodes[0].isConnected && nodes[0].childNodes.length===1 &&
    nodes[0].childNodes[0] instanceof Element;
}
''';

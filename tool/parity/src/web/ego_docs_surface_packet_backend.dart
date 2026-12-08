import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:docs_core/markdown/repo_root.dart' show findRepoRoot;
import 'package:path/path.dart' as p;

import '../model/capture_surface.dart';
import '../model/docs_surface_capture_request.dart';
import '../model/docs_surface_packet.dart';
import '../model/matrix_entry.dart';
import '../model/network_image_fixture.dart';
import 'ego_capture_backend.dart';
import 'web_capture_backend.dart';

/// Only these two production protocols may select a semantic worker adapter.
enum DocsSurfacePacketProtocol {
  authoredFrame,
  originalVariantRow;

  String get ioModule => switch (this) {
    authoredFrame => 'docs_frame_context_packet_io.mjs',
    originalVariantRow => 'docs_variant_row_surface_packet_io.mjs',
  };
  String get workerModule => switch (this) {
    authoredFrame => 'ego_docs_measurement_frame_context_worker.mjs',
    originalVariantRow => 'ego_docs_variant_row_surface_worker.mjs',
  };
  String get instructionsKind => switch (this) {
    authoredFrame => 'ego-docs-frame-context-instructions-v1',
    originalVariantRow => 'ego-docs-variant-row-surface-instructions-v1',
  };
  String get resultKind => switch (this) {
    authoredFrame => 'ego-docs-frame-context-worker-result-v1',
    originalVariantRow => 'ego-docs-variant-row-surface-worker-result-v1',
  };
}

final class DocsPacketWorkerResult {
  const DocsPacketWorkerResult({
    required this.raw,
    required this.workerExitCode,
    required this.record,
    required this.logsComplete,
  });
  final Map<String, Object?> raw;
  final int workerExitCode;
  final DocsSurfacePacketRecord? record;
  final bool logsComplete;

  bool get cleanupComplete =>
      (raw['cleanup']! as Map)['complete'] == true &&
      raw['cleanupPublicationError'] == null;
  bool get _publicationsComplete {
    final outcome = raw['packetOutcome'];
    if (outcome is! Map || outcome['writes'] is! Map) return false;
    final writes = outcome['writes']! as Map;
    return (writes['raw'] as Map?)?['status'] == 'written' &&
        (writes['ledger'] as Map?)?['status'] == 'written' &&
        (record == null ||
            (writes['validated'] as Map?)?['status'] == 'written');
  }

  bool get _replyShapeValid {
    final shape = raw['shapeDiagnostics'];
    if (shape is! Map ||
        shape.length != 2 ||
        !shape.containsKey('error') ||
        !shape.containsKey('keys') ||
        shape['error'] != null) {
      return false;
    }
    final keys = shape['keys'];
    if (record == null) return keys == null;
    return keys is List &&
        keys.length == 3 &&
        keys.toSet().containsAll({
          'sourceRecord',
          'audit',
          'validateCurrentRead',
        });
  }

  bool get succeeded =>
      workerExitCode == 0 &&
      logsComplete &&
      cleanupComplete &&
      record != null &&
      _publicationsComplete &&
      (raw['packetOutcome'] as Map?)?['sourcePacketValidated'] == true &&
      _replyShapeValid &&
      raw['captureError'] == null &&
      raw['integrityFailure'] == false &&
      raw['IOFailure'] == false;
  bool get mayContinueAfterSourceError =>
      !succeeded &&
      logsComplete &&
      cleanupComplete &&
      _publicationsComplete &&
      _replyShapeValid &&
      raw['sourceOperationFailed'] == true &&
      raw['integrityFailure'] == false &&
      raw['IOFailure'] == false;
}

final class DocsPacketWorkerFailure implements Exception {
  const DocsPacketWorkerFailure(
    this.cause,
    this.record, {
    required this.workerMayStillBeRunning,
    required this.resultReadError,
    required this.logDrainObserved,
  });
  final Object cause;
  final DocsSurfacePacketRecord? record;
  final bool workerMayStillBeRunning;
  final String? resultReadError;
  final bool logDrainObserved;
  @override
  String toString() =>
      'Surface packet worker failed: $cause; '
      'workerMayStillBeRunning=$workerMayStillBeRunning; '
      'logDrainObserved=$logDrainObserved; resultReadError=$resultReadError';
}

Future<DocsPacketWorkerResult> captureEgoDocsSurfacePacket({
  required MatrixEntry entry,
  required DocsSurfaceCaptureRequest request,
  required DocsSurfacePacketProtocol protocol,
  required Map<String, Object?> runtimeConfig,
  required Map<String, Object?> eventRequest,
  required String runtimeReady,
  required void Function(EgoSemanticDecoderMessage) decoderEntryPoint,
  required DocsSurfacePacketRecord? Function(String literal) decodeLiteral,
  required String wholeBooksHeadHtml,
  required String runtimeScript,
  required int space,
  required String page,
  required Directory workDir,
  required Directory packetDirectory,
  required List<String> protectedPaths,
  required List<Map<String, Object?>> roster,
  required ThemeConfig themeConfig,
  required String vendoredTailwindScript,
  required String fontFaceCss,
  required String iconifyHeadHtml,
  required void Function(DocsSurfacePacketRecord record) retainRecord,
  Map<String, Object?>? runtimeBookForDecoder,
  int timeoutMs = 30000,
}) async {
  if (space <= 0 || page.isEmpty || timeoutMs <= 0) {
    throw const FormatException(
      'Supported companion and existing owned page required.',
    );
  }
  for (final directory in [workDir, packetDirectory]) {
    if (FileSystemEntity.typeSync(directory.path, followLinks: false) !=
        FileSystemEntityType.notFound) {
      throw StateError(
        'Companion work/packet path must be fresh: ${directory.path}',
      );
    }
  }
  workDir.createSync();
  final writeHarness = protocol == DocsSurfacePacketProtocol.originalVariantRow
      ? writeNormalDocsSurfaceHarnessFile
      : writeHarnessFile;
  final html = writeHarness(
    entry: entry,
    bodyHtml: '<script>$runtimeScript</script>',
    themeConfig: themeConfig,
    vendoredTailwindScript: vendoredTailwindScript,
    fontFaceCss: fontFaceCss,
    iconifyHeadHtml: iconifyHeadHtml,
    harnessDir: workDir,
  );
  final normal = html.readAsStringSync();
  if (normal.split('</head>').length != 2) {
    throw StateError('One normal harness HEAD required.');
  }
  html.writeAsStringSync(
    normal.replaceFirst('</head>', '$wholeBooksHeadHtml</head>'),
    flush: true,
  );
  final url = html.absolute.uri
      .replace(fragment: jsonEncode(runtimeConfig))
      .toString();
  final semanticRequest = File(p.join(workDir.path, 'semantic-request.json'));
  final semanticResponse = File(p.join(workDir.path, 'semantic-response.json'));
  final cancel = File(p.join(workDir.path, 'cancel.json'));
  final cleanup = File(p.join(workDir.path, 'cleanup.json'));
  final resultFile = File(p.join(workDir.path, 'worker-result.json'));
  final root = findRepoRoot();
  final module = File(
    p.join(root.path, 'tool/parity/src/web/${protocol.ioModule}'),
  );
  if (FileSystemEntity.typeSync(module.path, followLinks: false) !=
      FileSystemEntityType.file) {
    throw StateError('Adopted regular packet IO module required.');
  }
  final deadline = DateTime.now().add(Duration(milliseconds: timeoutMs * 3));
  final instructions = File(p.join(workDir.path, 'instructions.json'))
    ..createSync(exclusive: true)
    ..writeAsStringSync(
      jsonEncode({
        'schemaVersion': 1,
        'kind': protocol.instructionsKind,
        'key': entry.key,
        'space': space,
        'page': page,
        'url': url,
        'width': kCaptureAvailableWidthPx,
        'timeoutMs': timeoutMs,
        'softDeadlineEpochMs': deadline.millisecondsSinceEpoch,
        'cleanupCallTimeoutMs': 2000,
        'cancelPath': cancel.absolute.path,
        'imagePatterns': kCaptureImageRequestPatterns,
        'networkImageBase64': base64Encode(loadParityNetworkImageBytes()),
        'runtimeReady': runtimeReady,
        'scripts': {
          'iconify': kCaptureIconifyReadyScript,
          'fonts': kCaptureFontsReadyScript,
          'images': kCaptureImageDecodeScript,
          'twoFrames': kCaptureTwoFramesScript,
        },
        'eventRequest': eventRequest,
        'packetDirectory': packetDirectory.absolute.path,
        'protectedPaths': protectedPaths,
        'roster': roster,
        'packetIOModuleURL': module.absolute.uri.toString(),
        'packetIOModuleSHA256': docsSurfaceBytesSha256(
          module.readAsBytesSync(),
        ),
        'semanticRequestPath': semanticRequest.absolute.path,
        'semanticResponsePath': semanticResponse.absolute.path,
        'resultPath': resultFile.absolute.path,
        'cleanupPath': cleanup.absolute.path,
      }),
      flush: true,
    );
  final workerFile = File(
    p.join(
      root.path,
      'tool/parity/src/web/${protocol.workerModule}',
    ),
  );
  final core = File(
    p.join(
      root.path,
      'tool/parity/src/web/ego_docs_surface_packet_worker_core.mjs',
    ),
  );
  final script = workerFile
      .readAsStringSync()
      .replaceAll('__INSTRUCTIONS__', jsonEncode(instructions.absolute.path))
      .replaceAll('__WORKER_CORE_URI__', core.absolute.uri.toString())
      .replaceAll(
        '__WORKER_CORE_SHA__',
        docsSurfaceBytesSha256(
          core.readAsBytesSync(),
        ),
      );
  final process = await Process.start('ego-browser', ['nodejs']);
  var exited = false;
  var logDrainObserved = false;
  unawaited(
    process.exitCode.then((_) {
      exited = true;
    }),
  );
  final logs = [
    _saveLog(process.stdout, File(p.join(workDir.path, 'worker.stdout.log'))),
    _saveLog(process.stderr, File(p.join(workDir.path, 'worker.stderr.log'))),
  ];
  DocsSurfacePacketRecord? retained;
  final semanticResult =
      protocol == DocsSurfacePacketProtocol.authoredFrame
      ? EgoFrameContextSemanticResult()
      : EgoVariantRowSurfaceSemanticResult();
  String? resultReadError;
  void keep(DocsSurfacePacketRecord? record) {
    if (record == null) return;
    if (retained != null &&
        (docsSurfaceJsonSha256(retained!.sourceRecord.toJson()) !=
                docsSurfaceJsonSha256(record.sourceRecord.toJson()) ||
            docsSurfaceJsonSha256(retained!.audit.toJson()) !=
                docsSurfaceJsonSha256(record.audit.toJson()))) {
      throw const FormatException(
        'A different packet cannot replace the first source read.',
      );
    }
    retained ??= record;
    retainRecord(
      retained!,
    ); // In-memory only; no IO exception is disguised as decoding.
  }

  Map<String, Object?> readResult() {
    final raw = (jsonDecode(resultFile.readAsStringSync()) as Map)
        .cast<String, Object?>();
    const keys = {
      'schemaVersion',
      'kind',
      'key',
      'harnessURL',
      'literalSnapshot',
      'shapeDiagnostics',
      'packetOutcome',
      'validatedRecord',
      'sourceOperationFailed',
      'integrityFailure',
      'IOFailure',
      'captureError',
      'cleanup',
      'cleanupPublicationError',
      'sourceAuthenticated',
      'pairEligible',
      'PNGAttempted',
    };
    if (raw.length != keys.length ||
        !keys.containsAll(raw.keys) ||
        raw['schemaVersion'] is! int ||
        raw['schemaVersion'] != 1 ||
        raw['kind'] != protocol.resultKind ||
        raw['key'] != entry.key ||
        raw['harnessURL'] != url ||
        raw['cleanup'] is! Map ||
        raw['sourceAuthenticated'] != false ||
        raw['pairEligible'] != false ||
        raw['PNGAttempted'] != false ||
        raw['sourceOperationFailed'] is! bool ||
        raw['integrityFailure'] is! bool ||
        raw['IOFailure'] is! bool) {
      throw const FormatException(
        'Closed original companion worker result required.',
      );
    }
    final literal = raw['literalSnapshot'];
    if (literal != null) {
      if (literal is! String) {
        throw const FormatException('Actual literal acquisition required.');
      }
      keep(decodeLiteral(literal));
    }
    return raw;
  }

  void recover({bool? observedExit}) {
    if (!(observedExit ?? exited)) {
      // Do not parse files potentially still being written by a pending worker.
      // The isolate's validated candidate is independent of these files.
      final candidate = semanticResult.decodedRecord;
      if (retained == null && candidate != null) {
        keep(candidate as DocsSurfacePacketRecord);
      }
      return;
    }
    try {
      if (resultFile.existsSync()) {
        readResult();
        return;
      }
      final index = roster.indexWhere((row) => row['key'] == entry.key);
      final suffix = docsSurfaceBytesSha256(
        utf8.encode(entry.key),
      ).substring(0, 16);
      final raw = File(
        p.join(
          packetDirectory.path,
          'raw',
          '${index.toString().padLeft(6, '0')}-$suffix.json',
        ),
      );
      if (FileSystemEntity.typeSync(raw.path, followLinks: false) ==
          FileSystemEntityType.file) {
        keep(
          decodeLiteral(raw.readAsStringSync()),
        );
      }
    } on Object catch (error) {
      resultReadError = '$error';
    }
    if (retained == null && semanticResult.decodedRecord != null) {
      keep(semanticResult.decodedRecord! as DocsSurfacePacketRecord);
    }
  }

  try {
    process.stdin.write(script);
    await process.stdin.close();
    final ({int exitCode, bool cancelled, bool hardKilled}) outcome;
    if (protocol == DocsSurfacePacketProtocol.authoredFrame) {
      outcome = await superviseEgoFrameContextWorker(
        process: process,
        key: entry.key,
        semanticRequest: semanticRequest,
        semanticResponse: semanticResponse,
        decoderEntryPoint: decoderEntryPoint,
        decoderInput: {'surfaceRequest': request.toJson()},
        semanticResult: semanticResult as EgoFrameContextSemanticResult,
        cancel: cancel,
        cleanup: cleanup,
        receipt: File(p.join(workDir.path, 'parent-control.json')),
        softDeadline: deadline,
      );
    } else {
      outcome = await superviseEgoVariantRowSurfaceWorker(
        process: process,
        key: entry.key,
        semanticRequest: semanticRequest,
        semanticResponse: semanticResponse,
        decoderEntryPoint: decoderEntryPoint,
        decoderInput: {
          'surfaceRequest': request.toJson(),
          'bodyBook': runtimeBookForDecoder,
        },
        semanticResult: semanticResult as EgoVariantRowSurfaceSemanticResult,
        cancel: cancel,
        cleanup: cleanup,
        receipt: File(p.join(workDir.path, 'parent-control.json')),
        softDeadline: deadline,
      );
    }
    final logErrors = await Future.wait(
      logs,
    ).timeout(Duration(milliseconds: timeoutMs));
    logDrainObserved = true;
    return DocsPacketWorkerResult(
      raw: readResult(),
      workerExitCode: outcome.exitCode,
      record: retained,
      logsComplete: logErrors.every((error) => error == null),
    );
  } on EgoWorkerCleanupIncomplete catch (error) {
    recover(observedExit: error.workerExitObserved);
    throw DocsPacketWorkerFailure(
      error,
      retained,
      workerMayStillBeRunning: !error.workerExitObserved,
      resultReadError: resultReadError,
      logDrainObserved: logDrainObserved,
    );
  } on Object catch (error) {
    recover();
    throw DocsPacketWorkerFailure(
      error,
      retained,
      workerMayStillBeRunning: !exited,
      resultReadError: resultReadError,
      logDrainObserved: logDrainObserved,
    );
  }
}

Future<String?> _saveLog(Stream<List<int>> source, File file) async {
  IOSink? sink;
  try {
    sink = file.openWrite();
    await for (final bytes in source) {
      sink.add(bytes);
      await sink.flush();
    }
    await sink.close();
    return null;
  } on Object catch (error) {
    try {
      await sink?.close();
    } on Object catch (closeError) {
      return '$error; close=$closeError';
    }
    return '$error';
  }
}

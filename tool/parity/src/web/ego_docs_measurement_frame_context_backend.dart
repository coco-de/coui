import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:docs_core/markdown/repo_root.dart' show findRepoRoot;
import 'package:path/path.dart' as p;

import '../model/capture_surface.dart';
import '../model/docs_measurement_frame_context_request.dart';
import '../model/docs_surface_capture_request.dart';
import '../model/docs_surface_context_audit.dart';
import '../model/matrix_entry.dart';
import '../model/network_image_fixture.dart';
import 'ego_capture_backend.dart';
import 'web_capture_backend.dart';

typedef _DecodedPacket = ({
  DocsMeasurementFrameContextRecord? record,
  Map<String, Object?> envelope,
});

/// Existing DTOs validate historical values.
/// Currentness is a separate operation.
DocsMeasurementFrameContextRecord? decodeWebFrameContextLiteral(
  String literal, {
  required DocsMeasurementFrameContextRequest request,
}) => _decode(literal, request.surfaceRequest).record;

_DecodedPacket _decode(String literal, DocsSurfaceCaptureRequest request) {
  final value = jsonDecode(literal);
  const keys = {'schemaVersion', 'sourceRecord', 'audit', 'error'};
  if (value is! Map ||
      value.length != keys.length ||
      !keys.containsAll(value.keys) ||
      value['schemaVersion'] is! int ||
      value['schemaVersion'] != 1 ||
      !(value['error'] == null ||
          value['error'] is String && (value['error'] as String).isNotEmpty) ||
      (value['sourceRecord'] == null) != (value['audit'] == null)) {
    throw const FormatException('Closed actual companion snapshot required.');
  }
  final envelope = value.cast<String, Object?>();
  if (envelope['sourceRecord'] == null) {
    if (envelope['error'] == null) {
      throw const FormatException(
        'A pending/no-error exchange is not a packet.',
      );
    }
    return (record: null, envelope: envelope);
  }
  final source = DocsSurfaceCaptureRecord.fromJson(
    envelope['sourceRecord'],
    request: request,
  );
  final audit = DocsSurfaceContextAuditRow.fromJson(
    envelope['audit'],
    request: request,
    sourceRecord: source,
  );
  if (source.readEvent == null ||
      source.observation.platform != 'web' ||
      audit.toJson()['sourceReadStatus'] != 'sampled') {
    throw const FormatException('Actual sampled Web source event required.');
  }
  return (record: (sourceRecord: source, audit: audit), envelope: envelope);
}

/// Actual file read/JSON/DTO/response work is isolated from the process loop.
void decodeFrameContextPacketIsolate(EgoFrameContextDecoderMessage message) {
  message.reply.send({'event': 'started'});
  final input = message.input;
  final key = input['key']! as String;
  try {
    final state = jsonDecode(
      File(input['semanticRequestPath']! as String).readAsStringSync(),
    );
    const keys = {'schemaVersion', 'kind', 'key', 'literalSnapshot'};
    if (state is! Map ||
        state.length != keys.length ||
        !keys.containsAll(state.keys) ||
        state['schemaVersion'] is! int ||
        state['schemaVersion'] != 1 ||
        state['kind'] != 'docs-frame-context-decode-request-v1' ||
        state['key'] != key ||
        state['literalSnapshot'] is! String) {
      throw const FormatException(
        'Closed companion semantic request required.',
      );
    }
    final request = DocsSurfaceCaptureRequest.fromJson(input['surfaceRequest']);
    if (request.key != key) {
      throw const FormatException('Companion decoder request key changed.');
    }
    final decoded = _decode(state['literalSnapshot']! as String, request);
    if (decoded.record == null) {
      throw const FormatException(
        'Semantic request needs a completed source record.',
      );
    }
    final response = {
      'schemaVersion': 1,
      'kind': 'docs-frame-context-decode-response-v1',
      'key': key,
      'sourceRecord': decoded.envelope['sourceRecord'],
      'audit': decoded.envelope['audit'],
    };
    Isolate.exit(message.reply, {
      'decodedRecord': decoded.record,
      'response': TransferableTypedData.fromList([
        utf8.encode(jsonEncode(response)),
      ]),
      'error': null,
    });
  } on Object catch (error) {
    final response = {
      'schemaVersion': 1,
      'kind': 'docs-frame-context-decode-response-error-v1',
      'key': key,
      'error': '$error',
    };
    Isolate.exit(message.reply, {
      'decodedRecord': null,
      'response': TransferableTypedData.fromList([
        utf8.encode(jsonEncode(response)),
      ]),
      'error': '$error',
    });
  }
}

final class WebFrameContextWorkerResult {
  const WebFrameContextWorkerResult({
    required this.raw,
    required this.workerExitCode,
    required this.record,
    required this.logsComplete,
  });
  final Map<String, Object?> raw;
  final int workerExitCode;
  final DocsMeasurementFrameContextRecord? record;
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

final class WebFrameContextWorkerFailure implements Exception {
  const WebFrameContextWorkerFailure(
    this.cause,
    this.record, {
    required this.workerMayStillBeRunning,
    required this.resultReadError,
    required this.logDrainObserved,
  });
  final Object cause;
  final DocsMeasurementFrameContextRecord? record;
  final bool workerMayStillBeRunning;
  final String? resultReadError;
  final bool logDrainObserved;
  @override
  String toString() =>
      'Frame-context worker failed: $cause; '
      'workerMayStillBeRunning=$workerMayStillBeRunning; '
      'logDrainObserved=$logDrainObserved; resultReadError=$resultReadError';
}

/// New companion caller only. No SSR factory, geometry, PNG, old frame reply or
/// WebCaptureResult is used. Normal compiled runtime bytes are supplied once.
Future<WebFrameContextWorkerResult> captureEgoMeasurementFrameContext({
  required MatrixEntry entry,
  required DocsMeasurementFrameContextBook book,
  required Map<String, Object?> bookReferences,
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
  required void Function(DocsMeasurementFrameContextRecord record) retainRecord,
  int timeoutMs = 30000,
}) async {
  final request = book.requestFor(entry);
  if (request.unsupportedReason != null ||
      space <= 0 ||
      page.isEmpty ||
      timeoutMs <= 0) {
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
  final html = writeHarnessFile(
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
  final payload = {
    'docsMeasurementFrameContext': {
      'schemaVersion': 1,
      'books': bookReferences,
      'descriptor': entry.toJson(),
    },
  };
  final url = html.absolute.uri
      .replace(fragment: jsonEncode(payload))
      .toString();
  final semanticRequest = File(p.join(workDir.path, 'semantic-request.json'));
  final semanticResponse = File(p.join(workDir.path, 'semantic-response.json'));
  final cancel = File(p.join(workDir.path, 'cancel.json'));
  final cleanup = File(p.join(workDir.path, 'cleanup.json'));
  final resultFile = File(p.join(workDir.path, 'worker-result.json'));
  final root = findRepoRoot();
  final module = File(
    p.join(root.path, 'tool/parity/src/web/docs_frame_context_packet_io.mjs'),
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
        'kind': 'ego-docs-frame-context-instructions-v1',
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
        'runtimeReady': _ready(entry.key),
        'scripts': {
          'iconify': kCaptureIconifyReadyScript,
          'fonts': kCaptureFontsReadyScript,
          'images': kCaptureImageDecodeScript,
          'twoFrames': kCaptureTwoFramesScript,
        },
        'eventRequest': {
          'schemaVersion': 1,
          'quantityId': DocsMeasurementFrameContextBook.quantity,
          'key': entry.key,
          'companionBookValueSha256': docsSurfaceJsonSha256(book.toJson()),
          'companionRequestValueSha256': request.sha256,
        },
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
      'tool/parity/src/web/ego_docs_measurement_frame_context_worker.mjs',
    ),
  );
  final script = workerFile.readAsStringSync().replaceAll(
    '__INSTRUCTIONS__',
    jsonEncode(instructions.absolute.path),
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
  DocsMeasurementFrameContextRecord? retained;
  final semanticResult = EgoFrameContextSemanticResult();
  String? resultReadError;
  void keep(DocsMeasurementFrameContextRecord? record) {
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
        raw['kind'] != 'ego-docs-frame-context-worker-result-v1' ||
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
      keep(decodeWebFrameContextLiteral(literal, request: request));
    }
    return raw;
  }

  void recover({bool? observedExit}) {
    if (!(observedExit ?? exited)) {
      // Do not parse files potentially still being written by a pending worker.
      // The isolate's validated candidate is independent of these files.
      final candidate = semanticResult.decodedRecord;
      if (retained == null && candidate != null) {
        keep(candidate as DocsMeasurementFrameContextRecord);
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
          decodeWebFrameContextLiteral(
            raw.readAsStringSync(),
            request: request,
          ),
        );
      }
    } on Object catch (error) {
      resultReadError = '$error';
    }
    if (retained == null && semanticResult.decodedRecord != null) {
      keep(semanticResult.decodedRecord! as DocsMeasurementFrameContextRecord);
    }
  }

  try {
    process.stdin.write(script);
    await process.stdin.close();
    final outcome = await superviseEgoFrameContextWorker(
      process: process,
      key: entry.key,
      semanticRequest: semanticRequest,
      semanticResponse: semanticResponse,
      decoderEntryPoint: decodeFrameContextPacketIsolate,
      decoderInput: {'surfaceRequest': request.surfaceRequest.toJson()},
      semanticResult: semanticResult,
      cancel: cancel,
      cleanup: cleanup,
      receipt: File(p.join(workDir.path, 'parent-control.json')),
      softDeadline: deadline,
    );
    final logErrors = await Future.wait(
      logs,
    ).timeout(Duration(milliseconds: timeoutMs));
    logDrainObserved = true;
    return WebFrameContextWorkerResult(
      raw: readResult(),
      workerExitCode: outcome.exitCode,
      record: retained,
      logsComplete: logErrors.every((error) => error == null),
    );
  } on EgoWorkerCleanupIncomplete catch (error) {
    recover(observedExit: error.workerExitObserved);
    throw WebFrameContextWorkerFailure(
      error,
      retained,
      workerMayStillBeRunning: !error.workerExitObserved,
      resultReadError: resultReadError,
      logDrainObserved: logDrainObserved,
    );
  } on Object catch (error) {
    recover();
    throw WebFrameContextWorkerFailure(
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

String _ready(String key) =>
    '''
() => {
 const nodes=Array.from(document.querySelectorAll('[data-parity-key][data-docs-frame-context-quantity]'))
  .filter(n=>n.getAttribute('data-parity-key')===${jsonEncode(key)} &&
   n.getAttribute('data-docs-frame-context-quantity')===${jsonEncode(DocsMeasurementFrameContextBook.quantity)});
 return nodes.length===1 && nodes[0].isConnected && nodes[0].childNodes.length===1 &&
  nodes[0].childNodes[0] instanceof Element;
}
''';

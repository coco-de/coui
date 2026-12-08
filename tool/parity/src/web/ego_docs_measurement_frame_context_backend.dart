import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:coui_web/coui_web.dart' show ThemeConfig;

import '../model/docs_measurement_frame_context_request.dart';
import '../model/docs_surface_capture_request.dart';
import '../model/docs_surface_context_audit.dart';
import '../model/matrix_entry.dart';
import 'ego_capture_backend.dart';
import 'ego_docs_surface_packet_backend.dart';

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

/// Existing authored-frame adapter; default CLI, RPC and predicates stay fixed.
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
  try {
    final result = await captureEgoDocsSurfacePacket(
      entry: entry,
      request: request.surfaceRequest,
      protocol: DocsSurfacePacketProtocol.authoredFrame,
      runtimeConfig: {
        'docsMeasurementFrameContext': {
          'schemaVersion': 1,
          'books': bookReferences,
          'descriptor': entry.toJson(),
        },
      },
      eventRequest: {
        'schemaVersion': 1,
        'quantityId': DocsMeasurementFrameContextBook.quantity,
        'key': entry.key,
        'companionBookValueSha256': docsSurfaceJsonSha256(book.toJson()),
        'companionRequestValueSha256': request.sha256,
      },
      runtimeReady: _ready(entry.key),
      decoderEntryPoint: decodeFrameContextPacketIsolate,
      decodeLiteral: (literal) => decodeWebFrameContextLiteral(
        literal,
        request: request,
      ),
      wholeBooksHeadHtml: wholeBooksHeadHtml,
      runtimeScript: runtimeScript,
      space: space,
      page: page,
      workDir: workDir,
      packetDirectory: packetDirectory,
      protectedPaths: protectedPaths,
      roster: roster,
      themeConfig: themeConfig,
      vendoredTailwindScript: vendoredTailwindScript,
      fontFaceCss: fontFaceCss,
      iconifyHeadHtml: iconifyHeadHtml,
      retainRecord: retainRecord,
      timeoutMs: timeoutMs,
    );
    return WebFrameContextWorkerResult(
      raw: result.raw,
      workerExitCode: result.workerExitCode,
      record: result.record,
      logsComplete: result.logsComplete,
    );
  } on DocsPacketWorkerFailure catch (error, stack) {
    Error.throwWithStackTrace(
      WebFrameContextWorkerFailure(
        error.cause,
        error.record,
        workerMayStillBeRunning: error.workerMayStillBeRunning,
        resultReadError: error.resultReadError,
        logDrainObserved: error.logDrainObserved,
      ),
      stack,
    );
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

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:coui_web/coui_web.dart' show ThemeConfig;

import '../model/docs_normal_capture_context.dart';
import '../model/docs_surface_capture_request.dart';
import '../model/docs_surface_context_audit.dart';
import '../model/docs_variant_row_body.dart';
import '../model/docs_variant_row_surface_capture.dart';
import '../model/docs_variant_row_surface_transport.dart';
import '../model/matrix_entry.dart';
import 'ego_capture_backend.dart';
import 'ego_docs_surface_packet_backend.dart';

/// Validates a historical ordinary packet, never a live DOM witness or proof.
DocsVariantRowSurfacePacket? decodeWebVariantRowSurfaceLiteral(
  String literal, {
  required DocsVariantRowBodyCase bodyCase,
}) => _decodeLiteral(literal, bodyCase: bodyCase);

/// The additive route additionally requires its actual consumed receipt.
DocsVariantRowSurfacePacket? decodeWebVariantRowContextLiteral(
  String literal, {
  required DocsVariantRowBodyCase bodyCase,
  required DocsNormalCaptureProfile contextProfile,
}) => _decodeLiteral(
  literal,
  bodyCase: bodyCase,
  contextProfile: contextProfile,
);

DocsVariantRowSurfacePacket? _decodeLiteral(
  String literal, {
  required DocsVariantRowBodyCase bodyCase,
  DocsNormalCaptureProfile? contextProfile,
}) {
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
    throw const FormatException('Closed ordinary literal snapshot required.');
  }
  if (value['sourceRecord'] == null) {
    if (value['error'] == null) {
      throw const FormatException('Pending exchange is not an acquired read.');
    }
    return null;
  }
  final request = bodyCase.originalRequest;
  final source = DocsSurfaceCaptureRecord.fromJson(
    value['sourceRecord'],
    request: request,
  );
  final event = source.readEvent;
  final evidence = event?['ownerEvidence'];
  if (!bodyCase.supportsBody ||
      source.observation.platform != 'web' ||
      event == null ||
      evidence is! Map ||
      evidence['recipe'] != 'original-variant-row-Button-plainText-v1' ||
      evidence['bodyCaseSha256'] != bodyCase.caseSha256 ||
      evidence['requestSha256'] != request.sha256 ||
      evidence['sceneMetadataSha256'] != bodyCase.sceneMetadataSha256 ||
      evidence['entry'] != 'actual-original-VariantRow-return' ||
      event['actualPhase'] != 'ordinary-runtime-after-real-normal-readiness') {
    throw const FormatException('Foreign ordinary selected read namespace.');
  }
  final fields = source.observation.toJson()['fields']! as List;
  for (final field in fields.cast<Map<String, Object?>>()) {
    if (const {
          'outlineWidthPx',
          'outlineOffsetPx',
          'opacity',
        }.contains(field['field']) &&
        field['status'] != 'unproved') {
      throw const FormatException('Unimplemented channels must stay unproved.');
    }
  }
  final audit = DocsSurfaceContextAuditRow.fromJson(
    value['audit'],
    request: request,
    sourceRecord: source,
  );
  final auditValue = audit.toJson();
  final context = auditValue['context'];
  final expectedOrigin = contextProfile == null
      ? 'actual-original-variant-row-body-web-partial-v1'
      : 'actual-original-variant-row-body-web-consumed-context-v1';
  if (auditValue['sourceReadStatus'] != 'sampled' ||
      (context != null &&
          (context as Map)['origin'] != expectedOrigin)) {
    throw const FormatException('Wrong ordinary partial-context origin.');
  }
  if (contextProfile != null) {
    DocsNormalCaptureProfile.fromRequest(request);
    if (context == null) {
      if (value['error'] == null) {
        throw const FormatException('Consumed context failure needs an error.');
      }
    } else {
      final facts = (context as Map)['facts']! as Map;
      DocsNormalCaptureContextReceipt.fromJson(
        facts['consumedNormalContext'],
        profile: contextProfile,
        request: request,
        sourceRecord: source,
        bodyCaseValueSha256: bodyCase.caseSha256,
        platform: 'web',
      );
    }
  }
  return (sourceRecord: source, audit: audit);
}

/// Separate ordinary semantic namespace over the existing isolate lifecycle.
void decodeVariantRowSurfacePacketIsolate(EgoSemanticDecoderMessage message) {
  _decodePacketIsolate(message, contextMode: false);
}

/// Explicit selected-source decoder with the additive context contract.
void decodeVariantRowContextPacketIsolate(EgoSemanticDecoderMessage message) {
  _decodePacketIsolate(message, contextMode: true);
}

void _decodePacketIsolate(
  EgoSemanticDecoderMessage message, {
  required bool contextMode,
}) {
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
        state['key'] != key ||
        state['kind'] != 'docs-variant-row-surface-decode-request-v1' ||
        state['literalSnapshot'] is! String) {
      throw const FormatException('Closed ordinary semantic request required.');
    }
    final book = DocsVariantRowBodyBook.fromJson(input['bodyBook']);
    final bodyCase = book.cases.singleWhere((row) => row.key == key);
    final request = DocsSurfaceCaptureRequest.fromJson(input['surfaceRequest']);
    if (request.sha256 != bodyCase.originalRequest.sha256) {
      throw const FormatException('Ordinary semantic request changed.');
    }
    final record = _decodeLiteral(
      state['literalSnapshot']! as String,
      bodyCase: bodyCase,
      contextProfile: contextMode
          ? DocsNormalCaptureProfile.fromRequest(request)
          : null,
    );
    if (record == null) {
      throw const FormatException('Completed ordinary source read required.');
    }
    Isolate.exit(message.reply, {
      'decodedRecord': record,
      'response': TransferableTypedData.fromList([
        utf8.encode(
          jsonEncode({
            'schemaVersion': 1,
            'kind': 'docs-variant-row-surface-decode-response-v1',
            'key': key,
            'sourceRecord': record.sourceRecord.toJson(),
            'audit': record.audit.toJson(),
          }),
        ),
      ]),
      'error': null,
    });
  } on Object catch (error) {
    Isolate.exit(message.reply, {
      'decodedRecord': null,
      'response': TransferableTypedData.fromList([
        utf8.encode(
          jsonEncode({
            'schemaVersion': 1,
            'kind': 'docs-variant-row-surface-decode-response-error-v1',
            'key': key,
            'error': '$error',
          }),
        ),
      ]),
      'error': '$error',
    });
  }
}

/// Production ordinary adapter. It never invokes a fixture or an SSR factory.
Future<DocsPacketWorkerResult> captureEgoVariantRowSurface({
  required MatrixEntry entry,
  required DocsVariantRowBodyBook book,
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
  required void Function(DocsVariantRowSurfacePacket packet) retainRecord,
  int timeoutMs = 30000,
  DocsNormalCaptureProfile? contextProfile,
}) {
  final bodyCase = book.caseFor(entry);
  if (!bodyCase.supportsBody) {
    throw const FormatException('Supported original ordinary body required.');
  }
  final namespace = contextProfile == null
      ? 'docsVariantRowSurface'
      : 'docsVariantRowContext';
  return captureEgoDocsSurfacePacket(
    entry: entry,
    request: bodyCase.originalRequest,
    protocol: DocsSurfacePacketProtocol.originalVariantRow,
    runtimeConfig: {
      namespace: {
        'schemaVersion': 1,
        'books': bookReferences,
        'descriptor': entry.toJson(),
        'harnessPolicy': kDocsVariantRowSurfaceHarnessPolicy,
        'contextProfile': ?contextProfile?.name,
      },
    },
    eventRequest: {
      'schemaVersion': 1,
      'quantityId': kDocsVariantRowSurfaceQuantity,
      'key': entry.key,
      'bodyBookValueSha256': docsSurfaceJsonSha256(book.toJson()),
      'bodyCaseValueSha256': bodyCase.caseSha256,
    },
    runtimeBookForDecoder: book.toJson(),
    runtimeReady: _ready(entry.key),
    decoderEntryPoint: contextProfile == null
        ? decodeVariantRowSurfacePacketIsolate
        : decodeVariantRowContextPacketIsolate,
    decodeLiteral: (literal) => _decodeLiteral(
      literal,
      bodyCase: bodyCase,
      contextProfile: contextProfile,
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
}

String _ready(String key) =>
    '''
() => {
 const nodes=Array.from(document.querySelectorAll('[data-parity-key][data-docs-variant-row-surface-quantity]'))
  .filter(n=>n.getAttribute('data-parity-key')===${jsonEncode(key)} &&
   n.getAttribute('data-docs-variant-row-surface-quantity')===${jsonEncode(kDocsVariantRowSurfaceQuantity)});
 return nodes.length===1 && nodes[0].isConnected && nodes[0].childNodes.length===1 &&
  nodes[0].childNodes[0] instanceof Element;
}
''';

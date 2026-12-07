import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart';
import 'package:universal_web/web.dart' as web;

import '../../../src/model/docs_measurement_frame_context_transport.dart';
import '../../../src/model/docs_surface_capture_request.dart';
import '../../../src/web/client_docs_measurement_frame_context.dart';
import '../../../src/web/docs_measurement_frame.dart';
import '../../../src/web/runtime_capture_entry.dart' show runtimeCaptureApp;

const _kDeadline = Duration(seconds: 8);
const _kLifetimeError =
    'Bad state: DOCS_FRAME_CONTEXT_RUNTIME_LIFETIME_REBUILT';
const _kHeadError = 'Bad state: DOCS_FRAME_CONTEXT_RUNTIME_HEAD_CHANGED';
const _kMalformedError =
    'FormatException: Unknown or missing context exchange fields.';

@JS('JSON.stringify')
external String _stringify(JSAny value);

extension type _Exchange._(JSObject _) implements JSObject {
  external factory _Exchange({
    required JSObject request,
    required JSObject? response,
    required String? error,
  });
  external JSObject? get response;
  external String? get error;
}

extension type _Reply(JSObject _) implements JSObject {
  external JSObject get sourceRecord;
  external JSObject get audit;
  external JSFunction get validateCurrentRead;
}

extension type _Snapshot._(JSObject _) implements JSObject {
  external factory _Snapshot({
    required int schemaVersion,
    required JSObject? sourceRecord,
    required JSObject? audit,
    required String? error,
  });
}

/// One actual runtime app mount per fresh-document command, with real books.
/// No synthetic metadata, factory replay, private State or producer IO occurs.
final class DocsFrameContextRuntimeFixture {
  DocsFrameContextRuntimeFixture(this.config);

  final Map<String, Object?> config;
  bool _started = false;
  int _eventsSent = 0;
  _Mount? _mounted;
  final List<String> _rawPackets = [];

  List<String> get retainedRawPackets => List.unmodifiable(_rawPackets);
  int? get normalFactoryCalls =>
      _mounted?.component.input.normalSelectionFactoryCalls;

  static const Set<String> commands = {
    'runtime-ready-repeat',
    'runtime-rebuild-before-first-read',
    'runtime-rebuild-during-readiness',
    'runtime-rebuild-after-cache',
    'runtime-head-clone-after-cache',
    'runtime-malformed-event-after-cache',
  };

  Future<Map<String, Object?>> run(String command) async {
    if (!commands.contains(command) || _started) {
      throw StateError('One declared command and mount per fresh document.');
    }
    _started = true;
    // This is the real public runtime branch, not the former synthetic fixture.
    // fromConfig consumes the complete literal HEAD/config before any factory.
    final binding = runApp(runtimeCaptureApp(config));
    // Jaspr flushes the synchronous initial frame before runApp returns.
    // Capture that actual mount directly; never dirty-build just for setup.
    final mount = _Mount.capture(binding);
    _mounted = mount;
    mount.requireHealthyFrame();
    final result = await _runMounted(command, mount).timeout(_kDeadline);
    return {
      'command': command,
      ...result,
      'actualRuntimeCaptureAppBranch': true,
      'actualRuntimeMainExecuted': false,
      'syntheticBook': false,
      'fixtureAppMountCalls': 1,
      'fixtureEventsSent': _eventsSent,
      'retainedRawPackets': retainedRawPackets,
      'privateStateInspected': false,
      'durablePublicationProved': false,
      'sourceAuthenticated': false,
      'pairEligible': false,
      'sharedCaseProved': false,
      'sharedFrameProved': false,
      'constraintCorrespondenceProved': false,
      'cropCorrespondenceProved': false,
      'PNGAttempted': false,
    };
  }

  Future<Map<String, Object?>> _runMounted(String command, _Mount mount) async {
    switch (command) {
      case 'runtime-rebuild-before-first-read':
        final baseline = mount.publicFacts();
        _require(_eventsSent == 0, 'No fixture read before this mutation.');
        await _rebuild(mount);
        final first = await _finish(_send(mount));
        _expectError(first, _kLifetimeError, absentReply: true);
        final again = await _finish(_send(mount));
        _expectError(again, _kLifetimeError, absentReply: true);
        return {
          'baseline': baseline,
          'eventsBeforeMutation': 0,
          'after': mount.publicFacts(),
          'rawAfterMutation': first.literal,
          'rawRepeatedRejection': again.literal,
          'lifetimeRejected': true,
        };
      case 'runtime-rebuild-during-readiness':
        final baseline = mount.publicFacts();
        final pending = _send(mount);
        _requirePending(pending);
        final initialFonts = web.document.fonts.status;
        await _nextFrame();
        // Actual public evidence: the first real exchange is still pending
        // after one observed RAF. No private readiness phase is inferred.
        _requirePending(pending);
        mount.requireHealthyFrame();
        final atMutation = {
          'observedRAFsBeforeMutation': 1,
          'responseNull': pending.response == null,
          'errorNull': pending.error == null,
          'fontsStatusAtDispatch': initialFonts,
          'fontsStatusAtMutation': web.document.fonts.status,
          'privateReadinessPhaseProved': false,
        };
        await _rebuild(mount);
        final first = await _finish(pending);
        _expectError(first, _kLifetimeError, absentReply: true);
        final again = await _finish(_send(mount));
        _expectError(again, _kLifetimeError, absentReply: true);
        return {
          'baseline': baseline,
          'pendingAtMutation': atMutation,
          'after': mount.publicFacts(),
          'rawAfterMutation': first.literal,
          'rawRepeatedRejection': again.literal,
          'lifetimeRejected': true,
        };
      case 'runtime-ready-repeat':
        final first = await _healthy(mount);
        final again = await _healthy(mount);
        final identities = _sameHistory(first, again);
        return {
          'baseline': mount.publicFacts(),
          'rawInitial': first.literal,
          'rawRepeated': again.literal,
          'identities': identities,
          'validatorCurrent': true,
        };
      case 'runtime-rebuild-after-cache':
        final first = await _healthy(mount);
        final baseline = mount.publicFacts();
        await _rebuild(mount);
        final rejected = await _finish(_send(mount));
        _expectError(rejected, _kLifetimeError);
        final identities = _sameHistory(first, rejected);
        _require(!_current(first), 'Held validator rejects the rebuilt State.');
        final again = await _finish(_send(mount));
        _expectError(again, _kLifetimeError);
        _sameHistory(first, again);
        return {
          'baseline': baseline,
          'after': mount.publicFacts(),
          'rawInitial': first.literal,
          'rawAfterMutation': rejected.literal,
          'rawRepeatedRejection': again.literal,
          'identities': identities,
          'validatorCurrentAfterMutation': false,
          'lifetimeRejected': true,
        };
      case 'runtime-head-clone-after-cache':
        final first = await _healthy(mount);
        final baseline = mount.publicFacts();
        final original = web.document.getElementById(
          kDocsFrameContextBooksElementId,
        );
        _require(original != null, 'Actual original data HEAD required.');
        final parent = original!.parentNode;
        _require(identical(parent, web.document.head), 'Original HEAD edge.');
        final clone = original.cloneNode(true);
        _require(!identical(clone, original), 'Genuinely foreign HEAD node.');
        parent!.replaceChild(clone, original);
        Map<String, Object?> result;
        try {
          final rejected = await _finish(_send(mount));
          _expectError(rejected, _kHeadError);
          final identities = _sameHistory(first, rejected);
          _require(!_current(first), 'Held validator rejects foreign HEAD.');
          mount.requireRetainedPublicIdentities();
          result = {
            'baseline': baseline,
            'rawInitial': first.literal,
            'rawAfterMutation': rejected.literal,
            'identities': identities,
            'validatorCurrentAfterMutation': false,
            'equalHeadText': clone.textContent == original.textContent,
            'foreignHeadRejected': true,
            'after': mount.publicFacts(),
          };
        } finally {
          // Restore only this fixture's protocol node, never component styles.
          if (identical(clone.parentNode, parent)) {
            parent.replaceChild(original, clone);
          }
        }
        return {
          ...result,
          'originalHeadNodeRestored': identical(original.parentNode, parent),
          'restorationAuthenticatesSource': false,
        };
      case 'runtime-malformed-event-after-cache':
        final first = await _healthy(mount);
        final baseline = mount.publicFacts();
        final rejected = await _finish(_send(mount, malformed: true));
        _expectError(rejected, _kMalformedError, absentReply: true);
        _require(_current(first), 'Malformed caller must not mutate source.');
        final again = await _healthy(mount);
        final identities = _sameHistory(first, again);
        return {
          'baseline': baseline,
          'rawInitial': first.literal,
          'rawMalformedExchange': rejected.literal,
          'rawCorrectExchange': again.literal,
          'identities': identities,
          'validatorStillCurrent': true,
          'malformedCallerRejected': true,
          'after': mount.publicFacts(),
        };
      default:
        throw StateError('Unreachable fixture command.');
    }
  }

  _Exchange _send(_Mount mount, {bool malformed = false}) {
    final request =
        <String, Object?>{
              ...mount.component.transport.eventRequest,
              if (malformed) 'foreignOwnField': true,
            }.jsify()!
            as JSObject;
    final exchange = _Exchange(request: request, response: null, error: null);
    _eventsSent++;
    mount.witness.frame.node.dispatchEvent(
      web.CustomEvent(
        kDocsFrameContextCompanionEvent,
        web.CustomEventInit(detail: exchange),
      ),
    );
    return exchange;
  }

  Future<_Packet> _finish(_Exchange exchange) =>
      _complete(exchange, onLiteral: _rawPackets.add);

  Future<_Packet> _healthy(_Mount mount) async {
    mount.requireHealthyFrame();
    final packet = await _finish(_send(mount));
    _require(packet.error == null && packet.reply != null, 'Healthy reply.');
    _require(_current(packet), 'Healthy actual client validator.');
    return packet;
  }
}

final class _Mount {
  _Mount._(
    this.binding,
    this.stage,
    this.component,
    this.state,
    this.frameElement,
    this.witness,
  );

  factory _Mount.capture(AppBinding binding) {
    final root = binding.rootElement;
    _require(root != null, 'Actual returned AppBinding root required.');
    final clients = <StatefulElement>[];
    void visit(Element element) {
      if (element.component is ClientDocsMeasurementFrameContext) {
        if (element is! StatefulElement) {
          throw StateError('Public StatefulElement required.');
        }
        clients.add(element);
      }
      element.visitChildren(visit);
    }

    visit(root!);
    _require(clients.length == 1, 'Exactly one actual typed client owner.');
    final stage = clients.single;
    final component = stage.component as ClientDocsMeasurementFrameContext;
    final frames = <Element>[];
    void visitFrame(Element element) {
      final declaration = element.component;
      if (declaration is WebDocsMeasurementFrame &&
          identical(declaration.input, component.input)) {
        frames.add(element);
      }
      element.visitChildren(visitFrame);
    }

    stage.visitChildren(visitFrame);
    _require(frames.length == 1, 'Exactly one retained-input frame child.');
    final frame = frames.single;
    return _Mount._(
      binding,
      stage,
      component,
      stage.state,
      frame,
      WebDocsMeasurementFrameWitness.bind(
        input: component.input,
        frameElement: frame,
      ),
    );
  }

  final AppBinding binding;
  final StatefulElement stage;
  final ClientDocsMeasurementFrameContext component;
  final Object state;
  final Element frameElement;
  final WebDocsMeasurementFrameWitness witness;

  void requireRetainedPublicIdentities() {
    final current = _Mount.capture(binding);
    _require(
      identical(current.stage, stage) &&
          identical(current.state, state) &&
          identical(current.component, component) &&
          identical(current.component.input, component.input) &&
          identical(current.frameElement, frameElement) &&
          identical(current.witness.frame.node, witness.frame.node) &&
          identical(
            current.component.input.originalReturn,
            component.input.originalReturn,
          ),
      'Actual public State/element/input/frame/return must be retained.',
    );
    _require(
      component.input.normalSelectionFactoryCalls == 1,
      'Original normal factory remains one call.',
    );
  }

  void requireHealthyFrame() {
    requireRetainedPublicIdentities();
    witness.requireCurrent();
  }

  Map<String, Object?> publicFacts() {
    requireRetainedPublicIdentities();
    final transport = component.transport;
    return {
      'samePublicState': true,
      'sameClientElement': true,
      'sameComponentInput': true,
      'sameFrameElement': true,
      'sameFrameNode': true,
      'sameOriginalNormalReturn': true,
      'normalSelectionFactoryCalls':
          component.input.normalSelectionFactoryCalls,
      'manifestEntries': transport.entries.length,
      'selectedOriginalKey': transport.request.key,
      'literalWholeInputs': {
        for (final item in transport.literalBytes.entries)
          item.key: {
            'bytes': item.value.length,
            'sha256': docsSurfaceBytesSha256(item.value),
          },
      },
      'sourceAuthenticated': false,
      'pairEligible': false,
    };
  }
}

final class _Packet {
  _Packet(
    this.literal,
    this.reply,
    this.error,
    this.sourceLiteral,
    this.auditLiteral,
  );

  final String literal;
  final _Reply? reply;
  final String? error;
  final String? sourceLiteral;
  final String? auditLiteral;
}

Future<_Packet> _complete(
  _Exchange exchange, {
  required void Function(String) onLiteral,
}) async {
  final clock = Stopwatch()..start();
  while (exchange.response == null && exchange.error == null) {
    final remaining = _kDeadline - clock.elapsed;
    if (remaining <= Duration.zero) {
      throw TimeoutException('Actual runtime exchange did not complete.');
    }
    await _nextFrame().timeout(remaining);
  }
  final object = exchange.response;
  final reply = object == null ? null : _Reply(object);
  // Acquire BOTH records and the concurrent error in this one synchronous
  // stringify BEFORE any error handling, parser or live validator invocation.
  final literal = _stringify(
    _Snapshot(
      schemaVersion: 1,
      sourceRecord: reply?.sourceRecord,
      audit: reply?.audit,
      error: exchange.error,
    ),
  );
  onLiteral(literal);
  // These additional immutable byte strings are retained in the same turn,
  // after the combined snapshot and before any parser/error/validator call.
  final sourceLiteral = reply == null ? null : _stringify(reply.sourceRecord);
  final auditLiteral = reply == null ? null : _stringify(reply.audit);
  final decoded = (jsonDecode(literal) as Map).cast<String, Object?>();
  if (reply != null) {
    final source = (decoded['sourceRecord']! as Map).cast<String, Object?>();
    final audit = (decoded['audit']! as Map).cast<String, Object?>();
    final observation = (source['observation']! as Map).cast<String, Object?>();
    final sourceFields = observation['fields']! as List;
    final auditFields = audit['fields']! as List;
    _require(sourceFields.length == 17, 'All17 source rows.');
    _require(auditFields.length == 17, 'All17 audit rows.');
    for (var index = 0; index < 17; index++) {
      final field = (auditFields[index] as Map).cast<String, Object?>();
      final sourceField = (sourceFields[index] as Map).cast<String, Object?>();
      final reference = (field['sourceObservationReference']! as Map)
          .cast<String, Object?>();
      _require(field['field'] == sourceField['field'], 'Original field order.');
      _require(
        field['sourceStatus'] == sourceField['status'],
        'Actual source field status retained.',
      );
      _require(
        reference['pointer'] == '/observation/fields/$index' &&
            reference['recordValueSha256'] == audit['sourceRecordValueSha256'],
        'Actual source reference retained.',
      );
      _require(
        field['sourceAuthenticated'] == false && field['pairEligible'] == false,
        'Unpaired field gates remain false.',
      );
    }
    final local = (observation['localEvidence']! as Map)
        .cast<String, Object?>();
    _require(
      local['frameId'] == null && local['sourceProofId'] == null,
      'No invented frame/source proof IDs.',
    );
    _require(audit['sourceAuthenticated'] == false, 'No source auth claim.');
    _require(audit['pairEligible'] == false, 'No pair claim.');
  }
  return _Packet(
    literal,
    reply,
    decoded['error'] as String?,
    sourceLiteral,
    auditLiteral,
  );
}

void _expectError(_Packet packet, String expected, {bool absentReply = false}) {
  _require(packet.error == expected, 'Exact declared source/protocol error.');
  if (absentReply) _require(packet.reply == null, 'No accepted new reply.');
}

bool _current(_Packet packet) {
  final reply = packet.reply;
  _require(reply != null, 'Actual retained validator required.');
  final value = reply!.validateCurrentRead.callAsFunction();
  _require(
    value != null && value.isA<JSBoolean>(),
    'Boolean validator result.',
  );
  return (value! as JSBoolean).toDart;
}

Map<String, Object?> _sameHistory(_Packet original, _Packet current) {
  final before = original.reply;
  final after = current.reply;
  _require(
    before != null && after != null,
    'Both historical replies required.',
  );
  final sameSource = identical(before!.sourceRecord, after!.sourceRecord);
  final sameAudit = identical(before.audit, after.audit);
  final sameValidator = identical(
    before.validateCurrentRead,
    after.validateCurrentRead,
  );
  // Compare the actual immutable JS JSON byte strings captured at each read.
  final sourceBytesEqual = original.sourceLiteral == current.sourceLiteral;
  final auditBytesEqual = original.auditLiteral == current.auditLiteral;
  _require(
    sameSource &&
        sameAudit &&
        sameValidator &&
        sourceBytesEqual &&
        auditBytesEqual,
    'Exact historical cache retained.',
  );
  return {
    'sameSourceObject': sameSource,
    'sameAuditObject': sameAudit,
    'sameValidatorObject': sameValidator,
    'sourceBytesEqual': sourceBytesEqual,
    'auditBytesEqual': auditBytesEqual,
  };
}

void _requirePending(_Exchange exchange) {
  _require(
    exchange.response == null && exchange.error == null,
    'Setup must reach an actual pending initial exchange.',
  );
}

Future<void> _rebuild(_Mount mount) async {
  final frame = Completer<void>();
  mount.binding.addPostFrameCallback(frame.complete);
  mount.stage.markNeedsBuild();
  await frame.future.timeout(_kDeadline);
  mount.requireRetainedPublicIdentities();
}

Future<void> _nextFrame() {
  final done = Completer<void>();
  web.window.requestAnimationFrame(((JSNumber _) => done.complete()).toJS);
  return done.future;
}

void _require(bool condition, String reason) {
  if (!condition) throw StateError('Runtime fixture setup/assertion: $reason');
}

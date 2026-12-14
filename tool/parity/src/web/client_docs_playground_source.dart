import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show div;

import '../model/box_observation_source_spec.dart';
import '../model/docs_scene_frame_context.dart';
import '../model/docs_surface_capture_request.dart';
import '../model/docs_surface_context_audit.dart';
import 'client_box_source_protocol.dart';
import 'current_client_box_source.dart';
import 'docs_capture_context.dart';
import 'docs_capture_sample.dart';
import 'docs_capture_surface.dart';
import 'docs_context_request_head.dart';
import 'docs_playground_current_route.dart';
import 'docs_surface_request_head.dart';

@JS('location.href')
external String get _currentURL;
@JS('globalThis')
external JSObject get _global;

JSAny? _surfaceHead() =>
    _global.getProperty<JSAny?>(kDocsSurfaceHeadRequest.toJS);
JSAny? _contextHead() =>
    _global.getProperty<JSAny?>(kDocsContextHeadRequest.toJS);

extension type _Exchange(JSObject _) implements JSObject {
  external JSAny? get request;
  external JSObject? get response;
  external set response(JSObject? value);
  external String? get error;
  external set error(String? value);
  external JSAny? get docsSurfaceRequest;
  external JSObject? get docsSurfaceResponse;
  external set docsSurfaceResponse(JSObject? value);
  external JSAny? get docsContextAuditRequest;
  external JSObject? get docsContextAuditResponse;
  external set docsContextAuditResponse(JSObject? value);
}
extension type _ContextReply._(JSObject _) implements JSObject {
  external factory _ContextReply({
    required int schemaVersion,
    required String requestValueSha256,
    required JSObject? facts,
    required String? reason,
    required JSFunction validateCurrentAudit,
  });
}
extension type _SurfaceReply._(JSObject _) implements JSObject {
  external factory _SurfaceReply({
    required JSObject record,
    required JSFunction validateCurrentSample,
  });
}
extension type _Event(JSObject _) implements JSObject {
  external JSAny? get target;
  external JSObject? get detail;
}
extension type _Reply._(JSObject _) implements JSObject {
  external factory _Reply({
    required JSObject receipt,
    required JSAny capture,
    required JSAny registryRoot,
    required JSAny stageOwner,
    required JSArray<JSAny?> ownedNodes,
    required JSFunction validateCurrentBinding,
  });
  external JSObject get receipt;
  external JSAny get capture;
  external JSAny get registryRoot;
  external JSAny get stageOwner;
  external JSArray<JSAny?> get ownedNodes;
  external JSFunction get validateCurrentBinding;
}

/// Current public normal factory operation. A source descriptor is a request,
/// not ownership evidence; only the mounted route can produce a live reply.
class ClientDocsPlaygroundSource implements CurrentDocumentationClientSource {
  ClientDocsPlaygroundSource._(
    this.config,
    this.descriptor,
    this._surfaceHeadIdentity,
    this._surfaceDeclaration,
    this._contextHeadIdentity,
    this._contextDeclaration,
    this._contextSetupError,
  ) : _configBytes = jsonEncode(config),
      _descriptorBytes = jsonEncode(descriptor),
      _surfaceBytes = jsonEncode(_surfaceDeclaration),
      _contextBytes = jsonEncode(_contextDeclaration);

  static ClientDocsPlaygroundSource? fromConfig(Map<String, Object?> config) {
    final value = config['currentClientBoxSource'];
    if (value == null) return null;
    final scene = config['scene'];
    final playgroundScene = scene is Map && scene['tag'] == 'Playground';
    if (value is! Map) {
      if (playgroundScene) {
        throw StateError('CLIENT_PLAYGROUND_CLOSED_CONFIG_REQUIRED');
      }
      return null;
    }
    final source = value['source'];
    const expected = BoxObservationSourceSpec.docsPlayground;
    final claims =
        playgroundScene ||
        value['kind'] == kClientDocsPlaygroundSourceKind ||
        source is Map &&
            [
              'logicalUnitId',
              'nativeAdapterId',
              'webAdapterId',
            ].any((k) => source[k] == expected.toJson()[k]);
    if (!claims) return null;
    final descriptor = <String, Object?>{
      'kind': kClientDocsPlaygroundSourceKind,
      'entryKey': config['key'],
      'source': expected.toJson(),
      'renderPhase': kClientBoxSourcePhase,
    };
    final component = config['component'];
    final reference = config['variant'];
    final key = config['key'];
    final hasSceneFrameContext = config.containsKey('sceneFrameContext');
    final styles = coui.CoreSurfaceStyleId.values
        .map((s) => RegExp.escape(s.name))
        .join('|');
    if (component is! String ||
        component.isEmpty ||
        reference is! String ||
        !RegExp(r'^docs-v2-[0-9a-f]{32}$').hasMatch(reference) ||
        key is! String ||
        !RegExp(
          '^${RegExp.escape(component)}-'
          '${RegExp.escape(reference)}-(light|dark)-($styles)\$',
        ).hasMatch(key) ||
        config['width'] is! int ||
        config['scene'] is! Map ||
        (config['scene']! as Map)['tag'] != 'Playground' ||
        config.length != (hasSceneFrameContext ? 7 : 6) ||
        (hasSceneFrameContext &&
            config['sceneFrameContext'] != DocsSceneFrameContextProfile.name) ||
        !const [
          'key',
          'component',
          'variant',
          'width',
          'scene',
          'currentClientBoxSource',
        ].every(config.containsKey) ||
        jsonEncode(value) != jsonEncode(descriptor)) {
      throw StateError('CLIENT_PLAYGROUND_CLOSED_CONFIG_REQUIRED');
    }
    final head = _surfaceHead();
    final headValue = head.dartify();
    Map<String, Object?>? declaration;
    if (head != null) {
      final envelope = headValue;
      if (envelope is! Map ||
          envelope.length != 4 ||
          !const [
            'schemaVersion',
            'request',
            'manifestSha256',
            'authority',
          ].every(envelope.containsKey) ||
          envelope['schemaVersion'] is! int ||
          envelope['schemaVersion'] != 1 ||
          envelope['manifestSha256'] is! String ||
          envelope['authority'] is! Map) {
        throw StateError('DOCS_SURFACE_CLOSED_REQUEST_REQUIRED');
      }
      final request = DocsSurfaceCaptureRequest.fromJson(envelope['request']);
      if (request.key != key ||
          request.descriptor['component'] != component ||
          request.descriptor['variant'] != reference) {
        throw StateError('DOCS_SURFACE_RUNTIME_DESCRIPTOR_CHANGED');
      }
      declaration = envelope.cast<String, Object?>();
    }
    // No new global getter is used by the legacy/no-surface path.
    JSAny? contextHead;
    Map<String, Object?>? contextDeclaration;
    String? contextSetupError;
    if (declaration != null) {
      try {
        contextHead = _contextHead();
        if (contextHead != null) {
          final value = contextHead.dartify();
          final request = DocsSurfaceCaptureRequest.fromJson(
            declaration['request'],
          );
          if (value is! Map ||
              value.length != 2 ||
              !const [
                'schemaVersion',
                'requestValueSha256',
              ].every(value.containsKey) ||
              value['schemaVersion'] is! int ||
              value['schemaVersion'] != 1 ||
              value['requestValueSha256'] != request.sha256) {
            throw StateError('DOCS_CONTEXT_CLOSED_REQUEST_REQUIRED');
          }
          contextDeclaration = value.cast<String, Object?>();
        }
      } on Object catch (error) {
        contextSetupError = _contextFailureReason(error);
      }
    }
    return ClientDocsPlaygroundSource._(
      config,
      Map.unmodifiable(descriptor),
      head,
      declaration,
      contextHead,
      contextDeclaration,
      contextSetupError,
    );
  }

  final Map<String, Object?> config;
  final Map<String, Object?> descriptor;
  final String _configBytes;
  final String _descriptorBytes;
  final JSAny? _surfaceHeadIdentity;
  final Map<String, Object?>? _surfaceDeclaration;
  final String _surfaceBytes;
  final JSAny? _contextHeadIdentity;
  final Map<String, Object?>? _contextDeclaration;
  final String _contextBytes;
  final String? _contextSetupError;
  RecordedDocsPlaygroundInput? _pending;
  RecordedDocsPlaygroundInput? _input;
  int _generation = 0;
  bool _disposed = false;
  void Function()? _remove;

  /// Only the trusted tool builder passes these already-created returns.
  /// No public docs/component API, resolver or factory is called here.
  @override
  void recordDocumentationBuild({
    required DocsScene scene,
    required Component content,
    required div host,
    required div capture,
  }) {
    if (_disposed ||
        jsonEncode(config) != _configBytes ||
        !identical(_surfaceHead(), _surfaceHeadIdentity) ||
        jsonEncode(_surfaceHead().dartify()) != _surfaceBytes ||
        scene.tag != 'Playground' ||
        scene.reference != config['variant'] ||
        jsonEncode(scene.toJson()) != jsonEncode(config['scene'])) {
      throw StateError('CLIENT_PLAYGROUND_ORIGINAL_SCENE_CHANGED');
    }
    _pending = RecordedDocsPlaygroundInput(
      scene: scene,
      content: content,
      host: host,
      capture: capture,
    );
  }

  @override
  void recordBuild(Component registryResult, div capture) {
    final pending = _pending;
    if (_disposed ||
        pending == null ||
        !identical(pending.host, registryResult) ||
        !identical(pending.capture, capture) ||
        capture.attributes?['data-parity-key'] != descriptor['entryKey'] ||
        capture.attributes?['data-parity-client-key'] !=
            descriptor['entryKey']) {
      throw StateError('CLIENT_PLAYGROUND_SAME_NORMAL_RETURN_REQUIRED');
    }
    _remove?.call();
    _remove = null;
    _generation++;
    _input = pending;
    _pending = null;
  }

  PlaygroundCurrentRoute _read(Element root) {
    final input = _input;
    if (_disposed ||
        input == null ||
        !identical(_surfaceHead(), _surfaceHeadIdentity) ||
        jsonEncode(_surfaceHead().dartify()) != _surfaceBytes ||
        jsonEncode(config) != _configBytes ||
        jsonEncode(config['currentClientBoxSource']) != _descriptorBytes) {
      throw StateError('CLIENT_PLAYGROUND_FROZEN_INPUT_CHANGED');
    }
    return input.read(root);
  }

  bool _contextHeadCurrent() =>
      _contextDeclaration == null ||
      (identical(_contextHead(), _contextHeadIdentity) &&
          jsonEncode(_contextHead().dartify()) == _contextBytes);

  @override
  void arm(Element root, {required bool Function() isMounted}) {
    if (_disposed || !isMounted()) return;
    final generation = _generation;
    final initial = _read(root);
    final node = initial.capture.node;
    final url = _currentURL;
    _remove?.call();
    _Reply? cached;
    _SurfaceReply? surfaceReply;
    _ContextReply? contextReply;
    WebDocsSurfaceSample? surfaceSample;
    String? surfaceRecordBytes;
    JSObject? surfaceRecord;
    JSAny? requestIdentity;
    bool Function()? cachedValidation;
    late final JSFunction listener;
    void remove() =>
        node.removeEventListener(kClientDocsPlaygroundSourceEvent, listener);
    listener = ((JSObject rawEvent) {
      final event = _Event(rawEvent);
      final detail = _Event(rawEvent).detail;
      if (detail == null) return;
      final exchange = _Exchange(detail);
      try {
        if (_disposed ||
            !isMounted() ||
            generation != _generation ||
            _currentURL != url ||
            !identical(event.target, node) ||
            jsonEncode(exchange.request.dartify()) != _descriptorBytes) {
          throw StateError('CLIENT_PLAYGROUND_CURRENT_REQUEST_CHANGED');
        }
        var contextRequestError = _contextSetupError;
        if (contextRequestError == null && _contextHeadIdentity != null) {
          try {
            if (_contextDeclaration == null ||
                !_contextHeadCurrent() ||
                jsonEncode(exchange.docsContextAuditRequest.dartify()) !=
                    _contextBytes) {
              contextRequestError = 'DOCS_CONTEXT_CURRENT_REQUEST_CHANGED';
            }
          } on Object catch (error) {
            contextRequestError = _contextFailureReason(error);
          }
        }
        if (cached != null) {
          if (!identical(requestIdentity, exchange.request) ||
              cachedValidation?.call() != true) {
            throw StateError('CLIENT_PLAYGROUND_FIRST_BINDING_CHANGED');
          }
          exchange.response = cached;
          if (surfaceReply != null) {
            surfaceSample!.requireCurrent();
            exchange.docsSurfaceResponse = surfaceReply;
          }
          if (contextReply != null) {
            exchange.docsContextAuditResponse = contextReply;
          }
          return;
        }
        final before = _read(root);
        final after = _read(root);
        // Independent FoldScopeHost updates may precede the first request.
        // Its current scope/layout identities join the frozen full route here;
        // original declarations, topology and other inputs remain held at arm.
        if (!_same(initial.armHeld, before.armHeld) ||
            !identical(initial.capture, before.capture) ||
            !identical(initial.registry, before.registry) ||
            !identical(initial.stage, before.stage) ||
            !_same(initial.owned, before.owned) ||
            jsonEncode(initial.parameters) != jsonEncode(before.parameters) ||
            jsonEncode(initial.raw) != jsonEncode(before.raw)) {
          throw StateError(
            'CLIENT_PLAYGROUND_ARMED_ROUTE_CHANGED '
            '${jsonEncode(_armedRouteDiagnostic(initial, before))}',
          );
        }
        if (!_same(before.held, after.held) ||
            jsonEncode(before.parameters) != jsonEncode(after.parameters) ||
            jsonEncode(before.raw) != jsonEncode(after.raw)) {
          throw StateError('CLIENT_PLAYGROUND_CHANGED_DURING_EXCHANGE');
        }
        JSObject? receiptIdentity;
        JSArray<JSAny?>? nodeIdentity;
        JSFunction? validatorIdentity;
        bool validate(JSObject observedReply) {
          try {
            if (_disposed ||
                !isMounted() ||
                generation != _generation ||
                _currentURL != url ||
                !identical(observedReply, cached) ||
                !identical(cached?.receipt, receiptIdentity) ||
                !identical(cached?.ownedNodes, nodeIdentity) ||
                nodeIdentity == null ||
                nodeIdentity.length != before.owned.length ||
                before.owned.indexed.any(
                  (pair) => !identical(nodeIdentity![pair.$1], pair.$2.node),
                ) ||
                !identical(cached?.validateCurrentBinding, validatorIdentity) ||
                !identical(cached?.capture, before.capture.node) ||
                !identical(cached?.registryRoot, before.registry.node) ||
                !identical(cached?.stageOwner, before.stage.node)) {
              _validationFailureInfo('original-reply-or-generation-changed');
              return false;
            }
            final currentRoute = _read(root);
            final current =
                _same(before.held, currentRoute.held) &&
                jsonEncode(before.parameters) ==
                    jsonEncode(currentRoute.parameters) &&
                jsonEncode(before.raw) == jsonEncode(currentRoute.raw);
            if (!current) {
              _validationFailureInfo(
                'current-route-held-parameters-or-raw-changed',
                before: before,
                current: currentRoute,
              );
            }
            return current;
          } on Object catch (error) {
            _validationFailureInfo('current-route-read-failed', error: error);
            return false;
          }
        }

        final receipt = {
          ...descriptor,
          'currentRaw': before.raw,
          'completeRawSlotCount': before.owned.length,
          'rawOrderFromPublicProducerLists': true,
          'harnessURL': url,
        };
        requestIdentity = exchange.request;
        receiptIdentity = receipt.jsify()! as JSObject;
        nodeIdentity = <JSAny?>[
          for (final item in before.owned) item.node,
        ].toJS;
        validatorIdentity = validate.toJS;
        cached = _Reply(
          receipt: receiptIdentity,
          capture: before.capture.node,
          registryRoot: before.registry.node,
          stageOwner: before.stage.node,
          ownedNodes: nodeIdentity,
          validateCurrentBinding: validatorIdentity,
        );
        cachedValidation = () => cached != null && validate(cached!);
        final surfaceEnvelope = _surfaceDeclaration;
        if (surfaceEnvelope != null) {
          final envelope = (surfaceEnvelope as Map).cast<String, Object?>();
          final request = DocsSurfaceCaptureRequest.fromJson(
            envelope['request'],
          );
          if (jsonEncode(exchange.docsSurfaceRequest.dartify()) !=
              jsonEncode(request.toJson())) {
            throw StateError('DOCS_SURFACE_CURRENT_REQUEST_CHANGED');
          }
          final input = _input!;
          final contract = request.requireScene(
            scene: input.scene,
            authority: (envelope['authority']! as Map).cast<String, String>(),
            manifestSha256: envelope['manifestSha256']! as String,
          );
          final WebDocsSurfaceSample sample;
          final Map<String, Object?> roles;
          if (contract.supportsButtonPlayground) {
            final surface = WebDocsCaptureSurface.bind(
              contract: contract,
              input: input,
              captureElement: root,
            );
            sample = WebDocsCaptureSample.read(surface);
            roles = {
              'ownerRole': 'Button production owner',
              'rootTag': surface.geometry.node.localName,
              'textTag': surface.text.node.localName,
              'label': (surface.button.child as coui.Text).data,
            };
          } else {
            final surface = WebDocsPropsSurface.bind(
              contract: contract,
              input: input,
              captureElement: root,
            );
            sample = WebDocsPropsSample.read(surface);
            roles = {
              'ownerRole': surface.ownerRole,
              'rootTag': surface.geometry.node.localName,
              'textTag': surface.text?.node.localName,
              'paintTag': surface.paint?.node.localName,
              'label': surface.primaryText,
              'separateBorderPaint': surface.hasSeparateBorderPaint,
            };
          }
          final record = request.sampled(
            platform: 'web',
            values: sample.values,
            unproved: sample.unproved,
            raw: sample.raw,
            actualPhase: kClientBoxSourcePhase,
            ownerEvidence: {
              'runtimeGeneration': generation,
              'harnessURL': url,
              'sceneValueAuthority': envelope['authority'],
              ...roles,
            },
          );
          sample.requireCurrent();
          surfaceSample = sample;
          surfaceRecordBytes = jsonEncode(record.toJson());
          surfaceRecord = record.toJson().jsify()! as JSObject;
          bool validateSurface() {
            try {
              sample.requireCurrent();
              return cachedValidation!() &&
                  jsonEncode(surfaceRecord!.dartify()) == surfaceRecordBytes;
            } on Object {
              return false;
            }
          }

          surfaceReply = _SurfaceReply(
            record: surfaceRecord!,
            validateCurrentSample: validateSurface.toJS,
          );
          if (!validateSurface()) {
            throw StateError('DOCS_SURFACE_CHANGED_DURING_READ');
          }
          exchange.docsSurfaceResponse = surfaceReply;
          if (_contextHeadIdentity != null || _contextSetupError != null) {
            WebDocsCaptureContext? context;
            DocsSurfaceContextFacts? facts;
            var contextError = contextRequestError;
            if (contextError == null) {
              try {
                if (sample is! WebDocsCaptureSample) {
                  throw StateError('DOCS_CONTEXT_BUTTON_RECIPE_REQUIRED');
                }
                context = WebDocsCaptureContext.read(
                  sample: sample,
                  observerGeneration: generation,
                  isObserverGenerationCurrent: () =>
                      !_disposed &&
                      isMounted() &&
                      generation == _generation &&
                      _currentURL == url,
                );
                facts = DocsSurfaceContextFacts(
                  platform: 'web',
                  origin: 'Normal Button first synchronous client exchange.',
                  facts: context.raw,
                  checkpoint: context.checkpoint,
                  limitations: WebDocsCaptureContext.limitations,
                );
              } on Object catch (error) {
                contextError = _contextFailureReason(error);
                context = null;
                facts = null;
              }
            }
            final factsBytes = jsonEncode(facts?.toJson());
            final factsObject = facts?.toJson().jsify() as JSObject?;
            final retainedContext = context;
            bool validateContext() {
              try {
                retainedContext?.requireCurrent();
                return validateSurface() &&
                    (retainedContext == null || _contextHeadCurrent()) &&
                    jsonEncode(factsObject.dartify()) == factsBytes;
              } on Object {
                return false;
              }
            }

            contextReply = _ContextReply(
              schemaVersion: 1,
              requestValueSha256: request.sha256,
              facts: factsObject,
              reason: contextError,
              validateCurrentAudit: validateContext.toJS,
            );
            exchange.docsContextAuditResponse = contextReply;
          }
        } else if (exchange.docsSurfaceRequest != null) {
          throw StateError('DOCS_SURFACE_UNDECLARED_REQUEST');
        }
        exchange.response = cached;
        // Both samplers share this exact first reply in one synchronous task.
        scheduleMicrotask(() {
          remove();
          if (identical(_remove, remove)) _remove = null;
        });
      } on Object catch (error) {
        exchange.error = '$error';
      }
    }).toJS;
    _remove = remove;
    node.addEventListener(kClientDocsPlaygroundSourceEvent, listener);
  }

  @override
  void dispose() {
    _remove?.call();
    _remove = null;
    _disposed = true;
    _generation++;
    _pending = null;
    _input = null;
  }
}

bool _same(List<Object?> a, List<Object?> b) =>
    a.length == b.length && a.indexed.every((p) => identical(p.$2, b[p.$1]));

// Failure-only, best-effort information from the original validation attempt.
// No source getter or additional route read is introduced by this logger.
void _validationFailureInfo(
  String reason, {
  PlaygroundCurrentRoute? before,
  PlaygroundCurrentRoute? current,
  Object? error,
}) {
  try {
    final message = jsonEncode({
      'kind': 'PLAYGROUND_VALIDATION_FAILURE',
      'reason': reason,
      if (before != null && current != null)
        'diagnostic': _armedRouteDiagnostic(before, current),
      if (error != null) 'error': '$error',
    });
    _global
        .getProperty<JSObject>('console'.toJS)
        .callMethod<JSAny?>('info'.toJS, message.toJS);
  } on Object {
    // Diagnostics can never turn the original false result into an exception.
    return;
  }
}

// Failure-only details from the two already-read snapshots. Do not inspect
// components, mounted routes or DOM again while reporting the original guard.
Map<String, Object?> _armedRouteDiagnostic(
  PlaygroundCurrentRoute initial,
  PlaygroundCurrentRoute before,
) => {
  'heldInitialLength': initial.held.length,
  'heldBeforeLength': before.held.length,
  'heldChangedIndices': _changedIdentityIndices(initial.held, before.held),
  'armHeldInitialLength': initial.armHeld.length,
  'armHeldBeforeLength': before.armHeld.length,
  'armHeldChangedIndices': _changedIdentityIndices(
    initial.armHeld,
    before.armHeld,
  ),
  'sameCapture': identical(initial.capture, before.capture),
  'sameRegistry': identical(initial.registry, before.registry),
  'sameStage': identical(initial.stage, before.stage),
  'ownedInitialLength': initial.owned.length,
  'ownedBeforeLength': before.owned.length,
  'ownedChangedIndices': _changedIdentityIndices(initial.owned, before.owned),
  'parametersInitial': initial.parameters,
  'parametersBefore': before.parameters,
  'rawInitial': initial.raw,
  'rawBefore': before.raw,
};

List<int> _changedIdentityIndices(
  List<Object?> initial,
  List<Object?> before,
) => [
  for (var i = 0; i < initial.length || i < before.length; i++)
    if (i >= initial.length ||
        i >= before.length ||
        !identical(initial[i], before[i]))
      i,
];

// Even malformed companion metadata cannot make error formatting abort v1.
String _contextFailureReason(Object error) {
  try {
    final text = '$error';
    return text.isEmpty ? 'DOCS_CONTEXT_READ_FAILED' : text;
  } on Object {
    return 'DOCS_CONTEXT_FAILURE_REASON_UNAVAILABLE';
  }
}

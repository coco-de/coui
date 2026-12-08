import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/src/base/surface_refraction_host.dart';
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show Styles, div;
import 'package:universal_web/web.dart' as web;

import '../model/capture_surface.dart';
import '../model/docs_normal_capture_context.dart';
import '../model/docs_surface_capture_request.dart';
import '../model/docs_variant_row_surface_capture.dart';
import '../model/docs_variant_row_surface_transport.dart';
import '../source/docs_variant_row_surface.dart';
import 'capture_settling.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_context.dart';
import 'docs_variant_row_surface.dart';

const _kReadinessDeadline = Duration(seconds: 5);
typedef _ReadinessFailure = ({Object error, StackTrace stack});

@JS('Object.getOwnPropertyNames')
external JSArray<JSString> _propertyNames(JSObject object);
@JS('Object.getOwnPropertySymbols')
external JSArray<JSAny> _propertySymbols(JSObject object);

extension type _Exchange(JSObject _) implements JSObject {
  external JSAny? get request;
  external JSObject? get response;
  external set response(JSObject? value);
  external String? get error;
  external set error(String? value);
}

extension type _EventRequest(JSObject _) implements JSObject {
  external JSAny? get schemaVersion;
  external JSAny? get quantityId;
  external JSAny? get key;
  external JSAny? get bodyBookValueSha256;
  external JSAny? get bodyCaseValueSha256;
}

extension type _Reply._(JSObject _) implements JSObject {
  external factory _Reply({
    required JSObject sourceRecord,
    required JSObject audit,
    required JSFunction validateCurrentRead,
  });
  external JSObject get sourceRecord;
  external JSObject get audit;
  external JSFunction get validateCurrentRead;
}

/// Production opt-in over one original normal body; never the test dispatcher.
final class ClientDocsVariantRowSurface extends StatefulComponent {
  const ClientDocsVariantRowSurface._(this.transport, this.input, this._head);

  static ClientDocsVariantRowSurface? fromConfig(Map<String, Object?> config) {
    if (!config.containsKey('docsVariantRowSurface')) return null;
    return _decode(config, contextMode: false);
  }

  /// Explicit sibling route; the original config is not reinterpreted.
  static ClientDocsVariantRowSurface? fromContextConfig(
    Map<String, Object?> config,
  ) {
    if (!config.containsKey('docsVariantRowContext')) return null;
    return _decode(config, contextMode: true);
  }

  static ClientDocsVariantRowSurface _decode(
    Map<String, Object?> config, {
    required bool contextMode,
  }) {
    final head = _HeldBooks.read();
    final transport = contextMode
        ? DocsVariantRowSurfaceTransport.decodeContext(
            config: config,
            head: jsonDecode(head.text),
          )
        : DocsVariantRowSurfaceTransport.decode(
            config: config,
            head: jsonDecode(head.text),
          );
    if (!transport.bodyCase.supportsBody) {
      throw StateError('DOCS_VARIANT_SURFACE_UNSUPPORTED');
    }
    head.requireCurrent();
    // Exactly one real renderWebScene call, before this sole normal mount.
    final input = WebDocsVariantRowBodyInput(
      bodyCase: transport.bodyCase,
      scene: transport.bodyCase.originalScene,
    );
    return ClientDocsVariantRowSurface._(transport, input, head);
  }

  final DocsVariantRowSurfaceTransport transport;
  final WebDocsVariantRowBodyInput input;
  final _HeldBooks _head;
  DocsNormalCaptureProfile? get contextProfile => transport.contextProfile;

  @override
  State<ClientDocsVariantRowSurface> createState() => _ClientOrdinaryState();
}

final class _ClientOrdinaryState extends State<ClientDocsVariantRowSurface> {
  late final ClientDocsVariantRowSurface _owner;
  bool _built = false;
  bool _attempted = false;
  int _generation = 0;
  Object? _lifetimeFailure;
  void Function()? _remove;
  Future<_ReadinessFailure?>? _readiness;
  Object? _settlement;
  late final WebDocsVariantRowBodyWitness _body;
  WebDocsVariantRowSurfaceRead? _read;
  WebDocsVariantRowSurface? _surface;
  WebDocsNormalCaptureContext? _normalContext;
  _Reply? _cached;
  JSObject? _source;
  JSObject? _audit;
  JSFunction? _validator;
  String? _sourceBytes;
  String? _auditBytes;
  Object? _initialFailure;
  late StackTrace _initialStack;

  @override
  void initState() {
    super.initState();
    _owner = component;
  }

  void _invalidate(String message) {
    _lifetimeFailure ??= StateError(message);
    _remove?.call();
    _remove = null;
    _generation++;
  }

  @override
  Component build(BuildContext context) {
    if (_built) _invalidate('DOCS_VARIANT_SURFACE_LIFETIME_REBUILT');
    _built = true;
    final capture = div(
      [_owner.input.host],
      attributes: {
        'data-parity-key': _owner.transport.bodyCase.key,
        'data-docs-variant-row-surface-quantity':
            kDocsVariantRowSurfaceQuantity,
      },
      styles: const Styles(
        raw: {'display': 'flex', 'width': kCaptureAvailableWidthCss},
      ),
    );
    final generation = ++_generation;
    context.binding.addPostFrameCallback(() {
      if (!mounted || generation != _generation) return;
      final stage = context as Element;
      final wrapper = _single(stage);
      final output = requireWebDocsVariantRowDivOutput(wrapper, capture);
      final host = _single(output);
      if (!identical(host.component, _owner.input.host)) {
        throw StateError('DOCS_VARIANT_SURFACE_NORMAL_HOST_CHANGED');
      }
      final hostOutput = requireWebDocsVariantRowDivOutput(
        host,
        _owner.input.host,
      );
      final render = hostOutput.renderObject;
      if (render is! DomRenderElement) {
        throw StateError('DOCS_VARIANT_SURFACE_HOST_DOM_REQUIRED');
      }
      _arm(stage, wrapper, output, capture, host, render, generation);
    });
    return capture;
  }

  void _arm(
    Element stage,
    Element wrapper,
    DomElement output,
    div capture,
    Element host,
    DomRenderElement hostRender,
    int generation,
  ) {
    final owner = _owner;
    final node = hostRender.node;
    final outer = output.renderObject;
    if (outer is! DomRenderElement) {
      throw StateError('DOCS_VARIANT_SURFACE_CAPTURE_DOM_REQUIRED');
    }
    final url = web.window.location.href;
    final outerAttributes = _attributes(outer.node);
    List<Object?> edges() => [
      stage.parent,
      stage.slot,
      stage.slot.target,
      wrapper.parent,
      wrapper.slot,
      wrapper.slot.target,
      output.parent,
      output.slot,
      output.slot.target,
      output.renderObject,
      host.parent,
      host.slot,
      host.slot.target,
      hostRender.parent,
      node.parentNode,
      outer.node.parentNode,
    ];
    final heldEdges = edges();
    void requireStage() {
      if (_lifetimeFailure != null) {
        Error.throwWithStackTrace(_lifetimeFailure!, StackTrace.current);
      }
      owner._head.requireCurrent();
      owner.input.requireCurrent();
      final current = edges();
      if (!mounted ||
          !identical(component, owner) ||
          generation != _generation ||
          web.window.location.href != url ||
          !identical(_single(stage), wrapper) ||
          !identical(
            requireWebDocsVariantRowDivOutput(wrapper, capture),
            output,
          ) ||
          !identical(_single(output), host) ||
          !identical(host.component, owner.input.host) ||
          !identical(node.parentNode, outer.node) ||
          !node.isConnected ||
          _attributes(outer.node) != outerAttributes ||
          outer.node.childNodes.length != 1 ||
          !identical(outer.node.childNodes.item(0), node) ||
          current.length != heldEdges.length ||
          current.indexed.any((p) => !identical(p.$2, heldEdges[p.$1]))) {
        throw StateError('DOCS_VARIANT_SURFACE_RUNTIME_STALE');
      }
    }

    Future<void> prepare() async {
      final clock = Stopwatch()..start();
      Duration remaining() {
        final left = _kReadinessDeadline - clock.elapsed;
        if (left <= Duration.zero) {
          throw TimeoutException('DOCS_VARIANT_SURFACE_READINESS_TIMEOUT');
        }
        return left;
      }

      requireStage();
      await web.document.fonts.ready.toDart.timeout(remaining());
      requireStage();
      await _twoFrames().timeout(remaining());
      requireStage();
      while (true) {
        final checkpoint = await SurfaceRefractionHost.whenSettled(
          timeout: remaining(),
        ).timeout(remaining());
        requireStage();
        await settleFiniteCaptureAnimations(
          timeout: remaining(),
        ).timeout(remaining());
        requireStage();
        if (SurfaceRefractionHost.isCurrentSettlement(checkpoint)) {
          _settlement = checkpoint;
          return;
        }
      }
    }

    final readiness = _readiness ??= () async {
      try {
        await prepare();
        return null;
      } on Object catch (error, stack) {
        return (error: error, stack: stack);
      }
    }();
    void requireCached() {
      requireStage();
      final reply = _cached;
      final read = _read;
      final surface = _surface;
      if (reply == null || read == null || surface == null) {
        throw StateError('DOCS_VARIANT_SURFACE_INCOMPLETE_READ');
      }
      _closedJS(reply, {'sourceRecord', 'audit', 'validateCurrentRead'});
      if (!identical(reply.sourceRecord, _source) ||
          !identical(reply.audit, _audit) ||
          !identical(reply.validateCurrentRead, _validator) ||
          jsonEncode(reply.sourceRecord.dartify()) != _sourceBytes ||
          jsonEncode(reply.audit.dartify()) != _auditBytes) {
        throw StateError('DOCS_VARIANT_SURFACE_PACKET_CHANGED');
      }
      read.requireFor(surface, surface.recipe.request);
      _body.requireCurrent();
      _normalContext?.requireCurrent();
    }

    bool validate() {
      try {
        requireCached();
        return _initialFailure == null;
      } on Object {
        if (owner.contextProfile != null) {
          _invalidate('DOCS_NORMAL_CONTEXT_INVALIDATED');
        }
        return false;
      }
    }

    void retain(DocsVariantRowSurfacePacket packet) {
      if (_cached != null) {
        throw StateError('DOCS_VARIANT_SURFACE_ALREADY_RETAINED');
      }
      _source = packet.sourceRecord.toJson().jsify()! as JSObject;
      _audit = packet.audit.toJson().jsify()! as JSObject;
      _validator = validate.toJS;
      _sourceBytes = jsonEncode(_source.dartify());
      _auditBytes = jsonEncode(_audit.dartify());
      _cached = _Reply(
        sourceRecord: _source!,
        audit: _audit!,
        validateCurrentRead: _validator!,
      );
    }

    Future<void> complete(web.Event event) async {
      if (!event.isA<web.CustomEvent>()) return;
      final detail = (event as web.CustomEvent).detail;
      if (detail == null || !detail.isA<JSObject>()) return;
      final exchange = _Exchange(detail as JSObject);
      var bound = false;
      try {
        JSObject checkExchange() {
          _closedJS(exchange, {'request', 'response', 'error'});
          final value = exchange.request;
          if (!identical(event.target, node) ||
              value == null ||
              !value.isA<JSObject>() ||
              exchange.response != null ||
              exchange.error != null) {
            throw StateError('DOCS_VARIANT_SURFACE_EXCHANGE_CHANGED');
          }
          final request = value as JSObject;
          _closedJS(request, owner.transport.eventRequest.keys.toSet());
          owner.transport.requireEventRequest(_eventRequestValues(request));
          return request;
        }

        final request = checkExchange();
        final failure = await readiness;
        if (!identical(checkExchange(), request)) {
          throw StateError('DOCS_VARIANT_SURFACE_REQUEST_REPLACED');
        }
        bound = true;
        if (failure != null) {
          Error.throwWithStackTrace(failure.error, failure.stack);
        }
        requireStage();
        if (!_attempted) {
          _attempted = true;
          DocsSurfaceCaptureRecord? source;
          try {
            final checkpoint = _settlement;
            if (checkpoint == null ||
                !SurfaceRefractionHost.isCurrentSettlement(checkpoint)) {
              throw StateError('DOCS_VARIANT_SURFACE_READINESS_CHANGED');
            }
            final profile = owner.contextProfile;
            if (profile != null) {
              final declaration = output.component;
              if (declaration is! DomComponent) {
                throw StateError('DOCS_NORMAL_CONTEXT_DECLARATION_REQUIRED');
              }
              _normalContext = WebDocsNormalCaptureContext.bind(
                profile: profile,
                request: owner.transport.bodyCase.originalRequest,
                captureElement: output,
                declaration: declaration,
                hostElement: host,
              );
            }
            final body = _body = WebDocsVariantRowBodyWitness.bind(
              input: owner.input,
              hostElement: host,
            );
            final surface = _surface = WebDocsVariantRowSurface.bind(
              recipe: DocsVariantRowSurfaceRecipe(
                bodyCase: owner.transport.bodyCase,
                scene: owner.input.scene,
              ),
              body: body,
              normalHostSettlement: checkpoint,
            );
            final read = _read = surface.read(
              actualPhase: 'ordinary-runtime-after-real-normal-readiness',
            );
            source = read.record; // Retain before fallible context assembly.
            final bodyRow = body.read(
              checkpoint: {
                'ordinaryNormalHostCheckpointCurrentBeforeRead': true,
                'scope': 'ordinary-runtime-partial-not-authored-frame',
              },
            );
            final consumedContext = _normalContext?.read(
              selectedRead: read,
              checkpoint: {
                'origin': 'actual-normal-runtime-owned-context-read',
                'actualMountGeneration': generation,
                'normalHostSettlementCurrent':
                    SurfaceRefractionHost.isCurrentSettlement(checkpoint),
              },
            );
            retain((
              sourceRecord: source,
              audit: docsVariantRowSurfaceContextAudit(
                bodyCase: owner.transport.bodyCase,
                sourceRecord: source,
                bodyRow: bodyRow,
                platform: 'web',
                consumedContext: consumedContext,
              ),
            ));
          } on Object catch (error, stack) {
            _initialFailure = error;
            _initialStack = stack;
            if (source != null && _cached == null) {
              retain((
                sourceRecord: source,
                audit: docsVariantRowSurfaceContextAudit(
                  bodyCase: owner.transport.bodyCase,
                  sourceRecord: source,
                  bodyRow: null,
                  platform: 'web',
                  reason: 'Context failed after source read: $error',
                ),
              ));
            }
          }
        }
        exchange.response = _cached;
        if (_initialFailure != null) {
          Error.throwWithStackTrace(_initialFailure!, _initialStack);
        }
        requireCached();
      } on Object catch (error) {
        if (bound) exchange.response = _cached;
        exchange.error = '$error';
      }
    }

    final listener = ((web.Event event) {
      unawaited(complete(event));
    }).toJS;
    node.addEventListener(kDocsVariantRowSurfaceEvent, listener);
    _remove = () =>
        node.removeEventListener(kDocsVariantRowSurfaceEvent, listener);
  }

  @override
  void didUpdateComponent(covariant ClientDocsVariantRowSurface oldComponent) {
    super.didUpdateComponent(oldComponent);
    _invalidate('DOCS_VARIANT_SURFACE_LIFETIME_UPDATED');
  }

  @override
  void dispose() {
    _invalidate('DOCS_VARIANT_SURFACE_LIFETIME_DISPOSED');
    super.dispose();
  }
}

final class _HeldBooks {
  _HeldBooks._(
    this.element,
    this.textNode,
    this.text,
    this.document,
    this.head,
  );

  factory _HeldBooks.read() {
    final element = _oneHead();
    final text = element.textContent;
    const maximumCharacters = 64 * 1024 * 1024;
    if (text == null || text.length > maximumCharacters) {
      throw const FormatException(
        'Bounded whole ordinary-book HEAD text required.',
      );
    }
    return _HeldBooks._(
      element,
      element.childNodes.item(0)!,
      text,
      web.document,
      web.document.head,
    );
  }

  final web.Element element;
  final web.Node textNode;
  final String text;
  final web.Document document;
  final web.HTMLHeadElement? head;

  void requireCurrent() {
    final current = _oneHead();
    if (!identical(web.document, document) ||
        !identical(web.document.head, head) ||
        !identical(current, element) ||
        !identical(element.childNodes.item(0), textNode) ||
        element.textContent != text) {
      throw StateError('DOCS_VARIANT_SURFACE_RUNTIME_HEAD_CHANGED');
    }
  }
}

web.Element _oneHead() {
  final byId = web.document.querySelectorAll(
    '[id="$kDocsVariantRowSurfaceHeadId"]',
  );
  final byType = web.document.querySelectorAll(
    'script[type="$kDocsVariantRowSurfaceHeadType"]',
  );
  final element = web.document.getElementById(kDocsVariantRowSurfaceHeadId);
  if (byId.length != 1 ||
      byType.length != 1 ||
      element == null ||
      !identical(byId.item(0), element) ||
      !identical(byType.item(0), element) ||
      !identical(element.parentNode, web.document.head) ||
      !identical(element.ownerDocument, web.document) ||
      element.namespaceURI != 'http://www.w3.org/1999/xhtml' ||
      element.localName != 'script' ||
      element.attributes.length != 2 ||
      element.getAttribute('id') != kDocsVariantRowSurfaceHeadId ||
      element.getAttribute('type') != kDocsVariantRowSurfaceHeadType ||
      element.childNodes.length != 1 ||
      element.childNodes.item(0)?.nodeType != 3) {
    throw const FormatException(
      'One exact non-executable ordinary-books HEAD required.',
    );
  }
  return element;
}

Map<String, Object?> _eventRequestValues(JSObject object) {
  final request = _EventRequest(object);
  final version = request.schemaVersion;
  if (version == null || !version.isA<JSNumber>()) {
    throw const FormatException(
      'Ordinary exchange schemaVersion must be the number 1.',
    );
  }
  final number = version as JSNumber;
  if (number.toDartDouble != 1) {
    throw const FormatException(
      'Ordinary exchange schemaVersion must be the number 1.',
    );
  }
  // Copy only checked primitives. Generic dartify identity-hashes its input.
  return {
    'schemaVersion': number.toDartInt,
    'quantityId': _eventRequestString(request.quantityId),
    'key': _eventRequestString(request.key),
    'bodyBookValueSha256': _eventRequestString(
      request.bodyBookValueSha256,
    ),
    'bodyCaseValueSha256': _eventRequestString(
      request.bodyCaseValueSha256,
    ),
  };
}

String _eventRequestString(JSAny? value) {
  if (value == null || !value.isA<JSString>()) {
    throw const FormatException('Ordinary exchange string primitive required.');
  }
  return (value as JSString).toDart;
}

void _closedJS(JSObject object, Set<String> expected) {
  final names = _propertyNames(
    object,
  ).toDart.map((name) => name.toDart).toSet();
  if (_propertySymbols(object).length != 0 ||
      names.length != expected.length ||
      !names.containsAll(expected)) {
    throw const FormatException('Unknown or missing ordinary exchange fields.');
  }
}

Element _single(Element parent) {
  final children = <Element>[];
  parent.visitChildren(children.add);
  if (children.length != 1) {
    throw StateError('DOCS_VARIANT_SURFACE_RUNTIME_SINGLE_EDGE_REQUIRED');
  }
  return children.single;
}

String _attributes(web.Element element) => jsonEncode({
  for (var i = 0; i < element.attributes.length; i++)
    element.attributes.item(i)!.name: element.attributes.item(i)!.value,
});

Future<void> _twoFrames() async {
  for (var i = 0; i < 2; i++) {
    final done = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => done.complete()).toJS);
    await done.future;
  }
}

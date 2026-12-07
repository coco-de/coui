import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/src/base/surface_refraction_host.dart';
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show Styles, div;
import 'package:universal_web/web.dart' as web;

import '../model/capture_surface.dart';
import '../model/docs_measurement_frame_context_request.dart';
import '../model/docs_measurement_frame_context_transport.dart';
import '../model/docs_surface_capture_request.dart';
import 'capture_settling.dart';
import 'docs_measurement_frame.dart';
import 'docs_measurement_frame_context_read.dart';

const kDocsFrameContextCompanionEvent =
    'coui-docs-frame-context-companion-v1-read';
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
  external JSAny? get companionBookValueSha256;
  external JSAny? get companionRequestValueSha256;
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

/// A separate opt-in caller owning its own single original normal frame.
/// Existing frame/source callers and their reply grammars are not extended.
final class ClientDocsMeasurementFrameContext extends StatefulComponent {
  const ClientDocsMeasurementFrameContext._({
    required this.transport,
    required this.input,
    required _HeldBooks head,
  }) : _head = head;

  static ClientDocsMeasurementFrameContext? fromConfig(
    Map<String, Object?> config,
  ) {
    if (!config.containsKey('docsMeasurementFrameContext')) return null;
    // Closed data/config/whole-book validation happens before any factory.
    final head = _HeldBooks.read();
    final transport = DocsMeasurementFrameContextTransport.decode(
      config: config,
      head: jsonDecode(head.text),
    );
    final request = transport.request;
    if (request.unsupportedReason != null) {
      throw StateError(
        'DOCS_FRAME_CONTEXT_UNSUPPORTED: ${request.unsupportedReason}',
      );
    }
    head.requireCurrent();
    return ClientDocsMeasurementFrameContext._(
      transport: transport,
      input: WebDocsMeasurementFrameInput(
        frameCase: request.frameCase,
        scene: request.scene,
      ),
      head: head,
    );
  }

  final DocsMeasurementFrameContextTransport transport;
  final WebDocsMeasurementFrameInput input;
  final _HeldBooks _head;

  @override
  State<ClientDocsMeasurementFrameContext> createState() =>
      _ClientContextState();
}

final class _ClientContextState
    extends State<ClientDocsMeasurementFrameContext> {
  late final ClientDocsMeasurementFrameContext _owner;
  WebDocsMeasurementFrame? _frame;
  void Function()? _remove;
  int _generation = 0;
  bool _built = false;
  Object? _lifecycleFailure;
  StackTrace? _lifecycleFailureStack;

  // One attempt/readiness/cache for the whole State lifetime, not each arm.
  // These are never cleared by build/update/dispose or a later failed guard.
  Future<_ReadinessFailure?>? _readiness;
  Object? _normalSurfaceSettlement;
  bool _attempted = false;
  WebDocsMeasurementFrameContextRead? _heldRead;
  _Reply? _cached;
  JSObject? _heldSource;
  JSObject? _heldAudit;
  JSFunction? _heldValidator;
  String? _sourceBytes;
  String? _auditBytes;
  Object? _initialFailure;
  late StackTrace _initialFailureStack;

  @override
  void initState() {
    super.initState();
    _owner = component;
  }

  void _invalidate(String message) {
    _lifecycleFailure ??= StateError(message);
    _lifecycleFailureStack ??= StackTrace.current;
  }

  @override
  Component build(BuildContext context) {
    if (_built) _invalidate('DOCS_FRAME_CONTEXT_RUNTIME_LIFETIME_REBUILT');
    _built = true;
    _remove?.call();
    _remove = null;
    final frame = _frame ??= WebDocsMeasurementFrame(input: _owner.input);
    final capture = div(
      [frame],
      attributes: {
        'data-parity-key': _owner.transport.request.key,
        'data-docs-frame-context-quantity':
            DocsMeasurementFrameContextBook.quantity,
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
      final output = requireWebMeasurementDivOutput(wrapper, capture);
      final frameElement = _single(output);
      if (!identical(frameElement.component, frame)) {
        throw StateError('DOCS_FRAME_CONTEXT_RUNTIME_EDGE_CHANGED');
      }
      _arm(stage, wrapper, output, capture, frameElement, generation);
    });
    return capture;
  }

  void _arm(
    Element stage,
    Element wrapper,
    DomElement output,
    div declaration,
    Element frameElement,
    int generation,
  ) {
    final owner = _owner;
    final frameWrapper = _single(frameElement);
    final frameDeclaration = frameWrapper.component;
    if (frameDeclaration is! div || output.renderObject is! DomRenderElement) {
      throw StateError('DOCS_FRAME_CONTEXT_RUNTIME_OUTPUT_REQUIRED');
    }
    final frameOutput = requireWebMeasurementDivOutput(
      frameWrapper,
      frameDeclaration,
    );
    final frameRender = frameOutput.renderObject;
    if (frameRender is! DomRenderElement) {
      throw StateError('DOCS_FRAME_CONTEXT_RUNTIME_FRAME_REQUIRED');
    }
    final captureRender = output.renderObject as DomRenderElement;
    final captureOutputDeclaration = output.component;
    final node = frameRender.node;
    final url = web.window.location.href;
    final captureAttributes = _attributes(captureRender.node);
    final declarationValue = docsSurfaceJsonSha256(
      owner.transport.companionBook.toJson(),
    );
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
      captureRender.parent,
      captureRender.node.parentNode,
      frameElement.parent,
      frameElement.slot,
      frameElement.slot.target,
      frameWrapper.parent,
      frameWrapper.slot,
      frameWrapper.slot.target,
      frameOutput.parent,
      frameOutput.slot,
      frameOutput.slot.target,
      frameOutput.renderObject,
      frameRender.parent,
      node.parentNode,
    ];
    final heldEdges = edges();

    void requireStage() {
      if (_lifecycleFailure != null) {
        Error.throwWithStackTrace(_lifecycleFailure!, _lifecycleFailureStack!);
      }
      if (!mounted ||
          generation != _generation ||
          !identical(component, owner) ||
          !identical(stage.component, owner) ||
          web.window.location.href != url ||
          !node.isConnected) {
        throw StateError('DOCS_FRAME_CONTEXT_RUNTIME_STALE');
      }
      owner._head.requireCurrent();
      final current = edges();
      if (!identical(_single(stage), wrapper) ||
          !identical(wrapper.component, declaration) ||
          !identical(
            requireWebMeasurementDivOutput(wrapper, declaration),
            output,
          ) ||
          !identical(output.component, captureOutputDeclaration) ||
          !identical(_single(output), frameElement) ||
          !identical(frameElement.component, _frame) ||
          !identical(_single(frameElement), frameWrapper) ||
          !identical(
            requireWebMeasurementDivOutput(frameWrapper, frameDeclaration),
            frameOutput,
          ) ||
          !identical(node.parentNode, captureRender.node) ||
          _attributes(captureRender.node) != captureAttributes ||
          captureRender.node.childNodes.length != 1 ||
          !identical(captureRender.node.childNodes.item(0), node) ||
          current.length != heldEdges.length ||
          current.indexed.any((p) => !identical(p.$2, heldEdges[p.$1])) ||
          docsSurfaceJsonSha256(owner.transport.companionBook.toJson()) !=
              declarationValue) {
        throw StateError('DOCS_FRAME_CONTEXT_RUNTIME_CAPTURE_CHANGED');
      }
    }

    Future<void> prepare() async {
      final clock = Stopwatch()..start();
      Duration remaining() {
        final left = _kReadinessDeadline - clock.elapsed;
        if (left <= Duration.zero) {
          throw TimeoutException(
            'DOCS_FRAME_CONTEXT_READINESS_TIMED_OUT',
            _kReadinessDeadline,
          );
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
        // Real normal commits can start finite CSS transitions. Compose both
        // actual lifecycles before a cache exists, under the original deadline.
        await settleFiniteCaptureAnimations().timeout(remaining());
        requireStage();
        if (SurfaceRefractionHost.isCurrentSettlement(checkpoint)) {
          _normalSurfaceSettlement = checkpoint;
          return;
        }
      }
    }

    // Store readiness failure without an unhandled future when no caller reads.
    final readiness = _readiness ??= () async {
      try {
        await prepare();
        return null;
      } on Object catch (error, stack) {
        return (error: error, stack: stack);
      }
    }();
    void requireCachedRead() {
      requireStage();
      final reply = _cached;
      if (reply == null || _heldRead == null || _initialFailure != null) {
        throw StateError('DOCS_FRAME_CONTEXT_RUNTIME_INCOMPLETE_READ');
      }
      _closedJS(reply, {'sourceRecord', 'audit', 'validateCurrentRead'});
      if (!identical(reply.sourceRecord, _heldSource) ||
          !identical(reply.audit, _heldAudit) ||
          !identical(reply.validateCurrentRead, _heldValidator) ||
          jsonEncode(reply.sourceRecord.dartify()) != _sourceBytes ||
          jsonEncode(reply.audit.dartify()) != _auditBytes) {
        throw StateError('DOCS_FRAME_CONTEXT_RUNTIME_PACKET_CHANGED');
      }
      _heldRead!.requireCurrent();
    }

    bool validateCurrentRead() {
      try {
        requireCachedRead();
        return true;
      } on Object {
        return false;
      }
    }

    void retain(DocsMeasurementFrameContextRecord record) {
      if (_cached != null) {
        throw StateError('DOCS_FRAME_CONTEXT_RUNTIME_CACHE_ALREADY_RETAINED');
      }
      _heldSource = record.sourceRecord.toJson().jsify()! as JSObject;
      _heldAudit = record.audit.toJson().jsify()! as JSObject;
      // Cache the actual JS projection, not a VM numeric-spelling assumption.
      _sourceBytes = jsonEncode(_heldSource.dartify());
      _auditBytes = jsonEncode(_heldAudit.dartify());
      _heldValidator = validateCurrentRead.toJS;
      _cached = _Reply(
        sourceRecord: _heldSource!,
        audit: _heldAudit!,
        validateCurrentRead: _heldValidator!,
      );
    }

    Future<void> complete(web.Event event) async {
      if (!event.isA<web.CustomEvent>()) return;
      final detail = (event as web.CustomEvent).detail;
      if (detail == null || !detail.isA<JSObject>()) return;
      final exchange = _Exchange(detail as JSObject);
      var boundRequest = false;
      try {
        JSObject checkExchange() {
          _closedJS(exchange, {'request', 'response', 'error'});
          final request = exchange.request;
          if (exchange.response != null ||
              exchange.error != null ||
              !identical(event.target, node) ||
              request == null ||
              !request.isA<JSObject>()) {
            throw StateError('DOCS_FRAME_CONTEXT_RUNTIME_EXCHANGE_CHANGED');
          }
          final object = request as JSObject;
          _closedJS(object, {
            'schemaVersion',
            'quantityId',
            'key',
            'companionBookValueSha256',
            'companionRequestValueSha256',
          });
          owner.transport.requireEventRequest(_eventRequestValues(object));
          return object;
        }

        final originalRequest = checkExchange();
        final readinessFailure = await readiness;
        if (!identical(checkExchange(), originalRequest)) {
          throw StateError('DOCS_FRAME_CONTEXT_RUNTIME_REQUEST_REPLACED');
        }
        boundRequest = true;
        if (readinessFailure != null) {
          Error.throwWithStackTrace(
            readinessFailure.error,
            readinessFailure.stack,
          );
        }
        requireStage();
        if (!_attempted) {
          _attempted = true;
          try {
            // Readiness completed in another microtask. Revalidate immediately
            // before this sole bind; failure is retained by this one attempt.
            final checkpoint = _normalSurfaceSettlement;
            if (checkpoint == null ||
                !SurfaceRefractionHost.isCurrentSettlement(checkpoint)) {
              throw StateError('DOCS_FRAME_CONTEXT_READINESS_CHANGED');
            }
            final witness = WebDocsMeasurementFrameWitness.bind(
              input: owner.input,
              frameElement: frameElement,
            );
            _heldRead = WebDocsMeasurementFrameContextRead.read(
              request: owner.transport.request,
              witness: witness,
              actualPhase: 'runtime-after-fonts-two-frames-finite-settlement',
            );
            retain(_heldRead!.record);
          } on WebDocsMeasurementFrameContextReadFailure catch (failure) {
            _initialFailure = failure.cause;
            _initialFailureStack = failure.causeStack;
            retain(failure.record);
          } on Object catch (error, stack) {
            _initialFailure = error;
            _initialFailureStack = stack;
          }
        }
        // Historical source/audit must be visible before honoring any failure.
        // A future worker must snapshot both before checking error/validator.
        exchange.response = _cached;
        if (_initialFailure != null) {
          Error.throwWithStackTrace(_initialFailure!, _initialFailureStack);
        }
        requireCachedRead();
      } on Object catch (error) {
        if (boundRequest) exchange.response = _cached;
        exchange.error = '$error';
      }
    }

    final listener = ((web.Event event) {
      unawaited(complete(event));
    }).toJS;
    node.addEventListener(kDocsFrameContextCompanionEvent, listener);
    _remove = () =>
        node.removeEventListener(kDocsFrameContextCompanionEvent, listener);
  }

  @override
  void didUpdateComponent(
    covariant ClientDocsMeasurementFrameContext oldComponent,
  ) {
    super.didUpdateComponent(oldComponent);
    _invalidate('DOCS_FRAME_CONTEXT_RUNTIME_LIFETIME_UPDATED');
    _remove?.call();
    _remove = null;
    _generation++;
  }

  @override
  void dispose() {
    _invalidate('DOCS_FRAME_CONTEXT_RUNTIME_LIFETIME_DISPOSED');
    _remove?.call();
    _remove = null;
    _generation++;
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
    const maximumCharacters =
        3 * 4 * ((kDocsFrameContextMaximumFileBytes + 2) ~/ 3) + 256;
    if (text == null || text.length > maximumCharacters) {
      throw const FormatException(
        'Bounded whole context-book HEAD text required.',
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
      throw StateError('DOCS_FRAME_CONTEXT_RUNTIME_HEAD_CHANGED');
    }
  }
}

web.Element _oneHead() {
  final byId = web.document.querySelectorAll(
    '[id="$kDocsFrameContextBooksElementId"]',
  );
  final byType = web.document.querySelectorAll(
    'script[type="$kDocsFrameContextBooksPayloadType"]',
  );
  final element = web.document.getElementById(kDocsFrameContextBooksElementId);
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
      element.getAttribute('id') != kDocsFrameContextBooksElementId ||
      element.getAttribute('type') != kDocsFrameContextBooksPayloadType ||
      element.childNodes.length != 1 ||
      element.childNodes.item(0)?.nodeType != 3) {
    throw const FormatException(
      'One exact non-executable context-books HEAD required.',
    );
  }
  return element;
}

Map<String, Object?> _eventRequestValues(JSObject object) {
  final request = _EventRequest(object);
  final version = request.schemaVersion;
  if (version == null || !version.isA<JSNumber>()) {
    throw const FormatException(
      'Context exchange schemaVersion must be the number 1.',
    );
  }
  final number = version as JSNumber;
  if (number.toDartDouble != 1) {
    throw const FormatException(
      'Context exchange schemaVersion must be the number 1.',
    );
  }
  // Copy only checked primitives. Generic dartify identity-hashes its input.
  return {
    'schemaVersion': number.toDartInt,
    'quantityId': _eventRequestString(request.quantityId),
    'key': _eventRequestString(request.key),
    'companionBookValueSha256': _eventRequestString(
      request.companionBookValueSha256,
    ),
    'companionRequestValueSha256': _eventRequestString(
      request.companionRequestValueSha256,
    ),
  };
}

String _eventRequestString(JSAny? value) {
  if (value == null || !value.isA<JSString>()) {
    throw const FormatException('Context exchange string primitive required.');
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
    throw const FormatException('Unknown or missing context exchange fields.');
  }
}

Element _single(Element parent) {
  final children = <Element>[];
  parent.visitChildren(children.add);
  if (children.length != 1) {
    throw StateError('DOCS_FRAME_CONTEXT_RUNTIME_SINGLE_EDGE_REQUIRED');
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

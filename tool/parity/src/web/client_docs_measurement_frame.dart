import 'dart:convert';
import 'dart:js_interop';

import 'package:docs_core/internal/preview/scenes.dart';
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show Styles, div;
import 'package:universal_web/web.dart' as web;

import '../model/capture_surface.dart';
import '../model/docs_measurement_frame.dart';
import '../model/docs_surface_capture_request.dart';
import '../model/matrix_entry.dart';
import 'docs_measurement_frame.dart';

/// Separate opt-in exchange. It never serves a legacy docs-source request.
const kDocsMeasurementFrameEvent = 'coui-docs-measurement-frame-v1-read';

extension type _Exchange(JSObject _) implements JSObject {
  external JSAny? get request;
  external JSObject? get response;
  external set response(JSObject? value);
  external String? get error;
  external set error(String? value);
}

extension type _Reply._(JSObject _) implements JSObject {
  external factory _Reply({
    required JSObject row,
    required web.Element frame,
    required JSFunction validateCurrentRead,
  });
  external JSObject get row;
  external web.Element get frame;
  external JSFunction get validateCurrentRead;
}

/// Mounts one original props return in the separately declared tool frame.
final class ClientDocsMeasurementFrame extends StatefulComponent {
  const ClientDocsMeasurementFrame({required this.input, super.key});

  static ClientDocsMeasurementFrame? fromConfig(Map<String, Object?> config) {
    if (!config.containsKey('docsMeasurementFrame')) return null;
    final value = config['docsMeasurementFrame'];
    if (value is! Map ||
        value.length != 3 ||
        value['schemaVersion'] is! int ||
        value['schemaVersion'] != 1 ||
        value['book'] is! Map ||
        value['descriptor'] is! Map ||
        config['currentClientBoxSource'] != null ||
        config['width'] != kCaptureAvailableWidthPx ||
        config['scene'] is! Map) {
      throw const FormatException('Closed measurement-frame config required.');
    }
    final book = DocsMeasurementFrameBook.fromJson(value['book']);
    final rawDescriptor = (value['descriptor']! as Map).cast<String, Object?>();
    final entry = MatrixEntry.fromJson(rawDescriptor);
    final frameCase = book.caseFor(entry);
    final scene = DocsScene.fromJson((config['scene']! as Map).cast());
    if (docsSurfaceJsonSha256(rawDescriptor) !=
            docsSurfaceJsonSha256(entry.toJson()) ||
        config['key'] != entry.key ||
        config['component'] != entry.component ||
        config['variant'] != entry.variant) {
      throw const FormatException('Original frame descriptor/config changed.');
    }
    frameCase.requireScene(scene);
    return ClientDocsMeasurementFrame(
      input: WebDocsMeasurementFrameInput(frameCase: frameCase, scene: scene),
    );
  }

  final WebDocsMeasurementFrameInput input;

  @override
  State<ClientDocsMeasurementFrame> createState() => _ClientFrameState();
}

final class _ClientFrameState extends State<ClientDocsMeasurementFrame> {
  WebDocsMeasurementFrame? _frameComponent;
  void Function()? _remove;
  int _generation = 0;

  @override
  Component build(BuildContext context) {
    _remove?.call();
    _remove = null;
    final frame = _frameComponent ??= WebDocsMeasurementFrame(
      input: component.input,
    );
    final capture = div(
      [frame],
      attributes: {
        'data-parity-key': component.input.frameCase.key,
        'data-docs-measurement-quantity': DocsMeasurementFrameRecipe.quantity,
      },
      styles: const Styles(
        raw: {
          'display': 'flex',
          'width': kCaptureAvailableWidthCss,
        },
      ),
    );
    final generation = ++_generation;
    context.binding.addPostFrameCallback(() {
      if (!mounted || generation != _generation) return;
      final stageElement = context as Element;
      final captureWrapper = _single(stageElement);
      final captureElement = requireWebMeasurementDivOutput(
        captureWrapper,
        capture,
      );
      final frameElement = _single(captureElement);
      if (!identical(frameElement.component, frame)) {
        throw StateError('DOCS_MEASUREMENT_FRAME_RUNTIME_EDGE_CHANGED');
      }
      final witness = WebDocsMeasurementFrameWitness.bind(
        input: component.input,
        frameElement: frameElement,
      );
      _arm(
        witness,
        generation,
        stageElement,
        captureWrapper,
        captureElement,
        capture,
      );
    });
    return capture;
  }

  void _arm(
    WebDocsMeasurementFrameWitness witness,
    int generation,
    Element stageElement,
    Element captureWrapper,
    DomElement captureElement,
    div captureDeclaration,
  ) {
    final node = witness.frame.node;
    if (captureElement.renderObject is! DomRenderElement) {
      throw StateError('DOCS_MEASUREMENT_FRAME_RUNTIME_CAPTURE_REQUIRED');
    }
    final captureRender = captureElement.renderObject as DomRenderElement;
    final captureOutput = captureElement.component;
    final captureAttributes = _attributes(captureRender.node);
    final retainedEdges = <Object?>[
      stageElement.parent,
      stageElement.slot,
      stageElement.slot.target,
      captureWrapper.parent,
      captureWrapper.slot,
      captureWrapper.slot.target,
      captureElement.parent,
      captureElement.slot,
      captureElement.slot.target,
      captureElement.renderObject,
      captureRender.parent,
      captureRender.node.parentNode,
    ];
    final url = web.window.location.href;
    final frameCase = component.input.frameCase;
    final request = jsonEncode({
      'schemaVersion': 1,
      'quantityId': DocsMeasurementFrameRecipe.quantity,
      'key': frameCase.key,
      'caseId': frameCase.caseId,
      'caseValueSha256': frameCase.caseSha256,
    });
    _Reply? cached;
    JSObject? retainedRow;
    JSFunction? retainedValidator;
    String? rowBytes;

    void requireCurrent() {
      if (!mounted ||
          generation != _generation ||
          web.window.location.href != url ||
          !node.isConnected) {
        throw StateError('DOCS_MEASUREMENT_FRAME_RUNTIME_STALE');
      }
      final currentEdges = <Object?>[
        stageElement.parent,
        stageElement.slot,
        stageElement.slot.target,
        captureWrapper.parent,
        captureWrapper.slot,
        captureWrapper.slot.target,
        captureElement.parent,
        captureElement.slot,
        captureElement.slot.target,
        captureElement.renderObject,
        captureRender.parent,
        captureRender.node.parentNode,
      ];
      if (!identical(stageElement.component, component) ||
          !identical(_single(stageElement), captureWrapper) ||
          !identical(captureWrapper.component, captureDeclaration) ||
          !identical(_single(captureWrapper), captureElement) ||
          !identical(captureElement.component, captureOutput) ||
          !identical(_single(captureElement), witness.frameElement) ||
          !identical(node.parentNode, captureRender.node) ||
          _attributes(captureRender.node) != captureAttributes ||
          captureRender.node.childNodes.length != 1 ||
          !identical(captureRender.node.childNodes.item(0), node) ||
          currentEdges.indexed.any(
            (entry) => !identical(entry.$2, retainedEdges[entry.$1]),
          )) {
        throw StateError('DOCS_MEASUREMENT_FRAME_RUNTIME_CAPTURE_CHANGED');
      }
      if (!identical(
        requireWebMeasurementDivOutput(captureWrapper, captureDeclaration),
        captureElement,
      )) {
        throw StateError('DOCS_MEASUREMENT_FRAME_RUNTIME_FORWARDING_CHANGED');
      }
      witness.requireCurrent();
    }

    bool validateCurrentRead() {
      try {
        requireCurrent();
        return cached != null &&
            identical(cached!.row, retainedRow) &&
            identical(cached!.frame, node) &&
            identical(cached!.validateCurrentRead, retainedValidator) &&
            jsonEncode(retainedRow.dartify()) == rowBytes &&
            jsonEncode(witness.read().toJson()) == rowBytes;
      } on Object {
        return false;
      }
    }

    final listener = ((web.Event event) {
      final detail = (event as web.CustomEvent).detail;
      if (detail == null) return;
      final exchange = _Exchange(detail as JSObject);
      try {
        requireCurrent();
        if (!identical(event.target, node) ||
            jsonEncode(exchange.request.dartify()) != request) {
          throw StateError('DOCS_MEASUREMENT_FRAME_RUNTIME_REQUEST_CHANGED');
        }
        if (cached == null) {
          final row = witness.read();
          rowBytes = jsonEncode(row.toJson());
          retainedRow = row.toJson().jsify()! as JSObject;
          retainedValidator = validateCurrentRead.toJS;
          cached = _Reply(
            row: retainedRow!,
            frame: node,
            validateCurrentRead: retainedValidator!,
          );
        }
        if (!validateCurrentRead()) {
          throw StateError('DOCS_MEASUREMENT_FRAME_RUNTIME_READ_CHANGED');
        }
        exchange.response = cached;
      } on Object catch (error) {
        exchange.error = '$error';
      }
    }).toJS;
    node.addEventListener(kDocsMeasurementFrameEvent, listener);
    _remove = () =>
        node.removeEventListener(kDocsMeasurementFrameEvent, listener);
  }

  @override
  void didUpdateComponent(covariant ClientDocsMeasurementFrame oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (!identical(oldComponent.input, component.input)) {
      _remove?.call();
      _remove = null;
      _frameComponent = null;
      _generation++;
    }
  }

  @override
  void dispose() {
    _remove?.call();
    _remove = null;
    _generation++;
    super.dispose();
  }
}

Element _single(Element parent) {
  final children = <Element>[];
  parent.visitChildren(children.add);
  if (children.length != 1) {
    throw StateError('DOCS_MEASUREMENT_FRAME_RUNTIME_SINGLE_EDGE_REQUIRED');
  }
  return children.single;
}

String _attributes(web.Element element) => jsonEncode({
  for (var index = 0; index < element.attributes.length; index++)
    element.attributes.item(index)!.name: element.attributes.item(index)!.value,
});

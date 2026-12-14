import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:docs_app/src/markdown/docs_tag.dart';
import 'package:docs_app/src/markdown/docs_tag_registry.dart';
import 'package:docs_app/src/markdown/tags/docs_tags.dart';
import 'package:docs_core/internal/preview/flutter_stage.dart' show DocsStage;
import 'package:flutter/rendering.dart' as rendering;
import 'package:flutter/widgets.dart' as widgets;

import '../../../../packages/coui_flutter/test/parity/docs_root_raster_geometry.dart';
import '../../../../tool/parity/src/model/box_observation_source_spec.dart';

/// Opt-in local raster fixture, not a source, field, case or pair authenticator.
/// Preview and Anatomy are the first implemented normal documentation slice.
/// The normal app registry owns nested Markdown; no supplied builder can enter.
final class NativeDocsSceneFrameMount {
  NativeDocsSceneFrameMount({required this.originalTag}) {
    if (originalTag.runtimeType != DocsTag ||
        !const {'Preview', 'Anatomy'}.contains(originalTag.name)) {
      throw UnsupportedError('No normal scene-frame binding for this tag.');
    }
    _inputLiteral = _tagLiteral();
    _registry = buildDocsTagRegistry(onInternalLink: _ignoreInternalLink);
    final builder = _registry.builderFor(originalTag.name);
    if (builder == null) throw StateError('DOCS_SCENE_FRAME_NO_NORMAL_BUILDER');
    _builder = builder;
  }

  static const maximumWireBytes = 16777216;
  static const unproved = <String, Object?>{
    'sourceAuthenticated': false,
    'pairEligible': false,
    'sharedCaseAuthenticated': false,
    'sharedFrameProved': false,
    'constraintCorrespondenceProved': false,
    'textScaleEquivalenceProved': false,
    'cropCorrespondenceProved': false,
    'wholePaintExtentProved': false,
  };

  final DocsTag originalTag;
  final _resultKey = widgets.GlobalKey();
  final _boundaryKey = widgets.GlobalKey();
  late final String _inputLiteral;
  late final DocsTagRegistry _registry;
  late final DocsTagBuilder _builder;
  late final widgets.Widget widget = widgets.Builder(builder: _mount);
  widgets.Widget? _normalResult;
  widgets.KeyedSubtree? _keyedResult;
  _FrameBoundary? _boundary;
  _FrameSnapshot? _held;
  var _factoryCalls = 0;
  var _attempted = false;
  var _completed = false;
  var _retired = false;
  Object? _failure;
  Uint8List? _png;

  int get normalFactoryCalls => _factoryCalls;
  String get logicalUnitId => BoxObservationSourceSpec.docsStage.logicalUnitId;

  static void _ignoreInternalLink(String _) {}

  widgets.Widget _mount(widgets.BuildContext context) {
    _requireOpen();
    if (_boundary != null) return _boundary!;
    if (_factoryCalls != 0 ||
        !identical(_registry.builderFor(originalTag.name), _builder) ||
        _tagLiteral() != _inputLiteral) {
      throw StateError('DOCS_SCENE_FRAME_NORMAL_INPUT_CHANGED');
    }
    _factoryCalls++;
    final result = _builder(context, originalTag);
    if (result == null) throw StateError('DOCS_SCENE_FRAME_NO_NORMAL_RETURN');
    _normalResult = result;
    _keyedResult = widgets.KeyedSubtree(key: _resultKey, child: result);
    return _boundary = _FrameBoundary(
      key: _boundaryKey,
      child: _keyedResult!,
    );
  }

  /// Bind only after the ordinary app mount and finite readiness have completed.
  void bindCurrent() {
    _requireOpen();
    if (_held != null) throw StateError('DOCS_SCENE_FRAME_ALREADY_BOUND');
    try {
      _held = _read();
    } on Object catch (error) {
      _failure ??= error;
      _retired = true;
      rethrow;
    }
  }

  void _requireOpen() {
    if (_retired || _failure != null) {
      throw StateError('DOCS_SCENE_FRAME_RETIRED');
    }
  }

  /// Retirement is synchronous and cannot be undone by restoring equal values.
  void close() => _retired = true;

  void requireCurrent() {
    try {
      _requireOpen();
      final held = _held;
      if (held == null || !held.same(_read())) {
        throw StateError('DOCS_SCENE_FRAME_CHANGED');
      }
    } on Object catch (error) {
      _failure ??= error;
      _retired = true;
      rethrow;
    }
  }

  /// The caller uses the existing WidgetTester.runAsync image-read barrier.
  /// No pump, rebuild, layout flush, focus operation or metrics setter occurs.
  Future<NativeDocsSceneFramePng> capture() async {
    if (_attempted) throw StateError('DOCS_SCENE_FRAME_ALREADY_ATTEMPTED');
    _attempted = true;
    ui.Image? image;
    ui.Codec? codec;
    ui.FrameInfo? decoded;
    Object? primary;
    StackTrace? primaryStack;
    try {
      requireCurrent();
      final held = _held!;
      if ((held.bounds.width.ceil() * 4 + 1) * held.bounds.height.ceil() >
          maximumWireBytes) {
        throw StateError('DOCS_SCENE_FRAME_DECODED_BYTE_LIMIT');
      }
      image = await held.layer.toImage(held.bounds, pixelRatio: 1);
      requireCurrent();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('DOCS_SCENE_FRAME_PNG_ENCODE_FAILED');
      _png = Uint8List.fromList(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      requireCurrent();
      if (_png!.length > maximumWireBytes) {
        throw StateError('DOCS_SCENE_FRAME_ENCODED_BYTE_LIMIT');
      }
      codec = await ui.instantiateImageCodec(_png!);
      requireCurrent();
      decoded = await codec.getNextFrame();
      if (codec.frameCount != 1 ||
          image.width != held.bounds.width.ceil() ||
          image.height != held.bounds.height.ceil() ||
          decoded.image.width != image.width ||
          decoded.image.height != image.height) {
        throw StateError('DOCS_SCENE_FRAME_PNG_DIMENSIONS_CHANGED');
      }
      requireCurrent();
    } on Object catch (error, stack) {
      primary = error;
      primaryStack = stack;
      _failure ??= error;
      _retired = true;
    } finally {
      // A failure in one disposal cannot strand later acquired image handles.
      try {
        decoded?.image.dispose();
      } on Object catch (error, stack) {
        primary ??= error;
        primaryStack ??= stack;
      }
      try {
        codec?.dispose();
      } on Object catch (error, stack) {
        primary ??= error;
        primaryStack ??= stack;
      }
      try {
        image?.dispose();
      } on Object catch (error, stack) {
        primary ??= error;
        primaryStack ??= stack;
      }
    }
    if (primary != null) {
      _failure ??= primary;
      _retired = true;
      Error.throwWithStackTrace(primary, primaryStack!);
    }
    // Image disposal and a concurrent close must not precede healthy promotion.
    requireCurrent();
    _completed = true;
    return NativeDocsSceneFramePng._(_png!, _held!.factsLiteral);
  }

  Map<String, Object?> history() => {
    'sceneTag': originalTag.name,
    'logicalUnitId': logicalUnitId,
    'normalFactoryCalls': _factoryCalls,
    'attempted': _attempted,
    'completed': _completed,
    'retired': _retired,
    'failure': _failure?.toString(),
    'retainedPngBytes': _png?.length,
    ...unproved,
  };

  String _tagLiteral() => jsonEncode({
    'name': originalTag.name,
    'attributes': {
      for (final key in originalTag.attributes.keys.toList()..sort())
        key: originalTag.attributes[key],
    },
    'innerMarkdown': originalTag.innerMarkdown,
  });

  _FrameSnapshot _read() {
    _requireOpen();
    final keyedElement = _resultKey.currentContext;
    final boundaryElement = _boundaryKey.currentContext;
    if (_factoryCalls != 1 ||
        _tagLiteral() != _inputLiteral ||
        !identical(_registry.builderFor(originalTag.name), _builder) ||
        keyedElement is! widgets.Element ||
        boundaryElement is! widgets.Element ||
        !keyedElement.mounted ||
        !boundaryElement.mounted ||
        !identical(keyedElement.widget, _keyedResult) ||
        !identical(boundaryElement.widget, _boundary) ||
        !identical(_boundary?.child, _keyedResult) ||
        !identical(_keyedResult?.child, _normalResult)) {
      throw StateError('DOCS_SCENE_FRAME_ORIGINAL_MOUNT_REQUIRED');
    }
    final actualKeyed = _single(boundaryElement);
    final result = _single(keyedElement);
    if (!identical(actualKeyed, keyedElement) ||
        !identical(result.widget, _normalResult)) {
      throw StateError('DOCS_SCENE_FRAME_ORIGINAL_RETURN_CHANGED');
    }
    final identities = <Object>[
      _registry,
      _builder,
      originalTag,
      originalTag.attributes,
      boundaryElement,
      keyedElement,
      result,
    ];
    final widgets.Element stage;
    if (originalTag.name == 'Preview') {
      stage = result;
    } else {
      final columnElement = _single(result);
      final column = columnElement.widget;
      final items = findDocsTags(originalTag.innerMarkdown ?? '')
          .where((match) => match.tag.name == 'AnatomyItem')
          .toList(growable: false);
      if (column.runtimeType != widgets.Column || items.isEmpty) {
        throw StateError('DOCS_SCENE_FRAME_NORMAL_ANATOMY_BODY_REQUIRED');
      }
      final children = _children(columnElement);
      final declarations = (column as widgets.Column).children;
      if (children.length != items.length + 1 ||
          declarations.length != children.length ||
          children.indexed.any(
            (entry) => !identical(entry.$2.widget, declarations[entry.$1]),
          )) {
        throw StateError('DOCS_SCENE_FRAME_ANATOMY_ANNOTATIONS_CHANGED');
      }
      // The real normal body remains mounted, including every annotation row.
      for (final child in children.skip(1)) {
        if (child.widget.runtimeType != widgets.Row) {
          throw StateError('DOCS_SCENE_FRAME_ANATOMY_ROW_CHANGED');
        }
      }
      identities.addAll([columnElement, column, ...declarations, ...children]);
      stage = children.first;
    }
    final stageInput = stage.widget;
    if (stageInput.runtimeType != DocsStage) {
      throw StateError('DOCS_SCENE_FRAME_NORMAL_STAGE_REQUIRED');
    }
    final stageWidget = stageInput as DocsStage;
    if (!identical(stageWidget.attributes, originalTag.attributes) ||
        stageWidget.compact || stageWidget.flatBottom) {
      throw StateError('DOCS_SCENE_FRAME_NORMAL_STAGE_REQUIRED');
    }
    final constrainedElement = _single(stage);
    final constrained = constrainedElement.widget;
    if (constrained.runtimeType != widgets.ConstrainedBox) {
      throw StateError('DOCS_SCENE_FRAME_DECLARED_CONSTRAINT_ROUTE_CHANGED');
    }
    final constrainedInput = constrained as widgets.ConstrainedBox;
    final containerElement = _single(constrainedElement);
    if (!identical(
          containerElement.widget,
          constrainedInput.child,
        ) ||
        containerElement.widget.runtimeType != widgets.Container) {
      throw StateError('DOCS_SCENE_FRAME_DECLARED_CONTAINER_ROUTE_CHANGED');
    }
    final frame = stage.findRenderObject();
    final boundary = boundaryElement.findRenderObject();
    if (frame is! rendering.RenderConstrainedBox ||
        boundary is! _FrameRenderBoundary ||
        !frame.attached || !frame.hasSize ||
        !boundary.attached || !boundary.hasSize ||
        frame.debugNeedsLayout || frame.debugNeedsPaint ||
        boundary.debugNeedsLayout || boundary.debugNeedsPaint ||
        frame.additionalConstraints != constrainedInput.constraints) {
      throw StateError('DOCS_SCENE_FRAME_UNSETTLED_OR_CHANGED_RENDER');
    }
    _retainTree(result, identities);
    identities.addAll([stage, stageInput, frame, boundary, boundary.captureLayer]);
    final geometry = docsRootRasterGeometry(root: frame, boundary: boundary);
    final view = widgets.View.of(stage);
    final facts = {
      'sceneTag': originalTag.name,
      'logicalUnitId': logicalUnitId,
      'normalEntry': 'buildDocsTagRegistry/builderFor',
      'normalFactoryCalls': _factoryCalls,
      'originalTag': jsonDecode(_inputLiteral),
      'unitBoundsInBoundary': {
        'left': geometry.bounds.left,
        'top': geometry.bounds.top,
        'width': geometry.bounds.width,
        'height': geometry.bounds.height,
      },
      'rootToBoundaryTransform': geometry.matrix,
      'boundaryLogicalSize': _size(boundary.size),
      'rootLogicalSize': _size(frame.size),
      'rootConstraints': {
        'minWidth': _number(frame.constraints.minWidth),
        'maxWidth': _number(frame.constraints.maxWidth),
        'minHeight': _number(frame.constraints.minHeight),
        'maxHeight': _number(frame.constraints.maxHeight),
      },
      'view': {
        'physicalSize': _size(view.physicalSize),
        'devicePixelRatio': _number(view.devicePixelRatio),
      },
      'pixelRatio': 1,
      'rounding': 'ceil-width-and-height',
      'pixelWidth': geometry.bounds.width.ceil(),
      'pixelHeight': geometry.bounds.height.ceil(),
      'normalAnatomyAnnotationsRemainMounted': originalTag.name == 'Anatomy',
      'paintAndTextChannelsRead': false,
      ...unproved,
    };
    return _FrameSnapshot(
      List.unmodifiable(identities), boundary.captureLayer,
      geometry.bounds, jsonEncode(facts),
    );
  }
}

/// Retained local bytes/data only; this object has no enrollment/use method.
final class NativeDocsSceneFramePng {
  NativeDocsSceneFramePng._(Uint8List png, this._factsLiteral)
    : _png = Uint8List.fromList(png);
  final Uint8List _png;
  final String _factsLiteral;
  Uint8List get pngBytes => Uint8List.fromList(_png);
  Map<String, Object?> get facts =>
      (jsonDecode(_factsLiteral) as Map).cast<String, Object?>();
}

final class _FrameSnapshot {
  const _FrameSnapshot(this.identities, this.layer, this.bounds, this.factsLiteral);
  final List<Object> identities;
  final rendering.OffsetLayer layer;
  final ui.Rect bounds;
  final String factsLiteral;
  bool same(_FrameSnapshot other) =>
      factsLiteral == other.factsLiteral &&
      identities.length == other.identities.length &&
      identities.indexed.every(
        (entry) => identical(entry.$2, other.identities[entry.$1]),
      );
}

final class _FrameBoundary extends widgets.RepaintBoundary {
  const _FrameBoundary({required super.child, super.key});
  @override
  rendering.RenderRepaintBoundary createRenderObject(widgets.BuildContext context) =>
      _FrameRenderBoundary();
}

final class _FrameRenderBoundary extends rendering.RenderRepaintBoundary {
  rendering.OffsetLayer get captureLayer {
    final current = layer;
    if (current is! rendering.OffsetLayer) {
      throw StateError('DOCS_SCENE_FRAME_PAINT_LAYER_REQUIRED');
    }
    return current;
  }
}

List<widgets.Element> _children(widgets.Element element) {
  final result = <widgets.Element>[];
  element.visitChildren(result.add);
  return result;
}

widgets.Element _single(widgets.Element element) {
  final children = _children(element);
  if (children.length != 1) throw StateError('DOCS_SCENE_FRAME_DIRECT_EDGE_CHANGED');
  return children.single;
}

void _retainTree(widgets.Element element, List<Object> identities) {
  if (!element.mounted) throw StateError('DOCS_SCENE_FRAME_TREE_UNMOUNTED');
  identities.addAll([element, element.widget]);
  element.visitChildren((child) {
    identities.addAll([element, child]);
    _retainTree(child, identities);
  });
}

Object _number(double value) {
  if (value == double.infinity) return 'infinity';
  if (!value.isFinite) throw StateError('DOCS_SCENE_FRAME_NONFINITE');
  return value;
}

Map<String, Object> _size(ui.Size value) => {
  'width': _number(value.width),
  'height': _number(value.height),
};

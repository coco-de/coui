import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show BuildContext, Element, RepaintBoundary, View;

import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import 'docs_variant_row_surface.dart';

/// Same proxy layout/paint as RepaintBoundary; the render subclass keeps use
/// of the framework's protected layer inside its owning render object.
final class NativeDocsSelectedRootRasterBoundary extends RepaintBoundary {
  const NativeDocsSelectedRootRasterBoundary({required super.child, super.key});

  @override
  RenderRepaintBoundary createRenderObject(BuildContext context) =>
      _SelectedRootRenderBoundary();
}

final class _SelectedRootRenderBoundary extends RenderRepaintBoundary {
  OffsetLayer get captureLayer {
    final current = layer;
    if (current is! OffsetLayer) {
      throw StateError('DOCS_SELECTED_ROOT_RASTER_PAINT_LAYER_REQUIRED');
    }
    return current;
  }
}

/// A local raster reader, bound to the original mounted owner, never a frame
/// authenticator. The initial stage boundary supplies a layer, not the target.
final class NativeDocsSelectedRootRaster {
  NativeDocsSelectedRootRaster.bind({
    required this.surface,
    required this.boundary,
    required this.boundaryElement,
  }) {
    _held = _read();
  }

  static const maximumWireBytes = 16777216;
  static const policy = 'actual-held-Button-logical-root-rectangle-v1';
  static const limitations = <String>[
    'Exterior shadow and focus paint are unproved.',
    'Ancestor backdrop and compositing correspondence are unproved.',
    'Canonical constraint correspondence is unproved.',
    'Cross-renderer scale and crop correspondence are unproved.',
  ];
  static const unproved = <String, Object?>{
    'sourceAuthenticated': false,
    'sharedCaseAuthenticated': false,
    'sharedFrameProved': false,
    'constraintCorrespondenceProved': false,
    'textScaleEquivalenceProved': false,
    'cropCorrespondenceProved': false,
    'wholePaintExtentProved': false,
    'pairEligible': false,
  };

  final NativeDocsVariantRowSurface surface;
  final RepaintBoundary boundary;
  final Element boundaryElement;
  late final _RasterOwners _held;
  bool _attempted = false;
  bool _completed = false;
  Object? _failure;
  Uint8List? _png;

  void requireCurrent() {
    final current = _read();
    if (current.render.debugNeedsPaint) {
      throw StateError('DOCS_SELECTED_ROOT_RASTER_PAINT_PENDING');
    }
    if (!identical(current.render, _held.render) ||
        !identical(current.layer, _held.layer) ||
        current.factsLiteral != _held.factsLiteral) {
      throw StateError('DOCS_SELECTED_ROOT_RASTER_CHANGED');
    }
  }

  /// Called inside the actor's existing runAsync barrier, without another pump.
  Future<Map<String, Object?>> capture() =>
      _capture(completeBeforeDisposal: true);

  Future<Map<String, Object?>> _capture({
    required bool completeBeforeDisposal,
  }) async {
    if (_attempted) {
      throw StateError('DOCS_SELECTED_ROOT_RASTER_ALREADY_ATTEMPTED');
    }
    _attempted = true;
    ui.Image? image;
    ui.Codec? codec;
    ui.FrameInfo? decoded;
    Object? primary;
    try {
      requireCurrent();
      if ((_held.bounds.width.ceil() * 4 + 1) * _held.bounds.height.ceil() >
          maximumWireBytes) {
        throw StateError('DOCS_SELECTED_ROOT_RASTER_DECODED_BYTE_LIMIT');
      }
      image = await _held.layer.toImage(_held.bounds, pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) {
        throw StateError('DOCS_SELECTED_ROOT_RASTER_PNG_ENCODE_FAILED');
      }
      // Preserve the actual encoded bytes before decoding/currentness can fail.
      _png = Uint8List.fromList(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      codec = await ui.instantiateImageCodec(_png!);
      decoded = await codec.getNextFrame();
      if (codec.frameCount != 1 ||
          image.width != _held.bounds.width.ceil() ||
          image.height != _held.bounds.height.ceil() ||
          decoded.image.width != image.width ||
          decoded.image.height != image.height) {
        throw StateError('DOCS_SELECTED_ROOT_RASTER_PNG_DIMENSIONS_CHANGED');
      }
      requireCurrent();
      final result = _result();
      _completed = completeBeforeDisposal;
      return result;
    } on Object catch (error) {
      _failure = error;
      primary = error;
      rethrow;
    } finally {
      if (completeBeforeDisposal) {
        decoded?.image.dispose();
        codec?.dispose();
        image?.dispose();
      } else {
        // Logical mode cannot strand later actual handles when an earlier
        // engine/framework disposal callback throws. Keep the first cause.
        Object? cleanupError;
        StackTrace? cleanupStack;
        try {
          decoded?.image.dispose();
        } on Object catch (error, stack) {
          cleanupError = error;
          cleanupStack = stack;
        }
        try {
          codec?.dispose();
        } on Object catch (error, stack) {
          cleanupError ??= error;
          cleanupStack ??= stack;
        }
        try {
          image?.dispose();
        } on Object catch (error, stack) {
          cleanupError ??= error;
          cleanupStack ??= stack;
        }
        if (primary == null && cleanupError != null) {
          _failure ??= cleanupError;
          Error.throwWithStackTrace(cleanupError, cleanupStack!);
        }
      }
    }
  }

  /// Explicit logical mode keeps the original crop math and bytes. Its final
  /// role guard runs after image-disposal callbacks, before the caller may
  /// publish its separate local-source/role literal. The old path is unchanged.
  Future<Map<String, Object?>> captureSelectedLogicalSurface() async {
    try {
      final result = await _capture(completeBeforeDisposal: false);
      requireCurrent();
      _completed = true;
      return result;
    } on Object catch (error, stack) {
      // The old encoder may already have retained a primary error before an
      // image-disposal callback threw. New logical mode keeps that first cause.
      final primary = _failure ?? error;
      rejectCapture(primary);
      Error.throwWithStackTrace(primary, stack);
    }
  }

  void rejectCapture(Object error) {
    _failure ??= error;
    _completed = false;
  }

  Map<String, Object?> _result() => {
    'schemaVersion': 1,
    'kind': 'local-held-Native-selected-root-raster',
    'policy': policy,
    'targetRole': 'same-held-normal-Button.logical-root',
    'boundaryRole': 'initial-normal-stage-capture-infrastructure',
    ...(jsonDecode(_held.factsLiteral) as Map<String, Object?>),
    'raster': {
      'pixelRatio': 1,
      'rounding': 'ceil-width-and-height',
      'width': _held.bounds.width.ceil(),
      'height': _held.bounds.height.ceil(),
      'pngBytes': _png!.length,
      'pngSha256': docsSurfaceBytesSha256(_png!),
      'pngBase64': base64Encode(_png!),
    },
    'limitations': limitations,
    ...unproved,
  };

  /// Failure history cannot be used to retry or reactivate this reader.
  Map<String, Object?> history() => {
    'attempted': _attempted,
    'completed': _completed,
    'failure': _failure?.toString(),
    'retainedRaster': _png == null ? null : _result(),
    ...unproved,
  };

  _RasterOwners _read() {
    surface.requireCurrent();
    final render = boundaryElement.findRenderObject();
    final stage = surface.captureCoordinateRoot;
    final children = <Element>[];
    boundaryElement.visitChildren(children.add);
    if (!boundaryElement.mounted ||
        !identical(boundaryElement.widget, boundary) ||
        !identical(boundary.child, surface.body.input.stage) ||
        children.length != 1 ||
        !identical(children.single, surface.body.stageElement) ||
        render is! _SelectedRootRenderBoundary ||
        !render.attached ||
        !render.hasSize ||
        stage is! RenderBox ||
        render.size != stage.size) {
      throw StateError('DOCS_SELECTED_ROOT_RASTER_ORIGINAL_BOUNDARY_REQUIRED');
    }
    final transform = surface.geometry.getTransformTo(render);
    final matrix = transform.storage.toList();
    // A rotated/scaled perspective bounding rectangle is a different quantity.
    for (var index = 0; index < 16; index++) {
      final value = matrix[index];
      if (!value.isFinite ||
          (index != 12 &&
              index != 13 &&
              value != (const {0, 5, 10, 15}.contains(index) ? 1 : 0))) {
        throw StateError('DOCS_SELECTED_ROOT_RASTER_TRANSFORM_UNPROVED');
      }
    }
    final bounds = MatrixUtils.transformRect(
      transform,
      Offset.zero & surface.geometry.size,
    );
    if (!bounds.isFinite ||
        bounds.isEmpty ||
        !(Offset.zero & render.size).contains(bounds.topLeft) ||
        bounds.right > render.size.width ||
        bounds.bottom > render.size.height) {
      throw StateError('DOCS_SELECTED_ROOT_RASTER_BOUNDS_UNPROVED');
    }
    final view = View.of(surface.body.stageElement);
    final constraints = surface.geometry.constraints;
    Object number(double value) {
      if (value == double.infinity) return 'infinity';
      if (!value.isFinite) {
        throw StateError('DOCS_SELECTED_ROOT_RASTER_NONFINITE');
      }
      return value;
    }

    final facts = <String, Object?>{
      'sceneFactoryCalls': surface.body.input.sceneFactoryCalls,
      'logicalRootSize': _size(surface.geometry.size),
      'rootBoundsInBoundary': {
        'left': bounds.left,
        'top': bounds.top,
        'width': bounds.width,
        'height': bounds.height,
      },
      'componentToBoundaryTransform': matrix,
      'boundaryLogicalSize': _size(render.size),
      'rootConstraints': {
        'minWidth': number(constraints.minWidth),
        'maxWidth': number(constraints.maxWidth),
        'minHeight': number(constraints.minHeight),
        'maxHeight': number(constraints.maxHeight),
      },
      'view': {
        'physicalSize': _size(view.physicalSize),
        'devicePixelRatio': number(view.devicePixelRatio),
      },
    };
    surface.requireCurrent();
    return _RasterOwners(render, render.captureLayer, bounds, facts);
  }
}

Map<String, double> _size(Size size) => {
  'width': size.width,
  'height': size.height,
};

final class _RasterOwners {
  _RasterOwners(
    this.render,
    this.layer,
    this.bounds,
    Map<String, Object?> facts,
  ) : factsLiteral = jsonEncode(facts);
  final _SelectedRootRenderBoundary render;
  final OffsetLayer layer;
  final Rect bounds;
  final String factsLiteral;
}

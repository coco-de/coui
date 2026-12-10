import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show BuildContext, Element, RepaintBoundary, View;
import 'package:path/path.dart' as p;

import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_variant_row_viewport_frame.dart';
import 'docs_variant_row_surface.dart';

/// One literal acquisition supplies both the checked SHA and decoded data.
/// It is a current file pin, never source/frame acceptance authority.
final class NativeDocsVariantRowViewportFrameInput {
  NativeDocsVariantRowViewportFrameInput._(
    this.file,
    this.sha256,
    this.literal,
    this.spec,
    this._stat,
  );

  factory NativeDocsVariantRowViewportFrameInput.read({
    required String path,
    required String sha256,
  }) {
    if (!p.isAbsolute(path) || !RegExp(r'^[a-f0-9]{64}$').hasMatch(sha256)) {
      throw const FormatException(
        'Exact absolute whole-viewport declaration required.',
      );
    }
    final file = File(path);
    final acquired = _acquire(file);
    if (docsSurfaceBytesSha256(acquired.bytes) != sha256) {
      throw const FormatException(
        'Whole-viewport declaration literal changed.',
      );
    }
    final literal = utf8.decode(acquired.bytes);
    return NativeDocsVariantRowViewportFrameInput._(
      file,
      sha256,
      literal,
      DocsVariantRowViewportFrameSpec.fromLiteral(literal),
      acquired.stat,
    );
  }

  final File file;
  final String sha256;
  final String literal;
  final DocsVariantRowViewportFrameSpec spec;
  final FileStat _stat;

  Map<String, Object?> get ref => {
    'path': file.path,
    'sha256': sha256,
    'bytes': _stat.size,
    'mode': '0o${(_stat.mode & 0xfff).toRadixString(8)}',
  };

  void requireCurrent() {
    final current = _acquire(file);
    if (!_sameStat(_stat, current.stat) ||
        docsSurfaceBytesSha256(current.bytes) != sha256 ||
        utf8.decode(current.bytes) != literal) {
      throw StateError('DOCS_VIEWPORT_FRAME_INPUT_CHANGED');
    }
  }

  static ({Uint8List bytes, FileStat stat}) _acquire(File file) {
    if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw StateError('DOCS_VIEWPORT_FRAME_INPUT_CHANGED');
    }
    final before = file.statSync();
    if (before.size <= 0 ||
        before.size > DocsVariantRowViewportFrameSpec.maximumWireBytes) {
      throw StateError('DOCS_VIEWPORT_FRAME_INPUT_CHANGED');
    }
    final handle = file.openSync();
    late final Uint8List raw;
    try {
      raw = handle.readSync(before.size + 1);
    } finally {
      handle.closeSync();
    }
    final after = file.statSync();
    if (!_sameStat(before, after) ||
        raw.length != after.size ||
        FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file) {
      throw StateError('DOCS_VIEWPORT_FRAME_INPUT_CHANGED');
    }
    return (bytes: raw, stat: after);
  }

  static bool _sameStat(FileStat a, FileStat b) =>
      a.type == b.type &&
      a.size == b.size &&
      a.mode == b.mode &&
      a.modified == b.modified &&
      a.changed == b.changed;
}

/// Initial capture infrastructure outside the unchanged complete normal app.
final class NativeDocsVariantRowViewportBoundary extends RepaintBoundary {
  const NativeDocsVariantRowViewportBoundary({required super.child, super.key});

  @override
  RenderRepaintBoundary createRenderObject(BuildContext context) =>
      _ViewportRenderBoundary();
}

final class _ViewportRenderBoundary extends RenderRepaintBoundary {
  OffsetLayer get captureLayer {
    final current = layer;
    if (current is! OffsetLayer) {
      throw StateError('DOCS_VIEWPORT_FRAME_LAYER_REQUIRED');
    }
    return current;
  }
}

/// Local one-shot capture of an actual full-view owner, not a decoded receipt.
final class NativeDocsVariantRowViewportFrame {
  NativeDocsVariantRowViewportFrame.bind({
    required this.input,
    required this.surface,
    required this.boundary,
    required this.boundaryElement,
  }) {
    spec.requireRequest(surface.body.input.bodyCase.originalRequest);
    input.requireCurrent();
    _held = _read();
    input.requireCurrent();
  }

  final NativeDocsVariantRowViewportFrameInput input;
  DocsVariantRowViewportFrameSpec get spec => input.spec;
  final NativeDocsVariantRowSurface surface;
  final NativeDocsVariantRowViewportBoundary boundary;
  final Element boundaryElement;
  late final _FrameOwners _held;
  bool _attempted = false;
  bool _completed = false;
  bool _retired = false;
  Object? _failure;
  Uint8List? _png;

  void retire() => _retired = true;

  void rejectCapture(Object error) {
    _failure ??= error;
    _completed = false;
  }

  void requireCurrent() {
    input.requireCurrent();
    final current = _read();
    if (!identical(current.render, _held.render) ||
        !identical(current.layer, _held.layer) ||
        !identical(current.view, _held.view) ||
        current.facts != _held.facts) {
      throw StateError('DOCS_VIEWPORT_FRAME_OWNER_CHANGED');
    }
    input.requireCurrent();
  }

  Future<Map<String, Object?>> capture() async {
    if (_attempted) throw StateError('DOCS_VIEWPORT_FRAME_ALREADY_ATTEMPTED');
    _attempted = true;
    ui.Image? image;
    ui.Codec? codec;
    ui.FrameInfo? decoded;
    Object? primary;
    StackTrace? primaryStack;
    try {
      requireCurrent();
      image = await _held.render.toImage(
        pixelRatio: spec.pixelRatio.toDouble(),
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('DOCS_VIEWPORT_FRAME_PNG_REQUIRED');
      _png = Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      if (_png!.length > DocsVariantRowViewportFrameSpec.maximumWireBytes) {
        throw StateError('DOCS_VIEWPORT_FRAME_BYTE_LIMIT');
      }
      codec = await ui.instantiateImageCodec(_png!);
      decoded = await codec.getNextFrame();
      if (codec.frameCount != 1 ||
          image.width != spec.width ||
          image.height != spec.height ||
          decoded.image.width != spec.width ||
          decoded.image.height != spec.height) {
        throw StateError('DOCS_VIEWPORT_FRAME_PNG_DIMENSIONS_CHANGED');
      }
      requireCurrent();
    } on Object catch (error, stack) {
      primary = error;
      primaryStack = stack;
    } finally {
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
    // Disposal invokes real framework/engine callbacks. Completion is only
    // recorded after those callbacks and one final actual frame/file guard.
    if (primary != null) {
      _failure = primary;
      Error.throwWithStackTrace(primary, primaryStack!);
    }
    try {
      requireCurrent();
      _completed = true;
      return _result();
    } on Object catch (error) {
      _failure = error;
      rethrow;
    }
  }

  Map<String, Object?> _result() => {
    'schemaVersion': 1,
    'kind': 'local-held-Native-VariantRow-viewport-frame',
    'quantityId': DocsVariantRowViewportFrameSpec.quantity,
    'spec': spec.toJson(),
    ...(jsonDecode(_held.facts) as Map<String, Object?>),
    'raster': {
      'pixelRatio': spec.pixelRatio,
      'width': spec.width,
      'height': spec.height,
      'pngBytes': _png!.length,
      'pngSha256': docsSurfaceBytesSha256(_png!),
      'pngBase64': base64Encode(_png!),
    },
    ...DocsVariantRowViewportFrameSpec.unproved,
  };

  Map<String, Object?> history() => {
    'attempted': _attempted,
    'completed': _completed,
    'failure': _failure?.toString(),
    'retainedRaster': _png == null ? null : _result(),
    ...DocsVariantRowViewportFrameSpec.unproved,
  };

  _FrameOwners _read() {
    if (_retired) throw StateError('DOCS_VIEWPORT_FRAME_RETIRED');
    surface.requireCurrent();
    if (!boundaryElement.mounted ||
        !identical(boundaryElement.widget, boundary)) {
      throw StateError('DOCS_VIEWPORT_FRAME_BOUNDARY_CHANGED');
    }
    final render = boundaryElement.findRenderObject();
    final view = View.of(surface.body.stageElement);
    RenderObject? ancestor = surface.geometry;
    var underBoundary = false;
    RenderView? renderView;
    while (ancestor != null) {
      if (identical(ancestor, render)) underBoundary = true;
      if (ancestor is RenderView) renderView = ancestor;
      ancestor = ancestor.parent;
    }
    if (render is! _ViewportRenderBoundary ||
        !underBoundary ||
        renderView == null ||
        !renderView.hasConfiguration ||
        !render.attached ||
        !render.hasSize ||
        render.debugNeedsLayout ||
        render.debugNeedsPaint ||
        !identical(renderView.flutterView, view) ||
        view.devicePixelRatio != spec.pixelRatio ||
        view.physicalSize !=
            Size(spec.width.toDouble(), spec.height.toDouble()) ||
        render.size != Size(spec.width.toDouble(), spec.height.toDouble()) ||
        !render.constraints.isTight ||
        render.constraints.smallest != render.size ||
        renderView.size != render.size ||
        renderView.configuration.devicePixelRatio != view.devicePixelRatio ||
        !renderView.configuration.logicalConstraints.isTight ||
        renderView.configuration.logicalConstraints.smallest != render.size ||
        !renderView.configuration.physicalConstraints.isTight ||
        renderView.configuration.physicalConstraints.smallest !=
            view.physicalSize) {
      throw StateError('DOCS_VIEWPORT_FRAME_ACTUAL_TIGHT_VIEW_REQUIRED');
    }
    final transform = render.getTransformTo(renderView).storage.toList();
    for (var i = 0; i < transform.length; i++) {
      if (transform[i] != (const {0, 5, 10, 15}.contains(i) ? 1 : 0)) {
        throw StateError('DOCS_VIEWPORT_FRAME_ORIGIN_OR_SCALE_CHANGED');
      }
    }
    final facts = jsonEncode({
      'frame': {
        'x': 0,
        'y': 0,
        'width': render.size.width,
        'height': render.size.height,
      },
      'frameToViewTransform': transform,
      'componentToFrameTransform': surface.geometry
          .getTransformTo(render)
          .storage
          .toList(),
      'logicalRootSize': {
        'width': surface.geometry.size.width,
        'height': surface.geometry.size.height,
      },
      'actualFrameConstraints': {
        'minWidth': render.constraints.minWidth,
        'maxWidth': render.constraints.maxWidth,
        'minHeight': render.constraints.minHeight,
        'maxHeight': render.constraints.maxHeight,
      },
      'view': {
        'physicalSize': {
          'width': view.physicalSize.width,
          'height': view.physicalSize.height,
        },
        'devicePixelRatio': view.devicePixelRatio,
      },
      'normalSceneFactoryCalls': surface.body.input.sceneFactoryCalls,
      'requestValueSha256': surface.body.input.bodyCase.originalRequest.sha256,
      'bodyCaseValueSha256': surface.body.input.bodyCase.caseSha256,
      'finiteBoundaryOnly': true,
    });
    surface.requireCurrent();
    return _FrameOwners(render, render.captureLayer, view, facts);
  }
}

final class _FrameOwners {
  const _FrameOwners(this.render, this.layer, this.view, this.facts);
  final _ViewportRenderBoundary render;
  final OffsetLayer layer;
  final Object view;
  final String facts;
}

import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_app/src/markdown/docs_tag.dart';
import 'package:docs_app/src/markdown/docs_tag_registry.dart';
import 'package:docs_app/src/markdown/tags/docs_tags.dart';
import 'package:docs_core/internal/preview/flutter_card_view.dart'
    show FlutterDocsCardsLayout;
import 'package:docs_core/internal/preview/flutter_stage.dart'
    show DocsStage, FlutterDocsSizeSpec;
import 'package:docs_core/previews/props/flutter_prop_previews.dart'
    show kFlutterPropPreviews;
import 'package:docs_core/shared/playground_spec.dart'
    show DocsPlaygroundChoice, DocsPlaygroundSpec, kDocsPlaygrounds;
import 'package:flutter/rendering.dart' as rendering;
import 'package:flutter/widgets.dart' as widgets;

import '../../../../packages/coui_flutter/test/parity/docs_root_raster_geometry.dart';
import '../../../../tool/parity/src/model/box_observation_source_spec.dart';
import '../../../../tool/parity/src/model/docs_scene_frame_context.dart';

/// Opt-in local raster fixture.
/// It is not a source, field, case or pair authenticator.
/// All six tags use the actual normal app return and its declared public edges.
/// The normal app registry owns nested Markdown; no supplied builder can enter.
final class NativeDocsSceneFrameMount {
  NativeDocsSceneFrameMount({
    required this.originalTag,
    this.contextProfile,
  }) {
    if (originalTag.runtimeType != DocsTag ||
        !const {
          'Preview',
          'Anatomy',
          'VariantRow',
          'Playground',
          'SizeSpec',
          'Card',
        }.contains(originalTag.name)) {
      throw UnsupportedError('No normal scene-frame binding for this tag.');
    }
    _inputLiteral = _tagLiteral();
    _registry = buildDocsTagRegistry(onInternalLink: _handleIgnoreInternalLink);
    final builder = _registry.builderFor(originalTag.name);
    if (builder == null) throw StateError('DOCS_SCENE_FRAME_NO_NORMAL_BUILDER');
    _builder = builder;
    if (originalTag.name == 'Playground') {
      final component = originalTag.attributes['component'];
      _playgroundSpec = kDocsPlaygrounds[component];
      _playgroundBuilder = kFlutterPropPreviews[component];
    }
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
  final DocsSceneFrameContextProfile? contextProfile;
  final widgets.GlobalKey _resultKey = widgets.GlobalKey();
  final widgets.GlobalKey _boundaryKey = widgets.GlobalKey();
  late final String _inputLiteral;
  late final DocsTagRegistry _registry;
  late final DocsTagBuilder _builder;
  DocsPlaygroundSpec? _playgroundSpec;
  Object? _playgroundBuilder;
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
  String get logicalUnitId => switch (originalTag.name) {
    'Playground' => BoxObservationSourceSpec.docsPlayground.logicalUnitId,
    'SizeSpec' => BoxObservationSourceSpec.docsSizePreview.logicalUnitId,
    'Card' => BoxObservationSourceSpec.wholeDocCard.logicalUnitId,
    _ => BoxObservationSourceSpec.docsStage.logicalUnitId,
  };

  static void _handleIgnoreInternalLink(String _) {}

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
      child: _keyedResult,
    );
  }

  /// Bind only after the ordinary app mount and finite readiness
  /// have completed.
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
      final ratio = contextProfile?.rasterPixelsPerLogicalPixel ?? 1.0;
      final width = (held.bounds.width * ratio).ceil();
      final height = (held.bounds.height * ratio).ceil();
      if ((width * 4 + 1) * height > maximumWireBytes) {
        throw StateError('DOCS_SCENE_FRAME_DECODED_BYTE_LIMIT');
      }
      image = await held.layer.toImage(held.bounds, pixelRatio: ratio);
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
          image.width != width ||
          image.height != height ||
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
    final route = <String, Object?>{};
    final unit = _normalUnit(result, identities, route);
    final frame = unit.findRenderObject();
    final boundary = boundaryElement.findRenderObject();
    if (frame is! rendering.RenderBox ||
        boundary is! _FrameRenderBoundary ||
        !frame.attached ||
        !frame.hasSize ||
        !boundary.attached ||
        !boundary.hasSize ||
        frame.debugNeedsLayout ||
        frame.debugNeedsPaint ||
        boundary.debugNeedsLayout ||
        boundary.debugNeedsPaint) {
      throw StateError('DOCS_SCENE_FRAME_UNSETTLED_OR_CHANGED_RENDER');
    }
    _retainTree(result, identities);
    identities.addAll([
      unit,
      unit.widget,
      frame,
      boundary,
      boundary.captureLayer,
    ]);
    final geometry = docsRootRasterGeometry(root: frame, boundary: boundary);
    final view = widgets.View.of(unit);
    final context = _contextFacts(unit, frame, identities);
    final ratio = contextProfile?.rasterPixelsPerLogicalPixel ?? 1.0;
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
      if (contextProfile == null) 'pixelRatio': 1 else 'pixelRatio': ratio,
      if (context != null) 'declaredContext': context,
      'rounding': 'ceil-width-and-height',
      'pixelWidth': (geometry.bounds.width * ratio).ceil(),
      'pixelHeight': (geometry.bounds.height * ratio).ceil(),
      'normalAnatomyAnnotationsRemainMounted': originalTag.name == 'Anatomy',
      'declaredNormalRoute': route,
      'wholeNormalBodyRemainsMounted': true,
      'paintAndTextChannelsRead': false,
      ...unproved,
    };
    return _FrameSnapshot(
      List.unmodifiable(identities),
      boundary.captureLayer,
      geometry.bounds,
      jsonEncode(facts),
    );
  }

  Map<String, Object?>? _contextFacts(
    widgets.Element unit,
    rendering.RenderBox frame,
    List<Object> identities,
  ) {
    final profile = contextProfile;
    if (profile == null) return null;
    final view = widgets.View.of(unit);
    rendering.RenderObject? current = frame;
    while (current != null && current is! rendering.RenderView) {
      current = current.parent;
    }
    final mediaElement = unit
        .getElementForInheritedWidgetOfExactType<widgets.MediaQuery>();
    final directionElement = unit
        .getElementForInheritedWidgetOfExactType<widgets.Directionality>();
    final media = mediaElement?.widget as widgets.MediaQuery?;
    final direction = directionElement?.widget as widgets.Directionality?;
    final locale = widgets.Localizations.maybeLocaleOf(unit);
    final logicalSize = view.physicalSize / view.devicePixelRatio;
    if (current is! rendering.RenderView ||
        !current.hasConfiguration ||
        !identical(current.flutterView, view) ||
        current.size != logicalSize ||
        logicalSize !=
            widgets.Size(
              profile.logicalWidth.toDouble(),
              profile.logicalHeight.toDouble(),
            ) ||
        view.devicePixelRatio != profile.devicePixelRatio ||
        current.configuration.devicePixelRatio != profile.devicePixelRatio ||
        !current.configuration.logicalConstraints.isTight ||
        current.configuration.logicalConstraints.smallest != logicalSize ||
        !current.configuration.physicalConstraints.isTight ||
        current.configuration.physicalConstraints.smallest !=
            view.physicalSize ||
        media == null ||
        media.data.size != logicalSize ||
        media.data.devicePixelRatio != profile.devicePixelRatio ||
        locale?.toLanguageTag() != profile.localeTag ||
        direction == null ||
        direction.textDirection.name != profile.textDirection) {
      throw StateError('DOCS_SIX_CONTEXT_PROFILE_NOT_CONSUMED');
    }
    identities.addAll([
      profile,
      view,
      current,
      current.configuration,
      mediaElement!,
      media,
      directionElement!,
      direction,
    ]);
    return {
      'profile': profile.toJson(),
      'consumptionScope': 'actual-frame-host-view-and-raster-only',
      'viewLogicalSize': _size(logicalSize),
      'viewPhysicalSize': _size(view.physicalSize),
      'viewDevicePixelRatio': view.devicePixelRatio,
      'mediaQuerySize': _size(media.data.size),
      'ambientLocaleAtFrame': locale?.toLanguageTag(),
      'ambientDirectionAtFrame': direction.textDirection.name,
      'usedParagraphLocaleOrScalerProved': false,
      'existingAnimationAndTextScalingPoliciesUnchanged': true,
    };
  }

  // These are the original normal builders' direct declaration edges, not a
  // descendant search by type, text, dimensions or visual similarity.
  widgets.Element _normalUnit(
    widgets.Element result,
    List<Object> identities,
    Map<String, Object?> route,
  ) => switch (originalTag.name) {
    'Preview' => _normalStage(result, identities, compact: false),
    'Anatomy' => _anatomyUnit(result, identities),
    'VariantRow' => _variantUnit(result, identities, route),
    'Playground' => _playgroundUnit(result, identities, route),
    'SizeSpec' => _sizeUnit(result, identities, route),
    'Card' => _cardUnit(result, identities, route),
    _ => throw UnsupportedError('No normal scene-frame binding for this tag.'),
  };

  widgets.Element _normalStage(
    widgets.Element stage,
    List<Object> identities, {
    required bool compact,
  }) {
    final stageInput = stage.widget;
    if (stageInput.runtimeType != DocsStage) {
      throw StateError('DOCS_SCENE_FRAME_NORMAL_STAGE_REQUIRED');
    }
    final stageWidget = stageInput as DocsStage;
    if (!identical(stageWidget.attributes, originalTag.attributes) ||
        stageWidget.compact != compact ||
        stageWidget.flatBottom) {
      throw StateError('DOCS_SCENE_FRAME_NORMAL_STAGE_REQUIRED');
    }
    final constrainedElement = _single(stage);
    final constrained = _constrained(constrainedElement, identities);
    final container = _single(constrainedElement);
    if (!identical(container.widget, constrained.child) ||
        container.widget.runtimeType != widgets.Container) {
      throw StateError('DOCS_SCENE_FRAME_DECLARED_CONTAINER_ROUTE_CHANGED');
    }
    identities.addAll([stage, stageWidget, container, container.widget]);
    return constrainedElement;
  }

  widgets.ConstrainedBox _constrained(
    widgets.Element element,
    List<Object> identities,
  ) {
    final input = element.widget;
    if (input.runtimeType != widgets.ConstrainedBox) {
      throw StateError('DOCS_SCENE_FRAME_DECLARED_CONSTRAINT_ROUTE_CHANGED');
    }
    final declaration = input as widgets.ConstrainedBox;
    final render = element.findRenderObject();
    if (render is! rendering.RenderConstrainedBox ||
        render.additionalConstraints != declaration.constraints) {
      throw StateError('DOCS_SCENE_FRAME_DECLARED_CONSTRAINT_ROUTE_CHANGED');
    }
    identities.addAll([element, input, render]);
    return declaration;
  }

  List<widgets.Element> _column(
    widgets.Element element,
    List<Object> identities,
  ) {
    final column = element.widget;
    if (column.runtimeType != widgets.Column) {
      throw StateError('DOCS_SCENE_FRAME_DECLARED_COLUMN_REQUIRED');
    }
    final declarations = (column as widgets.Column).children;
    final children = _children(element);
    if (children.length != declarations.length ||
        children.indexed.any(
          (entry) => !identical(entry.$2.widget, declarations[entry.$1]),
        )) {
      throw StateError('DOCS_SCENE_FRAME_DECLARED_CHILDREN_CHANGED');
    }
    identities.addAll([element, column, ...declarations, ...children]);
    return children;
  }

  widgets.Element _anatomyUnit(
    widgets.Element result,
    List<Object> identities,
  ) {
    final column = _single(result);
    final children = _column(column, identities);
    final items = findDocsTags(
      originalTag.innerMarkdown ?? '',
    ).where((match) => match.tag.name == 'AnatomyItem').toList(growable: false);
    if (items.isEmpty ||
        children.length != items.length + 1 ||
        children
            .skip(1)
            .any((child) => child.widget.runtimeType != widgets.Row)) {
      throw StateError('DOCS_SCENE_FRAME_NORMAL_ANATOMY_BODY_REQUIRED');
    }
    return _normalStage(children[0], identities, compact: false);
  }

  widgets.Element _variantUnit(
    widgets.Element result,
    List<Object> identities,
    Map<String, Object?> route,
  ) {
    final paddingElement = _single(result);
    final padding = paddingElement.widget;
    if (padding.runtimeType != widgets.Padding) {
      throw StateError('DOCS_SCENE_FRAME_VARIANT_PADDING_REQUIRED');
    }
    final layout = _single(paddingElement);
    if (!identical((padding as widgets.Padding).child, layout.widget) ||
        layout.widget.runtimeType != widgets.LayoutBuilder) {
      throw StateError('DOCS_SCENE_FRAME_VARIANT_LAYOUT_REQUIRED');
    }
    final branch = _single(layout);
    final widgets.Element stage;
    if (branch.widget.runtimeType == widgets.Column) {
      final children = _column(branch, identities);
      if (children.length != 2 ||
          children[1].widget.runtimeType != widgets.Column) {
        throw StateError('DOCS_SCENE_FRAME_VARIANT_NARROW_BODY_REQUIRED');
      }
      stage = children[0];
      route['variantLayout'] = 'normal-narrow-column';
    } else if (branch.widget.runtimeType == widgets.Row) {
      final row = branch.widget as widgets.Row;
      final children = _children(branch);
      if (row.children.length != 2 ||
          children.length != 2 ||
          children.indexed.any(
            (entry) => !identical(entry.$2.widget, row.children[entry.$1]),
          ) ||
          children[0].widget.runtimeType != widgets.SizedBox ||
          children[1].widget.runtimeType != widgets.Expanded) {
        throw StateError('DOCS_SCENE_FRAME_VARIANT_WIDE_BODY_REQUIRED');
      }
      final allocated = children[0].widget as widgets.SizedBox;
      stage = _single(children[0]);
      final text = _single(children[1]);
      if (!identical(allocated.child, stage.widget) ||
          !identical(
            (children[1].widget as widgets.Expanded).child,
            text.widget,
          ) ||
          text.widget.runtimeType != widgets.Column) {
        throw StateError('DOCS_SCENE_FRAME_VARIANT_BODY_EDGE_CHANGED');
      }
      identities.addAll([branch, row, ...row.children, ...children, text]);
      route['variantLayout'] = 'normal-wide-row';
    } else {
      throw StateError('DOCS_SCENE_FRAME_VARIANT_NORMAL_BRANCH_REQUIRED');
    }
    identities.addAll([paddingElement, padding, layout, layout.widget]);
    route['captionAndMarkdownRemainMounted'] = true;
    return _normalStage(stage, identities, compact: true);
  }

  widgets.Element _playgroundUnit(
    widgets.Element result,
    List<Object> identities,
    Map<String, Object?> route,
  ) {
    final component = originalTag.attributes['component'];
    final spec = _playgroundSpec;
    if (spec == null ||
        _playgroundBuilder == null ||
        !identical(kDocsPlaygrounds[component], spec) ||
        !identical(kFlutterPropPreviews[component], _playgroundBuilder)) {
      throw StateError('DOCS_SCENE_FRAME_PLAYGROUND_ORIGINAL_SPEC_REQUIRED');
    }
    final column = _single(result);
    final children = _column(column, identities);
    final hasControls = component == 'mockup';
    final stageIndex = hasControls ? 1 : 0;
    if (children.length != stageIndex + 2 ||
        children.last.widget.runtimeType != coui.CodeSnippet) {
      throw StateError('DOCS_SCENE_FRAME_PLAYGROUND_BODY_REQUIRED');
    }
    if (hasControls) {
      final controls = children[0].widget;
      if (controls.runtimeType != widgets.Wrap ||
          (controls as widgets.Wrap).children.length !=
              spec.controls.whereType<DocsPlaygroundChoice>().length) {
        throw StateError('DOCS_SCENE_FRAME_PLAYGROUND_CONTROLS_CHANGED');
      }
    }
    final stage = children[stageIndex];
    final constrained = _constrained(stage, identities);
    final decoration = _single(stage);
    if (!identical(constrained.child, decoration.widget) ||
        decoration.widget.runtimeType != widgets.DecoratedBox) {
      throw StateError('DOCS_SCENE_FRAME_PLAYGROUND_STAGE_REQUIRED');
    }
    final center = _single(decoration);
    if (!identical(
          (decoration.widget as widgets.DecoratedBox).child,
          center.widget,
        ) ||
        center.widget.runtimeType != widgets.Center) {
      throw StateError('DOCS_SCENE_FRAME_PLAYGROUND_CENTER_REQUIRED');
    }
    identities.addAll([
      spec,
      spec.initial,
      spec.controls,
      spec.code,
      decoration,
      decoration.widget,
      center,
      center.widget,
    ]);
    route['controlsAndCodeRemainMounted'] = true;
    route['externalControlGroupPresent'] = hasControls;
    route['originalInitialProps'] = spec.initial;
    route['originalControlCount'] = spec.controls.length;
    return stage;
  }

  widgets.Element _sizeUnit(
    widgets.Element result,
    List<Object> identities,
    Map<String, Object?> route,
  ) {
    final input = result.widget;
    if (input.runtimeType != FlutterDocsSizeSpec) {
      throw StateError('DOCS_SCENE_FRAME_SIZE_SPEC_ORIGINAL_RETURN_REQUIRED');
    }
    final sizeInput = input as FlutterDocsSizeSpec;
    if (!identical(sizeInput.attributes, originalTag.attributes) ||
        sizeInput.component != originalTag.attributes['component']) {
      throw StateError('DOCS_SCENE_FRAME_SIZE_SPEC_ORIGINAL_RETURN_REQUIRED');
    }
    final column = _single(result);
    final children = _column(column, identities);
    if (children.length != 2 ||
        children[0].widget.runtimeType != widgets.DecoratedBox ||
        children[1].widget.runtimeType != widgets.Column) {
      throw StateError('DOCS_SCENE_FRAME_SIZE_PREVIEW_AND_TABLE_REQUIRED');
    }
    final preview = children[0];
    final padding = _single(preview);
    final wrap = _single(padding);
    if (!identical(
          (preview.widget as widgets.DecoratedBox).child,
          padding.widget,
        ) ||
        padding.widget.runtimeType != widgets.Padding ||
        !identical((padding.widget as widgets.Padding).child, wrap.widget) ||
        wrap.widget.runtimeType != widgets.Wrap) {
      throw StateError('DOCS_SCENE_FRAME_SIZE_PREVIEW_ROUTE_CHANGED');
    }
    final rows = _children(wrap);
    final declarations = (wrap.widget as widgets.Wrap).children;
    if (rows.length != sizeInput.spec.rows.length ||
        declarations.length != rows.length ||
        rows.indexed.any(
          (entry) => !identical(entry.$2.widget, declarations[entry.$1]),
        )) {
      throw StateError('DOCS_SCENE_FRAME_SIZE_ORIGINAL_ROWS_REQUIRED');
    }
    for (final row in rows) {
      if (_column(row, identities).length != 2) {
        throw StateError('DOCS_SCENE_FRAME_SIZE_CAPTION_REQUIRED');
      }
    }
    if (_column(children[1], identities).length !=
        sizeInput.spec.rows.length + 1) {
      throw StateError('DOCS_SCENE_FRAME_SIZE_ORIGINAL_TABLE_REQUIRED');
    }
    identities.addAll([
      sizeInput.spec,
      sizeInput.spec.rows,
      sizeInput.spec.columns,
      padding,
      padding.widget,
      wrap,
      wrap.widget,
      ...declarations,
    ]);
    route['allSizePreviewsAndCaptions'] = true;
    route['fullTableRemainsMountedOutsideUnit'] = true;
    route['originalSizeColumns'] = sizeInput.spec.columns;
    route['originalSizeRows'] = [
      for (final row in sizeInput.spec.rows)
        {'size': row.size.name, 'cells': row.cells},
    ];
    return preview;
  }

  widgets.Element _cardUnit(
    widgets.Element result,
    List<Object> identities,
    Map<String, Object?> route,
  ) {
    // Normal standalone Card returns _DocsCards, whose direct public layout
    // retains exactly the original _DocsCard declaration. No private name or
    // getter is consulted. Its complete mounted return is the declared unit.
    final layoutElement = _single(result);
    final layout = layoutElement.widget;
    if (layout.runtimeType != FlutterDocsCardsLayout) {
      throw StateError('DOCS_SCENE_FRAME_SINGLE_ORIGINAL_CARD_REQUIRED');
    }
    final cardsLayout = layout as FlutterDocsCardsLayout;
    if (cardsLayout.cards.length != 1) {
      throw StateError('DOCS_SCENE_FRAME_SINGLE_ORIGINAL_CARD_REQUIRED');
    }
    final builder = _single(layoutElement);
    if (builder.widget.runtimeType != widgets.LayoutBuilder) {
      throw StateError('DOCS_SCENE_FRAME_CARD_LAYOUT_REQUIRED');
    }
    final wrap = _single(builder);
    final wrapInput = wrap.widget;
    if (wrapInput.runtimeType != widgets.Wrap ||
        (wrapInput as widgets.Wrap).children.length != 1) {
      throw StateError('DOCS_SCENE_FRAME_CARD_WRAP_REQUIRED');
    }
    final wrapDeclaration = wrapInput;
    final allocated = _single(wrap);
    final allocation = allocated.widget;
    if (!identical(wrapDeclaration.children.single, allocation) ||
        allocation.runtimeType != widgets.SizedBox) {
      throw StateError('DOCS_SCENE_FRAME_CARD_ALLOCATION_CHANGED');
    }
    final card = _single(allocated);
    if (!identical(
          (allocation as widgets.SizedBox).child,
          cardsLayout.cards.single,
        ) ||
        !identical(card.widget, cardsLayout.cards.single)) {
      throw StateError('DOCS_SCENE_FRAME_ORIGINAL_CARD_RETURN_CHANGED');
    }
    identities.addAll([
      layoutElement,
      layout,
      ...cardsLayout.cards,
      builder,
      builder.widget,
      wrap,
      wrapInput,
      allocated,
      allocation,
      card,
    ]);
    route['wholeOriginalCardIncludingCaptionAndBody'] = true;
    return card;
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
  const _FrameSnapshot(
    this.identities,
    this.layer,
    this.bounds,
    this.factsLiteral,
  );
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
  rendering.RenderRepaintBoundary createRenderObject(
    widgets.BuildContext context,
  ) => _FrameRenderBoundary();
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
  if (children.length != 1) {
    throw StateError('DOCS_SCENE_FRAME_DIRECT_EDGE_CHANGED');
  }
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

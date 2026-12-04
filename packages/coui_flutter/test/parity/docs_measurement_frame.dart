import 'dart:convert';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/flutter_selection.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show
        Align,
        BuildContext,
        Center,
        ConstrainedBox,
        DecoratedBox,
        Directionality,
        Element,
        Key,
        Localizations,
        RepaintBoundary,
        StatelessWidget,
        View,
        Widget;

import '../../../../tool/parity/src/model/capture_surface.dart';
import '../../../../tool/parity/src/model/docs_measurement_frame.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';

/// A NEW test container, not the authored full documentation stage.
///
/// The outer host loosens a bounded viewport. Only the inner constrained box is
/// the frame boundary; a tall viewport must not force that frame to be tall.
/// This container sets no component typography, padding, border, or clipping.
final class NativeDocsMeasurementFrameLayout extends StatelessWidget {
  NativeDocsMeasurementFrameLayout({required this.child, super.key});

  final Widget child;
  final _LayoutBuilds _builds = _LayoutBuilds();

  @override
  Widget build(BuildContext context) {
    final theme = coui.Theme.of(context);
    final output = Align(
      alignment: Alignment.topCenter,
      child: RepaintBoundary(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: kCaptureAvailableWidthPx.toDouble(),
            maxWidth: kCaptureAvailableWidthPx.toDouble(),
            minHeight: 200,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme
                  .resolve(coui.CoreColor.surfaceContainer)
                  .toValue(),
            ),
            child: Center(heightFactor: 1, child: child),
          ),
        ),
      ),
    );
    // This NEW tool-owned build retains its own exact return. No component
    // implementation hook, private State or old docs-stage receipt is used.
    _builds.record(output, theme);
    return output;
  }
}

/// Retains one genuine normal selection-factory return for one fixture mount.
/// No original full-registry/normal-docs receipt is created for this new tree.
final class NativeDocsMeasurementFrame {
  NativeDocsMeasurementFrame._(
    this.frameCase,
    this.scene,
    this.selection,
    this.originalReturn,
    this.normalFactoryCalls,
    this.widget,
  );

  factory NativeDocsMeasurementFrame.create({
    required DocsMeasurementFrameCase frameCase,
    required DocsScene scene,
    Key? key,
  }) {
    frameCase.requireScene(scene);
    if (!frameCase.supportsFrame ||
        scene.selections.length != 1 ||
        scene.selections.single.kind != PreviewSelectionKind.props) {
      throw StateError('DOCS_MEASUREMENT_FRAME_UNSUPPORTED_SELECTION');
    }
    final selection = scene.selections.single;
    var calls = 0;
    final result = renderFlutterSelection(selection);
    calls++;
    if (result == null) {
      throw StateError('DOCS_MEASUREMENT_FRAME_FACTORY_RETURN_MISSING');
    }
    return NativeDocsMeasurementFrame._(
      frameCase,
      scene,
      selection,
      result,
      calls,
      NativeDocsMeasurementFrameLayout(key: key, child: result),
    );
  }

  final DocsMeasurementFrameCase frameCase;
  final DocsScene scene;
  final PreviewSelection selection;
  final Widget originalReturn;
  final int normalFactoryCalls;
  final NativeDocsMeasurementFrameLayout widget;
  NativeDocsMeasurementFrameWitness? _mount;

  NativeDocsMeasurementFrameWitness bind({required Element hostElement}) {
    final mounted = _mount;
    if (mounted != null) {
      if (!identical(mounted.hostElement, hostElement)) {
        throw StateError('DOCS_MEASUREMENT_FRAME_MOUNT_REUSED');
      }
      mounted.requireCurrent();
      return mounted;
    }
    final witness = NativeDocsMeasurementFrameWitness._(this, hostElement);
    _mount = witness;
    return witness;
  }
}

/// Identity and currentness of the new frame/seat/return, not component fields.
final class NativeDocsMeasurementFrameWitness {
  NativeDocsMeasurementFrameWitness._(this.fixture, this.hostElement) {
    _held = _read(fixture, hostElement);
  }

  final NativeDocsMeasurementFrame fixture;
  final Element hostElement;
  late final _FrameRead _held;

  /// The actual finite frame boundary. Exterior paint completeness is unproved.
  RenderBox get frame => _held.frame;
  RenderRepaintBoundary get pngBoundary =>
      _held.renderObjects.first as RenderRepaintBoundary;
  Element get frameElement => _held.elements[3];
  Element get seatElement => _held.elements[5];
  Element get returnElement => _held.elements[6];

  void requireCurrent() {
    final current = _read(fixture, hostElement);
    if (!_identicalList(_held.elements, current.elements) ||
        !_identicalList(_held.declarations, current.declarations) ||
        !_identicalList(_held.renderObjects, current.renderObjects) ||
        !identical(_held.theme, current.theme) ||
        _held.json != current.json) {
      throw StateError('DOCS_MEASUREMENT_FRAME_CHANGED');
    }
  }

  /// Checkpoint data must come from the caller's actual local capture barrier.
  /// The helper invents no time, generation, shared frame, or source proof ID.
  DocsMeasurementFrameRow read({required Map<String, Object?> checkpoint}) {
    requireCurrent();
    final facts = _held.facts;
    final row = fixture.frameCase.read(
      platform: 'flutter',
      policyReadback: facts['policyReadback']! as Map<String, Object?>,
      frameFacts: facts['frameFacts']! as Map<String, Object?>,
      seatFacts: facts['seatFacts']! as Map<String, Object?>,
      factoryReturnFacts: facts['factoryReturnFacts']! as Map<String, Object?>,
      checkpoint: checkpoint,
    );
    requireCurrent();
    return row;
  }
}

_FrameRead _read(NativeDocsMeasurementFrame fixture, Element host) {
  fixture.frameCase.requireScene(fixture.scene);
  if (!host.mounted ||
      !identical(host.widget, fixture.widget) ||
      !identical(fixture.widget.child, fixture.originalReturn) ||
      !identical(fixture.scene.selections.single, fixture.selection)) {
    throw StateError('DOCS_MEASUREMENT_FRAME_DECLARATION_CHANGED');
  }
  final alignElement = _sole(host);
  final boundaryElement = _sole(alignElement);
  final frameElement = _sole(boundaryElement);
  final paintElement = _sole(frameElement);
  final seatElement = _sole(paintElement);
  final returnedElement = _sole(seatElement);
  final align = alignElement.widget;
  final boundary = boundaryElement.widget;
  final constrained = frameElement.widget;
  final paint = paintElement.widget;
  final seat = seatElement.widget;
  if (align is! Align ||
      !identical(align, fixture.widget._builds.output) ||
      align.alignment != Alignment.topCenter ||
      align.widthFactor != null ||
      align.heightFactor != null ||
      !identical(align.child, boundary) ||
      boundary is! RepaintBoundary ||
      !identical(boundary.child, constrained) ||
      constrained is! ConstrainedBox ||
      !identical(constrained.child, paint) ||
      paint is! DecoratedBox ||
      paint.position != DecorationPosition.background ||
      !identical(paint.child, seat) ||
      seat is! Center ||
      !identical(seat.child, fixture.originalReturn) ||
      !identical(returnedElement.widget, fixture.originalReturn)) {
    throw StateError('DOCS_MEASUREMENT_FRAME_CHILD_EDGE_CHANGED');
  }
  final decoration = paint.decoration;
  final theme = coui.Theme.of(host);
  if (theme.coreBrightness.name !=
      fixture.frameCase.originalRequest.descriptor['theme']) {
    throw StateError('DOCS_MEASUREMENT_FRAME_THEME_MODE_CHANGED');
  }
  if (!identical(theme, fixture.widget._builds.theme)) {
    throw StateError('DOCS_MEASUREMENT_FRAME_THEME_CHANGED');
  }
  final backdrop = theme.colorScheme
      .resolve(
        coui.CoreColor.surfaceContainer,
      )
      .toValue();
  if (decoration is! BoxDecoration ||
      decoration.color != backdrop ||
      decoration.border != null ||
      decoration.borderRadius != null ||
      decoration.gradient != null ||
      decoration.image != null ||
      decoration.boxShadow != null ||
      decoration.backgroundBlendMode != null ||
      decoration.shape != BoxShape.rectangle) {
    throw StateError('DOCS_MEASUREMENT_FRAME_BACKDROP_CHANGED');
  }
  final raster = boundaryElement.findRenderObject();
  final frame = frameElement.findRenderObject();
  final painted = paintElement.findRenderObject();
  final centered = seatElement.findRenderObject();
  final returned = returnedElement.findRenderObject();
  if (raster is! RenderRepaintBoundary ||
      frame is! RenderConstrainedBox ||
      painted is! RenderDecoratedBox ||
      centered is! RenderPositionedBox ||
      returned is! RenderBox ||
      frame.additionalConstraints != constrained.constraints ||
      painted.decoration != decoration ||
      painted.position != paint.position ||
      centered.alignment != seat.alignment ||
      centered.heightFactor != seat.heightFactor ||
      centered.widthFactor != seat.widthFactor ||
      !identical(raster.child, frame) ||
      !identical(frame.child, painted) ||
      !identical(painted.child, centered) ||
      !identical(centered.child, returned)) {
    throw StateError('DOCS_MEASUREMENT_FRAME_RENDER_EDGE_CHANGED');
  }
  for (final box in <RenderBox>[raster, frame, painted, centered, returned]) {
    if (!box.attached || !box.hasSize) {
      throw StateError('DOCS_MEASUREMENT_FRAME_NOT_LAID_OUT');
    }
    assert(() {
      if (box.debugNeedsLayout) {
        throw StateError('DOCS_MEASUREMENT_FRAME_LAYOUT_PENDING');
      }
      return true;
    }(), 'Read after the actual layout barrier.');
  }
  final ancestors = <Element>[];
  host.visitAncestorElements((element) {
    ancestors.add(element);
    return true;
  });
  final root = ancestors.isEmpty ? host : ancestors.last;
  var frameMounts = 0;
  var returnMounts = 0;
  void count(Element element) {
    if (identical(element.widget, fixture.widget)) {
      frameMounts++;
    }
    if (identical(element.widget, fixture.originalReturn)) {
      returnMounts++;
    }
    element.visitChildren(count);
  }

  count(root);
  if (frameMounts != 1 || returnMounts != 1) {
    throw StateError('DOCS_MEASUREMENT_FRAME_DUPLICATE_MOUNT');
  }
  final policy = <String, Object?>{
    'logicalWidth': constrained.constraints.minWidth,
    'minimumNaturalHeight': constrained.constraints.minHeight,
    'heightPolicy':
        seat.heightFactor == 1 &&
            seat.widthFactor == null &&
            constrained.constraints.maxHeight == double.infinity
        ? 'natural-height-with-declared-minimum'
        : 'unsupported-height-policy',
    'alignment': seat.alignment == Alignment.center ? 'center' : 'unsupported',
    // The exact source path has no Padding/Border/Clip wrapper. The empty
    // decoration above is checked, rather than reading arbitrary descendants.
    'ownPadding': [0, 0, 0, 0],
    'ownBorder': [0, 0, 0, 0],
    'overflowClip': false,
    'backdrop': {
      'policy': 'ordinary-current-theme-semantic',
      'semanticRole': 'surfaceContainer',
    },
    'viewportPolicy': 'validate-original-capture-contract-without-repin',
    'localePolicy': 'retain-ordinary-platform-locale',
    'rasterAndSettlePolicy': 'retain-original-platform-procedure',
  };
  if (constrained.constraints.maxWidth != constrained.constraints.minWidth ||
      docsSurfaceJsonSha256(policy) !=
          docsSurfaceJsonSha256(fixture.frameCase.recipe.policy) ||
      frame.size.width != constrained.constraints.minWidth ||
      frame.size.height < constrained.constraints.minHeight) {
    throw StateError('DOCS_MEASUREMENT_FRAME_POLICY_CHANGED');
  }
  final view = View.of(host);
  final devicePixelRatio = _finite(view.devicePixelRatio);
  if (devicePixelRatio <= 0 ||
      view.physicalSize.width / devicePixelRatio != kCaptureAvailableWidthPx ||
      view.physicalSize.height / devicePixelRatio != 1200) {
    // The original Native capture sets physical height to 1200 * current DPR.
    // DPR is an actual device input; raster toImage(pixelRatio: 1) is separate.
    throw StateError('DOCS_MEASUREMENT_FRAME_VIEWPORT_CHANGED');
  }
  final parentData = returned.parentData;
  if (parentData is! BoxParentData) {
    throw StateError('DOCS_MEASUREMENT_FRAME_SEAT_OFFSET_MISSING');
  }
  final facts = <String, Object?>{
    'policyReadback': policy,
    'frameFacts': <String, Object?>{
      'size': _size(frame.size),
      'incomingConstraints': _constraints(frame.constraints),
      'declaredConstraints': _constraints(constrained.constraints),
      'resolvedBackdrop': {
        'r': _finite(backdrop.r),
        'g': _finite(backdrop.g),
        'b': _finite(backdrop.b),
        'a': _finite(backdrop.a),
        'colorSpace': backdrop.colorSpace.name,
      },
      'direction': Directionality.maybeOf(host)?.name,
      'themeBrightness': theme.coreBrightness.name,
      'locale': Localizations.maybeLocaleOf(host)?.toLanguageTag(),
      'physicalView': {
        'physicalSize': _size(view.physicalSize),
        'devicePixelRatio': devicePixelRatio,
        'logicalSize': _size(view.physicalSize / devicePixelRatio),
      },
      'rasterBoundary': 'actual inner constrained frame rectangle',
      'exteriorPaint': 'not established by an unclipped finite frame boundary',
    },
    'seatFacts': <String, Object?>{
      'size': _size(centered.size),
      'returnedChildSize': _size(returned.size),
      'returnedChildOffset': {
        'x': _finite(parentData.offset.dx),
        'y': _finite(parentData.offset.dy),
      },
      'exactDeclaredAndMountedChild': true,
    },
    'factoryReturnFacts': <String, Object?>{
      'factory': 'renderFlutterSelection',
      'factoryCalls': fixture.normalFactoryCalls,
      'frameBuildGeneration': fixture.widget._builds.generation,
      'selection': fixture.selection.toJson(),
      'exactOriginalReturnMountedOnce': true,
    },
  };
  final elements = [
    host,
    alignElement,
    boundaryElement,
    frameElement,
    paintElement,
    seatElement,
    returnedElement,
    ...ancestors,
  ];
  return _FrameRead(
    facts,
    jsonEncode(facts),
    elements,
    elements.map((element) => element.widget).toList(),
    [raster, frame, painted, centered, returned],
    theme,
    frame,
  );
}

Element _sole(Element element) {
  final children = <Element>[];
  element.visitChildren(children.add);
  if (children.length != 1) {
    throw StateError('DOCS_MEASUREMENT_FRAME_CHILD_ROSTER_CHANGED');
  }
  return children.single;
}

bool _identicalList(List<Object> first, List<Object> second) =>
    first.length == second.length &&
    first.indexed.every((item) => identical(item.$2, second[item.$1]));

Map<String, double> _size(Size size) => {
  'width': _finite(size.width),
  'height': _finite(size.height),
};

Map<String, Object?> _constraints(BoxConstraints value) => {
  'minWidth': _bound(value.minWidth),
  'maxWidth': _bound(value.maxWidth),
  'minHeight': _bound(value.minHeight),
  'maxHeight': _bound(value.maxHeight),
};

Map<String, Object?> _bound(double value) => value == double.infinity
    ? {'kind': 'unbounded'}
    : {'kind': 'finite', 'valueDecimal': _finite(value).toString()};

double _finite(double value) {
  if (!value.isFinite) {
    throw StateError('DOCS_MEASUREMENT_FRAME_NONFINITE');
  }
  return value;
}

final class _FrameRead {
  const _FrameRead(
    this.facts,
    this.json,
    this.elements,
    this.declarations,
    this.renderObjects,
    this.theme,
    this.frame,
  );
  final Map<String, Object?> facts;
  final String json;
  final List<Element> elements;
  final List<Widget> declarations;
  final List<RenderObject> renderObjects;
  final coui.ThemeData theme;
  final RenderBox frame;
}

final class _LayoutBuilds {
  Align? output;
  coui.ThemeData? theme;
  int generation = 0;

  void record(Align current, coui.ThemeData currentTheme) {
    output = current;
    theme = currentTheme;
    generation++;
  }
}

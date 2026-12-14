import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' show Element, Widget;

import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/source/docs_variant_row_surface.dart';
import 'docs_button_consumed_padding.dart';
import 'docs_button_consumed_sample.dart';
import 'docs_button_consumed_surface.dart';
import 'docs_variant_row_body.dart';

/// Consumed Button roles within the actual normal compact VariantRow stage.
final class NativeDocsVariantRowSurface implements NativeButtonConsumedSurface {
  NativeDocsVariantRowSurface._(
    this.recipe,
    this.body,
    this.button,
    this.componentElement,
    this.geometry,
    this.paintElement,
    this.paint,
    this.textElement,
    this.text,
    this._paintInput,
    this._paintDeclaration,
    this._textDeclaration,
    this._content,
    this._contentInputs,
    this._coordinateRoot,
    this.opacityPath,
    this.focusRing,
  );

  factory NativeDocsVariantRowSurface.bind({
    required DocsVariantRowSurfaceRecipe recipe,
    required NativeDocsVariantRowBodyWitness body,
  }) {
    final held = _bindings[body];
    if (held != null) {
      if (!identical(held.recipe, recipe)) {
        throw StateError('DOCS_VARIANT_SURFACE_FOREIGN_BINDING');
      }
      held.requireCurrent();
      return held;
    }
    recipe.requireFor(body.input.bodyCase, body.input.scene);
    body.requireCurrent();
    final element = body.returnElement;
    final button = body.originalReturn;
    if (button is! coui.Button ||
        !identical(element.widget, button) ||
        button.child is! coui.Text ||
        (button.child as coui.Text).data == null ||
        (button.child as coui.Text).textSpan != null) {
      throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: non-plain Button child');
    }
    final textElement = nativeButtonIdentityDescendant(element, button.child);
    final geometry = element.findRenderObject();
    final text = textElement.findRenderObject();
    final content = nativeButtonProductionContent(element, button);
    final painted = nativeButtonProductionPaint(element, button);
    final root = body.stageElement.findRenderObject();
    if (geometry is! RenderBox ||
        !geometry.hasSize ||
        text is! RenderParagraph ||
        root is! RenderConstrainedBox ||
        !root.attached ||
        !root.hasSize ||
        !_under(geometry, root)) {
      throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: ambiguous owner roles');
    }
    final result = NativeDocsVariantRowSurface._(
      recipe,
      body,
      button,
      element,
      geometry,
      painted,
      painted.renderObject! as RenderDecoratedBox,
      textElement,
      text,
      painted.widget,
      (painted.renderObject! as RenderDecoratedBox).decoration,
      text.text,
      content,
      [
        content.focus.widget,
        content.interaction.widget,
        content.content.widget,
      ],
      root,
      NativeButtonConsumedOpacityPath.bind(
        component: element,
        button: button,
        geometry: geometry,
        paintElement: painted,
        paint: painted.renderObject! as RenderDecoratedBox,
      ),
      NativeButtonConsumedFocusRing.bind(
        component: element,
        button: button,
        geometry: geometry,
      ),
    )..requireCurrent();
    _bindings[body] = result;
    return result;
  }

  static final _bindings = Expando<NativeDocsVariantRowSurface>();
  final DocsVariantRowSurfaceRecipe recipe;
  NativeDocsVariantRowSurfaceRead? _completedRead;
  final NativeDocsVariantRowBodyWitness body;
  @override
  final coui.Button button;
  final Element componentElement;
  @override
  final RenderBox geometry;
  @override
  final Element paintElement;
  @override
  final RenderDecoratedBox paint;
  @override
  final Element textElement;
  @override
  final RenderParagraph text;
  final Widget _paintInput;
  final Decoration _paintDeclaration;
  final InlineSpan _textDeclaration;
  final ({Element focus, Element interaction, Element content}) _content;
  final List<Widget> _contentInputs;
  final RenderConstrainedBox _coordinateRoot;
  @override
  final NativeButtonConsumedOpacityPath opacityPath;
  @override
  final NativeButtonConsumedFocusRing focusRing;
  @override
  Element get interactionElement => _content.interaction;
  @override
  RenderObject get captureCoordinateRoot {
    requireCurrent();
    return _coordinateRoot;
  }

  static bool _under(RenderObject child, RenderObject ancestor) {
    for (
      RenderObject? current = child;
      current != null;
      current = current.parent
    ) {
      if (identical(current, ancestor)) {
        return true;
      }
    }
    return false;
  }

  @override
  void requireCurrent() {
    recipe.requireFor(body.input.bodyCase, body.input.scene);
    body.requireCurrent();
    final content = nativeButtonProductionContent(componentElement, button);
    if (!identical(body.returnElement, componentElement) ||
        !identical(body.originalReturn, button) ||
        !identical(componentElement.widget, button) ||
        !identical(content.focus, _content.focus) ||
        !identical(content.interaction, _content.interaction) ||
        !identical(content.content, _content.content) ||
        !identical(content.focus.widget, _contentInputs[0]) ||
        !identical(content.interaction.widget, _contentInputs[1]) ||
        !identical(content.content.widget, _contentInputs[2]) ||
        !identical(
          nativeButtonIdentityDescendant(componentElement, button.child),
          textElement,
        ) ||
        !identical(componentElement.findRenderObject(), geometry) ||
        !identical(textElement.findRenderObject(), text) ||
        !paintElement.mounted ||
        !identical(
          nativeButtonProductionPaint(componentElement, button),
          paintElement,
        ) ||
        !identical(paintElement.widget, _paintInput) ||
        !identical(paintElement.renderObject, paint) ||
        !identical(paint.decoration, _paintDeclaration) ||
        !identical(text.text, _textDeclaration) ||
        !identical(body.stageElement.findRenderObject(), _coordinateRoot) ||
        !_coordinateRoot.attached ||
        !_coordinateRoot.hasSize ||
        !_under(geometry, _coordinateRoot) ||
        !geometry.attached ||
        !paint.attached ||
        !text.attached) {
      throw StateError('DOCS_CAPTURE_SURFACE_STALE');
    }
    opacityPath.requireCurrent();
    focusRing.requireCurrent();
  }

  /// No token or constructor scalar is a read; the kernel visits used objects.
  NativeDocsVariantRowSurfaceRead read({required String actualPhase}) {
    final held = _completedRead;
    if (held != null) {
      if (held.record.readEvent?['actualPhase'] != actualPhase) {
        throw StateError('DOCS_VARIANT_SURFACE_READ_PHASE_CHANGED');
      }
      held.requireFor(this, recipe.request);
      return held;
    }
    requireCurrent();
    final padding = NativeButtonConsumedPadding.bind(surface: this);
    final sample = NativeButtonConsumedSample.read(this, padding: padding)
      ..requireCurrent();
    recipe.requireRequest(recipe.request);
    final record = recipe.request.sampled(
      platform: 'flutter',
      values: sample.values,
      unproved: sample.unproved,
      raw: sample.raw,
      ownerEvidence: {
        ...recipe.declaration(),
        'entry': 'actual-original-VariantRow-return',
        'plainTextRole': 'retained-Button.child/RichText/RenderParagraph',
        'paintRole': 'production-Clickable-content/unique-DecoratedBox',
        'paddingRole': 'current-Container/Padding/RenderPadding',
        'coordinateOrigin': 'actual-normal-compact-stage-RenderConstrainedBox',
        'bodyAndSurfaceCurrentAroundRead': true,
        'wholePaintExtentProved': false,
      },
      actualPhase: actualPhase,
    );
    return _completedRead = NativeDocsVariantRowSurfaceRead._(
      this,
      padding,
      sample,
      DocsSurfaceCaptureRecord.fromJson(
        record.toJson(),
        request: recipe.request,
      ),
    );
  }
}

/// Completed record is retained independently of future role currentness.
final class NativeDocsVariantRowSurfaceRead {
  NativeDocsVariantRowSurfaceRead._(
    this.surface,
    this.padding,
    this.sample,
    this.record,
  );
  final NativeDocsVariantRowSurface surface;
  final NativeButtonConsumedPadding padding;
  final NativeButtonConsumedSample sample;
  final DocsSurfaceCaptureRecord record;

  void requireFor(
    NativeDocsVariantRowSurface actual,
    DocsSurfaceCaptureRequest request,
  ) {
    if (!identical(actual, surface) ||
        !identical(sample.surface, surface) ||
        !identical(padding.surface, surface)) {
      throw StateError('DOCS_VARIANT_SURFACE_FOREIGN_SAMPLE');
    }
    surface.recipe.requireRequest(request);
    sample.requireCurrent();
  }
}

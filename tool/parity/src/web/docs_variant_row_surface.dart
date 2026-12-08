import 'dart:convert';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/base/surface_refraction_host.dart';
import 'package:jaspr/client.dart';

import '../model/docs_surface_capture_request.dart';
import '../source/docs_variant_row_surface.dart';
import 'docs_button_consumed_sample.dart';
import 'docs_button_consumed_surface.dart';
import 'docs_variant_row_body.dart';

/// Actual original VariantRow interior roles; never a Playground/frame receipt.
/// The caller settles the real normal host/finite animations before its initial
/// body witness, then supplies that same actual host checkpoint here.
final class WebDocsVariantRowSurface implements WebButtonConsumedSurface {
  WebDocsVariantRowSurface._(
    this.recipe,
    this.body,
    this.normalHostSettlement,
    this.button,
    this.componentElement,
    this.geometry,
    this.textElement,
    this.text,
    this._rootInput,
    this._labelInput,
    this._rootDeclaration,
    this._labelDeclaration,
    this._leaf,
  );

  factory WebDocsVariantRowSurface.bind({
    required DocsVariantRowSurfaceRecipe recipe,
    required WebDocsVariantRowBodyWitness body,
    required Object normalHostSettlement,
  }) {
    final held = _bindings[body];
    if (held != null) {
      if (!identical(held.recipe, recipe) ||
          !identical(held.normalHostSettlement, normalHostSettlement)) {
        throw StateError('DOCS_VARIANT_SURFACE_FOREIGN_BINDING');
      }
      held.requireCurrent();
      return held;
    }
    recipe.requireFor(body.input.bodyCase, body.input.scene);
    body.requireCurrent();
    _requireSettlement(normalHostSettlement);
    final button = body.input.originalReturn;
    final element = body.returnElement;
    final label = button.child;
    if (!identical(element.component, button) ||
        label is! coui.Text ||
        label.textSpan != null) {
      throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: original Button/Text');
    }
    final labelElement = webButtonIdentityDescendant(element, label);
    final geometry = webButtonDom(element);
    final text = webButtonDom(labelElement);
    final rootInput = webButtonDomInput(element);
    final labelInput = webButtonDomInput(labelElement);
    final leaf = WebButtonConsumedTextLeaf.bind(labelElement, label);
    if (geometry.node.localName != button.tag ||
        !const {'button', 'a'}.contains(button.tag) ||
        !geometry.node.contains(text.node) ||
        !body.bodyRender.node.contains(geometry.node)) {
      throw StateError('DOCS_CAPTURE_SURFACE_RENDER_EDGE_CHANGED');
    }
    final result = WebDocsVariantRowSurface._(
      recipe,
      body,
      normalHostSettlement,
      button,
      element,
      geometry,
      labelElement,
      text,
      rootInput,
      labelInput,
      jsonEncode(webButtonDeclaration(rootInput)),
      jsonEncode(webButtonDeclaration(labelInput)),
      leaf,
    )..requireCurrent();
    _bindings[body] = result;
    return result;
  }

  static final _bindings = Expando<WebDocsVariantRowSurface>();
  final DocsVariantRowSurfaceRecipe recipe;
  WebDocsVariantRowSurfaceRead? _completedRead;
  final WebDocsVariantRowBodyWitness body;
  final Object normalHostSettlement;
  final coui.Button button;
  final Element componentElement;
  @override
  final DomRenderElement geometry;
  final Element textElement;
  @override
  final DomRenderElement text;
  final DomComponent _rootInput;
  final DomComponent _labelInput;
  final String _rootDeclaration;
  final String _labelDeclaration;
  final WebButtonConsumedTextLeaf _leaf;
  @override
  DomRenderElement get paint => geometry;
  DomRenderText get textLeaf => _leaf.render;

  static void _requireSettlement(Object checkpoint) {
    if (!SurfaceRefractionHost.isCurrentSettlement(checkpoint)) {
      throw StateError('DOCS_VARIANT_SURFACE_NORMAL_HOST_CHANGED');
    }
  }

  @override
  void requireCurrent() {
    recipe.requireFor(body.input.bodyCase, body.input.scene);
    body.requireCurrent();
    _requireSettlement(normalHostSettlement);
    if (!identical(body.returnElement, componentElement) ||
        !identical(body.input.originalReturn, button) ||
        !identical(componentElement.component, button) ||
        !identical(
          webButtonIdentityDescendant(componentElement, button.child),
          textElement,
        ) ||
        !identical(webButtonDom(componentElement), geometry) ||
        !identical(webButtonDom(textElement), text) ||
        !identical(webButtonDomInput(componentElement), _rootInput) ||
        !identical(webButtonDomInput(textElement), _labelInput) ||
        jsonEncode(webButtonDeclaration(_rootInput)) != _rootDeclaration ||
        jsonEncode(webButtonDeclaration(_labelInput)) != _labelDeclaration ||
        !geometry.node.isConnected ||
        !text.node.isConnected ||
        !geometry.node.contains(text.node) ||
        !body.bodyRender.node.contains(geometry.node)) {
      throw StateError('DOCS_CAPTURE_SURFACE_STALE');
    }
    _leaf.requireCurrent(textElement, button.child as coui.Text);
  }

  /// Seals the unchanged DTO after actual consumed-channel reads.
  /// No live check follows sealing: later failures cannot erase this record.
  WebDocsVariantRowSurfaceRead read({required String actualPhase}) {
    final held = _completedRead;
    if (held != null) {
      if (held.record.readEvent?['actualPhase'] != actualPhase) {
        throw StateError('DOCS_VARIANT_SURFACE_READ_PHASE_CHANGED');
      }
      held.requireFor(this, recipe.request);
      return held;
    }
    requireCurrent();
    final sample = WebButtonConsumedSample.read(this)
      ..requireCurrent();
    recipe.requireRequest(recipe.request);
    final record = recipe.request.sampled(
      platform: 'web',
      values: sample.values,
      unproved: sample.unproved,
      raw: sample.raw,
      ownerEvidence: {
        ...recipe.declaration(),
        'entry': 'actual-original-VariantRow-return',
        'plainTextRole': 'retained-Button.child/Text/span/declared-text-leaf',
        'paintRole': 'same-actual-Button-DomRenderElement',
        'bodyAndSurfaceCurrentAroundRead': true,
        'wholePaintExtentProved': false,
      },
      actualPhase: actualPhase,
    );
    return _completedRead = WebDocsVariantRowSurfaceRead._(
      this,
      sample,
      DocsSurfaceCaptureRecord.fromJson(
        record.toJson(),
        request: recipe.request,
      ),
    );
  }
}

/// Completed local data remains accessible after later source failure.
final class WebDocsVariantRowSurfaceRead {
  WebDocsVariantRowSurfaceRead._(this.surface, this.sample, this.record);
  final WebDocsVariantRowSurface surface;
  final WebButtonConsumedSample sample;
  final DocsSurfaceCaptureRecord record;

  void requireFor(
    WebDocsVariantRowSurface actual,
    DocsSurfaceCaptureRequest request,
  ) {
    if (!identical(actual, surface) || !identical(sample.surface, surface)) {
      throw StateError('DOCS_VARIANT_SURFACE_FOREIGN_SAMPLE');
    }
    surface.recipe.requireRequest(request);
    sample.requireCurrent();
  }
}

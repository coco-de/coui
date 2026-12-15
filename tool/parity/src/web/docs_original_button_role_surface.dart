import 'dart:convert';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/base/surface_refraction_host.dart';
import 'package:jaspr/client.dart';

import '../model/docs_surface_capture_request.dart';
import '../source/docs_original_button_role.dart';
import 'docs_button_consumed_sample.dart';
import 'docs_button_consumed_surface.dart';

/// Consumed channels of one retained original SizeSpec/Card Button role.
/// The caller supplies actual normal-factory owners, never a DOM-to-Dart guess.
final class WebDocsOriginalButtonRoleSurface
    implements WebButtonConsumedSurface {
  WebDocsOriginalButtonRoleSurface._(
    this.recipe,
    this.componentElement,
    this.button,
    this._requireOriginalRoleCurrent,
    this.normalHostSettlement,
    this.geometry,
    this.textElement,
    this.label,
    this.text,
    this._rootInput,
    this._labelInput,
    this._rootDeclaration,
    this._labelDeclaration,
    this._leaf,
  ) : _componentOrdinal = componentElement.slot.index,
      _labelOrdinal = textElement.slot.index;

  factory WebDocsOriginalButtonRoleSurface.bind({
    required DocsOriginalButtonRoleRecipe recipe,
    required Element originalButtonElement,
    required coui.Button originalButton,
    required void Function() requireOriginalRoleCurrent,
    required Object normalHostSettlement,
  }) {
    if (_failedBindings[originalButtonElement] == true) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_SURFACE_RETIRED');
    }
    if (_bindingElements[originalButtonElement] == true) {
      _failedBindings[originalButtonElement] = true;
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_REENTRANT_BIND');
    }
    final held = _bindings[originalButtonElement];
    if (held != null) {
      if (!identical(held.recipe, recipe) ||
          !identical(held.button, originalButton) ||
          !identical(
            held._requireOriginalRoleCurrent,
            requireOriginalRoleCurrent,
          ) ||
          !identical(held.normalHostSettlement, normalHostSettlement)) {
        held._fail('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_BINDING');
      }
      held.requireCurrent();
      return held;
    }
    _bindingElements[originalButtonElement] = true;
    try {
      recipe.requireCurrent();
      recipe.requireFor(recipe.scene, recipe.role);
      requireOriginalRoleCurrent();
      _requireSettlement(normalHostSettlement);
      final element = originalButtonElement;
      final button = originalButton;
      final label = button.child;
      if (!element.mounted || !identical(element.component, button)) {
        throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_ACTUAL_OWNER_CHANGED');
      }
      if (label is! coui.Text || label.textSpan != null) {
        throw UnsupportedError(
          'DOCS_ORIGINAL_BUTTON_ROLE_NON_PLAIN_TEXT_CHILD',
        );
      }
      final labelElement = _originalLabelElement(element, button);
      final geometry = webButtonDom(element);
      final text = webButtonDom(labelElement);
      final rootInput = webButtonDomInput(element);
      final labelInput = webButtonDomInput(labelElement);
      final leaf = WebButtonConsumedTextLeaf.bind(labelElement, label);
      if (geometry.node.localName != button.tag ||
          !const {'button', 'a'}.contains(button.tag) ||
          !geometry.node.isConnected ||
          !text.node.isConnected ||
          !geometry.node.contains(text.node)) {
        throw StateError('DOCS_CAPTURE_SURFACE_RENDER_EDGE_CHANGED');
      }
      final result = WebDocsOriginalButtonRoleSurface._(
        recipe,
        element,
        button,
        requireOriginalRoleCurrent,
        normalHostSettlement,
        geometry,
        labelElement,
        label,
        text,
        rootInput,
        labelInput,
        jsonEncode(webButtonDeclaration(rootInput)),
        jsonEncode(webButtonDeclaration(labelInput)),
        leaf,
      );
      result._held = List<Object?>.unmodifiable(result._references());
      result.requireCurrent();
      _bindings[element] = result;
      return result;
    } on Object {
      _failedBindings[originalButtonElement] = true;
      rethrow;
    } finally {
      _bindingElements[originalButtonElement] = false;
    }
  }

  static final _bindings = Expando<WebDocsOriginalButtonRoleSurface>();
  static final _failedBindings = Expando<bool>();
  static final _bindingElements = Expando<bool>();
  final DocsOriginalButtonRoleRecipe recipe;
  final Element componentElement;
  final coui.Button button;
  final void Function() _requireOriginalRoleCurrent;
  final Object normalHostSettlement;
  @override
  final DomRenderElement geometry;
  final Element textElement;
  final coui.Text label;
  @override
  final DomRenderElement text;
  final DomComponent _rootInput;
  final DomComponent _labelInput;
  final String _rootDeclaration;
  final String _labelDeclaration;
  final WebButtonConsumedTextLeaf _leaf;
  final int _componentOrdinal;
  final int _labelOrdinal;
  late final List<Object?> _held;
  WebDocsOriginalButtonRoleSurfaceRead? _completedRead;
  bool _retired = false;
  bool _checking = false;
  bool _reading = false;

  @override
  DomRenderElement get paint => geometry;
  DomRenderText get textLeaf => _leaf.render;
  TextElement get textLeafElement => _leaf.element;

  Never _fail(String reason) {
    _retired = true;
    _failedBindings[componentElement] = true;
    throw StateError(reason);
  }

  static void _requireSettlement(Object checkpoint) {
    if (!SurfaceRefractionHost.isCurrentSettlement(checkpoint)) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_NORMAL_HOST_CHANGED');
    }
  }

  List<Object?> _references() => [
    componentElement,
    componentElement.component,
    componentElement.parent,
    componentElement.slot,
    componentElement.slot.target,
    componentElement.slot.previousSibling,
    button,
    button.child,
    geometry,
    geometry.parent,
    geometry.node,
    geometry.node.parentNode,
    textElement,
    textElement.component,
    textElement.parent,
    textElement.slot,
    textElement.slot.target,
    textElement.slot.previousSibling,
    text,
    text.parent,
    text.node,
    text.node.parentNode,
    _rootInput,
    _labelInput,
    _leaf.declaration,
    _leaf.element,
    _leaf.render,
    _leaf.render.node,
    _leaf.render.parent,
    _leaf.render.node.parentNode,
  ];

  @override
  void requireCurrent() {
    if (_retired || _checking || _failedBindings[componentElement] == true) {
      _fail('DOCS_ORIGINAL_BUTTON_ROLE_SURFACE_RETIRED');
    }
    _checking = true;
    try {
      recipe.requireCurrent();
      recipe.requireFor(recipe.scene, recipe.role);
      _requireOriginalRoleCurrent();
      _requireSettlement(normalHostSettlement);
      final current = _references();
      if (!componentElement.mounted ||
          !textElement.mounted ||
          !identical(componentElement.component, button) ||
          !identical(button.child, label) ||
          componentElement.slot.index != _componentOrdinal ||
          textElement.slot.index != _labelOrdinal ||
          current.length != _held.length ||
          current.indexed.any((p) => !identical(p.$2, _held[p.$1])) ||
          !identical(
            _originalLabelElement(componentElement, button),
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
          !geometry.node.contains(text.node)) {
        _fail('DOCS_ORIGINAL_BUTTON_ROLE_SURFACE_STALE');
      }
      _leaf.requireCurrent(textElement, label);
      _requireOriginalRoleCurrent();
      _requireSettlement(normalHostSettlement);
      if (_retired || _failedBindings[componentElement] == true) {
        _fail('DOCS_ORIGINAL_BUTTON_ROLE_SURFACE_RETIRED');
      }
    } on Object {
      _retired = true;
      _failedBindings[componentElement] = true;
      rethrow;
    } finally {
      _checking = false;
    }
  }

  /// Every current call checks the actual source, even when a DTO is cached.
  /// A completed record remains on its retained Read after retirement.
  WebDocsOriginalButtonRoleSurfaceRead read({required String actualPhase}) {
    if (_reading) _fail('DOCS_ORIGINAL_BUTTON_ROLE_REENTRANT_READ');
    _reading = true;
    try {
      requireCurrent();
      final held = _completedRead;
      if (held != null) {
        if (held.record.readEvent?['actualPhase'] != actualPhase) {
          _fail('DOCS_ORIGINAL_BUTTON_ROLE_READ_PHASE_CHANGED');
        }
        held.requireFor(this, recipe.request);
        return held;
      }
      final sample = WebButtonConsumedSample.read(this)..requireCurrent();
      recipe.requireRequest(recipe.request);
      final record = recipe.request.sampled(
        platform: 'web',
        values: sample.values,
        unproved: sample.unproved,
        raw: sample.raw,
        ownerEvidence: {
          ...recipe.declaration(),
          'entry': 'actual-original-documentation-Button-role',
          'plainTextRole': 'retained-Button.child/Text/span/declared-text-leaf',
          'paintRole': 'same-actual-Button-DomRenderElement',
          'originalRoleAndSurfaceCurrentAroundRead': true,
          'wholePaintExtentProved': false,
        },
        actualPhase: actualPhase,
      );
      return _completedRead = WebDocsOriginalButtonRoleSurfaceRead._(
        this,
        sample,
        DocsSurfaceCaptureRecord.fromJson(
          record.toJson(),
          request: recipe.request,
        ),
      );
    } on Object {
      _retired = true;
      _failedBindings[componentElement] = true;
      rethrow;
    } finally {
      _reading = false;
    }
  }
}

/// Completed local data is retained; requireFor is an actual current check.
final class WebDocsOriginalButtonRoleSurfaceRead {
  WebDocsOriginalButtonRoleSurfaceRead._(
    this.surface,
    this.sample,
    this.record,
  );
  final WebDocsOriginalButtonRoleSurface surface;
  final WebButtonConsumedSample sample;
  final DocsSurfaceCaptureRecord record;

  void requireFor(
    WebDocsOriginalButtonRoleSurface actual,
    DocsSurfaceCaptureRequest request,
  ) {
    try {
      if (!identical(actual, surface) || !identical(sample.surface, surface)) {
        surface._fail('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_SAMPLE');
      }
      surface.requireCurrent();
      surface.recipe.requireRequest(request);
      sample.requireCurrent();
    } on Object {
      surface._retired = true;
      WebDocsOriginalButtonRoleSurface._failedBindings[surface
              .componentElement] =
          true;
      rethrow;
    }
  }
}

// Traverse only the actual Button-owned path. Supplied leading/trailing
// declarations are opaque stops, including the original destructive icon.
Element _originalLabelElement(Element root, coui.Button button) {
  final label = button.child;
  if (identical(label, button.leading) || identical(label, button.trailing)) {
    throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_AMBIGUOUS_LABEL_SLOT');
  }
  final matches = <Element>[];
  void visit(Element element) {
    final declaration = element.component;
    if (identical(declaration, button.leading) ||
        identical(declaration, button.trailing)) {
      return;
    }
    if (identical(declaration, label)) {
      matches.add(element);
      return;
    }
    element.visitChildren(visit);
  }

  root.visitChildren(visit);
  if (matches.length != 1) {
    throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_AMBIGUOUS_LABEL_OWNER');
  }
  return matches.single;
}

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' show Element, Widget;

import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/source/docs_original_button_role.dart';
import 'docs_button_consumed_padding.dart';
import 'docs_button_consumed_sample.dart';
import 'docs_button_consumed_surface.dart';

/// Consumed channels of one retained original SizeSpec or Card Button role.
///
/// The caller must retain the actual normal factory return and its role edges.
/// This adapter never finds an entry by type, rebuilds it, or authenticates it.
final class NativeDocsOriginalButtonRoleSurface
    implements NativeButtonConsumedSurface {
  NativeDocsOriginalButtonRoleSurface._(
    this._paintInput,
    this._paintDeclaration,
    this._textDeclaration,
    this._content,
    this._coordinateRoot,
    this._requireOriginalRoleCurrent, {
    required this.recipe,
    required this.componentElement,
    required this.button,
    required this.geometry,
    required this.paintElement,
    required this.paint,
    required this.textElement,
    required this.text,
    required List<Widget> contentInputs,
    required List<RenderObject> renderPath,
    required this.opacityPath,
    required this.focusRing,
  }) : _contentInputs = List.unmodifiable(contentInputs),
       _renderPath = List.unmodifiable(renderPath);

  factory NativeDocsOriginalButtonRoleSurface.bind({
    required DocsOriginalButtonRoleRecipe recipe,
    required Element originalButtonElement,
    required coui.Button originalButton,
    required RenderBox frameCoordinateRoot,
    required void Function() requireOriginalRoleCurrent,
  }) {
    recipe.requireCurrent();
    requireOriginalRoleCurrent();
    final label = originalButton.child;
    if (originalButton.runtimeType != coui.Button ||
        !originalButtonElement.mounted ||
        originalButtonElement.dirty ||
        !identical(originalButtonElement.widget, originalButton)) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_ORIGINAL_OWNER_REQUIRED');
    }
    if (label is! coui.Text || label.data == null || label.textSpan != null) {
      throw UnsupportedError(
        'DOCS_ORIGINAL_BUTTON_ROLE_UNSUPPORTED: non-plain Button child',
      );
    }
    final textElement = _originalLabelElement(
      originalButtonElement,
      originalButton,
    );
    final geometry = originalButtonElement.findRenderObject();
    final text = textElement.findRenderObject();
    final content = nativeButtonProductionContent(
      originalButtonElement,
      originalButton,
    );
    final painted = nativeButtonProductionPaint(
      originalButtonElement,
      originalButton,
    );
    final paint = painted.renderObject;
    if (geometry is! RenderBox ||
        !geometry.attached ||
        !geometry.hasSize ||
        text is! RenderParagraph ||
        !text.attached ||
        !text.hasSize ||
        paint is! RenderDecoratedBox ||
        !paint.attached ||
        !frameCoordinateRoot.attached ||
        !frameCoordinateRoot.hasSize) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_UNPROVED_OWNERS');
    }
    final result = NativeDocsOriginalButtonRoleSurface._(
      painted.widget,
      paint.decoration,
      text.text,
      content,
      frameCoordinateRoot,
      requireOriginalRoleCurrent,
      recipe: recipe,
      componentElement: originalButtonElement,
      button: originalButton,
      geometry: geometry,
      paintElement: painted,
      paint: paint,
      textElement: textElement,
      text: text,
      contentInputs: [
        content.focus.widget,
        content.interaction.widget,
        content.content.widget,
      ],
      renderPath: _path(geometry, frameCoordinateRoot),
      opacityPath: NativeButtonConsumedOpacityPath.bind(
        component: originalButtonElement,
        button: originalButton,
        geometry: geometry,
        paintElement: painted,
        paint: paint,
      ),
      focusRing: NativeButtonConsumedFocusRing.bind(
        component: originalButtonElement,
        button: originalButton,
        geometry: geometry,
      ),
    )..requireCurrent();
    return result;
  }

  final DocsOriginalButtonRoleRecipe recipe;
  final Element componentElement;
  @override
  final coui.Button button;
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
  final RenderBox _coordinateRoot;
  final List<RenderObject> _renderPath;
  final void Function() _requireOriginalRoleCurrent;
  @override
  final NativeButtonConsumedOpacityPath opacityPath;
  @override
  final NativeButtonConsumedFocusRing focusRing;
  NativeDocsOriginalButtonRoleSurfaceRead? _completedRead;
  bool _checking = false;
  bool _reading = false;
  bool _retired = false;

  @override
  Element get interactionElement => _content.interaction;
  @override
  RenderObject get captureCoordinateRoot {
    requireCurrent();
    return _coordinateRoot;
  }

  static List<RenderObject> _path(RenderObject child, RenderBox root) {
    final path = <RenderObject>[];
    final seen = Set<RenderObject>.identity();
    for (
      RenderObject? current = child;
      current != null;
      current = current.parent
    ) {
      if (!seen.add(current)) {
        throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_RENDER_CYCLE');
      }
      path.add(current);
      if (identical(current, root)) return path;
    }
    throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_FRAME');
  }

  void _requireOpen() {
    if (_retired) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_RETIRED');
    }
  }

  @override
  void requireCurrent() {
    _requireOpen();
    if (_checking) {
      _retired = true;
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_REENTRANT');
    }
    _checking = true;
    try {
      recipe.requireCurrent();
      _requireOriginalRoleCurrent();
      _requireOpen();
      final content = nativeButtonProductionContent(componentElement, button);
      final path = _path(geometry, _coordinateRoot);
      if (!componentElement.mounted ||
          componentElement.dirty ||
          !identical(componentElement.widget, button) ||
          !identical(content.focus, _content.focus) ||
          !identical(content.interaction, _content.interaction) ||
          !identical(content.content, _content.content) ||
          !identical(content.focus.widget, _contentInputs[0]) ||
          !identical(content.interaction.widget, _contentInputs[1]) ||
          !identical(content.content.widget, _contentInputs[2]) ||
          !identical(
            _originalLabelElement(componentElement, button),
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
          !geometry.attached ||
          !geometry.hasSize ||
          !paint.attached ||
          !text.attached ||
          !_coordinateRoot.attached ||
          !_coordinateRoot.hasSize ||
          path.length != _renderPath.length ||
          path.indexed.any((row) => !identical(row.$2, _renderPath[row.$1]))) {
        throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_CHANGED');
      }
      opacityPath.requireCurrent();
      focusRing.requireCurrent();
      recipe.requireCurrent();
      _requireOriginalRoleCurrent();
      _requireOpen();
    } on Object {
      _retired = true;
      rethrow;
    } finally {
      _checking = false;
    }
  }

  /// Reuses the existing used-object sampler and its field-specific unknowns.
  NativeDocsOriginalButtonRoleSurfaceRead read({
    required String actualPhase,
    DocsSurfaceCaptureRequest? request,
  }) {
    _requireOpen();
    final actualRequest = request ?? recipe.request;
    if (_reading) {
      _retired = true;
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_REENTRANT');
    }
    final held = _completedRead;
    if (held != null) {
      if (held.record.readEvent?['actualPhase'] != actualPhase) {
        throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_READ_PHASE_CHANGED');
      }
      held.requireFor(this, actualRequest);
      return held;
    }
    _reading = true;
    try {
      recipe.requireRequest(actualRequest);
      requireCurrent();
      final padding = NativeButtonConsumedPadding.bind(surface: this);
      final sample = NativeButtonConsumedSample.read(this, padding: padding)
        ..requireCurrent();
      recipe.requireRequest(actualRequest);
      final record = actualRequest.sampled(
        platform: 'flutter',
        values: sample.values,
        unproved: sample.unproved,
        raw: sample.raw,
        ownerEvidence: {
          ...recipe.declaration(),
          'entry': 'actual-original-documentation-Button-role',
          'plainTextRole': 'retained-Button.child/RichText/RenderParagraph',
          'paintRole': 'production-Clickable-content/unique-DecoratedBox',
          'paddingRole': 'current-Container/Padding/RenderPadding',
          'coordinateOrigin': 'actual-original-documentation-frame-RenderBox',
          'roleCurrentAroundRead': true,
          'wholePaintExtentProved': false,
        },
        actualPhase: actualPhase,
      );
      final result = NativeDocsOriginalButtonRoleSurfaceRead._(
        this,
        padding,
        sample,
        DocsSurfaceCaptureRecord.fromJson(
          record.toJson(),
          request: actualRequest,
        ),
      );
      return _completedRead = result;
    } on Object {
      _retired = true;
      rethrow;
    } finally {
      _reading = false;
    }
  }
}

/// The completed record survives later revocation; it cannot regain currency.
final class NativeDocsOriginalButtonRoleSurfaceRead {
  NativeDocsOriginalButtonRoleSurfaceRead._(
    this.surface,
    this.padding,
    this.sample,
    this.record,
  );
  final NativeDocsOriginalButtonRoleSurface surface;
  final NativeButtonConsumedPadding padding;
  final NativeButtonConsumedSample sample;
  final DocsSurfaceCaptureRecord record;

  void requireFor(
    NativeDocsOriginalButtonRoleSurface actual,
    DocsSurfaceCaptureRequest request,
  ) {
    if (!identical(actual, surface) ||
        !identical(sample.surface, surface) ||
        !identical(padding.surface, surface)) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_SAMPLE');
    }
    surface.recipe.requireRequest(request);
    try {
      sample.requireCurrent();
    } on Object {
      surface._retired = true;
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
    final declaration = element.widget;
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

import 'dart:convert';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/flutter_scene.dart';
import 'package:docs_core/internal/preview/flutter_stage.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show
        Center,
        ConstrainedBox,
        Container,
        Directionality,
        Element,
        Localizations,
        RenderObjectElement,
        View,
        Widget;

import '../../../../tool/parity/src/model/docs_variant_row_body.dart';

/// One genuine normal scene return, not a new measurement-frame recipe.
/// Only the outer scene entry call is counted. The normal DocsStage builds its
/// own selection through the framework; this helper never replays that factory.
final class NativeDocsVariantRowBody {
  NativeDocsVariantRowBody._(
    this.bodyCase,
    this.scene,
    this.stage,
    this.sceneFactoryCalls,
  );

  factory NativeDocsVariantRowBody.create({
    required DocsVariantRowBodyCase bodyCase,
    required DocsScene scene,
  }) {
    bodyCase.requireScene(scene);
    if (!bodyCase.supportsBody) {
      throw StateError('DOCS_VARIANT_ROW_BODY_UNSUPPORTED');
    }
    var calls = 0;
    final result = renderFlutterScene(scene);
    calls++;
    if (result is! DocsStage ||
        !identical(result.attributes, scene.attributes) ||
        !result.compact ||
        result.flatBottom) {
      throw StateError('DOCS_VARIANT_ROW_BODY_NORMAL_RETURN_CHANGED');
    }
    return NativeDocsVariantRowBody._(bodyCase, scene, result, calls);
  }

  final DocsVariantRowBodyCase bodyCase;
  final DocsScene scene;
  final DocsStage stage;
  final int sceneFactoryCalls;
  NativeDocsVariantRowBodyWitness? _witness;

  /// Binds once to the actual normal stage, without a mount or layout action.
  NativeDocsVariantRowBodyWitness bind({required Element stageElement}) {
    final held = _witness;
    if (held != null) {
      if (!identical(held.stageElement, stageElement)) {
        throw StateError('DOCS_VARIANT_ROW_BODY_FOREIGN_MOUNT');
      }
      held.requireCurrent();
      return held;
    }
    return _witness = NativeDocsVariantRowBodyWitness._(this, stageElement);
  }
}

/// Cached actual public mounted edges of one normal VariantRow body.
/// This observes no selected-component field or whole-paint extent.
final class NativeDocsVariantRowBodyWitness {
  NativeDocsVariantRowBodyWitness._(this.input, this.stageElement) {
    _held = _read(input, stageElement);
  }

  final NativeDocsVariantRowBody input;
  final Element stageElement;
  late final _BodyRead _held;
  Element get returnElement => _held.returnElement;
  Widget get originalReturn => _held.originalReturn;

  void requireFor(NativeDocsVariantRowBodyWitness witness) {
    if (!identical(this, witness)) {
      throw StateError('DOCS_VARIANT_ROW_BODY_FOREIGN_WITNESS');
    }
    requireCurrent();
  }

  void requireCurrent() {
    final current = _read(input, stageElement);
    if (!_sameObjects(_held.objects, current.objects) ||
        _held.json != current.json) {
      throw StateError('DOCS_VARIANT_ROW_BODY_CHANGED');
    }
  }

  /// Checkpoint values belong to the caller's actual local read barrier.
  /// Reads this witness's actual normal return. These are data facts only;
  /// no caller-provided declaration, verifier, renderer or component is used.
  Map<String, Object?> readAuthoredButtonDeclaration() {
    requireCurrent();
    final original = _held.originalReturn;
    if (original is! coui.Button) {
      throw StateError('DOCS_AUTHORED_CASE_NORMAL_BUTTON_REQUIRED');
    }
    final child = original.child;
    if (child is! coui.Text) {
      throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_TEXT_REQUIRED');
    }
    final declaredTextInputs = <String, Object?>{
      'style': child.style,
      'textSpan': child.textSpan,
      'softWrap': child.softWrap,
      'overflow': child.overflow,
      'maxLines': child.maxLines,
      'textAlign': child.textAlign,
      'textDirection': child.textDirection,
      'locale': child.locale,
      'semanticsLabel': child.semanticsLabel,
      'textScaler': child.textScaler,
    };
    // These are actual public constructor facts of this exact held child.
    // No computed style, private SDK access or inferred font/frame proof.
    if (declaredTextInputs.values.any((value) => value != null) ) {
      throw StateError('DOCS_AUTHORED_CASE_TEXT_OVERRIDE_UNSUPPORTED');
    }
    String? iconId(Object? value) {
      if (value == null) return null;
      if (value is! coui.Icon || value.iconStyle != null) {
        throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_ICON_REQUIRED');
      }
      return value.icon.id;
    }
    final facts = <String, Object?>{
      'component': 'button',
      'variant': original.variant.name,
      'size': original.size.name,
      'shape': original.shape.name,
      'role': original.role.name,
      'enabledDeclaration': original.enabled,
      'expanded': original.expanded,
      'href': original.href,
      'external': original.external,
      'hasOnPressed': original.onPressed != null,
      'hasButtonStyleOverride': original.buttonStyle != null,
      'hasAlignmentOverride': original.alignment != null,
      'hasMarginAlignmentOverride': original.marginAlignment != null,
      'disableTransition': original.disableTransition,
      'disableFocusOutline': original.disableFocusOutline,
      'disableHoverEffect': original.disableHoverEffect,
      'leadingIconId': iconId(original.leading),
      'trailingIconId': iconId(original.trailing),
      'childKind': 'plain-CoUI-Text',
      'childText': child.data,
      'childDeclaredInputs': declaredTextInputs,
    };
    final literal = jsonEncode(facts);
    requireCurrent();
    if (!identical(_held.originalReturn, original) ||
        !identical(original.child, child)) {
      throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_RETURN_CHANGED');
    }
    return (jsonDecode(literal) as Map).cast<String, Object?>();
  }

  DocsVariantRowBodyRow read({required Map<String, Object?> checkpoint}) {
    requireCurrent();
    final row = input.bodyCase.read(
      platform: 'flutter',
      bodyFacts: _held.facts,
      checkpoint: checkpoint,
    );
    requireCurrent();
    return row;
  }
}

_BodyRead _read(NativeDocsVariantRowBody input, Element stageElement) {
  input.bodyCase.requireScene(input.scene);
  if (!stageElement.mounted ||
      !identical(stageElement.widget, input.stage) ||
      !identical(input.stage.attributes, input.scene.attributes) ||
      !input.stage.compact ||
      input.stage.flatBottom) {
    throw StateError('DOCS_VARIANT_ROW_BODY_DECLARATION_CHANGED');
  }
  final read = _BodyRead()..hold(stageElement);
  // The stage may survive a keyed ancestor move. Retain its actual public
  // ancestry too, rather than accepting the same child at a different owner.
  stageElement.visitAncestorElements((element) {
    read.hold(element);
    return true;
  });
  final constrainedElement = read.only(stageElement);
  final containerElement = read.only(constrainedElement);
  final constrained = constrainedElement.widget;
  final container = containerElement.widget;
  if (constrained is! ConstrainedBox ||
      container is! Container ||
      !identical(constrained.child, container)) {
    throw StateError('DOCS_VARIANT_ROW_BODY_STAGE_EDGE_CHANGED');
  }
  final center = container.child;
  if (center is! Center || center.child == null) {
    throw StateError('DOCS_VARIANT_ROW_BODY_CENTER_MISSING');
  }
  if (center.child is! coui.Button) {
    throw StateError('DOCS_VARIANT_ROW_BODY_NORMAL_BUTTON_RETURN_REQUIRED');
  }
  final centerElement = read.declared(containerElement, center);
  final returnedElement = read.only(centerElement);
  if (!identical(returnedElement.widget, center.child)) {
    throw StateError('DOCS_VARIANT_ROW_BODY_RETURN_EDGE_CHANGED');
  }
  read
    ..returnElement = returnedElement
    ..originalReturn = returnedElement.widget;
  final stageBox = constrainedElement.findRenderObject();
  final selectedBox = returnedElement.findRenderObject();
  if (stageBox is! RenderConstrainedBox ||
      selectedBox is! RenderBox ||
      stageBox.additionalConstraints != constrained.constraints) {
    throw StateError('DOCS_VARIANT_ROW_BODY_RENDER_EDGE_CHANGED');
  }
  for (final box in <RenderBox>[stageBox, selectedBox]) {
    if (!box.attached || !box.hasSize) {
      throw StateError('DOCS_VARIANT_ROW_BODY_NOT_LAID_OUT');
    }
    assert(() {
      if (box.debugNeedsLayout) {
        throw StateError('DOCS_VARIANT_ROW_BODY_LAYOUT_PENDING');
      }
      return true;
    }(), 'Read only after the actual caller layout barrier.');
  }
  var root = stageElement;
  stageElement.visitAncestorElements((element) {
    root = element;
    return true;
  });
  var stageMounts = 0;
  var returnMounts = 0;
  void count(Element element) {
    if (identical(element.widget, input.stage)) stageMounts++;
    if (identical(element.widget, center.child)) returnMounts++;
    element.visitChildren(count);
  }

  count(root);
  if (stageMounts != 1 || returnMounts != 1) {
    throw StateError('DOCS_VARIANT_ROW_BODY_DUPLICATE_MOUNT');
  }
  final theme = coui.Theme.of(stageElement);
  final surfaceStyle = coui.SurfaceStyleScope.of(stageElement);
  if (theme.coreBrightness.name !=
          input.bodyCase.originalRequest.descriptor['theme'] ||
      surfaceStyle.name !=
          input.bodyCase.originalRequest.descriptor['surfaceStyle']) {
    throw StateError('DOCS_VARIANT_ROW_BODY_ENVIRONMENT_CHANGED');
  }
  read.objects.addAll([stageBox, selectedBox, theme]);
  final view = View.of(stageElement);
  final locale = Localizations.maybeLocaleOf(stageElement);
  read.facts = <String, Object?>{
    'normalEntry': 'renderFlutterScene',
    'sceneFactoryCalls': input.sceneFactoryCalls,
    'retainedBodyMounted': true,
    'retainedSelectionMounted': true,
    'originalSelection': input.scene.selections.single.toJson(),
    'stage': {
      'widgetType': input.stage.runtimeType.toString(),
      'compact': input.stage.compact,
      'flatBottom': input.stage.flatBottom,
      'attributes': Map<String, String>.of(input.stage.attributes),
      'minimumHeight': _finite(constrained.constraints.minHeight),
      'logicalSize': _size(stageBox.size),
    },
    'selectedReturn': {
      'widgetType': center.child.runtimeType.toString(),
      'mountedInstances': returnMounts,
      'logicalSize': _size(selectedBox.size),
    },
    'context': {
      'textDirection': Directionality.of(stageElement).name,
      'themeBrightness': theme.coreBrightness.name,
      'surfaceStyle': surfaceStyle.name,
      'locale': locale?.toLanguageTag(),
      'physicalViewSize': _size(view.physicalSize),
      'devicePixelRatio': _finite(view.devicePixelRatio),
    },
  };
  read.json = jsonEncode(read.facts);
  return read;
}

final class _BodyRead {
  final objects = <Object>[];
  late Element returnElement;
  late Widget originalReturn;
  late Map<String, Object?> facts;
  late String json;

  void hold(Element element) {
    if (!element.mounted) {
      throw StateError('DOCS_VARIANT_ROW_BODY_DETACHED');
    }
    objects.addAll([element, element.widget]);
    if (element is RenderObjectElement) objects.add(element.renderObject);
  }

  Element only(Element root) {
    final children = <Element>[];
    root.visitChildren(children.add);
    if (children.length != 1) {
      throw StateError('DOCS_VARIANT_ROW_BODY_CHILD_COUNT_CHANGED');
    }
    hold(children.single);
    return children.single;
  }

  Element declared(Element root, Widget declaration) {
    final matches = <Element>[];
    void visit(Element element) {
      if (identical(element.widget, declaration)) {
        matches.add(element);
      } else {
        element.visitChildren(visit);
      }
    }

    root.visitChildren(visit);
    if (matches.length != 1) {
      throw StateError('DOCS_VARIANT_ROW_BODY_DECLARED_CHILD_CHANGED');
    }
    final path = <Element>[];
    var reached = false;
    matches.single.visitAncestorElements((element) {
      if (identical(element, root)) {
        reached = true;
        return false;
      }
      path.add(element);
      return true;
    });
    if (!reached) {
      throw StateError('DOCS_VARIANT_ROW_BODY_FOREIGN_CHILD');
    }
    path.reversed.forEach(hold);
    hold(matches.single);
    return matches.single;
  }
}

bool _sameObjects(List<Object> before, List<Object> after) =>
    before.length == after.length &&
    before.indexed.every((entry) => identical(entry.$2, after[entry.$1]));

double _finite(double value) {
  if (!value.isFinite) {
    throw StateError('DOCS_VARIANT_ROW_BODY_NONFINITE');
  }
  return value;
}

Map<String, double> _size(Size size) => {
  'width': _finite(size.width),
  'height': _finite(size.height),
};

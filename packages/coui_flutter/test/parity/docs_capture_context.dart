import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../../../tool/parity/src/model/docs_surface_context_audit.dart';
import 'docs_capture_sample.dart';
import 'docs_text_role_output.dart';

/// Passive context of the already-read, selected Button's actual render roles.
///
/// It does not lay out a widget, infer capture inputs, or establish a frame or
/// cross-engine correspondence. Scheduler observations belong to this local
/// read and are deliberately excluded from cached stable-input currentness.
final class NativeDocsCaptureContext {
  NativeDocsCaptureContext._(this.sample, this._initial, this.facts);

  factory NativeDocsCaptureContext.read(NativeDocsCaptureSample sample) {
    final initial = _read(sample);
    final scheduler = SchedulerBinding.instance;
    const schedulerLimit =
        'Local scheduler facts do not prove a shared frame '
        'or resource readiness.';
    const constraintsLimit =
        'Incoming constraints do not prove parent allocation '
        'or CSS correspondence.';
    final facts = DocsSurfaceContextFacts(
      platform: 'flutter',
      origin: 'native-selected-button-render-context-v1',
      facts: initial.json,
      checkpoint: {
        'origin': 'synchronous read after NativeDocsCaptureSample',
        'schedulerPhase': scheduler.schedulerPhase.name,
        'hasScheduledFrame': scheduler.hasScheduledFrame,
        'transientCallbackCount': scheduler.transientCallbackCount,
        'framesEnabled': scheduler.framesEnabled,
        'frameId': null,
        'sourceProofId': null,
      },
      limitations: const [
        schedulerLimit,
        constraintsLimit,
        'View, ambient, and raster/pin origins are not interchangeable.',
        'An arbitrary TextScaler mapping is not reconstructed from samples.',
        'Source authentication and pair eligibility remain unproved.',
      ],
    );
    return NativeDocsCaptureContext._(sample, initial, facts)..requireCurrent();
  }

  final NativeDocsCaptureSample sample;
  final _ContextState _initial;
  final DocsSurfaceContextFacts facts;

  /// Defensive JSON data; local owner/scaler pointers never enter the wire.
  Map<String, Object?> get raw => facts.toJson();

  void requireFor(NativeDocsCaptureSample actualSample) {
    if (!identical(actualSample, sample)) {
      throw StateError('DOCS_CAPTURE_CONTEXT_FOREIGN_SAMPLE');
    }
    requireCurrent();
  }

  void requireCurrent() {
    final current = _read(sample);
    if (jsonEncode(current.json) != jsonEncode(_initial.json) ||
        current.identities.length != _initial.identities.length ||
        current.identities.indexed.any(
          (entry) => !identical(
            entry.$2,
            _initial.identities[entry.$1],
          ),
        )) {
      throw StateError('DOCS_CAPTURE_CONTEXT_CHANGED');
    }
  }
}

final class _ContextState {
  const _ContextState(this.json, this.identities);

  final Map<String, Object?> json;
  final List<Object?> identities;
}

final class _RoleState {
  const _RoleState(this.json, this.identities, this.view);

  final Map<String, Object?> json;
  final List<Object?> identities;
  final RenderView? view;
}

_ContextState _read(NativeDocsCaptureSample sample) {
  sample.requireCurrent();
  final surface = sample.surface;
  final geometry = _role(surface.componentElement, surface.geometry);
  final paint = _role(surface.paintElement, surface.paint);
  final text = _role(surface.textElement, surface.text);
  if (!identical(geometry.view, paint.view) ||
      !identical(geometry.view, text.view)) {
    throw StateError('DOCS_CAPTURE_CONTEXT_RENDER_DESTINATION_CHANGED');
  }

  // This is the exact already-owned paragraph's mounted declaration, not a
  // first/nearest Text or a root inherited style used as a measured value.
  final textOwners = <RenderObjectElement>[];
  void visit(Element element) {
    if (element is RenderObjectElement &&
        identical(element.renderObject, surface.text)) {
      textOwners.add(element);
    }
    element.visitChildren(visit);
  }

  visit(surface.textElement);
  if (textOwners.length != 1 || textOwners.single.widget is! RichText) {
    throw StateError('DOCS_CAPTURE_CONTEXT_TEXT_OWNER_CHANGED');
  }
  final textOwner = textOwners.single;
  final declaration = textOwner.widget as RichText;
  final directionElement = textOwner
      .getElementForInheritedWidgetOfExactType<Directionality>();
  final inheritedDirection = directionElement?.widget as Directionality?;
  final declaredDirection =
      declaration.textDirection ?? inheritedDirection?.textDirection;
  if (declaredDirection == null ||
      declaredDirection != surface.text.textDirection ||
      declaration.textScaler != surface.text.textScaler ||
      declaration.text != surface.text.text) {
    throw StateError('DOCS_CAPTURE_CONTEXT_TEXT_DECLARATION_CHANGED');
  }

  final view = geometry.view;
  final configuration = view?.hasConfiguration == true
      ? view!.configuration
      : null;
  final physicalView = view?.flutterView;
  final json = <String, Object?>{
    'roleOutput': NativeDocsTextRoleOutput.read(sample: sample).raw,
    'roles': {
      'geometry': geometry.json,
      'paint': paint.json,
      'text': text.json,
    },
    'usedParagraph': {
      'direction': surface.text.textDirection.name,
      'declaredDirection': declaration.textDirection?.name,
      'ambientAtRichTextDirection': inheritedDirection?.textDirection.name,
      'textScaler': _scaler(surface.text.textScaler),
    },
    'renderView': view == null
        ? _unavailable('The actual render-parent chain has no RenderView.')
        : {
            'available': true,
            'origin': 'owned RenderBox public parent chain',
            'logicalSize': _size(view.size),
            'configuration': configuration == null
                ? _unavailable('RenderView has no configuration.')
                : {
                    'available': true,
                    'devicePixelRatio': configuration.devicePixelRatio,
                    'logicalConstraints': _constraints(
                      configuration.logicalConstraints,
                    ),
                    'physicalConstraints': _constraints(
                      configuration.physicalConstraints,
                    ),
                  },
            'physicalView': {
              'origin': 'actual RenderView.flutterView',
              'viewId': physicalView!.viewId,
              'devicePixelRatio': physicalView.devicePixelRatio,
              'physicalSize': _size(physicalView.physicalSize),
            },
          },
    'producerInputs': {
      'integerWidthPin': _unavailable(
        'No authenticated producer callsite input is supplied to this reader.',
      ),
      'rasterPixelRatio': _unavailable(
        'A raster ratio cannot be inferred from layout or output dimensions.',
      ),
    },
  };
  sample.requireCurrent();
  return _ContextState(json, [
    ...geometry.identities,
    ...paint.identities,
    ...text.identities,
    textOwner,
    declaration,
    declaration.text,
    declaration.textScaler,
    directionElement,
    inheritedDirection,
    surface.text.textScaler,
    view,
    physicalView,
    configuration,
  ]);
}

_RoleState _role(Element selectedElement, RenderBox box) {
  if (!selectedElement.mounted ||
      !identical(selectedElement.findRenderObject(), box) ||
      !box.attached ||
      !box.hasSize ||
      box.owner == null) {
    throw StateError('DOCS_CAPTURE_CONTEXT_ROLE_CHANGED');
  }
  final chain = <RenderObject>[];
  RenderObject? current = box;
  RenderView? view;
  while (current != null) {
    if (chain.any((ancestor) => identical(ancestor, current))) {
      throw StateError('DOCS_CAPTURE_CONTEXT_RENDER_PARENT_CYCLE');
    }
    if (!current.attached) {
      throw StateError('DOCS_CAPTURE_CONTEXT_RENDER_PARENT_DETACHED');
    }
    chain.add(current);
    if (current is RenderView) view = current;
    current = current.parent;
  }
  final directionElement = selectedElement
      .getElementForInheritedWidgetOfExactType<Directionality>();
  final direction = directionElement?.widget as Directionality?;
  final mediaElement = selectedElement
      .getElementForInheritedWidgetOfExactType<MediaQuery>();
  final media = mediaElement?.widget as MediaQuery?;
  final parent = box.parent;
  return _RoleState(
    {
      'incomingConstraints': _constraints(box.constraints),
      'ambientDirection': direction?.textDirection.name,
      'ambientMediaQuery': media == null
          ? _unavailable('No actual MediaQuery inherited declaration.')
          : {
              'available': true,
              'origin': 'selected Element inherited MediaQuery.data',
              'devicePixelRatio': media.data.devicePixelRatio,
              'logicalSize': _size(media.data.size),
              'textScaler': _scaler(media.data.textScaler),
            },
      'renderParent': parent is RenderBox
          ? {
              'kind': 'render-box',
              'incomingConstraints': _constraints(parent.constraints),
            }
          : {'kind': parent == null ? 'absent' : 'other-render-object'},
      'renderAncestorCount': chain.length - 1,
      'renderViewReached': view != null,
    },
    [
      selectedElement,
      selectedElement.widget,
      box,
      box.owner,
      ...chain,
      directionElement,
      direction,
      mediaElement,
      media,
      media?.data.textScaler,
    ],
    view,
  );
}

Map<String, Object?> _constraints(BoxConstraints value) {
  if (!value.isNormalized) {
    throw StateError('DOCS_CAPTURE_CONTEXT_CONSTRAINTS_NOT_NORMALIZED');
  }
  Map<String, Object?> bound(double actual) => actual == double.infinity
      ? const DocsContextBound.unbounded().toJson()
      : DocsContextBound.finite(actual).toJson();
  return {
    'minWidth': bound(value.minWidth),
    'maxWidth': bound(value.maxWidth),
    'minHeight': bound(value.minHeight),
    'maxHeight': bound(value.maxHeight),
  };
}

Map<String, Object?> _scaler(TextScaler actual) => {
  'publicNoScalingConstant': identical(actual, TextScaler.noScaling),
  'mapping': identical(actual, TextScaler.noScaling)
      ? 'observed-public-noScaling-constant'
      : 'unproved-arbitrary-scaling-function',
};

Map<String, Object?> _size(Size actual) => {
  'width': actual.width,
  'height': actual.height,
};

Map<String, Object?> _unavailable(String reason) => {
  'available': false,
  'reason': reason,
};

import 'dart:convert';

import 'package:flutter/rendering.dart';

import 'docs_capture_sample.dart';

/// Additive output facts from the sample's retained, already laid-out owners.
/// These facts do not change the v1 style scalars or prove a shared frame/crop.
final class NativeDocsTextRoleOutput {
  NativeDocsTextRoleOutput._(this.sample, this._read);

  factory NativeDocsTextRoleOutput.read({
    required NativeDocsCaptureSample sample,
  }) {
    _requireLaidOut(sample);
    sample.requireCurrent();
    final read = _readOutput(sample);
    sample.requireCurrent();
    return NativeDocsTextRoleOutput._(sample, read)..requireCurrent();
  }

  final NativeDocsCaptureSample sample;
  final _OutputRead _read;

  /// A detached copy; changing it cannot change the held facts.
  Map<String, Object?> get raw =>
      (jsonDecode(_read.json) as Map).cast<String, Object?>();

  void requireCurrent() {
    _requireLaidOut(sample);
    sample.requireCurrent();
    final current = _readOutput(sample);
    sample.requireCurrent();
    if (!identical(current.view, _read.view) ||
        !identical(current.scaler, _read.scaler) ||
        current.parents.length != _read.parents.length ||
        current.parents.indexed.any(
          (item) => !identical(item.$2, _read.parents[item.$1]),
        ) ||
        current.json != _read.json) {
      throw StateError('DOCS_TEXT_ROLE_OUTPUT_CHANGED');
    }
  }
}

void _requireLaidOut(NativeDocsCaptureSample sample) {
  for (final box in [
    sample.surface.geometry,
    sample.surface.paint,
    sample.surface.text,
  ]) {
    if (!box.attached || !box.hasSize) {
      throw StateError('DOCS_TEXT_ROLE_OUTPUT_NOT_LAID_OUT');
    }
    // debugNeedsLayout is deliberately not claimed as a release-mode fact.
    assert(
      () {
        if (box.debugNeedsLayout) {
          throw StateError('DOCS_TEXT_ROLE_OUTPUT_LAYOUT_PENDING');
        }
        return true;
      }(),
      'Cached output must be read after the actual debug layout settles.',
    );
  }
}

_OutputRead _readOutput(NativeDocsCaptureSample sample) {
  _requireLaidOut(sample);
  final surface = sample.surface;
  final paragraph = surface.text;
  final geometryParents = _parentsToView(surface.geometry);
  final view = geometryParents.last as RenderView;
  final parents = <RenderObject>[...geometryParents];
  for (final box in [surface.paint, paragraph]) {
    final roleParents = _parentsToView(box);
    if (!identical(roleParents.last, view)) {
      throw StateError('DOCS_TEXT_ROLE_OUTPUT_FOREIGN_RENDER_VIEW');
    }
    parents.addAll(roleParents);
  }
  var debugLayoutCheckAvailable = false;
  assert(
    () {
      debugLayoutCheckAvailable = true;
      return true;
    }(),
    'The debug-mode availability probe must complete.',
  );
  final behavior = paragraph.textHeightBehavior;
  final strut = paragraph.strutStyle;
  const paintBoundsLimit =
      'paintBounds is each owner-reported local bound, not glyph ink or the '
      'whole selected component paint extent.';
  const layoutQueryLimit =
      'No layout, dry layout, build, TextPainter, or selection query is '
      'invoked.';
  final json = <String, Object?>{
    'quantity': 'docs-owned-role-output-v1',
    'platform': 'flutter',
    'roles': {
      'geometry': _role(surface.geometry, view),
      'paint': _role(surface.paint, view),
      'text': _role(paragraph, view),
    },
    'paragraph': {
      'text': paragraph.text.toPlainText(),
      'allocatedRenderBoxSize': _size(paragraph.size),
      'cachedLaidOutTextSize': _size(paragraph.textSize),
      'didExceedMaxLines': paragraph.didExceedMaxLines,
      'layoutInputs': {
        'textAlign': paragraph.textAlign.name,
        'textDirection': paragraph.textDirection.name,
        'softWrap': paragraph.softWrap,
        'overflow': paragraph.overflow.name,
        'maxLines': paragraph.maxLines,
        'locale': paragraph.locale?.toLanguageTag(),
        'textWidthBasis': paragraph.textWidthBasis.name,
        'textHeightBehavior': behavior == null
            ? null
            : {
                'applyHeightToFirstAscent': behavior.applyHeightToFirstAscent,
                'applyHeightToLastDescent': behavior.applyHeightToLastDescent,
                'leadingDistribution': behavior.leadingDistribution.name,
              },
        'strutStyle': strut == null
            ? null
            : {
                'fontFamily': strut.fontFamily,
                'fontFamilyFallback': strut.fontFamilyFallback,
                'fontSize': strut.fontSize,
                'height': strut.height,
                'leadingDistribution': strut.leadingDistribution?.name,
                'fontWeight': strut.fontWeight?.value,
                'fontStyle': strut.fontStyle?.name,
                'leading': strut.leading,
                'forceStrutHeight': strut.forceStrutHeight,
              },
      },
      'lineMetrics': {
        'availability': 'unavailable',
        'reason':
            'RenderParagraph exposes no public retained line-metrics API.',
      },
      'selectionBoxes': {
        'availability': 'unavailable',
        'reason':
            'Not queried: the public selection API can ensure its '
            'existing text-layout cache; selection boxes are not line metrics.',
      },
      'baseline': {
        'availability': 'unavailable',
        'reason':
            'RenderBox baseline queries require the parent layout/paint '
            'calling context; this sampler is an external read.',
      },
    },
    'debugLayoutCheckAvailable': debugLayoutCheckAvailable,
    'physicalCoordinates': {
      'availability': 'unavailable',
      'reason':
          'No FlutterView physical projection is performed. The retained '
          'RenderView-local transform below uses logical pixels.',
    },
    'sourceAuthenticated': false,
    'sharedFrameProved': false,
    'wholePaintExtentProved': false,
    'cropCorrespondenceProved': false,
    'limitations': [
      paintBoundsLimit,
      'Nullable layout inputs preserve absence; no engine default is supplied.',
      'Cached text size is not a line box or the nominal style line height.',
      layoutQueryLimit,
    ],
  };
  return _OutputRead(jsonEncode(json), parents, view, paragraph.textScaler);
}

List<RenderObject> _parentsToView(RenderObject role) {
  final parents = <RenderObject>[];
  RenderObject? current = role;
  while (current != null) {
    parents.add(current);
    if (current is RenderView) return parents;
    current = current.parent;
  }
  throw StateError('DOCS_TEXT_ROLE_OUTPUT_RENDER_VIEW_MISSING');
}

Map<String, Object?> _role(RenderBox box, RenderView view) {
  if (!identical(box.owner, view.owner) ||
      !identical(box.owner?.rootNode, view)) {
    throw StateError('DOCS_TEXT_ROLE_OUTPUT_FOREIGN_PIPELINE_ROOT');
  }
  // Flutter's explicit-target path also applies RenderView's root transform.
  // A null target omits that transform and returns root-logical coordinates.
  final matrix = [
    for (final value in box.getTransformTo(null).storage) _finite(value),
  ];
  final zero = matrix.every((value) => value == 0);
  return {
    'size': _size(box.size),
    'paintBounds': _rect(box.paintBounds),
    'localCoordinateUnit': 'logical-pixel',
    'localToRenderViewLogical': {
      'availability': zero ? 'unavailable' : 'available',
      'matrixColumnMajor': matrix,
      if (zero)
        'reason': 'getTransformTo returned its non-invertible zero matrix.',
      'target':
          'actual PipelineOwner.rootNode, verified as the retained '
          'RenderView; getTransformTo(null), logical coordinates',
    },
  };
}

Map<String, double> _size(Size size) => {
  'width': _finite(size.width),
  'height': _finite(size.height),
};

Map<String, double> _rect(Rect rect) => {
  'left': _finite(rect.left),
  'top': _finite(rect.top),
  'right': _finite(rect.right),
  'bottom': _finite(rect.bottom),
};

double _finite(double value) {
  if (!value.isFinite) {
    throw StateError('DOCS_TEXT_ROLE_OUTPUT_NONFINITE');
  }
  return value;
}

final class _OutputRead {
  const _OutputRead(this.json, this.parents, this.view, this.scaler);

  final String json;
  final List<RenderObject> parents;
  final RenderView view;
  final TextScaler scaler;
}

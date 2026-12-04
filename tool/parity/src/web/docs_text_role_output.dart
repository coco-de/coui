import 'dart:convert';

import 'package:universal_web/web.dart' as web;

import 'docs_capture_sample.dart';

/// Readonly DOM output facts from the sample's exact retained text leaf.
/// Range rectangles are CSS-viewport selection fragments, not line metrics.
final class WebDocsTextRoleOutput {
  WebDocsTextRoleOutput._(this.sample, this._json, this._document, this._leaf);

  factory WebDocsTextRoleOutput.read({required WebDocsCaptureSample sample}) {
    sample.requireCurrent();
    final leaf = sample.surface.textLeaf.node;
    final document = leaf.ownerDocument;
    if (document == null) {
      throw StateError('DOCS_TEXT_ROLE_OUTPUT_DOCUMENT_MISSING');
    }
    final json = jsonEncode(_readOutput(sample, document));
    sample.requireCurrent();
    return WebDocsTextRoleOutput._(sample, json, document, leaf)
      ..requireCurrent();
  }

  final WebDocsCaptureSample sample;
  final String _json;
  final web.Document _document;
  final web.Text _leaf;

  /// A detached copy; callers cannot rewrite the retained read.
  Map<String, Object?> get raw =>
      (jsonDecode(_json) as Map).cast<String, Object?>();

  void requireCurrent() {
    sample.requireCurrent();
    final leaf = sample.surface.textLeaf.node;
    if (!identical(leaf, _leaf) ||
        !identical(leaf.ownerDocument, _document) ||
        jsonEncode(_readOutput(sample, _document)) != _json) {
      throw StateError('DOCS_TEXT_ROLE_OUTPUT_CHANGED');
    }
    sample.requireCurrent();
  }
}

Map<String, Object?> _readOutput(
  WebDocsCaptureSample sample,
  web.Document document,
) {
  final surface = sample.surface;
  final leaf = surface.textLeaf.node;
  final range = document.createRange()
    ..setStart(leaf, 0)
    ..setEnd(leaf, leaf.length);
  final boxes = range.getClientRects();
  final computed = web.window.getComputedStyle(surface.text.node);
  final css = <String, Object?>{};
  for (final property in _kLayoutCss) {
    final value = computed.getPropertyValue(property);
    css[property] = value.isEmpty
        ? {
            'availability': 'unavailable',
            'reason': 'The actual computed CSS query returned an empty string.',
          }
        : {'availability': 'available', 'value': value};
  }
  const rectangleLimit =
      'Client rectangles are axis-aligned viewport output, not incoming '
      'constraints, glyph ink, crop bounds, or whole paint extent.';
  const fragmentLimit =
      'A Range may have multiple or zero rectangles; no rectangle is chosen '
      'as a line height and no fragment is dropped.';
  return {
    'quantity': 'docs-owned-role-output-v1',
    'platform': 'web',
    'roles': {
      'geometry': _role(surface.geometry.node),
      'paint': _role(surface.paint.node),
      'textElement': _role(surface.text.node),
    },
    'textRange': {
      'quantity': 'exact-retained-DomText-full-UTF16-range-client-rectangles',
      'coordinateOrigin': 'CSS viewport',
      'unit': 'CSS-pixel',
      'text': leaf.data,
      'startOffsetUTF16': 0,
      'endOffsetUTF16': leaf.length,
      'clientRectangles': [
        for (var index = 0; index < boxes.length; index++)
          _rect(_requiredBox(boxes, index)),
      ],
      'boundingRectangle': _rect(range.getBoundingClientRect()),
      'query':
          'New detached Range on the retained node; no global Selection '
          'change. Browser style/layout flushing is possible.',
    },
    'computedLayoutCss': css,
    'lineMetrics': {
      'availability': 'unavailable',
      'reason':
          'DOM Range rectangles and computed line-height are separate '
          'quantities; no browser line-metrics API is used.',
    },
    'physicalCoordinates': {
      'availability': 'unavailable',
      'reason':
          'No compositor/capture transform is supplied; CSS coordinates '
          'are not multiplied by devicePixelRatio.',
    },
    'sourceAuthenticated': false,
    'sharedFrameProved': false,
    'wholePaintExtentProved': false,
    'cropCorrespondenceProved': false,
    'limitations': [
      rectangleLimit,
      fragmentLimit,
      'Computed CSS strings are retained literally, including normal/auto.',
    ],
  };
}

const _kLayoutCss = [
  'direction',
  'writing-mode',
  'white-space',
  'text-wrap',
  'overflow-wrap',
  'word-break',
  'text-align',
  'text-overflow',
  'font-family',
  'font-size',
  'font-weight',
  'font-style',
  'font-stretch',
  'font-kerning',
  'font-feature-settings',
  'font-variation-settings',
  'line-height',
  'letter-spacing',
];

Map<String, Object?> _role(web.Element node) => {
  'boundingClientRectangle': _rect(node.getBoundingClientRect()),
  'coordinateOrigin': 'CSS viewport',
  'unit': 'CSS-pixel',
};

web.DOMRect _requiredBox(web.DOMRectList boxes, int index) {
  final box = boxes.item(index);
  if (box == null) {
    throw StateError('DOCS_TEXT_ROLE_OUTPUT_RANGE_RECT_MISSING');
  }
  return box;
}

Map<String, double> _rect(web.DOMRect rect) => {
  'left': _finite(rect.left),
  'top': _finite(rect.top),
  'right': _finite(rect.right),
  'bottom': _finite(rect.bottom),
  'width': _finite(rect.width),
  'height': _finite(rect.height),
};

double _finite(double value) {
  if (!value.isFinite) {
    throw StateError('DOCS_TEXT_ROLE_OUTPUT_NONFINITE');
  }
  return value;
}

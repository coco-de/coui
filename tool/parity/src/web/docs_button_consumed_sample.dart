import 'dart:convert';

import 'package:universal_web/web.dart' as web;

import '../model/docs_surface_observation.dart';
import '../model/property_field.dart';
import '../model/property_snapshot.dart';
import '../normalize/css_value_parsers.dart';
import 'docs_button_consumed_surface.dart';

/// The unchanged rejection with evidence from its exact failed comparison.
/// This payload adds no read, currentness repair, or corresponding field proof.
final class WebDocsCaptureSampleChangedError extends StateError {
  WebDocsCaptureSampleChangedError._({
    required String cachedRawJson,
    required String currentRawJson,
    required int cachedAncestorLength,
    required int currentAncestorLength,
    required List<bool> ancestorIdenticalByIndex,
  }) : diagnostics = Map<String, Object?>.unmodifiable({
         'schemaVersion': 1,
         'kind': 'docs-capture-sample-changed-diagnostics',
         'cachedRawJson': cachedRawJson,
         'currentRawJson': currentRawJson,
         'cachedAncestorLength': cachedAncestorLength,
         'currentAncestorLength': currentAncestorLength,
         'ancestorIdenticalByIndex': List<bool>.unmodifiable(
           ancestorIdenticalByIndex,
         ),
       }),
       super('DOCS_CAPTURE_SAMPLE_CHANGED');

  /// Immutable strings and identity results from the already acquired read.
  final Map<String, Object?> diagnostics;
}

final class WebButtonConsumedSample {
  WebButtonConsumedSample._(
    this.surface,
    this._rawJson,
    this._ancestors,
    Map<PropertyField, Object> values,
    Map<PropertyField, String> unproved,
  ) : values = Map.unmodifiable(values),
      unproved = Map.unmodifiable(unproved);

  factory WebButtonConsumedSample.read(WebButtonConsumedSurface surface) {
    surface.requireCurrent();
    final raw = _read(surface);
    surface.requireCurrent();
    final values = <PropertyField, Object>{};
    final unproved = <PropertyField, String>{};

    void observe(PropertyField field, Object? Function() parse) {
      try {
        final value = parse();
        if (value == null || (value is num && !value.isFinite)) {
          unproved[field] = 'The actual channel has no representable value.';
        } else {
          values[field] = validateDocsSurfaceFieldValue(field, value);
        }
      } on FormatException catch (error) {
        unproved[field] = error.message;
      }
    }

    final text = raw.text;
    final paint = raw.paint;
    observe(
      PropertyField.fontFamily,
      () => parseCssFontFamily(text['font-family']!),
    );
    observe(
      PropertyField.fontWeight,
      () => parseCssFontWeight(text['font-weight']!),
    );
    observe(PropertyField.fontSizePx, () => parseCssPx(text['font-size']!));
    observe(
      PropertyField.lineHeightPx,
      () => parseCssPxOrNormal(text['line-height']!),
    );
    observe(
      PropertyField.letterSpacingPx,
      () => text['letter-spacing'] == 'normal'
          ? 0.0
          : parseCssPx(text['letter-spacing']!),
    );
    observe(PropertyField.color, () => parseCssColor(text['color']!));
    observe(
      PropertyField.backgroundColor,
      () => parseCssColor(paint['background-color']!),
    );
    observe(
      PropertyField.borderColor,
      () => parseCssColor(paint['border-top-color']!),
    );
    observe(
      PropertyField.borderWidthPx,
      () => parseCssPx(paint['border-top-width']!),
    );
    observe(
      PropertyField.borderRadiusPx,
      () => FourSidePx(
        webButtonRadius(
          paint['border-top-left-radius']!,
          paint,
          raw.paintNamespaceUri,
        ),
        webButtonRadius(
          paint['border-top-right-radius']!,
          paint,
          raw.paintNamespaceUri,
        ),
        webButtonRadius(
          paint['border-bottom-right-radius']!,
          paint,
          raw.paintNamespaceUri,
        ),
        webButtonRadius(
          paint['border-bottom-left-radius']!,
          paint,
          raw.paintNamespaceUri,
        ),
      ),
    );
    observe(
      PropertyField.paddingPx,
      () => FourSidePx(
        parseCssPx(paint['padding-top']!),
        parseCssPx(paint['padding-right']!),
        parseCssPx(paint['padding-bottom']!),
        parseCssPx(paint['padding-left']!),
      ),
    );
    observe(
      PropertyField.boxShadow,
      () => List<BoxShadowLayer>.unmodifiable(
        parseCssBoxShadow(paint['box-shadow']!),
      ),
    );

    // getBoundingClientRect includes ancestor transforms; RenderBox.size does
    // not. A transformed rectangle cannot silently acquire that quantity.
    if (raw.hasUntransformedAncestry) {
      observe(PropertyField.widthPx, () => roundPx(raw.width));
      observe(PropertyField.heightPx, () => roundPx(raw.height));
    } else {
      const reason =
          'Visual transforms/zoom lack a matching layout-box recipe.';
      unproved[PropertyField.widthPx] = reason;
      unproved[PropertyField.heightPx] = reason;
    }
    try {
      final outline = _ownOutline(paint);
      observe(PropertyField.outlineWidthPx, () => outline.widthPx);
      observe(PropertyField.outlineOffsetPx, () => outline.offsetPx);
    } on FormatException catch (error) {
      unproved[PropertyField.outlineWidthPx] = error.message;
      unproved[PropertyField.outlineOffsetPx] = error.message;
    }
    observe(PropertyField.opacity, () {
      final rawOpacity = paint['opacity'];
      if (rawOpacity == null || rawOpacity.isEmpty) {
        throw const FormatException(
          'The retained root opacity channel is missing.',
        );
      }
      final value = double.tryParse(rawOpacity);
      if (value == null || !value.isFinite || value < 0 || value > 1) {
        throw const FormatException(
          'The retained root opacity channel is invalid.',
        );
      }
      return roundAlpha(value);
    });
    if (values.length + unproved.length != PropertyField.values.length ||
        values.keys.any(unproved.containsKey)) {
      throw StateError('DOCS_CAPTURE_SAMPLE_FIELD_ROSTER_CHANGED');
    }
    return WebButtonConsumedSample._(
      surface,
      jsonEncode(raw.toJson()),
      raw.ancestors,
      values,
      unproved,
    )..requireCurrent();
  }

  final WebButtonConsumedSurface surface;
  final String _rawJson;
  final List<web.Element> _ancestors;
  final Map<PropertyField, Object> values;
  final Map<PropertyField, String> unproved;

  /// A copy of the actual channel strings; callers cannot alter the held read.
  Map<String, Object?> get raw =>
      (jsonDecode(_rawJson) as Map).cast<String, Object?>();

  void requireCurrent() {
    surface.requireCurrent();
    final current = _read(surface);
    surface.requireCurrent();
    final ancestorIdenticalByIndex = <bool>[
      for (
        var i = 0;
        i < current.ancestors.length && i < _ancestors.length;
        i++
      )
        identical(current.ancestors[i], _ancestors[i]),
    ];
    final ancestorsChanged =
        current.ancestors.length != _ancestors.length ||
        ancestorIdenticalByIndex.any((same) => !same);
    if (ancestorsChanged &&
        (!current.width.isFinite || !current.height.isFinite)) {
      // Diagnostic serialization must preserve the original early rejection.
      throw StateError('DOCS_CAPTURE_SAMPLE_CHANGED');
    }
    final currentRawJson = jsonEncode(current.toJson());
    if (ancestorsChanged || currentRawJson != _rawJson) {
      throw WebDocsCaptureSampleChangedError._(
        cachedRawJson: _rawJson,
        currentRawJson: currentRawJson,
        cachedAncestorLength: _ancestors.length,
        currentAncestorLength: current.ancestors.length,
        ancestorIdenticalByIndex: ancestorIdenticalByIndex,
      );
    }
  }
}

const kWebButtonTextChannels = [
  'font-family',
  'font-weight',
  'font-size',
  'line-height',
  'letter-spacing',
  'color',
];
const kWebButtonPaintChannels = [
  'background-color', 'border-top-color', 'border-top-width',
  'border-right-width', 'border-bottom-width', 'border-left-width',
  'border-top-left-radius', 'border-top-right-radius',
  'border-bottom-right-radius', 'border-bottom-left-radius',
  'padding-top', 'padding-right', 'padding-bottom', 'padding-left',
  'box-shadow', 'width', 'box-sizing', 'display',
  // Retain raw channels without promoting them to corresponding field proofs.
  'outline-width',
  'outline-style',
  'outline-color',
  'outline-offset',
  'opacity',
];
const kWebButtonTransformChannels = [
  'transform',
  'translate',
  'rotate',
  'scale',
  'perspective',
  'zoom',
];

Map<String, String> webButtonReadStyles(
  web.Element node,
  List<String> channels,
) {
  final style = web.window.getComputedStyle(node);
  return {
    for (final name in channels) name: style.getPropertyValue(name).trim(),
  };
}

_RawRead _read(WebButtonConsumedSurface surface) {
  final text = webButtonReadStyles(surface.text.node, kWebButtonTextChannels);
  final paint = webButtonReadStyles(
    surface.paint.node,
    kWebButtonPaintChannels,
  );
  final rect = surface.geometry.node.getBoundingClientRect();
  final ancestors = <web.Element>[];
  final transforms = <Map<String, String>>[];
  for (
    web.Element? node = surface.geometry.node;
    node != null;
    node = node.parentElement
  ) {
    ancestors.add(node);
    transforms.add(webButtonReadStyles(node, kWebButtonTransformChannels));
  }
  return _RawRead(
    text,
    paint,
    rect.width,
    rect.height,
    ancestors,
    transforms,
    surface.paint.node.namespaceURI,
  );
}

final class _RawRead {
  const _RawRead(
    this.text,
    this.paint,
    this.width,
    this.height,
    this.ancestors,
    this.transforms,
    this.paintNamespaceUri,
  );
  final Map<String, String> text;
  final Map<String, String> paint;
  final double width;
  final double height;
  final List<web.Element> ancestors;
  final List<Map<String, String>> transforms;
  final String? paintNamespaceUri;

  bool get hasUntransformedAncestry => transforms.every(
    (style) => kWebButtonTransformChannels.every(
      (name) => style[name] == (name == 'zoom' ? '1' : 'none'),
    ),
  );

  Map<String, Object?> toJson() => {
    'text': text,
    'paint': paint,
    'widthPx': width,
    'heightPx': height,
    'ancestorTransforms': transforms,
    'paintNamespaceUri': paintNamespaceUri,
  };
}

double webButtonRadius(
  String value,
  Map<String, String> paint,
  String? namespaceUri,
) {
  final percentage = RegExp(
    r'^([+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)%$',
  ).firstMatch(value);
  if (percentage == null) return parseCssPx(value);
  if (namespaceUri != 'http://www.w3.org/1999/xhtml' ||
      !const {
        'block',
        'flow-root',
        'inline-block',
        'list-item',
        'flex',
        'inline-flex',
        'grid',
        'inline-grid',
      }.contains(paint['display'])) {
    throw const FormatException('Paint width applicability is unproved.');
  }
  final amount = double.parse(percentage.group(1)!);
  var width = parseCssPx(paint['width']!);
  if (paint['box-sizing'] == 'content-box') {
    for (final name in [
      'padding-left',
      'padding-right',
      'border-left-width',
      'border-right-width',
    ]) {
      width += parseCssPx(paint[name]!);
    }
  } else if (paint['box-sizing'] != 'border-box') {
    throw const FormatException(
      'Paint border-box radius reference is unproved.',
    );
  }
  if (!amount.isFinite || amount < 0 || !width.isFinite || width < 0) {
    throw const FormatException('Invalid actual paint-box radius reference.');
  }
  return roundPx(width * amount / 100);
}

// Same quantity as normalizeWebSnapshot: exact raw zero alpha or style none
// proves width0. Positive faint alpha retains geometric width before rounding.
({double widthPx, double offsetPx}) _ownOutline(Map<String, String> paint) {
  final style = paint['outline-style'];
  final color = paint['outline-color'];
  final rawWidth = paint['outline-width'];
  final rawOffset = paint['outline-offset'];
  if ((style != 'none' && style != 'solid') ||
      color == null ||
      color.isEmpty ||
      rawWidth == null ||
      rawWidth.isEmpty ||
      rawOffset == null ||
      rawOffset.isEmpty) {
    throw const FormatException('Unclosed own outline CSS channels.');
  }
  final width = parseCssPx(rawWidth);
  final offset = parseCssPx(rawOffset);
  if (!width.isFinite || width < 0 || !offset.isFinite) {
    throw const FormatException('Invalid own outline geometry.');
  }
  final absent = style == 'none' || cssColorIsFullyTransparent(color);
  return (widthPx: absent ? 0.0 : width, offsetPx: offset);
}

import 'dart:convert';

import 'package:universal_web/web.dart' as web;

import '../model/docs_surface_observation.dart';
import '../model/property_field.dart';
import '../model/property_snapshot.dart';
import '../normalize/css_value_parsers.dart';
import 'docs_capture_surface.dart';
import 'docs_props_channel_values.dart';

/// A synchronous read from retained actual owners. This does not establish
/// cross-engine constraints, source attestation or pair eligibility.
sealed class WebDocsSurfaceSample {
  Map<PropertyField, Object> get values;
  Map<PropertyField, String> get unproved;
  Map<String, Object?> get raw;
  void requireCurrent();
}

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

final class WebDocsCaptureSample extends WebDocsSurfaceSample {
  WebDocsCaptureSample._(
    this.surface,
    this._rawJson,
    this._ancestors,
    Map<PropertyField, Object> values,
    Map<PropertyField, String> unproved,
  ) : values = Map.unmodifiable(values),
      unproved = Map.unmodifiable(unproved);

  factory WebDocsCaptureSample.read(WebDocsCaptureSurface surface) {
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
        _radius(paint['border-top-left-radius']!, paint, raw.paintNamespaceUri),
        _radius(
          paint['border-top-right-radius']!,
          paint,
          raw.paintNamespaceUri,
        ),
        _radius(
          paint['border-bottom-right-radius']!,
          paint,
          raw.paintNamespaceUri,
        ),
        _radius(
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
    const focusReason =
        'Corresponding exterior-focus paint channel is unproved.';
    unproved[PropertyField.outlineWidthPx] = focusReason;
    unproved[PropertyField.outlineOffsetPx] = focusReason;
    unproved[PropertyField.opacity] =
        'Corresponding component-to-production opacity path is unproved.';
    if (values.length + unproved.length != PropertyField.values.length ||
        values.keys.any(unproved.containsKey)) {
      throw StateError('DOCS_CAPTURE_SAMPLE_FIELD_ROSTER_CHANGED');
    }
    return WebDocsCaptureSample._(
      surface,
      jsonEncode(raw.toJson()),
      raw.ancestors,
      values,
      unproved,
    )..requireCurrent();
  }

  final WebDocsCaptureSurface surface;
  final String _rawJson;
  final List<web.Element> _ancestors;
  @override
  final Map<PropertyField, Object> values;
  @override
  final Map<PropertyField, String> unproved;

  /// A copy of the actual channel strings; callers cannot alter the held read.
  @override
  Map<String, Object?> get raw =>
      (jsonDecode(_rawJson) as Map).cast<String, Object?>();

  @override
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
    final String currentRawJson;
    try {
      currentRawJson = jsonEncode(current.toJson());
    } on JsonUnsupportedObjectError {
      if (!ancestorsChanged) rethrow;
      // Diagnostic serialization must preserve the original early rejection.
      throw StateError('DOCS_CAPTURE_SAMPLE_CHANGED');
    }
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

/// Reads only roles established by the separate typed props witness. A missing
/// optional role is unproved, never an inherited style or a zero-filled value.
final class WebDocsPropsSample extends WebDocsSurfaceSample {
  WebDocsPropsSample._(
    this.surface,
    this._rawJson,
    this._ancestors,
    Map<PropertyField, Object> values,
    Map<PropertyField, String> unproved,
  ) : values = Map.unmodifiable(values),
      unproved = Map.unmodifiable(unproved);

  factory WebDocsPropsSample.read(WebDocsPropsSurface surface) {
    surface.requireCurrent();
    final raw = _readPropsChannels(surface);
    surface.requireCurrent();
    final values = <PropertyField, Object>{};
    final unproved = <PropertyField, String>{};
    void observe(PropertyField field, Object? Function() read) {
      try {
        values[field] = validateDocsSurfaceFieldValue(field, read());
      } on FormatException catch (error) {
        unproved[field] = error.message;
      }
    }

    final text = raw.text;
    if (text == null) {
      for (final field in [
        PropertyField.fontFamily,
        PropertyField.fontWeight,
        PropertyField.fontSizePx,
        PropertyField.lineHeightPx,
        PropertyField.letterSpacingPx,
        PropertyField.color,
      ]) {
        unproved[field] =
            'This normal typed return has no declared primary text role.';
      }
    } else {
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
    }
    final paint = raw.paint;
    if (paint == null) {
      for (final field in [
        PropertyField.backgroundColor,
        PropertyField.borderColor,
        PropertyField.borderWidthPx,
        PropertyField.borderRadiusPx,
        PropertyField.paddingPx,
        PropertyField.boxShadow,
      ]) {
        unproved[field] =
            'This recipe declares text and geometry, '
            'not a matching production paint role.';
      }
    } else {
      if (paint['background-image'] == 'none' &&
          const ['', 'none'].contains(paint['backdrop-filter']) &&
          const ['', 'none'].contains(paint['-webkit-backdrop-filter'])) {
        observe(
          PropertyField.backgroundColor,
          () => parseCssColor(paint['background-color']!),
        );
      } else {
        unproved[PropertyField.backgroundColor] =
            'Composite image/backdrop paint is not a solid-color role.';
      }
      if (surface.hasSeparateBorderPaint) {
        unproved[PropertyField.borderColor] =
            'The declared SVG border is separate from root CSS border paint.';
        unproved[PropertyField.borderWidthPx] =
            'The declared SVG border is separate from root CSS border paint.';
      } else {
        observe(
          PropertyField.borderColor,
          () => docsPropsUniformBorderColor(paint),
        );
        observe(
          PropertyField.borderWidthPx,
          () => docsPropsUniformBorderWidth(paint),
        );
      }
      observe(
        PropertyField.borderRadiusPx,
        () => FourSidePx(
          _radius(
            paint['border-top-left-radius']!,
            paint,
            raw.paintNamespaceUri,
          ),
          _radius(
            paint['border-top-right-radius']!,
            paint,
            raw.paintNamespaceUri,
          ),
          _radius(
            paint['border-bottom-right-radius']!,
            paint,
            raw.paintNamespaceUri,
          ),
          _radius(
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
    }
    if (raw.hasUntransformedAncestry) {
      observe(PropertyField.widthPx, () => roundPx(raw.width));
      observe(PropertyField.heightPx, () => roundPx(raw.height));
    } else {
      unproved[PropertyField.widthPx] =
          'Visual transform/zoom layout correspondence is unproved.';
      unproved[PropertyField.heightPx] =
          'Visual transform/zoom layout correspondence is unproved.';
    }
    unproved[PropertyField.outlineWidthPx] =
        'Corresponding exterior-focus paint channel is unproved.';
    unproved[PropertyField.outlineOffsetPx] =
        'Corresponding exterior-focus paint channel is unproved.';
    unproved[PropertyField.opacity] =
        'Corresponding component-to-production opacity path is unproved.';
    if (values.length + unproved.length != PropertyField.values.length ||
        values.keys.any(unproved.containsKey)) {
      throw StateError('DOCS_CAPTURE_SAMPLE_FIELD_ROSTER_CHANGED');
    }
    return WebDocsPropsSample._(
      surface,
      jsonEncode(raw.toJson()),
      raw.ancestors,
      values,
      unproved,
    )..requireCurrent();
  }

  final WebDocsPropsSurface surface;
  final String _rawJson;
  final List<web.Element> _ancestors;
  @override
  final Map<PropertyField, Object> values;
  @override
  final Map<PropertyField, String> unproved;
  @override
  Map<String, Object?> get raw =>
      (jsonDecode(_rawJson) as Map).cast<String, Object?>();
  @override
  void requireCurrent() {
    surface.requireCurrent();
    final current = _readPropsChannels(surface);
    surface.requireCurrent();
    if (current.ancestors.length != _ancestors.length ||
        current.ancestors.indexed.any(
          (p) => !identical(p.$2, _ancestors[p.$1]),
        ) ||
        jsonEncode(current.toJson()) != _rawJson) {
      throw StateError('DOCS_CAPTURE_SAMPLE_CHANGED');
    }
  }
}

_PropsRawRead _readPropsChannels(WebDocsPropsSurface surface) {
  final text = surface.text;
  final paint = surface.paint;
  final rect = surface.geometry.node.getBoundingClientRect();
  final ancestors = <web.Element>[];
  final transforms = <Map<String, String>>[];
  for (
    web.Element? node = surface.geometry.node;
    node != null;
    node = node.parentElement
  ) {
    ancestors.add(node);
    transforms.add(_styles(node, _kTransformChannels));
  }
  return _PropsRawRead(
    text == null ? null : _styles(text.node, _kTextChannels),
    paint == null
        ? null
        : _styles(paint.node, [
            ..._kPaintChannels,
            'border-right-color',
            'border-bottom-color',
            'border-left-color',
            'border-top-style',
            'border-right-style',
            'border-bottom-style',
            'border-left-style',
            'background-image',
            'backdrop-filter',
            '-webkit-backdrop-filter',
          ]),
    rect.width,
    rect.height,
    ancestors,
    transforms,
    paint?.node.namespaceURI,
  );
}

final class _PropsRawRead {
  const _PropsRawRead(
    this.text,
    this.paint,
    this.width,
    this.height,
    this.ancestors,
    this.transforms,
    this.paintNamespaceUri,
  );
  final Map<String, String>? text;
  final Map<String, String>? paint;
  final double width;
  final double height;
  final List<web.Element> ancestors;
  final List<Map<String, String>> transforms;
  final String? paintNamespaceUri;
  bool get hasUntransformedAncestry => transforms.every(
    (style) => _kTransformChannels.every(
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

const _kTextChannels = [
  'font-family',
  'font-weight',
  'font-size',
  'line-height',
  'letter-spacing',
  'color',
];
const _kPaintChannels = [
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
const _kTransformChannels = [
  'transform',
  'translate',
  'rotate',
  'scale',
  'perspective',
  'zoom',
];

Map<String, String> _styles(web.Element node, List<String> channels) {
  final style = web.window.getComputedStyle(node);
  return {
    for (final name in channels) name: style.getPropertyValue(name).trim(),
  };
}

_RawRead _read(WebDocsCaptureSurface surface) {
  final text = _styles(surface.text.node, _kTextChannels);
  final paint = _styles(surface.paint.node, _kPaintChannels);
  final rect = surface.geometry.node.getBoundingClientRect();
  final ancestors = <web.Element>[];
  final transforms = <Map<String, String>>[];
  for (
    web.Element? node = surface.geometry.node;
    node != null;
    node = node.parentElement
  ) {
    ancestors.add(node);
    transforms.add(_styles(node, _kTransformChannels));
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
    (style) => _kTransformChannels.every(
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

double _radius(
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

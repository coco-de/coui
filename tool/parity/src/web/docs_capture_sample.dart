import 'dart:convert';

import 'package:universal_web/web.dart' as web;

import '../model/docs_surface_observation.dart';
import '../model/property_field.dart';
import '../model/property_snapshot.dart';
import '../normalize/css_value_parsers.dart';
import 'docs_button_consumed_sample.dart';
import 'docs_capture_surface.dart';
import 'docs_props_channel_values.dart';

export 'docs_button_consumed_sample.dart' show WebDocsCaptureSampleChangedError;

/// A synchronous read from retained actual owners. This does not establish
/// cross-engine constraints, source attestation or pair eligibility.
sealed class WebDocsSurfaceSample {
  Map<PropertyField, Object> get values;
  Map<PropertyField, String> get unproved;
  Map<String, Object?> get raw;
  void requireCurrent();
}

/// Legacy concrete surface API; entry validation still belongs to its surface.
final class WebDocsCaptureSample extends WebDocsSurfaceSample {
  WebDocsCaptureSample._(this.surface, this._consumed);

  factory WebDocsCaptureSample.read(WebDocsCaptureSurface surface) =>
      WebDocsCaptureSample._(surface, WebButtonConsumedSample.read(surface));

  final WebDocsCaptureSurface surface;
  final WebButtonConsumedSample _consumed;
  @override
  Map<PropertyField, Object> get values => _consumed.values;
  @override
  Map<PropertyField, String> get unproved => _consumed.unproved;
  @override
  Map<String, Object?> get raw => _consumed.raw;
  @override
  void requireCurrent() => _consumed.requireCurrent();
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

const List<String> _kTextChannels = kWebButtonTextChannels;
const List<String> _kPaintChannels = kWebButtonPaintChannels;
const List<String> _kTransformChannels = kWebButtonTransformChannels;
Map<String, String> _styles(web.Element node, List<String> channels) =>
    webButtonReadStyles(node, channels);
double _radius(String value, Map<String, String> paint, String? namespaceUri) =>
    webButtonRadius(value, paint, namespaceUri);

import 'dart:convert';
import 'dart:ui' as ui show ColorSpace;

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show Element, RenderObjectElement, RichText, Widget;

import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/model/property_snapshot.dart';
import 'docs_button_consumed_surface.dart';
import 'flutter_property_snapshot.dart' show normalizedColorJson;

/// Actual selected-owner channels, never a relabelled legacy root snapshot.
/// Values do not establish cross-engine correspondence or pair eligibility.
final class NativeButtonConsumedSample {
  NativeButtonConsumedSample._(
    this.surface,
    this.padding,
    this._rawJson,
    this._ancestors,
    this._ancestorInputs,
    this._textOwner,
    this._textInput,
    this._declaredSpan,
    Map<PropertyField, Object> values,
    Map<PropertyField, String> unproved,
  ) : values = Map.unmodifiable(values),
      unproved = Map.unmodifiable(unproved);

  factory NativeButtonConsumedSample.read(
    NativeButtonConsumedSurface surface, {
    required NativeButtonConsumedPaddingRoles padding,
  }) {
    if (!identical(padding.surface, surface)) {
      throw StateError('DOCS_CAPTURE_SAMPLE_FOREIGN_PADDING');
    }
    surface.requireCurrent();
    padding.requireCurrent();
    final raw = _read(surface, padding);
    surface.requireCurrent();
    padding.requireCurrent();
    final values = <PropertyField, Object>{};
    final unproved = <PropertyField, String>{};

    void observe(PropertyField field, Object? Function() read) {
      try {
        final value = read();
        if (value == null) {
          unproved[field] =
              'The actual used channel has no representable value.';
        } else {
          values[field] = validateDocsSurfaceFieldValue(field, value);
        }
      } on FormatException catch (error) {
        unproved[field] = error.message;
      }
    }

    final span = raw.span;
    final label = surface.button.child as coui.Text;
    final plain =
        span is TextSpan &&
        label.data != null &&
        span.text == label.data &&
        (span.children == null || span.children!.isEmpty);
    final style = plain ? span.style : null;
    if (!plain || surface.text.textScaler != TextScaler.noScaling) {
      final reason = !plain
          ? 'The actual rendered label is not one exact plain TextSpan.'
          : 'Text scaling lacks a corresponding used-style recipe.';
      for (final field in _kTextFields) {
        unproved[field] = reason;
      }
    } else {
      observe(PropertyField.fontFamily, () => style?.fontFamily);
      observe(PropertyField.fontWeight, () => style?.fontWeight?.value);
      observe(PropertyField.fontSizePx, () => _pxOrNull(style?.fontSize));
      observe(
        PropertyField.lineHeightPx,
        () =>
            style?.height == null ||
                style?.fontSize == null ||
                style!.height! <= 0
            ? null
            : roundPx(style.height! * style.fontSize!),
      );
      observe(
        PropertyField.letterSpacingPx,
        () => _pxOrNull(style?.letterSpacing),
      );
      observe(PropertyField.color, () => _colorOrNull(style?.color));
    }

    final decoration = raw.decoration;
    observe(PropertyField.backgroundColor, () {
      if (decoration.gradient != null || decoration.image != null) {
        throw const FormatException(
          'Gradient/image paint has no solid-background recipe.',
        );
      }
      // This exact owned BoxDecoration with no color/gradient/image paints no
      // background. Transparent is measured absence here, not a walk fallback.
      return _colorOrNull(decoration.color ?? const Color(0x00000000));
    });
    final side = decoration.border?.top;
    observe(PropertyField.borderWidthPx, () {
      if (side == null || side.style == BorderStyle.none) return 0.0;
      _inside(side);
      return roundPx(side.width);
    });
    observe(PropertyField.borderColor, () {
      if (side == null || side.style == BorderStyle.none) {
        throw const FormatException(
          'The owned decoration has no border color channel.',
        );
      }
      _inside(side);
      return _colorOrNull(side.color);
    });
    observe(PropertyField.borderRadiusPx, () {
      if (decoration.shape != BoxShape.rectangle) {
        throw const FormatException(
          'A non-rectangular shape has no four-corner recipe.',
        );
      }
      final radius = decoration.borderRadius;
      if (radius == null) return const FourSidePx(0, 0, 0, 0);
      if (surface.paint.configuration.textDirection != padding.textDirection ||
          (padding.textDirection == null && radius is! BorderRadius)) {
        throw const FormatException('The radius direction is not proved.');
      }
      final actual = radius.resolve(padding.textDirection);
      final corners = [
        actual.topLeft,
        actual.topRight,
        actual.bottomRight,
        actual.bottomLeft,
      ];
      if (corners.any((r) => r.x != r.y)) {
        throw const FormatException(
          'Elliptical corners lack a scalar-radius recipe.',
        );
      }
      return FourSidePx(
        roundPx(actual.topLeft.x),
        roundPx(actual.topRight.x),
        roundPx(actual.bottomRight.x),
        roundPx(actual.bottomLeft.x),
      );
    });
    observe(PropertyField.paddingPx, () {
      final actual = padding.ownPadding;
      return FourSidePx(
        roundPx(actual.top),
        roundPx(actual.right),
        roundPx(actual.bottom),
        roundPx(actual.left),
      );
    });
    observe(PropertyField.boxShadow, () {
      if (raw.ancestors.any((element) => element.widget is coui.InjectedCast)) {
        throw const FormatException(
          'The exterior InjectedCast shadow channel is unproved.',
        );
      }
      // No InjectedCast on the authenticated production path and a null own
      // shadow list prove no shadow in this channel. No token is consulted.
      return <BoxShadowLayer>[
        for (final shadow in decoration.boxShadow ?? const <BoxShadow>[])
          if (shadow.color.a != 0)
            BoxShadowLayer(
              offsetX: roundPx(shadow.offset.dx),
              offsetY: roundPx(shadow.offset.dy),
              blur: roundPx(shadow.blurSigma * 2),
              spread: roundPx(shadow.spreadRadius),
              color: NormalizedColor.fromJson(_colorOrNull(shadow.color)!),
              blurStyle: shadow.blurStyle.name,
            ),
      ];
    });
    observe(PropertyField.widthPx, () => roundPx(raw.size.width));
    observe(PropertyField.heightPx, () => roundPx(raw.size.height));
    try {
      final outline = surface.focusRing.readFor(surface);
      observe(PropertyField.outlineWidthPx, () => outline.widthPx);
      observe(PropertyField.outlineOffsetPx, () => outline.offsetPx);
    } on FormatException catch (error) {
      unproved[PropertyField.outlineWidthPx] = error.message;
      unproved[PropertyField.outlineOffsetPx] = error.message;
    }
    observe(PropertyField.opacity, surface.opacityPath.readNominalOpacity);
    if (values.length + unproved.length != PropertyField.values.length ||
        values.keys.any(unproved.containsKey)) {
      throw StateError('DOCS_CAPTURE_SAMPLE_FIELD_ROSTER_CHANGED');
    }
    return NativeButtonConsumedSample._(
      surface,
      padding,
      jsonEncode(raw.json),
      raw.ancestors,
      raw.ancestors.map((e) => e.widget).toList(),
      raw.textOwner,
      raw.textInput,
      raw.declaredSpan,
      values,
      unproved,
    )..requireCurrent();
  }

  final NativeButtonConsumedSurface surface;
  final NativeButtonConsumedPaddingRoles padding;
  final String _rawJson;
  final List<Element> _ancestors;
  final List<Widget> _ancestorInputs;
  final Element _textOwner;
  final RichText _textInput;
  final InlineSpan _declaredSpan;
  final Map<PropertyField, Object> values;
  final Map<PropertyField, String> unproved;

  Map<String, Object?> get raw =>
      (jsonDecode(_rawJson) as Map).cast<String, Object?>();

  void requireCurrent() {
    surface.requireCurrent();
    padding.requireCurrent();
    final current = _read(surface, padding);
    surface.requireCurrent();
    padding.requireCurrent();
    if (!identical(current.textOwner, _textOwner) ||
        !identical(current.textInput, _textInput) ||
        !identical(current.declaredSpan, _declaredSpan) ||
        current.ancestors.length != _ancestors.length ||
        current.ancestors.indexed.any(
          (e) =>
              !identical(e.$2, _ancestors[e.$1]) ||
              !identical(e.$2.widget, _ancestorInputs[e.$1]),
        ) ||
        jsonEncode(current.json) != _rawJson) {
      throw StateError('DOCS_CAPTURE_SAMPLE_CHANGED');
    }
  }
}

const List<PropertyField> _kTextFields = [
  PropertyField.fontFamily,
  PropertyField.fontWeight,
  PropertyField.fontSizePx,
  PropertyField.lineHeightPx,
  PropertyField.letterSpacingPx,
  PropertyField.color,
];

double? _pxOrNull(double? value) => value == null ? null : roundPx(value);

Map<String, Object?>? _colorOrNull(Color? color) {
  if (color == null) return null;
  if (color.colorSpace != ui.ColorSpace.sRGB) {
    throw const FormatException(
      'Non-sRGB color lacks a matching channel recipe.',
    );
  }
  return normalizedColorJson(color);
}

void _inside(BorderSide side) {
  if (side.strokeAlign != BorderSide.strokeAlignInside) {
    throw const FormatException(
      'Non-inside border stroke lacks a CSS-border recipe.',
    );
  }
}

final class _RawRead {
  const _RawRead(
    this.span,
    this.textOwner,
    this.textInput,
    this.declaredSpan,
    this.decoration,
    this.size,
    this.ancestors,
    this.json,
  );
  final InlineSpan span;
  final Element textOwner;
  final RichText textInput;
  final InlineSpan declaredSpan;
  final BoxDecoration decoration;
  final Size size;
  final List<Element> ancestors;
  final Map<String, Object?> json;
}

_RawRead _read(
  NativeButtonConsumedSurface surface,
  NativeButtonConsumedPaddingRoles padding,
) {
  final paragraphOwners = <Element>[];
  void visit(Element element) {
    if (element is RenderObjectElement &&
        identical(element.renderObject, surface.text)) {
      paragraphOwners.add(element);
    }
    element.visitChildren(visit);
  }

  visit(surface.textElement);
  if (paragraphOwners.length != 1 ||
      paragraphOwners.single.widget is! RichText) {
    throw StateError('DOCS_CAPTURE_SAMPLE_TEXT_OWNER_CHANGED');
  }
  final declaration = paragraphOwners.single.widget as RichText;
  final span = surface.text.text;
  if (declaration.text != span ||
      declaration.textScaler != surface.text.textScaler) {
    throw StateError('DOCS_CAPTURE_SAMPLE_TEXT_CHANNEL_CHANGED');
  }
  final decoration = surface.paint.decoration;
  if (decoration is! BoxDecoration) {
    throw StateError('DOCS_CAPTURE_SAMPLE_PAINT_CHANNEL_CHANGED');
  }
  final ancestors = <Element>[surface.paintElement];
  var reached = false;
  surface.paintElement.visitAncestorElements((element) {
    ancestors.add(element);
    reached = identical(element, surface.interactionElement);
    return !reached;
  });
  if (!reached) throw StateError('DOCS_CAPTURE_SAMPLE_PAINT_PATH_CHANGED');
  final style = span is TextSpan ? span.style : null;
  final direction = padding.textDirection;
  final radius = decoration.borderRadius;
  final resolvedRadius =
      radius == null || (direction == null && radius is! BorderRadius)
      ? null
      : radius.resolve(direction);
  return _RawRead(
    span,
    paragraphOwners.single,
    declaration,
    declaration.text,
    decoration,
    surface.geometry.size,
    ancestors,
    {
      'label': (surface.button.child as coui.Text).data,
      'paragraphText': span.toPlainText(),
      'plainSpanText': span is TextSpan ? span.text : null,
      'spanChildren': span is TextSpan ? span.children?.length : null,
      'text': {
        'fontFamily': style?.fontFamily,
        'fontFamilyFallback': style?.fontFamilyFallback,
        'fontWeight': style?.fontWeight?.value,
        'fontSize': style?.fontSize,
        'height': style?.height,
        'letterSpacing': style?.letterSpacing,
        'color': _rawColor(style?.color),
        'noTextScaling': surface.text.textScaler == TextScaler.noScaling,
        'scaledFontSize': style?.fontSize == null
            ? null
            : surface.text.textScaler.scale(style!.fontSize!),
      },
      'paint': {
        'color': _rawColor(decoration.color),
        'gradientColors': decoration.gradient?.colors.map(_rawColor).toList(),
        'gradientStops': decoration.gradient?.stops,
        'hasImage': decoration.image != null,
        'shape': decoration.shape.name,
        'border': _rawBorder(decoration.border, direction),
        'radius': resolvedRadius == null
            ? null
            : [
                for (final r in [
                  resolvedRadius.topLeft,
                  resolvedRadius.topRight,
                  resolvedRadius.bottomRight,
                  resolvedRadius.bottomLeft,
                ])
                  [r.x, r.y],
              ],
        'shadows': decoration.boxShadow
            ?.map(
              (s) => {
                'x': s.offset.dx,
                'y': s.offset.dy,
                'blurSigma': s.blurSigma,
                'spread': s.spreadRadius,
                'color': _rawColor(s.color),
                'blurStyle': s.blurStyle.name,
              },
            )
            .toList(),
        'configurationDirection':
            surface.paint.configuration.textDirection?.name,
        'configurationDPR': surface.paint.configuration.devicePixelRatio,
      },
      'ownPadding': _insets(padding.ownPadding),
      'borderInsets': _insets(padding.borderInsets),
      'renderedPadding': _insets(padding.renderedPadding),
      'widthPx': surface.geometry.size.width,
      'heightPx': surface.geometry.size.height,
      'componentToCaptureTransform': surface.geometry
          .getTransformTo(surface.captureCoordinateRoot)
          .storage
          .toList(),
      'componentToPaintOpacity': _rawOpacity(surface.paint, surface.geometry),
      'exteriorFocusRing': surface.focusRing.raw,
      'hasExteriorCast': ancestors.any((e) => e.widget is coui.InjectedCast),
    },
  );
}

List<double> _insets(EdgeInsets value) => [
  value.top,
  value.right,
  value.bottom,
  value.left,
];

Map<String, Object?>? _rawColor(Color? color) => color == null
    ? null
    : {
        'r': color.r,
        'g': color.g,
        'b': color.b,
        'a': color.a,
        'colorSpace': color.colorSpace.name,
      };

Map<String, Object?> _rawSide(BorderSide side) => {
  'width': side.width,
  'style': side.style.name,
  'strokeAlign': side.strokeAlign,
  'color': _rawColor(side.color),
};

Map<String, Object?>? _rawBorder(BoxBorder? border, TextDirection? direction) {
  if (border == null) return null;
  return {
    'top': _rawSide(border.top),
    'bottom': _rawSide(border.bottom),
    if (border is Border) ...{
      'left': _rawSide(border.left),
      'right': _rawSide(border.right),
    },
    if (border is BorderDirectional) ...{
      'start': _rawSide(border.start),
      'end': _rawSide(border.end),
    },
    'dimensions': direction == null && border.dimensions is! EdgeInsets
        ? null
        : _insets(border.dimensions.resolve(direction)),
  };
}

List<Map<String, Object?>> _rawOpacity(RenderObject paint, RenderObject root) {
  final values = <Map<String, Object?>>[];
  for (
    RenderObject? current = paint;
    current != null;
    current = current.parent
  ) {
    if (current is RenderOpacity) {
      values.add({'channel': 'RenderOpacity', 'value': current.opacity});
    } else if (current is RenderAnimatedOpacity) {
      values.add({
        'channel': 'RenderAnimatedOpacity',
        'value': current.opacity.value,
      });
    }
    if (identical(current, root)) return values;
  }
  throw StateError('DOCS_CAPTURE_SAMPLE_RENDER_PATH_CHANGED');
}

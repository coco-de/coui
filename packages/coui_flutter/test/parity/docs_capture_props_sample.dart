import 'dart:convert';
import 'dart:ui' as ui show ColorSpace;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show Element, RenderObjectElement, RichText;

import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/model/property_snapshot.dart';
import 'docs_capture_props_surface.dart';
import 'flutter_property_snapshot.dart' show normalizedColorJson;

/// Only the actual channels exposed by the authenticated typed role witness.
final class NativeDocsPropsSample {
  NativeDocsPropsSample._(
    this.surface,
    this._initial,
    this._raw,
    this.values,
    this.unproved,
  );

  factory NativeDocsPropsSample.read(NativeDocsPropsSurface surface) {
    surface.requireCurrent();
    final current = _read(surface);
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

    final paragraph = surface.text;
    final span = paragraph?.text;
    final plain =
        span is TextSpan &&
        span.text == surface.label &&
        (span.children == null || span.children!.isEmpty);
    final style = plain ? span.style : null;
    if (!plain || paragraph!.textScaler != TextScaler.noScaling) {
      for (final field in _kTextFields) {
        unproved[field] =
            'No exact plain named-text used-style channel with '
            'corresponding text scale.';
      }
    } else {
      observe(PropertyField.fontFamily, () => style?.fontFamily);
      observe(PropertyField.fontWeight, () => style?.fontWeight?.value);
      observe(
        PropertyField.fontSizePx,
        () => style?.fontSize == null ? null : roundPx(style!.fontSize!),
      );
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
        () => style?.letterSpacing == null
            ? null
            : roundPx(style!.letterSpacing!),
      );
      observe(PropertyField.color, () => _color(style?.color));
    }
    final paint = surface.paint;
    final decoration = paint?.decoration;
    if (paint == null || decoration is! BoxDecoration) {
      for (final field in _kPaintFields) {
        unproved[field] =
            'This recipe has no authenticated own box-paint/padding channel.';
      }
    } else {
      observe(PropertyField.backgroundColor, () {
        if (surface.compositeBackground) {
          throw const FormatException(
            'The separate material background channel is unproved.',
          );
        }
        if (decoration.gradient != null || decoration.image != null) {
          throw const FormatException(
            'Gradient/image has no solid-background recipe.',
          );
        }
        return _color(decoration.color ?? const Color(0x00000000));
      });
      BorderSide? side() {
        if (surface.externalBorder) {
          throw const FormatException(
            'Exterior custom border painter has no scalar border recipe.',
          );
        }
        final border = decoration.border;
        if (border == null) {
          return null;
        }
        if (!border.isUniform) {
          throw const FormatException(
            'Nonuniform border has no scalar border recipe.',
          );
        }
        final side = border.top;
        if (side.style != BorderStyle.none &&
            side.strokeAlign != BorderSide.strokeAlignInside) {
          throw const FormatException(
            'Non-inside stroke has no matching border recipe.',
          );
        }
        return side;
      }

      observe(PropertyField.borderWidthPx, () {
        final actual = side();
        return actual == null || actual.style == BorderStyle.none
            ? 0.0
            : roundPx(actual.width);
      });
      observe(PropertyField.borderColor, () {
        final actual = side();
        if (actual == null || actual.style == BorderStyle.none) {
          throw const FormatException(
            'The owned decoration has no border color channel.',
          );
        }
        return _color(actual.color);
      });
      observe(PropertyField.borderRadiusPx, () {
        if (decoration.shape != BoxShape.rectangle) {
          throw const FormatException(
            'Nonrectangular shape has no four-corner recipe.',
          );
        }
        final radius = decoration.borderRadius;
        if (radius == null) {
          return const FourSidePx(0, 0, 0, 0);
        }
        if (paint.configuration.textDirection != surface.textDirection ||
            (surface.textDirection == null && radius is! BorderRadius)) {
          throw const FormatException('Radius direction is not proved.');
        }
        final actual = radius.resolve(surface.textDirection);
        final corners = [
          actual.topLeft,
          actual.topRight,
          actual.bottomRight,
          actual.bottomLeft,
        ];
        if (corners.any((r) => r.x != r.y)) {
          throw const FormatException(
            'Elliptical corners have no scalar-radius recipe.',
          );
        }
        return FourSidePx(
          roundPx(corners[0].x),
          roundPx(corners[1].x),
          roundPx(corners[2].x),
          roundPx(corners[3].x),
        );
      });
      observe(PropertyField.paddingPx, () {
        final padding = surface.ownPadding;
        return padding == null
            ? null
            : FourSidePx(
                roundPx(padding.top),
                roundPx(padding.right),
                roundPx(padding.bottom),
                roundPx(padding.left),
              );
      });
      observe(PropertyField.boxShadow, () {
        if (surface.externalShadow) {
          throw const FormatException(
            'The separate exterior/inset shadow channel is unproved.',
          );
        }
        return <BoxShadowLayer>[
          for (final shadow in decoration.boxShadow ?? const <BoxShadow>[])
            if (shadow.color.a != 0)
              BoxShadowLayer(
                offsetX: roundPx(shadow.offset.dx),
                offsetY: roundPx(shadow.offset.dy),
                blur: roundPx(shadow.blurSigma * 2),
                spread: roundPx(shadow.spreadRadius),
                color: NormalizedColor.fromJson(_color(shadow.color)!),
                blurStyle: shadow.blurStyle.name,
              ),
        ];
      });
    }
    observe(PropertyField.widthPx, () => roundPx(surface.geometry.size.width));
    observe(
      PropertyField.heightPx,
      () => roundPx(surface.geometry.size.height),
    );
    unproved[PropertyField.outlineWidthPx] =
        'Corresponding exterior-focus paint channel is unproved.';
    unproved[PropertyField.outlineOffsetPx] =
        'Corresponding exterior-focus paint channel is unproved.';
    unproved[PropertyField.opacity] =
        'Corresponding component-to-paint opacity path is unproved.';
    if (values.length + unproved.length != 17 ||
        values.keys.any(unproved.containsKey)) {
      throw StateError('DOCS_PROPS_FIELD_ROSTER_CHANGED');
    }
    surface.requireCurrent();
    return NativeDocsPropsSample._(
      surface,
      current.identities,
      jsonEncode(current.raw),
      Map.unmodifiable(values),
      Map.unmodifiable(unproved),
    )..requireCurrent();
  }
  final NativeDocsPropsSurface surface;
  final List<Object?> _initial;
  final String _raw;
  final Map<PropertyField, Object> values;
  final Map<PropertyField, String> unproved;
  Map<String, Object?> get raw =>
      (jsonDecode(_raw) as Map).cast<String, Object?>();
  void requireCurrent() {
    surface.requireCurrent();
    final current = _read(surface);
    surface.requireCurrent();
    if (current.identities.length != _initial.length ||
        current.identities.indexed.any(
          (e) => !identical(e.$2, _initial[e.$1]),
        ) ||
        jsonEncode(current.raw) != _raw) {
      throw StateError('DOCS_PROPS_SAMPLE_CHANGED');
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
const List<PropertyField> _kPaintFields = [
  PropertyField.backgroundColor,
  PropertyField.borderWidthPx,
  PropertyField.borderColor,
  PropertyField.borderRadiusPx,
  PropertyField.paddingPx,
  PropertyField.boxShadow,
];

Map<String, Object?>? _color(Color? value) {
  if (value == null) {
    return null;
  }
  if (value.colorSpace != ui.ColorSpace.sRGB) {
    throw const FormatException(
      'Non-sRGB color has no matching channel recipe.',
    );
  }
  return normalizedColorJson(value);
}

Map<String, Object?>? _rawColor(Color? c) => c == null
    ? null
    : {'r': c.r, 'g': c.g, 'b': c.b, 'a': c.a, 'space': c.colorSpace.name};
Map<String, Object?> _side(BorderSide s) => {
  'width': s.width,
  'style': s.style.name,
  'align': s.strokeAlign,
  'color': _rawColor(s.color),
};

({List<Object?> identities, Map<String, Object?> raw}) _read(
  NativeDocsPropsSurface surface,
) {
  final identities = <Object?>[];
  final text = surface.text;
  if (text != null) {
    final owners = <Element>[];
    void visit(Element e) {
      if (e is RenderObjectElement && identical(e.renderObject, text)) {
        owners.add(e);
      }
      e.visitChildren(visit);
    }

    visit(surface.textElement!);
    if (owners.length != 1 || owners.single.widget is! RichText) {
      throw StateError('DOCS_PROPS_RICHTEXT_OWNER_CHANGED');
    }
    final input = owners.single.widget as RichText;
    if (input.text != text.text || input.textScaler != text.textScaler) {
      throw StateError('DOCS_PROPS_TEXT_CHANNEL_CHANGED');
    }
    identities.addAll([owners.single, input, input.text, text]);
  }
  final span = text?.text;
  final style = span is TextSpan ? span.style : null;
  final paint = surface.paint;
  final decoration = paint?.decoration;
  final d = decoration is BoxDecoration ? decoration : null;
  final border = d?.border;
  final radius = d?.borderRadius;
  final resolvedRadius =
      radius == null ||
          (surface.textDirection == null && radius is! BorderRadius)
      ? null
      : radius.resolve(surface.textDirection);
  return (
    identities: identities,
    raw: {
      'label': surface.label,
      'paragraphText': span?.toPlainText(),
      'plainSpan': span is TextSpan ? span.text : null,
      'spanChildren': span is TextSpan ? span.children?.length : null,
      'style': {
        'family': style?.fontFamily,
        'fallback': style?.fontFamilyFallback,
        'weight': style?.fontWeight?.value,
        'size': style?.fontSize,
        'height': style?.height,
        'spacing': style?.letterSpacing,
        'color': _rawColor(style?.color),
        'noScaling': text?.textScaler == TextScaler.noScaling,
      },
      'paint': d == null
          ? null
          : {
              'color': _rawColor(d.color),
              'gradient': d.gradient?.colors.map(_rawColor).toList(),
              'stops': d.gradient?.stops,
              'image': d.image != null,
              'shape': d.shape.name,
              'border': border == null
                  ? null
                  : {
                      'top': _side(border.top),
                      'bottom': _side(border.bottom),
                      if (border is Border) 'left': _side(border.left),
                      if (border is Border) 'right': _side(border.right),
                      if (border is BorderDirectional)
                        'start': _side(border.start),
                      if (border is BorderDirectional) 'end': _side(border.end),
                    },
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
              'shadows': d.boxShadow
                  ?.map(
                    (s) => {
                      'x': s.offset.dx,
                      'y': s.offset.dy,
                      'blurSigma': s.blurSigma,
                      'spread': s.spreadRadius,
                      'color': _rawColor(s.color),
                      'style': s.blurStyle.name,
                    },
                  )
                  .toList(),
              'direction': paint?.configuration.textDirection?.name,
              'dpr': paint?.configuration.devicePixelRatio,
            },
      'ownPadding': surface.ownPadding == null
          ? null
          : [
              surface.ownPadding!.top,
              surface.ownPadding!.right,
              surface.ownPadding!.bottom,
              surface.ownPadding!.left,
            ],
      'direction': surface.textDirection?.name,
      'externalShadow': surface.externalShadow,
      'externalBorder': surface.externalBorder,
      'compositeBackground': surface.compositeBackground,
      'actualMaterialDeclarations': surface.materialDeclarations,
      'width': surface.geometry.size.width,
      'height': surface.geometry.size.height,
      'componentToCaptureTransform': surface.geometry
          .getTransformTo(surface.receipt.captureRoot.findRenderObject())
          .storage
          .toList(),
    },
  );
}

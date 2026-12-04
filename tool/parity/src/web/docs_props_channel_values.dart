import '../model/docs_surface_observation.dart';
import '../model/property_field.dart';
import '../model/property_snapshot.dart';
import '../normalize/css_value_parsers.dart';

/// Applicability of one scalar to all actual sides, not owner selection.
double docsPropsUniformBorderWidth(Map<String, String> paint) {
  return roundPx(_uniformActualBorderWidth(paint));
}

double _uniformActualBorderWidth(Map<String, String> paint) {
  final style = _uniformStyle(paint);
  final widths = [
    for (final side in ['top', 'right', 'bottom', 'left'])
      validateDocsSurfaceFieldValue(
            PropertyField.borderWidthPx,
            _actualPx(paint['border-$side-width'] ?? ''),
          )
          as double,
  ];
  if (widths.any((width) => width != widths.first)) {
    throw const FormatException(
      'Nonuniform border widths have no single scalar.',
    );
  }
  if (style == 'none' && widths.first != 0) {
    throw const FormatException('A none border must have zero used width.');
  }
  return widths.first;
}

NormalizedColor docsPropsUniformBorderColor(Map<String, String> paint) {
  if (_uniformStyle(paint) != 'solid' ||
      _uniformActualBorderWidth(paint) <= 0) {
    throw const FormatException('A solid nonzero border color is unproved.');
  }
  final rawColors = [
    for (final side in ['top', 'right', 'bottom', 'left'])
      paint['border-$side-color'],
  ];
  if (rawColors.any((color) => color != rawColors.first)) {
    throw const FormatException(
      'Different computed border colors have no single scalar.',
    );
  }
  final colors = [
    for (final side in ['top', 'right', 'bottom', 'left'])
      validateDocsSurfaceFieldValue(
            PropertyField.borderColor,
            parseCssColor(paint['border-$side-color'] ?? ''),
          )
          as NormalizedColor,
  ];
  if (colors.any((color) => color != colors.first)) {
    throw const FormatException(
      'Nonuniform border colors have no single scalar.',
    );
  }
  return colors.first;
}

double _actualPx(String value) {
  final raw = value.trim();
  if (!raw.endsWith('px')) {
    throw const FormatException('A resolved px border width is required.');
  }
  return double.parse(raw.substring(0, raw.length - 2));
}

String _uniformStyle(Map<String, String> paint) {
  final styles = [
    for (final side in ['top', 'right', 'bottom', 'left'])
      paint['border-$side-style'],
  ];
  final style = styles.first;
  if (!const ['none', 'solid'].contains(style) ||
      styles.any((value) => value != style)) {
    throw const FormatException('One solid/none border role is unproved.');
  }
  return style!;
}

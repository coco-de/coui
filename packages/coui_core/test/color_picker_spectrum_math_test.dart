// Tests for the `spectrum` presentation's colour math — the colour at a
// point of the spectrum, and the point nearest to a colour.

import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

/// The largest gap between two colours' channels.
int _channelGap(String a, String b) {
  final x = hexToRgb(a);
  final y = hexToRgb(b);
  return [
    (x.r - y.r).abs(),
    (x.g - y.g).abs(),
    (x.b - y.b).abs(),
  ].reduce((m, n) => m > n ? m : n);
}

/// Perceived brightness of a colour (0..255), for "darker" checks.
double _brightness(String hex) {
  final c = hexToRgb(hex);
  return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b;
}

void main() {
  group('spectrum constants', () {
    test('the spectrum runs red, yellow, green, blue left to right', () {
      expect(kColorPickerSpectrumColors.map((c) => c.toHex()), [
        '#FF3434',
        '#FEDA34',
        '#32BE68',
        '#3D5CDC',
      ]);
      // Fixed colours, not theme roles: a point is one colour everywhere.
      expect(kColorPickerSpectrumColors.every((c) => c.token == null), isTrue);
    });

    test('the bottom edge keeps 15% of the brightness under black', () {
      expect(kColorPickerSpectrumShade, CoreOpacity.opacity85);
      expect(kColorPickerSpectrumShade, 0.85);
      expect(kColorPickerSpectrumShadeColor.toHex(), '#000000');
      expect(kColorPickerSpectrumShadeColor.alpha, 0xFF);
      expect(kColorPickerSpectrumShadeColor.token, isNull);
      // The bottom-left corner is the first colour at 15% under that black.
      final first = kColorPickerSpectrumColors.first;
      expect(
        colorPickerSpectrumHex(x: 0, y: 1),
        rgbToHex(
          r: (first.red * (1 - kColorPickerSpectrumShade)).round(),
          g: (first.green * (1 - kColorPickerSpectrumShade)).round(),
          b: (first.blue * (1 - kColorPickerSpectrumShade)).round(),
        ),
      );
    });

    test('the arrow keys move 1%, with Shift 10%', () {
      expect(kColorPickerSpectrumStep, 0.01);
      expect(kColorPickerSpectrumLargeStep, 0.1);
    });
  });

  group('colorPickerSpectrumHex', () {
    test('the top row is the spectrum colours, at even steps', () {
      expect(colorPickerSpectrumHex(x: 0, y: 0), '#FF3434');
      expect(colorPickerSpectrumHex(x: 1 / 3, y: 0), '#FEDA34');
      expect(colorPickerSpectrumHex(x: 2 / 3, y: 0), '#32BE68');
      expect(colorPickerSpectrumHex(x: 1, y: 0), '#3D5CDC');
    });

    test('between two colours the top row runs straight from one to the '
        'other', () {
      // Halfway from #FF3434 to #FEDA34: (254.5, 135, 52) rounds to
      // (255, 135, 52).
      expect(colorPickerSpectrumHex(x: 1 / 6, y: 0), '#FF8734');
    });

    test('down the spectrum the colour darkens toward black', () {
      // The bottom edge keeps 15%: 255 × 0.15 = 38.25, 52 × 0.15 = 7.8.
      expect(colorPickerSpectrumHex(x: 0, y: 1), '#260808');
      expect(colorPickerSpectrumHex(x: 1, y: 1), '#090E21');
      // Halfway down keeps 1 − 0.85 / 2 = 57.5%.
      expect(colorPickerSpectrumHex(x: 0, y: 0.5), '#931E1E');
      for (final x in [0.0, 0.2, 0.5, 0.8, 1.0]) {
        var previous = double.infinity;
        for (final y in [0.0, 0.25, 0.5, 0.75, 1.0]) {
          final brightness = _brightness(colorPickerSpectrumHex(x: x, y: y));
          expect(
            brightness,
            lessThan(previous),
            reason: 'x $x, y $y should be darker than the row above',
          );
          previous = brightness;
        }
      }
    });

    test('a point outside the spectrum is clamped to its edge', () {
      expect(
        colorPickerSpectrumHex(x: -1, y: -1),
        colorPickerSpectrumHex(x: 0, y: 0),
      );
      expect(
        colorPickerSpectrumHex(x: 2, y: 3),
        colorPickerSpectrumHex(x: 1, y: 1),
      );
    });
  });

  group('colorPickerSpectrumPoint', () {
    test('a spectrum colour maps back to its own point', () {
      for (final point in [
        (x: 0.0, y: 0.0),
        (x: 1.0, y: 0.0),
        (x: 0.25, y: 0.3),
        (x: 0.5, y: 0.5),
        (x: 0.9, y: 0.7),
      ]) {
        final hex = colorPickerSpectrumHex(x: point.x, y: point.y);
        final back = colorPickerSpectrumPoint(hex);
        expect(back.x, closeTo(point.x, 0.01), reason: hex);
        expect(back.y, closeTo(point.y, 0.01), reason: hex);
      }
    });

    test('every point of the spectrum survives a round trip within one '
        'channel step', () {
      for (var i = 0; i <= 20; i++) {
        for (var j = 0; j <= 20; j++) {
          final hex = colorPickerSpectrumHex(x: i / 20, y: j / 20);
          final back = colorPickerSpectrumPoint(hex);
          final again = colorPickerSpectrumHex(x: back.x, y: back.y);
          expect(_channelGap(hex, again), lessThanOrEqualTo(1), reason: hex);
        }
      }
    });

    test('a colour the spectrum does not hold maps to the nearest one it '
        'does', () {
      // Black sits on the bottom edge.
      expect(colorPickerSpectrumPoint('#000000').y, 1);
      // White is out of reach: the nearest colour is on the top edge.
      final white = colorPickerSpectrumPoint('#FFFFFF');
      expect(white.y, 0);
      // A dark red sits near the left edge, part of the way down.
      final darkRed = colorPickerSpectrumPoint('#DB3333');
      expect(darkRed.x, lessThan(0.05));
      expect(darkRed.y, inInclusiveRange(0.1, 0.25));
      expect(
        _channelGap(
          colorPickerSpectrumHex(x: darkRed.x, y: darkRed.y),
          '#DB3333',
        ),
        lessThanOrEqualTo(8),
      );
    });

    test('the point stays inside the spectrum', () {
      for (final hex in ['#FFFFFF', '#000000', '#808080', '#800080']) {
        final point = colorPickerSpectrumPoint(hex);
        expect(point.x, inInclusiveRange(0, 1), reason: hex);
        expect(point.y, inInclusiveRange(0, 1), reason: hex);
      }
    });

    test('an invalid hex is read as black', () {
      expect(
        colorPickerSpectrumPoint('nope'),
        colorPickerSpectrumPoint('#000'),
      );
      expect(
        colorPickerSpectrumPoint('nope'),
        colorPickerSpectrumPoint('#000000'),
      );
    });
  });
}

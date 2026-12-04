import 'package:test/test.dart';

import '../../src/web/docs_props_channel_values.dart';

void main() {
  Map<String, String> widths() => {
    for (final side in ['top', 'right', 'bottom', 'left'])
      'border-$side-width': '1px',
    for (final side in ['top', 'right', 'bottom', 'left'])
      'border-$side-style': 'solid',
  };
  Map<String, String> colors() => {
    ...widths(),
    for (final side in ['top', 'right', 'bottom', 'left'])
      'border-$side-color': 'rgb(1, 2, 3)',
  };
  test('one scalar requires four actual equal widths without epsilon', () {
    expect(docsPropsUniformBorderWidth(widths()), 1.0);
    expect(
      () => docsPropsUniformBorderWidth(
        widths()..['border-left-width'] = '1.000001px',
      ),
      throwsFormatException,
    );
    expect(
      () => docsPropsUniformBorderWidth(widths()..remove('border-left-width')),
      throwsFormatException,
    );
    expect(
      () =>
          docsPropsUniformBorderWidth(widths()..['border-left-width'] = '-1px'),
      throwsFormatException,
    );
  });
  test('one color requires four actual equal colors without fallback', () {
    expect(docsPropsUniformBorderColor(colors()).r, 1);
    expect(
      () => docsPropsUniformBorderColor(
        colors()..['border-left-color'] = 'rgb(1, 2, 4)',
      ),
      throwsFormatException,
    );
    expect(
      () => docsPropsUniformBorderColor(colors()..remove('border-left-color')),
      throwsFormatException,
    );
    expect(
      () => docsPropsUniformBorderColor(
        colors()
          ..['border-top-color'] = 'rgba(1, 2, 3, 0.000001)'
          ..['border-right-color'] = 'rgba(1, 2, 3, 0.000001)'
          ..['border-bottom-color'] = 'rgba(1, 2, 3, 0.000001)'
          ..['border-left-color'] = 'rgba(1, 2, 3, 0.000002)',
      ),
      throwsFormatException,
    );
  });
  test('border style and used width control scalar applicability', () {
    for (final style in ['dashed', 'double', 'hidden', '']) {
      final paint = colors()
        ..addAll({
          for (final side in ['top', 'right', 'bottom', 'left'])
            'border-$side-style': style,
        });
      expect(() => docsPropsUniformBorderWidth(paint), throwsFormatException);
      expect(() => docsPropsUniformBorderColor(paint), throwsFormatException);
    }
    expect(
      () => docsPropsUniformBorderWidth(
        widths()..['border-left-style'] = 'none',
      ),
      throwsFormatException,
    );
    final absent = colors()
      ..addAll({
        for (final side in ['top', 'right', 'bottom', 'left'])
          'border-$side-style': 'none',
        for (final side in ['top', 'right', 'bottom', 'left'])
          'border-$side-width': '0px',
      });
    expect(docsPropsUniformBorderWidth(absent), 0);
    expect(() => docsPropsUniformBorderColor(absent), throwsFormatException);
    expect(
      () => docsPropsUniformBorderWidth(absent..['border-left-width'] = '1px'),
      throwsFormatException,
    );
  });
}

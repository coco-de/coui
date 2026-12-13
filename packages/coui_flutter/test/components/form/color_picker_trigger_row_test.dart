// The field-shaped trigger and the hex input share one row. The row used to
// lay the field out at its natural width whatever the parent gave it, so a
// large text scale overflowed a parent that held the row at a normal scale —
// "A RenderFlex overflowed by 54 pixels" for the reported 410-wide panel at
// `AdaptiveScaling(1.25)` × `textScaler` 2.0 (#290). Now a bounded parent
// narrows the field first: the picked hex (or the placeholder) ends in an
// ellipsis and the hex input keeps its width. An unbounded parent still gets
// the natural row — the disabled picker's row has no popover around it,
// so the row itself must not throw there. Every case pumps its own tree —
// Flutter reports an overflow once per render object.

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _hex = '#D63A30';
const _red = Color(0xFFD63A30);

/// Fully transparent — the picker's "no colour", which shows the placeholder.
const _noColor = Color(0x00000000);

Widget _app(Widget child, {double scaling = 1, double textScale = 1}) =>
    CoUIApp(
      theme: const ThemeData(),
      scaling: AdaptiveScaling(scaling),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    );

Widget _picker({
  Color color = _red,
  bool showHexInput = true,
  bool enabled = true,
}) => ColorPicker(
  color: color,
  onChanged: (_) {},
  enabled: enabled,
  showHexInput: showHexInput,
);

/// The trigger's text — the picked hex, or the placeholder.
Finder _label(String text) =>
    find.byWidgetPredicate((widget) => widget is Text && widget.data == text);

/// The outlined field box around [text].
Finder _field(String text) =>
    find.ancestor(of: _label(text), matching: find.byType(Container)).first;

Finder get _hexInput => find.descendant(
  of: find.byType(ColorPicker),
  matching: find.byType(TextField),
);

String _placeholder(WidgetTester tester) => CoUILocalizations.of(
  tester.element(find.byType(ColorPicker)),
).colorPickerPlaceholder;

/// Whether [text] is drawn shorter than it is.
bool _isCut(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(_label(text));
  return paragraph.didExceedMaxLines &&
      paragraph.size.width < paragraph.getMaxIntrinsicWidth(double.infinity);
}

/// The field sits before the hex input, and both end inside [width].
void _expectRowInside(WidgetTester tester, String text, double width) {
  final field = tester.getRect(_field(text));
  final input = tester.getRect(_hexInput);
  expect(field.right, lessThanOrEqualTo(input.left + 0.01));
  expect(input.right, lessThanOrEqualTo(width + 0.01));
}

void main() {
  group('ColorPicker trigger row', () {
    testWidgets(
      'the reported panel: the field narrows and the hex input keeps its width',
      (tester) async {
        await tester.pumpWidget(
          _app(
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _picker(),
            ),
            scaling: 1.25,
            textScale: 2,
          ),
        );
        final naturalField = tester.getSize(_field(_hex)).width;
        final naturalInput = tester.getSize(_hexInput).width;

        await tester.pumpWidget(
          _app(
            SizedBox(width: 410, child: _picker()),
            scaling: 1.25,
            textScale: 2,
          ),
        );

        expect(tester.takeException(), isNull);
        expect(_isCut(tester, _hex), isTrue);
        expect(tester.getSize(_field(_hex)).width, lessThan(naturalField));
        expect(tester.getSize(_hexInput).width, closeTo(naturalInput, 0.01));
        _expectRowInside(tester, _hex, 410);
      },
    );

    testWidgets('a parent with room keeps the natural field', (tester) async {
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _picker(),
          ),
          scaling: 1.25,
          textScale: 2,
        ),
      );
      final natural = tester.getSize(_field(_hex)).width;

      await tester.pumpWidget(
        _app(
          SizedBox(width: 600, child: _picker()),
          scaling: 1.25,
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_isCut(tester, _hex), isFalse);
      expect(tester.getSize(_field(_hex)).width, closeTo(natural, 0.01));
    });

    for (final (name, wrap) in <(String, Widget Function(Widget))>[
      (
        'a horizontal scroll view',
        (picker) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: picker,
        ),
      ),
      ('a plain Row', (picker) => Row(children: [picker])),
      ('IntrinsicWidth', (picker) => IntrinsicWidth(child: picker)),
    ]) {
      for (final enabled in [true, false]) {
        testWidgets(
          '$name lays the ${enabled ? 'enabled' : 'disabled'} row out at '
          'its natural width',
          (tester) async {
            await tester.pumpWidget(
              _app(
                wrap(_picker(enabled: enabled)),
                scaling: 1.25,
                textScale: 2,
              ),
            );

            expect(tester.takeException(), isNull);
            expect(_isCut(tester, _hex), isFalse);
            final text = tester.renderObject<RenderParagraph>(_label(_hex));
            expect(
              text.size.width,
              closeTo(text.getMaxIntrinsicWidth(double.infinity), 0.01),
            );
          },
        );
      }
    }

    testWidgets('the placeholder narrows too', (tester) async {
      await tester.pumpWidget(
        _app(SizedBox(width: 300, child: _picker(color: _noColor))),
      );
      final placeholder = _placeholder(tester);

      expect(tester.takeException(), isNull);
      expect(_isCut(tester, placeholder), isTrue);
      _expectRowInside(tester, placeholder, 300);
    });

    testWidgets('without the hex input the field takes the parent width', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(SizedBox(width: 150, child: _picker(showHexInput: false))),
      );

      expect(tester.takeException(), isNull);
      expect(_isCut(tester, _hex), isTrue);
      expect(tester.getSize(_field(_hex)).width, closeTo(150, 0.01));
    });

    testWidgets('a disabled picker narrows the same way', (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(width: 410, child: _picker(enabled: false)),
          scaling: 1.25,
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_isCut(tester, _hex), isTrue);
      _expectRowInside(tester, _hex, 410);
    });
  });
}

// A checkbox's box and a radio's ring stand on the FIRST line of the text
// beside them, however many lines follow (#425). Every assertion reads the
// painted rectangles: the control's centre against the middle of the first
// line, measured from the text's own top.
import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';

const _label = '환불 제한에 동의합니다';
const _description = '열람을 시작하면 환불이 제한돼요.';
const _trailingKey = ValueKey<String>('trailing');
const _prefixKey = ValueKey<String>('prefix');

typedef _Build =
    Widget Function({
      required CoreComponentSize size,
      String? description,
      String? label,
      Widget? prefix,
    });

Widget _checkbox({
  required CoreComponentSize size,
  String? description,
  String? label,
  Widget? prefix,
}) => Checkbox(
  onChanged: (_) {},
  checked: false,
  size: size,
  label: label,
  description: description,
  prefix: prefix,
);

_Build _radio(CoreRadioGroupVariant variant) =>
    ({required size, description, label, prefix}) => Radio<String>(
      value: 'a',
      groupSize: size,
      groupVariant: variant,
      label: label,
      description: description,
      prefix: prefix,
    );

final Map<String, _Build> _controls = {
  'Checkbox': _checkbox,
  'Radio': _radio(.defaultVariant),
  'Radio card': _radio(.card),
};

/// The box or ring — the innermost `FocusOutline` child is not the same on a
/// card, so it is found as the square `OutlinedContainer` holding no text.
Rect _controlRect(WidgetTester tester) {
  final squares = [
    for (final element in find.byType(OutlinedContainer).evaluate())
      if (find
          .descendant(
            of: find.byElementPredicate((e) => e == element),
            matching: find.byType(Text),
          )
          .evaluate()
          .isEmpty)
        tester.getRect(find.byElementPredicate((e) => e == element)),
  ];

  return squares.single;
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double? width,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    material.MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Theme(
          data: const ThemeData(),
          child: Center(
            child: width == null
                ? child
                : SizedBox(
                    width: width,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      heightFactor: 1,
                      child: child,
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Middle of the first line of [text] — half of a one-line render of the same
/// style, from the paragraph's top.
double _firstLineCentre(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.text(text), matching: find.byType(RichText)),
  );
  final painter = TextPainter(
    text: TextSpan(text: ' ', style: paragraph.text.style),
    textDirection: TextDirection.ltr,
    textScaler: paragraph.textScaler,
  )..layout();
  final centre = tester.getTopLeft(find.text(text)).dy + painter.height / 2;
  painter.dispose();

  return centre;
}

void main() {
  for (final MapEntry(key: name, value: build) in _controls.entries) {
    group(name, () {
      for (final size in CoreComponentSize.values) {
        testWidgets('$size: on the first line for 1, 2 and 3 more lines', (
          tester,
        ) async {
          final offsets = <double>{};
          for (final description in [
            _description,
            List.filled(2, _description).join('\n'),
            List.filled(3, _description).join('\n'),
          ]) {
            await _pump(
              tester,
              build(size: size, label: _label, description: description),
            );
            final control = _controlRect(tester);
            expect(
              control.center.dy,
              moreOrLessEquals(_firstLineCentre(tester, _label), epsilon: 0.01),
            );
            offsets.add(control.top - tester.getTopLeft(find.text(_label)).dy);
          }
          expect(offsets, hasLength(1));
        });

        // The canvas pins the row to the top on this fact alone — a control
        // taller than its line would push a one-line label off centre there.
        testWidgets('$size: the line holds the control', (tester) async {
          await _pump(tester, build(size: size, label: _label));
          expect(
            _controlRect(tester).height,
            lessThanOrEqualTo(tester.getSize(find.text(_label)).height),
          );
        });
      }

      testWidgets('on the first line of a label that wraps', (tester) async {
        await _pump(
          tester,
          build(size: .md, label: List.filled(6, _label).join(' ')),
          width: 200,
        );
        final text = find.textContaining(_label);
        expect(tester.getSize(text).height, greaterThan(40));
        expect(
          _controlRect(tester).center.dy,
          moreOrLessEquals(
            _firstLineCentre(tester, List.filled(6, _label).join(' ')),
            epsilon: 0.01,
          ),
        );
      });

      testWidgets('on the description line when there is no label', (
        tester,
      ) async {
        await _pump(tester, build(size: .md, description: _description));
        expect(
          _controlRect(tester).center.dy,
          moreOrLessEquals(
            _firstLineCentre(tester, _description),
            epsilon: 0.01,
          ),
        );
      });

      testWidgets('follows the text scale', (tester) async {
        await _pump(
          tester,
          build(size: .md, label: _label, description: _description),
          textScale: 2,
        );
        expect(
          _controlRect(tester).center.dy,
          moreOrLessEquals(_firstLineCentre(tester, _label), epsilon: 0.01),
        );
      });

      testWidgets('a one-line label stays centred on the row', (tester) async {
        await _pump(
          tester,
          build(
            size: .md,
            label: _label,
            prefix: const SizedBox(key: _prefixKey, width: 10, height: 48),
          ),
        );
        final middle = tester.getCenter(find.byKey(_prefixKey)).dy;
        expect(_controlRect(tester).center.dy, moreOrLessEquals(middle));
        expect(
          tester.getCenter(find.text(_label)).dy,
          moreOrLessEquals(middle),
        );
      });
    });
  }

  testWidgets('a described checkbox puts trailing on the first line', (
    tester,
  ) async {
    await _pump(
      tester,
      Checkbox(
        onChanged: (_) {},
        checked: false,
        label: _label,
        description: _description,
        prefix: const SizedBox(key: _prefixKey, width: 12, height: 12),
        trailing: const SizedBox(key: _trailingKey, width: 12, height: 12),
      ),
    );
    final line = _firstLineCentre(tester, _label);
    for (final key in [_prefixKey, _trailingKey]) {
      expect(tester.getCenter(find.byKey(key)).dy, moreOrLessEquals(line));
    }
  });

  testWidgets('a stated floor keeps a one-line checkbox centred', (
    tester,
  ) async {
    await _pump(
      tester,
      Checkbox(
        onChanged: (_) {},
        checked: false,
        label: _label,
        checkboxStyle: const CoreCheckboxStyle(minHeight: 80),
      ),
    );
    final row = tester.getRect(find.byType(Clickable));
    expect(row.height, 80);
    expect(_controlRect(tester).center.dy, moreOrLessEquals(row.center.dy));
    expect(
      tester.getCenter(find.text(_label)).dy,
      moreOrLessEquals(row.center.dy),
    );
  });

  testWidgets('a box taller than its line keeps the label at its middle', (
    tester,
  ) async {
    await _pump(
      tester,
      Checkbox(
        onChanged: (_) {},
        checked: false,
        label: _label,
        checkboxStyle: const CoreCheckboxStyle(boxSize: 40),
      ),
    );
    expect(
      tester.getCenter(find.text(_label)).dy,
      moreOrLessEquals(_controlRect(tester).center.dy),
    );
  });

  testWidgets('a bare checkbox is as tall as its box', (tester) async {
    await _pump(tester, Checkbox(onChanged: (_) {}, checked: false));
    expect(tester.getSize(find.byType(Clickable)).height, 16);
  });
}

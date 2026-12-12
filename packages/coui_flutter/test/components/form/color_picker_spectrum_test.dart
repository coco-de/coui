// The `spectrum` presentation of ColorPicker: a colour box drawn in place,
// with a filled hex input under it — and the default presentation left as
// it was.

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';

/// The width the tests give the picker — a side panel's content width.
const double _kWidth = 420;

const Color _kStart = Color(0xFF6750A4);

/// The spectrum's accessible name and empty value (English chrome strings).
const String _kLabel = 'Select color';
const String _kNoColour = 'No colour picked';

/// The trigger's chevron — the coui `Icon` takes an `IconName`, which
/// `find.byIcon` does not match.
final Finder _chevron = find.byWidgetPredicate(
  (w) => w is Icon && w.icon == LucideIcons.chevronDown,
);

/// The box painting the spectrum's colours across.
final Finder _spectrumBox = find.byWidgetPredicate((w) {
  if (w is! DecoratedBox) return false;
  final decoration = w.decoration;
  if (decoration is! BoxDecoration) return false;
  final gradient = decoration.gradient;
  return gradient is LinearGradient &&
      gradient.colors.length == kColorPickerSpectrumColors.length &&
      gradient.colors.first == Color(kColorPickerSpectrumColors.first.value);
});

/// The anchor that centres the handle on the picked point.
final Finder _handle = find.byWidgetPredicate(
  (w) => w is Align && w.alignment is FractionalOffset,
);

Color _color(String hex) =>
    Color(int.parse('FF${hex.substring(1)}', radix: 16));

FractionalOffset _handleAt(WidgetTester tester) =>
    tester.widget<Align>(_handle).alignment as FractionalOffset;

/// The point of the spectrum box at ([x], [y]), as fractions of its size.
Offset _at(WidgetTester tester, double x, double y) {
  final rect = tester.getRect(_spectrumBox);
  return rect.topLeft + Offset(rect.width * x, rect.height * y);
}

FocusOutline _ring(WidgetTester tester) => tester.widget<FocusOutline>(
  find.ancestor(of: _spectrumBox, matching: find.byType(FocusOutline)).first,
);

Widget _app(Widget child) => CoUIApp(
  theme: const ThemeData(),
  home: Align(alignment: Alignment.topLeft, child: child),
);

Future<List<Color>> _pump(
  WidgetTester tester, {
  Color color = _kStart,
  bool showHexInput = true,
  bool enabled = true,
  CoreColorPickerStyle? style,
}) async {
  final changes = <Color>[];
  await tester.pumpWidget(
    _app(
      SizedBox(
        width: _kWidth,
        child: ColorPicker(
          color: color,
          onChanged: changes.add,
          enabled: enabled,
          showHexInput: showHexInput,
          promptMode: .spectrum,
          colorPickerStyle: style,
        ),
      ),
    ),
  );
  return changes;
}

/// A caller that hands every picked colour back, as a form state would.
class _Controlled extends StatefulWidget {
  const _Controlled({required this.changes});

  final List<Color> changes;

  @override
  State<_Controlled> createState() => _ControlledState();
}

class _ControlledState extends State<_Controlled> {
  Color _value = _kStart;

  @override
  Widget build(BuildContext context) => ColorPicker(
    color: _value,
    onChanged: (next) {
      widget.changes.add(next);
      setState(() => _value = next);
    },
    showHexInput: true,
    promptMode: .spectrum,
  );
}

void main() {
  group('ColorPicker default presentation', () {
    testWidgets('stays the field trigger with the hex input beside it', (
      tester,
    ) async {
      expect(
        CoreColorPickerContract.defaultPromptMode,
        CoreColorPickerPromptMode.popover,
      );
      await tester.pumpWidget(
        _app(const ColorPicker(color: _kStart, showHexInput: true)),
      );
      expect(find.byType(Popover), findsOneWidget);
      expect(_chevron, findsOneWidget);
      expect(_spectrumBox, findsNothing);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.variant, isNull);
      expect(
        tester.getSize(find.byType(TextField)).width,
        CoreColorPickerStyle.defaultHexInputWidth,
      );

      // The trigger still opens the full panel.
      await tester.tap(_chevron);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(ToggleGroup<CoreColorPickerMode>), findsOneWidget);
      expect(_spectrumBox, findsNothing);
    });
  });

  group('ColorPicker spectrum presentation', () {
    testWidgets('draws the spectrum in place with the hex input under it', (
      tester,
    ) async {
      await _pump(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(Popover), findsNothing);
      expect(_chevron, findsNothing);
      expect(find.byType(ToggleGroup<CoreColorPickerMode>), findsNothing);

      final box = tester.getRect(_spectrumBox);
      expect(box.width, _kWidth);
      expect(box.height, CoreColorPickerStyle.defaultSpectrumHeight);
      final field = tester.getRect(find.byType(TextField));
      expect(field.width, _kWidth);
      expect(
        field.top - box.bottom,
        CoreColorPickerStyle.defaultSpectrumSpacing,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).variant,
        CoreTextFieldVariant.filled,
      );

      final clip = tester.widget<ClipRRect>(
        // The nearest clip — the app root draws its own.
        find.ancestor(of: _spectrumBox, matching: find.byType(ClipRRect)).first,
      );
      expect(clip.borderRadius, BorderRadius.circular(CoreRadius.radius8));
    });

    testWidgets('paints the spectrum colours across under a fading black', (
      tester,
    ) async {
      await _pump(tester);
      final across =
          (tester.widget<DecoratedBox>(_spectrumBox).decoration
                      as BoxDecoration)
                  .gradient!
              as LinearGradient;
      expect(across.colors, [
        for (final c in kColorPickerSpectrumColors) Color(c.value),
      ]);
      expect(across.stops, isNull);

      final shade = tester.widget<DecoratedBox>(
        find.descendant(of: _spectrumBox, matching: find.byType(DecoratedBox)),
      );
      final down =
          (shade.decoration as BoxDecoration).gradient! as LinearGradient;
      expect(down.begin, Alignment.topCenter);
      expect(down.end, Alignment.bottomCenter);
      expect(down.colors.first.a, 0);
      expect(down.colors.last.a, closeTo(kColorPickerSpectrumShade, 1e-6));
      expect(down.colors.last.r, 0);
    });

    testWidgets('without showHexInput the spectrum stands alone', (
      tester,
    ) async {
      await _pump(tester, showHexInput: false);
      expect(_spectrumBox, findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('a press picks the colour under the pointer and the hex '
        'input shows it', (tester) async {
      final changes = await _pump(tester);
      await tester.tapAt(_at(tester, 0.25, 0.3));
      await tester.pump();

      final hex = colorPickerSpectrumHex(x: 0.25, y: 0.3);
      expect(changes, [_color(hex)]);
      expect(
        find.descendant(of: find.byType(TextField), matching: find.text(hex)),
        findsOneWidget,
      );
      expect(_handleAt(tester).dx, closeTo(0.25, 1e-9));
      expect(_handleAt(tester).dy, closeTo(0.3, 1e-9));
    });

    testWidgets('a drag follows the pointer and stops at the edges', (
      tester,
    ) async {
      final changes = await _pump(tester);
      final gesture = await tester.startGesture(_at(tester, 0.1, 0.1));
      await gesture.moveTo(_at(tester, 0.5, 0.5));
      await tester.pump();
      await gesture.moveTo(_at(tester, 1.5, -0.5));
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(changes.length, greaterThanOrEqualTo(2));
      expect(changes.last, _color(colorPickerSpectrumHex(x: 1, y: 0)));
      expect(_handleAt(tester), FractionalOffset.topRight);
    });

    testWidgets('a typed hex is committed and moves the handle to it', (
      tester,
    ) async {
      final changes = await _pump(tester);
      await tester.enterText(find.byType(TextField), '#3D5CDC');
      await tester.pump();

      expect(changes.last, const Color(0xFF3D5CDC));
      expect(_handleAt(tester).dx, closeTo(1, 0.01));
      expect(_handleAt(tester).dy, closeTo(0, 0.01));
      // An unfinished hex commits nothing.
      await tester.enterText(find.byType(TextField), '#12');
      await tester.pump();
      expect(changes.last, const Color(0xFF3D5CDC));
    });

    testWidgets('the arrow keys move the picked point, Shift by ten steps', (
      tester,
    ) async {
      final changes = await _pump(tester);
      await tester.tapAt(_at(tester, 0.5, 0.5));
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(
        changes.last,
        _color(colorPickerSpectrumHex(x: 0.5 + 0.01, y: 0.5)),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(
        changes.last,
        _color(colorPickerSpectrumHex(x: 0.5 + 0.01, y: 0.5 + 0.01)),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(
        changes.last,
        _color(
          colorPickerSpectrumHex(x: 0.5 + 0.01 - 0.1, y: 0.5 + 0.01 - 0.1),
        ),
      );
      expect(_handleAt(tester).dx, closeTo(0.41, 1e-9));
      expect(_handleAt(tester).dy, closeTo(0.41, 1e-9));

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(_handleAt(tester).dx, closeTo(0.51, 1e-9));
      expect(_handleAt(tester).dy, closeTo(0.51, 1e-9));
      expect(
        changes.last,
        _color(
          colorPickerSpectrumHex(
            x: 0.5 + 0.01 - 0.1 + 0.1,
            y: 0.5 + 0.01 - 0.1 + 0.1,
          ),
        ),
      );
    });

    testWidgets('the arrow keys stop at the edge without repeating the '
        'colour', (tester) async {
      final changes = await _pump(tester);
      await tester.tapAt(_at(tester, 0.995, 0));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(changes.last, _color(colorPickerSpectrumHex(x: 1, y: 0)));
      final count = changes.length;

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(changes, hasLength(count));
      expect(_handleAt(tester), FractionalOffset.topRight);
    });

    testWidgets('keyboard focus shows the ring; a press hides it', (
      tester,
    ) async {
      await _pump(tester);
      expect(_ring(tester).focused, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_ring(tester).focused, isTrue);
      expect(
        _ring(tester).focusOutlineStyle?.borderRadius,
        CoreColorPickerStyle.defaultSpectrumBorderRadius,
      );

      await tester.tapAt(_at(tester, 0.5, 0.5));
      await tester.pump();
      expect(_ring(tester).focused, isFalse);

      // A key press is keyboard use again.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_ring(tester).focused, isTrue);
    });

    testWidgets('is announced as a slider whose value is the hex', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final start = colorPickerSpectrumHex(x: 0.5, y: 0.5);
      final changes = await _pump(tester, color: _color(start));
      final point = colorPickerSpectrumPoint(start);
      final increased = colorPickerSpectrumHex(
        x: point.x + kColorPickerSpectrumStep,
        y: point.y,
      );
      final decreased = colorPickerSpectrumHex(
        x: point.x - kColorPickerSpectrumStep,
        y: point.y,
      );

      final node = tester.getSemantics(find.bySemanticsLabel(_kLabel));
      expect(
        node,
        isSemantics(
          label: _kLabel,
          value: start,
          increasedValue: increased,
          decreasedValue: decreased,
          isSlider: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );

      node.owner!.performAction(node.id, SemanticsAction.increase);
      await tester.pump();
      expect(changes.last, _color(increased));

      // Back to the start, then one step past it the other way.
      for (var press = 0; press < 2; press++) {
        final current = tester.getSemantics(find.bySemanticsLabel(_kLabel));
        current.owner!.performAction(current.id, SemanticsAction.decrease);
        await tester.pump();
      }
      expect(changes.last, _color(decreased));
      semantics.dispose();
    });

    testWidgets('no colour draws no handle and leaves the hex input empty', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final changes = await _pump(
        tester,
        color: const Color(0x00000000),
      );
      expect(_handle, findsNothing);
      expect(tester.widget<TextField>(find.byType(TextField)).initialValue, '');
      expect(
        tester.getSemantics(find.bySemanticsLabel(_kLabel)),
        isSemantics(value: _kNoColour),
      );

      await tester.tapAt(_at(tester, 0.5, 0.5));
      await tester.pump();
      expect(changes, [_color(colorPickerSpectrumHex(x: 0.5, y: 0.5))]);
      expect(_handle, findsOneWidget);
      semantics.dispose();
    });

    testWidgets('disabled, it stays in view and takes no input', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final changes = await _pump(tester, enabled: false);
      expect(_spectrumBox, findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);

      await tester.tapAt(_at(tester, 0.5, 0.5));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(changes, isEmpty);
      expect(_ring(tester).focused, isFalse);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_kLabel)),
        isSemantics(
          isSlider: true,
          hasEnabledState: true,
          isEnabled: false,
          hasIncreaseAction: false,
          hasDecreaseAction: false,
        ),
      );
      semantics.dispose();
    });

    testWidgets('a colour handed in moves the handle to it', (tester) async {
      await _pump(tester);
      await _pump(tester, color: const Color(0xFF3D5CDC));
      expect(_handleAt(tester).dx, closeTo(1, 0.01));
      expect(_handleAt(tester).dy, closeTo(0, 0.01));
      expect(
        find.descendant(
          of: find.byType(TextField),
          matching: find.text('#3D5CDC'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a caller handing the picked colour back keeps the handle '
        'where it was picked', (tester) async {
      final changes = <Color>[];
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: _kWidth,
            child: _Controlled(changes: changes),
          ),
        ),
      );
      await tester.tapAt(_at(tester, 0.25, 0.3));
      await tester.pump();
      expect(changes, [_color(colorPickerSpectrumHex(x: 0.25, y: 0.3))]);
      // Not moved to the point the rounded hex maps back to.
      expect(_handleAt(tester).dx, closeTo(0.25, 1e-9));
      expect(_handleAt(tester).dy, closeTo(0.3, 1e-9));
    });

    testWidgets('a parent with no width limit gets the panel width', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const Row(
            children: [ColorPicker(color: _kStart, promptMode: .spectrum)],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(_spectrumBox).width,
        CoreColorPickerStyle.defaultPopoverWidth,
      );
    });

    testWidgets('the style sets the height, corner radius and spacing', (
      tester,
    ) async {
      await _pump(
        tester,
        style: const CoreColorPickerStyle(
          spectrumHeight: 100,
          spectrumBorderRadius: CoreBorderRadius.all(CoreRadius.radius4),
          spectrumSpacing: 8,
        ),
      );
      final box = tester.getRect(_spectrumBox);
      expect(box.height, 100);
      expect(tester.getRect(find.byType(TextField)).top - box.bottom, 8);
      final clip = tester.widget<ClipRRect>(
        // The nearest clip — the app root draws its own.
        find.ancestor(of: _spectrumBox, matching: find.byType(ClipRRect)).first,
      );
      expect(clip.borderRadius, BorderRadius.circular(CoreRadius.radius4));
      expect(
        _ring(tester).focusOutlineStyle?.borderRadius,
        const CoreBorderRadius.all(CoreRadius.radius4),
      );
    });
  });
}

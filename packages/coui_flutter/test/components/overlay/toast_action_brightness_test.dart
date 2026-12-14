import 'dart:math' as math;

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';

// The action of a toast is drawn in the opposite of the page's brightness
// (#332): the slab is the inverse surface, so a button's page colours — its
// fill as well as its label — are the wrong pair on it. Read off what is
// painted, in all four modes the kit ships.

/// The WCAG AA floor for text.
const double _kTextContrast = 4.5;

/// A page mode: its theme, and the scheme the action should read.
typedef _Mode = ({
  String name,
  bool highContrast,
  CoreThemeMode themeMode,
  CoreThemeData page,
  CoreThemeData action,
});

final List<_Mode> _kModes = [
  (
    name: 'light',
    highContrast: false,
    themeMode: CoreThemeMode.light,
    page: CoreThemePresets.light,
    action: CoreThemePresets.dark,
  ),
  (
    name: 'dark',
    highContrast: false,
    themeMode: CoreThemeMode.dark,
    page: CoreThemePresets.dark,
    action: CoreThemePresets.light,
  ),
  (
    name: 'high-contrast light',
    highContrast: true,
    themeMode: CoreThemeMode.light,
    page: CoreThemePresets.highContrastLight,
    action: CoreThemePresets.highContrastDark,
  ),
  (
    name: 'high-contrast dark',
    highContrast: true,
    themeMode: CoreThemeMode.dark,
    page: CoreThemePresets.highContrastDark,
    action: CoreThemePresets.highContrastLight,
  ),
];

Widget _app(_Mode mode, Widget toast) => MediaQuery(
  data: MediaQueryData(
    size: const Size(800, 600),
    highContrast: mode.highContrast,
  ),
  child: CoUIApp(
    theme: ThemeData.fromCore(CoreThemePresets.light),
    darkTheme: ThemeData.fromCore(CoreThemePresets.dark),
    highContrastTheme: ThemeData.fromCore(CoreThemePresets.highContrastLight),
    highContrastDarkTheme: ThemeData.fromCore(
      CoreThemePresets.highContrastDark,
    ),
    themeMode: mode.themeMode,
    home: Center(child: SizedBox(width: 340, child: toast)),
  ),
);

Button _undo(CoreButtonVariant variant, {CoreComponentSize? size}) => Button(
  variant: variant,
  size: size ?? CoreComponentSize.sm,
  onPressed: () {},
  child: const Text('Undo'),
);

Color _ink(WidgetTester tester, String text) => tester
    .renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style!
    .color!;

/// The fill the action paints, or null when it paints none.
Color? _fill(WidgetTester tester) {
  final boxes = find.descendant(
    of: find.byType(Button),
    matching: find.byType(DecoratedBox),
  );
  for (final element in boxes.evaluate()) {
    final decoration = (element.widget as DecoratedBox).decoration;
    if (decoration is BoxDecoration && (decoration.color?.a ?? 0) > 0) {
      return decoration.color;
    }
  }

  return null;
}

Color _token(CoreThemeData theme, CoreColorToken token) => ThemeData.fromCore(
  theme,
).colorScheme.resolve(CoreColor.token(token)).toValue();

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();

  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final mode in _kModes) {
    group(mode.name, () {
      testWidgets('a tonal action paints the opposite brightness', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            mode,
            Toast(message: 'Saved', action: _undo(CoreButtonVariant.tonal)),
          ),
        );
        await tester.pumpAndSettle();

        final ink = _ink(tester, 'Undo');
        final fill = _fill(tester);
        expect(fill, _token(mode.action, CoreColors.primaryContainer));
        expect(ink, _token(mode.action, CoreColors.onPrimaryContainer));
        expect(_contrast(ink, fill!), greaterThanOrEqualTo(_kTextContrast));
      });

      testWidgets('a ghost action reads on the slab', (tester) async {
        await tester.pumpWidget(
          _app(
            mode,
            Toast(message: 'Saved', action: _undo(CoreButtonVariant.ghost)),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          _contrast(
            _ink(tester, 'Undo'),
            _token(mode.page, CoreColors.inverseSurface),
          ),
          greaterThanOrEqualTo(_kTextContrast),
        );
      });

      testWidgets('the toast itself and a plain action stay as they are', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            mode,
            Toast(message: 'Saved', action: _undo(CoreButtonVariant.plain)),
          ),
        );
        await tester.pumpAndSettle();

        final own = _token(mode.page, CoreColors.inverseOnSurface);
        expect(_ink(tester, 'Saved'), own);
        expect(_ink(tester, 'Undo'), own);
        expect(
          find.descendant(
            of: find.byType(Toast),
            matching: find.byType(BrightnessScope),
          ),
          findsNothing,
        );
      });
    });
  }

  testWidgets('the action follows the page when its theme changes', (
    tester,
  ) async {
    final toast = Toast(
      message: 'Saved',
      action: _undo(CoreButtonVariant.tonal),
    );
    for (final mode in _kModes.take(2)) {
      await tester.pumpWidget(_app(mode, toast));
      await tester.pumpAndSettle();
      expect(_fill(tester), _token(mode.action, CoreColors.primaryContainer));
    }
  });

  testWidgets('an action wrapped in another widget is drawn the same', (
    tester,
  ) async {
    final mode = _kModes.first;
    await tester.pumpWidget(
      _app(
        mode,
        Toast(
          message: 'Saved',
          action: Semantics(child: _undo(CoreButtonVariant.tonal)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_fill(tester), _token(mode.action, CoreColors.primaryContainer));
  });

  group('the toast keeps its height when an sm action joins it', () {
    for (final description in [null, 'All saved.']) {
      testWidgets(description == null ? 'one line' : 'with a description', (
        tester,
      ) async {
        Future<double> heightWith(Widget? action) async {
          await tester.pumpWidget(
            _app(
              _kModes.first,
              Toast(
                message: 'Saved',
                description: description,
                action: action,
              ),
            ),
          );
          await tester.pumpAndSettle();

          return tester.getSize(find.byType(Toast)).height;
        }

        final bare = await heightWith(null);
        expect(bare, description == null ? 48 : 70);
        expect(await heightWith(_undo(CoreButtonVariant.tonal)), bare);
        // The action sits on the panel's centre line.
        expect(
          tester.getCenter(find.byType(Button)).dy,
          moreOrLessEquals(tester.getCenter(find.byType(Toast)).dy),
        );
      });
    }

    testWidgets('actionPadding moves it', (tester) async {
      await tester.pumpWidget(
        _app(
          _kModes.first,
          Toast(
            message: 'Saved',
            action: _undo(CoreButtonVariant.tonal),
            toastStyle: const CoreToastStyle(
              actionPadding: CoreEdgeInsets.symmetric(
                vertical: CoreSpace.space16,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(Toast)).height, 32 + 16 * 2);
    });
  });
}

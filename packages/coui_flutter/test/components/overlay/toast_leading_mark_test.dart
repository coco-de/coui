// #301 — `CoreToastStyle.leadingMark` picks what leads the message: the
// variant's glyph (the default, so a toast that states none draws what it
// always drew), a dot in the variant row's dot colour on every variant, or
// nothing. `showIcon: false` still hides whichever mark is picked.
import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

const String _kMessage = 'Saved';

/// The toast lays out in a slot this wide.
const double _kSlotWidth = 400;

/// The dot: the one round box the toast draws (no dismiss button here).
final Finder _dot = find.descendant(
  of: find.byType(Toast),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is BoxDecoration &&
        (widget.decoration as BoxDecoration).shape == BoxShape.circle,
  ),
);

Finder _glyph(IconName name) =>
    find.byWidgetPredicate((widget) => widget is Icon && widget.icon == name);

Future<void> _pump(
  WidgetTester tester,
  Toast toast, {
  CoreComponentTheme? componentTheme,
  ThemeData? theme,
}) async {
  await pumpTestApp(
    tester,
    SizedBox(width: _kSlotWidth, child: toast),
    theme: theme,
    componentTheme: componentTheme,
  );
  await tester.pumpAndSettle();
}

ThemeData _theme(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Toast)));

/// How far the message starts from the panel's leading edge.
double _messageStart(WidgetTester tester) =>
    tester.getTopLeft(find.text(_kMessage)).dx -
    tester.getTopLeft(find.byType(Toast)).dx;

Color? _dotColor(WidgetTester tester) =>
    (tester.widget<DecoratedBox>(_dot).decoration as BoxDecoration).color;

const CoreToastStyle _kDot = CoreToastStyle(
  leadingMark: CoreToastLeadingMark.dot,
);

/// The dot picked once, in the theme, for every toast.
const CoreComponentTheme _kDotTheme = CoreComponentTheme(
  toast: CoreToastTheme(style: _kDot),
);

void main() {
  group('Toast leading mark (#301)', () {
    testWidgets('states none: the glyph and no dot, as before', (tester) async {
      await _pump(
        tester,
        const Toast(message: _kMessage, variant: CoreToastVariant.success),
      );

      expect(_glyph(LucideIcons.circleCheck), findsOneWidget);
      expect(_dot, findsNothing);
      final theme = _theme(tester);
      expect(
        _messageStart(tester),
        moreOrLessEquals(
          (CoreToastStyle.defaultPanelPadding.left +
                  CoreToastStyle.defaultIconStyle.size! +
                  CoreToastStyle.defaultIconContentGapStyle.size!) *
              theme.scaling,
        ),
      );
    });

    for (final (variant, glyph, expected) in [
      (
        CoreToastVariant.neutral,
        null,
        const CoreColor.token(
          CoreColors.inverseOnSurface,
          opacity: CoreOpacity.opacity50,
        ),
      ),
      (
        CoreToastVariant.success,
        LucideIcons.circleCheck,
        CoreColor.successIcon,
      ),
      (
        CoreToastVariant.destructive,
        LucideIcons.circleAlert,
        CoreColor.errorIcon,
      ),
    ]) {
      testWidgets('dot: ${variant.name} draws an 8 dot in its colour, 12 '
          'from the message, in place of the glyph', (tester) async {
        await _pump(
          tester,
          Toast(message: _kMessage, variant: variant, toastStyle: _kDot),
        );

        final theme = _theme(tester);
        expect(_dot, findsOneWidget);
        if (glyph != null) expect(_glyph(glyph), findsNothing);
        expect(
          tester.getSize(_dot),
          Size.square(CoreToastStyle.defaultDotSize * theme.scaling),
        );
        expect(
          _dotColor(tester),
          theme.colorScheme.resolve(expected).toValue(),
        );
        expect(
          _messageStart(tester),
          moreOrLessEquals(
            (CoreToastStyle.defaultPanelPadding.left +
                    CoreToastStyle.defaultDotSize +
                    CoreToastStyle.defaultDotContentGapStyle.size!) *
                theme.scaling,
          ),
        );
        // Centred on the row, as the glyph is.
        expect(
          tester.getCenter(_dot).dy,
          moreOrLessEquals(tester.getCenter(find.text(_kMessage)).dy),
        );
      });
    }

    testWidgets('none: no glyph, no dot, the message at the panel inset', (
      tester,
    ) async {
      await _pump(
        tester,
        const Toast(
          message: _kMessage,
          variant: CoreToastVariant.success,
          toastStyle: CoreToastStyle(leadingMark: CoreToastLeadingMark.none),
        ),
      );

      expect(_glyph(LucideIcons.circleCheck), findsNothing);
      expect(_dot, findsNothing);
      expect(
        _messageStart(tester),
        moreOrLessEquals(
          CoreToastStyle.defaultPanelPadding.left * _theme(tester).scaling,
        ),
      );
    });

    testWidgets('showIcon: false hides the dot and its gap too', (
      tester,
    ) async {
      await _pump(
        tester,
        const Toast(message: _kMessage, showIcon: false, toastStyle: _kDot),
      );

      expect(_dot, findsNothing);
      expect(
        _messageStart(tester),
        moreOrLessEquals(
          CoreToastStyle.defaultPanelPadding.left * _theme(tester).scaling,
        ),
      );
    });

    testWidgets('a theme picks the dot once for every toast', (tester) async {
      await _pump(
        tester,
        const Toast(message: _kMessage, variant: CoreToastVariant.success),
        componentTheme: _kDotTheme,
      );

      expect(_dot, findsOneWidget);
      expect(_glyph(LucideIcons.circleCheck), findsNothing);
    });

    testWidgets('the instance still wins over the theme', (tester) async {
      await _pump(
        tester,
        const Toast(
          message: _kMessage,
          variant: CoreToastVariant.success,
          toastStyle: CoreToastStyle(leadingMark: CoreToastLeadingMark.icon),
        ),
        componentTheme: _kDotTheme,
      );

      expect(_dot, findsNothing);
      expect(_glyph(LucideIcons.circleCheck), findsOneWidget);
    });

    testWidgets('the dot and its gap follow the theme scaling', (
      tester,
    ) async {
      const scaling = 1.25;
      await _pump(
        tester,
        const Toast(message: _kMessage, toastStyle: _kDot),
        theme: const ThemeData(scaling: scaling),
      );

      expect(_theme(tester).scaling, scaling);
      expect(
        tester.getSize(_dot),
        const Size.square(CoreToastStyle.defaultDotSize * scaling),
      );
      expect(
        _messageStart(tester),
        moreOrLessEquals(
          (CoreToastStyle.defaultPanelPadding.left +
                  CoreToastStyle.defaultDotSize +
                  CoreToastStyle.defaultDotContentGapStyle.size!) *
              scaling,
        ),
      );
    });

    testWidgets('dotSize and dotContentGapStyle size and space the dot', (
      tester,
    ) async {
      await _pump(
        tester,
        const Toast(
          message: _kMessage,
          toastStyle: CoreToastStyle(
            leadingMark: CoreToastLeadingMark.dot,
            dotSize: 10,
            dotContentGapStyle: CoreGapStyle(size: 6),
          ),
        ),
      );

      final scaling = _theme(tester).scaling;
      expect(tester.getSize(_dot), Size.square(10 * scaling));
      expect(
        _messageStart(tester),
        moreOrLessEquals(
          (CoreToastStyle.defaultPanelPadding.left + 10 + 6) * scaling,
        ),
      );
    });
  });
}

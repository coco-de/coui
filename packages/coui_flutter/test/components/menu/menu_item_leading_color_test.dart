// #280 — a colour stated on the leading slot reaches the caller's glyph: at
// rest and while active, unless the row states an ink for its active fill;
// a selected or disabled row keeps drawing it in that state's foreground.
// No colour stated keeps the glyph on the row's foreground, as before.
//
// #293 — the colour is a neutral row's only: a critical row's glyph rests in
// the tone's foreground (error) whichever layer states a colour, and keeps
// its selected / disabled / active-ink transitions.
import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

const CoreColor _kMuted = CoreColor.onSurfaceVariant;
const CoreColor _kInk = CoreColor.primary;

/// A row that states a fill and an ink for its active state.
const CoreMenuItemStyle _kActiveInk = CoreMenuItemStyle(
  leadingIconStyle: CoreIconStyle(color: _kMuted),
  hoverBackgroundColor: CoreColor.surfaceContainer,
  activeForegroundColor: _kInk,
);

Future<void> _pump(WidgetTester tester, Widget child) => pumpTestApp(
  tester,
  SizedBox(width: 240, child: child),
  theme: ThemeData.fromCore(CoreThemePresets.light),
);

/// The leading colour stated once, in the theme, for every row.
const CoreComponentTheme _kMutedTheme = CoreComponentTheme(
  menuItem: CoreMenuItemTheme(
    style: CoreMenuItemStyle(leadingIconStyle: CoreIconStyle(color: _kMuted)),
  ),
);

/// Runs [resolve] under [_kMutedTheme].
Future<void> _pumpThemed(
  WidgetTester tester,
  void Function(BuildContext context) resolve,
) => pumpTestApp(
  tester,
  componentTheme: _kMutedTheme,
  SizedBox(
    width: 240,
    child: Builder(
      builder: (context) {
        resolve(context);
        return const SizedBox();
      },
    ),
  ),
);

Color _token(WidgetTester tester, CoreColor color) => Theme.of(
  tester.element(find.byType(SizedBox).first),
).colorScheme.resolve(color).toValue();

void main() {
  group('resolveMenuItem leading colour (#280)', () {
    testWidgets('unstated: the glyph keeps the row foreground', (
      tester,
    ) async {
      late ResolvedMenuItem resolved;
      await _pump(
        tester,
        Builder(
          builder: (context) {
            resolved = resolveMenuItem(
              context,
              size: CoreMenuItemSize.sm,
              tone: CoreMenuItemTone.neutral,
            );
            return const SizedBox();
          },
        ),
      );

      final foreground = resolved.labelTextStyle.color;
      expect(resolved.leadingIconTheme.color, foreground);
      expect(resolved.activeLeadingIconTheme.color, foreground);
      expect(
        resolved.selectedLeadingIconTheme.color,
        resolved.selectedLabelTextStyle.color,
      );
      expect(
        resolved.disabledLeadingIconTheme.color,
        resolved.disabledLabelTextStyle.color,
      );
    });

    testWidgets('stated: the resting and active glyph take it, selected and '
        'disabled keep their foreground', (tester) async {
      late ResolvedMenuItem resolved;
      await _pump(
        tester,
        Builder(
          builder: (context) {
            resolved = resolveMenuItem(
              context,
              size: CoreMenuItemSize.sm,
              tone: CoreMenuItemTone.neutral,
              menuItemStyle: const CoreMenuItemStyle(
                leadingIconStyle: CoreIconStyle(color: _kMuted),
              ),
            );
            return const SizedBox();
          },
        ),
      );

      final muted = _token(tester, _kMuted);
      expect(muted, isNot(resolved.labelTextStyle.color));
      expect(resolved.leadingIconTheme.color, muted);
      expect(resolved.activeLeadingIconTheme.color, muted);
      expect(
        resolved.selectedLeadingIconTheme.color,
        resolved.selectedLabelTextStyle.color,
      );
      expect(
        resolved.disabledLeadingIconTheme.color,
        resolved.disabledLabelTextStyle.color,
      );
      // The size still comes from the ladder (16 on sm).
      expect(resolved.leadingIconTheme.size, 16);
      // The label, the mark and the chevron are not the leading slot.
      expect(resolved.markIconTheme.color, resolved.labelTextStyle.color);
    });

    testWidgets('an ink the row states for its active fill wins while active', (
      tester,
    ) async {
      late ResolvedMenuItem resolved;
      await _pump(
        tester,
        Builder(
          builder: (context) {
            resolved = resolveMenuItem(
              context,
              size: CoreMenuItemSize.sm,
              tone: CoreMenuItemTone.neutral,
              menuItemStyle: _kActiveInk,
            );
            return const SizedBox();
          },
        ),
      );

      expect(resolved.leadingIconTheme.color, _token(tester, _kMuted));
      expect(resolved.activeLeadingIconTheme.color, _token(tester, _kInk));
    });

    testWidgets('the theme states it, the instance wins, a size stays', (
      tester,
    ) async {
      final themed = <CoreMenuItemTone, ResolvedMenuItem>{};
      final instance = <CoreMenuItemTone, ResolvedMenuItem>{};
      await _pumpThemed(
        tester,
        (context) {
          for (final tone in CoreMenuItemTone.values) {
            themed[tone] = resolveMenuItem(
              context,
              size: CoreMenuItemSize.sm,
              tone: tone,
            );
            instance[tone] = resolveMenuItem(
              context,
              size: CoreMenuItemSize.sm,
              tone: tone,
              menuItemStyle: const CoreMenuItemStyle(
                leadingIconStyle: CoreIconStyle(
                  size: CoreIconSize.size20,
                  color: _kInk,
                ),
              ),
            );
          }
        },
      );

      final neutral = themed[CoreMenuItemTone.neutral]!;
      expect(neutral.leadingIconTheme.color, _token(tester, _kMuted));
      expect(
        neutral.leadingIconTheme.color,
        isNot(neutral.labelTextStyle.color),
      );
      expect(
        instance[CoreMenuItemTone.neutral]!.leadingIconTheme.color,
        _token(tester, _kInk),
      );
      // The size reaches every tone — only the colour is the neutral row's.
      for (final tone in CoreMenuItemTone.values) {
        expect(instance[tone]!.leadingIconTheme.size, 20, reason: '$tone');
      }
    });
  });

  group('a critical row reads no stated leading colour (#293)', () {
    testWidgets('the theme and the instance colour rest in the error '
        'foreground, active included', (tester) async {
      late ResolvedMenuItem themed;
      late ResolvedMenuItem instance;
      await _pumpThemed(
        tester,
        (context) {
          themed = resolveMenuItem(
            context,
            size: CoreMenuItemSize.sm,
            tone: CoreMenuItemTone.critical,
          );
          instance = resolveMenuItem(
            context,
            size: CoreMenuItemSize.sm,
            tone: CoreMenuItemTone.critical,
            menuItemStyle: const CoreMenuItemStyle(
              leadingIconStyle: CoreIconStyle(color: _kInk),
            ),
          );
        },
      );

      final error = _token(tester, CoreColor.error);
      for (final row in [themed, instance]) {
        expect(row.labelTextStyle.color, error);
        expect(row.leadingIconTheme.color, error);
        // The critical tone states a fill but no ink for its active state,
        // so the active glyph keeps the resting one.
        expect(row.activeLeadingIconTheme.color, error);
      }
    });

    testWidgets('selected and disabled keep their own foreground', (
      tester,
    ) async {
      late ResolvedMenuItem resolved;
      await _pumpThemed(
        tester,
        (context) => resolved = resolveMenuItem(
          context,
          size: CoreMenuItemSize.sm,
          tone: CoreMenuItemTone.critical,
        ),
      );

      expect(
        resolved.selectedLeadingIconTheme.color,
        resolved.selectedLabelTextStyle.color,
      );
      expect(
        resolved.disabledLeadingIconTheme.color,
        resolved.disabledLabelTextStyle.color,
      );
      expect(
        resolved.disabledLeadingIconTheme.color,
        isNot(_token(tester, CoreColor.error)),
      );
    });

    testWidgets('an ink the row states for its active fill still wins while '
        'active', (tester) async {
      late ResolvedMenuItem resolved;
      await _pump(
        tester,
        Builder(
          builder: (context) {
            resolved = resolveMenuItem(
              context,
              size: CoreMenuItemSize.sm,
              tone: CoreMenuItemTone.critical,
              menuItemStyle: _kActiveInk,
            );
            return const SizedBox();
          },
        ),
      );

      expect(resolved.leadingIconTheme.color, _token(tester, CoreColor.error));
      expect(resolved.activeLeadingIconTheme.color, _token(tester, _kInk));
    });
  });

  group('MenuItem leading glyph colour (#280)', () {
    Future<Color? Function()> pumpRow(
      WidgetTester tester, {
      CoreMenuItemStyle? menuItemStyle,
      CoreMenuItemTone tone = CoreMenuItemTone.neutral,
      CoreComponentTheme? componentTheme,
      bool selected = false,
      bool enabled = true,
    }) async {
      Color? color;
      await pumpTestApp(
        tester,
        SizedBox(
          width: 240,
          child: MenuItem(
            label: const Text('Copy'),
            tone: tone,
            leading: Builder(
              builder: (context) {
                color = IconTheme.of(context).color;
                return const SizedBox.square(dimension: 16);
              },
            ),
            selected: selected,
            enabled: enabled,
            menuItemStyle: menuItemStyle,
            onPressed: () {},
          ),
        ),
        theme: ThemeData.fromCore(CoreThemePresets.light),
        componentTheme: componentTheme,
      );
      return () => color;
    }

    /// Connects a mouse before the row mounts: `FocusableActionDetector`
    /// snapshots the highlight mode in its first post-frame callback, and a
    /// mouse that connects afterwards never shows a hover highlight.
    Future<TestGesture> connectMouse(WidgetTester tester) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      return mouse;
    }

    Future<void> hover(WidgetTester tester, TestGesture mouse) async {
      await mouse.moveTo(tester.getCenter(find.text('Copy')));
      await tester.pumpAndSettle();
    }

    /// How many `Position` layers the row draws — the wash is one of them,
    /// so a hovered neutral row draws one more.
    int layers(WidgetTester tester) => find
        .descendant(of: find.byType(MenuItem), matching: find.byType(Position))
        .evaluate()
        .length;

    testWidgets('keeps the stated colour at rest and under the pointer', (
      tester,
    ) async {
      final mouse = await connectMouse(tester);
      final color = await pumpRow(
        tester,
        menuItemStyle: const CoreMenuItemStyle(
          leadingIconStyle: CoreIconStyle(color: _kMuted),
        ),
      );
      final muted = _token(tester, _kMuted);
      final resting = layers(tester);
      expect(color(), muted);

      await hover(tester, mouse);
      expect(layers(tester), resting + 1, reason: 'the row is hovered');
      expect(color(), muted);
    });

    testWidgets('takes the active ink under the pointer when the row states '
        'one', (tester) async {
      final mouse = await connectMouse(tester);
      final color = await pumpRow(tester, menuItemStyle: _kActiveInk);
      expect(color(), _token(tester, _kMuted));

      await hover(tester, mouse);
      expect(color(), _token(tester, _kInk));
    });

    testWidgets('a selected row draws it in the selected foreground', (
      tester,
    ) async {
      final color = await pumpRow(
        tester,
        selected: true,
        menuItemStyle: const CoreMenuItemStyle(
          leadingIconStyle: CoreIconStyle(color: _kMuted),
        ),
      );

      expect(
        color(),
        _token(tester, CoreMenuItemStyle.defaultSelectedForegroundColor),
      );
      expect(color(), isNot(_token(tester, _kMuted)));
    });

    testWidgets('a critical row under a themed colour draws the error '
        'foreground at rest and under the pointer (#293)', (tester) async {
      final mouse = await connectMouse(tester);
      final color = await pumpRow(
        tester,
        tone: CoreMenuItemTone.critical,
        componentTheme: _kMutedTheme,
      );
      final error = _token(tester, CoreColor.error);
      expect(color(), error);

      await hover(tester, mouse);
      expect(color(), error);
    });

    testWidgets('a neutral row under the same theme keeps the themed colour '
        '(#293)', (tester) async {
      final color = await pumpRow(tester, componentTheme: _kMutedTheme);

      expect(color(), _token(tester, _kMuted));
    });

    testWidgets(
      'a disabled critical row draws the disabled foreground (#293)',
      (
        tester,
      ) async {
        final color = await pumpRow(
          tester,
          tone: CoreMenuItemTone.critical,
          componentTheme: _kMutedTheme,
          enabled: false,
        );

        expect(
          color(),
          _token(tester, CoreMenuItemStyle.defaultDisabledForegroundColor),
        );
      },
    );
  });
}

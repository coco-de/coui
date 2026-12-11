// #281 — `CoreMenuItemStyle.markPlacement: end` moves the mark seat (the
// drawn mark and the reserved column alike) after the trailing slot, and
// `selectedLabelStyle` lays its typography over a chosen row's label in the
// selected foreground. A menu whose marks sit at the end keeps no leading
// column on its headings for the toggle rows. The Web twin asserts the same
// (`coui_web/test/components/menu/menu_item_mark_placement_test.dart`).
import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

const CoreMenuItemStyle _kEnd = CoreMenuItemStyle(markPlacement: .end);
const CoreMenuItemStyle _kBold = CoreMenuItemStyle(
  selectedLabelStyle: CoreTextStyle(fontWeight: CoreFontWeight.bold),
);
const CoreComponentTheme _kEndTheme = CoreComponentTheme(
  menuItem: CoreMenuItemTheme(style: _kEnd),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  CoreComponentTheme? componentTheme,
  TextDirection textDirection = .ltr,
}) => pumpTestApp(
  tester,
  SizedBox(width: 240, child: child),
  theme: ThemeData.fromCore(CoreThemePresets.light),
  componentTheme: componentTheme,
  textDirection: textDirection,
);

/// The row resolved once per style in [styles], in one pump: a second pump
/// of the test app does not rebuild what the first one built.
Future<List<ResolvedMenuItem>> _resolveRows(
  WidgetTester tester,
  List<CoreMenuItemStyle?> styles, {
  CoreComponentTheme? componentTheme,
}) async {
  final resolved = <ResolvedMenuItem>[];
  await _pump(
    tester,
    Builder(
      builder: (context) {
        resolved
          ..clear()
          ..addAll([
            for (final style in styles)
              resolveMenuItem(
                context,
                size: CoreMenuItemSize.sm,
                tone: CoreMenuItemTone.neutral,
                menuItemStyle: style,
              ),
          ]);
        return const SizedBox();
      },
    ),
    componentTheme: componentTheme,
  );
  return resolved;
}

double _start(WidgetTester tester, Finder finder) =>
    tester.getTopLeft(finder).dx;

double _end(WidgetTester tester, Finder finder) =>
    tester.getTopRight(finder).dx;

FontWeight? _weight(WidgetTester tester, String label) =>
    DefaultTextStyle.of(tester.element(find.text(label))).style.fontWeight;

/// The glyph a row draws in its mark seat — the only icon these rows hold.
Finder _markOf(String label) => find.descendant(
  of: find.widgetWithText(MenuItem, label),
  matching: find.byType(Icon),
);

void main() {
  group('resolveMenuItem (#281)', () {
    testWidgets('places the mark at the start unless the style says end', (
      tester,
    ) async {
      final [plain, end] = await _resolveRows(tester, [null, _kEnd]);

      expect(plain.markPlacement, CoreMenuItemMarkPlacement.start);
      expect(end.markPlacement, CoreMenuItemMarkPlacement.end);
    });

    testWidgets('reads the app theme under the instance', (tester) async {
      final [themed, overridden] = await _resolveRows(tester, [
        null,
        const CoreMenuItemStyle(markPlacement: .start),
      ], componentTheme: _kEndTheme);

      expect(themed.markPlacement, CoreMenuItemMarkPlacement.end);
      expect(overridden.markPlacement, CoreMenuItemMarkPlacement.start);
    });

    testWidgets('a selected label takes the stated typography in the '
        'selected foreground', (tester) async {
      final [plain, styled] = await _resolveRows(tester, [
        null,
        const CoreMenuItemStyle(
          selectedLabelStyle: CoreTextStyle(
            fontWeight: CoreFontWeight.bold,
            // Colour stays with `selectedForegroundColor`.
            color: CoreColor.primary,
          ),
        ),
      ]);

      expect(styled.selectedLabelTextStyle.fontWeight, FontWeight.w700);
      expect(
        styled.selectedLabelTextStyle.color,
        plain.selectedLabelTextStyle.color,
      );
      // The role is kept: only the stated weight moved.
      expect(
        styled.selectedLabelTextStyle.fontSize,
        plain.selectedLabelTextStyle.fontSize,
      );
      // The other states read the resting label.
      expect(styled.labelTextStyle, plain.labelTextStyle);
      expect(styled.activeLabelTextStyle, plain.activeLabelTextStyle);
      expect(styled.disabledLabelTextStyle, plain.disabledLabelTextStyle);
      expect(plain.selectedLabelTextStyle.fontWeight, isNot(FontWeight.w700));
    });
  });

  group('MenuItem mark at the end (#281)', () {
    testWidgets('the mark closes the row and the label starts where a plain '
        'row starts', (tester) async {
      await _pump(
        tester,
        Column(
          mainAxisSize: .min,
          children: [
            MenuItem(label: const Text('Plain'), onPressed: () {}),
            MenuItem(
              label: const Text('Start'),
              mark: const Icon(LucideIcons.check),
              trailing: const Text('S-trail'),
              onPressed: () {},
            ),
            MenuItem(
              label: const Text('End'),
              mark: const Icon(LucideIcons.check),
              trailing: const Text('E-trail'),
              menuItemStyle: _kEnd,
              onPressed: () {},
            ),
          ],
        ),
      );

      final plain = _start(tester, find.text('Plain'));
      expect(_start(tester, find.text('Start')), greaterThan(plain));
      expect(_start(tester, find.text('End')), plain);

      expect(
        _start(tester, _markOf('End')),
        greaterThan(_end(tester, find.text('E-trail'))),
      );
      // The last seat ends on the row's end inset, as the trailing slot of a
      // row with its mark at the start does.
      expect(
        _end(tester, _markOf('End')),
        moreOrLessEquals(_end(tester, find.text('S-trail'))),
      );
    });

    testWidgets('a reserved column sits after the trailing slot', (
      tester,
    ) async {
      await _pump(
        tester,
        Column(
          mainAxisSize: .min,
          children: [
            MenuItem(
              label: const Text('On'),
              mark: const Icon(LucideIcons.check),
              trailing: const Text('T-on'),
              reserveMark: true,
              menuItemStyle: _kEnd,
              onPressed: () {},
            ),
            MenuItem(
              label: const Text('Off'),
              trailing: const Text('T-off'),
              reserveMark: true,
              menuItemStyle: _kEnd,
              onPressed: () {},
            ),
            MenuItem(
              label: const Text('Bare'),
              trailing: const Text('T-bare'),
              onPressed: () {},
            ),
          ],
        ),
      );

      final bare = _start(tester, find.text('Bare'));
      expect(_start(tester, find.text('On')), bare);
      expect(_start(tester, find.text('Off')), bare);

      final off = _end(tester, find.text('T-off'));
      expect(_end(tester, find.text('T-on')), moreOrLessEquals(off));
      expect(_end(tester, find.text('T-bare')), greaterThan(off));
    });

    testWidgets('right to left, the mark closes the row on the left', (
      tester,
    ) async {
      await _pump(
        tester,
        MenuItem(
          label: const Text('End'),
          mark: const Icon(LucideIcons.check),
          trailing: const Text('E-trail'),
          menuItemStyle: _kEnd,
          onPressed: () {},
        ),
        textDirection: .rtl,
      );

      expect(
        _end(tester, _markOf('End')),
        lessThan(_start(tester, find.text('E-trail'))),
      );
    });
  });

  group('MenuItem selected label (#281)', () {
    testWidgets('only an enabled selected row draws the stated typography', (
      tester,
    ) async {
      await _pump(
        tester,
        Column(
          mainAxisSize: .min,
          children: [
            MenuItem(
              label: const Text('Chosen'),
              selected: true,
              menuItemStyle: _kBold,
              onPressed: () {},
            ),
            MenuItem(
              label: const Text('Other'),
              menuItemStyle: _kBold,
              onPressed: () {},
            ),
            const MenuItem(
              label: Text('Inert'),
              selected: true,
              enabled: false,
              menuItemStyle: _kBold,
            ),
          ],
        ),
      );

      expect(_weight(tester, 'Chosen'), FontWeight.w700);
      expect(_weight(tester, 'Other'), isNot(FontWeight.w700));
      expect(_weight(tester, 'Inert'), isNot(FontWeight.w700));
    });
  });

  group('Menu with its marks at the end (#281)', () {
    List<CoreMenuItem<Widget>> sortItems(String suffix) => [
      CoreMenuItem.label('Sort$suffix'),
      CoreMenuItem.radio('Name$suffix', selected: true, onChanged: (_) {}),
      CoreMenuItem.radio('Date$suffix', onChanged: (_) {}),
    ];

    testWidgets('the check closes the row and the heading keeps no leading '
        'column', (tester) async {
      await _pump(
        tester,
        Column(
          mainAxisSize: .min,
          children: [
            Menu(
              menuStyle: const CoreMenuStyle(itemStyle: _kEnd),
              items: sortItems(''),
            ),
            Menu(items: sortItems(' (start)')),
          ],
        ),
      );

      final label = _start(tester, find.text('Name'));
      expect(_start(tester, find.text('Sort')), label);
      expect(_start(tester, find.text('Date')), label);
      expect(
        _start(tester, _markOf('Name')),
        greaterThan(_end(tester, find.text('Name'))),
      );
      // The default menu still opens its rows with the mark column.
      expect(_start(tester, find.text('Name (start)')), greaterThan(label));
      expect(
        _end(tester, _markOf('Name (start)')),
        lessThan(_start(tester, find.text('Name (start)'))),
      );
    });

    testWidgets('the app row theme moves them as the row slot does', (
      tester,
    ) async {
      late ResolvedMenu themed;
      late ResolvedMenu slotted;
      await _pump(
        tester,
        Builder(
          builder: (context) {
            themed = resolveMenu(context);
            slotted = resolveMenu(
              context,
              menuStyle: const CoreMenuStyle(
                itemStyle: CoreMenuItemStyle(markPlacement: .start),
              ),
            );
            return Menu(items: sortItems(''));
          },
        ),
        componentTheme: _kEndTheme,
      );

      expect(themed.markPlacement, CoreMenuItemMarkPlacement.end);
      expect(slotted.markPlacement, CoreMenuItemMarkPlacement.start);
      expect(
        _start(tester, find.text('Sort')),
        _start(tester, find.text('Name')),
      );
    });

    testWidgets('the chosen row draws its label in the selected typography', (
      tester,
    ) async {
      await _pump(
        tester,
        Menu(
          menuStyle: CoreMenuStyle(itemStyle: _kEnd.merge(_kBold)),
          items: sortItems(''),
        ),
      );

      expect(_weight(tester, 'Name'), FontWeight.w700);
      expect(_weight(tester, 'Date'), isNot(FontWeight.w700));
    });
  });
}

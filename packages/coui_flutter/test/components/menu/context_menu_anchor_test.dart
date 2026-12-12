// A ContextMenu with `anchor: CoreContextMenuAnchor.child` docks its panel
// beside its child instead of opening it at the pointer: the panel's start
// edge `menuOffset` (12) after the child's end edge, its top level with the
// child's top, on the start side when the end side has no room, and at the
// pointer when neither side has it. Where exactly is one rule in Core
// (`CoreContextMenuDock`), pinned there by the shared table; this file opens
// real menus every way a menu opens — a long press anywhere on the child, a
// right click, the keyboard, the controller — and reads where the panel was
// painted, through the edges of the screen, right-to-left text, a scroll, a
// lift and a menu taller than the screen. The default stays the pointer.
import 'package:coui_flutter/coui_flutter.dart';
import 'package:coui_flutter/src/components/menu/context_menu/context_menu_lift.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kSecondaryButton;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;

void main() {
  const cardKey = ValueKey('card');
  const viewSize = Size(1024, 768);

  // The engine keeps panels this far from the window's edges.
  const margin = 8.0;
  const gap = CoreContextMenuStyle.defaultMenuOffset;

  /// The card a test docks to: x 300, 168 wide, at the top it is given.
  const cardLeft = 300.0;
  const cardTop = 152.0;
  const cardWidth = 168.0;
  const cardHeight = 200.0;

  void sizeView(WidgetTester tester, [Size size = viewSize]) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  material.Widget buildApp(
    material.Widget child, {
    bool rtl = false,
    ThemeData theme = const ThemeData(),
  }) => material.MaterialApp(
    builder: (context, app) => rtl
        ? Directionality(textDirection: TextDirection.rtl, child: app!)
        : app!,
    home: Theme(
      data: theme,
      child: material.Scaffold(body: child),
    ),
  );

  /// [menu] with its child at ([left], [top]) of the window.
  material.Widget placed(
    Widget menu, {
    double left = cardLeft,
    double top = cardTop,
  }) => Stacks(
    children: [Position(left: left, top: top, child: menu)],
  );

  List<CoreMenuItem<Widget>> itemsOf({int rows = 3}) => [
    for (var i = 0; i < rows; i++)
      CoreMenuItem.action('Row $i', onPressed: () {}),
  ];

  ContextMenu menuOf({
    CoreContextMenuAnchor anchor = CoreContextMenuAnchor.child,
    bool lift = false,
    int rows = 3,
    double width = cardWidth,
    PopoverController? controller,
    FocusNode? focus,
    CoreContextMenuStyle? style,
  }) => ContextMenu(
    items: itemsOf(rows: rows),
    anchor: anchor,
    liftChild: lift,
    controller: controller,
    contextMenuStyle: style,
    child: Focus(
      focusNode: focus,
      child: SizedBox(key: cardKey, width: width, height: cardHeight),
    ),
  );

  // The open panel follows the child with a ticker that never stops, so
  // `pumpAndSettle` would never return: a frame, then the entrance.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Rect card(WidgetTester tester) => tester.getRect(find.byKey(cardKey));
  Rect panel(WidgetTester tester) => tester.getRect(find.byType(Menu));

  Future<void> rightClick(WidgetTester tester, Offset at) async {
    final click = await tester.startGesture(
      at,
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await click.up();
    await settle(tester);
  }

  Future<void> longPress(WidgetTester tester, Offset at) async {
    final touch = await tester.startGesture(at);
    await tester.pump();
    await tester.pump(CoreContextMenuContract.defaultLongPressDuration);
    await tester.pump(const Duration(milliseconds: 300));
    await touch.up();
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(find.byType(Menu), findsNothing);
  }

  /// The panel sits the gap after the child's right edge, tops level.
  void expectAtEnd(WidgetTester tester, {Rect? beside}) {
    final child = beside ?? card(tester);
    final box = panel(tester);
    expect(box.left, moreOrLessEquals(child.right + gap), reason: '$box');
    expect(box.top, moreOrLessEquals(child.top), reason: '$box');
  }

  /// The panel sits the gap before the child's left edge, tops level.
  void expectOnLeft(WidgetTester tester) {
    final child = card(tester);
    final box = panel(tester);
    expect(box.right, moreOrLessEquals(child.left - gap), reason: '$box');
    expect(box.top, moreOrLessEquals(child.top), reason: '$box');
  }

  group('a menu docked beside its child', () {
    testWidgets(
      'a long press anywhere on the child docks it beside the child',
      (
        tester,
      ) async {
        sizeView(tester);
        await tester.pumpWidget(
          buildApp(
            placed(menuOf()),
            theme: const ThemeData(platform: .android),
          ),
        );
        await settle(tester);
        final child = card(tester);
        expect(
          child,
          const Rect.fromLTWH(cardLeft, cardTop, cardWidth, cardHeight),
        );

        for (final at in [
          child.topLeft + const Offset(10, 10),
          child.center,
          child.bottomRight - const Offset(10, 10),
        ]) {
          await longPress(tester, at);
          expect(find.byType(Menu), findsOneWidget, reason: 'held at $at');
          expectAtEnd(tester);
          // The numbers the design measured: a card at x 300, 168 wide, has
          // its panel at x 480, level with its top.
          expect(panel(tester).left, moreOrLessEquals(480));
          expect(panel(tester).top, moreOrLessEquals(cardTop));
          await close(tester);
        }
      },
    );

    testWidgets('a right click anywhere on the child docks it the same way', (
      tester,
    ) async {
      sizeView(tester);
      await tester.pumpWidget(buildApp(placed(menuOf())));
      await settle(tester);
      final child = card(tester);

      for (final at in [
        child.topLeft + const Offset(4, 4),
        child.bottomRight - const Offset(4, 4),
      ]) {
        await rightClick(tester, at);
        expect(find.byType(Menu), findsOneWidget, reason: 'clicked at $at');
        expectAtEnd(tester);
        await close(tester);
      }
    });

    testWidgets('the keyboard docks it the same way', (tester) async {
      sizeView(tester);
      final focus = FocusNode(debugLabel: 'card');
      addTearDown(focus.dispose);
      await tester.pumpWidget(buildApp(placed(menuOf(focus: focus))));
      focus.requestFocus();
      await settle(tester);
      expect(focus.hasPrimaryFocus, isTrue, reason: 'the test needs focus');

      await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
      await settle(tester);
      expect(find.byType(Menu), findsOneWidget);
      expectAtEnd(tester);
      await close(tester);
    });

    testWidgets('the controller docks it the same way', (tester) async {
      sizeView(tester);
      final controller = PopoverController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        buildApp(placed(menuOf(controller: controller))),
      );
      await settle(tester);

      controller.show();
      await settle(tester);
      expect(find.byType(Menu), findsOneWidget);
      expectAtEnd(tester);
      await close(tester);
    });

    testWidgets('a child against the end edge of the window gets it on the '
        'start side', (tester) async {
      sizeView(tester);
      // 20 from the right edge: the end side has 8 px of room, not a panel.
      const left = 1024 - cardWidth - 20;
      await tester.pumpWidget(buildApp(placed(menuOf(), left: left)));
      await settle(tester);

      await rightClick(tester, card(tester).center);
      expectOnLeft(tester);
      await close(tester);
    });

    testWidgets('a panel on the start side grows out of the side nearest the '
        'child', (tester) async {
      sizeView(tester);
      const left = 1024 - cardWidth - 20;
      final controller = PopoverController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        buildApp(placed(menuOf(controller: controller), left: left)),
      );
      await settle(tester);

      controller.show();
      // The first frame and one partway through the entrance: the panel is
      // still growing, and the edge it grows from stays where it ends up.
      await tester.pump();
      expect(panel(tester).right, moreOrLessEquals(card(tester).left - gap));
      await tester.pump(const Duration(milliseconds: 40));
      expect(panel(tester).right, moreOrLessEquals(card(tester).left - gap));
      await settle(tester);
      expectOnLeft(tester);
      await close(tester);
    });

    testWidgets('in right-to-left text the end is the left', (tester) async {
      sizeView(tester);
      await tester.pumpWidget(buildApp(placed(menuOf()), rtl: true));
      await settle(tester);

      await rightClick(tester, card(tester).center);
      expectOnLeft(tester);
      await close(tester);
    });

    testWidgets('in right-to-left text with no room on the left it goes '
        'right', (tester) async {
      sizeView(tester);
      await tester.pumpWidget(
        buildApp(placed(menuOf(), left: 40), rtl: true),
      );
      await settle(tester);

      await rightClick(tester, card(tester).center);
      expectAtEnd(tester);
      await close(tester);
    });

    testWidgets('a child too wide for either side opens it at the pointer', (
      tester,
    ) async {
      sizeView(tester);
      await tester.pumpWidget(
        buildApp(placed(menuOf(width: 1000), left: 12)),
      );
      await settle(tester);

      const at = Offset(500, 200);
      await rightClick(tester, at);
      expect(panel(tester).topLeft, at);
      await close(tester);
    });

    testWidgets('the gap is the style one, per instance or from the theme', (
      tester,
    ) async {
      sizeView(tester);
      await tester.pumpWidget(
        buildApp(
          placed(menuOf(style: const CoreContextMenuStyle(menuOffset: 20))),
        ),
      );
      await settle(tester);
      await rightClick(tester, card(tester).center);
      expect(panel(tester).left, moreOrLessEquals(card(tester).right + 20));
      await close(tester);

      await tester.pumpWidget(
        buildApp(
          placed(menuOf()),
          theme: const ThemeData(
            coreComponentTheme: CoreComponentTheme(
              contextMenu: CoreContextMenuTheme(
                style: CoreContextMenuStyle(menuOffset: 4),
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      await rightClick(tester, card(tester).center);
      expect(panel(tester).left, moreOrLessEquals(card(tester).right + 4));
      await close(tester);
    });

    testWidgets('the panel follows the child through a scroll', (
      tester,
    ) async {
      sizeView(tester);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        buildApp(
          material.ListView(
            controller: scroll,
            children: [
              const SizedBox(height: cardTop),
              Align(
                alignment: .topLeft,
                child: Padding(
                  padding: const .only(left: cardLeft),
                  child: menuOf(),
                ),
              ),
              const SizedBox(height: 1200),
            ],
          ),
        ),
      );
      await settle(tester);
      await rightClick(tester, card(tester).center);
      expectAtEnd(tester);

      scroll.jumpTo(60);
      await tester.pump();
      await tester.pump();
      expect(card(tester).top, moreOrLessEquals(cardTop - 60));
      expectAtEnd(tester);
      await close(tester);
    });

    testWidgets('a menu taller than the window is held to it and still docks', (
      tester,
    ) async {
      sizeView(tester, const Size(1024, 400));
      await tester.pumpWidget(buildApp(placed(menuOf(rows: 40))));
      await settle(tester);

      await rightClick(tester, card(tester).center);
      final box = panel(tester);
      expect(box.left, moreOrLessEquals(card(tester).right + gap));
      expect(box.top, moreOrLessEquals(margin));
      expect(box.bottom, lessThanOrEqualTo(400 - margin + 0.01));
      await close(tester);
    });
  });

  group('a menu that lifts its child', () {
    final copy = find.descendant(
      of: find.byType(CompositedTransformFollower),
      matching: find.byKey(cardKey),
    );

    testWidgets('docks beside the lifted copy at its full size', (
      tester,
    ) async {
      sizeView(tester);
      await tester.pumpWidget(buildApp(placed(menuOf(lift: true))));
      await settle(tester);

      await rightClick(tester, card(tester).center);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ContextMenuLiftLayer), findsOneWidget);
      final lifted = tester.getRect(copy);
      // The default lift makes the copy 1.04 times the card, about its
      // centre; the panel is the gap from the copy, not from the card.
      expect(lifted.width, moreOrLessEquals(cardWidth * 1.04));
      expectAtEnd(tester, beside: lifted);
      await close(tester);
    });

    testWidgets('a long press docks beside the copy too', (tester) async {
      sizeView(tester);
      await tester.pumpWidget(
        buildApp(
          placed(menuOf(lift: true)),
          theme: const ThemeData(platform: .android),
        ),
      );
      await settle(tester);

      final touch = await tester.startGesture(card(tester).center);
      await tester.pump();
      await tester.pump(CoreContextMenuContract.defaultLongPressDuration);
      await tester.pump(const Duration(milliseconds: 500));
      expectAtEnd(tester, beside: tester.getRect(copy));
      await touch.up();
      await close(tester);
    });

    testWidgets('folds back into the child as it closes, and leaves nothing', (
      tester,
    ) async {
      sizeView(tester);
      await tester.pumpWidget(buildApp(placed(menuOf(lift: true))));
      await settle(tester);
      // Measured before the copy joins it under the same key.
      final source = card(tester);
      await rightClick(tester, source.center);
      await tester.pump(const Duration(milliseconds: 500));
      final open = panel(tester);
      expectAtEnd(tester, beside: tester.getRect(copy));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final folding = panel(tester);
      expect(folding.width, lessThan(open.width));
      expect(
        (folding.center - source.center).distance,
        lessThan((open.center - source.center).distance),
        reason: 'the panel folds toward the child',
      );

      await settle(tester);
      expect(find.byType(Menu), findsNothing);
      expect(find.byType(ContextMenuLiftLayer), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('the default', () {
    testWidgets('is the pointer', (tester) async {
      final menu = ContextMenu(items: itemsOf(), child: const SizedBox());
      expect(menu.anchor, CoreContextMenuAnchor.pointer);
      expect(menu.anchor, CoreContextMenuContract.defaultAnchor);
    });

    testWidgets('opens at the pointer, as before the choice existed', (
      tester,
    ) async {
      sizeView(tester);
      for (final menu in [
        ContextMenu(
          items: itemsOf(),
          child: const SizedBox(
            key: cardKey,
            width: cardWidth,
            height: cardHeight,
          ),
        ),
        menuOf(anchor: CoreContextMenuAnchor.pointer),
      ]) {
        await tester.pumpWidget(buildApp(placed(menu)));
        await settle(tester);

        final at = card(tester).topLeft + const Offset(60, 50);
        await rightClick(tester, at);
        expect(panel(tester).topLeft, at);
        await close(tester);
      }
    });

    testWidgets('a controller still opens it at the centre of the child', (
      tester,
    ) async {
      sizeView(tester);
      final controller = PopoverController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        buildApp(
          placed(
            menuOf(
              anchor: CoreContextMenuAnchor.pointer,
              controller: controller,
            ),
          ),
        ),
      );
      await settle(tester);

      controller.show();
      await settle(tester);
      expect(panel(tester).topLeft, card(tester).center);
      await close(tester);
    });
  });

  group('copyWith', () {
    test('carries the anchor, and keeps it when not given', () {
      final menu = ContextMenu(items: itemsOf(), child: const SizedBox());
      final docked = menu.copyWith(anchor: CoreContextMenuAnchor.child);
      expect(docked.anchor, CoreContextMenuAnchor.child);
      expect(
        docked.copyWith(enabled: false).anchor,
        CoreContextMenuAnchor.child,
      );
      expect(menu.copyWith().anchor, CoreContextMenuAnchor.pointer);
    });
  });
}

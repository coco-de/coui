import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// #381 · #390 · #420: the bottom bar's `sm` step — 10 above, a 24px glyph, 2 to an
/// 12px caption (a 17px line box), 4 below: 57. `md` stays the
/// 80-tall Material bar. Read off the rendered boxes, not the resolver.
void main() {
  const items = [
    CoreNavigationBarItem.destination(
      icon: Icon(LucideIcons.house),
      label: 'Home',
    ),
    CoreNavigationBarItem.destination(
      icon: Icon(LucideIcons.search),
      label: 'Search',
    ),
  ];

  Future<void> pumpBar(
    WidgetTester tester, {
    CoreNavigationBarSize size = CoreNavigationBarSize.defaultSize,
    CoreNavigationBarMode mode = CoreNavigationBarMode.bar,
    EdgeInsets devicePadding = EdgeInsets.zero,
  }) async {
    await pumpTestApp(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(padding: devicePadding),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: NavigationBar(
                mode: mode,
                size: size,
                selectedIndex: 0,
                onSelected: (_) {},
                items: items,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  double barHeight(WidgetTester tester) =>
      tester.getSize(find.byType(NavigationBar)).height;

  testWidgets('md is the 80-tall bar', (tester) async {
    await pumpBar(tester);
    expect(barHeight(tester), 80);
  });

  testWidgets('sm is the 57-tall bar', (tester) async {
    await pumpBar(tester, size: CoreNavigationBarSize.sm);
    expect(barHeight(tester), 57);
  });

  testWidgets('sm lays out 10 · glyph 24 · 2 · caption · 4', (tester) async {
    await pumpBar(tester, size: CoreNavigationBarSize.sm);
    final bar = tester.getRect(find.byType(NavigationBar));
    final glyph = tester.getRect(find.byType(Icon).first);
    final caption = tester.getRect(find.text('Home'));
    expect(glyph.height, 24);
    expect(glyph.top - bar.top, 10);
    expect(caption.top - glyph.bottom, 2);
    expect(caption.height, 17);
    expect(bar.bottom - caption.bottom, 4);
    expect(tester.widget<Text>(find.text('Home')).style?.fontSize, 12);
  });

  testWidgets('the device safe area is added below the sm tab area', (
    tester,
  ) async {
    await pumpBar(
      tester,
      size: CoreNavigationBarSize.sm,
      devicePadding: const EdgeInsets.only(bottom: 34),
    );
    expect(barHeight(tester), 57 + 34);
  });

  testWidgets('the rail ignores the size', (tester) async {
    await pumpBar(tester, mode: CoreNavigationBarMode.rail);
    final md = tester.getSize(find.byType(NavigationBar));
    await pumpBar(
      tester,
      mode: CoreNavigationBarMode.rail,
      size: CoreNavigationBarSize.sm,
    );
    expect(tester.getSize(find.byType(NavigationBar)), md);
  });
}

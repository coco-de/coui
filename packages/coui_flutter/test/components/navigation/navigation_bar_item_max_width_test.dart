import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// A bar's destination stops growing at 128 (#417) and the destinations
/// gather in the middle, so a bar as wide as a tablet does not spread them
/// about 200 apart. Three destinations still span a phone.
/// Read off the rendered boxes, not the resolver.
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
    CoreNavigationBarItem.destination(
      icon: Icon(LucideIcons.bell),
      label: 'Alerts',
    ),
    CoreNavigationBarItem.destination(
      icon: Icon(LucideIcons.user),
      label: 'Me',
    ),
  ];

  Future<List<Rect>> destinations(
    WidgetTester tester, {
    required double width,
    CoreNavigationBarMode mode = CoreNavigationBarMode.bar,
    CoreNavigationBarStyle? style,
    CoreNavigationBarSize size = CoreNavigationBarSize.defaultSize,
    int count = 4,
  }) async {
    await pumpTestApp(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          height: mode == CoreNavigationBarMode.bar ? null : 600,
          child: NavigationBar(
            mode: mode,
            size: size,
            selectedIndex: 0,
            onSelected: (_) {},
            navigationBarStyle: style,
            items: items.sublist(0, count),
          ),
        ),
      ),
    );
    await tester.pump();
    return [
      for (final element in find.byType(NavigationBarItem).evaluate())
        tester.getRect(find.byWidget(element.widget)),
    ];
  }

  testWidgets('a wide bar caps each destination at 128 and centres them', (
    tester,
  ) async {
    final rects = await destinations(tester, width: 834);
    expect(rects, hasLength(4));
    for (final rect in rects) {
      expect(rect.width, 128);
    }
    // Flush with each other — the bar's spacing is 0.
    for (var i = 1; i < rects.length; i++) {
      expect(rects[i].left, closeTo(rects[i - 1].right, 0.01));
    }
    final bar = tester.getRect(find.byType(NavigationBar));
    final leftGap = rects.first.left - bar.left;
    final rightGap = bar.right - rects.last.right;
    expect(leftGap, closeTo(rightGap, 0.01));
    expect(leftGap, greaterThan(0));
  });

  testWidgets('a phone-wide bar keeps its equal shares under the cap', (
    tester,
  ) async {
    final rects = await destinations(tester, width: 360);
    final bar = tester.getRect(find.byType(NavigationBar));
    // 360 less the bar's 12 at each side, in four equal shares.
    const share = (360 - 24) / 4;
    for (final rect in rects) {
      expect(rect.width, closeTo(share, 0.01));
      expect(rect.width, lessThan(128));
    }
    expect(rects.first.left, closeTo(bar.left + 12, 0.01));
    expect(rects.last.right, closeTo(bar.right - 12, 0.01));
  });

  for (final size in CoreNavigationBarSize.values) {
    testWidgets('three destinations span a phone-wide $size bar', (
      tester,
    ) async {
      final rects = await destinations(
        tester,
        width: 393,
        size: size,
        count: 3,
      );
      expect(rects, hasLength(3));
      final bar = tester.getRect(find.byType(NavigationBar));
      for (final rect in rects) {
        expect(rect.width, closeTo((393 - 24) / 3, 0.01));
      }
      expect(rects.first.left, closeTo(bar.left + 12, 0.01));
      expect(rects.last.right, closeTo(bar.right - 12, 0.01));
    });
  }

  testWidgets('three destinations stop at the cap on a wider phone', (
    tester,
  ) async {
    final rects = await destinations(tester, width: 430, count: 3);
    final bar = tester.getRect(find.byType(NavigationBar));
    for (final rect in rects) {
      expect(rect.width, 128);
    }
    // The bar's 12 plus half of what the three caps leave of its 406.
    expect(rects.first.left - bar.left, closeTo(12 + 11, 0.01));
    expect(bar.right - rects.last.right, closeTo(12 + 11, 0.01));
  });

  testWidgets('a caller can lift the cap', (tester) async {
    final rects = await destinations(
      tester,
      width: 834,
      style: const CoreNavigationBarStyle(itemMaxWidth: double.infinity),
    );
    // Back to equal shares spanning the row, flush with each other.
    expect(rects.map((rect) => rect.width).toSet(), hasLength(1));
    expect(rects.first.width, greaterThan(128));
    for (var i = 1; i < rects.length; i++) {
      expect(rects[i].left, closeTo(rects[i - 1].right, 0.01));
    }
  });

  testWidgets('the rail keeps its own column width', (tester) async {
    final rects = await destinations(
      tester,
      width: 400,
      mode: CoreNavigationBarMode.rail,
    );
    final widths = rects.map((rect) => rect.width).toSet();
    expect(widths, hasLength(1), reason: 'every rail destination is as wide');
    final capped = await destinations(
      tester,
      width: 400,
      mode: CoreNavigationBarMode.rail,
      style: const CoreNavigationBarStyle(itemMaxWidth: double.infinity),
    );
    expect(
      capped.map((rect) => rect.width).toList(),
      rects.map((rect) => rect.width).toList(),
    );
  });

  testWidgets('the floating glass bar is not capped', (tester) async {
    const glass = CoreNavigationBarStyle(surfaceStyle: .liquidGlass);
    final rects = await destinations(tester, width: 834, style: glass);
    for (final rect in rects) {
      expect(rect.width, greaterThan(128));
    }
    final widths = rects.map((rect) => rect.width).toSet();
    expect(widths, hasLength(1));
  });
}

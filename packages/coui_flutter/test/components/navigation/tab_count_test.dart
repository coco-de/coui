// `CoreTabItem.count` — a plain number after the label, for information
// rather than a notice. Read from the laid-out paragraphs and boxes: its
// size per rung, that a selection leaves it alone, where it sits beside the
// label, a badge and the close ×, and what a narrow share does to it.

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _count = '191';

Widget _app(Widget child) => CoUIApp(
  theme: const ThemeData(),
  home: Align(alignment: Alignment.topLeft, child: child),
);

TextStyle _styleOf(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!;

Color _token(WidgetTester tester, CoreColorToken token) => Theme.of(
  tester.element(find.text(_count)),
).colorScheme.resolve(CoreColor.token(token)).toValue();

Widget _tabs({
  CoreTabItem<Widget> item = const CoreTabItem(label: '목차', count: _count),
  CoreTabsSize size = CoreTabsSize.md,
  CoreTabVariant variant = CoreTabVariant.pill,
  int selectedIndex = 0,
  bool expand = false,
  CoreTabsStyle? style,
}) => Tabs(
  tabs: [
    item,
    const CoreTabItem(label: '전체'),
  ],
  selectedIndex: selectedIndex,
  onChanged: (_) {},
  size: size,
  variant: variant,
  expand: expand,
  tabsStyle: style,
);

void main() {
  group('Tabs count', () {
    for (final (size, expected) in const [
      (CoreTabsSize.sm, 12.0),
      (CoreTabsSize.md, 13.0),
      (CoreTabsSize.lg, 14.0),
    ]) {
      for (final variant in CoreTabVariant.values) {
        testWidgets('$variant ${size.name}: $expected, 6 after the label', (
          tester,
        ) async {
          await tester.pumpWidget(_app(_tabs(size: size, variant: variant)));

          final style = _styleOf(tester, _count);
          expect(style.fontSize, expected);
          expect(style.fontWeight, FontWeight.w500);
          expect(style.color, _token(tester, CoreColors.onSurfaceSubtle));

          final label = tester.getRect(find.text('목차'));
          final count = tester.getRect(find.text(_count));
          expect(count.left - label.right, closeTo(6, 0.01));
          expect(count.center.dy, closeTo(label.center.dy, 0.51));
        });
      }
    }

    testWidgets('a selection leaves the count alone', (tester) async {
      await tester.pumpWidget(_app(_tabs()));
      final selected = _styleOf(tester, _count);
      await tester.pumpWidget(_app(_tabs(selectedIndex: 1)));
      await tester.pumpAndSettle();
      final idle = _styleOf(tester, _count);

      expect(idle.color, selected.color);
      expect(idle.fontWeight, selected.fontWeight);
      expect(idle.fontSize, selected.fontSize);
    });

    testWidgets("a disabled tab's count takes its label's colour", (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _tabs(
            item: const CoreTabItem(
              label: '목차',
              count: _count,
              enabled: false,
            ),
            selectedIndex: 1,
          ),
        ),
      );

      expect(
        _styleOf(tester, _count).color,
        _token(tester, CoreColors.disabledContent),
      );
      expect(_styleOf(tester, _count).color, _styleOf(tester, '목차').color);
    });

    testWidgets('label, count, badge, close ×', (tester) async {
      await tester.pumpWidget(
        _app(
          _tabs(
            item: CoreTabItem(
              label: '목차',
              count: _count,
              badge: const Badge(child: Text('N')),
              onClose: () {},
            ),
          ),
        ),
      );

      final count = tester.getRect(find.text(_count));
      final badge = tester.getRect(find.byType(Badge));
      final close = tester.getRect(find.byType(Button));
      expect(tester.getRect(find.text('목차')).right, lessThan(count.left));
      expect(badge.left - count.right, closeTo(6, 0.01));
      expect(close.left - badge.right, closeTo(6, 0.01));
    });

    testWidgets('a narrow share cuts the label, never the count', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 220,
            child: _tabs(
              item: const CoreTabItem(label: '아주 긴 목차 라벨', count: _count),
              expand: true,
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final label = tester.renderObject<RenderParagraph>(
        find.text('아주 긴 목차 라벨'),
      );
      final count = tester.renderObject<RenderParagraph>(find.text(_count));
      expect(label.didExceedMaxLines, isTrue);
      expect(count.didExceedMaxLines, isFalse);
      expect(
        count.size.width,
        closeTo(count.getMaxIntrinsicWidth(double.infinity), 0.01),
      );
    });

    testWidgets('the tab keeps its height', (tester) async {
      for (final size in CoreTabsSize.values) {
        await tester.pumpWidget(_app(_tabs(size: size)));
        final counted = tester.getSize(find.byType(Tabs)).height;
        await tester.pumpWidget(
          _app(
            _tabs(
              size: size,
              item: const CoreTabItem(label: '목차'),
            ),
          ),
        );
        expect(counted, tester.getSize(find.byType(Tabs)).height);
      }
    });

    testWidgets('is read with the label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_tabs()));

      expect(
        find.semantics.byPredicate(
          (node) => node.label.contains('목차') && node.label.contains(_count),
        ),
        findsOne,
      );
      handle.dispose();
    });

    testWidgets('countTextStyle overrides a part and keeps the rest', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _tabs(
            style: const CoreTabsStyle(
              countTextStyle: CoreTextStyle(
                color: CoreColor.token(CoreColors.error),
              ),
            ),
          ),
        ),
      );

      expect(_styleOf(tester, _count).fontSize, 13);
      expect(_styleOf(tester, _count).color, _token(tester, CoreColors.error));
    });
  });

  group('TabPane count', () {
    for (final (variant, expected) in const [
      (CoreTabPaneVariant.boxed, 13.0),
      (CoreTabPaneVariant.editorStrip, 11.0),
    ]) {
      testWidgets('${variant.name}: $expected after the label', (tester) async {
        for (final selected in const [0, 1]) {
          await tester.pumpWidget(
            _app(
              TabPane(
                tabs: const [
                  CoreTabItem(label: '목차', count: _count),
                  CoreTabItem(label: '전체'),
                ],
                selectedIndex: selected,
                onChanged: (_) {},
                variant: variant,
              ),
            ),
          );

          final style = _styleOf(tester, _count);
          expect(style.fontSize, expected);
          expect(style.fontWeight, FontWeight.w500);
          expect(style.color, _token(tester, CoreColors.onSurfaceSubtle));
          expect(
            tester.getRect(find.text(_count)).left -
                tester.getRect(find.text('목차')).right,
            closeTo(6, 0.01),
          );
        }
      });
    }
  });
}

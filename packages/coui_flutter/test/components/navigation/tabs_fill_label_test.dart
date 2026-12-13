// `expand: true` without `scrollable` gives every tab an equal share of the
// bar. A label longer than its share used to lay out at its full width
// anyway — "A RenderFlex overflowed" from the row that sets the label
// beside its badge. Now the label alone gives way: one line ending in an
// ellipsis, while a badge and a close × keep their own size. Hugging and
// scrolling tabs are never bounded and keep the plain label. Read from the
// laid-out paragraphs and boxes; the test font draws every glyph one em
// wide, so a share narrower than a label is easy to state.

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _labels = ['목차', '썸네일', '내 표시'];

Widget _app(Widget child, {double scaling = 1, double textScale = 1}) =>
    CoUIApp(
      theme: const ThemeData(),
      scaling: AdaptiveScaling(scaling),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    );

/// The bar the defect was reported with: 218 wide, three short Korean
/// labels at the `sm` rung. In the test font '내 표시' needs 51.5 where its
/// pill tab leaves 46.
Widget _bar({
  CoreTabVariant variant = CoreTabVariant.defaultVariant,
  List<CoreTabItem<Widget>>? tabs,
  bool expand = true,
  bool scrollable = false,
  double width = 218,
}) => SizedBox(
  width: width,
  child: Tabs(
    tabs: tabs ?? [for (final label in _labels) CoreTabItem(label: label)],
    selectedIndex: 0,
    onChanged: (_) {},
    variant: variant,
    size: CoreTabsSize.sm,
    expand: expand,
    scrollable: scrollable,
    swipeable: false,
  ),
);

/// The box of the tab labelled [label] — the indicator, the wash, the
/// padding and the height floor.
Finder _box(String label) => find
    .ancestor(of: find.text(label), matching: find.byType(AnimatedContainer))
    .first;

/// Whether the paragraph of [label] is drawn shorter than its text.
bool _isCut(WidgetTester tester, String label) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
  return paragraph.didExceedMaxLines &&
      paragraph.size.width < paragraph.getMaxIntrinsicWidth(double.infinity);
}

/// The `Flexible`s between the label and the root — `Expanded` is one too.
Finder _flexibleAbove(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((widget) => widget is Flexible),
);

/// The close `Button` of the tab labelled [label].
Finder _closeButton(String label) => find
    .descendant(
      of: _box(label),
      matching: find.ancestor(
        of: find.byWidgetPredicate(
          (widget) => widget is Icon && widget.icon == LucideIcons.x,
        ),
        matching: find.byType(Button),
      ),
    )
    .first;

void _expectSize(Size actual, Size expected, {required String reason}) {
  expect(actual.width, closeTo(expected.width, 0.01), reason: reason);
  expect(actual.height, closeTo(expected.height, 0.01), reason: reason);
}

void _expectInside(Rect inner, Rect outer, {required String reason}) {
  expect(inner.left, greaterThanOrEqualTo(outer.left - 0.01), reason: reason);
  expect(inner.right, lessThanOrEqualTo(outer.right + 0.01), reason: reason);
}

/// Every tab keeps its equal share and draws its label inside it.
void _expectSharesHoldLabels(WidgetTester tester) {
  final width = tester.getSize(_box(_labels.first)).width;
  for (final label in _labels) {
    expect(tester.getSize(_box(label)).width, closeTo(width, 0.01));
    _expectInside(
      tester.getRect(find.text(label)),
      tester.getRect(_box(label)),
      reason: label,
    );
  }
}

void main() {
  group('Tabs fill mode', () {
    testWidgets('the reported bar: the long label ends in an ellipsis', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_bar()));

      expect(tester.takeException(), isNull);
      expect(_isCut(tester, '내 표시'), isTrue);
      final text = tester.widget<Text>(find.text('내 표시'));
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      // The labels that fit are drawn whole.
      expect(_isCut(tester, '목차'), isFalse);
      expect(_isCut(tester, '썸네일'), isFalse);
      _expectSharesHoldLabels(tester);
      // The cut is only drawn: the tab still names itself by the whole
      // label.
      expect(find.bySemanticsLabel('내 표시'), findsOneWidget);
      semantics.dispose();
    });

    for (final variant in CoreTabVariant.values) {
      testWidgets('$variant: no label overflows its share', (tester) async {
        // The underline tab has no inline padding, so it needs a narrower
        // bar than the reported one before '내 표시' outgrows its share.
        await tester.pumpWidget(_app(_bar(variant: variant, width: 150)));

        expect(tester.takeException(), isNull);
        expect(_isCut(tester, '내 표시'), isTrue);
        _expectSharesHoldLabels(tester);
      });
    }

    testWidgets('no overflow at textScaler 2.0 × AdaptiveScaling(1.25)', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_bar(), scaling: 1.25, textScale: 2));

      expect(tester.takeException(), isNull);
      for (final label in _labels) {
        expect(_isCut(tester, label), isTrue, reason: label);
      }
      _expectSharesHoldLabels(tester);
    });

    testWidgets('a badge keeps its size while the label gives way', (
      tester,
    ) async {
      List<CoreTabItem<Widget>> tabs() => [
        const CoreTabItem(label: '목차'),
        const CoreTabItem(label: '썸네일'),
        const CoreTabItem(
          label: '내 표시',
          badge: Badge(child: Text('3')),
        ),
      ];
      // Hugging, nothing is bounded: the badge's own size.
      await tester.pumpWidget(
        _app(_bar(tabs: tabs(), expand: false, width: 600)),
      );
      final natural = tester.getSize(find.byType(Badge));

      await tester.pumpWidget(_app(_bar(tabs: tabs())));

      expect(tester.takeException(), isNull);
      expect(_isCut(tester, '내 표시'), isTrue);
      final badge = tester.getRect(find.byType(Badge));
      _expectSize(badge.size, natural, reason: 'badge');
      _expectInside(badge, tester.getRect(_box('내 표시')), reason: 'badge');
      expect(
        tester.getRect(find.text('내 표시')).right,
        lessThan(badge.left),
        reason: 'the label ends before the badge',
      );
    });

    testWidgets('a closable tab cuts its label and keeps the ×', (
      tester,
    ) async {
      List<CoreTabItem<Widget>> tabs() => [
        for (final label in _labels) CoreTabItem(label: label, onClose: () {}),
      ];
      await tester.pumpWidget(
        _app(_bar(tabs: tabs(), expand: false, width: 600)),
      );
      final natural = tester.getSize(_closeButton('내 표시'));

      await tester.pumpWidget(_app(_bar(tabs: tabs(), width: 300)));

      expect(tester.takeException(), isNull);
      expect(_isCut(tester, '내 표시'), isTrue);
      _expectSharesHoldLabels(tester);
      for (final label in _labels) {
        final close = tester.getRect(_closeButton(label));
        _expectSize(close.size, natural, reason: label);
        _expectInside(close, tester.getRect(_box(label)), reason: label);
        expect(
          tester.getRect(find.text(label)).right,
          lessThan(close.left),
          reason: '$label ends before its ×',
        );
      }
    });

    testWidgets('a label that fits stays whole and centred', (tester) async {
      await tester.pumpWidget(
        _app(
          _bar(
            width: 600,
            tabs: [
              const CoreTabItem(label: '목차'),
              CoreTabItem(label: '썸네일', onClose: () {}),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_isCut(tester, '목차'), isFalse);
      expect(_isCut(tester, '썸네일'), isFalse);
      final plain = tester.getRect(_box('목차'));
      expect(
        tester.getCenter(find.text('목차')).dx,
        closeTo(plain.center.dx, 0.01),
      );
      // The closable tab's label, gap and × still sit together in the
      // middle of the box: the bounded select region hugs its label.
      final box = tester.getRect(_box('썸네일'));
      final label = tester.getRect(find.text('썸네일'));
      final close = tester.getRect(_closeButton('썸네일'));
      expect(label.left - box.left, closeTo(box.right - close.right, 0.01));
    });
  });

  group('Tabs hug and scroll modes', () {
    for (final (expand, scrollable) in [
      (false, false),
      (false, true),
      (true, true),
    ]) {
      testWidgets('expand: $expand, scrollable: $scrollable keeps the plain '
          'label', (tester) async {
        await tester.pumpWidget(
          _app(
            _bar(
              expand: expand,
              scrollable: scrollable,
              tabs: [
                const CoreTabItem(label: '목차'),
                const CoreTabItem(
                  label: '썸네일',
                  badge: Badge(child: Text('3')),
                ),
                CoreTabItem(label: '내 표시', onClose: () {}),
              ],
              width: 600,
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        for (final label in _labels) {
          final text = tester.widget<Text>(find.text(label));
          expect(text.maxLines, isNull, reason: label);
          expect(text.overflow, isNull, reason: label);
          expect(_flexibleAbove(label), findsNothing, reason: label);
          expect(_isCut(tester, label), isFalse, reason: label);
        }
      });
    }
  });
}

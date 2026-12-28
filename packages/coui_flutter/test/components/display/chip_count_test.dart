// `Chip.count` — a plain number after the label. Read from the laid-out
// paragraphs: its size per row, its colour per state, where it sits, and what
// a narrow chip does to it.
import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _count = '851';
const _label = '전체';

Widget _app(Widget child) => CoUIApp(
  theme: const ThemeData(),
  home: Align(alignment: Alignment.topLeft, child: child),
);

TextStyle _styleOf(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!;

Color _token(WidgetTester tester, CoreColorToken token) => Theme.of(
  tester.element(find.text(_count)),
).colorScheme.resolve(CoreColor.token(token)).toValue();

void main() {
  for (final (size, font, gap, height) in const [
    (CoreChipSize.sm, 12.0, 4.0, 32.0),
    (CoreChipSize.md, 13.0, 6.0, 36.0),
    (CoreChipSize.lg, 14.0, 6.0, 40.0),
  ]) {
    testWidgets('${size.name}: $font at 500, $gap after the label', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(Chip(label: _label, count: _count, size: size)),
      );
      final style = _styleOf(tester, _count);
      expect(style.fontSize, font);
      expect(style.fontWeight, FontWeight.w500);

      final label = tester.getRect(find.text(_label));
      final count = tester.getRect(find.text(_count));
      expect(count.left - label.right, closeTo(gap, 0.01));
      expect(count.center.dy, closeTo(label.center.dy, 0.01));
      expect(tester.getSize(find.byType(Chip)).height, height);
    });
  }

  testWidgets('a resting count follows the variant, not the emphasis', (
    tester,
  ) async {
    for (final emphasis in CoreChipEmphasis.values) {
      for (final (variant, token) in const [
        (CoreChipVariant.outlined, CoreColors.onSurfaceSubtle),
        (CoreChipVariant.filled, CoreColors.onSurfaceVariant),
      ]) {
        await tester.pumpWidget(
          _app(
            Chip(
              label: _label,
              count: _count,
              variant: variant,
              emphasis: emphasis,
            ),
          ),
        );
        expect(
          _styleOf(tester, _count).color,
          _token(tester, token),
          reason: '$variant $emphasis',
        );
      }
    }
  });

  testWidgets('a selected count is 75% of its own label on every fill', (
    tester,
  ) async {
    for (final color in [CoreChipColor.neutral, CoreChipColor.primary]) {
      for (final emphasis in CoreChipEmphasis.values) {
        for (final variant in CoreChipVariant.values) {
          await tester.pumpWidget(
            _app(
              Chip(
                label: _label,
                count: _count,
                chipColor: color,
                emphasis: emphasis,
                variant: variant,
                selected: true,
              ),
            ),
          );
          // The poor `filled` + `low` pair is reported in debug, not thrown.
          tester.takeException();
          final label = _styleOf(tester, _label).color!;
          final count = _styleOf(tester, _count).color!;
          expect(count.a, closeTo(0.75, 0.01), reason: '$color $emphasis');
          expect(
            count.withValues(alpha: 1),
            label,
            reason: '$color $emphasis $variant',
          );
        }
      }
    }
  });

  testWidgets('a raw seed’s measured label is shared too', (tester) async {
    await tester.pumpWidget(
      _app(
        const Chip(
          label: _label,
          count: _count,
          chipColor: CoreChipColor.custom,
          seedColor: CoreColor(0xFF2B3BC4),
          selected: true,
        ),
      ),
    );
    final count = _styleOf(tester, _count).color!;
    expect(count.a, closeTo(0.75, 0.01));
    expect(count.withValues(alpha: 1), const Color(0xFFFFFFFF));
  });

  testWidgets('a disabled count takes the label colour', (tester) async {
    for (final selected in [false, true]) {
      await tester.pumpWidget(
        _app(
          Chip(
            label: _label,
            count: _count,
            enabled: false,
            selected: selected,
          ),
        ),
      );
      expect(
        _styleOf(tester, _count).color,
        _token(tester, CoreColors.disabledContent),
      );
    }
  });

  testWidgets('overrides: countStyle wins, foregroundColor carries it', (
    tester,
  ) async {
    const error = CoreColor.token(CoreColors.error);
    await tester.pumpWidget(
      _app(
        const Chip(
          label: _label,
          count: _count,
          chipStyle: CoreChipStyle(
            countStyle: CoreTextStyle(color: error),
          ),
        ),
      ),
    );
    expect(_styleOf(tester, _count).color, _token(tester, CoreColors.error));
    expect(_styleOf(tester, _count).fontSize, 13);

    await tester.pumpWidget(
      _app(
        const Chip(
          label: _label,
          count: _count,
          chipStyle: CoreChipStyle(
            foregroundColor: error,
            selectedCountOpacity: 0.5,
          ),
        ),
      ),
    );
    final count = _styleOf(tester, _count).color!;
    expect(count.a, closeTo(0.5, 0.01));
    expect(count.withValues(alpha: 1), _token(tester, CoreColors.error));
  });

  testWidgets('a narrow chip cuts the label and keeps the count', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 110,
          child: Chip(
            label: '아주 길어서 다 들어가지 않는 라벨',
            count: _count,
            trailing: const Icon(LucideIcons.chevronDown),
            onTap: () {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final paragraph = tester.renderObject<RenderParagraph>(find.text(_count));
    expect(
      paragraph.size.width,
      greaterThanOrEqualTo(paragraph.getMaxIntrinsicWidth(double.infinity)),
    );
    expect(
      tester.getRect(find.text(_count)).right,
      lessThan(tester.getRect(find.byType(Icon)).left),
    );
  });

  testWidgets('no count leaves the chip as it was, and an empty label adds '
      'no gap', (tester) async {
    await tester.pumpWidget(_app(const Chip(label: _label)));
    expect(find.byType(Gap), findsNothing);
    await tester.pumpWidget(_app(const Chip(count: _count)));
    expect(find.byType(Gap), findsNothing);
    expect(find.text(_count), findsOneWidget);
  });

  testWidgets('a reader hears the count with the label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(Chip(label: _label, count: _count, onTap: () {})),
    );
    expect(
      tester.getSemantics(find.text(_count)).label,
      allOf(contains(_label), contains(_count)),
    );
    handle.dispose();
  });
}

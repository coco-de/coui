import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';

const _kCities = ['서울', '부산', '대구', '인천', '광주', '대전'];

/// The width the designer's screenshot drew the picker at: four columns of
/// about 50 each, where the check left a label room for one syllable.
const _kNarrowWidth = 240.0;

Widget _buildApp(Widget child) => CoUIApp(
  theme: ThemeData.fromCore(CoreThemePresets.light),
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: _kNarrowWidth, child: child),
  ),
);

Future<void> _pump(WidgetTester tester, ItemPicker picker) async {
  await tester.pumpWidget(_buildApp(picker));
  await tester.pumpAndSettle();
}

Finder _cellOf(String item) =>
    find.ancestor(of: find.text(item), matching: find.byType(Clickable)).first;

/// The fill the option paints behind [item].
Color? _fillOf(WidgetTester tester, String item) {
  final container = tester.widget<Container>(
    find.descendant(of: _cellOf(item), matching: find.byType(Container)).first,
  );
  return (container.decoration as BoxDecoration?)?.color;
}

/// The colour the label of [item] is painted in.
Color? _labelColorOf(WidgetTester tester, String item) =>
    tester.renderObject<RenderParagraph>(find.text(item)).text.style?.color;

Color _paint(WidgetTester tester, CoreColor color) => Theme.of(
  tester.element(find.byType(ItemPicker)),
).colorScheme.resolve(color).toValue();

Finder get _check => find.byWidgetPredicate(
  (widget) => widget is Icon && widget.icon == LucideIcons.check,
);

void main() {
  group('ItemPicker grid', () {
    testWidgets('fills the selected cell and draws no check', (tester) async {
      await _pump(
        tester,
        ItemPicker(
          items: _kCities,
          selectedValue: '부산',
          layout: .grid,
          onChanged: (_) {},
        ),
      );

      expect(_check, findsNothing);
      expect(
        _fillOf(tester, '부산'),
        _paint(tester, CoreItemPickerStyle.defaultGridSelectedColor),
      );
      expect(
        _labelColorOf(tester, '부산'),
        _paint(tester, CoreItemPickerStyle.defaultGridSelectedTextStyle.color!),
      );
      expect(_fillOf(tester, '서울')?.a ?? 0, 0);
    });

    testWidgets('keeps every label on one line, in the middle of its cell', (
      tester,
    ) async {
      await _pump(
        tester,
        ItemPicker(
          items: _kCities,
          selectedValue: '부산',
          layout: .grid,
          onChanged: (_) {},
        ),
      );

      final lineHeight = tester.getSize(find.text('서울')).height;
      for (final item in _kCities) {
        expect(
          tester.getSize(find.text(item)).height,
          lineHeight,
          reason: '$item is on one line',
        );
        expect(
          tester.getCenter(find.text(item)).dx,
          moreOrLessEquals(tester.getCenter(_cellOf(item)).dx, epsilon: 0.5),
          reason: '$item is centred in its cell',
        );
      }
    });

    testWidgets('sizes its cells to their content, as tall as a list row', (
      tester,
    ) async {
      await _pump(tester, const ItemPicker(items: _kCities));
      final listRow = tester.getSize(_cellOf('서울')).height;

      await _pump(tester, const ItemPicker(items: _kCities, layout: .grid));
      final cell = tester.getSize(_cellOf('서울'));
      expect(cell.height, listRow);
      expect(cell.height, lessThan(cell.width));
    });

    testWidgets('lays its cells in equal columns, a short last row too', (
      tester,
    ) async {
      await _pump(tester, const ItemPicker(items: _kCities, layout: .grid));

      final first = tester.getRect(_cellOf('서울'));
      final fifth = tester.getRect(_cellOf('광주'));
      expect(tester.getRect(_cellOf('인천')).top, first.top);
      expect(fifth.left, first.left);
      expect(fifth.width, first.width);
      expect(
        fifth.top - first.bottom,
        CoreItemPickerStyle.defaultOptionSpacing,
      );
    });

    testWidgets('leaves no room for a safe-area padding around it', (
      tester,
    ) async {
      await _pump(tester, const ItemPicker(items: _kCities, layout: .grid));
      final plain = tester.getTopLeft(_cellOf('서울')).dy;

      await tester.pumpWidget(
        _buildApp(
          const MediaQuery(
            data: MediaQueryData(padding: EdgeInsets.symmetric(vertical: 30)),
            child: ItemPicker(items: _kCities, layout: .grid),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(_cellOf('서울')).dy, plain);
    });

    testWidgets(
      'a disabled grid fills its selected cell in disabledContainer',
      (
        tester,
      ) async {
        await _pump(
          tester,
          const ItemPicker(
            items: _kCities,
            selectedValue: '부산',
            layout: .grid,
            enabled: false,
          ),
        );

        expect(
          _fillOf(tester, '부산'),
          _paint(tester, CoreItemPickerStyle.defaultGridDisabledSelectedColor),
        );
        expect(
          _labelColorOf(tester, '부산'),
          _paint(tester, CoreItemPickerStyle.defaultDisabledForegroundColor),
        );
      },
    );

    testWidgets('a selected colour the style states fills the cell', (
      tester,
    ) async {
      await _pump(
        tester,
        const ItemPicker(
          items: _kCities,
          selectedValue: '부산',
          layout: .grid,
          itemPickerStyle: CoreItemPickerStyle(
            selectedColor: CoreColor.success,
          ),
        ),
      );

      expect(_fillOf(tester, '부산'), _paint(tester, CoreColor.success));
    });
  });

  testWidgets('the list keeps the check before the label and no fill', (
    tester,
  ) async {
    await _pump(
      tester,
      const ItemPicker(items: _kCities, selectedValue: '부산'),
    );

    expect(_check, findsOneWidget);
    expect(_fillOf(tester, '부산')?.a ?? 0, 0);
    expect(
      tester.getTopLeft(find.text('부산')).dx,
      greaterThan(tester.getTopLeft(find.text('서울')).dx),
    );
  });
}

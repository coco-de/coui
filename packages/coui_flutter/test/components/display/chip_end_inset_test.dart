import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// #422: the end of a chip reads what sits there. Measured between the
/// rendered boxes, 1px border included, so a value that reaches the resolver
/// and not the row fails here.
void main() {
  const start = {
    CoreChipSize.sm: 12.0,
    CoreChipSize.md: 16.0,
    CoreChipSize.lg: 20.0,
  };
  const closeInset = {
    CoreChipSize.sm: 4.0,
    CoreChipSize.md: 8.0,
    CoreChipSize.lg: 8.0,
  };
  const closeBox = {
    CoreChipSize.sm: 24.0,
    CoreChipSize.md: 24.0,
    CoreChipSize.lg: 28.0,
  };
  const trailingInset = {
    CoreChipSize.sm: 8.0,
    CoreChipSize.md: 10.0,
    CoreChipSize.lg: 12.0,
  };
  const height = {
    CoreChipSize.sm: 32.0,
    CoreChipSize.md: 36.0,
    CoreChipSize.lg: 40.0,
  };
  const border = 1.0;
  const trailingKey = Key('trailing');

  Future<void> pump(
    WidgetTester tester,
    CoreChipSize size, {
    bool trailing = false,
    bool close = false,
    bool enabled = true,
    CoreChipStyle? style,
    TextDirection direction = TextDirection.ltr,
  }) => tester.pumpWidget(
    buildTestApp(
      Directionality(
        textDirection: direction,
        child: Center(
          child: Chip(
            label: 'Design',
            size: size,
            enabled: enabled,
            chipStyle: style,
            trailing: trailing
                ? const SizedBox.square(key: trailingKey, dimension: 16)
                : null,
            onRemove: close ? () {} : null,
          ),
        ),
      ),
    ),
  );

  Rect face(WidgetTester t) => t.getRect(find.byType(OutlinedContainer));
  Rect label(WidgetTester t) => t.getRect(find.text('Design'));
  Rect closeRect(WidgetTester t) => t.getRect(
    find.descendant(of: find.byType(Chip), matching: find.byType(Button)),
  );

  for (final size in CoreChipSize.values) {
    testWidgets('${size.name}: nothing at the end — both sides alike', (
      tester,
    ) async {
      await pump(tester, size);
      expect(label(tester).left - face(tester).left, start[size]! + border);
      expect(face(tester).right - label(tester).right, start[size]! + border);
      expect(face(tester).height, height[size]);
    });

    testWidgets('${size.name}: a close button', (tester) async {
      await pump(tester, size, close: true);
      final button = closeRect(tester);
      expect(button.size, Size.square(closeBox[size]!));
      expect(button.left - label(tester).right, 4);
      expect(face(tester).right - button.right, closeInset[size]! + border);
      expect(label(tester).left - face(tester).left, start[size]! + border);
      expect(face(tester).height, height[size]);
    });

    testWidgets('${size.name}: trailing content alone', (
      tester,
    ) async {
      await pump(tester, size, trailing: true);
      final glyph = tester.getRect(find.byKey(trailingKey));
      expect(glyph.left - label(tester).right, 4);
      expect(face(tester).right - glyph.right, trailingInset[size]! + border);
    });

    testWidgets('${size.name}: trailing content and a close', (tester) async {
      await pump(tester, size, trailing: true, close: true);
      final glyph = tester.getRect(find.byKey(trailingKey));
      expect(closeRect(tester).left - glyph.right, 4);
      expect(
        face(tester).right - closeRect(tester).right,
        closeInset[size]! + border,
      );
    });
  }

  testWidgets('a disabled chip draws no close, so its end is the padding', (
    tester,
  ) async {
    await pump(tester, CoreChipSize.lg, close: true, enabled: false);
    expect(face(tester).right - label(tester).right, 21);
  });

  testWidgets('a stated padding holds on both sides', (tester) async {
    await pump(
      tester,
      CoreChipSize.lg,
      close: true,
      style: const CoreChipStyle(
        padding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space10),
      ),
    );
    expect(face(tester).right - closeRect(tester).right, 11);
    expect(label(tester).left - face(tester).left, 11);
  });

  testWidgets('the end is the reading end — the left in rtl', (tester) async {
    await pump(
      tester,
      CoreChipSize.lg,
      close: true,
      direction: TextDirection.rtl,
    );
    expect(closeRect(tester).left - face(tester).left, 9);
    expect(face(tester).right - label(tester).right, 21);
  });
}

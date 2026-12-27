// Pins the checklist parts of a StepItem on the rendered widgets: the
// description, the numbered circle, and the card around the row. The bare
// row's own table is `step_item_test.dart`.

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;

material.Widget _app(
  material.Widget child, {
  CoreComponentTheme? componentTheme,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
}) => material.MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: Theme(
      data: ThemeData(coreComponentTheme: componentTheme),
      child: Directionality(
        textDirection: direction,
        child: Center(child: SizedBox(width: 320, child: child)),
      ),
    ),
  ),
);

Color _paint(WidgetTester tester, CoreColor color) => Theme.of(
  tester.element(find.byType(StepItem)),
).colorScheme.resolve(color).toValue();

/// The painted box of the [index]th container — the card first, then the
/// circle, in tree order.
BoxDecoration _box(WidgetTester tester, int index) =>
    tester
            .widgetList<AnimatedContainer>(
              find.descendant(
                of: find.byType(OutlinedContainer).at(index),
                matching: find.byType(AnimatedContainer),
              ),
            )
            .first
            .decoration!
        as BoxDecoration;

void main() {
  testWidgets('a plain row draws no box, circle or second text', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const StepItem(title: 'Build')));
    expect(find.byType(OutlinedContainer), findsNothing);
    expect(find.byType(Icon), findsOneWidget);
    expect(find.byType(Text), findsOneWidget);
    expect(tester.getSize(find.byType(StepItem)), const Size(320, 32));
  });

  group('numbered circle', () {
    for (final (status, fill, mark) in [
      (CoreStepStatus.done, CoreColor.success, LucideIcons.check),
      (CoreStepStatus.current, CoreColor.primary, null),
      (CoreStepStatus.todo, CoreColor.surfaceContainerHigh, null),
      (CoreStepStatus.failed, CoreColor.error, LucideIcons.x),
    ]) {
      testWidgets('${status.name} fills it and marks it', (tester) async {
        await tester.pumpWidget(
          _app(StepItem(title: 'Invite', stepNumber: 2, status: status)),
        );
        expect(_box(tester, 0).color, _paint(tester, fill));
        expect(
          tester.getSize(find.byType(OutlinedContainer)),
          const Size.square(28),
        );
        if (mark == null) {
          expect(find.text('2'), findsOneWidget);
          expect(find.byType(Icon), findsNothing);
        } else {
          expect(find.text('2'), findsNothing);
          expect(tester.widget<Icon>(find.byType(Icon)).icon, mark);
        }
      });
    }

    testWidgets('keeps its size when the text is scaled up', (tester) async {
      await tester.pumpWidget(
        _app(const StepItem(title: 'Invite', stepNumber: 12), textScale: 3),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(OutlinedContainer)),
        const Size.square(28),
      );
    });
  });

  testWidgets('a long description wraps under the title', (tester) async {
    await tester.pumpWidget(
      _app(
        StepItem(
          title: 'Invite',
          description: 'They can comment right away. ' * 6,
          trailing: 'Now',
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final title = tester.getRect(find.text('Invite'));
    final details = tester.getRect(find.textContaining('They can'));
    expect(details.top, title.bottom + 2);
    expect(details.left, title.left);
    expect(details.height, greaterThan(30));
  });

  group('card', () {
    testWidgets('boxes the row; the current one is tinted', (tester) async {
      for (final (status, fill, line) in [
        (CoreStepStatus.todo, CoreColor.surface, CoreColor.outlineVariant),
        (
          CoreStepStatus.current,
          CoreColor.primaryContainer,
          CoreColor.primary,
        ),
      ]) {
        await tester.pumpWidget(
          _app(
            StepItem(
              key: ValueKey(status),
              variant: CoreStepItemVariant.card,
              title: 'Invite',
              stepNumber: 2,
              status: status,
            ),
          ),
        );
        final box = _box(tester, 0);
        expect(box.color, _paint(tester, fill));
        expect((box.border! as Border).top.color, _paint(tester, line));
        expect(box.borderRadius, BorderRadius.circular(12));
      }
    });

    testWidgets('mirrors in a right-to-left locale', (tester) async {
      await tester.pumpWidget(
        _app(
          const StepItem(
            variant: CoreStepItemVariant.card,
            title: 'Invite',
            stepNumber: 2,
            trailing: 'Now',
          ),
          direction: TextDirection.rtl,
        ),
      );
      final number = tester.getCenter(find.text('2')).dx;
      final title = tester.getCenter(find.text('Invite')).dx;
      final note = tester.getCenter(find.text('Now')).dx;
      expect(number, greaterThan(title));
      expect(title, greaterThan(note));
    });

    testWidgets('theme variantStyles reach only their variant', (
      tester,
    ) async {
      const theme = CoreComponentTheme(
        stepItem: CoreStepItemTheme(
          variantStyles: {
            CoreStepItemVariant.card: CoreStepItemStyle(minHeight: 90),
          },
        ),
      );
      await tester.pumpWidget(
        _app(
          const StepItem(title: 'a', variant: CoreStepItemVariant.card),
          componentTheme: theme,
        ),
      );
      // 90 plus the card's border above and below.
      expect(tester.getSize(find.byType(StepItem)).height, 92);
      await tester.pumpWidget(
        _app(const StepItem(title: 'a'), componentTheme: theme),
      );
      expect(tester.getSize(find.byType(StepItem)).height, 32);
    });
  });

  group('trailing action', () {
    const long = 'Invite everyone on the team to the shared workspace';

    testWidgets('sits after the note and takes the press', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        _app(
          StepItem(
            variant: CoreStepItemVariant.card,
            title: long,
            trailing: 'Now',
            trailingAction: Button(
              onPressed: () => pressed++,
              child: const Text('Start'),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final note = tester.getRect(find.text('Now'));
      final button = tester.getRect(find.byType(Button));
      expect(button.left, note.right + 10);
      // The card's 16 of padding and its 1px border.
      expect(tester.getRect(find.byType(StepItem)).right - button.right, 17);
      await tester.tap(find.text(long));
      expect(pressed, 0);
      await tester.tap(find.byType(Button));
      expect(pressed, 1);
    });

    testWidgets('a title is one line until it may wrap', (tester) async {
      Future<double> height({required bool wraps}) async {
        await tester.pumpWidget(
          _app(
            StepItem(
              title: long,
              titleWraps: wraps,
              trailingAction: const SizedBox(width: 120, height: 20),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        return tester.getSize(find.text(long)).height;
      }

      final oneLine = await height(wraps: false);
      expect(await height(wraps: true), greaterThanOrEqualTo(oneLine * 2));
    });
  });

  test('copyWith carries the checklist fields', () {
    const item = StepItem(
      title: 'a',
      description: 'b',
      stepNumber: 3,
      variant: CoreStepItemVariant.card,
      titleWraps: true,
      trailingAction: SizedBox(),
    );
    final copy = item.copyWith(title: 'c');
    expect(copy.titleWraps, isTrue);
    expect(copy.trailingAction, same(item.trailingAction));
    expect(
      (copy.description, copy.stepNumber, copy.variant),
      ('b', 3, CoreStepItemVariant.card),
    );
  });
}

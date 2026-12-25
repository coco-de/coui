// Pins the checklist parts of a Web StepItem on the DOM: the description, the
// numbered circle, and the card around the row. The bare row's own table is
// `step_item_style_test.dart`.

import 'package:coui_web/coui_web.dart' hide css, events;
import 'package:jaspr_test/jaspr_test.dart';

import '../../helpers/pump_with_theme.dart';

List<OutlinedContainer> _boxes() => find
    .byType(OutlinedContainer)
    .evaluate()
    .map((element) => element.component as OutlinedContainer)
    .toList();

void main() {
  testComponents('a plain row draws no box and one text', (tester) async {
    pumpWithTheme(tester, const StepItem(title: 'Build'));
    expect(find.byType(OutlinedContainer), findsNothing);
    expect(find.byType(Icon), findsOneComponent);
    expect(find.byType(Text), findsOneComponent);
  });

  for (final (status, fill, mark) in [
    (CoreStepStatus.done, CoreColor.success, LucideIcons.check),
    (CoreStepStatus.current, CoreColor.primary, null),
    (CoreStepStatus.todo, CoreColor.surfaceContainerHigh, null),
    (CoreStepStatus.failed, CoreColor.error, LucideIcons.x),
  ]) {
    testComponents('the ${status.name} circle is filled and marked', (
      tester,
    ) async {
      pumpWithTheme(
        tester,
        StepItem(title: 'Invite', stepNumber: 2, status: status),
      );
      final style = _boxes().single.containerStyle!;
      expect(style.backgroundColor, fill);
      expect((style.width, style.height), (28, 28));
      if (mark == null) {
        expect(find.text('2'), findsOneComponent);
        expect(find.byType(Icon), findsNothing);
      } else {
        expect(find.text('2'), findsNothing);
        final icon = find.byType(Icon).evaluate().single.component as Icon;
        expect(icon.icon, mark);
      }
    });
  }

  testComponents('a description is drawn beside the title', (tester) async {
    pumpWithTheme(
      tester,
      const StepItem(title: 'Invite', description: 'They can comment.'),
    );
    expect(find.text('They can comment.'), findsOneComponent);
  });

  for (final (status, fill, line) in [
    (CoreStepStatus.todo, CoreColor.surface, CoreColor.outlineVariant),
    (CoreStepStatus.current, CoreColor.primaryContainer, CoreColor.primary),
  ]) {
    testComponents('the ${status.name} card states its box', (tester) async {
      pumpWithTheme(
        tester,
        StepItem(
          variant: CoreStepItemVariant.card,
          title: 'Invite',
          status: status,
        ),
      );
      final style = _boxes().single.containerStyle!;
      expect(style.backgroundColor, fill);
      expect(style.borderColor, line);
      expect(style.borderRadius, const CoreBorderRadius.all(12));
    });
  }

  test('copyWith carries the checklist fields', () {
    const item = StepItem(
      title: 'a',
      description: 'b',
      stepNumber: 3,
      variant: CoreStepItemVariant.card,
    );
    final copy = item.copyWith(title: 'c');
    expect(
      (copy.description, copy.stepNumber, copy.variant),
      ('b', 3, CoreStepItemVariant.card),
    );
  });
}

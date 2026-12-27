// Pins the checklist parts of a Web StepItem on the DOM: the description, the
// numbered circle, and the card around the row. The bare row's own table is
// `step_item_style_test.dart`.

import 'package:coui_web/coui_web.dart' hide css, events;
import 'package:coui_web/src/components/layout/step_item/step_item_style.dart';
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

  testComponents('an action is drawn after the note', (tester) async {
    pumpWithTheme(
      tester,
      StepItem(
        title: 'Invite',
        trailing: 'Now',
        trailingAction: Button(child: const Text('Start')),
      ),
    );
    final texts = find
        .byType(Text)
        .evaluate()
        .map((element) => (element.component as Text).data)
        .toList();
    expect(texts, ['Invite', 'Now', 'Start']);
  });

  for (final wraps in [false, true]) {
    testComponents('titleWraps: $wraps picks how a long title ends', (
      tester,
    ) async {
      late ResolvedStepItem resolved;
      pumpWithTheme(
        tester,
        Builder(
          builder: (context) {
            resolved = resolveStepItem(
              context,
              status: CoreStepStatus.todo,
              titleWraps: wraps,
            );
            return StepItem(title: 'Invite', titleWraps: wraps);
          },
        ),
      );
      final classes = resolved.title.className.split(' ');
      expect(classes.contains('truncate'), !wraps);
      expect(classes.contains('break-words'), wraps);
    });
  }

  test('copyWith carries the checklist fields', () {
    const item = StepItem(
      title: 'a',
      description: 'b',
      stepNumber: 3,
      variant: CoreStepItemVariant.card,
      titleWraps: true,
      trailingAction: Text('x'),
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

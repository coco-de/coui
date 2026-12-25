// Pins a Web CoachMark and its spotlight on the DOM: the dialog node, the
// arrow's edge and place, dismissal, and which boxes of the dim take presses.
// The Flutter twin (`coui_flutter/test/components/overlay/coach_mark_test.dart`)
// pins the same behaviour on the rendered widgets.

import 'dart:math' as math;

import 'package:coui_web/coui_web.dart' hide css, events;
import 'package:jaspr_test/jaspr_test.dart';

import '../../helpers/pump_with_theme.dart';

List<DomComponent> _tags(String tag) => find
    .tag(tag)
    .evaluate()
    .map((element) => element.component as DomComponent)
    .toList();

Map<String, String> _css(WebElementChrome chrome) =>
    chrome.inlineStyles?.properties ?? const {};

/// Runs [read] under the default theme.
T _resolve<T>(ComponentTester tester, T Function(BuildContext) read) {
  late T result;
  pumpWithTheme(
    tester,
    Builder(
      builder: (context) {
        result = read(context);
        return const Component.empty();
      },
    ),
  );
  return result;
}

void main() {
  group('CoachMark', () {
    testComponents('is a non-modal dialog named by its title', (tester) async {
      pumpWithTheme(
        tester,
        const CoachMark(stepLabel: '1 of 3', title: 'Pick', description: 'd'),
      );
      final root = _tags('div').first;
      expect(root.attributes, containsPair('role', 'dialog'));
      expect(root.attributes, containsPair('aria-modal', 'false'));
      expect(root.attributes, containsPair('aria-label', 'Pick'));
      expect(find.text('1 of 3'), findsOneComponent);
      expect(find.text('d'), findsOneComponent);
      expect(find.tag('svg'), findsNothing);
      expect(root.events?.containsKey('keydown') ?? false, isFalse);
    });

    testComponents('listens for Escape only when it can be dismissed', (
      tester,
    ) async {
      pumpWithTheme(tester, CoachMark(title: 'Pick', onDismiss: () {}));
      expect(_tags('div').first.events, contains('keydown'));
    });

    testComponents('hides the arrow from assistive technology', (tester) async {
      pumpWithTheme(
        tester,
        const CoachMark(title: 'Pick', arrowSide: CoreCoachMarkArrowSide.top),
      );
      expect(find.tag('svg'), findsOneComponent);
      expect(
        _tags('div').where((el) => el.attributes?['aria-hidden'] == 'true'),
        hasLength(1),
      );
    });

    for (final (side, room, edge, along) in [
      (
        CoreCoachMarkArrowSide.top,
        'padding-block-start',
        'inset-block-start',
        'inset-inline-start',
      ),
      (
        CoreCoachMarkArrowSide.bottom,
        'padding-block-end',
        'inset-block-end',
        'inset-inline-start',
      ),
      (
        CoreCoachMarkArrowSide.start,
        'padding-inline-start',
        'inset-inline-start',
        'inset-block-start',
      ),
      (
        CoreCoachMarkArrowSide.end,
        'padding-inline-end',
        'inset-inline-end',
        'inset-block-start',
      ),
    ]) {
      testComponents('${side.name} arrow sits on its logical edge', (
        tester,
      ) async {
        final middle = _resolve(
          tester,
          (context) => resolveCoachMark(
            context,
            arrowSide: side,
            hasLeadingAction: false,
          ),
        );
        expect(_css(middle.root), {room: '0.625rem'});
        expect(_css(middle.arrow!), containsPair(edge, '0'));
        expect(
          _css(middle.arrow!),
          containsPair(along, 'calc(50% - 0.625rem)'),
        );

        final moved = _resolve(
          tester,
          (context) => resolveCoachMark(
            context,
            arrowSide: side,
            arrowOffset: 40,
            hasLeadingAction: false,
          ),
        );
        expect(_css(moved.arrow!)[along], startsWith('clamp('));
        expect(_css(moved.arrow!)[along], contains('40'));
      });
    }

    testComponents('puts a lone action at the end', (tester) async {
      ResolvedCoachMark of({required bool leading}) => _resolve(
        tester,
        (context) => resolveCoachMark(
          context,
          arrowSide: CoreCoachMarkArrowSide.none,
          hasLeadingAction: leading,
        ),
      );
      expect(of(leading: false).actions.className, contains('justify-end'));
      expect(of(leading: true).actions.className, contains('justify-between'));
      expect(of(leading: true).actions.className, contains('flex-wrap'));
    });

    group('collapsed', () {
      const card = CoachMark(
        stepLabel: '1 of 3',
        title: 'Pick',
        description: 'Start here',
        leadingAction: Text('Skip'),
        trailingAction: Text('Next'),
        expanded: false,
        arrowSide: CoreCoachMarkArrowSide.top,
      );

      ResolvedCoachMark resolve(
        ComponentTester tester, {
        required bool expanded,
        CoreCoachMarkStyle? style,
      }) => _resolve(
        tester,
        (context) => resolveCoachMark(
          context,
          arrowSide: CoreCoachMarkArrowSide.top,
          hasLeadingAction: false,
          expanded: expanded,
          coachMarkStyle: style,
        ),
      );

      testComponents('draws label, title and the trailing action only', (
        tester,
      ) async {
        pumpWithTheme(tester, card);
        expect(find.text('Start here'), findsNothing);
        expect(find.text('Skip'), findsNothing);
        expect(find.tag('svg'), findsOneComponent);
        final root = _tags('div').first;
        expect(root.attributes, containsPair('role', 'dialog'));
        expect(root.attributes, containsPair('aria-label', 'Pick'));
        final read = find
            .byType(Text)
            .evaluate()
            .map((element) => (element.component as Text).data);
        expect(read, ['1 of 3', 'Pick', 'Next']);
      });

      testComponents('is a row whose texts take what the action leaves', (
        tester,
      ) async {
        final row = resolve(tester, expanded: false);
        expect(row.panel.className, contains('flex-row'));
        expect(row.panel.className, contains('items-center'));
        expect(row.texts.className, contains('flex-1'));
        expect(row.texts.className, contains('min-w-0'));
        expect(row.title.className, contains('break-words'));
        expect(_css(row.panel)['gap'], spaceCss(12));
        expect(_css(row.texts)['gap'], spaceCss(2));
        expect(
          _css(row.actions).keys.where((key) => key.startsWith('padding')),
          isEmpty,
        );

        final open = resolve(tester, expanded: true);
        expect(open.panel.className, contains('flex-col'));
        expect(open.texts.className, isNot(contains('flex-1')));
        expect(_css(open.texts)['gap'], spaceCss(8));
      });

      testComponents('takes its own styles, not those of the card', (
        tester,
      ) async {
        const style = CoreCoachMarkStyle(
          titleStyle: CoreTextStyle(fontSize: 31),
          collapsedTitleStyle: CoreTextStyle(fontSize: 19),
          collapsedTextGapStyle: CoreGapStyle(size: 5),
          collapsedActionGapStyle: CoreGapStyle(size: 30),
        );
        final row = resolve(tester, expanded: false, style: style);
        final open = resolve(tester, expanded: true, style: style);
        expect(_css(row.panel)['gap'], spaceCss(30));
        expect(_css(row.texts)['gap'], spaceCss(5));
        expect(_css(open.panel)['gap'], spaceCss(8));
        expect(_css(row.title)['font-size'], isNotNull);
        expect(
          _css(row.title)['font-size'],
          isNot(_css(open.title)['font-size']),
        );
      });
    });

    test('withStyle merges on top of the style already there', () {
      final mark = const CoachMark(title: 't')
          .contentPadding(const CoreEdgeInsets.all(4))
          .withStyle(const CoreCoachMarkStyle(arrowWidth: 9));
      expect(mark.coachMarkStyle!.arrowWidth, 9);
      expect(
        mark.coachMarkStyle!.panelStyle!.padding,
        const CoreEdgeInsets.all(4),
      );
    });

    test('caller css survives copyWith', () {
      const css = Styles(raw: {'color': 'red'});
      expect(const CoachMark(title: 't', css: css).copyWith().css, css);
    });
  });

  group('CoachMarkSpotlight', () {
    const target = math.Rectangle<double>(100, 60, 80, 40);

    ResolvedCoachMarkSpotlight layer(
      ComponentTester tester, {
      math.Rectangle<double>? rect = target,
      bool targetEnabled = true,
    }) => _resolve(
      tester,
      (context) => resolveCoachMarkSpotlight(
        context,
        target: rect,
        targetEnabled: targetEnabled,
      ),
    );

    testComponents('lets presses through except on its blockers', (
      tester,
    ) async {
      final resolved = layer(tester);
      expect(resolved.root.className, contains('pointer-events-none'));
      expect(resolved.opening, isNotNull);
      expect(resolved.blockers, hasLength(4));
      for (final blocker in resolved.blockers) {
        expect(_css(blocker), containsPair('pointer-events', 'auto'));
      }
    });

    testComponents('covers the target when it is not enabled', (tester) async {
      final resolved = layer(tester, targetEnabled: false);
      expect(resolved.opening, isNotNull);
      expect(_css(resolved.blockers.single), containsPair('inset', '0'));
    });

    testComponents('dims the whole layer without a target', (tester) async {
      final resolved = layer(tester, rect: null);
      expect(resolved.opening, isNull);
      expect(_css(resolved.root), contains('background-color'));
      expect(resolved.blockers, hasLength(1));
    });

    testComponents('never states a negative size', (tester) async {
      final resolved = layer(
        tester,
        rect: const math.Rectangle(-20, -10, 80, 40),
      );
      for (final blocker in resolved.blockers) {
        expect(_css(blocker).values, everyElement(isNot(startsWith('-'))));
      }
    });

    testComponents('reports a press on the dimmed area', (tester) async {
      var pressed = 0;
      pumpWithTheme(
        tester,
        CoachMarkSpotlight(target: target, onBarrierPressed: () => pressed++),
      );
      final root = _tags('div').first;
      expect(root.attributes, containsPair('aria-hidden', 'true'));
      await tester.click(find.tag('div').last);
      expect(pressed, 1);
    });
  });
}

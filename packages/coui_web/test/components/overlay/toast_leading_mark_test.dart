// #301 — `CoreToastStyle.leadingMark` picks what leads the message: the
// variant's glyph (the default, so a toast that states none renders what it
// always rendered), a dot in the variant row's dot colour on every variant,
// or nothing. `showIcon: false` still hides whichever mark is picked. The
// Flutter twin asserts the same cases
// (`coui_flutter/test/components/overlay/toast_leading_mark_test.dart`).
import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/jaspr_test.dart';

import '../../helpers/pump_with_theme.dart';

/// The toast's root `<div role="status">` — its children are the leading
/// mark and its gap (when drawn), the content column, then the action and
/// the dismiss wrapper.
DomComponent _root() => find
    .tag('div')
    .evaluate()
    .map((element) => element.component as DomComponent)
    .firstWhere((node) => node.attributes?['role'] == 'status');

/// The `data-icon` names of every glyph on screen.
Iterable<String> _glyphs() => find
    .tag('svg')
    .evaluate()
    .map((element) => element.component)
    .whereType<DomComponent>()
    .map((c) => c.attributes?['data-icon'])
    .whereType<String>();

/// The dot — the round `<span>` the toast draws in front of its content.
Iterable<DomComponent> _dots() => find
    .tag('span')
    .evaluate()
    .map((element) => element.component)
    .whereType<DomComponent>()
    .where((c) => (c.classes ?? '').split(' ').contains('rounded-full'));

const CoreToastStyle _kDot = CoreToastStyle(
  leadingMark: CoreToastLeadingMark.dot,
);

void main() {
  group('Toast leading mark (#301)', () {
    testComponents('states none: the glyph and no dot, as before', (
      tester,
    ) async {
      pumpWithTheme(
        tester,
        Toast(message: 'Saved', variant: CoreToastVariant.success),
      );

      expect(_glyphs(), contains('lucide:circle-check'));
      expect(_dots(), isEmpty);
      final row = _root().children!;
      expect(row[0], isA<Icon>());
      expect(
        (row[1] as Gap).gapStyle,
        CoreToastStyle.defaultIconContentGapStyle,
      );
    });

    for (final (variant, colorClass) in [
      (CoreToastVariant.neutral, 'bg-inverse-on-surface/50'),
      (CoreToastVariant.success, 'bg-success-icon'),
      (CoreToastVariant.destructive, 'bg-error-icon'),
    ]) {
      testComponents('dot: ${variant.name} draws a 0.5rem dot in its colour, '
          '12 from the content, in place of the glyph', (tester) async {
        pumpWithTheme(
          tester,
          Toast(message: 'Saved', variant: variant, toastStyle: _kDot),
        );

        expect(_glyphs(), isEmpty);
        expect(_dots(), hasLength(1));
        final dot = _dots().single;
        // The dot opens the row, then its gap.
        final row = _root().children!;
        expect(row[0], isNot(isA<Icon>()));
        expect(
          find.descendant(
            of: find.byComponent(row[0]),
            matching: find.text('Saved'),
          ),
          findsNothing,
        );
        expect(dot.attributes?['aria-hidden'], 'true');
        expect(
          dot.classes!.split(' '),
          containsAll(['rounded-full', colorClass]),
        );
        expect(dot.styles?.properties['width'], '0.5rem');
        expect(dot.styles?.properties['height'], '0.5rem');
        expect(
          (row[1] as Gap).gapStyle,
          CoreToastStyle.defaultDotContentGapStyle,
        );
      });
    }

    testComponents('none: the content column opens the row', (tester) async {
      pumpWithTheme(
        tester,
        Toast(
          message: 'Saved',
          variant: CoreToastVariant.success,
          toastStyle: const CoreToastStyle(
            leadingMark: CoreToastLeadingMark.none,
          ),
        ),
      );

      expect(_glyphs(), isEmpty);
      expect(_dots(), isEmpty);
      expect(find.byType(Gap), findsNothing);
      expect(_root().children, hasLength(1));
    });

    testComponents('showIcon: false hides the dot and its gap too', (
      tester,
    ) async {
      pumpWithTheme(
        tester,
        Toast(message: 'Saved', showIcon: false, toastStyle: _kDot),
      );

      expect(_dots(), isEmpty);
      expect(find.byType(Gap), findsNothing);
    });

    testComponents('a theme picks the dot; the instance still wins', (
      tester,
    ) async {
      final themed = ThemeData.coui.copyWith(
        coreComponentTheme: const CoreComponentTheme(
          toast: CoreToastTheme(style: _kDot),
        ),
      );
      tester.pumpComponent(
        Theme(
          data: themed,
          child: Toast(message: 'Saved', variant: CoreToastVariant.success),
        ),
      );
      expect(_dots(), hasLength(1));
      expect(_glyphs(), isEmpty);

      tester.pumpComponent(
        Theme(
          data: themed,
          child: Toast(
            message: 'Saved',
            variant: CoreToastVariant.success,
            toastStyle: const CoreToastStyle(
              leadingMark: CoreToastLeadingMark.icon,
            ),
          ),
        ),
      );
      expect(_dots(), isEmpty);
      expect(_glyphs(), contains('lucide:circle-check'));
    });

    testComponents('dotSize and dotContentGapStyle size and space the dot', (
      tester,
    ) async {
      pumpWithTheme(
        tester,
        Toast(
          message: 'Saved',
          toastStyle: const CoreToastStyle(
            leadingMark: CoreToastLeadingMark.dot,
            dotSize: 10,
            dotContentGapStyle: CoreGapStyle(size: 6),
          ),
        ),
      );

      final row = _root().children!;
      final dot = _dots().single;
      expect(dot.styles?.properties['width'], '0.625rem');
      expect(dot.styles?.properties['height'], '0.625rem');
      expect((row[1] as Gap).gapStyle, const CoreGapStyle(size: 6));
    });
  });
}

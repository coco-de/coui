// The illustration slot of Web `EmptyState` (#335): what it renders and in
// place of what. Where it lands in pixels is measured in a real Chrome by
// `tool/parity/test/web/empty_state_illustration_probe_test.dart`.

import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/jaspr_test.dart';

import '../../helpers/pump_with_theme.dart';

Component _picture() => const img(src: 'picture.png', alt: '', id: 'picture');

Finder get _pictureFinder => find.byComponentPredicate((c) => c is img);

/// The `<div>`s that paint a tone's icon box.
Finder _filled(String token) => find.byComponentPredicate(
  (c) => c is div && (c.classes?.split(' ').contains('bg-$token') ?? false),
);

Finder _sized(String width, String height) => find.byComponentPredicate(
  (c) =>
      c is div &&
      c.styles?.properties['width'] == width &&
      c.styles?.properties['height'] == height,
);

Iterable<double?> _gaps() =>
    find.byType(Gap).evaluate().map((e) => (e.component as Gap).gapStyle?.size);

void main() {
  group('EmptyState illustration', () {
    for (final (variant, width, height, gap) in [
      (CoreEmptyStateVariant.normal, '10.0rem', '7.5rem', 24.0),
      (CoreEmptyStateVariant.compact, '7.5rem', '5.625rem', 16.0),
      (CoreEmptyStateVariant.large, '12.5rem', '9.375rem', 24.0),
    ]) {
      testComponents('${variant.name} boxes it at $width × $height', (
        tester,
      ) async {
        pumpWithTheme(
          tester,
          EmptyState(
            variant: variant,
            illustration: _picture(),
            title: const Text('No notes yet'),
          ),
        );

        expect(_pictureFinder, findsOneComponent);
        expect(_sized(width, height), findsOneComponent);
        expect(_gaps(), [gap]);
      });
    }

    testComponents('it replaces the icon box', (tester) async {
      pumpWithTheme(
        tester,
        EmptyState(
          icon: Icon(LucideIcons.inbox),
          illustration: _picture(),
          title: const Text('No notes yet'),
        ),
      );

      expect(_pictureFinder, findsOneComponent);
      expect(find.byType(Icon), findsNothing);
      expect(_filled('surface-container-high'), findsNothing);
    });

    testComponents('showIllustration: false gives the place to the icon', (
      tester,
    ) async {
      pumpWithTheme(
        tester,
        EmptyState(
          icon: Icon(LucideIcons.inbox),
          illustration: _picture(),
          showIllustration: false,
          title: const Text('No notes yet'),
        ),
      );

      expect(_pictureFinder, findsNothing);
      expect(find.byType(Icon), findsOneComponent);
      expect(_gaps(), [16.0]);
    });

    testComponents('a style sizes the box and the gap', (tester) async {
      pumpWithTheme(
        tester,
        EmptyState(
          illustration: _picture(),
          title: const Text('No notes yet'),
        ).withStyle(
          const CoreEmptyStateStyle(
            illustrationWidth: 80,
            illustrationHeight: 60,
            illustrationTitleGapStyle: CoreGapStyle(size: 10),
          ),
        ),
      );

      expect(_sized('5.0rem', '3.75rem'), findsOneComponent);
      expect(_gaps(), [10.0]);
    });

    test('copyWith keeps the slot', () {
      final picture = _picture();
      final copy = EmptyState(
        title: const Text('a'),
        illustration: picture,
        showIllustration: false,
      ).copyWith(variant: CoreEmptyStateVariant.large);

      expect(copy.illustration, same(picture));
      expect(copy.showIllustration, isFalse);
    });
  });
}

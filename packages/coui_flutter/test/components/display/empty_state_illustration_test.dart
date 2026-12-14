// The illustration slot of `EmptyState` (#335): where it stands, how large it
// is, and that it takes the icon box's place without touching anything else.

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

const _pictureKey = ValueKey('picture');
const _titleKey = ValueKey('title');
const _hostKey = ValueKey('host');

/// A picture that states its own size, the way an image or an SVG does.
Widget _picture({double width = 400, double height = 300}) => SizedBox(
  key: _pictureKey,
  width: width,
  height: height,
);

Widget _host(Widget child, {double width = 800, double scaling = 1}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: Theme(
        data: ThemeData(scaling: scaling),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [KeyedSubtree(key: _hostKey, child: child)],
            ),
          ),
        ),
      ),
    );

EmptyState _state({
  CoreEmptyStateVariant variant = CoreEmptyStateVariant.normal,
  CoreEmptyStateTone tone = CoreEmptyStateTone.neutral,
  Widget? icon,
  bool showIcon = true,
  Widget? illustration,
  bool showIllustration = true,
  CoreEmptyStateStyle? style,
}) => EmptyState(
  variant: variant,
  tone: tone,
  icon: icon,
  showIcon: showIcon,
  illustration: illustration,
  showIllustration: showIllustration,
  title: const Text('No notes yet', key: _titleKey),
  emptyStateStyle: style,
);

/// The picture as painted, its fitting transform included.
Rect _drawn(WidgetTester tester) => tester.getRect(find.byKey(_pictureKey));

void main() {
  group('EmptyState illustration', () {
    for (final (variant, size, gap) in [
      (CoreEmptyStateVariant.normal, const Size(160, 120), 24.0),
      (CoreEmptyStateVariant.compact, const Size(120, 90), 16.0),
      (CoreEmptyStateVariant.large, const Size(200, 150), 24.0),
    ]) {
      testWidgets('${variant.name} fits it into $size, $gap over the title', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(_state(variant: variant, illustration: _picture())),
        );

        final picture = _drawn(tester);
        expect(picture.size, size);
        expect(picture.center.dx, 400);
        expect(
          tester.getRect(find.byKey(_titleKey)).top - picture.bottom,
          gap,
        );
      });
    }

    testWidgets('a picture of another ratio keeps it, centred', (tester) async {
      await tester.pumpWidget(
        _host(_state(illustration: _picture(width: 100, height: 100))),
      );

      final picture = _drawn(tester);
      expect(picture.size, const Size(120, 120));
      expect(picture.center.dx, 400);
    });

    testWidgets('it replaces the icon box, and nothing throws', (tester) async {
      await tester.pumpWidget(
        _host(
          _state(
            icon: const Icon(LucideIcons.inbox),
            illustration: _picture(),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byKey(_pictureKey), findsOneWidget);
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('showIllustration: false gives the place back to the icon', (
      tester,
    ) async {
      const icon = Icon(LucideIcons.inbox);
      await tester.pumpWidget(_host(_state(icon: icon)));
      final plain = tester.getSize(find.byKey(_hostKey));
      final plainTitle = tester.getRect(find.byKey(_titleKey));

      await tester.pumpWidget(
        _host(
          _state(
            icon: icon,
            illustration: _picture(),
            showIllustration: false,
          ),
        ),
      );

      expect(find.byKey(_pictureKey), findsNothing);
      expect(find.byType(Icon), findsOneWidget);
      expect(tester.getSize(find.byKey(_hostKey)), plain);
      expect(tester.getRect(find.byKey(_titleKey)), plainTitle);
    });

    testWidgets('no tone puts a colour or a box behind it', (tester) async {
      for (final tone in CoreEmptyStateTone.values) {
        await tester.pumpWidget(
          _host(_state(tone: tone, illustration: _picture())),
        );

        expect(find.byType(DecoratedBox), findsNothing, reason: tone.name);
        expect(
          find.ancestor(
            of: find.byKey(_pictureKey),
            matching: find.descendant(
              of: find.byType(EmptyState),
              matching: find.byType(IconTheme),
            ),
          ),
          findsNothing,
          reason: tone.name,
        );
      }
    });

    testWidgets('a failure still announces itself', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _state(tone: CoreEmptyStateTone.failure, illustration: _picture()),
        ),
      );

      expect(
        tester.getSemantics(find.byType(EmptyState)),
        isSemantics(isLiveRegion: true),
      );
      semantics.dispose();
    });

    testWidgets('a style sizes the box and the gap, and scaling reaches both', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          scaling: 2,
          _state(
            illustration: _picture(),
            style: const CoreEmptyStateStyle(
              illustrationWidth: 80,
              illustrationHeight: 60,
              illustrationTitleGapStyle: CoreGapStyle(size: 10),
            ),
          ),
        ),
      );

      final picture = _drawn(tester);
      expect(picture.size, const Size(160, 120));
      expect(
        tester.getRect(find.byKey(_titleKey)).top - picture.bottom,
        20,
      );
    });

    testWidgets('a narrow host shrinks the stack without an overflow', (
      tester,
    ) async {
      for (final (variant, width) in [
        (CoreEmptyStateVariant.normal, 380.0),
        (CoreEmptyStateVariant.compact, 260.0),
        (CoreEmptyStateVariant.large, 240.0),
      ]) {
        await tester.pumpWidget(
          _host(
            width: width,
            _state(variant: variant, illustration: _picture()),
          ),
        );

        expect(tester.takeException(), isNull, reason: variant.name);
        expect(_drawn(tester).right, lessThanOrEqualTo(width));
      }
    });

    test('copyWith and withStyle keep the slot', () {
      final picture = _picture();
      final copy = EmptyState(
        title: const Text('a'),
        illustration: picture,
        showIllustration: false,
      ).withStyle(const CoreEmptyStateStyle(minHeight: 0));

      expect(copy.illustration, same(picture));
      expect(copy.showIllustration, isFalse);
      expect(copy.copyWith(showIllustration: true).showIllustration, isTrue);
    });
  });
}

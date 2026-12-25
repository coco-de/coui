// Pins a CoachMark and its spotlight on the rendered widgets: the card's
// size, where the arrow lands and which way it points, long text and scaled
// text, dismissal, semantics, and which presses the dim lets through.

import 'dart:ui' as ui;

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;

const ValueKey<String> _kBoundary = ValueKey('boundary');

/// Bright enough that no card or scrim pixel is mistaken for it.
const _kPage = Color(0xFF00FF00);

material.Widget _app(
  material.Widget child, {
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  CoreComponentTheme? componentTheme,
}) => material.MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: Theme(
      data: ThemeData(coreComponentTheme: componentTheme),
      child: Directionality(
        textDirection: direction,
        child: RepaintBoundary(
          key: _kBoundary,
          child: ColoredBox(
            color: _kPage,
            child: Center(child: child),
          ),
        ),
      ),
    ),
  ),
);

/// The painted colour at [position] of the screen.
Future<Color> _pixel(WidgetTester tester, Offset position) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_kBoundary),
  );
  final (width, bytes) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    final result = (image.width, data!);
    image.dispose();
    return result;
  }))!;
  final at = (position.dy.floor() * width + position.dx.floor()) * 4;
  return Color.fromARGB(
    bytes.getUint8(at + 3),
    bytes.getUint8(at),
    bytes.getUint8(at + 1),
    bytes.getUint8(at + 2),
  );
}

void main() {
  group('CoachMark card', () {
    testWidgets('is 320 wide and stacks its texts 8 apart', (tester) async {
      await tester.pumpWidget(
        _app(
          const CoachMark(stepLabel: '1 of 3', title: 'Pick', description: 'd'),
        ),
      );
      final card = tester.getRect(find.byType(CoachMark));
      expect(card.width, 320);
      final label = tester.getRect(find.text('1 of 3'));
      final title = tester.getRect(find.text('Pick'));
      expect(label.topLeft, card.topLeft + const Offset(20, 18));
      expect(title.top, label.bottom + 8);
    });

    testWidgets('keeps the only action at the end, two at either end', (
      tester,
    ) async {
      const skip = SizedBox(key: ValueKey('skip'), width: 60, height: 30);
      const next = SizedBox(key: ValueKey('next'), width: 60, height: 30);
      await tester.pumpWidget(
        _app(const CoachMark(title: 't', trailingAction: next)),
      );
      final card = tester.getRect(find.byType(CoachMark));
      expect(
        tester.getRect(find.byKey(const ValueKey('next'))).right,
        card.right - 20,
      );

      await tester.pumpWidget(
        _app(
          const CoachMark(
            title: 't',
            leadingAction: skip,
            trailingAction: next,
          ),
        ),
      );
      expect(
        tester.getRect(find.byKey(const ValueKey('skip'))).left,
        card.left + 20,
      );
      expect(
        tester.getRect(find.byKey(const ValueKey('next'))).right,
        card.right - 20,
      );
    });

    testWidgets('grows with long and scaled text and wraps the actions', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            child: CoachMark(
              stepLabel: '1 of 3',
              title: 'A title that needs more than one line to fit',
              description: 'A description that keeps going. ' * 2,
              leadingAction: Button(
                variant: CoreButtonVariant.ghost,
                onPressed: () {},
                child: const Text('Skip the tour'),
              ),
              trailingAction: Button(
                onPressed: () {},
                child: const Text('Next step'),
              ),
            ),
          ),
          textScale: 1.6,
        ),
      );
      expect(tester.takeException(), isNull);
      final skip = tester.getRect(find.text('Skip the tour'));
      final next = tester.getRect(find.text('Next step'));
      expect(next.top, greaterThan(skip.bottom));
    });

    testWidgets('takes a narrower parent without overflowing', (tester) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 200,
            child: CoachMark(title: 'Pick a template', description: 'd ' * 60),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(CoachMark)).width, 200);
    });
  });

  group('CoachMark collapsed', () {
    const next = SizedBox(key: ValueKey('next'), width: 60, height: 30);

    CoachMark card({
      String title = 'Pick',
      bool expanded = false,
      CoreCoachMarkArrowSide side = CoreCoachMarkArrowSide.none,
      Widget trailing = next,
    }) => CoachMark(
      stepLabel: '1 of 3',
      title: title,
      description: 'Start here',
      leadingAction: const Text('Skip'),
      trailingAction: trailing,
      expanded: expanded,
      arrowSide: side,
    );

    for (final direction in TextDirection.values) {
      testWidgets('is one row in ${direction.name}', (tester) async {
        await tester.pumpWidget(_app(card(), direction: direction));
        final box = tester.getRect(find.byType(CoachMark));
        final label = tester.getRect(find.text('1 of 3'));
        final title = tester.getRect(find.text('Pick'));
        final action = tester.getRect(find.byKey(const ValueKey('next')));
        expect(box.width, 320);
        expect(title.top, label.bottom + 2);
        expect(action.center.dy, moreOrLessEquals(box.center.dy));
        if (direction == TextDirection.ltr) {
          expect((title.left, action.right), (box.left + 20, box.right - 20));
          expect(action.left, title.right + 12);
        } else {
          expect((title.right, action.left), (box.right - 20, box.left + 20));
          expect(title.left, action.right + 12);
        }
      });
    }

    testWidgets('leaves out the description and the leading action', (
      tester,
    ) async {
      await tester.pumpWidget(_app(card()));
      expect(find.text('Start here'), findsNothing);
      expect(find.text('Skip'), findsNothing);
      await tester.pumpWidget(_app(card(expanded: true)));
      expect(find.text('Start here'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
    });

    testWidgets('keeps the focus of the trailing action across the change', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      final action = Focus(focusNode: node, child: next);
      await tester.pumpWidget(_app(card(expanded: true, trailing: action)));
      node.requestFocus();
      await tester.pump();
      for (final expanded in [false, true]) {
        await tester.pumpWidget(
          _app(card(expanded: expanded, trailing: action)),
        );
        await tester.pump();
        expect(node.hasFocus, isTrue);
      }
    });

    testWidgets('wraps a long title at 1.3 text scale on a narrow line', (
      tester,
    ) async {
      const title = 'Unterrichtsvorbereitungsvorlage für die Klasse auswählen';
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 280,
            child: card(
              title: title,
              trailing: Button(
                size: CoreComponentSize.sm,
                onPressed: () {},
                child: const Text('Weiter'),
              ),
            ),
          ),
          textScale: 1.3,
        ),
      );
      expect(tester.takeException(), isNull);
      final text = tester.getRect(find.text(title));
      expect(text.height, greaterThan(40));
      expect(
        tester.getRect(find.byType(Button)).left,
        greaterThanOrEqualTo(text.right + 12),
      );
    });

    for (final side in CoreCoachMarkArrowSide.values) {
      testWidgets('keeps the ${side.name} arrow', (tester) async {
        await tester.pumpWidget(_app(card(side: side)));
        final panel = tester.getSize(find.byType(Popup));
        final box = tester.getSize(find.byType(CoachMark));
        final grown = Offset(
          box.width - panel.width,
          box.height - panel.height,
        );
        expect(grown, switch (side) {
          .none => Offset.zero,
          .top || .bottom => const Offset(0, 10),
          .start || .end => const Offset(10, 0),
        });
      });
    }

    testWidgets('its styles merge theme under widget, apart from the card', (
      tester,
    ) async {
      late ResolvedCoachMark open;
      late ResolvedCoachMark collapsed;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              const style = CoreCoachMarkStyle(
                collapsedTitleStyle: CoreTextStyle(fontSize: 19),
                collapsedActionGapStyle: CoreGapStyle(size: 30),
              );
              open = resolveCoachMark(context, coachMarkStyle: style);
              collapsed = resolveCoachMark(
                context,
                expanded: false,
                coachMarkStyle: style,
              );
              return const SizedBox();
            },
          ),
          componentTheme: const CoreComponentTheme(
            coachMark: CoreCoachMarkTheme(
              style: CoreCoachMarkStyle(
                titleStyle: CoreTextStyle(fontSize: 31),
                collapsedTitleStyle: CoreTextStyle(
                  fontSize: 11,
                  color: CoreColor.error,
                ),
                collapsedTextGapStyle: CoreGapStyle(size: 5),
              ),
            ),
          ),
        ),
      );
      final error = Theme.of(
        tester.element(find.byType(SizedBox).last),
      ).colorScheme.resolve(CoreColor.error).toValue();
      expect(open.titleTextStyle.fontSize, 31);
      expect((open.textGap, open.actionsLead), (8, 8));
      expect(collapsed.titleTextStyle.fontSize, 19);
      expect(collapsed.titleTextStyle.color, error);
      expect((collapsed.textGap, collapsed.actionsLead), (5, 30));
    });
  });

  group('CoachMark arrow', () {
    /// The tip's own pixel row or column is thin, so probe 4 in from it.
    Offset probe(Rect box, CoreCoachMarkArrowSide side, double at, bool rtl) {
      final startEdge = rtl ? box.right - 4 : box.left + 4;
      final endEdge = rtl ? box.left + 4 : box.right - 4;
      final along = rtl ? box.right - at : box.left + at;
      return switch (side) {
        .none => box.center,
        .top => Offset(along, box.top + 4),
        .bottom => Offset(along, box.bottom - 4),
        .start => Offset(startEdge, box.top + at),
        .end => Offset(endEdge, box.top + at),
      };
    }

    for (final direction in TextDirection.values) {
      for (final side in CoreCoachMarkArrowSide.values.skip(1)) {
        testWidgets('${side.name} in ${direction.name}', (tester) async {
          await tester.pumpWidget(
            _app(
              CoachMark(
                title: 'Pick a template',
                description: 'Start here.\n\n\n\n\n',
                arrowSide: side,
                arrowOffset: 40,
              ),
              direction: direction,
            ),
          );
          final box = tester.getRect(find.byType(CoachMark));
          expect(box.width, side.isHorizontalEdge ? 320 : 330);

          final rtl = direction == TextDirection.rtl;
          final surface = Theme.of(
            tester.element(find.byType(Popup)),
          ).colorScheme.resolve(CoreColor.surfaceBright).toValue();
          expect(await _pixel(tester, probe(box, side, 40, rtl)), surface);
          // Nothing but the page (or the soft shadow) 40 further along.
          expect(
            await _pixel(tester, probe(box, side, 80, rtl)),
            isNot(surface),
          );
        });
      }
    }
  });

  group('CoachMark dismissal and semantics', () {
    testWidgets('Escape inside the card dismisses, outside it does not', (
      tester,
    ) async {
      var dismissed = 0;
      final inside = FocusNode();
      final outside = FocusNode();
      addTearDown(inside.dispose);
      addTearDown(outside.dispose);
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              Focus(focusNode: outside, child: const SizedBox(height: 10)),
              CoachMark(
                title: 't',
                onDismiss: () => dismissed++,
                trailingAction: Focus(
                  focusNode: inside,
                  child: const SizedBox(width: 10, height: 10),
                ),
              ),
            ],
          ),
        ),
      );
      outside.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(dismissed, 0);

      inside.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(dismissed, 1);
    });

    testWidgets('is a dialog named by its title, with a dismiss action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var dismissed = 0;
      await tester.pumpWidget(
        _app(CoachMark(title: 'Pick', onDismiss: () => dismissed++)),
      );
      final node = tester.getSemantics(find.byType(CoachMark));
      expect(node.role, ui.SemanticsRole.dialog);
      expect(node.label, 'Pick');
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.dismiss),
        isTrue,
      );
      tester.semantics.performAction(
        find.semantics.byAction(SemanticsAction.dismiss),
        SemanticsAction.dismiss,
      );
      expect(dismissed, 1);
      handle.dispose();
    });

    for (final (expanded, order) in [
      (true, ['1 of 3\nPick\nStart here', 'Skip', 'Next']),
      (false, ['1 of 3\nPick', 'Next']),
    ]) {
      testWidgets('reads the texts, then each action (expanded: $expanded)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            CoachMark(
              stepLabel: '1 of 3',
              title: 'Pick',
              description: 'Start here',
              expanded: expanded,
              leadingAction: Button(
                onPressed: () {},
                child: const Text('Skip'),
              ),
              trailingAction: Button(
                onPressed: () {},
                child: const Text('Next'),
              ),
            ),
          ),
        );
        final root = tester.getSemantics(find.byType(CoachMark));
        expect(root.role, ui.SemanticsRole.dialog);
        expect(root.label, 'Pick');
        final read = <String>[];
        void visit(SemanticsNode node) {
          for (final child in node.debugListChildrenInOrder(
            DebugSemanticsDumpOrder.traversalOrder,
          )) {
            if (child.label.isNotEmpty) read.add(child.label);
            visit(child);
          }
        }

        visit(root);
        expect(read, order);
        handle.dispose();
      });
    }
  });

  group('CoachMarkSpotlight', () {
    const target = Rect.fromLTWH(100, 100, 80, 40);

    Future<List<String>> pumpLayer(
      WidgetTester tester, {
      Rect? rect = target,
      bool targetEnabled = true,
    }) async {
      final log = <String>[];
      await tester.pumpWidget(
        _app(
          Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => log.add('page'),
                ),
              ),
              Positioned.fill(
                child: CoachMarkSpotlight(
                  target: rect,
                  targetEnabled: targetEnabled,
                  onBarrierPressed: () => log.add('barrier'),
                ),
              ),
            ],
          ),
        ),
      );
      return log;
    }

    testWidgets('lets a press on the target through and keeps the rest', (
      tester,
    ) async {
      final log = await pumpLayer(tester);
      await tester.tapAt(target.center);
      await tester.tapAt(const Offset(300, 300));
      expect(log, ['page', 'barrier']);
    });

    testWidgets('swallows the target too when it is not enabled', (
      tester,
    ) async {
      final log = await pumpLayer(tester, targetEnabled: false);
      await tester.tapAt(target.center);
      expect(log, ['barrier']);
    });

    testWidgets('swallows everything without a target', (tester) async {
      final log = await pumpLayer(tester, rect: null);
      await tester.tapAt(target.center);
      expect(log, ['barrier']);
    });

    testWidgets('leaves the target clear, rings it and dims the rest', (
      tester,
    ) async {
      await pumpLayer(tester);
      final ring = Theme.of(
        tester.element(find.byType(CoachMarkSpotlight)),
      ).colorScheme.resolve(CoreColor.primary).toValue();
      expect(await _pixel(tester, target.center), _kPage);
      expect(await _pixel(tester, const Offset(140, 99)), ring);
      final dim = await _pixel(tester, const Offset(300, 300));
      expect(dim, isNot(_kPage));
      expect(dim.g, lessThan(1));
    });

    testWidgets('a target partly off the layer paints nothing outside it', (
      tester,
    ) async {
      await pumpLayer(tester, rect: const Rect.fromLTWH(-20, 100, 80, 40));
      expect(tester.takeException(), isNull);
      expect(await _pixel(tester, const Offset(10, 120)), _kPage);
    });

    testWidgets('the page stays readable only while the target is enabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      Future<void> pump({required bool enabled}) => tester.pumpWidget(
        _app(
          Stack(
            children: [
              const Text('Save'),
              Positioned.fill(
                child: CoachMarkSpotlight(
                  target: target,
                  targetEnabled: enabled,
                ),
              ),
            ],
          ),
        ),
      );
      await pump(enabled: true);
      expect(find.semantics.byLabel('Save'), findsOne);
      await pump(enabled: false);
      expect(find.semantics.byLabel('Save'), findsNothing);
      handle.dispose();
    });
  });

  testWidgets('theme styles sit between the defaults and the widget', (
    tester,
  ) async {
    late ResolvedCoachMark card;
    late ResolvedCoachMarkSpotlight layer;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            card = resolveCoachMark(
              context,
              coachMarkStyle: const CoreCoachMarkStyle(arrowDepth: 6),
            );
            layer = resolveCoachMarkSpotlight(context);
            return const SizedBox();
          },
        ),
        componentTheme: const CoreComponentTheme(
          coachMark: CoreCoachMarkTheme(
            style: CoreCoachMarkStyle(arrowWidth: 30, arrowDepth: 15),
            spotlightStyle: CoreCoachMarkSpotlightStyle(ringWidth: 5),
          ),
        ),
      ),
    );
    expect((card.arrowWidth, card.arrowDepth), (30, 6));
    expect(layer.ringWidth, 5);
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
}

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _kTriggerKey = ValueKey('trigger');
const ValueKey<String> _kPanelKey = ValueKey('panel');

/// Longer than the panel's open animation.
const Duration _kPastOpenAnimation = Duration(seconds: 1);

/// A manually opened popover whose trigger sits [top] below the top edge, so
/// a test can move the trigger while the panel is open. [follow] null leaves
/// the parameter out, so the widget's own default is the one that runs.
Widget _app({
  required PopoverController controller,
  required ValueNotifier<double> top,
  bool? follow,
  String label = 'A',
  VoidCallback? onClose,
}) {
  final popover = Popover(
    controller: controller,
    openTrigger: CorePopoverTrigger.manual,
    onClose: onClose,
    trigger: const SizedBox(key: _kTriggerKey, width: 100, height: 40),
    content: SizedBox(
      key: _kPanelKey,
      width: 120,
      height: 60,
      child: Text(label),
    ),
  );

  return CoUIApp(
    theme: ThemeData.fromCore(CoreThemePresets.light),
    home: ValueListenableBuilder<double>(
      valueListenable: top,
      builder: (_, value, _) => Padding(
        padding: EdgeInsets.only(top: value),
        child: Align(
          alignment: Alignment.topCenter,
          child: follow == null ? popover : popover.copyWith(follow: follow),
        ),
      ),
    ),
  );
}

/// Opens the panel and lets its open animation finish without waiting for
/// the frames to stop — a following panel never stops them.
Future<void> _open(WidgetTester tester, PopoverController controller) async {
  controller.show();
  await tester.pump();
  await tester.pump(_kPastOpenAnimation);
}

/// Moves the trigger and gives a following panel the frame it needs to
/// measure the new place: the trigger is laid out in the first frame and the
/// follow tick reads it at the start of the second.
Future<void> _moveTrigger(
  WidgetTester tester,
  ValueNotifier<double> top,
  double by,
) async {
  top.value += by;
  await tester.pump();
  await tester.pump();
}

void main() {
  group('Popover.follow', () {
    late PopoverController controller;
    late ValueNotifier<double> top;

    setUp(() {
      controller = PopoverController();
      top = ValueNotifier(100);
    });

    tearDown(() {
      controller.dispose();
      top.dispose();
    });

    test('defaults to true and copyWith keeps a stated value', () {
      const popover = Popover(
        trigger: SizedBox.shrink(),
        content: SizedBox.shrink(),
      );

      expect(popover.follow, isTrue);
      expect(popover.copyWith(follow: false).copyWith().follow, isFalse);
    });

    testWidgets('false lets pumpAndSettle finish with the panel open', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(controller: controller, top: top, follow: false),
      );

      controller.show();
      // Would throw a timeout if the panel kept scheduling frames.
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
      expect(find.byKey(_kPanelKey), findsOneWidget);
      expect(tester.binding.hasScheduledFrame, isFalse);

      controller.close();
      await tester.pumpAndSettle();
      expect(find.byKey(_kPanelKey), findsNothing);
    });

    testWidgets('by default the open panel keeps scheduling frames', (
      tester,
    ) async {
      await tester.pumpWidget(_app(controller: controller, top: top));

      await _open(tester, controller);

      expect(find.byKey(_kPanelKey), findsOneWidget);
      expect(
        tester.binding.hasScheduledFrame,
        isTrue,
        reason: 'the follow ticker measures the trigger on every frame',
      );

      // Closing stops the ticker with the panel.
      controller.close();
      await tester.pumpAndSettle();
      expect(find.byKey(_kPanelKey), findsNothing);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('by default the panel moves with a trigger that moves while '
        'it is open', (tester) async {
      await tester.pumpWidget(_app(controller: controller, top: top));
      await _open(tester, controller);
      final trigger = tester.getRect(find.byKey(_kTriggerKey));
      final panel = tester.getRect(find.byKey(_kPanelKey));

      await _moveTrigger(tester, top, 50);

      expect(tester.getRect(find.byKey(_kTriggerKey)).top, trigger.top + 50);
      expect(
        tester.getRect(find.byKey(_kPanelKey)),
        panel.shift(const Offset(0, 50)),
      );

      controller.close();
      await tester.pumpAndSettle();
    });

    testWidgets('false places the panel once, where it opened', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(controller: controller, top: top, follow: false),
      );
      controller.show();
      await tester.pumpAndSettle();
      final panel = tester.getRect(find.byKey(_kPanelKey));
      final trigger = tester.getRect(find.byKey(_kTriggerKey));

      // The same place the default puts it.
      expect(panel.top, greaterThanOrEqualTo(trigger.bottom));

      await _moveTrigger(tester, top, 50);
      await tester.pumpAndSettle();

      expect(tester.getRect(find.byKey(_kTriggerKey)).top, trigger.top + 50);
      expect(tester.getRect(find.byKey(_kPanelKey)), panel);

      controller.close();
      await tester.pumpAndSettle();
    });

    testWidgets('false places the panel where the default does', (
      tester,
    ) async {
      await tester.pumpWidget(_app(controller: controller, top: top));
      await _open(tester, controller);
      final following = tester.getRect(find.byKey(_kPanelKey));
      controller.close();
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _app(controller: controller, top: top, follow: false),
      );
      controller.show();
      await tester.pumpAndSettle();

      expect(tester.getRect(find.byKey(_kPanelKey)), following);

      controller.close();
      await tester.pumpAndSettle();
    });

    testWidgets('rebuilding the open popover with the same follow keeps the '
        'panel working', (tester) async {
      var closed = 0;
      await tester.pumpWidget(
        _app(
          controller: controller,
          top: top,
          follow: false,
          onClose: () => closed++,
        ),
      );
      controller.show();
      await tester.pumpAndSettle();
      final panel = tester.getRect(find.byKey(_kPanelKey));

      await tester.pumpWidget(
        _app(
          controller: controller,
          top: top,
          follow: false,
          label: 'B',
          onClose: () => closed++,
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('A'), findsNothing);
      expect(tester.getRect(find.byKey(_kPanelKey)), panel);
      expect(tester.binding.hasScheduledFrame, isFalse);

      controller.close();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isFalse);
      expect(find.byKey(_kPanelKey), findsNothing);
      expect(closed, 1);
    });

    testWidgets('a change made while the panel is open applies the next '
        'time it opens', (tester) async {
      await tester.pumpWidget(
        _app(controller: controller, top: top, follow: false),
      );
      controller.show();
      await tester.pumpAndSettle();
      final panel = tester.getRect(find.byKey(_kPanelKey));

      await tester.pumpWidget(_app(controller: controller, top: top));
      await _moveTrigger(tester, top, 50);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(_kPanelKey)), panel);

      controller.close();
      await tester.pumpAndSettle();
      await _open(tester, controller);
      final reopened = tester.getRect(find.byKey(_kPanelKey));
      await _moveTrigger(tester, top, 50);

      expect(
        tester.getRect(find.byKey(_kPanelKey)),
        reopened.shift(const Offset(0, 50)),
      );

      controller.close();
      await tester.pumpAndSettle();
    });
  });
}

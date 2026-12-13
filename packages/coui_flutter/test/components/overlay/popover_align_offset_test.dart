import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

const ValueKey<String> _kTriggerKey = ValueKey('trigger');

/// Longer than the panel's open animation.
const Duration _kPastOpenAnimation = Duration(seconds: 1);

/// The offset a popover keeps along its trigger's edge (#277):
/// `CorePopoverStyle.alignOffset`, across the axis `placementOffset` runs on.
Future<ResolvedPopover> _resolve(
  WidgetTester tester, {
  CorePopoverStyle? popoverStyle,
  CorePopoverStyle? themeStyle,
  double scaling = 1,
}) async {
  late ResolvedPopover resolved;
  await tester.pumpWidget(
    CoUIApp(
      theme: ThemeData.fromCore(
        CoreThemePresets.light,
        coreComponentTheme: themeStyle == null
            ? null
            : CoreComponentTheme(popover: CorePopoverTheme(style: themeStyle)),
      ).copyWith(scaling: () => scaling),
      home: Builder(
        builder: (context) {
          resolved = resolvePopover(context, popoverStyle: popoverStyle);

          return const SizedBox.shrink();
        },
      ),
    ),
  );

  return resolved;
}

/// Opens a [placement] popover on a 100×40 trigger whose top-left corner sits
/// at (300, 200) and returns the trigger's box and the panel's.
Future<({Rect trigger, Rect panel})> _open(
  WidgetTester tester, {
  required CorePopoverPlacement placement,
  CorePopoverStyle? popoverStyle,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  final controller = PopoverController();
  addTearDown(controller.dispose);

  await tester.pumpWidget(
    CoUIApp(
      theme: ThemeData.fromCore(CoreThemePresets.light),
      builder: (context, child) =>
          Directionality(textDirection: textDirection, child: child!),
      // Physical insets and alignment, so the trigger sits at the same place
      // in either direction.
      home: Padding(
        padding: const EdgeInsets.only(left: 300, top: 200),
        child: Align(
          alignment: Alignment.topLeft,
          child: Popover(
            controller: controller,
            openTrigger: CorePopoverTrigger.manual,
            placement: placement,
            popoverStyle: popoverStyle,
            trigger: const SizedBox(key: _kTriggerKey, width: 100, height: 40),
            content: const SizedBox(width: 120, height: 60),
          ),
        ),
      ),
    ),
  );

  // The panel follows its trigger frame by frame, so the frames never stop:
  // pump past the open animation instead of waiting for them to settle.
  controller.show();
  await tester.pump();
  await tester.pump(_kPastOpenAnimation);

  return (
    trigger: tester.getRect(find.byKey(_kTriggerKey)),
    panel: tester.getRect(find.byType(Popup)),
  );
}

void main() {
  group('resolvePopover alignOffset', () {
    testWidgets('defaults to 0', (tester) async {
      final resolved = await _resolve(tester);

      expect(resolved.alignOffset, CorePopoverStyle.defaultAlignOffset);
      expect(resolved.alignOffset, 0);
    });

    testWidgets('the theme sets it and the instance wins over the theme', (
      tester,
    ) async {
      final themed = await _resolve(
        tester,
        themeStyle: const CorePopoverStyle(alignOffset: -12),
      );
      expect(themed.alignOffset, -12);

      final instance = await _resolve(
        tester,
        themeStyle: const CorePopoverStyle(alignOffset: -12),
        popoverStyle: const CorePopoverStyle(alignOffset: 6),
      );
      expect(instance.alignOffset, 6);
    });

    testWidgets('scales with the theme, as placementOffset does', (
      tester,
    ) async {
      final resolved = await _resolve(
        tester,
        popoverStyle: const CorePopoverStyle(
          placementOffset: 8,
          alignOffset: -12,
        ),
        scaling: 2,
      );

      expect(resolved.alignOffset, -24);
      expect(resolved.placementOffset, 16);
    });
  });

  group('Popover alignOffset', () {
    testWidgets('by default a bottomStart panel starts at the trigger edge', (
      tester,
    ) async {
      final rects = await _open(tester, placement: .bottomStart);

      expect(rects.panel.left, rects.trigger.left);
      expect(
        rects.panel.top,
        rects.trigger.bottom + CorePopoverStyle.defaultPlacementOffset,
      );
    });

    testWidgets('bottomStart with -12 starts the panel 12 before the trigger '
        'edge, the gap unchanged', (tester) async {
      final rects = await _open(
        tester,
        placement: .bottomStart,
        popoverStyle: const CorePopoverStyle(
          placementOffset: 8,
          alignOffset: -12,
        ),
      );

      expect(rects.panel.left, rects.trigger.left - 12);
      expect(rects.panel.top, rects.trigger.bottom + 8);
    });

    testWidgets('a positive value moves a top panel right', (tester) async {
      final rects = await _open(
        tester,
        placement: .topEnd,
        popoverStyle: const CorePopoverStyle(alignOffset: 10),
      );

      expect(rects.panel.right, rects.trigger.right + 10);
      expect(
        rects.panel.bottom,
        rects.trigger.top - CorePopoverStyle.defaultPlacementOffset,
      );
    });

    testWidgets('a left or right placement takes it vertically', (
      tester,
    ) async {
      final rects = await _open(
        tester,
        placement: .rightStart,
        popoverStyle: const CorePopoverStyle(alignOffset: 10),
      );

      expect(rects.panel.top, rects.trigger.top + 10);
      expect(
        rects.panel.left,
        rects.trigger.right + CorePopoverStyle.defaultPlacementOffset,
      );
    });

    testWidgets('a right-to-left direction places the panel as on the screen '
        'the placement is: the offset is not mirrored', (tester) async {
      const style = CorePopoverStyle(placementOffset: 8, alignOffset: -12);
      final ltr = await _open(
        tester,
        placement: .bottomStart,
        popoverStyle: style,
      );
      final rtl = await _open(
        tester,
        placement: .bottomStart,
        popoverStyle: style,
        textDirection: TextDirection.rtl,
      );

      expect(
        Directionality.of(tester.element(find.byType(Popup))),
        TextDirection.rtl,
        reason: 'the panel is laid out right to left',
      );
      expect(rtl.trigger, ltr.trigger);
      expect(rtl.panel, ltr.panel);
      expect(rtl.panel.left, rtl.trigger.left - 12);
    });
  });
}

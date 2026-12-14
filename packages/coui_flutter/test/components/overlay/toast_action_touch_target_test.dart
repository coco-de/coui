import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

// The pointer floor a style states for a toast's action (#273). An `xs`
// action draws 24 high in a 48-high panel, so the band above and below it is
// room the action does not reach on its own.

Widget _app(Widget toast, {ThemeData? theme}) => CoUIApp(
  theme: theme ?? const ThemeData(),
  home: Center(child: toast),
);

Toast _toast({
  required VoidCallback onPressed,
  CoreToastStyle? toastStyle,
  VoidCallback? onDismiss,
}) => Toast(
  message: 'Saved',
  toastStyle: toastStyle,
  onDismiss: onDismiss,
  action: Button(
    size: CoreComponentSize.xs,
    variant: CoreButtonVariant.plain,
    onPressed: onPressed,
    child: const Text('Undo'),
  ),
);

Finder _action() =>
    find.ancestor(of: find.text('Undo'), matching: find.byType(Button));

Finder _touchTarget() => find.descendant(
  of: find.byType(Toast),
  matching: find.byType(TouchTarget),
);

void main() {
  group('Toast action touch target', () {
    testWidgets('states 44 by default — the band beside the action is live', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(_app(_toast(onPressed: () => presses++)));
      await tester.pumpAndSettle();

      final action = tester.getRect(_action());
      await tester.tapAt(Offset(action.center.dx, action.top - 4));
      expect(presses, 1);
      expect(
        CoreToastStyle.defaultActionTouchTargetSize,
        CoreA11ySize.minTouchTarget,
      );
    });

    testWidgets('it reaches past a narrow action on the inline axis too', (
      tester,
    ) async {
      // A one-letter `xs` action is narrower than the target, and the boxes
      // around it are only as wide as it is.
      var presses = 0;
      await tester.pumpWidget(
        _app(
          Toast(
            message: 'Saved',
            action: Button(
              size: CoreComponentSize.xs,
              variant: CoreButtonVariant.plain,
              onPressed: () => presses++,
              child: const Text('U'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final action = tester.getRect(
        find.ancestor(of: find.text('U'), matching: find.byType(Button)),
      );
      final reach = (CoreA11ySize.minTouchTarget - action.width) / 2;
      expect(reach, greaterThan(2), reason: 'premise: narrower than 44');
      await tester.tapAt(Offset(action.right + reach - 1, action.center.dy));
      expect(presses, 1);
    });

    testWidgets('a stated 0 leaves the padding beside the action dead', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _app(
          _toast(
            onPressed: () => presses++,
            toastStyle: const CoreToastStyle(actionTouchTargetSize: 0),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final action = tester.getRect(_action());
      final beside = Offset(action.center.dx, action.top - 4);
      expect(
        tester.getRect(find.byType(Toast)).contains(beside),
        isTrue,
        reason: 'the press lands on the panel',
      );

      await tester.tapAt(beside);
      expect(presses, 0);
      expect(_touchTarget(), findsNothing);
    });

    testWidgets(
      'a floor of 48 takes a press in the padding beside the action',
      (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          _app(
            _toast(
              onPressed: () => presses++,
              toastStyle: const CoreToastStyle(
                actionTouchTargetSize: CoreA11ySize.touchTarget,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final action = tester.getRect(_action());
        // 24 drawn, 48 accepted: 12 of reach above and below.
        await tester.tapAt(Offset(action.center.dx, action.top - 4));
        await tester.tapAt(Offset(action.center.dx, action.bottom + 10));
        expect(presses, 2);

        // Past the floor the padding is still the panel's.
        await tester.tapAt(Offset(action.center.dx, action.top - 13));
        expect(presses, 2);
      },
    );

    testWidgets('draws and lays out exactly as without one', (tester) async {
      await tester.pumpWidget(_app(_toast(onPressed: () {})));
      await tester.pumpAndSettle();
      final action = tester.getRect(_action());
      final panel = tester.getRect(find.byType(Toast));
      final label = tester.getRect(find.text('Undo'));

      await tester.pumpWidget(
        _app(
          _toast(
            onPressed: () {},
            toastStyle: const CoreToastStyle(
              actionTouchTargetSize: CoreA11ySize.touchTarget,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getRect(_action()), action);
      expect(tester.getRect(find.byType(Toast)), panel);
      expect(tester.getRect(find.text('Undo')), label);
    });

    testWidgets('stops at the panel edge', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _app(
          _toast(
            onPressed: () => presses++,
            toastStyle: const CoreToastStyle(actionTouchTargetSize: 64),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final action = tester.getRect(_action());
      final panel = tester.getRect(find.byType(Toast));
      // 64 reaches 20 above a 24-high action that sits 14 inside the panel.
      expect(action.top - 20, lessThan(panel.top));

      await tester.tapAt(Offset(action.center.dx, panel.top - 2));
      expect(presses, 0, reason: 'outside the panel');
      await tester.tapAt(Offset(action.center.dx, panel.top + 2));
      expect(presses, 1, reason: 'inside the panel, inside the floor');
    });

    testWidgets('the dismiss button keeps its own area where the two meet', (
      tester,
    ) async {
      var presses = 0;
      var dismissed = false;
      // Wide enough that the action's reach covers the dismiss button.
      const floor = 120.0;
      await tester.pumpWidget(
        _app(
          _toast(
            onPressed: () => presses++,
            onDismiss: () => dismissed = true,
            toastStyle: const CoreToastStyle(actionTouchTargetSize: floor),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final close = find.byWidgetPredicate(
        (widget) => widget is Icon && widget.icon == LucideIcons.x,
      );
      final reach = Rect.fromCenter(
        center: tester.getRect(_action()).center,
        width: floor,
        height: floor,
      );
      expect(
        reach.contains(tester.getCenter(close)),
        isTrue,
        reason: 'the floor reaches over the dismiss button',
      );

      await tester.tap(close);
      expect(dismissed, isTrue);
      expect(presses, 0);
    });

    testWidgets('reaches an action that is not a Button too', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _app(
          Toast(
            message: 'Saved',
            toastStyle: const CoreToastStyle(
              actionTouchTargetSize: CoreA11ySize.touchTarget,
            ),
            action: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => presses++,
              child: const SizedBox.square(dimension: 24),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final action = tester.getRect(
        find.descendant(
          of: find.byType(TouchTarget),
          matching: find.byType(SizedBox),
        ),
      );
      await tester.tapAt(Offset(action.center.dx, action.top - 4));
      expect(presses, 1);
    });

    testWidgets('the theme scaling multiplies the floor', (tester) async {
      await tester.pumpWidget(
        _app(
          _toast(
            onPressed: () {},
            toastStyle: const CoreToastStyle(
              actionTouchTargetSize: CoreA11ySize.touchTarget,
            ),
          ),
          theme: const ThemeData(scaling: 1.25),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.widget<TouchTarget>(_touchTarget()).minimum, 60);
    });
  });

  group('resolveToast actionTouchTargetSize', () {
    Future<ResolvedToast> resolveUnder(
      WidgetTester tester, {
      ThemeData theme = const ThemeData(),
      CoreToastStyle? toastStyle,
    }) async {
      late ResolvedToast resolved;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              resolved = resolveToast(
                context,
                variant: CoreToastVariant.defaultVariant,
                dismissible: false,
                toastStyle: toastStyle,
              );

              return const SizedBox.shrink();
            },
          ),
          theme: theme,
        ),
      );

      return resolved;
    }

    testWidgets('is 44 when nothing states one', (tester) async {
      expect(
        (await resolveUnder(tester)).actionTouchTargetSize,
        CoreA11ySize.minTouchTarget,
      );
    });

    testWidgets('reads the theme style, scaled', (tester) async {
      final resolved = await resolveUnder(
        tester,
        theme: const ThemeData(
          scaling: 1.25,
          coreComponentTheme: CoreComponentTheme(
            toast: CoreToastTheme(
              style: CoreToastStyle(
                actionTouchTargetSize: CoreA11ySize.touchTarget,
              ),
            ),
          ),
        ),
      );

      expect(resolved.actionTouchTargetSize, 60);
    });

    testWidgets('the instance style wins over the theme', (tester) async {
      final resolved = await resolveUnder(
        tester,
        theme: const ThemeData(
          coreComponentTheme: CoreComponentTheme(
            toast: CoreToastTheme(
              style: CoreToastStyle(
                actionTouchTargetSize: CoreA11ySize.touchTarget,
              ),
            ),
          ),
        ),
        toastStyle: const CoreToastStyle(actionTouchTargetSize: 0),
      );

      expect(resolved.actionTouchTargetSize, 0);
    });
  });
}

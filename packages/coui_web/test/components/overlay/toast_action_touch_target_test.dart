import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/jaspr_test.dart';

import '../../helpers/pump_with_theme.dart';

// The pointer floor a style states for a toast's action (#273) — the twin of
// the Flutter `TouchTarget` around the action. The kit's global rule grows
// the marked element's `::after` to the floor its custom property states,
// so the marker has to sit on the action's own root: the element that takes
// the click.

const _kMarker = 'coui-touch-target';
const _kVar = '--coui-touch-target';

/// The action's root `<button>` — the only one when nothing dismisses.
DomComponent _actionRoot() => find
    .tag('button')
    .evaluate()
    .map((element) => element.component as DomComponent)
    .single;

Button _undo({String? classes, Styles? css}) => Button(
  size: CoreComponentSize.xs,
  variant: CoreButtonVariant.plain,
  onPressed: () {},
  classes: classes,
  css: css,
  child: const Component.text('Undo'),
);

void main() {
  group('Toast action touch target', () {
    testComponents('states 44 by default', (tester) async {
      pumpWithTheme(tester, Toast(message: 'Saved', action: _undo()));

      final root = _actionRoot();
      expect(root.classes!.split(' '), contains(_kMarker));
      expect(root.styles!.properties[_kVar], '2.75rem');
    });

    testComponents('a stated 0 leaves the action untouched', (tester) async {
      pumpWithTheme(
        tester,
        Toast(
          message: 'Saved',
          toastStyle: const CoreToastStyle(actionTouchTargetSize: 0),
          action: _undo(),
        ),
      );

      final root = _actionRoot();
      expect((root.classes ?? '').split(' '), isNot(contains(_kMarker)));
      expect(root.styles?.properties ?? const {}, isNot(contains(_kVar)));
    });

    testComponents('a floor marks the action root and states it in rem', (
      tester,
    ) async {
      pumpWithTheme(
        tester,
        Toast(
          message: 'Saved',
          toastStyle: const CoreToastStyle(
            actionTouchTargetSize: CoreA11ySize.touchTarget,
          ),
          action: _undo(),
        ),
      );

      final root = _actionRoot();
      expect(root.classes!.split(' '), contains(_kMarker));
      expect(root.styles!.properties[_kVar], '3.0rem');
    });

    testComponents('the action keeps its own classes, and its own floor wins', (
      tester,
    ) async {
      pumpWithTheme(
        tester,
        Toast(
          message: 'Saved',
          toastStyle: const CoreToastStyle(
            actionTouchTargetSize: CoreA11ySize.touchTarget,
          ),
          action: _undo(
            classes: 'undo-action',
            css: const Styles(raw: {_kVar: '4rem'}),
          ),
        ),
      );

      final root = _actionRoot();
      expect(root.classes!.split(' '), containsAll(['undo-action', _kMarker]));
      expect(root.styles!.properties[_kVar], '4rem');
    });

    testComponents('a theme floor reaches the action', (tester) async {
      tester.pumpComponent(
        Theme(
          data: ThemeData.coui.copyWith(
            coreComponentTheme: const CoreComponentTheme(
              toast: CoreToastTheme(
                style: CoreToastStyle(
                  actionTouchTargetSize: CoreA11ySize.touchTarget,
                ),
              ),
            ),
          ),
          child: Toast(message: 'Saved', action: _undo()),
        ),
      );

      expect(_actionRoot().classes!.split(' '), contains(_kMarker));
    });

    testComponents('an action that is not a CoUI component passes through', (
      tester,
    ) async {
      pumpWithTheme(
        tester,
        Toast(
          message: 'Saved',
          toastStyle: const CoreToastStyle(
            actionTouchTargetSize: CoreA11ySize.touchTarget,
          ),
          action: const Component.text('UNDO'),
        ),
      );

      expect(find.text('UNDO'), findsOneComponent);
    });
  });
}

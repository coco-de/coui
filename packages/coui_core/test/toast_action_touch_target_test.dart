// Tests for CoreToastStyle.actionTouchTargetSize (#273) — the pointer floor
// a style states for a toast's action.

import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

void main() {
  group('CoreToastStyle.actionTouchTargetSize', () {
    test('the default is the smallest comfortable target', () {
      expect(CoreToastStyle.defaultActionTouchTargetSize, 44);
      expect(const CoreToastStyle().actionTouchTargetSize, isNull);
    });

    test('merge — the right-most non-null wins', () {
      const theme = CoreToastStyle(
        actionTouchTargetSize: CoreA11ySize.touchTarget,
      );

      expect(
        theme.merge(const CoreToastStyle()).actionTouchTargetSize,
        CoreA11ySize.touchTarget,
      );
      expect(
        theme
            .merge(const CoreToastStyle(actionTouchTargetSize: 0))
            .actionTouchTargetSize,
        0,
      );
      expect(
        const CoreToastStyle().merge(theme).actionTouchTargetSize,
        CoreA11ySize.touchTarget,
      );
    });

    test('copyWith overrides it and keeps it otherwise', () {
      const style = CoreToastStyle(actionTouchTargetSize: 48);

      expect(
        style.copyWith(actionTouchTargetSize: 56).actionTouchTargetSize,
        56,
      );
      expect(style.copyWith(minHeight: 40).actionTouchTargetSize, 48);
    });

    test('takes part in equality and the hash', () {
      const a = CoreToastStyle(actionTouchTargetSize: 48);
      const b = CoreToastStyle(actionTouchTargetSize: 48);
      const c = CoreToastStyle(actionTouchTargetSize: 56);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
      expect(a, isNot(const CoreToastStyle()));
    });
  });

  group('CoreToastStyle.actionPadding', () {
    const tight = CoreToastStyle(
      actionPadding: CoreEdgeInsets.symmetric(vertical: 4),
    );

    test('the default keeps an sm action inside a one-line toast', () {
      // The label line (20) in the text's block padding, against the `sm`
      // row (32) in the action's: the same 48, so an action joining a
      // one-line toast does not change its height.
      const label = 20;
      const panel = CoreToastStyle.defaultPanelPadding;
      const action = CoreToastStyle.defaultActionPadding;

      expect(
        CoreControlSize.heightSm + action.top + action.bottom,
        label + panel.top + panel.bottom,
      );
      expect(action.left, 0);
      expect(action.right, 0);
    });

    test('merge, copyWith, equality and the hash carry it', () {
      expect(tight.merge(const CoreToastStyle()), tight);
      expect(
        const CoreToastStyle().merge(tight).actionPadding,
        tight.actionPadding,
      );
      expect(tight.copyWith(minHeight: 40).actionPadding, tight.actionPadding);
      expect(
        const CoreToastStyle()
            .copyWith(actionPadding: tight.actionPadding)
            .hashCode,
        tight.hashCode,
      );
      expect(tight, isNot(const CoreToastStyle()));
    });
  });

  test('only the plain action carries a colour cue of its own', () {
    // Every other variant is drawn in the opposite brightness and answers
    // hover with its own states; a wash or a colour stated for all of them
    // would be laid over those.
    expect(CoreToastStyle.defaultActionButtonStyle.stateLayer, isNull);
    expect(CoreToastStyle.defaultActionButtonStyle.foregroundColor, isNull);
    expect(
      CoreToastStyle.defaultPlainActionButtonStyle.stateLayer,
      CoreStateLayer.subtle,
    );
  });
}

// Tests for CoreToastStyle.actionTouchTargetSize (#273) — the pointer floor
// a style states for a toast's action.

import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

void main() {
  group('CoreToastStyle.actionTouchTargetSize', () {
    test('the default states no floor', () {
      expect(CoreToastStyle.defaultActionTouchTargetSize, 0);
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
}

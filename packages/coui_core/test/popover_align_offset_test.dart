// Tests for CorePopoverStyle.alignOffset (#277) — the offset a style states
// along the trigger's edge, across the placement axis.

import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

void main() {
  group('CorePopoverStyle.alignOffset', () {
    test('the default moves nothing', () {
      expect(CorePopoverStyle.defaultAlignOffset, 0);
      expect(const CorePopoverStyle().alignOffset, isNull);
    });

    test('merge — the right-most non-null wins', () {
      const theme = CorePopoverStyle(alignOffset: -12);

      expect(theme.merge(const CorePopoverStyle()).alignOffset, -12);
      expect(
        theme.merge(const CorePopoverStyle(alignOffset: 0)).alignOffset,
        0,
      );
      expect(const CorePopoverStyle().merge(theme).alignOffset, -12);
    });

    test('merge keeps it apart from placementOffset', () {
      final merged = const CorePopoverStyle(
        placementOffset: 8,
      ).merge(const CorePopoverStyle(alignOffset: -12));

      expect(merged.placementOffset, 8);
      expect(merged.alignOffset, -12);
    });

    test('copyWith overrides it and keeps it otherwise', () {
      const style = CorePopoverStyle(alignOffset: -12);

      expect(style.copyWith(alignOffset: 6).alignOffset, 6);
      expect(style.copyWith(placementOffset: 8).alignOffset, -12);
    });

    test('takes part in equality and the hash', () {
      const a = CorePopoverStyle(alignOffset: -12);
      const b = CorePopoverStyle(alignOffset: -12);
      const c = CorePopoverStyle(alignOffset: 12);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
      expect(a, isNot(const CorePopoverStyle()));
    });
  });
}

import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

void main() {
  group('CoreSortableStyle.itemTouchTargetSize', () {
    test('is unset by default, and falls back to the WCAG floor', () {
      expect(const CoreSortableStyle().itemTouchTargetSize, isNull);
      expect(
        CoreSortableStyle.defaultItemTouchTargetSize,
        CoreTouchTarget.minimum,
      );
      // A row at the default minimum height is past the floor already, so
      // the default reaches out around no row a list draws by default.
      expect(
        CoreSortableStyle.defaultItemMinHeight,
        greaterThan(CoreSortableStyle.defaultItemTouchTargetSize),
      );
    });

    test('takes part in == and hashCode', () {
      const base = CoreSortableStyle(itemMinHeight: 12);
      const reaching = CoreSortableStyle(
        itemMinHeight: 12,
        itemTouchTargetSize: 48,
      );

      expect(base == reaching, isFalse);
      expect(base.hashCode == reaching.hashCode, isFalse);
      expect(
        reaching,
        const CoreSortableStyle(itemMinHeight: 12, itemTouchTargetSize: 48),
      );
      expect(
        reaching.hashCode,
        const CoreSortableStyle(
          itemMinHeight: 12,
          itemTouchTargetSize: 48,
        ).hashCode,
      );
      // Not the same field as the drawn height.
      expect(
        const CoreSortableStyle(itemTouchTargetSize: 48) ==
            const CoreSortableStyle(itemMinHeight: 48),
        isFalse,
      );
    });

    test('merges like the other fields — the other style wins when set', () {
      const base = CoreSortableStyle(
        itemMinHeight: 12,
        itemTouchTargetSize: 48,
      );

      expect(
        base
            .merge(const CoreSortableStyle(itemTouchTargetSize: 32))
            .itemTouchTargetSize,
        32,
      );
      // Unset in the other style: this one's stays.
      final kept = base.merge(const CoreSortableStyle(itemMinHeight: 20));
      expect(kept.itemTouchTargetSize, 48);
      expect(kept.itemMinHeight, 20);
      expect(
        const CoreSortableStyle().merge(base).itemTouchTargetSize,
        48,
      );
      expect(base.merge(null), same(base));
    });

    test('copyWith replaces it and keeps it otherwise', () {
      const base = CoreSortableStyle(itemTouchTargetSize: 48);

      expect(base.copyWith().itemTouchTargetSize, 48);
      expect(base.copyWith(itemTouchTargetSize: 32).itemTouchTargetSize, 32);
      expect(base.copyWith(itemMinHeight: 12).itemTouchTargetSize, 48);
      expect(base.copyWith(itemTouchTargetSize: 32).itemMinHeight, isNull);
    });

    test('a theme carries it', () {
      const theme = CoreSortableTheme(
        style: CoreSortableStyle(itemTouchTargetSize: 48),
      );

      expect(theme.style?.itemTouchTargetSize, 48);
      expect(
        theme,
        isNot(
          const CoreSortableTheme(
            style: CoreSortableStyle(itemTouchTargetSize: 32),
          ),
        ),
      );
      expect(
        const CoreComponentTheme(sortable: theme).sortable?.style,
        const CoreSortableStyle(itemTouchTargetSize: 48),
      );
    });
  });
}

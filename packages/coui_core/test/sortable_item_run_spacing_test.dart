import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

void main() {
  group('CoreSortableStyle.itemRunSpacing', () {
    test('is unset by default, and falls back to the item spacing', () {
      expect(const CoreSortableStyle().itemRunSpacing, isNull);
      // A grid that states none keeps its rows as far apart as its items.
      expect(
        CoreSortableStyle.defaultItemRunSpacing(
          CoreSortableStyle.defaultItemSpacing,
        ),
        CoreSortableStyle.defaultItemSpacing,
      );
      expect(CoreSortableStyle.defaultItemRunSpacing(28), 28);
    });

    test('takes part in == and hashCode', () {
      const base = CoreSortableStyle(itemSpacing: 28);
      const spaced = CoreSortableStyle(itemSpacing: 28, itemRunSpacing: 24);

      expect(base == spaced, isFalse);
      expect(base.hashCode == spaced.hashCode, isFalse);
      expect(
        spaced,
        const CoreSortableStyle(itemSpacing: 28, itemRunSpacing: 24),
      );
      expect(
        spaced.hashCode,
        const CoreSortableStyle(itemSpacing: 28, itemRunSpacing: 24).hashCode,
      );
      // Not the same field as the item spacing.
      expect(
        const CoreSortableStyle(itemRunSpacing: 24) ==
            const CoreSortableStyle(itemSpacing: 24),
        isFalse,
      );
    });

    test('merges like the other fields — the other style wins when set', () {
      const base = CoreSortableStyle(itemSpacing: 28, itemRunSpacing: 24);

      expect(
        base.merge(const CoreSortableStyle(itemRunSpacing: 12)).itemRunSpacing,
        12,
      );
      // Unset in the other style: this one's stays.
      final kept = base.merge(const CoreSortableStyle(itemSpacing: 4));
      expect(kept.itemRunSpacing, 24);
      expect(kept.itemSpacing, 4);
      expect(
        const CoreSortableStyle().merge(base).itemRunSpacing,
        24,
      );
      expect(base.merge(null), same(base));
    });

    test('copyWith replaces it and keeps it otherwise', () {
      const base = CoreSortableStyle(itemRunSpacing: 24);

      expect(base.copyWith().itemRunSpacing, 24);
      expect(base.copyWith(itemRunSpacing: 16).itemRunSpacing, 16);
      expect(base.copyWith(itemSpacing: 4).itemRunSpacing, 24);
      expect(base.copyWith(itemRunSpacing: 16).itemSpacing, isNull);
    });

    test('a theme carries it', () {
      const theme = CoreSortableTheme(
        style: CoreSortableStyle(itemRunSpacing: 24),
      );

      expect(theme.style?.itemRunSpacing, 24);
      expect(
        theme,
        isNot(
          const CoreSortableTheme(
            style: CoreSortableStyle(itemRunSpacing: 16),
          ),
        ),
      );
      expect(
        const CoreComponentTheme(sortable: theme).sortable?.style,
        const CoreSortableStyle(itemRunSpacing: 24),
      );
    });
  });
}

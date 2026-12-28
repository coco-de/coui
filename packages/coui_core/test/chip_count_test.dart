// The plain count a chip draws after its label ("전체" then "851").
//
// What Core owns is the table both platforms read: the count's role on every
// size row, its colour in each state, and the name a reader hears.
import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

void main() {
  test('each size states the count in its label role — 12 / 13 / 14', () {
    const roles = {
      CoreChipSize.sm: (CoreTextStyles.labelSmall, 12.0),
      CoreChipSize.md: (CoreTextStyles.labelMedium, 13.0),
      CoreChipSize.lg: (CoreTextStyles.labelLarge, 14.0),
    };
    for (final MapEntry(key: size, value: (role, px)) in roles.entries) {
      final row = CoreChipStyle.defaultsBySize[size]!;
      expect(row.countStyle!.token, role, reason: size.name);
      expect(row.countStyle!.token, row.labelStyle!.token, reason: size.name);
      expect(row.countStyle!.fontWeight, isNull, reason: size.name);
      expect(CoreTypography.coui.resolve(row.countStyle!).fontSize, px);
    }
  });

  test('a resting count is subtle on outlined and one step darker on the '
      'grey fill, whatever the colour', () {
    for (final row in CoreChipStyle.defaultsByColor.values) {
      expect(
        row.unselectedCountFg,
        const CoreColor.token(CoreColors.onSurfaceSubtle),
      );
      expect(
        row.filledUnselectedCountFg,
        const CoreColor.token(CoreColors.onSurfaceVariant),
      );
      // On outlined the count never shares the label's ink.
      expect(row.unselectedCountFg, isNot(row.lowUnselectedFg));
    }
  });

  test('without a resting colour the count is a share of the label, and the '
      'label itself when disabled', () {
    const label = CoreColor.token(CoreColors.onPrimary);
    CoreColor pick({required bool enabled}) => CoreChipStyle.countColorFor(
      labelColor: label,
      restingColor: null,
      enabled: enabled,
      selectedOpacity: CoreChipStyle.defaultSelectedCountOpacity,
    );
    expect(pick(enabled: true).token, CoreColors.onPrimary);
    expect(pick(enabled: true).opacity, 0.75);
    expect(pick(enabled: false), label);
  });

  test('countStyle and selectedCountOpacity merge, copy and compare', () {
    const base = CoreChipStyle(
      countStyle: CoreTextStyle.token(CoreTextStyles.labelSmall),
      selectedCountOpacity: 0.5,
    );
    const ink = CoreColor.token(CoreColors.error);
    final merged = base.merge(
      const CoreChipStyle(countStyle: CoreTextStyle(color: ink)),
    );
    expect(merged.countStyle!.token, CoreTextStyles.labelSmall);
    expect(merged.countStyle!.color, ink);
    expect(merged.selectedCountOpacity, 0.5);
    expect(base.copyWith(selectedCountOpacity: 0.6), isNot(base));
    expect(merged, isNot(base));
    expect(merged.hashCode, isNot(base.hashCode));
  });

  test('a reader hears the key, the label, then the count', () {
    expect(
      CoreChipContract.accessibleName(
        prefixLabel: '필터',
        label: '전체',
        count: '851',
      ),
      '필터 전체 851',
    );
    expect(CoreChipContract.accessibleName(label: '전체'), '전체');
  });
}

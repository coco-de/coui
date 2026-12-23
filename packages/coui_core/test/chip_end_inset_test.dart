import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

/// #422: what sits at the end of a chip decides the end inset. The numbers
/// are written out, so the ladder and its reader cannot move together.
void main() {
  double? inset(
    CoreChipSize size, {
    CoreChipStyle overrides = const CoreChipStyle(),
    bool trailing = false,
    bool close = false,
  }) => CoreChipStyle.endInsetFor(
    size,
    overrides: overrides,
    hasTrailing: trailing,
    hasClose: close,
  );

  const sizes = CoreChipSize.values;

  test('the size rows state 4 / 8 / 8 after a close button', () {
    expect([for (final s in sizes) inset(s, close: true)], [4, 8, 8]);
  });

  test('the size rows state 8 / 10 / 12 after trailing content', () {
    expect([for (final s in sizes) inset(s, trailing: true)], [8, 10, 12]);
  });

  test('the close button is last, so it answers when both are drawn', () {
    expect(
      [for (final s in sizes) inset(s, trailing: true, close: true)],
      [4, 8, 8],
    );
  });

  test('a chip with nothing at its end keeps its padding', () {
    expect([for (final s in sizes) inset(s)], [null, null, null]);
  });

  test('a stated padding means both sides; a stated inset still wins', () {
    const padding = CoreEdgeInsets.symmetric(horizontal: CoreSpace.space10);
    expect(
      inset(
        CoreChipSize.lg,
        overrides: const CoreChipStyle(padding: padding),
        close: true,
      ),
      isNull,
    );
    expect(
      inset(
        CoreChipSize.lg,
        overrides: const CoreChipStyle(
          padding: padding,
          closeInset: CoreSpace.space2,
        ),
        close: true,
      ),
      2,
    );
  });

  test('ChipInput states its own padding, so its badge keeps both sides', () {
    expect(
      inset(
        CoreChipInputStyle.chipSize,
        overrides: CoreChipInputStyle.defaultChipStyle,
        close: true,
      ),
      isNull,
    );
  });

  test('the gap before the end parts is 4, and follows a stated gap', () {
    double? gap(CoreChipSize s, [CoreChipStyle o = const CoreChipStyle()]) =>
        CoreChipStyle.trailingGapFor(s, overrides: o).size;

    expect([for (final s in sizes) gap(s)], [4, 4, 4]);
    const wide = CoreChipStyle(
      iconLabelGapStyle: CoreGapStyle(size: CoreSpace.space12),
    );
    expect(gap(CoreChipSize.lg, wide), 12);
    expect(
      gap(
        CoreChipSize.lg,
        wide.copyWith(
          trailingGapStyle: const CoreGapStyle(size: CoreSpace.space2),
        ),
      ),
      2,
    );
  });
}

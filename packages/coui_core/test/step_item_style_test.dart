// Tests for CoreStepItemStyle — the row's defaults, the status rows, and
// the nested merge / copyWith / equality contract the resolvers rely on.

import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

const CoreColor _kSuccess = CoreColor.success;
const CoreColor _kPrimary = CoreColor.primary;
const CoreColor _kOutline = CoreColor.outline;
const CoreColor _kError = CoreColor.error;
const CoreColor _kOnSurface = CoreColor.onSurface;
const CoreColor _kOnSurfaceVariant = CoreColor.onSurfaceVariant;
const CoreColor _kOnSurfaceSubtle = CoreColor.onSurfaceSubtle;
const CoreColor _kOnErrorContainer = CoreColor.onErrorContainer;

void main() {
  group('CoreStepItemStyle defaults', () {
    test('a 32 row, 6 above and below, 10 between glyph and title', () {
      expect(CoreStepItemStyle.defaultMinHeight, 32);
      expect(
        CoreStepItemStyle.defaultPadding,
        const CoreEdgeInsets.symmetric(vertical: CoreSpace.space6),
      );
      expect(CoreStepItemStyle.defaultIconTitleGapStyle.size, 10);
      expect(CoreStepItemStyle.defaultTitleTrailingGapStyle.size, 10);
    });

    test('a 16 glyph, a labelLarge title and a labelSmall note', () {
      expect(CoreStepItemStyle.defaultIconStyle.size, 16);
      expect(
        CoreStepItemStyle.defaultTitleStyle.token,
        CoreTextStyles.labelLarge,
      );
      expect(
        CoreStepItemStyle.defaultTrailingStyle.token,
        CoreTextStyles.labelSmall,
      );
    });

    test('one line of the title role and its padding fit the row', () {
      final role = CoreTypography.coui.labelLarge;
      final line = role.fontSize! * role.lineHeight!;
      const padding = CoreStepItemStyle.defaultPadding;
      expect(
        padding.top + line + padding.bottom,
        lessThanOrEqualTo(CoreStepItemStyle.defaultMinHeight),
      );
    });

    test('the default status is todo', () {
      expect(CoreStepStatus.defaultStatus, CoreStepStatus.todo);
    });
  });

  group('CoreStepItemStyle.defaultsByStatus', () {
    test('every status has a row', () {
      expect(
        CoreStepItemStyle.defaultsByStatus.keys,
        unorderedEquals(CoreStepStatus.values),
      );
    });

    test('each row states the glyph, title and note colours', () {
      const rows = CoreStepItemStyle.defaultsByStatus;
      ({CoreColor? icon, CoreColor? title, CoreColor? note}) inks(
        CoreStepStatus s,
      ) => (
        icon: rows[s]!.iconStyle?.color,
        title: rows[s]!.titleStyle?.color,
        note: rows[s]!.trailingStyle?.color,
      );

      expect(
        inks(CoreStepStatus.done),
        (icon: _kSuccess, title: _kOnSurface, note: _kOnSurfaceSubtle),
      );
      expect(
        inks(CoreStepStatus.current),
        (icon: _kPrimary, title: _kOnSurface, note: _kOnSurfaceSubtle),
      );
      expect(
        inks(CoreStepStatus.todo),
        // The not-yet-reached glyph is content, not a border: it reads the
        // content token, so a preset that bends the outline does not move it.
        (
          icon: _kOnSurfaceSubtle,
          title: _kOnSurfaceVariant,
          note: _kOnSurfaceSubtle,
        ),
      );
      expect(
        inks(CoreStepStatus.failed),
        (icon: _kError, title: _kOnSurface, note: _kOnErrorContainer),
      );
    });

    test('a status row over the defaults keeps the role and the size', () {
      final row = CoreStepItemStyle.defaultsByStatus[CoreStepStatus.failed]!;
      final title = CoreStepItemStyle.defaultTitleStyle.merge(row.titleStyle);
      final icon = CoreStepItemStyle.defaultIconStyle.merge(row.iconStyle);
      expect(title.token, CoreTextStyles.labelLarge);
      expect(title.color, _kOnSurface);
      expect(icon.size, 16);
      expect(icon.color, _kError);
    });
  });

  group('CoreStepItemStyle.merge', () {
    test('null other returns this', () {
      const a = CoreStepItemStyle(minHeight: 40);
      expect(identical(a.merge(null), a), isTrue);
    });

    test('scalars: right side wins, nulls keep the receiver', () {
      const base = CoreStepItemStyle(
        minHeight: 32,
        padding: CoreEdgeInsets.all(CoreSpace.space4),
      );
      const other = CoreStepItemStyle(minHeight: 40);
      final merged = base.merge(other);
      expect(merged.minHeight, 40);
      expect(merged.padding, const CoreEdgeInsets.all(CoreSpace.space4));
    });

    test('nested slots merge field by field', () {
      const base = CoreStepItemStyle(
        iconStyle: CoreIconStyle(size: 20),
        titleStyle: CoreTextStyle.token(CoreTextStyles.labelLarge),
        iconTitleGapStyle: CoreGapStyle(size: 8),
      );
      const other = CoreStepItemStyle(
        iconStyle: CoreIconStyle(color: _kError),
        titleStyle: CoreTextStyle(color: _kError),
        iconTitleGapStyle: CoreGapStyle(color: _kError),
      );
      final merged = base.merge(other);
      expect(merged.iconStyle?.size, 20);
      expect(merged.iconStyle?.color, _kError);
      expect(merged.titleStyle?.token, CoreTextStyles.labelLarge);
      expect(merged.titleStyle?.color, _kError);
      expect(merged.iconTitleGapStyle?.size, 8);
      expect(merged.iconTitleGapStyle?.color, _kError);
    });
  });

  group('CoreStepItemStyle copyWith / equality', () {
    const full = CoreStepItemStyle(
      minHeight: 40,
      padding: CoreEdgeInsets.all(CoreSpace.space4),
      iconTitleGapStyle: CoreGapStyle(size: 8),
      titleTrailingGapStyle: CoreGapStyle(size: 12),
      iconStyle: CoreIconStyle(size: 20),
      titleStyle: CoreTextStyle(color: _kError),
      trailingStyle: CoreTextStyle(color: _kOutline),
    );

    test('copyWith on an empty style rebuilds every field', () {
      expect(
        const CoreStepItemStyle().copyWith(
          minHeight: full.minHeight,
          padding: full.padding,
          iconTitleGapStyle: full.iconTitleGapStyle,
          titleTrailingGapStyle: full.titleTrailingGapStyle,
          iconStyle: full.iconStyle,
          titleStyle: full.titleStyle,
          trailingStyle: full.trailingStyle,
        ),
        equals(full),
      );
    });

    test('every field takes part in equality and hashCode', () {
      final variants = [
        full.copyWith(minHeight: 48),
        full.copyWith(padding: const CoreEdgeInsets.all(CoreSpace.space8)),
        full.copyWith(iconTitleGapStyle: const CoreGapStyle(size: 4)),
        full.copyWith(titleTrailingGapStyle: const CoreGapStyle(size: 4)),
        full.copyWith(iconStyle: const CoreIconStyle(size: 24)),
        full.copyWith(titleStyle: const CoreTextStyle(color: _kSuccess)),
        full.copyWith(trailingStyle: const CoreTextStyle(color: _kSuccess)),
      ];
      for (final v in variants) {
        expect(v, isNot(equals(full)));
        expect(v.hashCode, isNot(full.hashCode));
      }
    });
  });

  group('CoreStepItemTheme', () {
    test('equal status maps compare and hash alike', () {
      const a = CoreStepItemTheme(
        statusStyles: {
          CoreStepStatus.failed: CoreStepItemStyle(
            iconStyle: CoreIconStyle(color: _kPrimary),
          ),
        },
      );
      const b = CoreStepItemTheme(
        statusStyles: {
          CoreStepStatus.failed: CoreStepItemStyle(
            iconStyle: CoreIconStyle(color: _kPrimary),
          ),
        },
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(const CoreStepItemTheme())));
    });

    test('CoreComponentTheme carries the stepItem slot', () {
      const stepItem = CoreStepItemTheme(
        style: CoreStepItemStyle(minHeight: 40),
      );
      const a = CoreComponentTheme(stepItem: stepItem);
      expect(a.stepItem, stepItem);
      expect(a, isNot(equals(const CoreComponentTheme())));
      expect(const CoreComponentTheme().mergeWith(a).stepItem, stepItem);
      expect(const CoreComponentTheme().copyWith(stepItem: stepItem), a);
    });
  });

  group('CoreStepItemStyle.defaultsFor', () {
    test('a bare row keeps the geometry it always had', () {
      for (final status in CoreStepStatus.values) {
        final row = CoreStepItemStyle.defaultsFor(
          variant: CoreStepItemVariant.row,
          status: status,
        );
        expect(row.minHeight, 32);
        expect(row.padding, CoreStepItemStyle.defaultPadding);
        expect(row.iconTitleGapStyle!.size, 10);
        expect(row.containerStyle, isNull);
      }
      expect(CoreStepItemVariant.defaultVariant, CoreStepItemVariant.row);
    });

    test('a card states its insets, gap and box', () {
      final card = CoreStepItemStyle.defaultsFor(
        variant: CoreStepItemVariant.card,
        status: CoreStepStatus.todo,
      );
      expect(
        card.padding,
        const CoreEdgeInsets.symmetric(vertical: 12, horizontal: 16),
      );
      expect(card.iconTitleGapStyle!.size, 12);
      expect(
        card.containerStyle!.borderRadius,
        const CoreBorderRadius.all(12),
      );
      expect(card.containerStyle!.borderWidth, 1);
    });

    test('only the current card is tinted', () {
      CoreOutlinedContainerStyle box(CoreStepStatus status) =>
          CoreStepItemStyle.defaultsFor(
            variant: CoreStepItemVariant.card,
            status: status,
          ).containerStyle!;

      expect(
        box(CoreStepStatus.current).backgroundColor,
        CoreColor.primaryContainer,
      );
      expect(box(CoreStepStatus.current).borderColor, CoreColor.primary);
      for (final status in [
        CoreStepStatus.done,
        CoreStepStatus.todo,
        CoreStepStatus.failed,
      ]) {
        expect(box(status).backgroundColor, CoreColor.surface);
        expect(box(status).borderColor, CoreColor.outlineVariant);
      }
    });

    test('the circle is filled in the status colour', () {
      CoreStepItemStyle of(CoreStepStatus status) =>
          CoreStepItemStyle.defaultsFor(
            variant: CoreStepItemVariant.row,
            status: status,
          );
      final fills = {
        for (final status in CoreStepStatus.values)
          status: of(status).indicatorStyle!.backgroundColor,
      };
      expect(fills, {
        CoreStepStatus.done: CoreColor.success,
        CoreStepStatus.current: CoreColor.primary,
        CoreStepStatus.todo: CoreColor.surfaceContainerHigh,
        CoreStepStatus.failed: CoreColor.error,
      });
      expect(of(CoreStepStatus.todo).indicatorStyle!.width, 28);
      expect(of(CoreStepStatus.done).indicatorIconStyle!.size, 16);
    });
  });

  test('the checklist fields take part in merge, equality and hashCode', () {
    const empty = CoreStepItemStyle();
    final variants = [
      empty.copyWith(titleDescriptionGapStyle: const CoreGapStyle(size: 1)),
      empty.copyWith(descriptionStyle: const CoreTextStyle(fontSize: 1)),
      empty.copyWith(
        containerStyle: const CoreOutlinedContainerStyle(borderWidth: 1),
      ),
      empty.copyWith(
        indicatorStyle: const CoreOutlinedContainerStyle(width: 1),
      ),
      empty.copyWith(indicatorLabelStyle: const CoreTextStyle(fontSize: 1)),
      empty.copyWith(indicatorIconStyle: const CoreIconStyle(size: 1)),
    ];
    expect({empty, ...variants}, hasLength(variants.length + 1));
    for (final variant in variants) {
      expect(variant.copyWith().hashCode, variant.hashCode);
      expect(empty.merge(variant), variant);
    }
  });

  test('theme variantStyles take part in equality', () {
    const theme = CoreStepItemTheme(
      variantStyles: {
        CoreStepItemVariant.card: CoreStepItemStyle(minHeight: 60),
      },
    );
    expect(theme, isNot(const CoreStepItemTheme()));
    expect(
      theme.hashCode,
      // ignore: prefer_const_constructors, a second instance is the point.
      CoreStepItemTheme(
        // ignore: prefer_const_literals_to_create_immutables, same reason.
        variantStyles: {
          CoreStepItemVariant.card: const CoreStepItemStyle(minHeight: 60),
        },
      ).hashCode,
    );
  });
}

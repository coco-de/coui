// Tests for the CoachMark contracts — the defaults, the merge / copyWith /
// equality the resolvers rely on, and where an arrow lands on its edge.

import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

void main() {
  group('CoreCoachMarkStyle', () {
    test('states the card and arrow geometry', () {
      const panel = CoreCoachMarkStyle.defaultPanelStyle;
      expect(panel.borderRadius, const CoreBorderRadius.all(14));
      expect(
        panel.padding,
        const CoreEdgeInsets.symmetric(vertical: 18, horizontal: 20),
      );
      expect(panel.spacing, 8);
      expect((panel.minWidth, panel.maxWidth), (320, 320));
      expect(panel.boxShadow!.single.opacity, 0.18);
      expect(CoreCoachMarkStyle.defaultArrowWidth, 20);
      expect(CoreCoachMarkStyle.defaultArrowDepth, 10);
    });

    test('states the collapsed row', () {
      const title = CoreCoachMarkStyle.defaultCollapsedTitleStyle;
      expect(title.token, CoreTextStyles.labelLarge);
      expect(title.color, CoreColor.onSurface);
      expect(CoreCoachMarkStyle.defaultCollapsedTextGapStyle.size, 2);
      expect(CoreCoachMarkStyle.defaultCollapsedActionGapStyle.size, 12);
    });

    test('merge keeps what the patch does not state, slot by slot', () {
      const base = CoreCoachMarkStyle(
        panelStyle: CorePopupStyle(spacing: 4, borderWidth: 1),
        titleStyle: CoreTextStyle(fontSize: 20),
        arrowWidth: 30,
      );
      final merged = base.merge(
        const CoreCoachMarkStyle(
          panelStyle: CorePopupStyle(spacing: 12),
          titleStyle: CoreTextStyle(color: CoreColor.error),
          arrowDepth: 6,
        ),
      );

      expect(merged.panelStyle!.spacing, 12);
      expect(merged.panelStyle!.borderWidth, 1);
      expect(merged.titleStyle!.fontSize, 20);
      expect(merged.titleStyle!.color, CoreColor.error);
      expect((merged.arrowWidth, merged.arrowDepth), (30, 6));
      expect(base.merge(null), same(base));
    });

    test('every field takes part in copyWith, equality and hashCode', () {
      const empty = CoreCoachMarkStyle();
      final variants = [
        empty.copyWith(panelStyle: const CorePopupStyle(spacing: 1)),
        empty.copyWith(stepLabelStyle: const CoreTextStyle(fontSize: 1)),
        empty.copyWith(titleStyle: const CoreTextStyle(fontSize: 1)),
        empty.copyWith(descriptionStyle: const CoreTextStyle(fontSize: 1)),
        empty.copyWith(actionsPadding: const CoreEdgeInsets.all(1)),
        empty.copyWith(actionsGapStyle: const CoreGapStyle(size: 1)),
        empty.copyWith(collapsedTitleStyle: const CoreTextStyle(fontSize: 1)),
        empty.copyWith(collapsedTextGapStyle: const CoreGapStyle(size: 1)),
        empty.copyWith(collapsedActionGapStyle: const CoreGapStyle(size: 1)),
        empty.copyWith(arrowWidth: 1),
        empty.copyWith(arrowDepth: 1),
      ];
      expect({empty, ...variants}, hasLength(variants.length + 1));
      for (final variant in variants) {
        expect(variant.copyWith(), variant);
        expect(variant.copyWith().hashCode, variant.hashCode);
        expect(empty.merge(variant), variant);
      }
    });
  });

  group('CoreCoachMarkSpotlightStyle', () {
    test('dims as strongly as a Dialog, with a primary ring', () {
      expect(
        CoreCoachMarkSpotlightStyle.defaultBarrierOpacity,
        CoreDialogStyle.defaultBarrierOpacity,
      );
      expect(CoreCoachMarkSpotlightStyle.defaultRingColor, CoreColor.primary);
      expect(CoreCoachMarkSpotlightStyle.defaultRingWidth, 2);
    });

    test('every field takes part in copyWith, equality and hashCode', () {
      const empty = CoreCoachMarkSpotlightStyle();
      final variants = [
        empty.copyWith(barrierColor: CoreColor.error),
        empty.copyWith(barrierOpacity: 0.5),
        empty.copyWith(targetPadding: 1),
        empty.copyWith(borderRadius: const CoreBorderRadius.all(1)),
        empty.copyWith(ringColor: CoreColor.error),
        empty.copyWith(ringWidth: 1),
      ];
      expect({empty, ...variants}, hasLength(variants.length + 1));
      for (final variant in variants) {
        expect(variant.copyWith().hashCode, variant.hashCode);
        expect(empty.merge(variant), variant);
      }
    });
  });

  test('CoreCoachMarkTheme and its slot compare by value', () {
    const theme = CoreCoachMarkTheme(
      style: CoreCoachMarkStyle(arrowWidth: 30),
      spotlightStyle: CoreCoachMarkSpotlightStyle(ringWidth: 4),
    );
    expect(
      theme,
      const CoreCoachMarkTheme(
        style: CoreCoachMarkStyle(arrowWidth: 30),
        spotlightStyle: CoreCoachMarkSpotlightStyle(ringWidth: 4),
      ),
    );
    expect(theme, isNot(const CoreCoachMarkTheme()));
    expect(
      const CoreComponentTheme(coachMark: theme),
      isNot(const CoreComponentTheme()),
    );
    expect(
      const CoreComponentTheme().copyWith(coachMark: theme).coachMark,
      theme,
    );
  });

  group('CoreCoachMarkArrowSide.arrowCenter', () {
    double center(double? offset, {double edge = 320}) =>
        CoreCoachMarkArrowSide.arrowCenter(
          edgeLength: edge,
          arrowWidth: 20,
          cornerRadius: 14,
          offset: offset,
        );

    test('is the middle without an offset', () => expect(center(null), 160));

    test('is the offset while it fits', () => expect(center(60), 60));

    test('stops where the corners start', () {
      expect(center(0), 24);
      expect(center(999), 296);
    });

    test('is the middle on an edge too short to hold the arrow', () {
      expect(center(0, edge: 40), 20);
    });
  });
}

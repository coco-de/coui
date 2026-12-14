// `warningSolid` / `onWarningSolid` — the warning face that carries text.
//
// `warning` is a mark on the page and has to be dark to show on white; a
// face that dark reads brown. These pin what splitting the two must keep:
// the light face is the amber pair, `warning` itself does not move, the other
// three modes paint what they painted, and a palette that says nothing about
// the new pair keeps its own warning colours.
import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

void main() {
  final coui = CouiColorPresets.source;
  final ramp = CouiColorPresets.palette.warning;

  test('the light face is the 400 / 1000 pair, and the mark stays at 600', () {
    final light = coui.light().resolved(.light);
    expect(light.warningSolid.argb, ramp.s400.argb);
    expect(light.onWarningSolid.argb, ramp.s1000.argb);
    expect(light.warning.argb, ramp.s600.argb);
  });

  test('dark and both high-contrast modes paint the warning pair', () {
    for (final s in [
      coui.dark().resolved(.dark),
      coui.highContrastLight().resolved(.light),
      coui.highContrastDark().resolved(.dark),
    ]) {
      expect(s.warningSolid.argb, s.warning.argb);
      expect(s.onWarningSolid.argb, s.onWarning.argb);
    }
  });

  test('the pair reads: 4.5:1, and 7:1 in high contrast', () {
    double ratio(ResolvedColorScheme s) =>
        CoreContrast.ratio(s.onWarningSolid, s.warningSolid);

    expect(ratio(coui.light().resolved(.light)), greaterThanOrEqualTo(4.5));
    expect(ratio(coui.dark().resolved(.dark)), greaterThanOrEqualTo(4.5));
    expect(
      ratio(coui.highContrastLight().resolved(.light)),
      greaterThanOrEqualTo(7),
    );
    expect(
      ratio(coui.highContrastDark().resolved(.dark)),
      greaterThanOrEqualTo(7),
    );
  });

  group('a palette that states no solid pair', () {
    const face = CoreColor(0xFF8A5A00);
    const ink = CoreColor(0xFFFFF8E1);
    // Every slot but the six roots and `onWarning` is left out.
    final authored = CoreColorScheme(
      primary: const CoreColor(0xFF111111),
      secondary: const CoreColor(0xFF222222),
      error: const CoreColor(0xFF990000),
      success: const CoreColor(0xFF006600),
      warning: face,
      info: const CoreColor(0xFF000099),
      onWarning: ink,
    );

    test('resolves to its own warning pair, not to the default amber', () {
      final s = authored.resolved(.light);
      expect(s.warningSolid.argb, face.argb);
      expect(s.onWarningSolid.argb, ink.argb);
    });

    test('answers the same through the tokens, unresolved', () {
      expect(CoreColors.warningSolid.read(authored)!.argb, face.argb);
      expect(CoreColors.onWarningSolid.read(authored)!.argb, ink.argb);
    });

    test('a stated face without its text takes the default text', () {
      final s = authored
          .copyWith(warningSolid: const CoreColor(0xFFFFC107))
          .resolved(.light);
      expect(s.onWarningSolid.argb, ramp.s1000.argb);
      expect(
        CoreColors.onWarningSolid.read(
          authored.copyWith(warningSolid: const CoreColor(0xFFFFC107)),
        ),
        isNull,
      );
    });
  });
}

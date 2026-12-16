// The quiet notice — `{tone}ContainerSubtle` and `{tone}ContainerOutline` —
// is the surface and edge an alert (and a quiet banner) draws instead of the
// filled container. These pin what each CoUI mode reads, that a scheme which
// states its own container but no quiet notice falls back to its container
// and its hairline, and that the notice stays legible.
import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

void main() {
  const p = CouiColorPresets.palette;
  final ramps = {
    'info': p.info,
    'success': p.success,
    'warning': p.warning,
    'error': p.error,
  };
  CoreColor? subtle(CoreColorScheme s, String t) => switch (t) {
    'info' => s.infoContainerSubtle,
    'success' => s.successContainerSubtle,
    'warning' => s.warningContainerSubtle,
    _ => s.errorContainerSubtle,
  };
  CoreColor? outline(CoreColorScheme s, String t) => switch (t) {
    'info' => s.infoContainerOutline,
    'success' => s.successContainerOutline,
    'warning' => s.warningContainerOutline,
    _ => s.errorContainerOutline,
  };
  CoreColor? container(CoreColorScheme s, String t) => switch (t) {
    'info' => s.infoContainer,
    'success' => s.successContainer,
    'warning' => s.warningContainer,
    _ => s.errorContainer,
  };

  test('each CoUI mode reads the step the design states', () {
    final light = CouiSemanticMapping.light(p);
    final dark = CouiSemanticMapping.dark(p);
    final hcLight = CouiSemanticMapping.highContrastLight(p);
    final hcDark = CouiSemanticMapping.highContrastDark(p);
    for (final MapEntry(key: t, value: r) in ramps.entries) {
      expect(subtle(light, t)!.argb, r.s50.argb, reason: '$t light');
      expect(outline(light, t)!.argb, r.s150.argb, reason: '$t light');
      expect(subtle(dark, t)!.argb, r.s950.argb, reason: '$t dark');
      expect(outline(dark, t)!.argb, r.s850.argb, reason: '$t dark');
      expect(
        subtle(hcLight, t)!.argb,
        container(hcLight, t)!.argb,
        reason: '$t hcl',
      );
      expect(outline(hcLight, t)!.argb, r.s700.argb, reason: '$t hcl');
      expect(
        subtle(hcDark, t)!.argb,
        container(hcDark, t)!.argb,
        reason: '$t hcd',
      );
      expect(outline(hcDark, t)!.argb, r.s300.argb, reason: '$t hcd');
    }
  });

  test('a scheme with its own container but no quiet notice falls back', () {
    const own = CoreColor(0xFF123456);
    const hairline = CoreColor(0xFF654321);
    final stated = CoreColorScheme(
      primary: own,
      secondary: own,
      error: own,
      success: own,
      warning: own,
      info: own,
      surface: own,
      infoContainer: own,
      outlineVariant: hairline,
    ).resolved(CoreBrightness.light);
    expect(stated.infoContainerSubtle.argb, own.argb);
    expect(stated.infoContainerOutline.argb, hairline.argb);
  });

  test('the token falls back the way the scheme does', () {
    const own = CoreColor(0xFF123456);
    final scheme = CoreColorScheme(
      primary: own,
      secondary: own,
      error: own,
      success: own,
      warning: own,
      info: own,
      surface: own,
      warningContainer: own,
    );
    expect(CoreColors.warningContainerSubtle.read(scheme)?.argb, own.argb);
  });

  test('the title, the description and the mark stay legible on it', () {
    final light = CouiSemanticMapping.light(p);
    final titles = {
      'info': light.onInfoContainer,
      'success': light.onSuccessContainer,
      'warning': light.onWarningContainer,
      'error': light.onErrorContainer,
    };
    final marks = {
      'info': light.infoIcon,
      'success': light.successIcon,
      'warning': light.warningIcon,
      'error': light.errorIcon,
    };
    for (final t in ramps.keys) {
      final face = subtle(light, t)!;
      expect(CoreContrast.ratio(titles[t]!, face), greaterThanOrEqualTo(4.5));
      expect(
        CoreContrast.ratio(light.onSurfaceVariant!, face),
        greaterThanOrEqualTo(4.5),
      );
      expect(CoreContrast.ratio(marks[t]!, face), greaterThanOrEqualTo(3));
    }
  });
}

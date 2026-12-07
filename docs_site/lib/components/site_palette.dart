import 'package:coui_core/coui_core.dart';

/// Brand colors used by both the Web shell and its embedded Flutter previews.
enum SitePalette {
  neutral(null),
  ocean(0xff2163b1),
  forest(0xff19734c),
  violet(0xff7545b5),
  rose(0xffac365c);

  const SitePalette(this.argb);
  final int? argb;

  CoreBrandSchemeSource? get source => argb == null ? null : CoreBrandSchemeSource.fromColor(CoreColor(argb!));
  String get swatch => argb == null ? '#71717a' : '#${argb!.toRadixString(16).substring(2)}';
}

/// Override the same semantic colors that the CoUI brand source supplies to Flutter.
final String sitePaletteCss = () {
  final sheet = StringBuffer();
  for (final mode in CoreBrightness.values) {
    for (final contrast in [false, true]) {
      final defaults = PrimitiveCssGenerator.semanticVarsFor(CouiColorPresets.source, mode, highContrast: contrast);
      if (contrast) sheet.write('@media (prefers-contrast:more){');
      for (final palette in SitePalette.values) {
        final source = palette.source;
        if (source == null) continue;
        final vars = PrimitiveCssGenerator.semanticVarsFor(source, mode, highContrast: contrast);
        final raised = contrast ? PrimitiveCssGenerator.semanticVarsRaised(source, mode) : const <String, String>{};
        sheet.write('html:has(#docs-appearance[data-palette="${palette.name}"])[data-theme="${mode.name}"]{');
        for (final entry in vars.entries) {
          if (entry.value != defaults[entry.key] || raised.containsKey(entry.key)) {
            sheet.write('${entry.key}:${entry.value};');
          }
        }
        sheet.write('}');
      }
      if (contrast) sheet.write('}');
    }
  }
  return sheet.toString();
}();

/// The header uses the same semantic colors as the Web and Flutter themes.
final sitePaletteSwatches = {
  for (final palette in SitePalette.values)
    for (final mode in CoreBrightness.values)
      '${palette == SitePalette.neutral ? 'coui' : palette.name}-${mode.name}': _swatches(palette, mode),
};

Map<String, Object> _swatches(SitePalette palette, CoreBrightness mode) {
  final vars = PrimitiveCssGenerator.semanticVarsFor(palette.source ?? CouiColorPresets.source, mode);
  String hex(String key) =>
      '#${vars['--coui-$key']!.split(' ').map((part) => int.parse(part).toRadixString(16).padLeft(2, '0')).join()}';
  return {
    'mode': mode.name,
    'palette': palette.name,
    'seed': palette.swatch,
    'swatches': [
      for (final key in ['primary', 'secondary', 'tertiary', 'on-surface']) hex(key),
    ],
  };
}

/// Quick palettes, ordered primary / secondary / accent / neutral.
const siteQuickSwatches = {
  'ocean-breeze': ['#0ea5e9', '#6366f1', '#06b6d4', '#64748b'],
  'woodland': ['#22c55e', '#84cc16', '#14b8a6', '#78716c'],
  'golden-sunset': ['#f97316', '#ef4444', '#eab308', '#737373'],
};

import 'package:coui_core/coui_core.dart';

/// Configuration for an app whose initial setup follows the theming guide.
String surfaceSetupCode({
  required CoreSurfaceStyleId style,
  required bool dark,
  required bool forFlutter,
  bool branded = false,
}) {
  final mode = dark ? 'dark' : 'light';
  // The browser substitutes the selected swatch when showing or copying the snippet.
  final brand = branded ? 'final brand = CoreBrandSchemeSource.fromColor(const CoreColor(0xFF__RGB__));\n' : '';
  if (forFlutter) {
    final light = branded ? 'CoreThemePresets.light.copyWith(colorScheme: brand.light())' : 'CoreThemePresets.light';
    final darkScheme = branded ? 'CoreThemePresets.dark.copyWith(colorScheme: brand.dark())' : 'CoreThemePresets.dark';
    return '''import 'package:coui_flutter/coui_flutter.dart';

${brand}CoUIApp(
  theme: ThemeData.fromCore($light),
  darkTheme: ThemeData.fromCore($darkScheme),
  themeMode: CoreThemeMode.$mode,
  surfaceStyle: CoreSurfaceStyleId.${style.name},
  home: const MyHomePage(),
)''';
  }
  final config = branded
      ? '${brand}final config = ThemeConfig.from(brand);\n// Include config.cssVariables and config.tailwindConfig in the document head.\n'
      : '// 테마 가이드에 따라 head에 ThemeConfig의 CSS 변수를 설정한 앱 기준입니다.\n';
  return '''import 'package:coui_web/coui_web.dart';

${config}SurfaceStyleScope.setSurfaceStyle(CoreSurfaceStyleId.${style.name});
CoUIThemeController.setTheme(CoUIThemeController.$mode);

CoUIWeb(
  theme: ThemeData.coui,
  child: const MyHomePage(),
)''';
}

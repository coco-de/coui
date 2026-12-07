import 'package:coui_web/src/base/theme_config.dart';
import 'package:jaspr/server.dart';

import '../../../src/web/local_fonts.dart';
import '../../../src/web/local_icons.dart';
import '../../../src/web/offline_tailwind_harness.dart';
import '../../../src/web/ssr_render.dart';
import 'managed_surface_fixture.dart';

/// Retain this complete real SSR result unchanged. The client must receive
/// this same fixture shape with no string normalization or fabricated body.
Future<String> renderManagedSurfaceFixtureDocument() {
  final fixture = ManagedSurfaceFixture();
  return renderComponentToDocumentHtml(
    Document(
      title: 'Normal managed surface controls',
      lang: 'en',
      body: Component.fragment([
        const Document.html(
          attributes: {
            'data-theme': 'light',
            'data-coui-style': 'liquidGlass',
          },
        ),
        Component.element(
          tag: 'div',
          id: kManagedSurfaceHarnessId,
          children: [fixture.app],
        ),
      ]),
    ),
  );
}

/// Builds a normal offline harness from one actual server-rendered fixture.
///
/// The body helper parses and reserializes the real SSR body. This return is a
/// normal harness document, not the untouched whole SSR response above.
Future<String> renderManagedSurfaceNormalHarnessDocument({
  required String repoRoot,
}) async {
  final fixture = ManagedSurfaceFixture();
  final body = await renderComponentBodyHtml(
    Component.element(
      tag: 'div',
      id: kManagedSurfaceHarnessId,
      children: [fixture.app],
    ),
  );
  // Both this config and the fixture's ThemeData.light/dark use the shared
  // CouiColorPresets.source through CoreThemePresets.
  final config = ThemeConfig.defaults();
  final fonts = buildLocalFontFaceCss(repoRoot: repoRoot);
  final icons = buildLocalIconifyHeadHtml(repoRoot: repoRoot);
  return buildOfflineTailwindHarnessHtml(
    bodyHtml: body,
    themeConfig: config,
    vendoredTailwindScript: loadVendoredTailwindScript(repoRoot: repoRoot),
    theme: 'light',
    surfaceStyleId: 'liquidGlass',
    additionalHeadHtml: '<style>$fonts</style>\n$icons',
    // These controls exercise real finite transitions and effect lifecycle.
    animationFreezeCss: '',
  );
}

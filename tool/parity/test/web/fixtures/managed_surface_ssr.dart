import 'package:jaspr/server.dart';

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

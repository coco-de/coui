import 'package:jaspr/server.dart';

import '../../../src/web/ssr_render.dart';
import 'surface_dom_boundary_fixture.dart';

/// Authored fixture prerequisite only. Retain the exact returned document;
/// serve the client entry separately without rewriting this body or comments.
Future<String> renderSurfaceDomBoundaryFixtureDocument() {
  final fixture = SurfaceDomBoundaryFixture(includeDedicatedId: false);
  return renderComponentToDocumentHtml(
    Document(
      title: 'Normal surface boundary hydration control',
      lang: 'en',
      body: Component.element(
        tag: 'div',
        id: 'boundary-harness',
        children: [fixture.app],
      ),
    ),
  );
}

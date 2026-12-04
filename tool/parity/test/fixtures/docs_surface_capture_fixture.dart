import 'package:coui_web/coui_web.dart' show CoreSurfaceStyleId;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';

import '../../src/model/box_observation_source_spec.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/parity_tier.dart';
import '../../src/model/probe_spec.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_capture_surface.dart';

// Synthetic source IDs exercise shape/links, never actual source eligibility.
DocsScene syntheticCaptureScene() => DocsScene(
  tag: 'Playground',
  attributes: {'component': 'button'},
  selections: [PreviewSelection.playground('button')],
  origins: ['synthetic-source:1'],
);

DocsSurfaceCaptureRequest syntheticCaptureRequest({
  ParityTheme theme = ParityTheme.light,
}) {
  final scene = syntheticCaptureScene();
  final entry = MatrixEntry(
    component: 'button',
    variant: scene.reference,
    theme: theme,
    surfaceStyle: CoreSurfaceStyleId.defaultStyle,
    tier: ParityTier.t2,
    probes: [
      rootProbeSpec(
        key: 'button-${scene.reference}-${theme.name}-defaultStyle',
        flutterClassName: 'Button',
        boxObservationSource: BoxObservationSourceSpec.docsPlayground,
      ),
    ],
  );
  return DocsSurfaceCaptureRequest(
    captureId: 'synthetic-capture',
    descriptor: entry.toJson(),
    identity: DocsSurfaceIdentity(
      quantityId: DocsCaptureSurface.quantity,
      recipeVersion: 1,
      sceneValueSha256: DocsCaptureSurface(
        scene,
        sourceComponent: 'button',
      ).sceneValueSha256,
      descriptorSha256: docsSurfaceJsonSha256(entry.toJson()),
      sourceHead: 'a' * 40,
      sourceTree: 'b' * 40,
      sharedCaseId: null,
      sharedCaseSha256: null,
    ),
    context: DocsSurfaceContext(
      themeMode: theme.name,
      style: 'defaultStyle',
      interactionCase: 'initial',
      semanticCheckpoint: 'synthetic-ready',
      settlingPolicy: 'synthetic-policy',
      constraintPolicyId: 'synthetic-constraint',
      constraintParameters: {},
    ),
    dependencies: {
      for (final f in PropertyField.values)
        f: switch (f) {
          PropertyField.borderColor => {PropertyField.borderWidthPx},
          PropertyField.outlineOffsetPx => {PropertyField.outlineWidthPx},
          _ => {},
        },
    },
  );
}

Map<String, String> syntheticCaptureAuthority(DocsSurfaceCaptureRequest r) => {
  'component': 'button',
  'reference': r.descriptor['variant']! as String,
  'tag': 'Playground',
  'documentPath': '/synthetic/button.md',
  'documentSha256': 'c' * 64,
  'sourceClosureSha256': 'd' * 64,
  'manifestSha256': 'e' * 64,
  'sceneValueSha256': r.identity.toJson()['sceneValueSha256']! as String,
};

import 'package:docs_core/internal/preview/scene_file.dart';

import '../../src/model/box_observation_source_spec.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/probe_spec.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_capture_surface.dart';
import '../../src/source/docs_original_button_role.dart';

/// Synthetic request metadata for model tests, never actual source evidence.
DocsOriginalButtonRoleCase originalRoleFixture(
  String tag, {
  String theme = 'light',
  String style = 'defaultStyle',
  String variantName = 'primary',
}) {
  final scene = readDocsScenes('button').firstWhere(
    (scene) =>
        scene.tag == tag &&
        (tag != 'Card' || scene.attributes['title'] == 'rectangle') &&
        (tag != 'VariantRow' ||
            scene.reference ==
                kOriginalButtonVariantRowReferences[variantName]),
  );
  final key = 'button-${scene.reference}-$theme-$style';
  final entry = MatrixEntry.fromJson({
    'key': key,
    'component': 'button',
    'variant': scene.reference,
    'theme': theme,
    'surfaceStyle': style,
    'tier': 't2',
    'probes': [
      rootProbeSpec(
        key: key,
        flutterClassName: 'model-fixture-only',
        boxObservationSource: switch (tag) {
          'SizeSpec' => BoxObservationSourceSpec.docsSizePreview,
          'VariantRow' => BoxObservationSourceSpec.docsStage,
          _ => BoxObservationSourceSpec.wholeDocCard,
        },
      ).toJson(),
    ],
  });
  final request = DocsSurfaceCaptureRequest(
    captureId: 'model-fixture-only',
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
      themeMode: theme,
      style: style,
      interactionCase: 'initial',
      semanticCheckpoint: 'model-fixture-only',
      settlingPolicy: 'model-fixture-only',
      constraintPolicyId: 'model-fixture',
      constraintParameters: {},
    ),
    dependencies: {
      for (final field in PropertyField.values)
        field: switch (field) {
          PropertyField.borderColor => {PropertyField.borderWidthPx},
          PropertyField.outlineOffsetPx => {PropertyField.outlineWidthPx},
          _ => {},
        },
    },
  );
  return DocsOriginalButtonRoleCase(originalRequest: request, scene: scene);
}

DocsSurfaceCaptureRecord modelRoleRecord(
  DocsOriginalButtonRoleRecipe role,
  String platform, {
  Map<PropertyField, Object> values = const {},
}) => role.request.sampled(
  platform: platform,
  values: values,
  unproved: {
    for (final field in PropertyField.values)
      if (!values.containsKey(field)) field: 'Model fixture has no read.',
  },
  raw: {'modelFixtureOnly': true},
  ownerEvidence: role.declaration(),
  actualPhase: 'model-fixture-only',
);

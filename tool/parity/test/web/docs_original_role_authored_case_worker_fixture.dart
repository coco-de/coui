// Model-only data for the real worker with mock CDP; never mounted authority.
import 'dart:convert';
import 'dart:io';

import 'package:docs_core/internal/preview/scene_file.dart';

import '../../src/manifest/material_reach.dart';
import '../../src/manifest/parity_manifest.dart';
import '../../src/model/docs_original_role_authored_case.dart';
import '../../src/model/docs_original_role_source_origin_group.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_capture_surface.dart';
import '../../src/source/docs_original_button_role.dart';
import '../fixtures/docs_original_button_role_fixture.dart'
    show modelRoleRecord;

Future<void> main() async {
  final entries = ParityManifest.resolve(
    materialReach: await measureMaterialReachedSlugs(),
  );
  if (entries.length != 20430) throw StateError('Actual full manifest changed');
  final byKey = {for (final e in entries) e.key: e};
  final cases = <DocsOriginalButtonRoleCase>[];
  for (final name in [
    'SizeSpec',
    'Card',
    ...kOriginalButtonVariantRowReferences.keys,
  ]) {
    for (final theme in ['light', 'dark']) {
      for (final style in [
        'defaultStyle',
        'liquidGlass',
        'neoBrutalism',
        'claymorphism',
        'neumorphism',
      ]) {
        final tag = name == 'SizeSpec' || name == 'Card' ? name : 'VariantRow';
        final scene = readDocsScenes('button').firstWhere(
          (scene) =>
              scene.tag == tag &&
              (tag != 'Card' || scene.attributes['title'] == 'rectangle') &&
              (tag != 'VariantRow' ||
                  scene.reference == kOriginalButtonVariantRowReferences[name]),
        );
        final entry = byKey['button-${scene.reference}-$theme-$style']!;
        final descriptor = entry.toJson();
        cases.add(
          DocsOriginalButtonRoleCase(
            scene: scene,
            originalRequest: DocsSurfaceCaptureRequest(
              captureId: 'MODELONLY-worker-schema',
              descriptor: descriptor,
              identity: DocsSurfaceIdentity(
                quantityId: DocsCaptureSurface.quantity,
                recipeVersion: 1,
                sceneValueSha256: DocsCaptureSurface(
                  scene,
                  sourceComponent: 'button',
                ).sceneValueSha256,
                descriptorSha256: docsSurfaceJsonSha256(descriptor),
                sourceHead: 'a' * 40,
                sourceTree: 'b' * 40,
                sharedCaseId: null,
                sharedCaseSha256: null,
              ),
              context: DocsSurfaceContext(
                themeMode: theme,
                style: style,
                interactionCase: 'initial',
                semanticCheckpoint: 'MODELONLY-worker-schema',
                settlingPolicy: 'MODELONLY-worker-schema',
                constraintPolicyId: 'MODELONLY-worker-schema',
                constraintParameters: {},
              ),
              dependencies: {
                for (final f in PropertyField.values)
                  f: switch (f) {
                    PropertyField.borderColor => {PropertyField.borderWidthPx},
                    PropertyField.outlineOffsetPx => {
                      PropertyField.outlineWidthPx,
                    },
                    _ => {},
                  },
              },
            ),
          ),
        );
      }
    }
  }
  final groups = [
    for (final (i, c) in cases.indexed)
      DocsOriginalRoleSourceOriginGroup.fromCase(c, slot: i),
  ];
  final book = DocsOriginalRoleAuthoredCaseBook(originalGroups: groups);
  final roster = [
    for (final (i, c) in cases.indexed)
      {
        'slot': i,
        'originalKey': c.originalKey,
        'group': groups[i].toJson(),
        'unsupportedReason': null,
        'roles': [
          for (final (j, r) in c.roles.indexed)
            {
              'roleSlot': j,
              'sourceRole': r.role,
              'request': r.request.toJson(),
              'requestValueSha256': r.request.sha256,
              'declarationSha256': docsSurfaceJsonSha256(r.declaration()),
              'fieldOrder': (r.request.toJson()['dependencies']! as Map).keys
                  .toList(),
            },
        ],
      },
  ];
  const runId = 'MODELONLY-actual-scene-data-mock-CDP';
  final g = groups.first;
  final authored = book.groups.first;
  final rows = <DocsOriginalRoleSourceOriginSource>[];
  final projections = <DocsOriginalRoleAuthoredCaseProjection>[];
  for (final (j, r) in cases.first.roles.indexed) {
    final literal = jsonEncode(modelRoleRecord(r, 'web').toJson());
    final sha = docsSurfaceJsonSha256(jsonDecode(literal));
    rows.add(
      DocsOriginalRoleSourceOriginSource(
        role: g.roles[j],
        status: 'accepted',
        sourceLiteral: literal,
        history: {
          'schemaVersion': 1,
          'kind': 'historical-live-source-transaction',
          'runId': runId,
          'key': g.originalKey,
          'sourceRole': r.role,
          'platform': 'web',
          'status': 'accepted',
          'requestValueSha256': r.request.sha256,
          'declarationSha256': docsSurfaceJsonSha256(r.declaration()),
          'sourceLiteral': literal,
          'sourceRecordValueSha256': sha,
          'failure': null,
          'retentionFailure': null,
          ...kDocsOriginalRoleSourceOriginUnprovedGates,
        },
      ),
    );
    projections.add(
      DocsOriginalRoleAuthoredCaseProjection(
        authoredCase: authored.roles[j],
        runId: runId,
        platform: 'web',
        sourceSha256: sha,
        actualSemanticDeclaration: authored.roles[j].semanticDeclaration,
        normalSceneFactoryCalls: 1,
      ),
    );
  }
  final complete = DocsOriginalRoleAuthoredCaseProjectionGroup(
    group: authored,
    runId: runId,
    platform: 'web',
    roles: [
      for (final (j, r) in authored.roles.indexed)
        DocsOriginalRoleAuthoredCaseResult(
          authoredCase: r,
          status: 'completed',
          projection: projections[j],
        ),
    ],
  );
  final partial = DocsOriginalRoleAuthoredCaseProjectionGroup(
    group: authored,
    runId: runId,
    platform: 'web',
    failure: 'MODELONLY late constructor failure',
    roles: [
      for (final (j, r) in authored.roles.indexed)
        DocsOriginalRoleAuthoredCaseResult(
          authoredCase: r,
          status: j < 2
              ? 'completed'
              : j == 2
              ? 'failed'
              : 'not-attempted',
          projection: j <= 2 ? projections[j] : null,
          failure: j == 2 ? 'MODELONLY late constructor failure' : null,
        ),
    ],
  );
  stdout.writeln(
    jsonEncode({
      'notice':
          'Actual manifest20430 and real parsed90/140 scene data with MODELONLY metadata; mock CDP never authenticates or mounts these records.',
      'runId': runId,
      'manifest': {
        'entries': [for (final e in entries) e.toJson()],
      },
      'cases': [for (final c in cases) c.toJson()],
      'roster': roster,
      'book': book.toJson(),
      'acceptedSources': DocsOriginalRoleSourceOriginSources(
        group: g,
        runId: runId,
        platform: 'web',
        roles: rows,
      ).toJson(),
      'complete': complete.toJson(),
      'partial': partial.toJson(),
    }),
  );
}

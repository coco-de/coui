import 'dart:convert';

import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:test/test.dart';

import '../../src/model/box_observation_source_spec.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/probe_spec.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_capture_surface.dart';
import '../../src/source/docs_original_button_role.dart';

// Model declarations only. These tests make no renderer/source-proof claim.
DocsScene _scene(String tag) => readDocsScenes('button').firstWhere(
  (scene) =>
      scene.tag == tag &&
      (tag != 'Card' || scene.attributes['title'] == 'rectangle'),
);

DocsSurfaceCaptureRequest _request(DocsScene scene, {bool shared = false}) {
  final key = 'button-${scene.reference}-light-defaultStyle';
  final entry = MatrixEntry.fromJson({
    'key': key,
    'component': 'button',
    'variant': scene.reference,
    'theme': 'light',
    'surfaceStyle': 'defaultStyle',
    'tier': 't2',
    'probes': [
      rootProbeSpec(
        key: key,
        flutterClassName: 'model-declaration',
        boxObservationSource: scene.tag == 'SizeSpec'
            ? BoxObservationSourceSpec.docsSizePreview
            : BoxObservationSourceSpec.wholeDocCard,
      ).toJson(),
    ],
  });
  return DocsSurfaceCaptureRequest(
    captureId: 'original-role-model-fixture',
    descriptor: entry.toJson(),
    identity: DocsSurfaceIdentity(
      quantityId: DocsCaptureSurface.quantity,
      recipeVersion: 1,
      sceneValueSha256: DocsCaptureSurface(
        scene,
        sourceComponent: 'button',
      ).sceneValueSha256,
      descriptorSha256: docsSurfaceJsonSha256(entry.toJson()),
      sourceHead: 'e93bd3cb34ba1076532bb5fe23b625cd4045bbc7',
      sourceTree: 'cf66e1229f38d01046ea3ab9265d9dd89c09ddb7',
      sharedCaseId: shared ? 'declared-parent-only' : null,
      sharedCaseSha256: shared ? List.filled(64, 'a').join() : null,
    ),
    context: DocsSurfaceContext(
      themeMode: 'light',
      style: 'defaultStyle',
      interactionCase: 'default',
      semanticCheckpoint: 'normal-settled',
      settlingPolicy: 'existing-normal-host',
      constraintPolicyId: 'original-frame',
      constraintParameters: {'width': 800, 'height': 1200, 'locale': 'ko'},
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
}

void main() {
  test('keeps original ProbeSpec name order and observation enum order', () {
    final scene = _scene('Card');
    final original = _request(scene);
    final before = original.toJson();
    final c = DocsOriginalButtonRoleCase(
      originalRequest: original,
      scene: scene,
    );
    final probes = original.descriptor['probes']! as List;
    final fieldNames = PropertyField.values.map((field) => field.name).toList()
      ..sort();
    expect((probes.single as Map)['fields'], fieldNames);
    final record = c.roles.single.request.unproved(
      platform: 'web',
      reason: 'Model contract fixture only.',
    );
    expect(
      record.observation.fields.map((field) => field.field),
      PropertyField.values,
    );
    expect(original.toJson(), before);
  });

  for (final tag in ['SizeSpec', 'Card']) {
    test('$tag preserves original descriptors and separate role requests', () {
      final scene = _scene(tag);
      final original = _request(scene, shared: true);
      final before = original.toJson();
      final c = DocsOriginalButtonRoleCase(
        originalRequest: original,
        scene: scene,
      );
      expect(c.roles, hasLength(tag == 'SizeSpec' ? 6 : 1));
      expect(
        c.roles.map((role) => role.request.sha256).toSet(),
        hasLength(c.roles.length),
      );
      for (final (i, role) in c.roles.indexed) {
        expect(role.originalKey, original.key);
        expect(role.request.key, original.key);
        expect(role.request.descriptor, original.descriptor);
        expect(identical(role.selection, scene.selections[i]), true);
        expect(
          role.role,
          tag == 'SizeSpec' ? 'size-row:$i.preview' : 'card-preview',
        );
        expect(role.pathFromFrame, [if (tag == 'SizeSpec') i else 0, 0]);
        expect(role.request.identity.hasSharedCase, false);
        expect(
          role.declaration()['originalSharedCaseId'],
          'declared-parent-only',
        );
        final record = role.request.unproved(
          platform: 'web',
          reason: 'Not read.',
        );
        expect(record.observation.fields, hasLength(17));
        expect(role.declaration()['sourceAuthenticated'], false);
        expect(role.declaration()['pairEligible'], false);
      }
      expect(original.toJson(), before);
      expect(
        DocsCaptureSurface(scene, sourceComponent: 'button').supportsPlayground,
        false,
      );
      final copy = DocsOriginalButtonRoleCase.fromJson(c.toJson());
      expect(copy.toJson(), c.toJson());
    });
  }

  test('all seven collector identities remain original-entry/role tuples', () {
    final cases = [
      for (final tag in ['SizeSpec', 'Card'])
        (() {
          final scene = _scene(tag);
          return DocsOriginalButtonRoleCase(
            originalRequest: _request(scene),
            scene: scene,
          );
        })(),
    ];
    final keys = [
      for (final c in cases)
        for (final role in c.roles) jsonEncode([role.originalKey, role.role]),
    ];
    expect(keys.toSet(), hasLength(7));
    expect(cases.map((c) => c.originalKey).toSet(), hasLength(2));
  });

  test('equal selection replacement and restoration stay retired', () {
    final scene = _scene('SizeSpec');
    final role = DocsOriginalButtonRoleRecipe(
      originalRequest: _request(scene),
      scene: scene,
      selectionIndex: 0,
    );
    final original = scene.selections[0];
    scene.selections[0] = PreviewSelection.fromJson(original.toJson());
    expect(role.requireCurrent, throwsStateError);
    scene.selections[0] = original;
    expect(role.requireCurrent, throwsStateError);
  });

  test('foreign copied scene is rejected after role binding', () {
    final scene = _scene('Card');
    final role = DocsOriginalButtonRoleRecipe(
      originalRequest: _request(scene),
      scene: scene,
      selectionIndex: 0,
    );
    expect(
      () => role.requireFor(DocsScene.fromJson(scene.toJson()), role.role),
      throwsStateError,
    );
    expect(role.requireCurrent, throwsStateError);
  });

  test('equal request copies cannot replace the retained role request', () {
    final scene = _scene('Card');
    final role = DocsOriginalButtonRoleRecipe(
      originalRequest: _request(scene),
      scene: scene,
      selectionIndex: 0,
    );
    expect(
      () => role.requireRequest(
        DocsSurfaceCaptureRequest.fromJson(role.request.toJson()),
      ),
      throwsStateError,
    );
    expect(role.requireCurrent, throwsStateError);
  });

  test('out-of-roster and crossed original scene requests are rejected', () {
    final size = _scene('SizeSpec');
    final card = _scene('Card');
    expect(
      () => DocsOriginalButtonRoleRecipe(
        originalRequest: _request(size),
        scene: size,
        selectionIndex: 6,
      ),
      throwsFormatException,
    );
    expect(
      () => DocsOriginalButtonRoleRecipe(
        originalRequest: _request(size),
        scene: card,
        selectionIndex: 0,
      ),
      throwsFormatException,
    );
  });

  test('serialized role omissions and additions are never normalized', () {
    final scene = _scene('SizeSpec');
    final c = DocsOriginalButtonRoleCase(
      originalRequest: _request(scene),
      scene: scene,
    );
    final raw = c.toJson();
    (raw['roles']! as List).removeLast();
    expect(
      () => DocsOriginalButtonRoleCase.fromJson(raw),
      throwsFormatException,
    );
    final extra = c.toJson()..['unexpected'] = true;
    expect(
      () => DocsOriginalButtonRoleCase.fromJson(extra),
      throwsFormatException,
    );
  });
}

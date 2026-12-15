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
import '../../src/web/docs_normal_variant_row_source.dart';
import '../../src/web/docs_original_variant_row_factory.dart';

// Model declarations only. These tests make no renderer/source-proof claim.
DocsScene _scene(String tag, {String variantName = 'primary'}) =>
    readDocsScenes('button').firstWhere(
      (scene) =>
          scene.tag == tag &&
          (tag != 'Card' || scene.attributes['title'] == 'rectangle') &&
          (tag != 'VariantRow' ||
              scene.reference ==
                  kOriginalButtonVariantRowReferences[variantName]),
    );

DocsSurfaceCaptureRequest _request(
  DocsScene scene, {
  bool shared = false,
  String theme = 'light',
  String style = 'defaultStyle',
}) {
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
        flutterClassName: 'model-declaration',
        boxObservationSource: switch (scene.tag) {
          'SizeSpec' => BoxObservationSourceSpec.docsSizePreview,
          'VariantRow' => BoxObservationSourceSpec.docsStage,
          _ => BoxObservationSourceSpec.wholeDocCard,
        },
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
      themeMode: theme,
      style: style,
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
  test(
    'closed normal node codec preserves ordered attributes/null/empty/text/raw',
    () {
      final nullChildren = <String, Object?>{
        'tag': 'p',
        'attributes': <String, String>{'z': 'last', 'a': 'first'},
        'children': null,
      };
      final emptyChildren = <String, Object?>{
        'tag': 'p',
        'attributes': <String, String>{'z': 'last', 'a': 'first'},
        'children': <Object?>[],
      };
      for (final literal in [
        nullChildren,
        emptyChildren,
        <String, Object?>{'text': ' 원문\n', 'raw': true},
      ]) {
        expect(
          jsonEncode(
            originalVariantRowNodeJson(originalVariantRowNodeFromJson(literal)),
          ),
          jsonEncode(literal),
        );
      }
      expect(
        jsonEncode(
          originalVariantRowNodeJson(
            originalVariantRowNodeFromJson(nullChildren),
          ),
        ),
        isNot(jsonEncode(emptyChildren)),
      );
      expect(
        () => originalVariantRowNodeFromJson({
          'text': 'x',
          'raw': false,
          'extra': 1,
        }),
        throwsFormatException,
      );
      expect(
        () => originalVariantRowNodeFromJson({
          'tag': 'p',
          'attributes': {'id': 42},
          'children': null,
        }),
        throwsFormatException,
      );
      expect(
        () => originalVariantRowNodeFromJson({'component': 'already built'}),
        throwsFormatException,
      );
    },
  );

  test(
    'original primary VariantRow has one separate source role and field17',
    () {
      final scene = _scene('VariantRow');
      final request = _request(scene, shared: true);
      final c = DocsOriginalButtonRoleCase(
        originalRequest: request,
        scene: scene,
      );
      expect(c.roles, hasLength(1));
      final role = c.roles.single;
      expect(role.role, 'variant-primary.preview');
      expect(role.pathFromFrame, [0, 0]);
      expect(identical(role.selection, scene.selections.single), true);
      expect(role.request.descriptor, request.descriptor);
      expect(role.request.key, request.key);
      expect(role.request.identity.hasSharedCase, false);
      expect(role.declaration()['sourceAuthenticated'], false);
      expect(role.declaration()['pairEligible'], false);
      expect(
        role.request
            .unproved(platform: 'web', reason: 'Unexecuted model fixture.')
            .observation
            .fields,
        hasLength(17),
      );
      expect(
        DocsOriginalButtonRoleCase.fromJson(c.toJson()).toJson(),
        c.toJson(),
      );
      expect(
        DocsCaptureSurface(scene, sourceComponent: 'button').supportsPlayground,
        false,
      );
    },
  );
  for (final entry in kOriginalButtonVariantRowReferences.entries) {
    test('original ${entry.key} retains its own role/props and full AST', () {
      final scene = _scene('VariantRow', variantName: entry.key);
      expect(originalButtonVariantRowName(scene), entry.key);
      final roleCase = DocsOriginalButtonRoleCase(
        originalRequest: _request(scene),
        scene: scene,
      );
      expect(roleCase.roles.single.role, 'variant-${entry.key}.preview');
      expect(roleCase.roles.single.selection, same(scene.selections.single));
      expect(
        scene.selections.single.props,
        entry.key == 'destructive'
            ? {'variant': 'destructive', 'leading': 'trash-2'}
            : {'variant': entry.key},
      );
      expect(
        DocsOriginalButtonRoleCase.fromJson(roleCase.toJson()).toJson(),
        roleCase.toJson(),
      );
      final original = DocsNormalVariantRowSource.read(
        MatrixEntry.fromJson(_request(scene).descriptor),
        scene,
      );
      final payload = original.toOriginalClientJson();
      final factory = DocsOriginalVariantRowFactory.fromConfig({
        'normalOriginalVariantRowInput': payload,
      }, scene);
      expect(originalVariantRowNodeJson(factory.node), payload['node']);
      final result = factory.build(scene);
      factory.requireCurrent(result: result, actualScene: scene);
      expect(() => factory.build(scene), throwsStateError);
    });
  }
  test('a foreign original descriptor cannot remap another variant role', () {
    final primary = _scene('VariantRow');
    final other = _scene('VariantRow', variantName: 'secondary');
    expect(
      () => DocsOriginalButtonRoleCase(
        originalRequest: _request(primary),
        scene: other,
      ),
      throwsFormatException,
    );
  });
  test('original primary10 and expanded30 require exact catalog order', () {
    List<DocsOriginalButtonRoleCase> axes(
      String tag, {
      String variantName = 'primary',
    }) => [
      for (final theme in ['light', 'dark'])
        for (final style in [
          'defaultStyle',
          'liquidGlass',
          'neoBrutalism',
          'claymorphism',
          'neumorphism',
        ])
          (() {
            final scene = _scene(tag, variantName: variantName);
            return DocsOriginalButtonRoleCase(
              originalRequest: _request(scene, theme: theme, style: style),
              scene: scene,
            );
          })(),
    ];
    final primary = axes('VariantRow');
    final all = [...axes('SizeSpec'), ...axes('Card'), ...primary];
    expect(() => requireOriginalVariantRowRoleCohort(primary), returnsNormally);
    expect(() => requireOriginalVariantRowRoleCohort(all), returnsNormally);
    expect(all.fold<int>(0, (sum, c) => sum + c.roles.length), 80);
    final allVariants = [
      ...axes('SizeSpec'),
      ...axes('Card'),
      for (final name in kOriginalButtonVariantRowReferences.keys)
        ...axes('VariantRow', variantName: name),
    ];
    expect(allVariants, hasLength(90));
    expect(allVariants.fold<int>(0, (n, c) => n + c.roles.length), 140);
    expect(
      () => requireOriginalVariantRowRoleCohort(allVariants),
      returnsNormally,
    );
    expect(
      () => requireOriginalVariantRowRoleCohort(allVariants.take(89).toList()),
      throwsFormatException,
    );
    final reordered = [...allVariants];
    final firstSecondary = reordered[30];
    reordered[30] = reordered[40];
    reordered[40] = firstSecondary;
    expect(
      () => requireOriginalVariantRowRoleCohort(reordered),
      throwsFormatException,
    );
    expect(
      () => requireOriginalVariantRowRoleCohort(primary.reversed.toList()),
      throwsFormatException,
    );
    expect(
      () => requireOriginalVariantRowRoleCohort(primary.take(9).toList()),
      throwsFormatException,
    );
    expect(
      () => requireOriginalVariantRowRoleCohort([
        ...primary,
        ...axes('SizeSpec'),
        ...axes('Card'),
      ]),
      throwsFormatException,
    );
  });
  test(
    'ordered original AST roundtrip calls only the real normal factory once',
    () {
      final scene = _scene('VariantRow');
      final entry = MatrixEntry.fromJson(_request(scene).descriptor);
      final original = DocsNormalVariantRowSource.read(entry, scene);
      final payload = original.toOriginalClientJson();
      final config = <String, Object?>{
        'normalOriginalVariantRowInput': payload,
      };
      final factory = DocsOriginalVariantRowFactory.fromConfig(config, scene);
      expect(
        jsonEncode(originalVariantRowNodeJson(factory.node)),
        jsonEncode(payload['node']),
      );
      final result = factory.build(scene);
      factory.requireCurrent(result: result, actualScene: scene);
      expect(original.node.children?.isNotEmpty, true);
      expect(factory.node.children?.isNotEmpty, true);
      expect(() => factory.build(scene), throwsStateError);
      expect(
        () => factory.requireCurrent(result: result, actualScene: scene),
        throwsStateError,
      );
    },
  );
  test(
    'original AST equal children replacement remains retired after restore',
    () {
      final scene = _scene('VariantRow');
      final original = DocsNormalVariantRowSource.read(
        MatrixEntry.fromJson(_request(scene).descriptor),
        scene,
      );
      final payload = original.toOriginalClientJson();
      final factory = DocsOriginalVariantRowFactory.fromConfig({
        'normalOriginalVariantRowInput': payload,
      }, scene);
      final result = factory.build(scene);
      final children = factory.node.children!;
      final child = children.first;
      // Replacement comes through the exact existing closed codec, not a text/style fixture.
      final copy = DocsOriginalVariantRowFactory.fromConfig({
        'normalOriginalVariantRowInput': original.toOriginalClientJson(),
      }, scene);
      children[0] = copy.node.children!.first;
      expect(
        () => factory.requireCurrent(result: result, actualScene: scene),
        throwsStateError,
      );
      children[0] = child;
      expect(
        () => factory.requireCurrent(result: result, actualScene: scene),
        throwsStateError,
      );
    },
  );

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

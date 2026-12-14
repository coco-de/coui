@TestOn('browser')
library;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/base/surface_refraction_host.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/web_scene.dart';
import 'package:docs_core/site_head.dart' show docsContentTheme;
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show div, figure;
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import '../../src/model/box_observation_source_spec.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/parity_tier.dart';
import '../../src/model/probe_spec.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_capture_surface.dart';
import '../../src/source/docs_original_button_role.dart';
import '../../src/web/capture_settling.dart';
import '../../src/web/docs_button_consumed_surface.dart';
import '../../src/web/docs_original_button_role_surface.dart';

// Literal original inputs use the existing documentation parser and factory.
// Fixture source IDs test data shape only, without source/pair proof.
const _markdown = '''
<SizeSpec component="button" label="버튼" />

<Cards columns="3">
<Card component="button" props="shape=rectangle" label="저장하기" title="rectangle">

기본 모양입니다. 라벨이 있는 모든 버튼에 씁니다.

</Card>
</Cards>
''';

DocsScene _scene(String tag) => visibleDocsScenes(
  _markdown,
  sourcePath: 'docs_core/content/components/button.md',
).singleWhere((scene) => scene.tag == tag);

DocsSurfaceCaptureRequest _request(DocsScene scene) {
  final entry = MatrixEntry(
    component: 'button',
    variant: scene.reference,
    theme: ParityTheme.light,
    surfaceStyle: coui.CoreSurfaceStyleId.defaultStyle,
    tier: ParityTier.t2,
    probes: [
      rootProbeSpec(
        key: 'button-${scene.reference}-light-defaultStyle',
        flutterClassName: 'browser-fixture-not-source-authority',
        boxObservationSource: scene.tag == 'SizeSpec'
            ? BoxObservationSourceSpec.docsSizePreview
            : BoxObservationSourceSpec.wholeDocCard,
      ),
    ],
  );
  return DocsSurfaceCaptureRequest(
    captureId: 'original-role-browser-fixture',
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
      themeMode: 'light',
      style: 'defaultStyle',
      interactionCase: 'initial',
      semanticCheckpoint: 'original-role-browser-fixture-ready',
      settlingPolicy: 'normal-host-fonts-finite-animations',
      constraintPolicyId: 'browser-fixture-not-paired-constraints',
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
}

List<coui.Button> _originalButtons(DocsScene scene, Component content) {
  if (content is! div) throw StateError('Normal registry div required');
  if (scene.tag == 'SizeSpec') {
    if (content.children.length != 2 || content.children.first is! div) {
      throw StateError('Normal preview and excluded table required');
    }
    final frame = content.children.first as div;
    return [
      for (final row in frame.children)
        if (row is figure &&
            row.children.length == 2 &&
            row.children.first is coui.Button)
          row.children.first as coui.Button
        else
          throw StateError('Normal original size preview required'),
    ];
  }
  if (content.children.length != 1 || content.children.single is! div) {
    throw StateError('Original direct Card required');
  }
  final card = content.children.single as div;
  if (card.children.isEmpty || card.children.first is! div) {
    throw StateError('Original Card preview stage required');
  }
  final stage = card.children.first as div;
  if (stage.children.length != 1 || stage.children.single is! coui.Button) {
    throw StateError('Original Card preview Button required');
  }
  return [stage.children.single as coui.Button];
}

final class _Mounted {
  _Mounted(this.scene, this.content, this.buttons, this.checkpoint, this.detach)
    : originalRequest = _request(scene);

  final DocsScene scene;
  final Component content;
  final List<coui.Button> buttons;
  final Object checkpoint;
  final void Function() detach;
  final DocsSurfaceCaptureRequest originalRequest;
  bool _closed = false;
  final Map<int, void Function()> _checks = {};

  Element element(int index) =>
      find.byComponent(buttons[index]).evaluate().single;

  void Function() check(int index) => _checks.putIfAbsent(index, () {
    final held = element(index);
    return () {
      if (_closed ||
          !held.mounted ||
          find.byComponent(content).evaluate().length != 1 ||
          !identical(held.component, buttons[index]) ||
          !identical(element(index), held)) {
        throw StateError('ORIGINAL_ROLE_FIXTURE_SOURCE_CHANGED');
      }
    };
  });

  DocsOriginalButtonRoleRecipe recipe(int index) =>
      DocsOriginalButtonRoleRecipe(
        originalRequest: originalRequest,
        scene: scene,
        selectionIndex: index,
      );

  WebDocsOriginalButtonRoleSurface bind(
    int index,
    DocsOriginalButtonRoleRecipe recipe,
  ) => WebDocsOriginalButtonRoleSurface.bind(
    recipe: recipe,
    originalButtonElement: element(index),
    originalButton: buttons[index],
    requireOriginalRoleCurrent: check(index),
    normalHostSettlement: checkpoint,
  );

  void close() {
    if (_closed) return;
    detach();
    _closed = true;
  }
}

Future<_Mounted> _mount(ClientTester tester, String tag) async {
  final scene = _scene(tag);
  // Exactly one real normal factory call; no replacement selected subtree.
  final content = renderWebScene(scene);
  final buttons = _originalButtons(scene, content);
  expect(buttons, hasLength(tag == 'SizeSpec' ? 6 : 1));
  tester.pumpComponent(
    Component.fragment([
      coui.Style(styles: docsContentTheme().styles),
      coui.CoUIWeb(
        theme: .coui,
        locale: const coui.Locale('ko'),
        child: docsSceneHost(scene, content),
      ),
    ]),
  );
  final clock = Stopwatch()..start();
  Duration remaining() {
    final left = const Duration(seconds: 5) - clock.elapsed;
    if (left <= Duration.zero) {
      throw TimeoutException('Normal original role fixture did not settle');
    }
    return left;
  }

  await web.document.fonts.ready.toDart.timeout(remaining());
  await _twoFrames().timeout(remaining());
  Object checkpoint;
  do {
    checkpoint = await SurfaceRefractionHost.whenSettled(
      timeout: remaining(),
    ).timeout(remaining());
    await settleFiniteCaptureAnimations(
      timeout: remaining(),
    ).timeout(remaining());
    remaining();
  } while (!SurfaceRefractionHost.isCurrentSettlement(checkpoint));
  final mounted = _Mounted(
    scene,
    content,
    buttons,
    checkpoint,
    tester.binding.detachRootComponent,
  );
  addTearDown(mounted.close);
  return mounted;
}

Future<void> _twoFrames() async {
  for (var i = 0; i < 2; i++) {
    final frame = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => frame.complete()).toJS);
    await frame.future;
  }
}

const _phase = 'actual-normal-original-Button-role';

void main() {
  for (final tag in ['SizeSpec', 'Card']) {
    testClient('normal $tag original roles keep all17 and plain leaf', (
      tester,
    ) async {
      final mounted = await _mount(tester, tag);
      for (var index = 0; index < mounted.buttons.length; index++) {
        final recipe = mounted.recipe(index);
        final surface = mounted.bind(index, recipe);
        expect(identical(mounted.bind(index, recipe), surface), true);
        expect(identical(surface.button, mounted.buttons[index]), true);
        expect(
          identical(surface.textElement.component, surface.button.child),
          true,
        );
        expect(
          surface.textLeaf.node.data,
          (surface.button.child as coui.Text).data,
        );
        final read = surface.read(actualPhase: _phase);
        read.requireFor(surface, recipe.request);
        expect(
          read.record.observation.fields.map((field) => field.field),
          PropertyField.values,
        );
        expect(read.record.observation.localEvidence.frameId, isNull);
        expect(read.record.observation.localEvidence.sourceProofId, isNull);
        expect(recipe.request.identity.hasSharedCase, false);
        expect(identical(surface.read(actualPhase: _phase), read), true);
      }
    });

    testClient('normal $tag pre-bind root clone cannot rebaseline', (
      tester,
    ) async {
      final mounted = await _mount(tester, tag);
      final element = mounted.element(0);
      final node = webButtonDom(element).node;
      final parent = node.parentNode!;
      final next = node.nextSibling;
      final clone = node.cloneNode(true);
      final recipe = mounted.recipe(0);
      parent.replaceChild(clone, node);
      try {
        expect(() => mounted.bind(0, recipe), throwsStateError);
      } finally {
        if (identical(clone.parentNode, parent)) {
          parent.replaceChild(node, clone);
        } else {
          parent.insertBefore(node, next);
        }
      }
      expect(() => mounted.bind(0, recipe), throwsStateError);
    });

    for (final control in [
      'root-clone',
      'leaf-clone',
      'reparent',
      'leaf-data',
      'root-attribute',
    ]) {
      testClient('normal $tag observed $control stays retired after restore', (
        tester,
      ) async {
        final mounted = await _mount(tester, tag);
        final recipe = mounted.recipe(0);
        final surface = mounted.bind(0, recipe);
        final completed = surface.read(actualPhase: _phase);
        final history = jsonEncode(completed.record.toJson());
        completed.requireFor(surface, recipe.request);
        late void Function() restore;
        final node = surface.geometry.node;
        switch (control) {
          case 'root-clone':
            final parent = node.parentNode!;
            final clone = node.cloneNode(true);
            parent.replaceChild(clone, node);
            restore = () => parent.replaceChild(node, clone);
          case 'leaf-clone':
            final leaf = surface.textLeaf.node;
            final parent = leaf.parentNode!;
            final clone = leaf.cloneNode(true);
            parent.replaceChild(clone, leaf);
            restore = () => parent.replaceChild(leaf, clone);
          case 'reparent':
            final parent = node.parentNode!;
            final next = node.nextSibling;
            web.document.body!.appendChild(node);
            restore = () => parent.insertBefore(node, next);
          case 'leaf-data':
            final leaf = surface.textLeaf.node;
            final old = leaf.data;
            leaf.data = '$old changed';
            restore = () => leaf.data = old;
          case 'root-attribute':
            const key = 'data-original-role-negative';
            final old = node.getAttribute(key);
            node.setAttribute(key, 'observed');
            restore = () {
              if (old == null) {
                node.removeAttribute(key);
              } else {
                node.setAttribute(key, old);
              }
            };
        }
        try {
          expect(() => surface.read(actualPhase: _phase), throwsStateError);
        } finally {
          restore();
        }
        expect(() => surface.read(actualPhase: _phase), throwsStateError);
        expect(
          () => completed.requireFor(surface, recipe.request),
          throwsStateError,
        );
        expect(jsonEncode(completed.record.toJson()), history);
      });
    }
  }

  testClient('equal-valued foreign request retires new current reads only', (
    tester,
  ) async {
    final mounted = await _mount(tester, 'Card');
    final recipe = mounted.recipe(0);
    final surface = mounted.bind(0, recipe);
    final completed = surface.read(actualPhase: _phase);
    final history = jsonEncode(completed.record.toJson());
    final foreign = DocsSurfaceCaptureRequest.fromJson(recipe.request.toJson());
    expect(() => completed.requireFor(surface, foreign), throwsStateError);
    expect(() => surface.read(actualPhase: _phase), throwsStateError);
    expect(jsonEncode(completed.record.toJson()), history);
  });

  testClient('same-value foreign recipe cannot remint an actual owner', (
    tester,
  ) async {
    final mounted = await _mount(tester, 'Card');
    final recipe = mounted.recipe(0);
    final surface = mounted.bind(0, recipe);
    surface.requireCurrent();
    final foreign = mounted.recipe(0);
    expect(() => mounted.bind(0, foreign), throwsStateError);
    expect(surface.requireCurrent, throwsStateError);
    expect(() => mounted.bind(0, recipe), throwsStateError);
  });

  testClient('disposal rejects cached read but preserves completed record', (
    tester,
  ) async {
    final mounted = await _mount(tester, 'SizeSpec');
    final recipe = mounted.recipe(0);
    final surface = mounted.bind(0, recipe);
    final completed = surface.read(actualPhase: _phase);
    final history = jsonEncode(completed.record.toJson());
    mounted.close();
    expect(surface.componentElement.mounted, false);
    expect(() => surface.read(actualPhase: _phase), throwsStateError);
    expect(
      () => completed.requireFor(surface, recipe.request),
      throwsStateError,
    );
    expect(jsonEncode(completed.record.toJson()), history);
  });

  testClient('foreign role surface cannot borrow another completed read', (
    tester,
  ) async {
    final mounted = await _mount(tester, 'SizeSpec');
    final firstRecipe = mounted.recipe(0);
    final secondRecipe = mounted.recipe(1);
    final first = mounted.bind(0, firstRecipe);
    final second = mounted.bind(1, secondRecipe);
    final completed = first.read(actualPhase: _phase);
    second.read(actualPhase: _phase).requireFor(second, secondRecipe.request);
    final history = jsonEncode(completed.record.toJson());
    expect(
      () => completed.requireFor(second, firstRecipe.request),
      throwsStateError,
    );
    expect(first.requireCurrent, throwsStateError);
    second.requireCurrent();
    expect(jsonEncode(completed.record.toJson()), history);
  });

  // These negative-only public components are deliberately unsupported inputs,
  // never a substituted normal role or a successful source/record fixture.
  for (final child in <Component>[
    const coui.Text.rich(coui.TextSpan(text: 'unsupported rich child')),
    const Component.text('unsupported non-CoUI Text child'),
  ]) {
    testClient('unsupported actual child cannot create a consumed record '
        '${child is coui.Text ? "rich" : "non-Text"}', (tester) async {
      final scene = _scene('Card');
      final recipe = DocsOriginalButtonRoleRecipe(
        originalRequest: _request(scene),
        scene: scene,
        selectionIndex: 0,
      );
      final button = coui.Button(child: child);
      tester.pumpComponent(coui.CoUIWeb(theme: .coui, child: button));
      await _twoFrames();
      final checkpoint = await SurfaceRefractionHost.whenSettled(
        timeout: const Duration(seconds: 5),
      );
      final element = find.byComponent(button).evaluate().single;
      void current() {
        if (!element.mounted || !identical(element.component, button)) {
          throw StateError('Unsupported control source changed');
        }
      }

      expect(
        () => WebDocsOriginalButtonRoleSurface.bind(
          recipe: recipe,
          originalButtonElement: element,
          originalButton: button,
          requireOriginalRoleCurrent: current,
          normalHostSettlement: checkpoint,
        ),
        throwsA(
          isA<UnsupportedError>().having(
            (error) => error.message,
            'reason',
            'DOCS_ORIGINAL_BUTTON_ROLE_NON_PLAIN_TEXT_CHILD',
          ),
        ),
      );
    });
  }

  testClient('plain Text with a foreign actual Element is an owner failure', (
    tester,
  ) async {
    final mounted = await _mount(tester, 'SizeSpec');
    final recipe = mounted.recipe(0);
    final foreign = mounted.element(1);
    expect(
      () => WebDocsOriginalButtonRoleSurface.bind(
        recipe: recipe,
        originalButtonElement: foreign,
        originalButton: mounted.buttons[0],
        requireOriginalRoleCurrent: mounted.check(1),
        normalHostSettlement: mounted.checkpoint,
      ),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'reason',
          'DOCS_ORIGINAL_BUTTON_ROLE_ACTUAL_OWNER_CHANGED',
        ),
      ),
    );
    // A failed binding cannot use corrected arguments to remint that owner.
    expect(() => mounted.bind(1, mounted.recipe(1)), throwsStateError);
  });

  testClient('reentrant initial binding cannot recover after caught error', (
    tester,
  ) async {
    final mounted = await _mount(tester, 'Card');
    final recipe = mounted.recipe(0);
    final element = mounted.element(0);
    var calls = 0;
    void current() {
      mounted.check(0)();
      if (++calls == 1) {
        expect(
          () => WebDocsOriginalButtonRoleSurface.bind(
            recipe: recipe,
            originalButtonElement: element,
            originalButton: mounted.buttons[0],
            requireOriginalRoleCurrent: current,
            normalHostSettlement: mounted.checkpoint,
          ),
          throwsStateError,
        );
      }
    }

    expect(
      () => WebDocsOriginalButtonRoleSurface.bind(
        recipe: recipe,
        originalButtonElement: element,
        originalButton: mounted.buttons[0],
        requireOriginalRoleCurrent: current,
        normalHostSettlement: mounted.checkpoint,
      ),
      throwsStateError,
    );
    expect(() => mounted.bind(0, recipe), throwsStateError);
  });

  testClient('caught currentness reentry permanently retires the surface', (
    tester,
  ) async {
    final mounted = await _mount(tester, 'Card');
    final recipe = mounted.recipe(0);
    WebDocsOriginalButtonRoleSurface? surface;
    var reenter = false;
    void current() {
      mounted.check(0)();
      if (reenter) expect(surface!.requireCurrent, throwsStateError);
    }

    final bound = surface = WebDocsOriginalButtonRoleSurface.bind(
      recipe: recipe,
      originalButtonElement: mounted.element(0),
      originalButton: mounted.buttons[0],
      requireOriginalRoleCurrent: current,
      normalHostSettlement: mounted.checkpoint,
    );
    final completed = bound.read(actualPhase: _phase);
    final history = jsonEncode(completed.record.toJson());
    reenter = true;
    expect(bound.requireCurrent, throwsStateError);
    reenter = false;
    expect(bound.requireCurrent, throwsStateError);
    expect(jsonEncode(completed.record.toJson()), history);
  });

  testClient('changed phase rejects without replacing completed history', (
    tester,
  ) async {
    final mounted = await _mount(tester, 'Card');
    final recipe = mounted.recipe(0);
    final surface = mounted.bind(0, recipe);
    final completed = surface.read(actualPhase: _phase);
    final history = jsonEncode(completed.record.toJson());
    expect(() => surface.read(actualPhase: 'foreign-phase'), throwsStateError);
    expect(() => surface.read(actualPhase: _phase), throwsStateError);
    expect(jsonEncode(completed.record.toJson()), history);
  });
}

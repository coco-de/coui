import 'dart:convert';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/flutter_card_view.dart';
import 'package:docs_core/internal/preview/flutter_stage.dart';
import 'package:docs_core/internal/preview/native_docs_tag.dart';
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:flutter/rendering.dart' show RenderDecoratedBox;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../app/docs_app/test/parity/docs_scene_frame_raster.dart';
import '../../../../tool/parity/src/manifest/capture_probes.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/model/parity_theme.dart';
import '../../../../tool/parity/src/model/parity_tier.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../../../../tool/parity/src/source/docs_original_button_role.dart';
import 'docs_button_consumed_sample.dart';
import 'docs_button_consumed_surface.dart';
import 'docs_original_button_role_surface.dart';

typedef _Role = ({Element element, coui.Button button});
typedef _Roles = ({RenderBox frame, List<_Role> buttons});

// Genuine Markdown scenes and the existing app registry mount are used below.
// Epochs/digests and checkpoints here are synthetic unit inputs, not evidence
// that the current source, fonts, viewport or two platforms are authenticated.
DocsSurfaceCaptureRequest _request(DocsScene scene) {
  final key =
      'button-${scene.reference}-${ParityTheme.light.name}-'
      '${coui.CoreSurfaceStyleId.defaultId.name}';
  final entry = MatrixEntry(
    component: 'button',
    variant: scene.reference,
    theme: ParityTheme.light,
    surfaceStyle: coui.CoreSurfaceStyleId.defaultId,
    tier: ParityTier.t1,
    probes: captureProbes(
      key: key,
      component: 'button',
      variant: scene.reference,
      flutterClassName: scene.flutterOwnerType,
      docsScene: scene,
    ),
  );
  return DocsSurfaceCaptureRequest(
    captureId: 'SYNTHETIC-original-Native-Button-roles',
    descriptor: entry.toJson(),
    identity: DocsSurfaceIdentity(
      quantityId: DocsCaptureSurface.quantity,
      recipeVersion: 1,
      sceneValueSha256: docsSurfaceBytesSha256(utf8.encode(scene.identity)),
      descriptorSha256: docsSurfaceJsonSha256(entry.toJson()),
      sourceHead: 'a' * 40,
      sourceTree: 'b' * 40,
      sharedCaseId: null,
      sharedCaseSha256: null,
    ),
    context: DocsSurfaceContext(
      themeMode: 'light',
      style: coui.CoreSurfaceStyleId.defaultId.name,
      interactionCase: 'original-initial-props',
      semanticCheckpoint: 'synthetic-unit-input-only',
      settlingPolicy: 'actual-widget-test-pump-and-settle',
      constraintPolicyId: 'ordinary-Native-stage-unpaired',
      constraintParameters: {},
    ),
    dependencies: {
      for (final field in PropertyField.values)
        field: switch (field) {
          PropertyField.borderColor => {PropertyField.borderWidthPx},
          PropertyField.outlineOffsetPx => {PropertyField.outlineWidthPx},
          _ => <PropertyField>{},
        },
    },
  );
}

List<Element> _children(Element element) {
  final children = <Element>[];
  element.visitChildren(children.add);
  return children;
}

// This is a fixture lookup through the actual normal return's public edges,
// not a second Button factory or a search by text, style, dimensions or value.
_Roles _roles(WidgetTester tester, String tag) {
  if (tag == 'SizeSpec') {
    final normal = tester.element(find.byType(FlutterDocsSizeSpec));
    final column = _children(normal).single;
    final preview = _children(column).first;
    final padding = _children(preview).single;
    final wrap = _children(padding).single;
    final rows = _children(wrap);
    expect(column.widget, isA<Column>());
    expect(preview.widget, isA<DecoratedBox>());
    expect(padding.widget, isA<Padding>());
    expect(wrap.widget, isA<Wrap>());
    expect(rows, hasLength(6));
    return (
      frame: preview.findRenderObject()! as RenderBox,
      buttons: [
        for (final row in rows)
          (
            element: _children(row).first,
            button: _children(row).first.widget as coui.Button,
          ),
      ],
    );
  }
  final normal = tester.element(find.byType(FlutterDocsCardsLayout));
  final layout = _children(normal).single;
  final wrap = _children(layout).single;
  final wrapper = _children(wrap).single;
  final declaration = _children(wrapper).single;
  final cardElement = _children(declaration).single;
  final card = cardElement.widget as coui.Card;
  final media = card.media! as DocsStage;
  final mediaElement = tester.element(find.byWidget(media));
  final constrained = _children(mediaElement).single;
  final containerElement = _children(constrained).single;
  final container = containerElement.widget as Container;
  final center = container.child! as Center;
  final centerElement = tester.element(find.byWidget(center));
  final buttonElement = _children(centerElement).single;
  expect(wrapper.widget, isA<SizedBox>());
  expect(center.child, same(buttonElement.widget));
  return (
    frame: wrapper.findRenderObject()! as RenderBox,
    buttons: [
      (element: buttonElement, button: buttonElement.widget as coui.Button),
    ],
  );
}

final class _Mounted {
  _Mounted(
    this.tester,
    this.scene,
    this.frame,
    this.roles,
    this.originalRequest,
  );
  final WidgetTester tester;
  final DocsScene scene;
  final NativeDocsSceneFrameMount frame;
  final _Roles roles;
  final DocsSurfaceCaptureRequest originalRequest;

  DocsOriginalButtonRoleRecipe recipe(int index) =>
      DocsOriginalButtonRoleRecipe(
        originalRequest: originalRequest,
        scene: scene,
        selectionIndex: index,
      );

  void requireRoleCurrent(int index, _Role role) {
    frame.requireCurrent();
    final current = _roles(tester, scene.tag);
    if (!identical(current.frame, roles.frame) ||
        !identical(current.buttons[index].element, role.element) ||
        !identical(current.buttons[index].button, role.button)) {
      throw StateError('UNIT_ORIGINAL_NORMAL_ROLE_CHANGED');
    }
  }

  NativeDocsOriginalButtonRoleSurface bind(int index) {
    final original = roles.buttons[index];
    return NativeDocsOriginalButtonRoleSurface.bind(
      recipe: recipe(index),
      originalButtonElement: original.element,
      originalButton: original.button,
      frameCoordinateRoot: roles.frame,
      requireOriginalRoleCurrent: () => requireRoleCurrent(index, original),
    );
  }
}

Future<_Mounted> _mount(WidgetTester tester, String tag) async {
  final scene = readDocsScenes('button').singleWhere(
    (scene) =>
        scene.tag == tag &&
        (tag != 'Card' || scene.attributes['title'] == 'rectangle'),
  );
  final originalTag = DocsTag(
    name: tag,
    attributes: scene.nativeCardAttributes ?? scene.attributes,
    innerMarkdown: scene.nativeCardBody,
  );
  final frame = NativeDocsSceneFrameMount(originalTag: originalTag);
  final incomingPhysicalSize = tester.view.physicalSize;
  final incomingDevicePixelRatio = tester.view.devicePixelRatio;
  addTearDown(() {
    frame.close();
    tester.view.physicalSize = incomingPhysicalSize;
    tester.view.devicePixelRatio = incomingDevicePixelRatio;
  });
  // The existing normal app fixture's predeclared unit-test context. These
  // measurements are never used to select a fitting viewport or expected value.
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    coui.CoUIApp(
      theme: coui.ThemeData.fromCore(coui.CoreThemePresets.light),
      scaling: .desktop,
      home: SingleChildScrollView(child: frame.widget),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  frame.bindCurrent();
  expect(frame.normalFactoryCalls, 1);
  return _Mounted(tester, scene, frame, _roles(tester, tag), _request(scene));
}

void main() {
  testWidgets('opacity owner path never visits supplied slot interiors', (
    tester,
  ) async {
    // Boundary fixture only, never an original documentation-source witness.
    final leadingProbe = _OpaqueSlotProbe();
    final trailingProbe = _OpaqueSlotProbe();
    final leading = _OpaqueSlot(leadingProbe);
    final trailing = _OpaqueSlot(trailingProbe);
    final button = coui.Button(
      leading: leading,
      trailing: trailing,
      child: const coui.Text('label'),
      onPressed: () {},
    );
    await tester.pumpWidget(
      coui.CoUIApp(
        theme: coui.ThemeData.fromCore(coui.CoreThemePresets.light),
        scaling: .desktop,
        home: Center(child: button),
      ),
    );
    await tester.pumpAndSettle();
    final component = tester.element(find.byWidget(button));
    final leadingElement = tester.element(find.byWidget(leading));
    final trailingElement = tester.element(find.byWidget(trailing));
    final painted = nativeButtonProductionPaint(component, button);
    leadingProbe.closed = true;
    trailingProbe.closed = true;
    try {
      // Prove that either accidental descent is observable and fails.
      expect(() => leadingElement.visitChildren((_) {}), throwsStateError);
      expect(() => trailingElement.visitChildren((_) {}), throwsStateError);
      leadingProbe.visits = 0;
      trailingProbe.visits = 0;
      NativeButtonConsumedOpacityPath.bind(
        component: component,
        button: button,
        geometry: component.findRenderObject()! as RenderBox,
        paintElement: painted,
        paint: painted.renderObject! as RenderDecoratedBox,
      ).requireCurrent();
      expect(leadingProbe.visits, 0);
      expect(trailingProbe.visits, 0);
    } finally {
      leadingProbe.closed = false;
      trailingProbe.closed = false;
    }
  });

  for (final tag in ['SizeSpec', 'Card']) {
    testWidgets('original $tag roles consume all17 existing channels', (
      tester,
    ) async {
      final input = await _mount(tester, tag);
      final originalRequest = jsonEncode(input.originalRequest.toJson());
      final requests = <DocsSurfaceCaptureRequest>[];
      for (final (index, original) in input.roles.buttons.indexed) {
        final surface = input.bind(index);
        final read = surface.read(actualPhase: 'actual-widget-role-read')
          ..requireFor(surface, surface.recipe.request);
        requests.add(surface.recipe.request);
        expect(surface.button, same(original.button));
        expect(surface.componentElement, same(original.element));
        expect(surface.captureCoordinateRoot, same(input.roles.frame));
        expect(read.sample.surface, same(surface));
        expect(read.padding.surface, same(surface));
        expect(
          read.sample.raw['label'],
          (original.button.child as coui.Text).data,
        );
        expect(read.sample.raw['widthPx'], surface.geometry.size.width);
        expect(read.sample.raw['heightPx'], surface.geometry.size.height);
        expect(
          read.record.observation.fields.map((field) => field.field),
          orderedEquals(PropertyField.values),
        );
        expect(read.sample.values.length + read.sample.unproved.length, 17);
        expect(
          read.sample.values.keys.any(read.sample.unproved.containsKey),
          false,
        );
        expect(read.record.observation.identity.hasSharedCase, false);
        expect(read.record.observation.localEvidence.frameId, isNull);
        expect(read.record.observation.localEvidence.sourceProofId, isNull);
        expect(
          surface.recipe.request.descriptor,
          input.originalRequest.descriptor,
        );
        expect(surface.recipe.request.key, input.originalRequest.key);
        final evidence = read.record.readEvent!['ownerEvidence']! as Map;
        expect(
          evidence['sourceRole'],
          tag == 'SizeSpec' ? 'size-row:$index.preview' : 'card-preview',
        );
        expect(evidence['selectionIndex'], index);
        for (final flag in NativeDocsSceneFrameMount.unproved.keys) {
          expect(evidence[flag], false);
        }
        expect(
          DocsSurfaceCaptureRecord.fromJson(
            read.record.toJson(),
            request: surface.recipe.request,
          ).toJson(),
          read.record.toJson(),
        );
        expect(
          surface.read(actualPhase: 'actual-widget-role-read'),
          same(read),
        );
      }
      expect(requests.map((request) => request.key).toSet(), {
        input.originalRequest.key,
      });
      expect(
        requests.map((request) => request.sha256).toSet(),
        hasLength(requests.length),
      );
      expect(jsonEncode(input.originalRequest.toJson()), originalRequest);
      input.frame.requireCurrent();
      expect(input.frame.normalFactoryCalls, 1);
    });
  }

  testWidgets('foreign role and frame cannot replace original owners', (
    tester,
  ) async {
    final input = await _mount(tester, 'SizeSpec');
    final original = input.roles.buttons.first;
    final other = input.roles.buttons[1];
    expect(
      () => NativeDocsOriginalButtonRoleSurface.bind(
        recipe: input.recipe(0),
        originalButtonElement: other.element,
        originalButton: other.button,
        frameCoordinateRoot: input.roles.frame,
        requireOriginalRoleCurrent: () => input.requireRoleCurrent(0, other),
      ),
      throwsStateError,
    );
    final healthy = input.bind(0);
    expect(
      () => NativeDocsOriginalButtonRoleSurface.bind(
        recipe: input.recipe(0),
        originalButtonElement: original.element,
        originalButton: original.button,
        frameCoordinateRoot: healthy.text,
        requireOriginalRoleCurrent: () => input.requireRoleCurrent(0, original),
      ),
      throwsStateError,
    );
    healthy.requireCurrent();
  });

  testWidgets('foreign samples and copied role requests are refused', (
    tester,
  ) async {
    final input = await _mount(tester, 'SizeSpec');
    final first = input.bind(0);
    final second = input.bind(1);
    final read = first.read(actualPhase: 'actual-widget-role-read');
    final foreign = second.read(actualPhase: 'actual-widget-role-read');
    expect(
      () => NativeButtonConsumedSample.read(first, padding: foreign.padding),
      throwsStateError,
    );
    expect(
      () => read.requireFor(second, first.recipe.request),
      throwsStateError,
    );
    final copied = DocsSurfaceCaptureRequest.fromJson(
      first.recipe.request.toJson(),
    );
    final retained = jsonEncode(read.record.toJson());
    expect(
      () => first.read(actualPhase: 'actual-widget-role-read', request: copied),
      throwsStateError,
    );
    expect(() => read.requireFor(first, copied), throwsStateError);
    expect(first.requireCurrent, throwsStateError);
    expect(jsonEncode(read.record.toJson()), retained);
    second.requireCurrent();
  });

  testWidgets('observed production paint drift stays retired after restore', (
    tester,
  ) async {
    final input = await _mount(tester, 'SizeSpec');
    final surface = input.bind(0);
    final read = surface.read(actualPhase: 'actual-widget-role-read');
    final retained = jsonEncode(read.record.toJson());
    final before = surface.paint.decoration;
    try {
      surface.paint.decoration = (before as BoxDecoration).copyWith(
        color: const Color(0xFF123456),
      );
      expect(
        () => read.requireFor(surface, surface.recipe.request),
        throwsStateError,
      );
    } finally {
      surface.paint.decoration = before;
      await tester.pumpAndSettle();
    }
    expect(surface.requireCurrent, throwsStateError);
    expect(
      () => surface.read(actualPhase: 'actual-widget-role-read'),
      throwsStateError,
    );
    expect(jsonEncode(read.record.toJson()), retained);
    expect(input.frame.normalFactoryCalls, 1);
  });

  testWidgets('observed paragraph drift stays retired after restore', (
    tester,
  ) async {
    final input = await _mount(tester, 'Card');
    final surface = input.bind(0);
    final read = surface.read(actualPhase: 'actual-widget-role-read');
    final retained = jsonEncode(read.record.toJson());
    final before = surface.text.text;
    final span = before as TextSpan;
    try {
      surface.text.text = TextSpan(
        text: span.text,
        children: span.children,
        style: (span.style ?? const TextStyle()).copyWith(
          color: const Color(0xFF123456),
        ),
      );
      expect(
        () => read.requireFor(surface, surface.recipe.request),
        throwsStateError,
      );
    } finally {
      surface.text.text = before;
      await tester.pumpAndSettle();
    }
    expect(surface.requireCurrent, throwsStateError);
    expect(jsonEncode(read.record.toJson()), retained);
  });

  testWidgets('same-size consumed padding drift cannot replace a cached read', (
    tester,
  ) async {
    final input = await _mount(tester, 'SizeSpec');
    final surface = input.bind(0);
    final read = surface.read(actualPhase: 'actual-widget-role-read');
    final retained = jsonEncode(read.record.toJson());
    final padding = read.padding.renderPadding;
    final before = padding.padding;
    final insets = read.padding.renderedPadding;
    try {
      padding.padding = EdgeInsets.fromLTRB(
        insets.left + 1,
        insets.top,
        insets.right - 1,
        insets.bottom,
      );
      await tester.pump();
      expect(
        () => read.requireFor(surface, surface.recipe.request),
        throwsStateError,
      );
    } finally {
      padding.padding = before;
      await tester.pumpAndSettle();
    }
    expect(surface.requireCurrent, throwsStateError);
    expect(jsonEncode(read.record.toJson()), retained);
  });

  testWidgets('caller revocation cannot revive after equal restoration', (
    tester,
  ) async {
    final input = await _mount(tester, 'SizeSpec');
    final original = input.roles.buttons.first;
    var current = true;
    final surface = NativeDocsOriginalButtonRoleSurface.bind(
      recipe: input.recipe(0),
      originalButtonElement: original.element,
      originalButton: original.button,
      frameCoordinateRoot: input.roles.frame,
      requireOriginalRoleCurrent: () {
        input.requireRoleCurrent(0, original);
        if (!current) throw StateError('UNIT_CALLER_ROLE_REVOKED');
      },
    );
    final read = surface.read(actualPhase: 'actual-widget-role-read');
    current = false;
    expect(surface.requireCurrent, throwsStateError);
    current = true;
    expect(
      () => read.requireFor(surface, surface.recipe.request),
      throwsStateError,
    );
  });

  testWidgets('caller reentry permanently retires the held surface', (
    tester,
  ) async {
    final input = await _mount(tester, 'Card');
    final original = input.roles.buttons.single;
    var reenter = false;
    late NativeDocsOriginalButtonRoleSurface surface;
    surface = NativeDocsOriginalButtonRoleSurface.bind(
      recipe: input.recipe(0),
      originalButtonElement: original.element,
      originalButton: original.button,
      frameCoordinateRoot: input.roles.frame,
      requireOriginalRoleCurrent: () {
        input.requireRoleCurrent(0, original);
        if (reenter) surface.requireCurrent();
      },
    );
    surface.read(actualPhase: 'actual-widget-role-read');
    reenter = true;
    expect(surface.requireCurrent, throwsStateError);
    reenter = false;
    expect(surface.requireCurrent, throwsStateError);
  });

  testWidgets('equal public Button replacement does not rebind a held role', (
    tester,
  ) async {
    final input = await _mount(tester, 'SizeSpec');
    final original = input.roles.buttons.first;
    final surface = input.bind(0);
    final read = surface.read(actualPhase: 'actual-widget-role-read');
    try {
      original.element.owner!.buildScope(original.element, () {
        original.element.update(original.button.copyWith());
      });
      expect(
        () => read.requireFor(surface, surface.recipe.request),
        throwsStateError,
      );
    } finally {
      original.element.owner!.buildScope(original.element, () {
        original.element.update(original.button);
      });
      await tester.pumpAndSettle();
    }
    expect(surface.requireCurrent, throwsStateError);
    expect(input.frame.normalFactoryCalls, 1);
  });

  for (final child in <Widget>[
    const coui.Text.rich(TextSpan(text: 'rich supplied child')),
    const SizedBox(),
  ]) {
    testWidgets(
      'unsupported supplied child has no substituted read ${child.runtimeType}',
      (
        tester,
      ) async {
        final input = await _mount(tester, 'SizeSpec');
        final original = input.roles.buttons.first;
        final unsupported = original.button.copyWith(child: child);
        try {
          // An intentionally non-original negative, updated through the public
          // Element API. It must fail before a sampler or fallback can run.
          original.element.owner!.buildScope(original.element, () {
            original.element.update(unsupported);
          });
          expect(
            () => NativeDocsOriginalButtonRoleSurface.bind(
              recipe: input.recipe(0),
              originalButtonElement: original.element,
              originalButton: unsupported,
              frameCoordinateRoot: input.roles.frame,
              requireOriginalRoleCurrent: () {},
            ),
            throwsA(
              isA<UnsupportedError>().having(
                (error) => error.message,
                'message',
                'DOCS_ORIGINAL_BUTTON_ROLE_UNSUPPORTED: non-plain Button child',
              ),
            ),
          );
        } finally {
          original.element.owner!.buildScope(original.element, () {
            original.element.update(original.button);
          });
          await tester.pumpAndSettle();
        }
      },
    );
  }

  testWidgets('unmount retains history without a new successful read', (
    tester,
  ) async {
    final input = await _mount(tester, 'Card');
    final surface = input.bind(0);
    final read = surface.read(actualPhase: 'actual-widget-role-read');
    final retained = jsonEncode(read.record.toJson());
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(surface.componentElement.mounted, false);
    expect(
      () => read.requireFor(surface, surface.recipe.request),
      throwsStateError,
    );
    expect(jsonEncode(read.record.toJson()), retained);
  });
}

// Public Element lifecycle instrumentation; no private State or render getter.
final class _OpaqueSlotProbe {
  bool closed = false;
  int visits = 0;
}

final class _OpaqueSlot extends StatelessWidget {
  const _OpaqueSlot(this.probe);
  final _OpaqueSlotProbe probe;

  @override
  StatelessElement createElement() => _OpaqueSlotElement(this);

  @override
  Widget build(BuildContext context) => const SizedBox.square(dimension: 16);
}

final class _OpaqueSlotElement extends StatelessElement {
  _OpaqueSlotElement(_OpaqueSlot super.widget);

  @override
  void visitChildren(ElementVisitor visitor) {
    final probe = (widget as _OpaqueSlot).probe;
    if (probe.closed) {
      probe.visits++;
      throw StateError('UNIT_OPAQUE_SLOT_INTERIOR_VISITED');
    }
    super.visitChildren(visitor);
  }
}

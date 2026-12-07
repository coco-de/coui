import 'dart:convert';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/model/docs_measurement_frame.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/model/parity_theme.dart';
import '../../../../tool/parity/src/model/parity_tier.dart';
import '../../../../tool/parity/src/model/probe_spec.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../helpers/test_app.dart';
import 'docs_capture_padding.dart';
import 'docs_capture_sample.dart';
import 'docs_capture_surface.dart';
import 'docs_measurement_frame.dart';

typedef _Input = ({
  NativeDocsMeasurementFrame frame,
  GlobalKey key,
  DocsScene scene,
});

// The Markdown parser and normal factory are real. Source/hash metadata below
// is deliberately synthetic: these controls test identity, not authentication.
_Input _input({bool dark = false}) {
  final scene = readDocsScenes(
    'button',
  ).firstWhere((s) => s.tag == 'Playground');
  final theme = dark ? ParityTheme.dark : ParityTheme.light;
  final entry = MatrixEntry(
    component: 'button',
    variant: scene.reference,
    theme: theme,
    surfaceStyle: coui.CoreSurfaceStyleId.defaultId,
    tier: ParityTier.t1,
    probes: [
      rootProbeSpec(
        key: 'button-${scene.reference}-${theme.name}-defaultStyle',
        flutterClassName: scene.flutterOwnerType,
      ),
    ],
  );
  final request = DocsSurfaceCaptureRequest(
    captureId: 'SYNTHETIC-original-return-owner-controls',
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
      themeMode: theme.name,
      style: entry.surfaceStyle.name,
      interactionCase: 'original-initial-props',
      semanticCheckpoint: 'widget-test-only',
      settlingPolicy: 'actual-pump-and-settle',
      constraintPolicyId: 'original-view',
      constraintParameters: {},
    ),
    dependencies: {
      for (final f in PropertyField.values)
        f: switch (f) {
          PropertyField.borderColor => {PropertyField.borderWidthPx},
          PropertyField.outlineOffsetPx => {PropertyField.outlineWidthPx},
          _ => <PropertyField>{},
        },
    },
  );
  DocsMeasurementSource source(String symbol) => DocsMeasurementSource(
    repoPath: 'tool/test_declarations/$symbol.dart',
    sha256: 'c' * 64,
    symbol: symbol,
  );
  final book = DocsMeasurementFrameBook(
    originalBook: DocsSurfaceCaptureBook(
      manifestSha256: 'd' * 64,
      captureId: request.captureId,
      requests: [request],
    ),
    originalEntries: [entry],
    actualManifestSha256: 'd' * 64,
    scenesByVariant: {scene.reference: scene},
    recipe: DocsMeasurementFrameRecipe.closedV1(
      widthContractSource: source('width'),
      framePolicySource: source('frame'),
      backdropTokenSource: source('surfaceContainer'),
      platformInputs: {
        for (final platform in ['flutter', 'web'])
          platform: DocsMeasurementPlatformInputs(
            selectionFactory: source('${platform}Selection'),
            themeOrigin: source('${platform}Theme'),
            localeOrigin: source('${platform}Locale'),
            surfaceStyleOrigin: source('${platform}Style'),
            backdropResolver: source('${platform}Backdrop'),
          ),
      },
    ),
  );
  final key = GlobalKey();
  return (
    frame: NativeDocsMeasurementFrame.create(
      frameCase: book.caseFor(entry),
      scene: scene,
      key: key,
    ),
    key: key,
    scene: scene,
  );
}

Future<NativeDocsMeasurementFrameWitness> _mount(
  WidgetTester tester,
  _Input input, {
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 1200);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    KeyedSubtree(
      key: UniqueKey(),
      child: buildTestApp(
        input.frame.widget,
        theme: coui.ThemeData.fromCore(
          dark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return input.frame.bind(hostElement: input.key.currentContext! as Element);
}

NativeDocsCaptureSurface _bind(
  _Input input,
  NativeDocsMeasurementFrameWitness witness,
) => NativeDocsCaptureSurface.bindMeasurementFrame(
  contract: DocsCaptureSurface(input.scene, sourceComponent: 'button'),
  witness: witness,
);

NativeDocsCaptureSample _sample(NativeDocsCaptureSurface surface) =>
    NativeDocsCaptureSample.read(
      surface,
      padding: NativeDocsCapturePadding.bind(surface: surface),
    );

void _update(Element element, Widget replacement) {
  final owner = element.owner;
  if (owner == null) fail('Healthy mounted BuildOwner required');
  owner.buildScope(element, () => element.update(replacement));
}

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'authored frame binds actual Button roles and used channels, dark=$dark',
      (tester) async {
        final input = _input(dark: dark);
        final witness = await _mount(tester, input, dark: dark);
        final surface = _bind(input, witness);
        final sample = _sample(surface);
        expect(
          surface.entryKind,
          DocsCaptureSurfaceEntryKind.authoredMeasurementFrame,
        );
        expect(surface.componentElement, same(witness.returnElement));
        expect(surface.button, same(input.frame.originalReturn));
        expect(surface.captureCoordinateRoot, same(witness.frame));
        expect(() => surface.receipt, throwsStateError);
        expect(
          surface.text.text.toPlainText(),
          input.scene.selections.single.label,
        );
        expect(surface.text, isA<RenderParagraph>());
        expect(
          sample.values.length + sample.unproved.length,
          PropertyField.values.length,
        );
        expect(
          sample.raw['componentToCaptureTransform'],
          surface.geometry.getTransformTo(witness.frame).storage.toList(),
        );
        expect(input.frame.normalFactoryCalls, 1);
        expect(surface.layoutBoundsProveWholePaintExtent, isFalse);
        surface.requireCurrent();
        sample.requireCurrent();
        expect(
          _bind(input, witness).componentElement,
          same(surface.componentElement),
        );
        expect(input.frame.normalFactoryCalls, 1);
      },
    );
  }

  testWidgets('equal foreign return rejects cached and fresh frame entry', (
    tester,
  ) async {
    final input = _input();
    final witness = await _mount(tester, input);
    final surface = _bind(input, witness)..requireCurrent();
    _update(surface.componentElement, surface.button.copyWith());
    await tester.pump();
    expect(surface.requireCurrent, throwsStateError);
    expect(() => _bind(input, witness), throwsStateError);
    expect(input.frame.normalFactoryCalls, 1);
  });

  testWidgets(
    'same Widget at a new mount cannot borrow old Element/render evidence',
    (tester) async {
      final input = _input();
      final witness = await _mount(tester, input);
      final surface = _bind(input, witness);
      final oldElement = surface.componentElement;
      final oldRender = surface.geometry;
      surface.requireCurrent();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(buildTestApp(input.frame.widget));
      await tester.pumpAndSettle();
      final actual = tester.element(find.byWidget(input.frame.originalReturn));
      expect(actual, isNot(same(oldElement)));
      expect(actual.findRenderObject(), isNot(same(oldRender)));
      expect(surface.requireCurrent, throwsStateError);
      expect(
        () =>
            input.frame.bind(hostElement: input.key.currentContext! as Element),
        throwsStateError,
      );
      expect(input.frame.normalFactoryCalls, 1);
    },
  );

  testWidgets(
    'equal paint declaration on the same render object '
    'invalidates cached ownership',
    (tester) async {
      final input = _input();
      final surface = _bind(input, await _mount(tester, input));
      final original = surface.paintElement.widget as DecoratedBox;
      surface.requireCurrent();
      _update(
        surface.paintElement,
        DecoratedBox(
          decoration: original.decoration,
          position: original.position,
          child: original.child,
        ),
      );
      await tester.pump();
      expect(surface.paintElement.renderObject, same(surface.paint));
      expect(surface.paint.decoration, original.decoration);
      expect(surface.requireCurrent, throwsStateError);
    },
  );

  testWidgets(
    'equal final used span cannot borrow the original consumed span identity',
    (tester) async {
      final input = _input();
      final surface = _bind(input, await _mount(tester, input));
      final sample = _sample(surface)..requireCurrent();
      final original = surface.text.text as TextSpan;
      final foreign = TextSpan(
        text: original.text,
        style: original.style,
        children: original.children,
      );
      // The public setter deliberately retains an equal value. A distinct
      // intermediate negative input installs the equal final span.
      surface.text.text = const TextSpan(
        text: 'temporary negative-control input',
      );
      surface.text.text = foreign;
      await tester.pump();
      expect(surface.text.text, same(foreign));
      expect(surface.text.text.toPlainText(), original.toPlainText());
      expect(sample.requireCurrent, throwsStateError);
    },
  );

  for (final duplicate in [false, true]) {
    testWidgets(
      'frame owner rejects ${duplicate ? 'duplicate' : 'reparented'} '
      'actual return',
      (tester) async {
        final input = _input();
        final witness = await _mount(tester, input);
        final surface = _bind(input, witness)..requireCurrent();
        final child = input.frame.originalReturn;
        _update(
          witness.seatElement,
          Center(
            child: duplicate
                ? Row(children: [child, child])
                : Padding(padding: EdgeInsets.zero, child: child),
          ),
        );
        await tester.pump();
        if (duplicate) expect(find.byWidget(child), findsNWidgets(2));
        expect(surface.requireCurrent, throwsStateError);
        expect(() => _bind(input, witness), throwsStateError);
        expect(input.frame.normalFactoryCalls, 1);
      },
    );
  }

  testWidgets(
    'used RenderPadding mutation is not a declared padding observation',
    (tester) async {
      final input = _input();
      final surface = _bind(input, await _mount(tester, input));
      final padding = NativeDocsCapturePadding.bind(surface: surface);
      final sample = NativeDocsCaptureSample.read(surface, padding: padding)
        ..requireCurrent();
      final before = padding.renderPadding.padding.resolve(
        padding.textDirection,
      );
      expect(before.bottom, greaterThan(1));
      // Keep total insets and outer dimensions while changing consumed padding.
      // Owner-currentness must remain a healthy precondition.
      padding.renderPadding.padding = EdgeInsets.fromLTRB(
        before.left,
        before.top + 1,
        before.right,
        before.bottom - 1,
      );
      await tester.pump();
      expect(
        padding.renderPadding.padding.resolve(padding.textDirection),
        isNot(before),
      );
      surface.requireCurrent();
      expect(padding.requireCurrent, throwsStateError);
      expect(sample.requireCurrent, throwsStateError);
      expect(
        () => NativeDocsCapturePadding.bind(surface: surface),
        throwsStateError,
      );
    },
  );
}

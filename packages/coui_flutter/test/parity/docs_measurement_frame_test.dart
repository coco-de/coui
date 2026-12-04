import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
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
import 'docs_measurement_frame.dart';

typedef _Fixture = ({
  NativeDocsMeasurementFrame frame,
  GlobalKey key,
  DocsMeasurementFrameBook book,
  DocsScene scene,
});

// Actual parser/normal factory and real mounted edges; synthetic request/source
// metadata exercises receipt mechanics only. No current-manifest/auth claim.
_Fixture _fixture({bool dark = false}) {
  final scene = readDocsScenes('button').firstWhere(
    (scene) => scene.tag == 'Playground',
  );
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
    captureId: 'Native-frame-widget-mechanics',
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
      semanticCheckpoint: 'test-declaration-only',
      settlingPolicy: 'test-pump-and-settle',
      constraintPolicyId: 'test-view-800x1200',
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
  DocsMeasurementSource source(String symbol) => DocsMeasurementSource(
    repoPath: 'tool/test_declarations/$symbol.dart',
    sha256: 'c' * 64,
    symbol: symbol,
  );
  final recipe = DocsMeasurementFrameRecipe.closedV1(
    widthContractSource: source('kCaptureAvailableWidthPx'),
    framePolicySource: source('newFramePolicy'),
    backdropTokenSource: source('surfaceContainer'),
    platformInputs: {
      for (final platform in ['flutter', 'web'])
        platform: DocsMeasurementPlatformInputs(
          selectionFactory: source('${platform}NormalSelection'),
          themeOrigin: source('${platform}OrdinaryTheme'),
          localeOrigin: source('${platform}OrdinaryLocale'),
          surfaceStyleOrigin: source('${platform}OrdinaryStyle'),
          backdropResolver: source('${platform}BackdropResolver'),
        ),
    },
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
    recipe: recipe,
  );
  final key = GlobalKey();
  return (
    frame: NativeDocsMeasurementFrame.create(
      frameCase: book.caseFor(entry),
      scene: scene,
      key: key,
    ),
    key: key,
    book: book,
    scene: scene,
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
}) async {
  await tester.pumpWidget(
    KeyedSubtree(
      key: UniqueKey(),
      child: buildTestApp(
        child,
        theme: coui.ThemeData.fromCore(
          dark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

NativeDocsMeasurementFrameWitness _bind(_Fixture fixture) => fixture.frame.bind(
  hostElement: fixture.key.currentContext! as Element,
);

DocsMeasurementFrameRow _read(NativeDocsMeasurementFrameWitness witness) =>
    witness.read(
      checkpoint: {
        'origin': 'actual widget-test read after pumpAndSettle',
        'sharedCheckpoint': null,
      },
    );

void _updateInBuildScope(Element element, Widget replacement) {
  final owner = element.owner;
  if (owner == null) {
    fail('The healthy mounted target must have a BuildOwner.');
  }
  // Deliberate public Element mutation needs the public framework build scope.
  // This keeps the real rebuild/lock invariants; no debug flags are changed.
  owner.buildScope(element, () => element.update(replacement));
}

void _view(WidgetTester tester, {double devicePixelRatio = 1}) {
  tester.view.devicePixelRatio = devicePixelRatio;
  tester.view.physicalSize = Size(
    800 * devicePixelRatio,
    1200 * devicePixelRatio,
  );
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('normal ${dark ? 'dark' : 'light'} singleton stays natural', (
      tester,
    ) async {
      _view(tester);
      final fixture = _fixture(dark: dark);
      final beforeView = tester.view.physicalSize;
      await _pump(tester, fixture.frame.widget, dark: dark);
      final witness = _bind(fixture);
      final row = _read(witness);
      expect(witness.frame.size, const Size(800, 200));
      expect(witness.pngBoundary.size, witness.frame.size);
      expect(witness.returnElement.widget, same(fixture.frame.originalReturn));
      final button = fixture.frame.originalReturn as coui.Button;
      expect(
        (button.child as coui.Text).data,
        fixture.scene.selections.single.label,
      );
      expect(fixture.frame.normalFactoryCalls, 1);
      final event = row.frameReadEvent!;
      final facts = event['frameFacts']! as Map;
      final inherited = coui.Theme.of(fixture.key.currentContext!);
      final actualBackdrop = inherited.colorScheme
          .resolve(coui.CoreColor.surfaceContainer)
          .toValue();
      expect((facts['resolvedBackdrop']! as Map)['r'], actualBackdrop.r);
      final wire = row.toJson();
      expect(wire['componentFields'], hasLength(17));
      expect(
        (wire['componentFields']! as List).every(
          (field) => (field as Map)['status'] == 'unproved',
        ),
        isTrue,
      );
      expect(wire['sourceAuthenticated'], false);
      expect(wire['pairEligible'], false);
      expect(wire['wholePaintExtentProved'], false);
      expect(wire['cropCorrespondenceProved'], false);
      witness.requireCurrent();
      expect(tester.view.physicalSize, beforeView);
    });
  }

  testWidgets('nonunit Native DPR keeps the original logical viewport', (
    tester,
  ) async {
    _view(tester, devicePixelRatio: 2.5);
    final fixture = _fixture();
    await _pump(tester, fixture.frame.widget);
    final witness = _bind(fixture);
    final row = _read(witness);
    expect(witness.frame.size, const Size(800, 200));
    final facts = row.frameReadEvent!['frameFacts']! as Map;
    final physicalView = facts['physicalView']! as Map;
    expect(physicalView['devicePixelRatio'], 2.5);
    expect(physicalView['physicalSize'], {'width': 2000.0, 'height': 3000.0});
    expect(physicalView['logicalSize'], {'width': 800.0, 'height': 1200.0});
    expect(tester.view.devicePixelRatio, 2.5);
    expect(fixture.frame.normalFactoryCalls, 1);
  });

  testWidgets('height-only viewport change rejects the old case', (
    tester,
  ) async {
    _view(tester);
    final fixture = _fixture();
    await _pump(tester, fixture.frame.widget);
    final witness = _bind(fixture);
    _read(witness);
    tester.view.physicalSize = const Size(800, 1210);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final rejectsViewport = throwsA(
      isA<StateError>().having(
        (error) => error.message,
        'message',
        'DOCS_MEASUREMENT_FRAME_VIEWPORT_CHANGED',
      ),
    );
    expect(() => _read(witness), rejectsViewport);
    expect(() => _read(_bind(fixture)), rejectsViewport);
    expect(tester.view.physicalSize, const Size(800, 1210));
    expect(fixture.frame.normalFactoryCalls, 1);
  });

  testWidgets('wrong ambient brightness rejects the original theme case', (
    tester,
  ) async {
    _view(tester);
    final fixture = _fixture();
    final dark = ValueNotifier(false);
    addTearDown(dark.dispose);
    await tester.pumpWidget(
      ValueListenableBuilder<bool>(
        valueListenable: dark,
        child: fixture.frame.widget,
        builder: (context, isDark, child) => buildTestApp(
          child!,
          theme: coui.ThemeData.fromCore(
            isDark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final witness = _bind(fixture);
    _read(witness);
    dark.value = true;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      coui.Theme.of(fixture.key.currentContext!).coreBrightness.name,
      'dark',
    );
    final rejectsTheme = throwsA(
      isA<StateError>().having(
        (error) => error.message,
        'message',
        'DOCS_MEASUREMENT_FRAME_THEME_MODE_CHANGED',
      ),
    );
    expect(() => _read(witness), rejectsTheme);
    expect(() => _read(_bind(fixture)), rejectsTheme);
    expect(fixture.frame.normalFactoryCalls, 1);
  });

  testWidgets('tall unit child keeps natural height above minimum', (
    tester,
  ) async {
    _view(tester);
    final key = GlobalKey();
    // Deliberately not a normal-scene receipt or a measurement-book read.
    await _pump(
      tester,
      NativeDocsMeasurementFrameLayout(
        key: key,
        child: const SizedBox(width: 90, height: 320),
      ),
    );
    var element = key.currentContext! as Element;
    // Exact layout -> Align -> RepaintBoundary -> ConstrainedBox public path.
    for (var index = 0; index < 3; index++) {
      final children = <Element>[];
      element.visitChildren(children.add);
      element = children.single;
    }
    expect(element.widget, isA<ConstrainedBox>());
    expect(
      (element.findRenderObject()! as RenderBox).size,
      const Size(800, 320),
    );
  });

  testWidgets('equal-valued foreign returned widget rejects cached and fresh', (
    tester,
  ) async {
    _view(tester);
    final fixture = _fixture();
    await _pump(tester, fixture.frame.widget);
    final witness = _bind(fixture);
    _read(witness); // Healthy baseline precedes mutation.
    final original = fixture.frame.originalReturn as coui.Button;
    _updateInBuildScope(witness.returnElement, original.copyWith());
    expect(witness.requireCurrent, throwsStateError);
    expect(() => _bind(fixture), throwsStateError);
    expect(fixture.frame.normalFactoryCalls, 1);
  });

  testWidgets('changed frame policy rejects cached and fresh', (
    tester,
  ) async {
    _view(tester);
    final fixture = _fixture();
    await _pump(tester, fixture.frame.widget);
    final witness = _bind(fixture);
    _read(witness);
    final original = witness.frameElement.widget as ConstrainedBox;
    witness.frameElement.update(
      ConstrainedBox(
        constraints: original.constraints.copyWith(minHeight: 201),
        child: original.child,
      ),
    );
    // A public widget replacement is correctly rejected at the declaration
    // edge before claiming an isolated numeric-policy-guard execution.
    expect(witness.requireCurrent, throwsStateError);
    expect(() => _bind(fixture), throwsStateError);
  });

  testWidgets('equal-valued frame host rejects cached and fresh', (
    tester,
  ) async {
    _view(tester);
    final fixture = _fixture();
    await _pump(tester, fixture.frame.widget);
    final witness = _bind(fixture);
    _read(witness);
    _updateInBuildScope(
      fixture.key.currentContext! as Element,
      NativeDocsMeasurementFrameLayout(
        key: fixture.key,
        child: fixture.frame.originalReturn,
      ),
    );
    expect(witness.requireCurrent, throwsStateError);
    expect(() => _bind(fixture), throwsStateError);
  });

  testWidgets('retained frame reparenting invalidates cached mounted edges', (
    tester,
  ) async {
    _view(tester);
    final fixture = _fixture();
    final move = ValueNotifier(false);
    addTearDown(move.dispose);
    await _pump(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: move,
        child: fixture.frame.widget,
        builder: (context, moved, child) => Stack(
          children: [
            if (moved)
              Padding(padding: const EdgeInsets.only(top: 200), child: child)
            else
              KeyedSubtree(key: const ValueKey('original-seat'), child: child!),
          ],
        ),
      ),
    );
    final witness = _bind(fixture);
    _read(witness);
    final oldElement = fixture.key.currentContext;
    move.value = true;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(fixture.key.currentContext, same(oldElement));
    expect(witness.requireCurrent, throwsStateError);
    expect(fixture.frame.normalFactoryCalls, 1);
  });

  testWidgets('duplicate factory return rejects cached and fresh', (
    tester,
  ) async {
    _view(tester);
    final fixture = _fixture();
    final duplicate = ValueNotifier(false);
    addTearDown(duplicate.dispose);
    await _pump(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: duplicate,
        child: fixture.frame.widget,
        builder: (context, doubled, child) => Stack(
          children: [
            child!,
            if (doubled)
              Positioned(top: 500, child: fixture.frame.originalReturn),
          ],
        ),
      ),
    );
    final witness = _bind(fixture);
    _read(witness);
    duplicate.value = true;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(witness.requireCurrent, throwsStateError);
    expect(() => _bind(fixture), throwsStateError);
    expect(fixture.frame.normalFactoryCalls, 1);
  });

  testWidgets('frame read survives an actual PNG write failure', (
    tester,
  ) async {
    _view(tester);
    final fixture = _fixture();
    await _pump(tester, fixture.frame.widget);
    final witness = _bind(fixture);
    final row = _read(witness);
    final result = await tester.runAsync(() async {
      final image = await witness.pngBoundary.toImage();
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        expect(data, isNotNull);
        final png = data!;
        final temp = await Directory.systemTemp.createTemp('docs-frame-io-');
        try {
          final blocker = File('${temp.path}/regular-file');
          await blocker.writeAsString('Blocks a child pathname.');
          final destination = File('${blocker.path}/frame.png');
          try {
            await destination.writeAsBytes(
              png.buffer.asUint8List(
                png.offsetInBytes,
                png.lengthInBytes,
              ),
            );
            fail('A regular file must not accept a child PNG path.');
          } on FileSystemException catch (error) {
            return row.withPngOutcome(
              status: DocsMeasurementFramePngStatus.failed,
              reason: error.message,
            );
          }
        } finally {
          await temp.delete(recursive: true);
        }
      } finally {
        image.dispose();
      }
    });
    expect(result, isNotNull);
    final failed = result!;
    expect(failed.frameReadStatus, DocsMeasurementFrameReadStatus.read);
    expect(failed.frameReadEvent, same(row.frameReadEvent));
    expect(failed.framePngStatus, DocsMeasurementFramePngStatus.failed);
    const failure = 'Actual PNG write failed.';
    final completed = fixture.book.completeRows(
      platform: 'flutter',
      rows: {fixture.frame.frameCase.key: failed},
      captureFailures: {fixture.frame.frameCase.key: failure},
    );
    expect(completed.single.frameReadEvent, row.frameReadEvent);
    expect(completed.single.captureFailure, failure);
    witness.requireCurrent();
    expect(fixture.frame.normalFactoryCalls, 1);
  });
}

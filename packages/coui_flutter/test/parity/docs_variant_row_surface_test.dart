import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../../../tool/parity/src/manifest/capture_probes.dart';
import '../../../../tool/parity/src/model/docs_scene_body_contract.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/docs_variant_row_body.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/model/parity_theme.dart';
import '../../../../tool/parity/src/model/parity_tier.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../../../../tool/parity/src/source/docs_variant_row_surface.dart';
import '../helpers/test_app.dart';
import 'capture_host.dart';
import 'docs_button_consumed_sample.dart';
import 'docs_selected_root_raster.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_surface.dart';

typedef _Input = ({
  NativeDocsVariantRowBody body,
  DocsVariantRowBodyCase bodyCase,
  DocsScene scene,
});

// Real, unfiltered Button Markdown and normal factories. Request epoch and
// manifest digest remain synthetic unit inputs, not source authentication.
final DocsVariantRowBodyBook _originalBodyBook = _deriveOriginalBodyBook();

DocsVariantRowBodyBook _deriveOriginalBodyBook() {
  final scenes = readDocsScenes('button');
  final entries = <MatrixEntry>[];
  final requests = <DocsSurfaceCaptureRequest>[];
  for (final scene in scenes) {
    for (final theme in ParityTheme.values) {
      for (final style in coui.CoreSurfaceStyleId.values) {
        final key = 'button-${scene.reference}-${theme.name}-${style.name}';
        final entry = MatrixEntry(
          component: 'button',
          variant: scene.reference,
          theme: theme,
          surfaceStyle: style,
          tier: ParityTier.t1,
          probes: captureProbes(
            key: key,
            component: 'button',
            variant: scene.reference,
            flutterClassName: scene.flutterOwnerType,
            docsScene: scene,
          ),
        );
        entries.add(entry);
        requests.add(
          DocsSurfaceCaptureRequest(
            captureId: 'SYNTHETIC-Native-VariantRow-body',
            descriptor: entry.toJson(),
            identity: DocsSurfaceIdentity(
              quantityId: DocsCaptureSurface.quantity,
              recipeVersion: 1,
              sceneValueSha256: docsSurfaceBytesSha256(
                utf8.encode(scene.identity),
              ),
              descriptorSha256: docsSurfaceJsonSha256(entry.toJson()),
              sourceHead: 'a' * 40,
              sourceTree: 'b' * 40,
              sharedCaseId: null,
              sharedCaseSha256: null,
            ),
            context: DocsSurfaceContext(
              themeMode: theme.name,
              style: style.name,
              interactionCase: 'original-initial-props',
              semanticCheckpoint: 'synthetic-input-only',
              settlingPolicy: 'actual-widget-test-pump-and-settle',
              constraintPolicyId: 'ordinary-Native-stage-unpaired',
              constraintParameters: {},
            ),
            dependencies: {
              for (final field in PropertyField.values)
                field: switch (field) {
                  PropertyField.borderColor => {PropertyField.borderWidthPx},
                  PropertyField.outlineOffsetPx => {
                    PropertyField.outlineWidthPx,
                  },
                  _ => <PropertyField>{},
                },
            },
          ),
        );
      }
    }
  }
  final root = findRepoRoot();
  return DocsVariantRowBodyBook(
    originalBook: DocsSurfaceCaptureBook(
      manifestSha256: 'd' * 64,
      captureId: 'SYNTHETIC-Native-VariantRow-body',
      requests: requests,
    ),
    originalEntries: entries,
    actualManifestSha256: 'd' * 64,
    scenesByVariant: {for (final scene in scenes) scene.reference: scene},
    sources: {
      for (final source in kDocsVariantRowBodySourcePaths.entries)
        source.key: _source(source.value, root),
    },
  );
}

DocsSceneBodySource _source(String repoPath, Directory root) {
  final bytes = File.fromUri(root.uri.resolve(repoPath)).readAsBytesSync();
  return DocsSceneBodySource(
    repoPath: repoPath,
    sha256: docsSurfaceBytesSha256(bytes),
    bytes: bytes.length,
  );
}

({DocsVariantRowBodyCase bodyCase, DocsScene scene}) _case({
  bool dark = false,
  String tag = 'VariantRow',
  DocsVariantRowBodyCase? selectedCase,
}) {
  final bodyCase =
      selectedCase ??
      _originalBodyBook.cases.firstWhere(
        (c) =>
            c.originalScene.tag == tag &&
            c.originalRequest.descriptor['theme'] ==
                (dark ? 'dark' : 'light') &&
            c.originalRequest.descriptor['surfaceStyle'] ==
                coui.CoreSurfaceStyleId.defaultId.name,
      );
  // Each control gets a separate actual scene object. A mutation cannot poison
  // the shared immutable whole-book input or a later test's original scene.
  return (bodyCase: bodyCase, scene: bodyCase.originalScene);
}

_Input _input({bool dark = false, DocsVariantRowBodyCase? bodyCase}) {
  final original = _case(dark: dark, selectedCase: bodyCase);
  return (
    body: NativeDocsVariantRowBody.create(
      bodyCase: original.bodyCase,
      scene: original.scene,
    ),
    bodyCase: original.bodyCase,
    scene: original.scene,
  );
}

Future<List<NativeDocsVariantRowBodyWitness>> _mount(
  WidgetTester tester,
  List<_Input> inputs, {
  bool dark = false,
  coui.CoreSurfaceStyleId surfaceStyle = .defaultId,
}) async {
  await tester.pumpWidget(
    buildTestApp(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [for (final input in inputs) input.body.stage],
      ),
      surfaceStyle: surfaceStyle,
      theme: coui.ThemeData.fromCore(
        dark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return [
    for (final input in inputs)
      input.body.bind(
        stageElement: tester.element(find.byWidget(input.body.stage)),
      ),
  ];
}

DocsVariantRowBodyRow _read(NativeDocsVariantRowBodyWitness witness) =>
    witness.read(
      checkpoint: {
        'phase': 'actual-widget-fixture-after-pumpAndSettle',
        'sharedCheckpoint': null,
      },
    );

Matcher _state(String message) => throwsA(
  isA<StateError>().having((error) => error.message, 'message', message),
);

NativeDocsVariantRowSurface _surface(NativeDocsVariantRowBodyWitness body) =>
    NativeDocsVariantRowSurface.bind(
      recipe: DocsVariantRowSurfaceRecipe(
        bodyCase: body.input.bodyCase,
        scene: body.input.scene,
      ),
      body: body,
    );

Future<
  ({NativeDocsSelectedRootRaster raster, NativeDocsVariantRowSurface surface})
>
_mountRaster(WidgetTester tester, _Input input, {_Input? plain}) async {
  final boundary = NativeDocsSelectedRootRasterBoundary(
    child: input.body.stage,
  );
  final descriptor = input.bodyCase.originalRequest.descriptor;
  await tester.pumpWidget(
    buildTestApp(
      captureHost(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (plain != null) plain.body.stage,
            boundary,
          ],
        ),
      ),
      theme: coui.ThemeData.fromCore(coui.CoreThemePresets.light),
      surfaceStyle: coui.CoreSurfaceStyleId.values.byName(
        descriptor['surfaceStyle']! as String,
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  final body = input.body.bind(
    stageElement: tester.element(find.byWidget(input.body.stage)),
  );
  final surface = _surface(body);
  return (
    surface: surface,
    raster: NativeDocsSelectedRootRaster.bind(
      surface: surface,
      boundary: boundary,
      boundaryElement: tester.element(find.byWidget(boundary)),
    ),
  );
}

void main() {
  testWidgets(
    'held logical root raster preserves normal owners and exact PNG',
    (tester) async {
      final plain = _input();
      final input = _input();
      final held = await _mountRaster(tester, input, plain: plain);
      final normal = _surface(
        plain.body.bind(
          stageElement: tester.element(find.byWidget(plain.body.stage)),
        ),
      );
      expect(held.surface.geometry.size, normal.geometry.size);
      expect(held.surface.paint.decoration, normal.paint.decoration);
      expect(held.surface.text.text, normal.text.text);
      final originalReturn = held.surface.body.originalReturn;
      final raster = (await tester.runAsync(held.raster.capture))!;
      final bitmap = raster['raster']! as Map;
      final raw = base64Decode(bitmap['pngBase64']! as String);
      final decoded = img.decodePng(raw)!;
      expect(
        [decoded.width, decoded.height],
        [
          held.surface.geometry.size.width.ceil(),
          held.surface.geometry.size.height.ceil(),
        ],
      );
      expect(bitmap['pngBytes'], raw.length);
      expect(bitmap['pngSha256'], docsSurfaceBytesSha256(raw));
      expect(bitmap['pixelRatio'], 1);
      final bounds = raster['rootBoundsInBoundary']! as Map;
      final stage = raster['boundaryLogicalSize']! as Map;
      expect(bounds['width'], held.surface.geometry.size.width);
      expect(bounds['height'], held.surface.geometry.size.height);
      expect(
        bounds['left'],
        closeTo(
          ((stage['width']! as num) - (bounds['width']! as num)) / 2,
          1e-8,
        ),
      );
      expect(
        bounds['top'],
        closeTo(
          ((stage['height']! as num) - (bounds['height']! as num)) / 2,
          1e-8,
        ),
      );
      expect(decoded.width, lessThan(stage['width']! as num));
      expect(
        identical(held.surface.body.originalReturn, originalReturn),
        isTrue,
      );
      expect(input.body.sceneFactoryCalls, 1);
      held.raster.requireCurrent();
      for (final gate in NativeDocsSelectedRootRaster.unproved.keys) {
        expect(raster[gate], isFalse);
      }
      await expectLater(held.raster.capture(), throwsStateError);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(held.raster.requireCurrent, throwsStateError);
      expect(
        (held.raster.history()['retainedRaster']! as Map)['raster'],
        bitmap,
      );
    },
  );

  testWidgets('foreign boundary cannot replace the original selected root', (
    tester,
  ) async {
    final input = _input();
    final plain = _input();
    final held = await _mountRaster(tester, input, plain: plain);
    final foreign = _surface(
      plain.body.bind(
        stageElement: tester.element(find.byWidget(plain.body.stage)),
      ),
    );
    expect(
      () => NativeDocsSelectedRootRaster.bind(
        surface: foreign,
        boundary: held.raster.boundary,
        boundaryElement: held.raster.boundaryElement,
      ),
      _state('DOCS_SELECTED_ROOT_RASTER_ORIGINAL_BOUNDARY_REQUIRED'),
    );
    held.raster.requireCurrent();
  });

  testWidgets(
    'paint dirtied during actual raster await rejects and disposes images',
    (tester) async {
      final input = _input();
      final held = await _mountRaster(tester, input);
      final original = held.surface.body.originalReturn;
      final boundary = held.raster.boundaryElement.findRenderObject()!;
      final created = <ui.Image>[];
      final incomingOnCreate = ui.Image.onCreate;
      var dirtied = false;
      try {
        // Observe genuine engine image handles. Raster and PNG are not mocked.
        ui.Image.onCreate = (image) {
          created.add(image);
          incomingOnCreate?.call(image);
        };
        expect(
          await tester.runAsync(() async {
            // capture runs through requireCurrent and calls toImage before
            // yielding. This microtask therefore dirties that same owner
            // during its real image/encode/decode awaits, without a repair pump.
            final pending = held.raster.capture();
            scheduleMicrotask(() {
              expect(boundary.debugNeedsPaint, isFalse);
              boundary.markNeedsPaint();
              dirtied = true;
            });
            await expectLater(
              pending,
              _state('DOCS_SELECTED_ROOT_RASTER_PAINT_PENDING'),
            );
            return true;
          }),
          isTrue,
        );
      } finally {
        ui.Image.onCreate = incomingOnCreate;
      }
      expect(dirtied, isTrue);
      expect(boundary.debugNeedsPaint, isTrue);
      held.surface.requireCurrent(); // Same source roles and values still hold.
      expect(
        held.raster.requireCurrent,
        _state('DOCS_SELECTED_ROOT_RASTER_PAINT_PENDING'),
      );
      expect(held.surface.body.originalReturn, same(original));
      expect(input.body.sceneFactoryCalls, 1);
      final history = held.raster.history();
      expect(history['completed'], isFalse);
      expect(
        history['failure'],
        contains('DOCS_SELECTED_ROOT_RASTER_PAINT_PENDING'),
      );
      final bitmap = (history['retainedRaster']! as Map)['raster']! as Map;
      final raw = base64Decode(bitmap['pngBase64']! as String);
      expect(img.decodePng(raw), isNotNull);
      expect(bitmap['pngSha256'], docsSurfaceBytesSha256(raw));
      expect(created.length, greaterThanOrEqualTo(2));
      expect(created.every((image) => image.debugDisposed), isTrue);
      await expectLater(
        held.raster.capture(),
        _state('DOCS_SELECTED_ROOT_RASTER_ALREADY_ATTEMPTED'),
      );
    },
  );

  testWidgets('changed production paint rejects raster before bytes exist', (
    tester,
  ) async {
    final held = await _mountRaster(tester, _input());
    final before = held.surface.paint.decoration;
    try {
      held.surface.paint.decoration = (before as BoxDecoration).copyWith(
        color: const Color(0xFF123456),
      );
      await expectLater(held.raster.capture(), throwsStateError);
      expect(held.raster.history()['retainedRaster'], isNull);
      expect(held.raster.history()['completed'], isFalse);
    } finally {
      held.surface.paint.decoration = before;
    }
  });

  for (final bodyCase in _originalBodyBook.cases.where((c) => c.supportsBody)) {
    testWidgets('actual VariantRow selected channels ${bodyCase.key}', (
      tester,
    ) async {
      final input = _input(bodyCase: bodyCase);
      final descriptor = bodyCase.originalRequest.descriptor;
      final style = coui.CoreSurfaceStyleId.values.singleWhere(
        (style) => style.name == descriptor['surfaceStyle'],
      );
      final body = (await _mount(
        tester,
        [input],
        dark: descriptor['theme'] == 'dark',
        surfaceStyle: style,
      )).single;
      final bodyRow = _read(body);
      final bodyBytes = jsonEncode(bodyRow.toJson());
      final surface = _surface(body);
      final read = surface.read(actualPhase: 'actual-widget-selected-read')
        ..requireFor(surface, surface.recipe.request);
      expect(surface.componentElement, same(body.returnElement));
      expect(surface.button, same(body.originalReturn));
      expect(
        surface.captureCoordinateRoot,
        same(body.stageElement.findRenderObject()),
      );
      expect(
        surface.button.child,
        same((body.originalReturn as coui.Button).child),
      );
      expect(
        (surface.button.child as coui.Text).data,
        input.scene.selections.single.label,
      );
      expect(
        read.sample.raw['label'],
        (surface.button.child as coui.Text).data,
      );
      expect(read.sample.raw['widthPx'], surface.geometry.size.width);
      expect(read.sample.raw['heightPx'], surface.geometry.size.height);
      expect(read.padding.renderPadding.attached, true);
      expect(read.sample.values.length + read.sample.unproved.length, 17);
      expect(
        read.sample.values.keys.any(read.sample.unproved.containsKey),
        false,
      );
      final focus = surface.focusRing;
      if (style == coui.CoreSurfaceStyleId.defaultId) {
        expect(focus.unsupportedReason, isNull);
      }
      if (focus.unsupportedReason == null) {
        final outline = focus.readFor(surface);
        expect(
          read.sample.values[PropertyField.outlineWidthPx],
          outline.widthPx,
        );
        expect(
          read.sample.values[PropertyField.outlineOffsetPx],
          outline.offsetPx,
        );
        if (style == coui.CoreSurfaceStyleId.defaultId) {
          expect(outline, (widthPx: 0.0, offsetPx: 2.0));
        }
      } else {
        expect(
          read.sample.unproved.containsKey(PropertyField.outlineWidthPx),
          true,
        );
        expect(
          read.sample.unproved.containsKey(PropertyField.outlineOffsetPx),
          true,
        );
      }
      final structuralReason = surface.opacityPath.unsupportedReason;
      final actualPathFacts = structuralReason == null
          ? null
          : _opacityPathFacts(surface);
      debugPrint(
        'NATIVE_VARIANT_OPACITY ${jsonEncode({
          'key': bodyCase.key,
          'value': read.sample.values[PropertyField.opacity],
          'unprovedReason': read.sample.unproved[PropertyField.opacity],
          'structuralReason': structuralReason,
          if (actualPathFacts != null) 'actualOwnedPathFacts': actualPathFacts,
        })}',
      );
      if (style == coui.CoreSurfaceStyleId.defaultId) {
        // Independent positive expectation for every original default-style
        // row in both themes; the getter must not choose the expected result.
        expect(structuralReason, isNull);
        expect(surface.opacityPath.readNominalOpacity(), 1.0);
        expect(read.sample.values[PropertyField.opacity], 1.0);
        expect(read.sample.unproved.containsKey(PropertyField.opacity), false);
      } else if (structuralReason == null) {
        expect(
          read.sample.values[PropertyField.opacity],
          surface.opacityPath.readNominalOpacity(),
        );
        expect(read.sample.unproved.containsKey(PropertyField.opacity), false);
      } else {
        expect(read.sample.values.containsKey(PropertyField.opacity), false);
        expect(read.sample.unproved.containsKey(PropertyField.opacity), true);
        expect(
          surface.opacityPath.readNominalOpacity,
          throwsA(
            isA<FormatException>().having(
              (error) => error.message,
              'message',
              'Unproved owned opacity path: $structuralReason',
            ),
          ),
        );
      }
      expect(read.record.observation.fields, hasLength(17));
      expect(read.record.observation.localEvidence.frameId, isNull);
      expect(read.record.observation.localEvidence.sourceProofId, isNull);
      expect(read.record.observation.identity.hasSharedCase, false);
      final decoded = DocsSurfaceCaptureRecord.fromJson(
        read.record.toJson(),
        request: surface.recipe.request,
      );
      expect(decoded.toJson(), read.record.toJson());
      expect(
        surface.read(actualPhase: 'actual-widget-selected-read'),
        same(read),
      );
      expect(
        NativeDocsVariantRowSurface.bind(recipe: surface.recipe, body: body),
        same(surface),
      );
      expect(jsonEncode(bodyRow.toJson()), bodyBytes);
      expect(input.body.sceneFactoryCalls, 1);
      final complete = _originalBodyBook.originalBook.completeRecords(
        platform: 'flutter',
        records: {bodyCase.key: read.record},
        failures: {},
      );
      expect(
        complete.map((r) => r.observation.key),
        _originalBodyBook.originalBook.requests.map((r) => r.key),
      );
      expect(complete, hasLength(_originalBodyBook.cases.length));
      for (final row in complete.where(
        (r) => r.observation.key != bodyCase.key,
      )) {
        expect(row.readEvent, isNull);
        expect(
          row.observation.fields.every((f) => f is DocsUnprovedField),
          true,
        );
      }
    });
  }

  testWidgets('equal healthy foreign padding and requests cannot be borrowed', (
    tester,
  ) async {
    final bodies = await _mount(tester, [_input(), _input()]);
    final first = _surface(bodies.first);
    final second = _surface(bodies.last);
    final read = first.read(actualPhase: 'actual-widget-selected-read');
    final foreign = second.read(actualPhase: 'actual-widget-selected-read');
    read.requireFor(first, first.recipe.request);
    foreign.requireFor(second, second.recipe.request);
    expect(
      () => NativeButtonConsumedSample.read(first, padding: foreign.padding),
      _state('DOCS_CAPTURE_SAMPLE_FOREIGN_PADDING'),
    );
    expect(
      () => read.requireFor(second, first.recipe.request),
      _state('DOCS_VARIANT_SURFACE_FOREIGN_SAMPLE'),
    );
    final copied = DocsSurfaceCaptureRequest.fromJson(
      first.recipe.request.toJson(),
    );
    expect(
      () => read.requireFor(first, copied),
      _state('DOCS_VARIANT_SURFACE_FOREIGN_REQUEST'),
    );
    expect(
      () => NativeDocsVariantRowSurface.bind(
        recipe: first.recipe,
        body: bodies.last,
      ),
      _state('DOCS_VARIANT_SURFACE_FOREIGN_BINDING'),
    );
    read.requireFor(first, first.recipe.request);
  });

  testWidgets(
    'size-preserving actual RenderPadding change rejects without recache',
    (tester) async {
      final body = (await _mount(tester, [_input()])).single;
      final surface = _surface(body);
      final read = surface.read(actualPhase: 'actual-widget-selected-read');
      final retained = jsonEncode(read.record.toJson());
      final size = surface.geometry.size;
      final padding = read.padding.renderPadding;
      final before = padding.padding;
      final actual = read.padding.renderedPadding;
      try {
        padding.padding = EdgeInsets.fromLTRB(
          actual.left + 1,
          actual.top,
          actual.right - 1,
          actual.bottom,
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(surface.geometry.size, size);
        surface.requireCurrent(); // This isolates the consumed-padding check.
        expect(
          read.padding.requireCurrent,
          _state('DOCS_CAPTURE_PADDING_RENDER_VALUE_CHANGED'),
        );
        expect(
          () => surface.read(actualPhase: 'actual-widget-selected-read'),
          _state('DOCS_CAPTURE_PADDING_RENDER_VALUE_CHANGED'),
        );
        expect(jsonEncode(read.record.toJson()), retained);
      } finally {
        padding.padding = before;
        await tester.pump();
      }
    },
  );

  testWidgets('actual production decoration mutation rejects the held owner', (
    tester,
  ) async {
    final body = (await _mount(tester, [_input()])).single;
    final surface = _surface(body);
    final read = surface.read(actualPhase: 'actual-widget-selected-read');
    final history = jsonEncode(read.record.toJson());
    final before = surface.paint.decoration;
    expect(before, isA<BoxDecoration>());
    try {
      surface.paint.decoration = (before as BoxDecoration).copyWith(
        color: const Color(0xFF123456),
      );
      body.requireCurrent();
      expect(
        () => read.requireFor(surface, surface.recipe.request),
        _state('DOCS_CAPTURE_SURFACE_STALE'),
      );
      expect(jsonEncode(read.record.toJson()), history);
    } finally {
      surface.paint.decoration = before;
    }
  });

  testWidgets(
    'actual RenderParagraph style mutation rejects before a new sample',
    (tester) async {
      final body = (await _mount(tester, [_input()])).single;
      final surface = _surface(body);
      final read = surface.read(actualPhase: 'actual-widget-selected-read');
      final history = jsonEncode(read.record.toJson());
      final before = surface.text.text;
      expect(before, isA<TextSpan>());
      final span = before as TextSpan;
      try {
        surface.text.text = TextSpan(
          text: span.text,
          children: span.children,
          style: (span.style ?? const TextStyle()).copyWith(
            color: const Color(0xFF123456),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        body.requireCurrent();
        expect(
          () => read.requireFor(surface, surface.recipe.request),
          _state('DOCS_CAPTURE_SURFACE_STALE'),
        );
        expect(jsonEncode(read.record.toJson()), history);
      } finally {
        surface.text.text = before;
        await tester.pump();
      }
    },
  );

  testWidgets('normal rebuild leaves the cached body and selected read stale', (
    tester,
  ) async {
    final body = (await _mount(tester, [_input()])).single;
    final surface = _surface(body);
    final read = surface.read(actualPhase: 'actual-widget-selected-read');
    final retained = jsonEncode(read.record.toJson());
    body.stageElement.markNeedsBuild();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      () => read.requireFor(surface, surface.recipe.request),
      _state('DOCS_VARIANT_ROW_BODY_CHANGED'),
    );
    expect(
      () =>
          NativeDocsVariantRowSurface.bind(recipe: surface.recipe, body: body),
      _state('DOCS_VARIANT_ROW_BODY_CHANGED'),
    );
    expect(jsonEncode(read.record.toJson()), retained);
    expect(body.input.sceneFactoryCalls, 1);
  });

  testWidgets('normal unmount keeps the historical record with no new bind', (
    tester,
  ) async {
    final body = (await _mount(tester, [_input()])).single;
    final surface = _surface(body);
    final read = surface.read(actualPhase: 'actual-widget-selected-read');
    final retained = jsonEncode(read.record.toJson());
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(body.returnElement.mounted, false);
    expect(
      () => surface.read(actualPhase: 'actual-widget-selected-read'),
      _state('DOCS_VARIANT_ROW_BODY_DECLARATION_CHANGED'),
    );
    expect(jsonEncode(read.record.toJson()), retained);
  });

  test(
    'recipe keeps original whole roster and rejects an unsupported body',
    () {
      final original = _case(tag: 'Card');
      expect(
        () => DocsVariantRowSurfaceRecipe(
          bodyCase: original.bodyCase,
          scene: original.scene,
        ),
        _state('DOCS_VARIANT_SURFACE_UNSUPPORTED: original body'),
      );
      final unread = _originalBodyBook.originalBook.completeRecords(
        platform: 'flutter',
        records: {},
        failures: {},
      );
      expect(unread, hasLength(_originalBodyBook.cases.length));
      expect(
        unread.every(
          (r) =>
              r.readEvent == null &&
              r.observation.fields.every((f) => f is DocsUnprovedField),
        ),
        true,
      );
    },
  );

  test('recipe rejects an equal-valued foreign scene and changed metadata', () {
    final original = _case();
    final recipe = DocsVariantRowSurfaceRecipe(
      bodyCase: original.bodyCase,
      scene: original.scene,
    );
    final copied = DocsScene.fromJson(original.scene.toJson());
    expect(
      () => recipe.requireFor(original.bodyCase, copied),
      _state('DOCS_VARIANT_SURFACE_FOREIGN_INPUT'),
    );
    original.scene.attributes['label'] = 'changed original input';
    expect(
      () => recipe.requireFor(original.bodyCase, original.scene),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          'Original normal body scene or metadata changed.',
        ),
      ),
    );
  });
}

// Diagnostic facts only. These local IDs never authorize a read or scalar.
List<Map<String, Object?>> _opacityPathFacts(
  NativeDocsVariantRowSurface surface,
) {
  surface.requireCurrent();
  final owners = Map<RenderObject, RenderObjectElement>.identity();
  final ids = Map<Object, int>.identity();
  int? id(Object? value) =>
      value == null ? null : ids.putIfAbsent(value, () => ids.length);
  void visit(Element element) {
    if (element is RenderObjectElement) {
      if (owners.containsKey(element.renderObject)) {
        throw StateError('DIAGNOSTIC_AMBIGUOUS_RENDER_OWNER');
      }
      owners[element.renderObject] = element;
    }
    element.visitChildren(visit);
  }

  visit(surface.componentElement);
  final facts = <Map<String, Object?>>[];
  final seen = Set<RenderObject>.identity();
  RenderObject? object = surface.paint;
  while (object != null) {
    if (!seen.add(object)) throw StateError('DIAGNOSTIC_RENDER_CYCLE');
    final owner = owners[object];
    final layer = object.debugLayer;
    facts.add({
      'renderId': id(object),
      'renderType': object.runtimeType.toString(),
      'parentId': id(object.parent),
      'ownerElementId': id(owner),
      'ownerWidgetId': id(owner?.widget),
      'ownerWidgetType': owner?.widget.runtimeType.toString(),
      'layerId': id(layer),
      'layerType': layer?.runtimeType.toString(),
      'attached': object.attached,
      'needsPaint': object.debugNeedsPaint,
      'needsLayerUpdate': object.debugNeedsCompositedLayerUpdate,
      'isOriginalPaint': identical(object, surface.paint),
      'isOriginalGeometry': identical(object, surface.geometry),
      if (object is RenderCustomPaint) ...{
        'painterId': id(object.painter),
        'painterType': object.painter?.runtimeType.toString(),
        'foregroundPainterId': id(object.foregroundPainter),
        'foregroundPainterType': object.foregroundPainter?.runtimeType
            .toString(),
      },
    });
    if (identical(object, surface.geometry)) {
      surface.requireCurrent();
      return facts;
    }
    object = object.parent;
  }
  throw StateError('DIAGNOSTIC_PATH_DID_NOT_REACH_ORIGINAL_GEOMETRY');
}

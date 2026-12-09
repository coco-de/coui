import 'dart:convert';
import 'dart:io';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/flutter_stage.dart';
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/manifest/capture_probes.dart';
import '../../../../tool/parity/src/model/docs_authored_case_projection.dart';
import '../../../../tool/parity/src/model/docs_authored_variant_row_case.dart';
import '../../../../tool/parity/src/model/docs_scene_body_contract.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/docs_variant_row_body.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/model/parity_theme.dart';
import '../../../../tool/parity/src/model/parity_tier.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../helpers/test_app.dart';
import 'docs_variant_row_body.dart';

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

void main() {
  test(
    'pure authored declarations preserve280/70+210 and all original identities',
    () {
      final book = DocsAuthoredVariantRowCaseBook(original: _originalBodyBook);
      expect(book.rows, hasLength(280));
      expect(
        book.rows.where((row) => row.supported).map((row) => row.slot),
        List.generate(70, (i) => i + 20),
      );
      final copy = DocsAuthoredVariantRowCaseBook.fromJson(
        book.toJson(),
        original: _originalBodyBook,
      );
      expect(copy.toJson(), book.toJson());
      final foreign = DocsVariantRowBodyBook.fromJson(
        _originalBodyBook.toJson(),
      );
      expect(() => book.requireOriginal(foreign), throwsStateError);
      expect(() => book.forOriginal(foreign.cases[20]), throwsStateError);
      expect(
        () => book.forOriginal(_originalBodyBook.cases[0]),
        throwsStateError,
      );
      final changed = book.toJson();
      (changed['originalRows']! as List).removeLast();
      expect(
        () => DocsAuthoredVariantRowCaseBook.fromJson(
          changed,
          original: _originalBodyBook,
        ),
        throwsFormatException,
      );
    },
  );

  test('pure case DTO never grants shared case/frame/source flags', () {
    final book = DocsAuthoredVariantRowCaseBook(original: _originalBodyBook);
    final row = book.rows[20];
    final data = DocsAuthoredCaseProjection(
      authoredCase: row,
      runId: 'pure-unit-only',
      platform: 'flutter',
      sourceSha256: 'd' * 64,
      actualSemanticDeclaration: row.semanticDeclaration,
      normalSceneFactoryCalls: 1,
    );
    final copied = DocsAuthoredCaseProjection.fromJson(
      data.toJson(),
      authoredCase: row,
    );
    expect(copied.toJson(), data.toJson());
    for (final key in kDocsAuthoredCaseUnprovedGates.keys) {
      expect(data.toJson()[key], false);
      expect(data.currentnessAcknowledgment()[key], false);
    }
    final changed = row.semanticDeclaration
      ..['childText'] = 'forced matching label';
    expect(() => row.requireSemanticFacts(changed), throwsStateError);
    expect(
      row.semanticDeclaration['childText'],
      isNot('forced matching label'),
    );
    final styled = row.semanticDeclaration;
    (styled['childDeclaredInputs']! as Map)['style'] =
        'not-an-original-constructor-input';
    expect(() => row.requireSemanticFacts(styled), throwsStateError);
    final promoted = data.toJson()..['sharedCaseAuthenticated'] = true;
    expect(
      () => DocsAuthoredCaseProjection.fromJson(promoted, authoredCase: row),
      throwsFormatException,
    );
  });

  for (final bodyCase in _originalBodyBook.cases.where((c) => c.supportsBody)) {
    testWidgets('normal whole-source VariantRow family ${bodyCase.key}', (
      tester,
    ) async {
      final input = _input(bodyCase: bodyCase);
      final descriptor = bodyCase.originalRequest.descriptor;
      final dark = descriptor['theme'] == 'dark';
      final style = coui.CoreSurfaceStyleId.values.singleWhere(
        (style) => style.name == descriptor['surfaceStyle'],
      );
      final witness = (await _mount(
        tester,
        [input],
        dark: dark,
        surfaceStyle: style,
      )).single;
      final row = _read(witness);
      final authored = DocsAuthoredVariantRowCaseBook(
        original: _originalBodyBook,
      ).forOriginal(bodyCase);
      final authoredFacts = witness.readAuthoredButtonDeclaration();
      authored.requireSemanticFacts(authoredFacts);
      expect(authoredFacts['childText'], input.scene.selections.single.label);
      expect(authoredFacts['hasButtonStyleOverride'], false);
      expect(authoredFacts['disableHoverEffect'], false);
      expect(
        (authoredFacts['childDeclaredInputs']! as Map).values,
        everyElement(isNull),
      );
      final selected = witness.originalReturn as coui.Button;
      expect(witness.stageElement.widget, same(input.body.stage));
      expect(witness.returnElement.widget, same(selected));
      expect(
        (selected.child as coui.Text).data,
        input.scene.selections.single.label,
      );
      expect(
        selected.variant.name,
        input.scene.selections.single.props['variant'],
      );
      expect(
        selected.leading != null,
        input.scene.selections.single.props.containsKey('leading'),
      );
      expect(input.body.sceneFactoryCalls, 1);
      expect(coui.SurfaceStyleScope.of(witness.stageElement), style);
      expect(
        coui.Theme.of(witness.stageElement).coreBrightness.name,
        descriptor['theme'],
      );
      final facts = row.bodyReadEvent!['bodyFacts']! as Map;
      expect((facts['context']! as Map)['surfaceStyle'], style.name);
      expect(
        (facts['context']! as Map)['themeBrightness'],
        descriptor['theme'],
      );
      expect((facts['stage']! as Map)['compact'], true);
      final fields = (row.toJson()['componentFields']! as List)
          .cast<Map<String, Object?>>();
      expect(fields, hasLength(17));
      expect(
        fields.every(
          (field) =>
              field['status'] == 'unproved' && !field.containsKey('value'),
        ),
        true,
      );
      expect(row.toJson()['numericComparisonEligible'], false);
      expect(row.toJson()['pairEligible'], false);
      expect(row.toJson()['sourceAuthenticated'], false);
      witness.requireCurrent();
      expect(
        _originalBodyBook.cases.map((c) => c.key),
        _originalBodyBook.originalBook.requests.map((r) => r.key),
      );
    });
  }

  for (final dark in [false, true]) {
    testWidgets('normal original VariantRow body remains current, dark=$dark', (
      tester,
    ) async {
      final input = _input(dark: dark);
      final viewSize = tester.view.physicalSize;
      final dpr = tester.view.devicePixelRatio;
      final witness = (await _mount(tester, [input], dark: dark)).single;
      final row = _read(witness);
      expect(witness.stageElement.widget, same(input.body.stage));
      expect(witness.returnElement.widget, same(witness.originalReturn));
      final button = witness.originalReturn as coui.Button;
      expect(
        (button.child as coui.Text).data,
        input.scene.selections.single.label,
      );
      expect(input.body.sceneFactoryCalls, 1);
      final facts = row.bodyReadEvent!['bodyFacts']! as Map;
      expect(facts['normalEntry'], 'renderFlutterScene');
      expect((facts['stage']! as Map)['compact'], true);
      expect(
        (facts['stage']! as Map)['minimumHeight'],
        kDocsStageCompactMinHeight,
      );
      expect(
        (facts['context']! as Map)['themeBrightness'],
        dark ? 'dark' : 'light',
      );
      final wire = row.toJson();
      expect(wire['bodyReadStatus'], 'read');
      expect(wire['componentFields'], hasLength(17));
      expect(
        (wire['componentFields']! as List).every(
          (field) => (field as Map)['status'] == 'unproved',
        ),
        isTrue,
      );
      for (final gate in [
        'sourceAuthenticated',
        'sharedCaseAuthenticated',
        'pairEligible',
        'numericComparisonEligible',
        'sharedFrameProved',
        'cropCorrespondenceProved',
        'wholePaintExtentProved',
      ]) {
        expect(wire[gate], false);
      }
      DocsVariantRowBodyRow.fromJson(
        wire,
        bodyCase: input.bodyCase,
        expectedPlatform: 'flutter',
      );
      witness.requireFor(witness);
      expect(tester.view.physicalSize, viewSize);
      expect(tester.view.devicePixelRatio, dpr);
    });
  }

  testWidgets('equal-valued independently healthy witnesses stay foreign', (
    tester,
  ) async {
    final original = _input();
    final foreign = _input();
    final witnesses = await _mount(tester, [original, foreign]);
    final first = _read(witnesses.first);
    final second = _read(witnesses.last);
    witnesses.first.requireCurrent();
    witnesses.last.requireCurrent();
    expect(
      first.bodyReadEvent!['bodyFacts'],
      second.bodyReadEvent!['bodyFacts'],
    );
    expect(
      witnesses.first.originalReturn,
      isNot(same(witnesses.last.originalReturn)),
    );
    expect(
      () => witnesses.first.requireFor(witnesses.last),
      _state('DOCS_VARIANT_ROW_BODY_FOREIGN_WITNESS'),
    );
    witnesses.first.requireCurrent();
    witnesses.last.requireCurrent();
  });

  testWidgets('actual original scene mutation rejects the held body', (
    tester,
  ) async {
    final input = _input();
    final witness = (await _mount(tester, [input])).single;
    _read(witness);
    input.scene.attributes['name'] = 'changed-original-scene';
    expect(witness.stageElement.widget, same(input.body.stage));
    expect(
      witness.requireCurrent,
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          'Original normal body scene or metadata changed.',
        ),
      ),
    );
    expect(input.body.sceneFactoryCalls, 1);
  });

  testWidgets('actual mounted return replacement rejects without recaching', (
    tester,
  ) async {
    final input = _input();
    final witness = (await _mount(tester, [input])).single;
    final row = _read(witness);
    final retained = jsonEncode(row.toJson());
    final returned = witness.returnElement;
    late Element center;
    returned.visitAncestorElements((element) {
      center = element;
      return false;
    });
    expect(center.widget, isA<Center>());
    final owner = center.owner;
    expect(owner, isNotNull);
    // The same public parent type performs the real child replacement.
    owner!.buildScope(center, () {
      center.update(const Center(child: SizedBox()));
    });
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect((center.widget as Center).child, isA<SizedBox>());
    expect(returned.mounted, false);
    expect(
      witness.requireCurrent,
      _state('DOCS_VARIANT_ROW_BODY_DECLARED_CHILD_CHANGED'),
    );
    expect(jsonEncode(row.toJson()), retained);
    expect(input.body.sceneFactoryCalls, 1);
  });

  testWidgets('unmount preserves the past row and rejects a new mount', (
    tester,
  ) async {
    final input = _input();
    final witness = (await _mount(tester, [input])).single;
    final row = _read(witness);
    final retained = jsonEncode(row.toJson());
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(witness.stageElement.mounted, false);
    expect(
      witness.requireCurrent,
      _state('DOCS_VARIANT_ROW_BODY_DECLARATION_CHANGED'),
    );
    await tester.pumpWidget(buildTestApp(input.body.stage));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final current = tester.element(find.byWidget(input.body.stage));
    expect(current.mounted, true);
    expect(current, isNot(same(witness.stageElement)));
    expect(
      () => input.body.bind(stageElement: current),
      _state('DOCS_VARIANT_ROW_BODY_FOREIGN_MOUNT'),
    );
    expect(jsonEncode(row.toJson()), retained);
    expect(input.body.sceneFactoryCalls, 1);
  });

  testWidgets('a duplicate actual stage mount rejects the cached witness', (
    tester,
  ) async {
    final input = _input();
    final mounts = ValueNotifier(1);
    addTearDown(mounts.dispose);
    await tester.pumpWidget(
      buildTestApp(
        ValueListenableBuilder<int>(
          valueListenable: mounts,
          builder: (context, count, child) => Column(
            mainAxisSize: MainAxisSize.min,
            children: List<Widget>.filled(count, input.body.stage),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final held = input.body.bind(
      stageElement: tester.element(find.byWidget(input.body.stage)),
    );
    _read(held);
    mounts.value = 2;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byWidget(input.body.stage), findsNWidgets(2));
    expect(
      held.requireCurrent,
      _state('DOCS_VARIANT_ROW_BODY_DUPLICATE_MOUNT'),
    );
    expect(input.body.sceneFactoryCalls, 1);
  });

  testWidgets('real keyed ancestor reparenting rejects the retained body', (
    tester,
  ) async {
    final input = _input();
    final left = ValueNotifier(true);
    addTearDown(left.dispose);
    final retained = KeyedSubtree(key: GlobalKey(), child: input.body.stage);
    await tester.pumpWidget(
      buildTestApp(
        ValueListenableBuilder<bool>(
          valueListenable: left,
          builder: (context, isLeft, child) => Row(
            children: [
              Expanded(child: isLeft ? retained : const SizedBox()),
              Expanded(child: isLeft ? const SizedBox() : retained),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final original = tester.element(find.byWidget(input.body.stage));
    final witness = input.body.bind(stageElement: original);
    final row = _read(witness);
    final bytes = jsonEncode(row.toJson());
    left.value = false;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.element(find.byWidget(input.body.stage)), same(original));
    expect(original.mounted, true);
    expect(witness.requireCurrent, _state('DOCS_VARIANT_ROW_BODY_CHANGED'));
    expect(input.body.sceneFactoryCalls, 1);
    expect(jsonEncode(row.toJson()), bytes);
  });

  testWidgets(
    'normal stage rebuild invalidates the original witness without recache',
    (tester) async {
      final input = _input();
      final witness = (await _mount(tester, [input])).single;
      final row = _read(witness);
      final before = jsonEncode(row.toJson());
      witness.stageElement.markNeedsBuild();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(witness.stageElement.mounted, true);
      expect(witness.stageElement.widget, same(input.body.stage));
      expect(witness.requireCurrent, _state('DOCS_VARIANT_ROW_BODY_CHANGED'));
      expect(
        () => input.body.bind(stageElement: witness.stageElement),
        _state('DOCS_VARIANT_ROW_BODY_CHANGED'),
      );
      expect(jsonEncode(row.toJson()), before);
      expect(input.body.sceneFactoryCalls, 1);
    },
  );

  test('Playground stays explicitly unsupported before the normal entry', () {
    final original = _case(tag: 'Playground');
    expect(original.bodyCase.supportsBody, false);
    expect(
      () => NativeDocsVariantRowBody.create(
        bodyCase: original.bodyCase,
        scene: original.scene,
      ),
      _state('DOCS_VARIANT_ROW_BODY_UNSUPPORTED'),
    );
    final row = original.bodyCase
        .unread(
          platform: 'flutter',
          status: DocsVariantRowBodyReadStatus.unsupported,
          reason: original.bodyCase.unsupportedReason!,
        )
        .toJson();
    expect(row['bodyReadEvent'], isNull);
    expect(row['componentFields'], hasLength(17));
  });
}

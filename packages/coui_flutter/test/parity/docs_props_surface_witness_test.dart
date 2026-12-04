import 'dart:convert';
import 'dart:io';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/flutter_scene.dart';
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:docs_core/previews/flutter_registry.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/model/box_observation_source_spec.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart' as model;
import '../../../../tool/parity/src/model/parity_theme.dart';
import '../../../../tool/parity/src/model/parity_tier.dart';
import '../../../../tool/parity/src/model/probe_spec.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../../../../tool/parity/src/source/playground_value_authority.dart';
import '../helpers/test_app.dart';
import 'box_padding_preview_receipts.dart';
import 'docs_capture_props_sample.dart';
import 'docs_capture_props_surface.dart';
import 'docs_surface_sidecar.dart';
import 'parity_matrix_entry.dart';

typedef _Mounted = ({
  NativeDocsPropsSurface surface,
  OfficialPreviewReceipts manager,
});

DocsScene _scene(String component) =>
    readDocsScenes(component).firstWhere((s) => s.tag == 'Playground');

DocsScene _fixtureScene(String component, Map<String, String> props) =>
    DocsScene(
      tag: 'Playground',
      attributes: {'component': component},
      selections: [PreviewSelection.properties(component, props, null)],
      origins: const [
        'explicit normal-factory test input; not source authentication',
      ],
    );

Future<_Mounted> _mount(
  WidgetTester tester,
  String component, {
  bool dark = false,
  DocsScene? scene,
  String? page,
  coui.CoreSurfaceStyleId surfaceStyle = .defaultStyle,
  SceneValueAuthority? authority,
  String key = 'normal-props-owner',
}) async {
  final original = scene ?? _scene(component);
  final source = page ?? component;
  final contract = DocsCaptureSurface(original, sourceComponent: source);
  final builder = scene == null && page == null
      ? kFlutterPreviewRegistry[component]!
      : (_) => renderFlutterScene(original);
  final registry = scene == null && page == null
      ? kFlutterPreviewRegistry
      : {source: builder};
  final valueAuthority =
      authority ??
      SceneValueAuthority(
        component: source,
        reference: original.reference,
        tag: 'Playground',
        documentPath: 'explicit-owner-mechanics/$source.md',
        // Synthetic file hashes exercise receipt mechanics only. Scene identity
        // is the full normal-factory input, not an expected style.
        documentSha256: 'a' * 64,
        sourceClosureSha256: 'b' * 64,
        manifestSha256: 'c' * 64,
        sceneValueSha256: contract.sceneValueSha256,
      );
  final manager = OfficialPreviewReceipts.capture(
    registry: registry,
    epoch: key,
  );
  final token = manager.authorize(
    entryKey: key,
    component: source,
    variant: original.reference,
    builder: builder,
    sceneValueAuthority: valueAuthority,
  );
  final result = builder(original.reference);
  final root = GlobalKey();
  final keyed = KeyedSubtree(key: root, child: result);
  manager.record(token: token, keyedHandle: keyed, result: result);
  await tester.pumpWidget(
    buildTestApp(
      keyed,
      surfaceStyle: surfaceStyle,
      theme: coui.ThemeData.fromCore(
        dark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  final receipt = manager.requireMounted(
    captureRoot: root.currentContext! as Element,
    entryKey: key,
    component: source,
    variant: original.reference,
    epoch: key,
    sceneValueAuthority: valueAuthority,
  );
  return (
    surface: NativeDocsPropsSurface.bind(contract: contract, receipt: receipt),
    manager: manager,
  );
}

void _reject(String code, void Function() action) => expect(
  action,
  throwsA(isA<StateError>().having((e) => e.message, 'source guard', code)),
);

void main() {
  for (final component in [
    'badge',
    'validation-badge',
    'chip',
    'outlined-container',
    'label',
    'text',
    'text-block',
  ]) {
    for (final dark in [false, true]) {
      testWidgets(
        'normal $component ${dark ? 'dark' : 'light'} '
        'has exact roles and all17 channels',
        (tester) async {
          final mounted = await _mount(
            tester,
            component,
            dark: dark,
            scene: component == 'chip'
                ? _fixtureScene('chip', {'pair': 'false'})
                : null,
          );
          final surface = mounted.surface;
          final sample = NativeDocsPropsSample.read(surface)..requireCurrent();
          expect(sample.values.length + sample.unproved.length, 17);
          expect(
            sample.values.keys.toSet().intersection(
              sample.unproved.keys.toSet(),
            ),
            isEmpty,
          );
          expect(surface.text, isNotNull);
          expect(surface.text!.text.toPlainText(), surface.label);
          expect(sample.values[PropertyField.fontSizePx], isNotNull);
          expect(sample.values[PropertyField.widthPx], isNotNull);
          expect(sample.unproved[PropertyField.opacity], isNotNull);
          expect(surface.layoutBoundsProveWholePaintExtent, false);
          if (surface.contract.isTextOnly) {
            for (final field in [
              PropertyField.backgroundColor,
              PropertyField.borderWidthPx,
              PropertyField.borderColor,
              PropertyField.borderRadiusPx,
              PropertyField.paddingPx,
              PropertyField.boxShadow,
            ]) {
              expect(sample.unproved[field], isNotNull);
            }
          }
          if (component == 'text') {
            expect(surface.geometry, same(surface.text));
            expect(
              surface.geometry,
              isNot(
                same(surface.receipt.registryResultElement.findRenderObject()),
              ),
            );
          }
        },
      );
    }
  }

  testWidgets('dot Badge has paint/geometry but no fabricated text', (
    tester,
  ) async {
    final mounted = await _mount(
      tester,
      'badge',
      scene: _fixtureScene('badge', {'form': 'dot'}),
    );
    final sample = NativeDocsPropsSample.read(mounted.surface);
    expect(mounted.surface.text, null);
    expect(sample.values[PropertyField.backgroundColor], isNotNull);
    for (final field in [
      PropertyField.fontFamily,
      PropertyField.fontWeight,
      PropertyField.fontSizePx,
      PropertyField.lineHeightPx,
      PropertyField.letterSpacingPx,
      PropertyField.color,
    ]) {
      expect(sample.unproved[field], isNotNull);
    }
  });

  testWidgets('actual material wrapper withholds composite background', (
    tester,
  ) async {
    final mounted = await _mount(
      tester,
      'badge',
      surfaceStyle: .liquidGlass,
    );
    final sample = NativeDocsPropsSample.read(mounted.surface);
    expect(mounted.surface.compositeBackground, true);
    expect(sample.values.containsKey(PropertyField.backgroundColor), false);
    expect(
      sample.unproved[PropertyField.backgroundColor],
      'The separate material background channel is unproved.',
    );
    expect(sample.raw['actualMaterialDeclarations'], isNotEmpty);
  });

  testWidgets('required Label names its label rather than the asterisk', (
    tester,
  ) async {
    final mounted = await _mount(
      tester,
      'label',
      scene: _fixtureScene('label', {'isRequired': 'true'}),
    );
    expect(
      (mounted.surface.componentElement.widget as coui.Label).isRequired,
      true,
    );
    expect(mounted.surface.label, isNot('*'));
    expect(mounted.surface.text!.text.toPlainText(), mounted.surface.label);
    NativeDocsPropsSample.read(mounted.surface).requireCurrent();
  });

  testWidgets('single Chip names label beyond prefix and close-button paint', (
    tester,
  ) async {
    final mounted = await _mount(
      tester,
      'chip',
      scene: _fixtureScene('chip', {
        'pair': 'false',
        'prefixLabel': 'KEY',
        'leading': 'star',
        'trailing': 'chevron-down',
        'removable': 'true',
      }),
    );
    final chip = mounted.surface.componentElement.widget as coui.Chip;
    expect(chip.prefixLabel, 'KEY');
    expect(chip.onRemove, isNotNull);
    expect(mounted.surface.label, chip.label);
    expect(mounted.surface.label, isNot(chip.prefixLabel));
    final sample = NativeDocsPropsSample.read(mounted.surface)
      ..requireCurrent();
    expect(sample.values[PropertyField.backgroundColor], isNotNull);
    expect(sample.values[PropertyField.fontSizePx], isNotNull);
  });

  testWidgets('TextBlock preset reads mounted Builder return without replay', (
    tester,
  ) async {
    final mounted = await _mount(
      tester,
      'text-block',
      scene: _fixtureScene('text-block', {'presets': 'lead'}),
    );
    final sample = NativeDocsPropsSample.read(mounted.surface);
    expect(mounted.surface.componentElement.widget, isA<coui.TextBlock>());
    final block = mounted.surface.componentElement.widget as coui.TextBlock;
    expect(block.presets, hasLength(1));
    Element? actualParent;
    mounted.surface.componentElement.visitAncestorElements((element) {
      actualParent = element;
      return false;
    });
    expect(actualParent!.widget, isA<Builder>());
    expect(sample.values[PropertyField.fontSizePx], isNotNull);
  });

  testWidgets('selection component dispatch is independent of the page', (
    tester,
  ) async {
    final mounted = await _mount(
      tester,
      'badge',
      scene: _fixtureScene('badge', {}),
      page: 'button',
    );
    expect(mounted.surface.contract.recipe, DocsSurfaceRecipe.badge);
    expect(mounted.surface.componentElement.widget, isA<coui.Badge>());
    NativeDocsPropsSample.read(mounted.surface).requireCurrent();
  });

  test('compound Chip and opaque/other-tag scenes stay unproved', () {
    expect(
      DocsCaptureSurface(
        _fixtureScene('chip', {'pair': 'true'}),
        sourceComponent: 'chip',
      ).supportsPlayground,
      false,
    );
    final opaque = readDocsScenes('badge').firstWhere(
      (s) => s.selections.any(
        (selection) => selection.kind == PreviewSelectionKind.demo,
      ),
    );
    expect(
      DocsCaptureSurface(opaque, sourceComponent: 'badge').supportsPlayground,
      false,
    );
    final original = _scene('badge');
    expect(
      DocsCaptureSurface(
        DocsScene(
          tag: 'Preview',
          attributes: original.attributes,
          selections: original.selections,
          origins: original.origins,
        ),
        sourceComponent: 'badge',
      ).supportsPlayground,
      false,
    );
  });

  testWidgets(
    'an equal-valued foreign selected widget cannot inherit the owner',
    (tester) async {
      final mounted = await _mount(tester, 'badge');
      final surface = mounted.surface;
      final element = surface.componentElement;
      final original = element.widget as coui.Badge;
      final equal = original.copyWith();
      tester.binding.buildOwner!.buildScope(
        element,
        () => element.update(equal),
      );
      await tester.pumpAndSettle();
      expect(element.widget, same(equal));
      expect(surface.requireCurrent, throwsStateError);
    },
  );

  testWidgets(
    'same-owner changed layout invalidates only the raw sample cache',
    (tester) async {
      final mounted = await _mount(tester, 'text');
      final surface = mounted.surface;
      final sample = NativeDocsPropsSample.read(surface);
      final box = surface.geometry;
      final original = box.constraints;
      try {
        box.layout(
          BoxConstraints.tight(Size(box.size.width + 12, box.size.height + 3)),
        );
        surface.requireCurrent();
        _reject('DOCS_PROPS_SAMPLE_CHANGED', sample.requireCurrent);
        NativeDocsPropsSample.read(surface).requireCurrent();
      } finally {
        box.layout(original);
      }
    },
  );

  testWidgets(
    'equal RichText declaration invalidates cached read '
    'despite retained render span',
    (tester) async {
      final mounted = await _mount(tester, 'label');
      final surface = mounted.surface;
      final sample = NativeDocsPropsSample.read(surface);
      final paragraph = surface.text!;
      final owner = tester.element(
        find.byElementPredicate(
          (e) =>
              e is RenderObjectElement && identical(e.renderObject, paragraph),
        ),
      );
      final original = owner.widget as RichText;
      final span = original.text as TextSpan;
      final equalSpan = TextSpan(
        text: span.text,
        children: span.children,
        style: span.style,
        recognizer: span.recognizer,
        mouseCursor: span.mouseCursor,
        onEnter: span.onEnter,
        onExit: span.onExit,
        semanticsLabel: span.semanticsLabel,
        semanticsIdentifier: span.semanticsIdentifier,
        locale: span.locale,
        spellOut: span.spellOut,
      );
      final equal = RichText(
        key: original.key,
        text: equalSpan,
        textAlign: original.textAlign,
        textDirection: original.textDirection,
        softWrap: original.softWrap,
        overflow: original.overflow,
        textScaler: original.textScaler,
        maxLines: original.maxLines,
        locale: original.locale,
        strutStyle: original.strutStyle,
        textWidthBasis: original.textWidthBasis,
        textHeightBehavior: original.textHeightBehavior,
        hyphens: original.hyphens,
        selectionRegistrar: original.selectionRegistrar,
        selectionColor: original.selectionColor,
      );
      tester.binding.buildOwner!.buildScope(owner, () => owner.update(equal));
      await tester.pump();
      expect(owner.renderObject, same(paragraph));
      expect(paragraph.text, same(span));
      expect(equalSpan, span);
      expect(equalSpan, isNot(same(span)));
      surface.requireCurrent();
      _reject('DOCS_PROPS_SAMPLE_CHANGED', sample.requireCurrent);
      final fresh = NativeDocsPropsSample.read(surface)..requireCurrent();
      expect(fresh.values, sample.values);
    },
  );

  testWidgets(
    'foreign render span cannot borrow a real named-text declaration',
    (tester) async {
      final mounted = await _mount(tester, 'validation-badge');
      final surface = mounted.surface;
      final paragraph = surface.text!;
      final original = paragraph.text;
      try {
        paragraph.text = TextSpan(
          text: original.toPlainText(),
          style: const TextStyle(fontSize: 91),
        );
        await tester.pump();
        final fresh = NativeDocsPropsSurface.bind(
          contract: surface.contract,
          receipt: surface.receipt,
        );
        _reject(
          'DOCS_PROPS_TEXT_CHANNEL_CHANGED',
          () => NativeDocsPropsSample.read(fresh),
        );
      } finally {
        paragraph.text = original;
      }
    },
  );

  for (final component in ['badge', 'text']) {
    testWidgets(
      'Native writer dispatches actual $component sidecar '
      'with all17 and no auth claims',
      (tester) async {
        final scene = _scene(component);
        final contract = DocsCaptureSurface(scene, sourceComponent: component);
        final entry = model.MatrixEntry(
          component: component,
          variant: scene.reference,
          theme: ParityTheme.light,
          surfaceStyle: coui.CoreSurfaceStyleId.defaultStyle,
          tier: ParityTier.t2,
          probes: [
            rootProbeSpec(
              key: '$component-${scene.reference}-light-defaultStyle',
              flutterClassName: scene.flutterOwnerType,
              boxObservationSource: BoxObservationSourceSpec.docsPlayground,
            ),
          ],
        );
        final temp = Directory.systemTemp.createTempSync('props-sidecar-');
        try {
          final manifest = File('${temp.path}/manifest.json')
            ..writeAsStringSync(
              jsonEncode({
                'entries': [entry.toJson()],
              }),
            );
          final book = DocsSurfaceCaptureBook(
            manifestSha256: docsSurfaceBytesSha256(manifest.readAsBytesSync()),
            captureId: 'explicit-props-sidecar-mechanics',
            requests: [
              DocsSurfaceCaptureRequest(
                captureId: 'explicit-props-sidecar-mechanics',
                descriptor: entry.toJson(),
                identity: DocsSurfaceIdentity(
                  quantityId: DocsCaptureSurface.quantity,
                  recipeVersion: 1,
                  sceneValueSha256: contract.sceneValueSha256,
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
                  semanticCheckpoint: 'actual-mounted-test',
                  settlingPolicy: 'test-settled',
                  constraintPolicyId: 'unproved-test-correspondence',
                  constraintParameters: {},
                ),
                dependencies: {
                  for (final field in PropertyField.values)
                    field: switch (field) {
                      PropertyField.borderColor => {
                        PropertyField.borderWidthPx,
                      },
                      PropertyField.outlineOffsetPx => {
                        PropertyField.outlineWidthPx,
                      },
                      _ => {},
                    },
                },
              ),
            ],
          );
          final bookFile = File('${temp.path}/book.json')
            ..writeAsStringSync(jsonEncode(book.toJson()));
          final writer = NativeDocsSurfaceSidecars.fromEnvironment(
            manifestFile: manifest,
            sourceRoot: findRepoRoot(),
            environment: {
              'PARITY_DOCS_SURFACE_OBSERVATIONS_OUT': '${temp.path}/out',
              'PARITY_DOCS_SURFACE_REQUEST_BOOK': bookFile.path,
            },
          )!;
          final authority = SceneValueAuthority.fromJson(
            readPlaygroundValueAuthority(
              sourceRoot: findRepoRoot(),
              manifestFile: manifest,
              entryKey: entry.key,
              component: component,
              reference: scene.reference,
            ),
          );
          final mounted = await _mount(
            tester,
            component,
            authority: authority,
            key: entry.key,
          );
          final nativeEntry = parseParityManifest(manifest).single;
          writer
            ..started(nativeEntry)
            ..captured(
              entry: nativeEntry,
              captureRoot: mounted.surface.receipt.captureRoot,
              receipts: mounted.manager,
              authority: authority,
              sourceError: null,
              actualPhase: 'unit-settled-current',
            );
          final record = DocsSurfaceCaptureRecord.fromJson(
            jsonDecode(
              File(
                '${writer.output.path}/${entry.key}'
                '.flutter.docs-surface.v1.json',
              ).readAsStringSync(),
            ),
            request: book.requests.single,
          );
          expect(record.readEvent, isNotNull);
          expect(record.observation.fields, hasLength(17));
          expect(record.observation.localEvidence.frameId, null);
          expect(record.observation.localEvidence.sourceProofId, null);
          expect(
            record.readEvent!['ownerEvidence'],
            containsPair('selectedRecipe', contract.recipe!.name),
          );
        } finally {
          temp.deleteSync(recursive: true);
        }
      },
    );
  }
}

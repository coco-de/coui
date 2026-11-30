import 'dart:convert';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/previews/flutter_registry.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/model/box_observation_source_spec.dart';
import '../helpers/test_app.dart';
import 'box_padding_docs_anatomy_source.dart';
import 'box_padding_observation.dart';
import 'box_padding_paired.dart';
import 'box_padding_preview_receipts.dart';
import 'box_padding_scene_units.dart' show SceneBoxSourceBinding;
import 'parity_matrix_entry.dart';

const BoxObservationSourceSpec _kSource = BoxObservationSourceSpec.docsStage;

// The ordinary parser supplies the representative before any mount. This small
// test authority exercises receipt/binder mechanics; it is not the full frozen
// declaration book or a source-ownership attestation for a capture.
// Hash literals are synthetic fixture values, like the existing receipt tests;
// the separate genuine whole-book qualification retains actual file hashes.
SceneValueAuthority _authority(DocsScene scene) => SceneValueAuthority(
  component: 'button',
  reference: scene.reference,
  tag: scene.tag,
  documentPath: 'binder-mechanics/button.md',
  documentSha256: 'a'.padLeft(64, 'a'),
  sourceClosureSha256: 'b'.padLeft(64, 'b'),
  manifestSha256: 'c'.padLeft(64, 'c'),
  sceneValueSha256: 'd'.padLeft(64, 'd'),
);

Matcher _error(String code) => throwsA(
  isA<BoxObservationError>().having((error) => error.code, 'code', code),
);

typedef _Mounted = ({
  OfficialPreviewReceipts manager,
  ValidatedPreviewReceipt receipt,
  SceneValueAuthority authority,
  Widget result,
});

Future<_Mounted> _mount(
  WidgetTester tester,
  DocsScene scene, {
  bool dark = false,
  Widget Function(Widget)? changeResult,
}) async {
  final authority = _authority(scene);
  final manager = OfficialPreviewReceipts.capture(
    registry: kFlutterPreviewRegistry,
    epoch: 'anatomy-test',
  );
  final builder = kFlutterPreviewRegistry['button']!;
  final token = manager.authorize(
    entryKey: 'representative',
    component: 'button',
    variant: scene.reference,
    builder: builder,
    sceneValueAuthority: authority,
  );
  final normal = builder(scene.reference); // One original normal operation.
  final result = changeResult?.call(normal) ?? normal;
  final key = GlobalKey();
  final keyed = KeyedSubtree(key: key, child: result);
  manager.record(token: token, keyedHandle: keyed, result: result);
  await tester.pumpWidget(
    buildTestApp(
      keyed,
      theme: coui.ThemeData.fromCore(
        dark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (
    manager: manager,
    receipt: manager.requireMounted(
      captureRoot: key.currentContext! as Element,
      entryKey: 'representative',
      component: 'button',
      variant: scene.reference,
      epoch: 'anatomy-test',
      sceneValueAuthority: authority,
    ),
    authority: authority,
    result: result,
  );
}

SceneBoxSourceBinding _bind(_Mounted value) => bindDocsAnatomyBoxSource(
  captureRoot: value.receipt.captureRoot,
  registryResult: value.result,
  source: _kSource,
  expectedAuthority: value.authority,
  receipt: value.receipt,
);

Map<String, Object?> _observe(
  _Mounted value, {
  ValidatedPreviewReceipt? receipt,
  Map<String, Object?>? source,
}) {
  final paired = observePairedNativePadding(
    key: 'representative',
    probes: [
      ParityProbeSpec(
        role: 'root',
        flutterFinder: 'byType:DocsStage',
        fields: const {'paddingPx'},
        boxObservationSource: source ?? _kSource.toJson(),
      ),
    ],
    captureRoot: value.receipt.captureRoot,
    registryResult: value.result,
    legacyRootOmitted: false,
    previewReceipt: receipt,
    expectedAnatomyAuthority: value.authority,
  );
  return ((paired['byRole']! as Map)['root']! as Map).cast();
}

void main() {
  final anatomy = readDocsScenes(
    'button',
  ).firstWhere((scene) => scene.tag == 'Anatomy');

  for (final dark in [false, true]) {
    testWidgets(
      'original Anatomy ${dark ? 'dark' : 'light'} keeps own source',
      (
        tester,
      ) async {
        final mounted = await _mount(tester, anatomy, dark: dark);
        final binding = _bind(mounted);
        expect(binding.authority, kDocsAnatomyNativeAuthority);
        expect(binding.readerId, 'current-container-v1');
        expect(binding.scope.foreignBoundaries, hasLength(1));
        final container = binding.paddingSource.widget as Container;
        final observed = observeCurrentContainerPadding(
          owner: binding.paddingSource,
          scope: binding.scope,
        );
        // Oracle is the actual public parameter, not an expected Core inset.
        expect(observed.value, container.padding);
        expect(observed.quantity, PaddingQuantityKind.frameworkOwnParameter);
        expect(observed.owner, same(binding.paddingSource));
        expect(observed.frameOwner, same(binding.frameSource));
        expect(
          observed.contentBoundary,
          same(binding.scope.foreignBoundaries.single),
        );
        expect(
          () => binding.scope.requireOwned(observed.contentBoundary!),
          _error('FOREIGN_SUPPLIED_CONTENT'),
        );
        final row = _observe(mounted, receipt: mounted.receipt);
        expect(row['status'], 'source-complete');
        expect(row['normalFactoryReceiptRecorded'], true);
        expect(row['privateSceneObjectIdentityClaim'], false);
        expect(row['canonicalComparisonEligible'], false);
        expect(row['sceneValueAuthority'], mounted.authority.toJson());
      },
    );
  }

  testWidgets('a normal rebuild retains equal public render parameters', (
    tester,
  ) async {
    final mounted = await _mount(tester, anatomy);
    final stage = mounted.receipt.registryResultElement;
    final originalContainer = _only(_only(stage));
    final originalDecoration = _only(originalContainer);
    final originalPadding = _only(originalDecoration);
    final originalDecorationRender = originalDecoration.renderObject;
    final originalPaddingRender = originalPadding.renderObject;
    expect(_bind(mounted).paddingSource, same(originalContainer));

    // Schedule the same recorded public Element's ordinary framework build.
    // The observer does not invoke the registry, Stage.build or a resolver.
    stage.markNeedsBuild();
    await tester.pump();
    mounted.receipt.requireCurrent();
    expect(stage.widget, same(mounted.result));
    final container = _only(_only(stage));
    final decoration = _only(container);
    final padding = _only(decoration);
    expect(container, same(originalContainer));
    expect(decoration, same(originalDecoration));
    expect(padding, same(originalPadding));
    final frame = container.widget as Container;
    final declaredPadding = padding.widget as Padding;
    final decorationRender = decoration.renderObject! as RenderDecoratedBox;
    final paddingRender = padding.renderObject! as RenderPadding;
    expect(decorationRender, same(originalDecorationRender));
    expect(paddingRender, same(originalPaddingRender));
    expect(decorationRender.decoration, frame.decoration);
    expect(paddingRender.padding, declaredPadding.padding);
    expect(identical(decorationRender.decoration, frame.decoration), isFalse);
    expect(identical(paddingRender.padding, declaredPadding.padding), isFalse);
    debugPrint(
      jsonEncode({
        'normalRecordedStageRebuild': true,
        'samePublicStageAndOwnedElements': true,
        'samePublicRenderObjects': true,
        'decorationValueEqual': decorationRender.decoration == frame.decoration,
        'decorationIdentical': identical(
          decorationRender.decoration,
          frame.decoration,
        ),
        'paddingValueEqual': paddingRender.padding == declaredPadding.padding,
        'paddingIdentical': identical(
          paddingRender.padding,
          declaredPadding.padding,
        ),
        'currentWidgetPadding': declaredPadding.padding.toString(),
        'currentRenderPadding': paddingRender.padding.toString(),
      }),
    );
    final binding = _bind(mounted);
    expect(binding.paddingSource, same(container));
    final row = _observe(mounted, receipt: mounted.receipt);
    expect(row['status'], 'source-complete');
    expect(row['normalFactoryReceiptRecorded'], true);
    expect(row['canonicalComparisonEligible'], false);
  });

  testWidgets('an unrecorded same-shaped operation is incomplete', (
    tester,
  ) async {
    final mounted = await _mount(tester, anatomy);
    expect(_observe(mounted)['error'], 'MISSING_MOUNTED_PREVIEW_RECEIPT');
    expect(
      () => bindDocsAnatomyBoxSource(
        captureRoot: mounted.receipt.captureRoot,
        registryResult: mounted.result,
        source: _kSource,
        expectedAuthority: mounted.authority,
        receipt: null,
      ),
      _error('MISSING_MOUNTED_PREVIEW_RECEIPT'),
    );
  });

  testWidgets('whole source tuple rejects borrowed fields and extra metadata', (
    tester,
  ) async {
    final mounted = await _mount(tester, anatomy);
    for (final source in [
      {..._kSource.toJson(), 'unexpected': true},
      {..._kSource.toJson(), 'quantityId': 'foreign-quantity'},
      {..._kSource.toJson(), 'schemaVersion': true},
    ]) {
      final row = _observe(mounted, receipt: mounted.receipt, source: source);
      expect(row['status'], 'incomplete');
      expect(row['canonicalComparisonEligible'], isNot(true));
    }
  });

  testWidgets('a different authority cannot borrow the mounted operation', (
    tester,
  ) async {
    final mounted = await _mount(tester, anatomy);
    for (final delta in [
      {'tag': 'Playground'},
      {'manifestSha256': 'e'.padLeft(64, 'e')},
      {'sceneValueSha256': 'f'.padLeft(64, 'f')},
    ]) {
      final changed = SceneValueAuthority.fromJson({
        ...mounted.authority.toJson(),
        ...delta,
      });
      expect(
        () => bindDocsAnatomyBoxSource(
          captureRoot: mounted.receipt.captureRoot,
          registryResult: mounted.result,
          source: _kSource,
          expectedAuthority: changed,
          receipt: mounted.receipt,
        ),
        _error(
          delta.containsKey('tag')
              ? 'DOCS_ANATOMY_SOURCE_AUTHORITY_MISMATCH'
              : 'DOCS_ANATOMY_MOUNTED_RECEIPT_CHANGED',
        ),
      );
    }
  });

  testWidgets('an added owned wrapper is not a normal factory return', (
    tester,
  ) async {
    final mounted = await _mount(
      tester,
      anatomy,
      changeResult: (normal) =>
          Padding(padding: EdgeInsets.zero, child: normal),
    );
    expect(
      () => _bind(mounted),
      _error('DOCS_ANATOMY_NORMAL_FACTORY_REQUIRED'),
    );
  });

  testWidgets(
    'public render padding mutation fails and restoration is healthy',
    (
      tester,
    ) async {
      final mounted = await _mount(tester, anatomy);
      final binding = _bind(mounted);
      final observation = observeCurrentContainerPadding(
        owner: binding.paddingSource,
        scope: binding.scope,
      );
      final render = observation.paddingElement!.renderObject! as RenderPadding;
      final original = render.padding;
      try {
        render.padding = const EdgeInsets.all(93);
        expect(
          () => _bind(mounted),
          _error('DOCS_ANATOMY_GENERATED_CONTAINER_SLOTS_CHANGED'),
        );
      } finally {
        render.padding = original;
      }
      expect(_bind(mounted).paddingSource, same(binding.paddingSource));
    },
  );

  testWidgets('current decoration mutation cannot add a border allocation', (
    tester,
  ) async {
    final mounted = await _mount(tester, anatomy);
    final binding = _bind(mounted);
    final decorated = _only(binding.paddingSource);
    final render = decorated.renderObject! as RenderDecoratedBox;
    final original = render.decoration;
    try {
      render.decoration = (original as BoxDecoration).copyWith(
        border: Border.all(),
      );
      expect(
        () => _bind(mounted),
        _error('DOCS_ANATOMY_GENERATED_CONTAINER_SLOTS_CHANGED'),
      );
    } finally {
      render.decoration = original;
    }
    expect(_bind(mounted).paddingSource, same(binding.paddingSource));
  });

  testWidgets('foreign render interiors do not become own-padding authority', (
    tester,
  ) async {
    final mounted = await _mount(tester, anatomy);
    final binding = _bind(mounted);
    final boundary = binding.scope.foreignBoundaries.single;
    final center = boundary.renderObject! as RenderPositionedBox;
    final original = center.child;
    final foreign = RenderConstrainedBox(
      additionalConstraints: const BoxConstraints.tightFor(
        width: 17,
        height: 19,
      ),
    );
    try {
      center.child = foreign;
      expect(_bind(mounted).scope.foreignBoundaries.single, same(boundary));
      final row = _observe(mounted, receipt: mounted.receipt);
      expect(row['status'], 'source-complete');
      expect(row['canonicalComparisonEligible'], false);
    } finally {
      center.child = original;
      foreign.dispose();
    }
    expect(_bind(mounted).paddingSource, same(binding.paddingSource));
  });

  testWidgets('detaching and rebuilding cannot reuse a stale keyed receipt', (
    tester,
  ) async {
    final mounted = await _mount(tester, anatomy);
    _bind(mounted);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(() => _bind(mounted), _error('STALE_PREVIEW_RECEIPT'));
    final fresh = await _mount(tester, anatomy);
    expect(
      _bind(fresh).registryResultElement,
      same(fresh.receipt.registryResultElement),
    );
    expect(
      () => bindDocsAnatomyBoxSource(
        captureRoot: fresh.receipt.captureRoot,
        registryResult: fresh.result,
        source: _kSource,
        expectedAuthority: fresh.authority,
        receipt: mounted.receipt,
      ),
      _error('STALE_PREVIEW_RECEIPT'),
    );
  });
}

Element _only(Element parent) {
  final children = <Element>[];
  parent.visitChildren(children.add);
  return children.single;
}

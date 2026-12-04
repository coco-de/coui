import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/previews/flutter_registry.dart';
import 'package:flutter/rendering.dart' show RenderView;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../helpers/test_app.dart';
import 'box_padding_preview_receipts.dart';
import 'docs_capture_padding.dart';
import 'docs_capture_sample.dart';
import 'docs_capture_surface.dart';
import 'docs_text_role_output.dart';

typedef _Mounted = ({
  NativeDocsCaptureSample sample,
  ValueNotifier<Offset> translation,
  int Function() factoryCalls,
});

Future<_Mounted> _mount(WidgetTester tester, {bool dark = false}) async {
  final scene = readDocsScenes(
    'button',
  ).firstWhere((scene) => scene.tag == 'Playground');
  final contract = DocsCaptureSurface(scene, sourceComponent: 'button');
  // These hashes exercise receipt mechanics, not source authentication.
  final authority = SceneValueAuthority(
    component: 'button',
    reference: scene.reference,
    tag: scene.tag,
    documentPath: 'role-output-witness-mechanics/button.md',
    documentSha256: 'a'.padLeft(64, 'a'),
    sourceClosureSha256: 'b'.padLeft(64, 'b'),
    manifestSha256: 'c'.padLeft(64, 'c'),
    sceneValueSha256: contract.sceneValueSha256,
  );
  final receipts = OfficialPreviewReceipts.capture(
    registry: kFlutterPreviewRegistry,
    epoch: 'role-output-test',
  );
  final builder = kFlutterPreviewRegistry['button']!;
  final token = receipts.authorize(
    entryKey: 'normal-button',
    component: 'button',
    variant: scene.reference,
    builder: builder,
    sceneValueAuthority: authority,
  );
  var factoryCalls = 0;
  final result = builder(scene.reference);
  factoryCalls++;
  final key = GlobalKey();
  final keyed = KeyedSubtree(key: key, child: result);
  receipts.record(token: token, keyedHandle: keyed, result: result);
  final translation = ValueNotifier(Offset.zero);
  addTearDown(translation.dispose);
  await tester.pumpWidget(
    buildTestApp(
      ValueListenableBuilder<Offset>(
        valueListenable: translation,
        child: keyed,
        builder: (context, offset, child) =>
            Transform.translate(offset: offset, child: child),
      ),
      theme: coui.ThemeData.fromCore(
        dark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  final receipt = receipts.requireMounted(
    captureRoot: key.currentContext! as Element,
    entryKey: 'normal-button',
    component: 'button',
    variant: scene.reference,
    epoch: 'role-output-test',
    sceneValueAuthority: authority,
  );
  final surface = NativeDocsCaptureSurface.bind(
    contract: contract,
    receipt: receipt,
  );
  final sample = NativeDocsCaptureSample.read(
    surface,
    padding: NativeDocsCapturePadding.bind(surface: surface),
  );
  return (
    sample: sample,
    translation: translation,
    factoryCalls: () => factoryCalls,
  );
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('normal owner output stays separate from style, dark=$dark', (
      tester,
    ) async {
      final mounted = await _mount(tester, dark: dark);
      final sample = mounted.sample;
      final before = sample.raw;
      final viewport = tester.view.physicalSize;
      final dpr = tester.view.devicePixelRatio;
      final output = NativeDocsTextRoleOutput.read(sample: sample);
      final paragraph = sample.surface.text;
      final raw = output.raw;
      final text = raw['paragraph']! as Map<String, Object?>;
      expect(text['allocatedRenderBoxSize'], {
        'width': paragraph.size.width,
        'height': paragraph.size.height,
      });
      expect(text['cachedLaidOutTextSize'], {
        'width': paragraph.textSize.width,
        'height': paragraph.textSize.height,
      });
      expect(text['didExceedMaxLines'], paragraph.didExceedMaxLines);
      expect(
        (text['lineMetrics']! as Map<String, Object?>)['availability'],
        'unavailable',
      );
      final roles = raw['roles']! as Map<String, Object?>;
      expect(roles.keys, unorderedEquals(['geometry', 'paint', 'text']));
      expect(raw['sourceAuthenticated'], false);
      expect(raw['sharedFrameProved'], false);
      expect(raw['wholePaintExtentProved'], false);
      expect(raw['cropCorrespondenceProved'], false);
      expect(sample.raw, before);
      expect(mounted.factoryCalls(), 1);
      expect(tester.view.physicalSize, viewport);
      expect(tester.view.devicePixelRatio, dpr);
      output.requireCurrent();
      raw.clear();
      expect(output.raw['quantity'], 'docs-owned-role-output-v1');
    });
  }

  testWidgets('non-unit DPR does not relabel physical root scale as logical', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.resetDevicePixelRatio);
    final mounted = await _mount(tester);
    final sample = mounted.sample;
    final output = NativeDocsTextRoleOutput.read(sample: sample)
      ..requireCurrent(); // The real healthy mount must succeed first.
    final surface = sample.surface;
    final view = surface.geometry.owner!.rootNode! as RenderView;
    expect(view.configuration.devicePixelRatio, 2.5);
    final roles = output.raw['roles']! as Map<String, Object?>;
    for (final (name, box) in [
      ('geometry', surface.geometry),
      ('paint', surface.paint),
      ('text', surface.text),
    ]) {
      expect(box.owner, same(view.owner));
      expect(box.owner!.rootNode, same(view));
      final logical = box.getTransformTo(null).storage.toList();
      final explicitViewTarget = box.getTransformTo(view).storage.toList();
      expect(
        explicitViewTarget,
        isNot(equals(logical)),
        reason: 'This actual DPR must expose the explicit-target root scale.',
      );
      final role = roles[name]! as Map<String, Object?>;
      final transform =
          role['localToRenderViewLogical']! as Map<String, Object?>;
      expect(transform['availability'], 'available');
      expect(transform['matrixColumnMajor'], logical);
      expect(transform['matrixColumnMajor'], isNot(equals(explicitViewTarget)));
    }
    expect(tester.view.devicePixelRatio, 2.5);
    expect(mounted.factoryCalls(), 1);
    output.requireCurrent();
  });

  testWidgets('pending actual paragraph layout is rejected without repair', (
    tester,
  ) async {
    final mounted = await _mount(tester);
    final output = NativeDocsTextRoleOutput.read(sample: mounted.sample)
      ..requireCurrent(); // Healthy baseline before the negative assertion.
    final paragraph = mounted.sample.surface.text..markNeedsLayout();
    expect(paragraph.debugNeedsLayout, true);
    expect(
      output.requireCurrent,
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'code',
          'DOCS_TEXT_ROLE_OUTPUT_LAYOUT_PENDING',
        ),
      ),
    );
    expect(paragraph.debugNeedsLayout, true);
    await tester.pump(); // Only the normal pipeline repairs the dirty layout.
    output.requireCurrent();
  });

  testWidgets('same owners with a new ancestor transform invalidate output', (
    tester,
  ) async {
    final mounted = await _mount(tester);
    final sample = mounted.sample;
    final output = NativeDocsTextRoleOutput.read(sample: sample)
      ..requireCurrent();
    final original = output.raw;
    final geometry = sample.surface.geometry;
    final originalSize = geometry.size;
    mounted.translation.value = const Offset(17, 9);
    await tester.pump();
    sample.requireCurrent(); // The existing sample's capture-local facts hold.
    expect(geometry.size, originalSize);
    expect(
      output.requireCurrent,
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'code',
          'DOCS_TEXT_ROLE_OUTPUT_CHANGED',
        ),
      ),
    );
    final fresh = NativeDocsTextRoleOutput.read(sample: sample);
    expect(fresh.raw['roles'], isNot(original['roles']));
    expect(mounted.factoryCalls(), 1);
    fresh.requireCurrent();
  });

  testWidgets('actual layout flags are current reads, not inferred defaults', (
    tester,
  ) async {
    final mounted = await _mount(tester);
    final sample = mounted.sample;
    final output = NativeDocsTextRoleOutput.read(sample: sample)
      ..requireCurrent();
    final paragraph = sample.surface.text;
    final original = paragraph.maxLines;
    final changed = original == 1 ? 2 : 1;
    paragraph.maxLines = changed;
    await tester.pump();
    sample.requireCurrent();
    expect(
      output.requireCurrent,
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'code',
          'DOCS_TEXT_ROLE_OUTPUT_CHANGED',
        ),
      ),
    );
    final fresh = NativeDocsTextRoleOutput.read(sample: sample);
    final text = fresh.raw['paragraph']! as Map<String, Object?>;
    final inputs = text['layoutInputs']! as Map<String, Object?>;
    expect(inputs['maxLines'], changed);
    paragraph.maxLines = original;
    await tester.pump();
    output.requireCurrent();
  });
}

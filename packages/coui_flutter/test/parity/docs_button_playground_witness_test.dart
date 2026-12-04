import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/previews/flutter_registry.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../helpers/test_app.dart';
import 'box_padding_preview_receipts.dart';
import 'docs_capture_surface.dart';

// The normal Markdown parser and registry supply the scene and mounted return.
// Hashes below exercise receipt mechanics, not whole-capture file attestation.
SceneValueAuthority _authority(DocsCaptureSurface contract) =>
    SceneValueAuthority(
      component: 'button',
      reference: contract.scene.reference,
      tag: contract.scene.tag,
      documentPath: 'witness-mechanics/button.md',
      documentSha256: 'a'.padLeft(64, 'a'),
      sourceClosureSha256: 'b'.padLeft(64, 'b'),
      manifestSha256: 'c'.padLeft(64, 'c'),
      sceneValueSha256: contract.sceneValueSha256,
    );

typedef _Mounted = ({
  DocsCaptureSurface contract,
  ValidatedPreviewReceipt receipt,
  Widget registryResult,
});

Future<_Mounted> _mount(
  WidgetTester tester, {
  bool dark = false,
  bool unrelatedText = false,
}) async {
  final scene = readDocsScenes('button').firstWhere(
    (scene) => scene.tag == 'Playground',
  );
  final contract = DocsCaptureSurface(scene, sourceComponent: 'button');
  final authority = _authority(contract);
  final manager = OfficialPreviewReceipts.capture(
    registry: kFlutterPreviewRegistry,
    epoch: 'button-surface-test',
  );
  final builder = kFlutterPreviewRegistry['button']!;
  final token = manager.authorize(
    entryKey: 'normal-button',
    component: 'button',
    variant: scene.reference,
    builder: builder,
    sceneValueAuthority: authority,
  );
  final result = builder(scene.reference); // The only normal factory call.
  final key = GlobalKey();
  final keyed = KeyedSubtree(key: key, child: result);
  manager.record(token: token, keyedHandle: keyed, result: result);
  await tester.pumpWidget(
    buildTestApp(
      unrelatedText
          ? Column(
              children: [
                const coui.Text('Web'),
                Expanded(child: keyed),
              ],
            )
          : keyed,
      theme: coui.ThemeData.fromCore(
        dark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return (
    contract: contract,
    receipt: manager.requireMounted(
      captureRoot: key.currentContext! as Element,
      entryKey: 'normal-button',
      component: 'button',
      variant: scene.reference,
      epoch: 'button-surface-test',
      sceneValueAuthority: authority,
    ),
    registryResult: result,
  );
}

NativeDocsCaptureSurface _bind(_Mounted mounted) =>
    NativeDocsCaptureSurface.bind(
      contract: mounted.contract,
      receipt: mounted.receipt,
    );

Element _only(Element parent) {
  final children = <Element>[];
  parent.visitChildren(children.add);
  expect(children, hasLength(1));
  return children.single;
}

Element _ancestor(Element child, bool Function(Element) matches) {
  Element? result;
  child.visitAncestorElements((parent) {
    if (matches(parent)) {
      result = parent;
      return false;
    }
    return true;
  });
  expect(result, isNotNull);
  return result!;
}

void _replace(WidgetTester tester, Element element, Widget replacement) {
  tester.binding.buildOwner!.buildScope(
    element,
    () => element.update(replacement),
  );
}

void _expectRejected(String control, void Function() read) {
  try {
    read();
  } on Object catch (error) {
    if (error is! StateError) rethrow;
    debugPrint('WITNESS_REJECTION $control: ${error.message}');
    return;
  }
  fail('$control accepted an unproved source');
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('normal Button surface owns its real child, dark=$dark', (
      tester,
    ) async {
      final mounted = await _mount(tester, dark: dark);
      final registryElement = mounted.receipt.registryResultElement;
      final constrained = _only(registryElement);
      final frame = _only(constrained);
      final center = _only(frame);
      expect(center.widget, isA<Center>());
      final declaredButton = (center.widget as Center).child;
      final theme = coui.Theme.of(center);
      final viewport = tester.view.physicalSize;
      final dpr = tester.view.devicePixelRatio;

      final surface = _bind(mounted);
      expect(
        surface.entryKind,
        DocsCaptureSurfaceEntryKind.normalDocumentation,
      );
      expect(surface.receipt, same(mounted.receipt));
      expect(
        surface.captureCoordinateRoot,
        same(mounted.receipt.captureRoot.findRenderObject()),
      );
      expect(surface.componentElement.widget, same(declaredButton));
      expect(surface.button, same(declaredButton));
      expect(surface.button.child, isA<coui.Text>());
      expect(surface.textElement.widget, same(surface.button.child));
      expect(
        surface.text.text.toPlainText(),
        mounted.contract.selection!.label,
      );
      expect(
        surface.button.variant.name,
        mounted.contract.selection!.props['variant'],
      );
      expect(
        surface.button.size.name,
        mounted.contract.selection!.props['size'],
      );
      expect(surface.button.leading, isNotNull);
      expect(surface.componentElement, isNot(same(frame)));
      expect(surface.componentElement, isNot(same(surface.paintElement)));
      expect(surface.textElement, isNot(same(surface.paintElement)));
      expect(
        surface.geometry,
        same(surface.componentElement.findRenderObject()),
      );
      expect(surface.paintElement.widget, isA<DecoratedBox>());
      expect(
        surface.paint.decoration,
        (surface.paintElement.widget as DecoratedBox).decoration,
      );
      expect(surface.text, isA<RenderParagraph>());
      expect(surface.layoutBoundsProveWholePaintExtent, isFalse);

      surface.requireCurrent();
      expect(mounted.receipt.registryResultElement, same(registryElement));
      expect(registryElement.widget, same(mounted.registryResult));
      expect(_only(constrained), same(frame));
      expect(coui.Theme.of(center), same(theme));
      expect(tester.view.physicalSize, viewport);
      expect(tester.view.devicePixelRatio, dpr);
    });
  }

  testWidgets('an earlier unrelated label cannot become Button text', (
    tester,
  ) async {
    final mounted = await _mount(tester, unrelatedText: true);
    final surface = _bind(mounted);
    expect(find.text('Web'), findsOneWidget);
    expect(surface.text.text.toPlainText(), mounted.contract.selection!.label);
    expect(surface.text.text.toPlainText(), isNot('Web'));
    expect(surface.textElement.widget, same(surface.button.child));
  });

  testWidgets('equal-valued foreign Button cannot borrow the declared edge', (
    tester,
  ) async {
    final mounted = await _mount(tester);
    final surface = _bind(mounted);
    final foreign = surface.button.copyWith();
    expect(foreign, isNot(same(surface.button)));
    expect(foreign.variant, surface.button.variant);
    expect(foreign.size, surface.button.size);
    expect(foreign.child, same(surface.button.child));
    _replace(tester, surface.componentElement, foreign);
    await tester.pump();
    _expectRejected('foreign Button cached', surface.requireCurrent);
    _expectRejected('foreign Button fresh', () => _bind(mounted));
  });

  testWidgets('two real mounts of the retained Button do not pick item zero', (
    tester,
  ) async {
    final mounted = await _mount(tester);
    final surface = _bind(mounted);
    final center = _ancestor(
      surface.componentElement,
      (e) => e.widget is Center,
    );
    _replace(
      tester,
      center,
      Center(child: Row(children: [surface.button, surface.button])),
    );
    await tester.pump();
    final candidates = tester
        .elementList(find.byWidget(surface.button))
        .toList();
    expect(candidates, hasLength(2));
    expect(
      tester.getSize(find.byWidget(surface.button).first),
      tester.getSize(find.byWidget(surface.button).last),
    );
    _expectRejected('double mount cached', surface.requireCurrent);
    _expectRejected('double mount fresh', () => _bind(mounted));
  });

  testWidgets(
    'equal paint values and the same render box do not prove identity',
    (
      tester,
    ) async {
      final mounted = await _mount(tester);
      final surface = _bind(mounted);
      final original = surface.paintElement.widget as DecoratedBox;
      final foreign = DecoratedBox(
        decoration: original.decoration,
        position: original.position,
        child: original.child,
      );
      _replace(tester, surface.paintElement, foreign);
      await tester.pump();
      expect(surface.paintElement.renderObject, same(surface.paint));
      expect(surface.paint.decoration, original.decoration);
      _expectRejected('foreign paint cached', surface.requireCurrent);
    },
  );

  test('opaque demo keeps its original selection and remains unproved', () {
    final scene = readDocsScenes('button').firstWhere(
      (scene) => scene.attributes['demo'] == 'button/states',
    );
    final original = scene.identity;
    final contract = DocsCaptureSurface(scene, sourceComponent: 'button');
    expect(contract.scene, same(scene));
    expect(contract.selection, same(scene.selections.single));
    expect(contract.supportsButtonPlayground, isFalse);
    expect(contract.unprovedReason, contains('opaque demo'));
    expect(contract.requireButtonPlayground, throwsStateError);
    expect(scene.identity, original);
  });
}

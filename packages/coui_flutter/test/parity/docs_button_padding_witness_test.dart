import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/previews/flutter_registry.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../helpers/test_app.dart';
import 'box_padding_preview_receipts.dart';
import 'docs_capture_padding.dart';
import 'docs_capture_surface.dart';

typedef _PumpStyle =
    Future<void> Function(
      coui.CoreButtonStyle? style, {
      bool settle,
    });

typedef _Mounted = ({
  DocsCaptureSurface contract,
  ValidatedPreviewReceipt receipt,
  _PumpStyle pumpStyle,
});

Future<_Mounted> _mount(
  WidgetTester tester, {
  bool dark = false,
  TextDirection direction = TextDirection.ltr,
  coui.CoreButtonStyle? style,
}) async {
  final scene = readDocsScenes('button').firstWhere(
    (scene) => scene.tag == 'Playground',
  );
  final contract = DocsCaptureSurface(scene, sourceComponent: 'button');
  // The normal parser/factory and mounted receipt are real. These file hashes
  // exercise binder mechanics; they do not attest a whole capture's files.
  final authority = SceneValueAuthority(
    component: 'button',
    reference: scene.reference,
    tag: scene.tag,
    documentPath: 'padding-witness-mechanics/button.md',
    documentSha256: 'a'.padLeft(64, 'a'),
    sourceClosureSha256: 'b'.padLeft(64, 'b'),
    manifestSha256: 'c'.padLeft(64, 'c'),
    sceneValueSha256: contract.sceneValueSha256,
  );
  final manager = OfficialPreviewReceipts.capture(
    registry: kFlutterPreviewRegistry,
    epoch: 'button-padding-test',
  );
  final builder = kFlutterPreviewRegistry['button']!;
  final token = manager.authorize(
    entryKey: 'normal-button',
    component: 'button',
    variant: scene.reference,
    builder: builder,
    sceneValueAuthority: authority,
  );
  final result = builder(scene.reference); // One normal registry operation.
  final key = GlobalKey();
  final keyed = KeyedSubtree(key: key, child: result);
  manager.record(token: token, keyedHandle: keyed, result: result);

  Future<void> pumpStyle(
    coui.CoreButtonStyle? currentStyle, {
    bool settle = true,
  }) async {
    await tester.pumpWidget(
      buildTestApp(
        keyed,
        theme: coui.ThemeData.fromCore(
          dark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
        ),
        componentTheme: coui.CoreComponentTheme(
          button: coui.CoreButtonTheme(style: currentStyle),
        ),
        textDirection: direction,
      ),
    );
    if (settle) await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  await pumpStyle(style);
  return (
    contract: contract,
    receipt: manager.requireMounted(
      captureRoot: key.currentContext! as Element,
      entryKey: 'normal-button',
      component: 'button',
      variant: scene.reference,
      epoch: 'button-padding-test',
      sceneValueAuthority: authority,
    ),
    pumpStyle: pumpStyle,
  );
}

NativeDocsCapturePadding _bind(_Mounted mounted) =>
    NativeDocsCapturePadding.bind(
      surface: NativeDocsCaptureSurface.bind(
        contract: mounted.contract,
        receipt: mounted.receipt,
      ),
    );

void _expectRejected(String control, void Function() read) {
  try {
    read();
  } on Object catch (error) {
    if (error is! StateError) rethrow;
    debugPrint('PADDING_REJECTION $control: ${error.message}');
    return;
  }
  fail('$control accepted a changed padding source');
}

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'normal current padding stays separate from border, dark=$dark',
      (
        tester,
      ) async {
        final mounted = await _mount(tester, dark: dark);
        final viewport = tester.view.physicalSize;
        final dpr = tester.view.devicePixelRatio;
        final padding = _bind(mounted);
        expect(padding.animationElement, isNotNull);
        expect(padding.container, same(padding.containerElement.widget));
        expect(padding.paddingDeclaration, same(padding.paddingElement.widget));
        expect(
          padding.renderPadding.padding,
          padding.paddingDeclaration.padding,
        );
        expect(
          padding.ownPadding,
          padding.container.padding!.resolve(padding.textDirection),
        );
        expect(
          padding.borderInsets,
          padding.container.decoration!.padding.resolve(padding.textDirection),
        );
        expect(
          padding.renderedPadding,
          padding.renderPadding.padding.resolve(padding.textDirection),
        );
        expect(
          padding.renderPadding.child,
          same(padding.contentElement.findRenderObject()),
        );
        expect(padding.expandedConstraintProvenanceProved, isFalse);
        padding.requireCurrent();
        expect(tester.view.physicalSize, viewport);
        expect(tester.view.devicePixelRatio, dpr);
      },
    );
  }

  testWidgets('public themed directional padding and border remain distinct', (
    tester,
  ) async {
    final mounted = await _mount(
      tester,
      direction: TextDirection.rtl,
      // Test-only public ambient inputs exercise border contribution. The
      // oracle below is the actual mounted declaration, not these literals.
      style: const coui.CoreButtonStyle(
        padding: coui.CoreEdgeInsets.directional(
          start: 7,
          end: 19,
          top: 5,
          bottom: 11,
        ),
        borderColor: coui.CoreColor.primary,
        borderWidth: 3,
      ),
    );
    final padding = _bind(mounted);
    expect(padding.textDirection, TextDirection.rtl);
    expect(padding.ownPadding.left, isNot(padding.ownPadding.right));
    expect(padding.borderInsets.horizontal, greaterThan(0));
    expect(padding.renderedPadding, isNot(padding.ownPadding));
    expect(
      padding.renderedPadding,
      padding.container.padding!
          .add(padding.container.decoration!.padding)
          .resolve(padding.textDirection),
    );
    padding.requireCurrent();
  });

  testWidgets('an equal Insets instance does not change the mounted source', (
    tester,
  ) async {
    final padding = _bind(await _mount(tester));
    final actual = padding.renderPadding.padding;
    final values = actual.resolve(padding.textDirection);
    final equal = EdgeInsets.fromLTRB(
      values.left,
      values.top,
      values.right,
      values.bottom,
    );
    expect(equal, actual);
    expect(equal, isNot(same(actual)));
    padding.renderPadding.padding = equal;
    padding.requireCurrent();
  });

  testWidgets('an equal Padding widget cannot borrow the declared edge', (
    tester,
  ) async {
    final mounted = await _mount(tester);
    final padding = _bind(mounted);
    final original = padding.paddingDeclaration;
    final equal = Padding(padding: original.padding, child: original.child);
    tester.binding.buildOwner!.buildScope(
      padding.paddingElement,
      () => padding.paddingElement.update(equal),
    );
    await tester.pump();
    expect(padding.paddingElement.renderObject, same(padding.renderPadding));
    expect(padding.renderPadding.padding, original.padding);
    _expectRejected('equal widget cached', padding.requireCurrent);
    _expectRejected('equal widget fresh', () => _bind(mounted));
  });

  testWidgets('render padding mutation is not a public declaration', (
    tester,
  ) async {
    final mounted = await _mount(tester);
    final padding = _bind(mounted);
    final original = padding.renderPadding.padding;
    try {
      padding.renderPadding.padding = EdgeInsets.all(
        padding.renderedPadding.left + 1,
      );
      await tester.pump();
      _expectRejected('render Insets cached', padding.requireCurrent);
      _expectRejected('render Insets fresh', () => _bind(mounted));
    } finally {
      padding.renderPadding.padding = original;
    }
  });

  testWidgets('render direction mutation cannot borrow unchanged Insets', (
    tester,
  ) async {
    final mounted = await _mount(tester);
    final padding = _bind(mounted);
    final original = padding.renderPadding.textDirection;
    try {
      padding.renderPadding.textDirection = original == TextDirection.ltr
          ? TextDirection.rtl
          : TextDirection.ltr;
      await tester.pump();
      _expectRejected('render direction cached', padding.requireCurrent);
      _expectRejected('render direction fresh', () => _bind(mounted));
    } finally {
      padding.renderPadding.textDirection = original;
    }
  });

  testWidgets('animated current padding is not the outer target value', (
    tester,
  ) async {
    final mounted = await _mount(
      tester,
      style: const coui.CoreButtonStyle(
        padding: coui.CoreEdgeInsets.all(4),
        animationDuration: Duration(seconds: 1),
      ),
    );
    final before = _bind(mounted);
    await mounted.pumpStyle(
      const coui.CoreButtonStyle(
        padding: coui.CoreEdgeInsets.all(28),
        animationDuration: Duration(seconds: 1),
      ),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 250));
    final current = _bind(mounted);
    final target = current.animationTarget!.padding!.resolve(
      current.textDirection,
    );
    expect(current.ownPadding, isNot(before.ownPadding));
    expect(current.ownPadding, isNot(target));
    expect(
      current.ownPadding,
      current.container.padding!.resolve(current.textDirection),
    );
    current.requireCurrent();
    _expectRejected('previous animation frame', before.requireCurrent);
    await tester.pumpAndSettle();
    _expectRejected('interpolated frame cached', current.requireCurrent);
    expect(_bind(mounted).ownPadding, target);
  });
}

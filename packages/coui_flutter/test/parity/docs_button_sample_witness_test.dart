import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/previews/flutter_registry.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/model/property_snapshot.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../helpers/test_app.dart';
import 'box_padding_preview_receipts.dart';
import 'docs_button_consumed_surface.dart';
import 'docs_capture_padding.dart';
import 'docs_capture_sample.dart';
import 'docs_capture_surface.dart';

typedef _Mounted = ({
  NativeDocsCaptureSurface surface,
  NativeDocsCapturePadding padding,
});

Future<List<_Mounted>> _mount(
  WidgetTester tester, {
  bool dark = false,
  bool pair = false,
  TextScaler scaler = TextScaler.noScaling,
  coui.CoreButtonStyle? style,
}) async {
  final scene = readDocsScenes(
    'button',
  ).firstWhere((s) => s.tag == 'Playground');
  final contract = DocsCaptureSurface(scene, sourceComponent: 'button');
  // Hash literals are receipt-mechanics inputs, not whole-source attestation.
  final authority = SceneValueAuthority(
    component: 'button',
    reference: scene.reference,
    tag: scene.tag,
    documentPath: 'sample-witness-mechanics/button.md',
    documentSha256: 'a'.padLeft(64, 'a'),
    sourceClosureSha256: 'b'.padLeft(64, 'b'),
    manifestSha256: 'c'.padLeft(64, 'c'),
    sceneValueSha256: contract.sceneValueSha256,
  );
  final manager = OfficialPreviewReceipts.capture(
    registry: kFlutterPreviewRegistry,
    epoch: 'button-sample-test',
  );
  final keys = <GlobalKey>[];
  final children = <Widget>[];
  final builder = kFlutterPreviewRegistry['button']!;
  for (var index = 0; index < (pair ? 2 : 1); index++) {
    final token = manager.authorize(
      entryKey: 'normal-button-$index',
      component: 'button',
      variant: scene.reference,
      builder: builder,
      sceneValueAuthority: authority,
    );
    final result = builder(scene.reference); // One normal call per real mount.
    final key = GlobalKey();
    final keyed = KeyedSubtree(key: key, child: result);
    manager.record(token: token, keyedHandle: keyed, result: result);
    keys.add(key);
    children.add(keyed);
  }
  await tester.pumpWidget(
    buildTestApp(
      MediaQuery(
        data: MediaQueryData(textScaler: scaler),
        child: pair
            ? Row(
                children: [
                  for (final child in children) Expanded(child: child),
                ],
              )
            : children.single,
      ),
      theme: coui.ThemeData.fromCore(
        dark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
      ),
      componentTheme: coui.CoreComponentTheme(
        button: coui.CoreButtonTheme(style: style),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return [
    for (var index = 0; index < keys.length; index++)
      (() {
        final receipt = manager.requireMounted(
          captureRoot: keys[index].currentContext! as Element,
          entryKey: 'normal-button-$index',
          component: 'button',
          variant: scene.reference,
          epoch: 'button-sample-test',
          sceneValueAuthority: authority,
        );
        final surface = NativeDocsCaptureSurface.bind(
          contract: contract,
          receipt: receipt,
        );
        return (
          surface: surface,
          padding: NativeDocsCapturePadding.bind(surface: surface),
        );
      })(),
  ];
}

NativeDocsCaptureSample _sample(_Mounted mounted) =>
    NativeDocsCaptureSample.read(mounted.surface, padding: mounted.padding);

void _reject(String name, String code, void Function() read) {
  expect(
    read,
    throwsA(isA<StateError>().having((e) => e.message, 'code', code)),
  );
  debugPrint('SAMPLE_REJECTION $name: $code');
}

void main() {
  testWidgets('normal Button retains opacity path without promoting scalar', (
    tester,
  ) async {
    final mounted = (await _mount(tester)).single;
    final path = mounted.surface.opacityPath;
    expect(identical(mounted.surface.opacityPath, path), isTrue);
    expect(path.unsupportedReason, isNull);
    path.requireCurrent();
    mounted.surface.requireCurrent();
    final sample = _sample(mounted);
    expect(sample.values, isNot(contains(PropertyField.opacity)));
    expect(sample.unproved, contains(PropertyField.opacity));
    sample.requireCurrent();
    await tester.pumpAndSettle();
    path.requireCurrent();
    sample.requireCurrent();
  });

  testWidgets('pending actual repaint invalidates the retained opacity path', (
    tester,
  ) async {
    final mounted = (await _mount(tester)).single;
    final surface = mounted.surface;
    final path = surface.opacityPath;
    final sample = _sample(mounted);
    surface.paint.markNeedsPaint();
    _reject(
      'pending opacity path paint',
      'DOCS_OPACITY_PATH_CHANGED',
      path.requireCurrent,
    );
    _reject(
      'pending surface paint',
      'DOCS_OPACITY_PATH_CHANGED',
      surface.requireCurrent,
    );
    _reject(
      'pending sample paint',
      'DOCS_OPACITY_PATH_CHANGED',
      sample.requireCurrent,
    );
    await tester.pumpAndSettle();
    path.requireCurrent();
    sample.requireCurrent();
  });

  testWidgets('equal animation value cannot replace retained opacity owner', (
    tester,
  ) async {
    final mounted = (await _mount(tester)).single;
    final surface = mounted.surface;
    final paint = surface.paint;
    final parent = paint.parent;
    expect(parent, isA<RenderObjectWithChildMixin<RenderBox>>());
    final seat = parent! as RenderObjectWithChildMixin<RenderBox>;
    final firstAnimation = AnimationController(vsync: tester, value: 0.5);
    final replacementAnimation = AnimationController(vsync: tester, value: 0.5);
    final animated = RenderAnimatedOpacity(opacity: firstAnimation);
    seat.child = null;
    animated.child = paint;
    seat.child = animated;
    try {
      await tester.pump();
      final path = NativeButtonConsumedOpacityPath.bind(
        component: surface.componentElement,
        button: surface.button,
        geometry: surface.geometry,
        paintElement: surface.paintElement,
        paint: paint,
      );
      // This negative-only render insertion has no original element owner.
      // It must remain unproved even with a valid actual opacity layer.
      expect(path.unsupportedReason, isNotNull);
      path.requireCurrent();
      expect(identical(firstAnimation, replacementAnimation), isFalse);
      animated.opacity = replacementAnimation;
      expect(animated.opacity.value, firstAnimation.value);
      expect(path.requireCurrent, throwsA(isA<StateError>()));
    } finally {
      seat.child = null;
      animated.child = null;
      seat.child = paint;
      animated.dispose();
      firstAnimation.dispose();
      replacementAnimation.dispose();
    }
    await tester.pump();
  });

  testWidgets('opacity contract retains unknown render path as unproved', (
    tester,
  ) async {
    final mounted = (await _mount(tester)).single;
    final surface = mounted.surface;
    final paint = surface.paint;
    final parent = paint.parent;
    expect(parent, isA<RenderObjectWithChildMixin<RenderBox>>());
    final seat = parent! as RenderObjectWithChildMixin<RenderBox>;
    expect(identical(seat.child, paint), isTrue);
    final unknown = _UnknownOpacityProxy();
    seat.child = null;
    unknown.child = paint;
    seat.child = unknown;
    try {
      expect(surface.opacityPath.requireCurrent, throwsA(isA<StateError>()));
      final unsupported = NativeButtonConsumedOpacityPath.bind(
        component: surface.componentElement,
        button: surface.button,
        geometry: surface.geometry,
        paintElement: surface.paintElement,
        paint: paint,
      );
      expect(unsupported.unsupportedReason, isNotNull);
      unsupported.requireCurrent();
      // Even an equal-looking replacement is a different retained render edge.
      final replacement = _UnknownOpacityProxy();
      seat.child = null;
      unknown.child = null;
      replacement.child = paint;
      seat.child = replacement;
      try {
        expect(unsupported.requireCurrent, throwsA(isA<StateError>()));
      } finally {
        seat.child = null;
        replacement.child = null;
        seat.child = unknown;
        unknown.child = paint;
        replacement.dispose();
      }
    } finally {
      seat.child = null;
      unknown.child = null;
      seat.child = paint;
      unknown.dispose();
    }
    await tester.pump();
  });

  for (final dark in [false, true]) {
    testWidgets('normal selected channels retain all17 results, dark=$dark', (
      tester,
    ) async {
      final mounted = (await _mount(tester, dark: dark)).single;
      final viewport = tester.view.physicalSize;
      final dpr = tester.view.devicePixelRatio;
      final sample = _sample(mounted);
      expect({
        ...sample.values.keys,
        ...sample.unproved.keys,
      }, PropertyField.values.toSet());
      expect(sample.values.keys.any(sample.unproved.containsKey), isFalse);
      expect(
        sample.values[PropertyField.widthPx],
        roundPx(mounted.surface.geometry.size.width),
      );
      expect(
        sample.values[PropertyField.heightPx],
        roundPx(mounted.surface.geometry.size.height),
      );
      final padding = sample.values[PropertyField.paddingPx]! as FourSidePx;
      expect(padding.toJson(), [
        roundPx(mounted.padding.ownPadding.top),
        roundPx(mounted.padding.ownPadding.right),
        roundPx(mounted.padding.ownPadding.bottom),
        roundPx(mounted.padding.ownPadding.left),
      ]);
      for (final field in [
        PropertyField.outlineWidthPx,
        PropertyField.outlineOffsetPx,
        PropertyField.opacity,
      ]) {
        expect(sample.unproved, contains(field));
        expect(sample.values, isNot(contains(field)));
      }
      final decoration = mounted.surface.paint.decoration as BoxDecoration;
      if (decoration.border == null) {
        expect(sample.values[PropertyField.borderWidthPx], 0);
        expect(sample.unproved, contains(PropertyField.borderColor));
      }
      final span = mounted.surface.text.text;
      expect(
        span.toPlainText(),
        (mounted.surface.button.child as coui.Text).data,
      );
      if (span.style?.fontSize != null) {
        expect(
          sample.values[PropertyField.fontSizePx],
          roundPx(span.style!.fontSize!),
        );
      }
      final valueNames = sample.values.keys.map((f) => f.name).join(',');
      final unprovedNames = sample.unproved.keys.map((f) => f.name).join(',');
      debugPrint(
        'NATIVE_SAMPLE_FIELDS ${dark ? 'dark' : 'light'} '
        'values=$valueNames unproved=$unprovedNames',
      );
      sample.requireCurrent();
      expect(tester.view.physicalSize, viewport);
      expect(tester.view.devicePixelRatio, dpr);
    });
  }

  testWidgets('fractional actual typed alpha is not decoded through ARGB', (
    tester,
  ) async {
    final mounted = (await _mount(
      tester,
      style: coui.CoreButtonStyle(
        foregroundColor: coui.CoreColor.onPrimary.scaleAlpha(0.12349),
      ),
    )).single;
    final sample = _sample(mounted);
    final actual = mounted.surface.text.text.style!.color!;
    final value = sample.values[PropertyField.color]! as NormalizedColor;
    expect(value.a, roundAlpha(actual.a));
    final byteAlpha = ((actual.toARGB32() >> 24) & 0xff) / 255;
    expect(
      roundAlpha(actual.a),
      isNot(roundAlpha(byteAlpha)),
      reason: 'The fixture must exercise the alpha precision difference.',
    );
  });

  testWidgets('normal nonidentity text scaling remains explicitly unproved', (
    tester,
  ) async {
    final mounted = (await _mount(
      tester,
      scaler: const TextScaler.linear(1.25),
    )).single;
    expect(mounted.surface.text.textScaler, isNot(TextScaler.noScaling));
    final sample = _sample(mounted);
    for (final field in [
      PropertyField.fontFamily,
      PropertyField.fontWeight,
      PropertyField.fontSizePx,
      PropertyField.lineHeightPx,
      PropertyField.letterSpacingPx,
      PropertyField.color,
    ]) {
      expect(sample.values, isNot(contains(field)));
      expect(sample.unproved[field], contains('Text scaling'));
    }
  });

  testWidgets(
    'an actual exterior cast is not relabelled as own decoration shadow',
    (tester) async {
      final mounted = (await _mount(
        tester,
        style: const coui.CoreButtonStyle(boxShadow: coui.CoreShadow.md),
      )).single;
      final sample = _sample(mounted);
      expect(sample.raw['hasExteriorCast'], true);
      expect(sample.values, isNot(contains(PropertyField.boxShadow)));
      expect(
        sample.unproved[PropertyField.boxShadow],
        contains('InjectedCast'),
      );
    },
  );

  testWidgets('equal-valued foreign padding cannot supply this sample', (
    tester,
  ) async {
    final mounted = await _mount(tester, pair: true);
    expect(mounted[0].padding.ownPadding, mounted[1].padding.ownPadding);
    mounted[0].surface.requireCurrent();
    mounted[1].padding.requireCurrent();
    _reject(
      'foreign padding',
      'DOCS_CAPTURE_SAMPLE_FOREIGN_PADDING',
      () => NativeDocsCaptureSample.read(
        mounted[0].surface,
        padding: mounted[1].padding,
      ),
    );
  });

  testWidgets('a changed actual layout value invalidates the sample cache', (
    tester,
  ) async {
    final mounted = (await _mount(tester)).single;
    final sample = _sample(mounted);
    final geometry = mounted.surface.geometry;
    expect(geometry, isA<RenderConstrainedBox>());
    final constrained = geometry as RenderConstrainedBox;
    final before = constrained.additionalConstraints;
    final width = geometry.size.width;
    try {
      constrained.additionalConstraints = before.tighten(width: width + 12);
      await tester.pump();
      expect(geometry.size.width, isNot(width));
      // The owner pointers are still current. The new sample raw-value guard,
      // rather than an earlier identity guard, must reject the cached read.
      mounted.surface.requireCurrent();
      mounted.padding.requireCurrent();
      _reject(
        'same-owner raw geometry',
        'DOCS_CAPTURE_SAMPLE_CHANGED',
        sample.requireCurrent,
      );
      expect(
        _sample(mounted).values[PropertyField.widthPx],
        roundPx(geometry.size.width),
      );
    } finally {
      constrained.additionalConstraints = before;
    }
  });

  testWidgets(
    'an equal RichText declaration invalidates only the cached read',
    (tester) async {
      final mounted = (await _mount(tester)).single;
      final sample = _sample(mounted);
      final paragraph = mounted.surface.text;
      final originalRenderSpan = paragraph.text;
      final owner = tester.element(
        find.byElementPredicate(
          (element) =>
              element is RenderObjectElement &&
              identical(element.renderObject, paragraph),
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
      expect(equalSpan, span);
      expect(equalSpan, isNot(same(span)));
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
      expect(paragraph.text, same(originalRenderSpan));
      expect(equal.text, paragraph.text);
      expect(equal.text, isNot(same(paragraph.text)));
      mounted.surface.requireCurrent();
      mounted.padding.requireCurrent();
      _reject(
        'equal RichText declaration',
        'DOCS_CAPTURE_SAMPLE_CHANGED',
        sample.requireCurrent,
      );
      final fresh = _sample(mounted)..requireCurrent();
      expect(fresh.values, sample.values);
      expect(fresh.unproved, sample.unproved);
    },
  );

  testWidgets(
    'a foreign render span cannot borrow the real label declaration',
    (tester) async {
      final mounted = (await _mount(tester)).single;
      final paragraph = mounted.surface.text;
      final original = paragraph.text;
      try {
        paragraph.text = TextSpan(
          text: original.toPlainText(),
          style: const TextStyle(fontSize: 91, letterSpacing: 13),
        );
        await tester.pump();
        final fresh = NativeDocsCaptureSurface.bind(
          contract: mounted.surface.contract,
          receipt: mounted.surface.receipt,
        );
        final padding = NativeDocsCapturePadding.bind(surface: fresh);
        _reject(
          'foreign render span',
          'DOCS_CAPTURE_SAMPLE_TEXT_CHANNEL_CHANGED',
          () => NativeDocsCaptureSample.read(fresh, padding: padding),
        );
      } finally {
        paragraph.text = original;
      }
    },
  );
}

// A negative-only actual render object, deliberately outside the closed SDK
// neutral-class contract even though its current paint delegates unchanged.
class _UnknownOpacityProxy extends RenderProxyBox {}

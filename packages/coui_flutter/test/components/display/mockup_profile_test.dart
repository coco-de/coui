import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'mockup_foldable_harness.dart';

const Key _kSlot = ValueKey('measured content');

/// Bounds in the host's logical coordinates, including the face transform.
Rect _paintedBounds(WidgetTester tester, Finder finder) {
  final box = tester.renderObject<RenderBox>(finder);
  return Rect.fromPoints(
    box.localToGlobal(Offset.zero),
    box.localToGlobal(box.size.bottomRight(Offset.zero)),
  );
}

MockupProfileSelection _selection(String id) {
  final model = MockupProfiles.byId(id);
  return MockupProfileSelection(
    model: model,
    condition: model.defaultCondition,
  );
}

void main() {
  test('all constructors produce one type and retain the legacy inputs', () {
    final previews = <Mockup>[
      const Mockup.browser(addressBar: null),
      const Mockup.device(child: SizedBox.shrink()),
      const Mockup.foldable(child: SizedBox.shrink()),
      const Mockup.desktop(child: Text('주문 확인')),
    ];
    final desktop = previews.last as MockupBrowser;
    expect(desktop.addressBar, isNull);
    expect(desktop.showControls, isTrue);
    expect(desktop.child, isA<Text>());
    expect((previews[0] as MockupBrowser).addressBar, isNull);
    expect(previews[1], isA<MockupDevice>());
    expect(previews[2], isA<MockupFoldable>());
  });

  test('standalone code keeps multiline input and row prefixes', () {
    final source = MockupCode.fromString('  first\n\n');
    const rows = MockupCode(
      lines: [CoreCodeLine(text: 'last', prefix: '+')],
    );
    expect(source, isNot(isA<Mockup>()));
    expect(source.lines.map((line) => line.text), [
      '  first',
      '',
      '',
    ]);
    expect(rows.lines.single.prefix, '+');
  });

  testWidgets('one transform scales the safe window and inspection layers', (
    tester,
  ) async {
    final selection = _selection('iphone-15-pro');
    final view = selection.resolve();
    var taps = 0;
    final target = GestureDetector(
      key: _kSlot,
      behavior: HitTestBehavior.opaque,
      onTap: () => taps++,
      child: const SizedBox.expand(),
    );

    Future<Rect> show(MockupContentFit fit, {bool layers = false}) async {
      await tester.pumpWidget(
        foldableApp(
          Mockup.device(
            width: (view.width + MockupViewport.rail * 2) / 2,
            profile: selection,
            contentFit: fit,
            measurements: layers ? MockupMeasurement.values.toSet() : const {},
            showCutouts: layers,
            showSafeArea: layers,
            showCamera: layers,
            showSystemBars: layers,
            child: target,
          ),
        ),
      );
      return _paintedBounds(tester, find.byKey(_kSlot));
    }

    final full = await show(.fullScreen);
    final safe = await show(.safeArea);
    expect(full.size, const Size(196.5, 426));
    expect(safe.top - full.top, closeTo(29.5, 1e-6));
    expect(safe.height, closeTo(379.5, 1e-6));
    expect(await show(.safeArea, layers: true), safe);
    final surface = Theme.of(
      tester.element(find.byKey(_kSlot)),
    ).colorScheme.resolve(CoreColor.success).toValue();
    final tint = surface.withValues(alpha: surface.a * CoreOpacity.opacity16);
    final fill = find.byWidgetPredicate((widget) {
      if (widget is! DecoratedBox) return false;
      final decoration = widget.decoration;
      return decoration is BoxDecoration &&
          decoration.color == tint &&
          decoration.border == null;
    });
    expect(_paintedBounds(tester, fill), safe);
    await tester.tapAt(safe.topLeft + const Offset(1, 1));
    expect(taps, 1);
  });

  testWidgets(
    'inspection tints keep the active palette and multiply its alpha',
    (tester) async {
      const safe = CoreColor(0x804135ac);
      const margin = CoreColor(0x99ed493e);
      await tester.pumpWidget(
        foldableApp(
          Theme(
            data: ThemeData(
              colorScheme: CoreThemePresets.darkColorScheme
                  .copyWith(
                    success: safe,
                    categoryOrange: margin,
                  )
                  .resolved(.dark),
            ),
            child: Mockup.device(
              width: 180,
              profile: _selection('iphone-15-pro'),
              showSafeArea: true,
              child: const SizedBox.expand(key: _kSlot),
            ),
          ),
        ),
      );
      final fills = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .map((d) => d.color);
      expect(
        fills,
        contains(
          safe.toValue().withValues(
            alpha: safe.toValue().a * CoreOpacity.opacity16,
          ),
        ),
      );
      expect(
        fills,
        contains(
          margin.toValue().withValues(
            alpha: margin.toValue().a * CoreOpacity.opacity25,
          ),
        ),
      );
    },
  );

  testWidgets('a Flip7 header consumes its simulated safe area exactly once', (
    tester,
  ) async {
    final model = MockupProfiles.galaxyZFlip7;
    final selection = MockupProfileSelection(
      model: model,
      condition: model.defaultCondition,
    );
    final insets = selection.resolve(foldAngle: 180).safeInsets!;
    expect(insets.top, closeTo(36.33, .02));
    Rect? header;
    for (final fit in MockupContentFit.values) {
      for (final guides in [false, true]) {
        await tester.pumpWidget(
          foldableApp(
            Mockup.foldable(
              width: 280,
              profile: selection,
              foldAngle: 180,
              contentFit: fit,
              showSafeArea: guides,
              child: const SafeArea(child: SizedBox.expand(key: _kSlot)),
            ),
          ),
        );
        final safeArea = find
            .ancestor(of: find.byKey(_kSlot), matching: find.byType(SafeArea))
            .first;
        final media = MediaQuery.of(tester.element(safeArea));
        final top = fit == MockupContentFit.fullScreen ? insets.top : 0.0;
        expect(media.padding.top, top);
        expect(media.viewPadding.top, top);
        final bounds = _paintedBounds(tester, find.byKey(_kSlot));
        header ??= bounds;
        expect((bounds.topLeft - header.topLeft).distance, lessThan(.01));
        expect(
          (bounds.bottomRight - header.bottomRight).distance,
          lessThan(.01),
        );
      }
    }
  });

  testWidgets(
    'generic resolution scales the native viewport into the same content slot',
    (tester) async {
      const template = MockupDevice(
        width: 210,
        child: SizedBox.expand(key: _kSlot),
      );
      for (final device in CoreMockupDevice.values) {
        for (final orientation in CoreMockupOrientation.values) {
          final defaults = CoreMockupDeviceStyle.defaultsByDevice[device]!;
          final nativeWidth = orientation == .landscape
              ? defaults.landscapeSystemBarReferenceWidth!
              : defaults.systemBarReferenceWidth!;
          final preview = template.copyWith(
            device: device,
            orientation: orientation,
          );
          final target = find.byKey(_kSlot);
          await tester.pumpWidget(foldableApp(preview));
          final originalBounds = _paintedBounds(tester, target);
          final displayedMedia = MediaQuery.sizeOf(tester.element(target));
          await tester.pumpWidget(
            foldableApp(preview.copyWith(useDeviceResolution: true)),
          );
          expect(
            MediaQuery.sizeOf(tester.element(target)).width,
            closeTo(nativeWidth, .001),
          );
          final painted = _paintedBounds(tester, target);
          expect(
            (painted.topLeft - originalBounds.topLeft).distance,
            lessThan(.001),
          );
          expect(
            (painted.bottomRight - originalBounds.bottomRight).distance,
            lessThan(.001),
          );
          expect(
            tester.getSize(target).width,
            closeTo(
              originalBounds.width * nativeWidth / displayedMedia.width,
              .001,
            ),
          );
          expect(MediaQuery.paddingOf(tester.element(target)), EdgeInsets.zero);
        }
      }
      await tester.pumpWidget(
        foldableApp(
          Mockup.device(
            useDeviceResolution: true,
            profile: _selection('iphone-15-pro'),
            child: const SizedBox.expand(key: _kSlot),
          ),
        ),
      );
      expect(
        MediaQuery.sizeOf(tester.element(find.byKey(_kSlot))),
        const Size(393, 852),
      );
    },
  );

  testWidgets('the moving pane follows a portrait and rotated Flip7 hinge', (
    tester,
  ) async {
    final model = MockupProfiles.galaxyZFlip7;
    for (final rotation in MockupRotation.values) {
      final profile = MockupProfileSelection(
        model: model,
        condition: model.defaultCondition.copyWith(rotation: rotation),
      );
      Future<void> draw(double angle) => tester.pumpWidget(
        foldableApp(
          Mockup.foldable(
            profile: profile,
            width: 280,
            foldAngle: angle,
            mockupFoldableStyle: kAtOnce,
            child: const SizedBox.expand(),
          ),
        ),
      );
      await draw(180);
      await draw(144);
      final top = rotation == MockupRotation.portrait;
      final bottom = rotation == MockupRotation.portraitUpsideDown;
      final side = top
          ? 'top'
          : bottom
          ? 'bottom'
          : rotation == MockupRotation.landscapeLeft
          ? 'right'
          : 'left';
      final mask = tester.widget<FractionallySizedBox>(
        find.byKey(ValueKey('mockup.fold.blur.$side')),
      );
      expect(mask.heightFactor, top || bottom ? .5 : 1);
      expect(mask.widthFactor, top || bottom ? 1 : .5);
    }
  });

  testWidgets(
    'Flip7 keeps its child upright and folds across the selected hinge',
    (tester) async {
      final model = MockupProfiles.galaxyZFlip7;
      final content = StatefulBuilder(
        key: _kSlot,
        builder: (_, _) => const SizedBox.expand(),
      );
      State<StatefulBuilder>? original;
      for (final rotation in MockupRotation.values) {
        final portrait =
            rotation == MockupRotation.portrait ||
            rotation == MockupRotation.portraitUpsideDown;
        final profile = MockupProfileSelection(
          model: model,
          condition: model.defaultCondition.copyWith(rotation: rotation),
        );
        for (final angle in [180.0, 90.0, 45.0, 0.0, 45.0, 180.0]) {
          await tester.pumpWidget(
            foldableApp(
              Mockup.foldable(
                profile: profile,
                width: 180,
                foldAngle: angle,
                mockupFoldableStyle: kAtOnce,
                child: content,
              ),
            ),
          );
          final target = find.byKey(_kSlot);
          final state = tester.state<State<StatefulBuilder>>(target);
          original ??= state;
          expect(state, same(original));
          final view = profile.resolve(foldAngle: angle);
          expect(tester.getSize(target), Size(view.width, view.height));
          final media = MediaQuery.of(tester.element(target));
          if (angle == 0) {
            expect(media.displayFeatures, isEmpty);
          } else {
            final line = media.displayFeatures.single.bounds;
            expect(line.width, portrait ? view.width : 0);
            expect(line.height, portrait ? 0 : view.height);
          }
          if (angle == 45) {
            expect(view.display, MockupDisplay.inner);
            expect(find.byKey(const ValueKey('cover')), findsNothing);
          }
          if (angle == 0 || angle == 180) {
            final box = tester.renderObject<RenderBox>(target);
            final origin = box.localToGlobal(Offset.zero);
            final right = box.localToGlobal(Offset(box.size.width, 0)) - origin;
            final down = box.localToGlobal(Offset(0, box.size.height)) - origin;
            expect(right.dx, greaterThan(0));
            expect(right.dy.abs(), lessThan(.001));
            expect(down.dy, greaterThan(0));
            expect(down.dx.abs(), lessThan(.001));
          }
          if (angle == 90) {
            final chrome = resolveMockupFoldable(
              tester.element(find.byType(MockupFoldable)),
              widgetWidth: 180,
              profile: profile,
            );
            expect(chrome.horizontalHinge, portrait);
            expect(
              chrome.hingeX,
              closeTo((portrait ? chrome.height : chrome.width) / 2, .001),
            );
          }
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

  testWidgets('fold switch preserves one child and uses each selected window', (
    tester,
  ) async {
    final selection = _selection('iphone-duo');
    final content = StatefulBuilder(
      key: _kSlot,
      builder: (_, _) => const SizedBox.expand(),
    );
    State<StatefulBuilder>? initial;
    for (final angle in [0.0, 93.0, 180.0, 0.0]) {
      await tester.pumpWidget(
        foldableApp(
          Mockup.foldable(
            profile: selection,
            foldAngle: angle,
            width: 240,
            mockupFoldableStyle: kAtOnce,
            contentFit: .safeArea,
            showSafeArea: true,
            child: content,
          ),
        ),
      );
      final target = find.byKey(_kSlot);
      expect(target, findsOneWidget);
      final state = tester.state<State<StatefulBuilder>>(target);
      initial ??= state;
      expect(state, same(initial));
      final view = selection.resolve(foldAngle: angle);
      final rect = view.contentRect(.safeArea);
      expect(tester.getSize(target), Size(rect.width, rect.height));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'split window clips its own corners and positions the safe child once',
    (tester) async {
      final model = MockupProfiles.iphoneDuo;
      final capture = model.captures.singleWhere(
        (c) => c.condition.windowMode == 'split-right',
      );
      final selection = MockupProfileSelection(
        model: model,
        condition: capture.condition,
      );
      var taps = 0;
      final target = GestureDetector(
        key: _kSlot,
        behavior: HitTestBehavior.opaque,
        onTap: () => taps++,
        child: const SizedBox.expand(),
      );
      Future<Rect> show(MockupContentFit fit) async {
        await tester.pumpWidget(
          foldableApp(
            Mockup.foldable(
              profile: selection,
              foldAngle: 180,
              width: selection.resolve(foldAngle: 180).bodyWidth / 2,
              contentFit: fit,
              child: target,
            ),
          ),
        );
        return _paintedBounds(tester, find.byKey(_kSlot));
      }

      final full = await show(.fullScreen);
      expect(full.size, const Size(234.5, 334.5));
      await tester.tapAt(full.topLeft + const Offset(.5, .5));
      expect(taps, 0);
      await tester.tapAt(full.center);
      expect(taps, 1);
      final safe = await show(.safeArea);
      expect(safe.topLeft, full.topLeft);
      expect(safe.width, full.width - 42);
      expect(safe.height, full.height - 17);
      expect(FoldScope.of(tester.element(find.byKey(_kSlot))).folds, isEmpty);
    },
  );

  testWidgets('Duo folds around a landscape inner canvas and portrait cover', (
    tester,
  ) async {
    final profile = _selection('iphone-duo');
    await tester.pumpWidget(
      foldableApp(
        Mockup.foldable(
          foldAngle: 0,
          width: 240,
          profile: profile,
          child: const SizedBox.expand(key: _kSlot),
        ),
      ),
    );
    final stage = stageOf(tester);
    expect(stage.size.width, 240);
    // Native glass and the two rails define the stationary stage.
    final inner = profile.resolve(foldAngle: 180);
    expect(
      stage.size.height,
      closeTo(240 * inner.bodyHeight / inner.bodyWidth, .01),
    );
    final cover = tester.getSize(find.byKey(_kSlot));
    expect(cover, const Size(466, 678));
    final painted = _paintedBounds(tester, find.byKey(_kSlot));
    expect(painted.width, greaterThan(110));
    expect(painted.height, greaterThan(stage.size.height * .95));
  });

  testWidgets(
    'nested frames keep explicit colors local and restore gradients',
    (tester) async {
      const fixed = CoreColor(0xff334155);
      const toolbar = CoreColor(0xffdbeafe);
      const style = CoreMockupDeviceStyle(
        railGradient: CoreMockupDeviceStyle.defaultRailGradient,
      );
      for (final frame in [null, CoreColor.primary, fixed, null]) {
        await tester.pumpWidget(
          foldableApp(
            Mockup.device(
              width: 480,
              frameColor: frame,
              mockupDeviceStyle: style,
              child: const Mockup.browser(
                addressBar: null,
                frameColor: toolbar,
              ),
            ),
          ),
        );
        final device = find.byType(MockupDevice);
        final context = tester.element(device);
        final chrome = resolveMockupDevice(
          context,
          device: .phone,
          orientation: .portrait,
          widgetWidth: 480,
          frameColor: frame,
          mockupDeviceStyle: style,
        );
        if (frame == null) {
          expect(
            chrome.containerStyle.backgroundGradient,
            CoreMockupDeviceStyle.defaultRailGradient,
          );
        } else {
          expect(chrome.containerStyle.backgroundGradient, isNull);
          expect(chrome.containerStyle.backgroundColor, frame);
        }
        final fills = tester
            .widgetList<Container>(
              find.descendant(
                of: find.byType(MockupBrowser),
                matching: find.byType(Container),
              ),
            )
            .map((c) => c.decoration)
            .whereType<BoxDecoration>()
            .map((d) => d.color);
        expect(fills, contains(const Color(0xffdbeafe)));
      }
    },
  );

  testWidgets('all foldable faces and exposed edges use the frame token', (
    tester,
  ) async {
    for (final angle in [0.0, 144.0, 180.0]) {
      await tester.pumpWidget(
        foldableApp(
          Mockup.foldable(
            foldAngle: angle,
            frameColor: CoreColor.primary,
            mockupFoldableStyle: kAtOnce,
            child: const SizedBox.shrink(),
          ),
        ),
      );
      final faces = tester.widgetList<MockupDevice>(find.byType(MockupDevice));
      expect(faces, isNotEmpty);
      expect(
        faces.map((face) => face.frameColor),
        everyElement(CoreColor.primary),
      );
      final context = tester.element(find.byType(MockupFoldable));
      final colors = Theme.of(context).colorScheme;
      final chrome = resolveMockupFoldable(
        context,
        widgetWidth: 300,
        frameColor: CoreColor.primary,
      );
      expect(chrome.edgeColor, colors.resolve(CoreColor.primary).toValue());
    }
  });

  testWidgets('fixed and token frame colors affect paint without moving code', (
    tester,
  ) async {
    const token = CoreColor.primary;
    const fixed = CoreColor(0xff334155);
    Rect? line;
    for (final frame in [null, token, fixed, null]) {
      await tester.pumpWidget(
        foldableApp(MockupCode.fromString('first line', frameColor: frame)),
      );
      final rect = _paintedBounds(tester, find.text('first line'));
      line ??= rect;
      expect(rect, line);
      if (frame != null) {
        final frameBox = tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .singleWhere((d) => d.position == DecorationPosition.foreground);
        final paint = frameBox.decoration as BoxDecoration;
        final theme = Theme.of(tester.element(find.byType(MockupCode)));
        expect(
          (paint.border! as Border).top.color,
          theme.colorScheme.resolve(frame).toValue(),
        );
      }
    }
  });
}

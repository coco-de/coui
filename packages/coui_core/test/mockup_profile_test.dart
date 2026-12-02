import 'dart:convert';
import 'dart:io';

import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

MockupViewport lookup(MockupProfile model, [MockupCondition? condition]) =>
    MockupProfileSelection(
      model: model,
      condition: condition ?? model.defaultCondition,
    ).resolve();

void main() {
  test(
    'fold preview references are opt-in and leave exact measurements empty',
    () {
      final model = MockupProfiles.iphoneDuo;
      final open = model.captures.singleWhere(
        (c) => c.id == 'duo-reference-open-split-right',
      );
      final exact = MockupProfileSelection(
        model: model,
        condition: open.condition,
      );
      final preview = MockupProfileSelection(
        model: model,
        condition: open.condition,
        previewFoldSafeArea: true,
      );
      final view = preview.resolve(foldAngle: 97);
      expect(exact.resolve(foldAngle: 97).safeAreaReference, isNull);
      expect(view.capture, isNull);
      expect(view.safeRect, isNull);
      expect(view.regions, isEmpty);
      expect(view.safeAreaReference?.window, open.window);
      expect(view.safeAreaReference?.capture, same(open));
      expect(preview.resolve(foldAngle: 180).safeAreaReference, isNull);
      expect(preview.resolve(foldAngle: 3).safeAreaReference, isNull);
    },
  );

  test('profile keys and source IDs uniquely identify the bundled windows', () {
    final ids = <String>{};
    for (final profile in MockupProfiles.models) {
      final conditions = <MockupCondition>{};
      for (final record in profile.captures) {
        expect(ids.add(record.id), isTrue);
        expect(conditions.add(record.condition), isTrue);
        final view = lookup(profile, record.condition);
        expect(view.capture, same(record));
        final w = view.window;
        expect(w.left, greaterThanOrEqualTo(0));
        expect(w.top, greaterThanOrEqualTo(0));
        expect(w.left + w.width, lessThanOrEqualTo(view.width));
        expect(w.top + w.height, lessThanOrEqualTo(view.height));
        expect(record.source.reference, isNotEmpty);
        expect(DateTime.tryParse(record.source.date), isNotNull);
        expect(record.source.version, isNotEmpty);
        if (!record.source.reference.startsWith('https://')) {
          expect(File(record.source.reference).existsSync(), isTrue);
        }
      }
    }
  });

  test(
    '18 Pro Max simulator and zoom records stay distinct',
    () {
      final model = MockupProfiles.iphone18ProMax;
      final normal = lookup(model);
      expect(
        (
          normal.width,
          normal.height,
          normal.safeInsets?.top,
          normal.safeInsets?.bottom,
        ),
        (440, 956, 62, 34),
      );
      for (final sample in model.captures.where(
        (row) => row.source.kind == MockupSourceKind.simulator,
      )) {
        final raw =
            jsonDecode(File(sample.source.reference).readAsStringSync()) as Map;
        final insets = sample.safeInsets!;
        expect(raw['insetsTRBL'], [
          insets.top,
          insets.right,
          insets.bottom,
          insets.left,
        ]);
        expect(raw['orientation'], switch (sample.condition.rotation) {
          MockupRotation.landscapeLeft => 4,
          MockupRotation.landscapeRight => 3,
          _ => 1,
        });
      }
      final zoom = model.captures.singleWhere(
        (row) => row.id == 'iphone-18-pro-max-reference-zoomed-portrait',
      );
      final view = lookup(model, zoom.condition);
      expect((view.width, view.height, view.screen.scale), (375, 812, 3));
      expect(
        (view.safeRect!.height, view.safeInsets!.top, view.safeInsets!.bottom),
        (730, 53, 29),
      );
      expect(view.capture?.source.kind, MockupSourceKind.publicReference);
      expect(
        lookup(
          model,
          zoom.condition.copyWith(rotation: .landscapeRight),
        ).window.width,
        812,
      );
      expect(
        lookup(
          model,
          zoom.condition.copyWith(rotation: .portraitUpsideDown),
        ).safeInsets,
        isNull,
      );
      expect(
        lookup(model, model.defaultCondition.copyWith(zoom: 'zoomed')).capture,
        isNull,
      );
    },
  );

  test('iOS raw safe area and display geometry stay independent of scale', () {
    final view = lookup(MockupProfiles.iphone15Pro);
    final rect = view.contentRect(.safeArea);
    expect(rect, (left: 0.0, top: 59.0, width: 393.0, height: 759.0));
    expect(view.unit, MockupUnit.pt);
    final transform = view.fitFrame(view.bodyWidth / 2, view.bodyHeight / 2);
    expect(rect.top * transform.scale, 29.5);
    expect(view.screen.logicalToPixels(view.width), 1179);
    expect(view.window, view.contentRect(.fullScreen));
  });

  test('SDK, OS, zoom, bars, window and rotation cannot borrow a record', () {
    final model = MockupProfiles.iphone15Pro;
    final key = model.defaultCondition;
    expect(
      lookup(model, key.copyWith(rotation: .landscapeLeft)).capture,
      isNotNull,
    );
    for (final other in [
      key.copyWith(rotation: .landscapeRight),
      key.copyWith(osBuild: 'older'),
      key.copyWith(sdk: 'older'),
      key.copyWith(zoom: 'zoomed'),
      key.copyWith(bars: 'hidden'),
      key.copyWith(windowMode: 'other'),
    ]) {
      final view = lookup(model, other);
      expect(view.capture, isNull);
      expect(view.safeInsets, isNull);
      expect(view.regions, isEmpty);
      expect(view.contentRect(.safeArea), view.window);
    }
    expect(lookup(model).safeInsets!.right, 0);
  });

  test('Duo pose drives geometry continuously and measurements exactly', () {
    final duo = MockupProfiles.iphoneDuo;
    final cover = MockupProfileSelection(
      model: duo,
      condition: duo.defaultCondition,
    );
    expect(
      cover.resolve(foldAngle: 0).capture!.source.kind,
      MockupSourceKind.simulator,
    );
    expect(cover.resolve(foldAngle: 45).display, MockupDisplay.cover);
    expect(cover.resolve(foldAngle: 45).capture, isNull);
    final opened = cover.resolve(foldAngle: 46);
    expect(opened.display, MockupDisplay.inner);
    expect(opened.condition.rotation, MockupRotation.landscapeLeft);
    expect((opened.width, opened.height), (951, 669));
    expect(cover.resolve(foldAngle: 180).capture, isNull);
    final ref = duo.captures.singleWhere(
      (c) => c.id == 'duo-reference-partial',
    );
    final inner = MockupProfileSelection(model: duo, condition: ref.condition);
    expect(inner.resolve(foldAngle: duo.partialAngle).capture, same(ref));
    expect(inner.resolve(foldAngle: 134.99).capture, isNull);
    expect(inner.resolve(foldAngle: 144).safeRect, isNull);
    expect(
      inner.resolve(foldAngle: 180).capture!.source.kind,
      MockupSourceKind.publicReference,
    );
    expect(
      inner.resolve(foldAngle: 0).condition.rotation,
      MockupRotation.portrait,
    );
  });

  test('Duo reserved regions and safe bounds use the split window origin', () {
    final duo = MockupProfiles.iphoneDuo;
    final key = duo.captures
        .singleWhere((c) => c.id == 'duo-reference-open')
        .condition;
    final right = lookup(
      duo,
      key.copyWith(splitView: true, windowMode: 'split-right'),
    );
    expect(right.window.left, 482);
    expect(right.safeRect, (
      left: 482.0,
      top: 0.0,
      width: 385.0,
      height: 635.0,
    ));
    expect(
      right.safeAreaMargins,
      unorderedEquals([
        (left: 482.0, top: 635.0, width: 469.0, height: 34.0),
        (left: 867.0, top: 0.0, width: 84.0, height: 635.0),
      ]),
    );
    expect(right.regions.single.rect.left, 867);
    expect(
      lookup(duo, key.copyWith(horizontalToolbar: true)).safeInsets!.top,
      82,
    );
    expect(
      lookup(duo, key.copyWith(innerCamera: true)).regions.map((r) => r.kind),
      contains(MockupRegionKind.camera),
    );
  });

  test(
    'Android raw captures and navigation modes are independently reproducible',
    () {
      final pixel = MockupProfiles.pixel8;
      for (final record in pixel.captures) {
        final raw =
            jsonDecode(File(record.source.reference).readAsStringSync())
                as Map<String, Object?>;
        final view = lookup(pixel, record.condition);
        final density = raw['density']! as num;
        final bars = raw['systemBarsPx']! as List<Object?>;
        final cutout = raw['displayCutoutPx']! as List<Object?>;
        expect(view.unit, MockupUnit.dp);
        expect(view.systemBars!.top, (bars[0]! as num) / density);
        expect(view.systemBars!.bottom, (bars[2]! as num) / density);
        expect(record.cutoutInsets!.top, (cutout[0]! as num) / density);
        expect(view.screen.logicalToPixels(view.width), 1080);
      }
      final gesture = lookup(MockupProfiles.galaxyS24);
      final buttons = lookup(
        gesture.model,
        gesture.condition.copyWith(navigation: '3-button'),
      );
      expect(
        (gesture.safeInsets!.bottom, buttons.safeInsets!.bottom),
        (15, 48),
      );
    },
  );

  test('Android per-edge max handles the 48/88 dp case and partial data', () {
    const key = MockupCondition(
      osBuild: 'test',
      sdk: 'test',
      display: .cover,
      navigation: '3-button',
    );
    const source = MockupSource(
      kind: .publicReference,
      reference: 'PRD Flip8 calculation fixture',
      date: '2026-11-30',
      version: 'test',
    );
    const bars = MockupInsets(top: 24, right: 0, bottom: 48, left: 3);
    const frame = (left: 10.0, top: 2.0, width: 100.0, height: 200.0);
    final model = MockupProfile(
      id: 'fixture',
      label: 'Flip8 arithmetic fixture',
      platform: .android,
      kind: .foldable,
      defaultCondition: key,
      displays: const {
        .cover: MockupDisplaySpec(
          width: 120,
          height: 205,
          scale: 2,
          source: source,
        ),
      },
      captures: [
        const MockupCapture(
          id: 'both',
          condition: key,
          source: source,
          window: frame,
          systemBars: bars,
          cutoutInsets: MockupInsets(top: 0, right: 7, bottom: 88, left: 0),
        ),
        MockupCapture(
          id: 'bars-only',
          condition: key.copyWith(navigation: 'gesture'),
          source: source,
          window: frame,
          systemBars: bars,
        ),
      ],
    );
    final view = lookup(model);
    expect(view.safeRect, (left: 13.0, top: 26.0, width: 90.0, height: 88.0));
    expect(view.safeInsets!.bottom, 88);
    final partial = lookup(model, key.copyWith(navigation: 'gesture'));
    expect(partial.safeRect, isNull);
    expect(partial.systemBars!.bottom, 48);
    expect(partial.contentRect(.safeArea), frame);
  });
  test(
    'Galaxy foldables use face-specific pixel density and hinge orientation',
    () {
      for (final model in [
        MockupProfiles.galaxyZFold7,
        MockupProfiles.galaxyZFlip7,
      ]) {
        final flip = model.horizontalHinge;
        final selection = MockupProfileSelection(
          model: model,
          condition: model.defaultCondition,
        );
        final cover = selection.resolve(foldAngle: 0);
        final inner = selection.resolve(foldAngle: 180);
        expect(cover.screen.scale, 2.625);
        expect(
          cover.screen.logicalToPixels(cover.width),
          closeTo(flip ? 948 : 1080, 0.001),
        );
        expect(
          inner.screen.logicalToPixels(inner.height),
          closeTo(flip ? 2520 : 2184, 0.001),
        );
        expect(inner.screen.scale, flip ? 3 : 2.625);
        expect(cover.safeInsets!.bottom, (flip ? 220 : 39) / 2.625);
        expect(inner.safeInsets!.top, flip ? 109 / 3 : 89 / 2.625);
        expect(inner.hasHorizontalHinge, flip);
        final rotated = lookup(
          model,
          inner.condition.copyWith(rotation: .landscapeLeft),
        );
        expect(rotated.hasHorizontalHinge, !flip);
        expect(rotated.capture, isNull);
        expect(selection.resolve(foldAngle: 143.5).safeRect, isNull);
        for (final capture in model.captures) {
          expect(capture.foldAngleMeasured, isFalse);
          expect(capture.source.kind, MockupSourceKind.publicReference);
        }
      }
    },
  );
  test(
    'Flip artwork rotates with each screen independently of captured insets',
    () {
      final flip = MockupProfiles.galaxyZFlip7;
      final selection = MockupProfileSelection(
        model: flip,
        condition: flip.defaultCondition,
      );
      final cover = selection.resolve(foldAngle: 0);
      final inner = selection.resolve(foldAngle: 180);
      expect(cover.cameraBounds, hasLength(2));
      expect(inner.cameraBounds, hasLength(1));
      final exclusion = cover.regions
          .singleWhere((r) => r.kind == MockupRegionKind.cutout)
          .rect;
      for (final lens in cover.cameraBounds) {
        expect(lens.width, lens.height);
        expect(lens.left, greaterThan(exclusion.left));
        expect(
          lens.left + lens.width,
          lessThan(exclusion.left + exclusion.width),
        );
        expect(lens.top, greaterThan(exclusion.top));
        expect(
          lens.top + lens.height,
          lessThan(exclusion.top + exclusion.height),
        );
      }
      expect(cover.safeInsets!.bottom, 220 / 2.625);
      final bent = selection.resolve(foldAngle: 52);
      expect(bent.safeInsets, isNull);
      expect(bent.regions, isEmpty);
      expect(bent.cameraBounds, orderedEquals(inner.cameraBounds));
      final rotated = lookup(
        flip,
        inner.condition.copyWith(rotation: .landscapeLeft),
      );
      final lens = inner.cameraBounds.single;
      expect(
        rotated.cameraBounds.single.left,
        inner.height - lens.top - lens.height,
      );
      expect(rotated.cameraBounds.single.top, lens.left);
    },
  );
}

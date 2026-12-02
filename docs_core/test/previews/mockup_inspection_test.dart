import 'package:coui_core/coui_core.dart';
import 'package:docs_core/previews/examples/mockup_inspection.dart';
import 'package:docs_core/previews/examples/mockup_fold_interaction.dart';
import 'package:test/test.dart';

void main() {
  test('restores the former fill switch when no measurement selection was saved', () {
    final saved = MockupInspection.playground({'safeArea': 'true'});
    expect(saved.measurements, {MockupMeasurement.safeArea});
    saved.measurementSwitches.first.change(false);
    expect(MockupInspection.playground(saved.playgroundProps).measurements, isEmpty);
    final explicit = MockupInspection.playground({'safeArea': 'true', 'measurements': 'insets'});
    expect(explicit.measurements, {MockupMeasurement.insets});
  });

  test('selected measurements follow device, display and playground restore', () {
    final panel = MockupInspection.playground({'mode': 'flip', 'model': 'galaxy-z-flip8'});
    panel.selectPosture(0);
    expect(panel.measurementReadings, isEmpty);
    for (final item in panel.measurementSwitches) {
      item.change(true);
    }
    expect(panel.measurementReadings.join(' '), contains('399.16 × 353.26 dp'));
    expect(panel.measurementReadings.join(' '), contains('(180.21, 353.26) 218.95 × 88 dp'));
    expect(panel.measurementReadings.join(' '), contains('R 5.05 / R 5.05 / R 40.84 / R 40.84'));
    expect(panel.referenceUrl, 'https://windowinsets.info/galaxy-z-flip8');
    panel.measurementSwitches[1].change(false);
    final restored = MockupInspection.playground(panel.playgroundProps);
    expect(restored.measurementReadings, orderedEquals(panel.measurementReadings));
    expect(restored.measurements, isNot(contains(MockupMeasurement.insets)));
    restored.selectModel('iphone-duo');
    expect(restored.referenceUrl, 'https://safearea.info/iphone-duo');
    expect(restored.measurementReadings.first, endsWith('pt'));
    expect(restored.code, contains('measurements: {'));
  });
  test('compact controls and Dart reproduce a rotated 1:1 Display Zoom window', () {
    final example = MockupInspection.playground({'mode': 'device', 'frameColor': 'primary'});
    expect(example.model.id, 'iphone-18-pro-max');
    expect(example.previewWidth, 220);
    expect(example.compactModels.keys, contains('iphone-15-pro'));
    expect(example.compactModels.keys, isNot(contains('iphone-duo')));
    example.deviceModeSwitches.singleWhere((entry) => entry.label == '디스플레이 확대').change(true);
    expect(example.viewport.capture?.source.kind, MockupSourceKind.publicReference);
    expect(example.viewport.width, 375);
    example.toggleActualSize();
    expect(example.previewWidth, 383);
    expect(example.viewport.scaleForWidth(example.previewWidth), 1);
    final initial = example.zoomPercent;
    example.zoomIn();
    expect(example.zoomPercent, greaterThan(initial));
    example.zoomOut();
    expect(example.zoomPercent, initial);
    example.rotateLeft();
    expect(example.viewport.width, 812);
    expect(example.previewWidth, 820);
    final replay = MockupInspection.playground(example.playgroundProps);
    expect(replay.playgroundProps, example.playgroundProps);
    expect(replay.viewport.capture, same(example.viewport.capture));
    expect(replay.code, example.code);
    expect(replay.code, contains('width: 820,'));
    expect(replay.code, contains('frameColor: const CoreColor.token(CoreColors.primary)'));
    expect(replay.code, contains("zoom: 'zoomed'"));
    expect(replay.code, contains('rotation: .landscapeLeft'));
    replay.rotateLeft();
    expect(replay.viewport.capture, isNull);
    expect(replay.readings()['화면'], '미측정');
    expect(replay.readings()['픽셀 크기 · 배율'], '미측정');
    example.rotateRight();
    example.toggleActualSize();
    expect(example.previewWidth, 220);
    expect(example.actualSize, isFalse);
  });

  test('desktop and browser share the checkout slot and carry no device state', () {
    final device = MockupInspection.playground({'mode': 'foldable'});
    for (final mode in ['desktop', 'browser']) {
      final window = MockupInspection.playground({...device.playgroundProps, 'mode': mode});
      expect(window.hasProfile, isFalse);
      expect(window.compactModels, isEmpty);
      expect(window.choices, isEmpty);
      expect(window.switches, isEmpty);
      expect(window.playgroundProps, {'mode': mode, 'frameColor': '기본'});
      expect(window.code, contains('child: checkoutScreen'));
      expect(window.code, startsWith('Mockup.$mode('));
      expect(window.code.contains('addressBar:'), mode == 'browser');
      expect(window.code, isNot(contains('profile:')));
      window.setMode('device');
      expect(window.model.id, 'iphone-18-pro-max');
    }
  });

  test('compact Duo 1:1 fits the active cover and survives a reconstructed pose', () {
    final example = MockupInspection.playground({'mode': 'foldable'});
    expect(example.previewWidth, 300);
    expect(example.compactModels.keys, ['iphone-duo', 'galaxy-z-fold7']);
    expect(example.angle, 180);
    example.toggleActualSize();
    expect(example.previewWidth, example.viewport.bodyWidth);
    example.selectPosture(0);
    final cover = example.viewport;
    final flat = example.selection.resolve(foldAngle: 180);
    final geometry = cover.fitFrame(
      example.previewWidth / 2,
      flat.bodyHeight * flat.scaleForWidth(example.previewWidth),
    );
    expect(geometry.scale, closeTo(1, 0.000001));
    example.selectPosture(135);
    example.deviceModeSwitches.singleWhere((entry) => entry.label == '내부 카메라').change(true);
    final replay = MockupInspection.playground(example.playgroundProps);
    expect(replay.angle, 135);
    expect(replay.actualSize, isTrue);
    expect(replay.condition.innerCamera, isTrue);
    expect(replay.code, example.code);
    replay.resetZoom();
    expect(replay.previewWidth, 300);
    final swapped = MockupInspection.playground({...replay.playgroundProps, 'mode': 'device'});
    expect(swapped.model.id, 'iphone-18-pro-max');
    expect(swapped.viewport.display, MockupDisplay.main);
    expect(swapped.condition.innerCamera, isFalse);
  });

  test('Duo controls, active display and reproduction code use the same selection', () {
    final example = MockupInspection()..selectModel('iphone-duo');
    example.selectDisplay(MockupDisplay.cover);
    expect(example.viewport.display, MockupDisplay.cover);
    expect(example.switches.map((item) => item.label), contains('가로 툴바'));

    example.setAngle(example.model.partialAngle);
    expect(example.viewport.display, MockupDisplay.inner);
    expect(example.condition.rotation, MockupRotation.landscapeLeft);
    expect(example.switches.map((item) => item.label), contains('Split View'));
    example.switches.singleWhere((item) => item.label == 'Split View').change(true);
    expect(example.code, contains('splitView: true'));
    expect(example.code, contains("windowMode: 'split-left'"));
    example.choices.singleWhere((choice) => choice.label == '분할 윈도').change('split-right');
    expect(example.code, contains("windowMode: 'split-right'"));

    example.choices.singleWhere((choice) => choice.label == '회전').change('landscapeRight');
    example.setAngle(121);
    expect(example.condition.rotation, MockupRotation.landscapeRight);
    expect(example.readings()['기록'], '이 조건은 미측정');
    expect(example.code, contains('foldAngle: 121.0'));
    expect(example.code, contains('display: .inner'));
    expect(example.code, contains('rotation: .landscapeRight'));

    example.setAngle(0);
    expect(example.viewport.display, MockupDisplay.cover);
    expect(example.condition.rotation, MockupRotation.portraitUpsideDown);
    expect(example.switches.map((item) => item.label), isNot(contains('Split View')));
    expect(example.code, contains('display: .cover'));
    expect(example.code, contains('splitView: false'));
    expect(example.code, contains("windowMode: 'fullscreen'"));
  });

  test('Android navigation controls select a capture and keep raw cutout data when the overlay is hidden', () {
    final example = MockupInspection()..selectModel('pixel-8');
    final gestures = example.viewport.capture;
    example.choices.singleWhere((choice) => choice.label == '내비게이션').change('3-button');
    final buttons = example.viewport.capture;
    expect(gestures, isNotNull);
    expect(buttons!.id, isNot(gestures!.id));
    expect(example.code, contains("navigation: '3-button'"));
    final before = example.readings();
    example.cutouts = false;
    expect(example.readings(), before);
  });

  test('Duo slider resolves each measured endpoint on the selected axes', () {
    final preview = MockupInspection.playground({'mode': 'foldable'});
    final motion = MockupFoldInteraction()..beginDrag();
    for (final angle in [3.0, 0.0, 3.0, 135.0, 179.0, 180.0]) {
      motion.dragTo(preview, angle);
      final view = preview.viewport;
      if (angle == 3) {
        expect(view.cameraBounds, hasLength(1));
        expect(view.regions, isEmpty);
      }
      if ([0.0, 135.0, 180.0].contains(angle)) {
        expect(view.safeInsets?.right, 84);
        expect(view.safeInsets?.bottom, 34);
        expect(MockupInspection.playground(preview.playgroundProps).viewport.capture?.id, view.capture!.id);
      } else {
        expect(view.safeInsets, isNull);
      }
    }
    preview.choices.singleWhere((c) => c.label == '회전').change('portrait');
    motion.dragTo(preview, 0);
    motion.dragTo(preview, 180);
    expect(preview.viewport.condition.rotation, MockupRotation.portrait);
    expect(preview.viewport.capture, isNull);
  });

  test('the intermediate layout is reproducible and never borrows a different rotation or mode', () {
    final demo = MockupInspection.playground({'mode': 'foldable'});
    demo.selectPosture(0);
    demo.setSliderAngle(97);
    for (final inspection in [demo, MockupInspection.playground(demo.playgroundProps)]) {
      final view = inspection.viewport;
      expect(view.safeInsets, isNull);
      expect(view.safeAreaReference?.safeInsets?.right, 84);
      expect(view.safeAreaReference?.display, MockupDisplay.inner);
      expect(inspection.readings()['안전 영역 미리보기 기준'], contains('duo-reference-'));
      inspection.rotateRight();
      expect(inspection.viewport.safeAreaReference, isNull);
    }
  });

  test('Duo open presets resolve both halves of the split window', () {
    final example = MockupInspection()
      ..selectModel('iphone-duo')
      ..selectPosture(180);
    example.switches.singleWhere((control) => control.label == 'Split View').change(true);
    final left = example.viewport;
    example.choices.singleWhere((choice) => choice.label == '분할 윈도').change('split-right');
    final right = example.viewport;
    expect(left.capture?.id, 'duo-reference-open-split-left');
    expect(right.capture?.id, 'duo-reference-open-split-right');
    expect(right.window.width, 469);
    expect(right.window.height, 669);
    expect(right.window.left, greaterThan(left.window.left));
    expect(right.capture?.windowCorners, isNotNull);
    expect(example.code, contains("windowMode: 'split-right'"));
  });

  test('Galaxy S24 reports its captured gesture and three-button bottom insets', () {
    final example = MockupInspection()..selectModel('galaxy-s24');
    expect(example.viewport.safeInsets?.bottom, 15);
    example.choices.singleWhere((choice) => choice.label == '내비게이션').change('3-button');
    expect(example.viewport.safeInsets?.bottom, 48);
    expect(example.viewport.capture?.source.kind, MockupSourceKind.publicReference);
  });
  test('Duo restores the inner camera after closing, rebuilding and opening', () {
    for (final enabled in [true, false]) {
      var preview = MockupInspection.playground({'mode': 'foldable'});
      final motion = MockupFoldInteraction();
      preview.deviceModeSwitches.singleWhere((c) => c.label == '내부 카메라').change(enabled);
      motion.beginMove(preview, 0);
      motion.advance(preview, 1);
      expect(preview.condition.innerCamera, isFalse);
      preview = MockupInspection.playground(preview.playgroundProps);
      motion.beginMove(preview, 180);
      motion.advance(preview, 0.7);
      expect(preview.condition.innerCamera, enabled);
      motion.advance(preview, 1);
      expect(preview.viewport.capture?.condition.innerCamera, enabled);
      expect(preview.viewport.regions.any((r) => r.kind == MockupRegionKind.camera), enabled);
      motion.beginDrag();
      motion.dragTo(preview, 0);
      motion.dragTo(preview, 180);
      expect(preview.condition.innerCamera, enabled);
    }
  });

  test('Flip checkout clears the physical lenses when stopped between captures', () {
    final example = MockupInspection.playground({'mode': 'flip'});
    final motion = MockupFoldInteraction();
    for (var turn = 0; turn < 4; turn++) {
      example.setAngle(12);
      final view = example.viewport;
      expect(view.capture, isNull);
      expect(view.safeInsets, isNull);
      final gap = view.safeAreaReference?.safeInsets ?? motion.appPadding(example)!;
      for (final camera in view.cameraBounds) {
        expect(
          camera.left + camera.width <= gap.left ||
              camera.top + camera.height <= gap.top ||
              camera.left >= view.width - gap.right ||
              camera.top >= view.height - gap.bottom,
          isTrue,
        );
      }
      example.fitSafeArea = false;
      expect(motion.appPadding(example), isNull);
      example.fitSafeArea = true;
      example.rotateRight();
    }
    example.selectPosture(0);
    expect(example.viewport.capture, isNotNull);
    expect(motion.appPadding(example), isNull);
    example.setAngle(45);
    expect(example.viewport.display, MockupDisplay.inner);
    expect(motion.appPadding(example), isNull);
  });

  test('Samsung poses keep the chosen navigation and distinguish hinge evidence', () {
    for (final id in ['galaxy-z-fold7', 'galaxy-z-flip7']) {
      final mode = id == 'galaxy-z-flip7' ? 'flip' : 'foldable';
      final example = MockupInspection.playground({'mode': mode, 'model': id});
      example.choices.singleWhere((c) => c.label == '내비게이션').change('3-button');
      for (final angle in [0.0, 144.0, 180.0]) {
        example.selectPosture(angle);
        final restored = MockupInspection.playground(example.playgroundProps);
        expect(restored.model.id, id);
        expect(restored.condition.navigation, '3-button');
        expect(restored.readings()['측정 각도'], '미측정');
        expect(restored.viewport.capture != null, angle != 144);
        expect(restored.code, example.code);
      }
      example.rotateRight();
      example.selectPosture(0);
      expect(example.viewport.condition.rotation, MockupRotation.landscapeRight);
      expect(example.viewport.safeInsets, isNull);
    }
  });
}

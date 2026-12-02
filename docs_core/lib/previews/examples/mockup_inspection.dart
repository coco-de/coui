import 'dart:math' as math;

import 'package:coui_core/coui_core.dart';

const mockupModes = ['device', 'foldable', 'flip', 'desktop', 'browser'];
const double mockupPhoneWidth = 220;
const double mockupFoldableWidth = 300;
const String mockupAddress = 'docs.example.com';

typedef InspectorChoice = ({
  String label,
  String selected,
  Map<String, String> options,
  void Function(String) change,
});

typedef InspectorSwitch = ({String label, bool value, bool enabled, void Function(bool) change});

/// One selection drives the active display, measurements and copyable Dart on
/// both platforms. The controls belong to the example, not to the mockup.
class MockupInspection {
  MockupInspection() : _compact = false {
    selectModel(MockupProfiles.iphone18ProMax.id);
  }

  MockupInspection.playground(Map<String, String> props) : _compact = true {
    setMode(props['mode'] ?? 'device');
    final selected = props['measurements']?.split(',') ?? const [];
    measurements = {
      for (final kind in MockupMeasurement.values)
        if (selected.contains(kind.name)) kind,
    };
    frameColor = props['frameColor'] ?? '기본';
    if (props['model'] case final id? when hasProfile && compactModels.containsKey(id)) {
      selectModel(id);
      final capture = model.captures.where((entry) => entry.id == props['capture']).firstOrNull;
      if (capture != null) selectCapture(capture);
      final display = model.displays.keys.where((entry) => entry.name == props['display']).firstOrNull;
      final rotation = MockupRotation.values.where((e) => e.name == props['rotation']).firstOrNull;
      if (props['innerCamera'] case final saved?) _innerCamera = saved == 'true';
      condition = condition.copyWith(
        display: display,
        rotation: rotation,
        navigation: props['navigation'],
        zoom: props['displayZoom'],
        windowMode: props['windowMode'],
        splitView: props['splitView'] == 'true',
        innerCamera: (display ?? condition.display) == MockupDisplay.inner && _innerCamera,
        horizontalToolbar: props['horizontalToolbar'] == 'true',
      );
      if (double.tryParse(props['angle'] ?? '') case final value?) setAngle(value);
      fitSafeArea = props['fitSafeArea'] != 'false';
      safeArea = props['safeArea'] != 'false';
      systemBars = props['systemBars'] == 'true';
      cutouts = props['cutouts'] == 'true';
      camera = props['camera'] != 'false';
      hinge = props['hinge'] != 'false';
      _zoom = int.tryParse(props['previewZoom'] ?? '')?.clamp(25, 200);
    }
  }

  final bool _compact;
  String mode = 'device';
  String frameColor = '기본';
  int? _zoom;
  bool _innerCamera = false;

  bool get hasProfile => mode == 'device' || folds;

  Map<String, String> get compactModels => {
    if (hasProfile)
      for (final entry in MockupProfiles.models)
        if (_modeFor(entry) == mode) entry.id: entry.label,
  };

  void setMode(String value) {
    mode = mockupModes.contains(value) ? value : 'device';
    if (!hasProfile) {
      resetZoom();
      return;
    }
    if (folds) {
      selectModel(mode == 'flip' ? MockupProfiles.galaxyZFlip7.id : MockupProfiles.iphoneDuo.id);
      selectPosture(180);
    } else {
      selectModel(MockupProfiles.iphone18ProMax.id);
    }
  }

  /// Fit the full unfolded body in the canvas, including tall clamshells.
  double get fitWidth {
    final width = _compact && folds ? mockupFoldableWidth : mockupPhoneWidth;
    final body = folds ? selection.resolve(foldAngle: 180) : viewport;
    return math.min(width, (maxCanvasHeight - canvasPadding) * body.bodyWidth / body.bodyHeight);
  }

  static const maxCanvasHeight = 512.0;
  static const canvasPadding = 22.0;

  // Foldable.width describes the unfolded body. The cover is fitted into a
  // slab half that width, with the unfolded body's physical aspect ratio.
  double get _nativeBodyWidth {
    if (!folds || viewport.display == MockupDisplay.inner) return viewport.bodyWidth;
    final flat = selection.resolve(foldAngle: 180);
    if (viewport.hasHorizontalHinge) {
      return math.max(viewport.bodyWidth, 2 * viewport.bodyHeight * flat.bodyWidth / flat.bodyHeight);
    }
    return math.max(2 * viewport.bodyWidth, viewport.bodyHeight * flat.bodyWidth / flat.bodyHeight);
  }

  double get previewWidth => _zoom == null ? fitWidth : _nativeBodyWidth * _zoom! / 100;
  int get zoomPercent => _zoom ?? (100 * fitWidth / _nativeBodyWidth).round();
  bool get fitsPreview => _zoom == null;
  bool get actualSize => _zoom == 100;
  bool get canZoomIn => zoomPercent < 200;
  bool get canZoomOut => zoomPercent > 25;

  void zoomIn() => _zoom = (zoomPercent + 25).clamp(25, 200);
  void zoomOut() => _zoom = (zoomPercent - 25).clamp(25, 200);
  void resetZoom() => _zoom = null;
  void toggleActualSize() => _zoom = actualSize ? null : 100;

  static const _rotationOrder = [
    MockupRotation.portrait,
    MockupRotation.landscapeLeft,
    MockupRotation.portraitUpsideDown,
    MockupRotation.landscapeRight,
  ];
  void rotateLeft() => _rotate(1);
  void rotateRight() => _rotate(-1);
  void _rotate(int quarters) =>
      _setRotation(_rotationOrder[(_rotationOrder.indexOf(condition.rotation) + quarters) % 4]);

  void _setRotation(MockupRotation rotation) {
    final split = _isLandscape(rotation) && condition.splitView;
    condition = condition.copyWith(
      rotation: rotation,
      splitView: split,
      windowMode: condition.splitView && !split ? 'fullscreen' : condition.windowMode,
    );
  }

  Map<String, String> get playgroundProps => !hasProfile
      ? {'mode': mode, 'frameColor': frameColor}
      : {
          'mode': mode,
          'frameColor': frameColor,
          'model': model.id,
          if (baseCapture != null) 'capture': baseCapture!.id,
          'display': viewport.display.name,
          'rotation': condition.rotation.name,
          'displayZoom': condition.zoom,
          'windowMode': condition.windowMode,
          if (condition.navigation != null) 'navigation': condition.navigation!,
          if (folds) 'angle': angle.toString(),
          'splitView': condition.splitView.toString(),
          'innerCamera': _innerCamera.toString(),
          'horizontalToolbar': condition.horizontalToolbar.toString(),
          'fitSafeArea': fitSafeArea.toString(),
          if (measurements.isNotEmpty) 'measurements': measurements.map((kind) => kind.name).join(','),
          'safeArea': safeArea.toString(),
          'systemBars': systemBars.toString(),
          'cutouts': cutouts.toString(),
          'camera': camera.toString(),
          'hinge': hinge.toString(),
          if (_zoom != null) 'previewZoom': _zoom.toString(),
        };

  late MockupProfile model;
  late MockupCondition condition;
  MockupCapture? baseCapture;
  double angle = 0;
  bool fitSafeArea = true;
  bool safeArea = true;
  Set<MockupMeasurement> measurements = const {};

  List<InspectorSwitch> get measurementSwitches => [
    for (final kind in MockupMeasurement.values)
      (
        label: switch (kind) {
          .safeArea => 'Safe Area',
          .insets => 'Insets',
          .displayCutout => 'Display Cutout',
          .cornerRadius => 'Corner Radius',
        },
        enabled: true,
        value: measurements.contains(kind),
        change: (on) => measurements = on ? {...measurements, kind} : measurements.difference({kind}),
      ),
  ];

  Iterable<String> get measurementReadings sync* {
    if (measurements.isEmpty) return;
    final view = viewport;
    final layout = view.safeAreaReference ?? view;
    final unit = view.unit.name;
    final number = MockupMeasurementGeometry.number;
    for (final kind in MockupMeasurement.values.where(measurements.contains)) {
      switch (kind) {
        case .safeArea:
          final rect = layout.safeRect;
          yield rect == null ? 'Safe Area · 미측정' : 'Safe Area · ${number(rect.width)} × ${number(rect.height)} $unit';
        case .insets:
          final sides = layout.safeInsets;
          yield sides == null
              ? 'Insets · 미측정'
              : 'Insets · 위 ${number(sides.top)} / 오른쪽 ${number(sides.right)} / 아래 ${number(sides.bottom)} / 왼쪽 ${number(sides.left)} $unit';
        case .displayCutout:
          final cutouts = view.measureMarks({kind});
          yield cutouts.isEmpty
              ? 'Display Cutout · ${view.capture?.regions == null ? '미측정' : '없음'}'
              : 'Display Cutout · ${cutouts.map((mark) => '(${number(mark.bounds.left)}, ${number(mark.bounds.top)}) ${mark.label}').join(' · ')}';
        case .cornerRadius:
          final radii = view.measureMarks({kind}).map((mark) => mark.label);
          yield radii.isEmpty ? 'Corner Radius · 미측정' : 'Corner Radius · 왼쪽 위부터 시계 방향 ${radii.join(' / ')} $unit';
      }
    }
  }

  String get referenceUrl =>
      'https://${model.platform == MockupPlatform.android ? 'windowinsets.info' : 'safearea.info'}/${model.id}';

  bool cutouts = false;
  bool camera = true;
  bool hinge = true;
  bool systemBars = false;

  bool get folds => mode == 'foldable' || mode == 'flip';

  static String _modeFor(MockupProfile model) {
    if (model.kind != MockupDeviceKind.foldable) return 'device';
    return model.horizontalHinge ? 'flip' : 'foldable';
  }

  MockupProfileSelection get selection =>
      MockupProfileSelection(model: model, condition: condition, previewFoldSafeArea: folds);
  MockupViewport get viewport => selection.resolve(foldAngle: folds ? angle : null);

  void selectModel(String id) {
    _innerCamera = false;
    model = MockupProfiles.byId(id);
    mode = _modeFor(model);
    resetZoom();
    selectCapture(null);
  }

  void selectCapture(MockupCapture? value) {
    baseCapture = value;
    condition = value?.condition ?? model.defaultCondition;
    if (condition.display == MockupDisplay.inner) _innerCamera = condition.innerCamera;
    angle = condition.foldAngle ?? (condition.display == MockupDisplay.inner ? 180 : 0);
  }

  static bool _isLandscape(MockupRotation rotation) =>
      rotation == MockupRotation.landscapeLeft || rotation == MockupRotation.landscapeRight;

  void selectDisplay(MockupDisplay display) => selectPosture(display == MockupDisplay.inner ? 180 : 0);

  /// A named posture selects the complete recorded environment when available.
  /// Dragging the slider keeps the chosen OS, build and window mode.
  MockupCapture? postureCapture(double value) {
    final candidates = model.captures.where((entry) {
      final c = entry.condition;
      return c.foldAngle == value &&
          !c.splitView &&
          !c.horizontalToolbar &&
          (model.platform != MockupPlatform.android ||
              (c.navigation == condition.navigation && c.rotation == model.rotationFor(condition, c.display)));
    });
    final matching = candidates.where(
      (entry) => entry.condition.innerCamera == (entry.condition.display == MockupDisplay.inner && _innerCamera),
    );
    final preferred = matching.isEmpty ? candidates : matching;
    return preferred.where((entry) => entry.condition.osBuild == condition.osBuild).firstOrNull ??
        preferred.firstOrNull;
  }

  MockupCondition postureCondition(MockupCapture capture) => capture.condition.copyWith(
    innerCamera: capture.condition.display == MockupDisplay.inner && _innerCamera,
  );

  void applyPostureCapture(MockupCapture capture) {
    baseCapture = capture;
    condition = postureCondition(capture);
    angle = condition.foldAngle!;
  }

  void selectPosture(double value) {
    final preset = postureCapture(value);
    if (preset != null) {
      applyPostureCapture(preset);
    } else {
      setAngle(value);
    }
  }

  /// The two faces can ship records from different measuring environments.
  /// Follow a unique exact posture on the destination face while retaining
  /// all user-selected display and window options.
  void setSliderAngle(double value) {
    setAngle(value);
    final view = viewport;
    var record = view.capture;
    if (record == null && (baseCapture?.condition ?? model.defaultCondition).display != view.display) {
      final key = view.condition;
      record = model.captures.where((entry) {
        final c = entry.condition;
        return c == key.copyWith(osBuild: c.osBuild, sdk: c.sdk);
      }).singleOrNull;
      if (record == null && view.safeAreaReference == null) {
        // Crossing displays can also switch the recording environment
        // before the slider reaches a recorded angle.
        final environments = {
          for (final entry in model.captures)
            if (entry.condition.foldAngle != null &&
                entry.condition ==
                    key.copyWith(
                      osBuild: entry.condition.osBuild,
                      sdk: entry.condition.sdk,
                      foldAngle: entry.condition.foldAngle,
                    ))
              (entry.condition.osBuild, entry.condition.sdk),
        };
        if (environments.singleOrNull case final env?) {
          condition = condition.copyWith(osBuild: env.$1, sdk: env.$2);
          final ref = viewport.safeAreaReference?.capture;
          if (ref != null) baseCapture = ref;
        }
      }
    }
    if (record != null) applyPostureCapture(record);
  }

  void setAngle(double value) {
    if (!folds || !value.isFinite) return;
    angle = CoreMockupFold.clampAngle(value);
    final next = selection.resolve(foldAngle: angle);
    if (next.display != condition.display) {
      condition = next.condition.copyWith(
        innerCamera: next.display == MockupDisplay.inner && _innerCamera,
        splitView: false,
        horizontalToolbar: false,
        windowMode: 'fullscreen',
      );
    }
  }

  static String rotationLabel(MockupRotation rotation) => switch (rotation) {
    .portrait => '세로',
    .landscapeLeft => '가로 왼쪽',
    .landscapeRight => '가로 오른쪽',
    .portraitUpsideDown => '세로 뒤집힘',
  };

  static String displayLabel(MockupDisplay display) => switch (display) {
    .main => '메인',
    .cover => '커버',
    .inner => '내부',
  };

  String _recordLabel(MockupCapture capture) {
    final c = capture.condition;
    final environment = switch (capture.source.kind) {
      .hardware => '실기기',
      .simulator => 'Simulator',
      .emulator => 'Emulator',
      .publicReference => '공개 참고',
      .estimate => '추정',
    };
    return [
      environment,
      c.osBuild == 'Not reported' ? c.sdk : c.osBuild,
      rotationLabel(c.rotation),
      if (folds) '${displayLabel(c.display)} ${c.foldAngle?.round()}°',
      if (c.zoom != 'default') '디스플레이 확대',
      if (c.navigation != null) c.navigation == 'gesture' ? '제스처' : '3버튼',
      if (c.horizontalToolbar) '가로 툴바',
      if (c.innerCamera) '내부 카메라',
      if (c.splitView) c.windowMode == 'split-right' ? '오른쪽 윈도' : '왼쪽 윈도',
    ].join(' · ');
  }

  List<InspectorChoice> get choices => !hasProfile
      ? const []
      : [
          (
            label: '기기',
            selected: model.id,
            options: {for (final entry in MockupProfiles.models) entry.id: entry.label},
            change: selectModel,
          ),
          if (model.captures.length > 1)
            (
              label: '기준 기록',
              selected: baseCapture?.id ?? '',
              options: {
                '': '기본 · ${model.defaultCondition.osBuild}',
                for (final entry in model.captures) entry.id: _recordLabel(entry),
              },
              change: (id) => selectCapture(id.isEmpty ? null : model.captures.singleWhere((entry) => entry.id == id)),
            ),
          if (folds)
            (
              label: '화면',
              selected: viewport.display.name,
              options: {for (final display in model.displays.keys) display.name: displayLabel(display)},
              change: (id) => selectDisplay(MockupDisplay.values.byName(id)),
            ),
          if (folds)
            (
              label: '자세',
              selected: angle.toStringAsFixed(0),
              options: {
                '0': '닫힘 · 0°',
                model.partialAngle.toStringAsFixed(0): '부분 열림 · ${model.partialAngle.round()}°',
                '180': '펼침 · 180°',
                if (angle != 0 && angle != 180 && angle != model.partialAngle)
                  angle.toStringAsFixed(0): '조정 중 · ${angle.round()}°',
              },
              change: (value) => selectPosture(double.parse(value)),
            ),
          (
            label: '회전',
            selected: condition.rotation.name,
            options: {for (final rotation in MockupRotation.values) rotation.name: rotationLabel(rotation)},
            change: (id) => _setRotation(MockupRotation.values.byName(id)),
          ),
          if (condition.splitView)
            (
              label: '분할 윈도',
              selected: condition.windowMode,
              options: const {'split-left': '왼쪽 윈도', 'split-right': '오른쪽 윈도'},
              change: (mode) => condition = condition.copyWith(windowMode: mode),
            ),
          if (model.navigationModes.isNotEmpty)
            (
              label: '내비게이션',
              selected: condition.navigation ?? '',
              options: {
                if (condition.navigation == null) '': '미지정',
                for (final nav in model.navigationModes)
                  nav: nav == 'gesture' ? '제스처' : (nav == '3-button' ? '3버튼' : nav),
              },
              change: (nav) => condition = condition.copyWith(navigation: nav),
            ),
        ];

  bool get _supportsDisplayZoom => model.captures.any((c) => c.condition.zoom == 'zoomed');

  void _setDisplayZoom(bool enabled) {
    if (!_supportsDisplayZoom) return;
    final zoom = enabled ? 'zoomed' : 'default';
    final records = model.captures.where(
      (entry) => entry.condition.rotation == condition.rotation && entry.condition.zoom == zoom,
    );
    final record =
        records.where((entry) => entry.condition.osBuild == condition.osBuild).firstOrNull ?? records.firstOrNull;
    if (record != null) {
      selectCapture(record);
    } else {
      condition = condition.copyWith(zoom: zoom);
    }
  }

  List<InspectorSwitch> get deviceModeSwitches {
    if (!hasProfile) return const [];
    final duo = model.id == 'iphone-duo';
    final inner = duo && viewport.display == MockupDisplay.inner;
    final split = inner && _isLandscape(condition.rotation);
    return [
      if (model.platform == MockupPlatform.ios && !duo)
        (label: '디스플레이 확대', enabled: _supportsDisplayZoom, value: condition.zoom == 'zoomed', change: _setDisplayZoom),
      if (duo) ...[
        (
          label: '가로 툴바',
          enabled: true,
          value: condition.horizontalToolbar,
          change: (on) => condition = condition.copyWith(horizontalToolbar: on),
        ),
        (
          label: '내부 카메라',
          enabled: inner,
          value: condition.innerCamera,
          change: (on) {
            if (!inner) return;
            _innerCamera = on;
            condition = condition.copyWith(innerCamera: on);
          },
        ),
        (
          label: 'Split View',
          enabled: split,
          value: condition.splitView,
          change: (on) => condition = condition.copyWith(splitView: on, windowMode: on ? 'split-left' : 'fullscreen'),
        ),
      ],
    ];
  }

  List<InspectorSwitch> get inspectionSwitches => !hasProfile
      ? const []
      : [
          (label: '안전 영역 맞춤', enabled: true, value: fitSafeArea, change: (on) => fitSafeArea = on),
          (label: '안전 영역 채우기', enabled: true, value: safeArea, change: (on) => safeArea = on),
          (label: '시스템 바', enabled: true, value: systemBars, change: (on) => systemBars = on),
          (label: '컷아웃·예약 영역 경계', enabled: true, value: cutouts, change: (on) => cutouts = on),
          (label: '카메라 장식', enabled: true, value: camera, change: (on) => camera = on),
          if (folds) (label: '힌지', enabled: true, value: hinge, change: (on) => hinge = on),
        ];

  List<InspectorSwitch> get switches => [
    ...deviceModeSwitches.where((control) => control.enabled),
    ...inspectionSwitches,
  ];

  /// A missing field remains readable even when a sibling field is known.
  Map<String, String> readings() {
    final view = viewport;
    final capture = view.capture;
    final knownDisplay = capture != null || condition.zoom == model.defaultCondition.zoom;
    final unit = view.unit.name;
    final window = view.window;
    String dimension(double value) =>
        value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(2);
    String box(CoreMockupDeviceRect rect) =>
        '(${dimension(rect.left)}, ${dimension(rect.top)}) · ${dimension(rect.width)} × ${dimension(rect.height)} $unit';
    String radii(MockupCorners value) =>
        '${dimension(value.topLeft)} / ${dimension(value.topRight)} / ${dimension(value.bottomRight)} / ${dimension(value.bottomLeft)} $unit';
    String insets(MockupInsets? value) => value == null
        ? '미측정'
        : '${dimension(value.top)} / ${dimension(value.right)} / ${dimension(value.bottom)} / ${dimension(value.left)} $unit';
    String source(MockupSource value) =>
        '${switch (value.kind) {
          .hardware => '실기기',
          .simulator => 'Simulator',
          .emulator => 'Emulator',
          .publicReference => '공개 참고값',
          .estimate => '추정',
        }} · ${value.reference} · ${value.date} · ${value.version}';
    final measuredRegions = capture?.regions;
    String regionList(Set<MockupRegionKind> kinds) {
      if (measuredRegions == null) return '미측정';
      final values = measuredRegions
          .where((item) => kinds.contains(item.kind))
          .map(
            (item) => '${item.kind.name} · ${box(item.rect)}',
          );
      if (measuredRegions.isEmpty) return '0개';
      return values.isEmpty ? '확인된 좌표 없음' : values.join('\n');
    }

    return {
      '활성 화면': '${model.label} · ${displayLabel(view.display)} · ${rotationLabel(condition.rotation)}',
      '화면': knownDisplay ? '${dimension(view.width)} × ${dimension(view.height)} $unit' : '미측정',
      '픽셀 크기 · 배율': knownDisplay
          ? '${dimension(view.screen.logicalToPixels(view.width))} × ${dimension(view.screen.logicalToPixels(view.height))} px · ${dimension(view.screen.scale)}×'
          : '미측정',
      '모서리 (왼쪽 위 / 오른쪽 위 / 오른쪽 아래 / 왼쪽 아래)':
          !knownDisplay || (view.screen.radius == null && view.screen.corners == null && capture?.corners == null)
          ? '미측정'
          : radii(view.corners),
      if (view.model.kind == MockupDeviceKind.foldable) '유리 두께·카메라 돌출 높이': 'CoUI 외형 추정값',
      '화면 규격 출처': knownDisplay ? source(view.screen.source) : '미측정',
      '측정 윈도 (x, y · 너비 × 높이)': capture == null ? '미측정' : box(window),
      if (condition.splitView)
        '분할 윈도 모서리 (왼쪽 위부터 시계 방향)': switch (capture?.windowCorners) {
          final value? => radii(value),
          null => '미측정',
        },
      if (model.id == 'iphone-duo')
        '윈도 모드': [
          '가로 툴바 ${condition.horizontalToolbar ? '켬' : '끔'}',
          if (view.display == MockupDisplay.inner) '내부 카메라 ${condition.innerCamera ? '켬' : '끔'}',
          if (view.display == MockupDisplay.inner && _isLandscape(condition.rotation))
            'Split View ${condition.splitView ? '켬' : '끔'}',
        ].join(' · '),
      'OS · SDK': '${condition.osBuild} · ${condition.sdk}',
      '확대 · 시스템 바 · 윈도': '${condition.zoom} · ${condition.bars} · ${condition.windowMode}',
      '내비게이션': ?condition.navigation,
      if (folds) '미리보기 각도': '${dimension(angle)}°',
      if (folds)
        '측정 각도': capture?.foldAngleMeasured == true && capture?.condition.foldAngle != null
            ? '${dimension(capture!.condition.foldAngle!)}°'
            : '미측정',
      if (view.safeAreaReference case final ref?)
        '안전 영역 미리보기 기준': '${ref.condition.foldAngle!.round()}° · ${ref.capture!.id}',
      '기록': capture?.id ?? '이 조건은 미측정',
      '안전 영역 (위 / 오른쪽 / 아래 / 왼쪽)': insets(view.safeInsets),
      '안전 영역 (x, y · 너비 × 높이)': switch (view.safeRect) {
        final rect? => box(rect),
        null => '미측정',
      },
      '시스템 바 (위 / 오른쪽 / 아래 / 왼쪽)': insets(view.systemBars),
      if (model.platform == MockupPlatform.android) '컷아웃 (위 / 오른쪽 / 아래 / 왼쪽)': insets(capture?.cutoutInsets),
      '컷아웃·카메라·예약 영역 (x, y · 너비 × 높이)': regionList({
        MockupRegionKind.cutout,
        MockupRegionKind.camera,
        MockupRegionKind.reserved,
      }),
      if (folds) '힌지·접힘선 (x, y · 너비 × 높이)': regionList({MockupRegionKind.hinge, MockupRegionKind.foldLine}),
      if (model.platform == MockupPlatform.android) '제스처 (x, y · 너비 × 높이)': regionList({MockupRegionKind.gesture}),
      if (capture != null) '윈도 측정 출처': source(capture.source),
    };
  }

  String get measurementStatus {
    final view = viewport;
    if (view.capture != null) return '';
    final ref = view.safeAreaReference;
    return ref == null ||
            (!safeArea &&
                !fitSafeArea &&
                !measurements.contains(MockupMeasurement.safeArea) &&
                !measurements.contains(MockupMeasurement.insets))
        ? '이 조건은 미측정'
        : '이 조건은 미측정 · 안전 영역은 ${ref.condition.foldAngle!.round()}° 기준';
  }

  String get code {
    final colorArg = switch (frameColor) {
      'primary' => '\n  frameColor: const CoreColor.token(CoreColors.primary),',
      '#475569' => '\n  frameColor: const CoreColor(0xFF475569),',
      _ => '',
    };
    if (!hasProfile) {
      final address = mode == 'browser' ? "\n  addressBar: '$mockupAddress'," : '';
      return 'Mockup.$mode($address$colorArg\n  child: checkoutScreen,\n)';
    }
    final capture = baseCapture;
    final base = capture == null
        ? 'model.defaultCondition'
        : "model.captures.singleWhere(\n  (c) => c.id == '${capture.id}',\n).condition";
    final modes = model.id == 'iphone-duo'
        ? '\n  splitView: ${condition.splitView},\n  innerCamera: ${condition.innerCamera},\n  horizontalToolbar: ${condition.horizontalToolbar},'
        : '';
    return """final model = MockupProfiles.byId(
  '${model.id}',
);
final condition = $base.copyWith(
  display: .${viewport.display.name},
  windowMode: '${condition.windowMode}',
  zoom: '${condition.zoom}',
  rotation: .${condition.rotation.name},${condition.navigation == null ? '' : "\n  navigation: '${condition.navigation}',"}$modes
);
final profile = MockupProfileSelection(
  model: model, condition: condition,${folds ? '\n  previewFoldSafeArea: true,' : ''}
);
Mockup.${folds ? 'foldable' : 'device'}(
  profile: profile,$colorArg${folds ? '\n  foldAngle: ${angle.toStringAsFixed(1)},' : ''}
  contentFit: .${fitSafeArea ? 'safeArea' : 'fullScreen'},
  showSafeArea: $safeArea,${measurements.isEmpty ? '' : '\n  measurements: {${measurements.map((kind) => ".${kind.name}").join(", ")}},'}
  showSystemBars: $systemBars,
  showCutouts: $cutouts,
  showCamera: $camera,
  showHinge: $hinge,
  width: ${previewWidth == previewWidth.roundToDouble() ? previewWidth.toInt() : previewWidth},
  child: checkoutScreen,
)""";
  }
}

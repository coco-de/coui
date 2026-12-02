/// Versioned, offline profiles. Each entry is a single observed condition.
/// The SDK and OS build are part of the key, including unreported builds.
library;

import 'package:coui_core/src/component/contracts/mockup/mockup_device_rect.dart';
import 'package:coui_core/src/component/contracts/mockup/mockup_profile.dart';
import 'package:coui_core/src/component/contracts/mockup_foldable/mockup_fold.dart';

/// Built-in profiles with version 1 geometry and provenance.
abstract final class MockupProfiles {
  static const _phoneCondition = MockupCondition(
    osBuild: 'iOS 27.2 (24B8117)',
    sdk: 'iOS 27.2',
  );
  static const _coverCondition = MockupCondition(
    osBuild: 'iOS 27.2 (24B91016s)',
    sdk: 'iOS 27.2',
    display: .cover,
    foldAngle: 0,
  );
  static const _referenceOpen = MockupCondition(
    osBuild: 'Not reported',
    sdk: 'Xcode 27.1',
    display: .inner,
    rotation: .landscapeLeft,
    foldAngle: 180,
  );
  static const _referencePartial = MockupCondition(
    osBuild: 'Not reported',
    sdk: 'Xcode 27.1',
    display: .inner,
    rotation: .landscapeLeft,
    foldAngle: 135,
  );

  static const _duoReference = MockupSource(
    kind: .publicReference,
    reference: 'https://safearea.info/iphone-duo',
    date: '2026-11-30',
    version: '1',
  );
  static const _coverSource = MockupSource(
    kind: .simulator,
    reference: 'measurements/v1/duo-sim-closed.json',
    date: '2026-11-30',
    version: '1',
  );
  static const _phoneSource = MockupSource(
    kind: .simulator,
    reference: 'measurements/v1/iphone-15-pro-sim.json',
    date: '2026-11-30',
    version: '1',
  );
  static const CoreMockupDeviceRect _duoCoverCamera = (
    left: 399 + 2 / 3,
    top: 29 + 1 / 3,
    width: 37,
    height: 37,
  );
  static const _duoInsets = MockupInsets(
    top: 0,
    right: 84,
    bottom: 34,
    left: 0,
  );
  static const CoreMockupDeviceRect _innerWindow = (
    left: 0.0,
    top: 0.0,
    width: 951.0,
    height: 669.0,
  );
  static const _innerReserved = MockupRegion(.reserved, (
    left: 867,
    top: 0,
    width: 84,
    height: 124,
  ));
  static const MockupCorners _duoCorners = (
    topLeft: 8.0,
    topRight: 59.0,
    bottomRight: 59.0,
    bottomLeft: 8.0,
  );

  /// iPhone 15 Pro, captured with a full-window UIKit app.
  static final iphone15Pro = MockupProfile(
    id: 'iphone-15-pro',
    label: 'iPhone 15 Pro',
    platform: .ios,
    kind: .phone,
    defaultCondition: _phoneCondition,
    displays: const {
      .main: MockupDisplaySpec(
        width: 393,
        height: 852,
        scale: 3,
        radius: 55,
        source: _phoneSource,
      ),
    },
    captures: List.unmodifiable([
      const MockupCapture(
        id: 'iphone-15-pro-sim',
        condition: _phoneCondition,
        source: _phoneSource,
        window: (left: 0, top: 0, width: 393, height: 852),
        safeInsets: MockupInsets(top: 59, right: 0, bottom: 34, left: 0),
        regions: [
          MockupRegion(.reserved, (left: 0, top: 0, width: 393, height: 54)),
        ],
      ),
      MockupCapture(
        id: 'iphone-15-pro-sim-left',
        condition: _phoneCondition.copyWith(rotation: .landscapeLeft),
        source: const MockupSource(
          kind: .simulator,
          reference: 'measurements/v1/iphone-15-pro-sim-left.json',
          date: '2026-11-30',
          version: '1',
        ),
        window: (left: 0, top: 0, width: 852, height: 393),
        safeInsets: const MockupInsets(top: 0, right: 59, bottom: 20, left: 59),
        regions: const [
          MockupRegion(.reserved, (left: 798, top: 0, width: 54, height: 393)),
        ],
      ),
    ]),
  );

  static const _maxReference = MockupSource(
    kind: .publicReference,
    reference: 'https://safearea.info/iphone-18-pro-max',
    date: '2026-11-30',
    version: '1',
  );
  static const _maxDefaultSource = MockupSource(
    kind: .simulator,
    reference: 'measurements/v1/iphone-18-pro-max-sim.json',
    date: '2026-11-30',
    version: '1',
  );
  static const _maxDisplay = MockupDisplaySpec(
    width: 440,
    height: 956,
    scale: 3,
    radius: 62,
    source: _maxDefaultSource,
  );
  static const _maxZoom = MockupDisplaySpec(
    width: 375,
    height: 812,
    scale: 3,
    radius: 52.67,
    source: _maxReference,
  );

  /// iPhone 18 Pro Max simulator windows and published Display Zoom records.
  static final iphone18ProMax = MockupProfile(
    id: 'iphone-18-pro-max',
    label: 'iPhone 18 Pro Max',
    platform: .ios,
    kind: .phone,
    defaultCondition: _phoneCondition,
    displays: const {.main: _maxDisplay},
    captures: List.unmodifiable([
      for (final (suffix, rotation, reserved) in const [
        (
          '',
          MockupRotation.portrait,
          (left: 0.0, top: 0.0, width: 440.0, height: 54.0),
        ),
        (
          '-left',
          MockupRotation.landscapeLeft,
          (left: 902.0, top: 0.0, width: 54.0, height: 440.0),
        ),
        (
          '-right',
          MockupRotation.landscapeRight,
          (left: 0.0, top: 0.0, width: 54.0, height: 440.0),
        ),
      ])
        MockupCapture(
          id: 'iphone-18-pro-max-sim$suffix',
          source: MockupSource(
            kind: .simulator,
            reference: 'measurements/v1/iphone-18-pro-max-sim$suffix.json',
            date: '2026-11-30',
            version: '1',
          ),
          condition: _phoneCondition.copyWith(rotation: rotation),
          window: rotation == MockupRotation.portrait
              ? (left: 0, top: 0, width: 440, height: 956)
              : (left: 0, top: 0, width: 956, height: 440),
          safeInsets: rotation == MockupRotation.portrait
              ? const MockupInsets(top: 62, right: 0, bottom: 34, left: 0)
              : const MockupInsets(top: 0, right: 62, bottom: 20, left: 62),
          regions: [MockupRegion(.reserved, reserved)],
        ),
      for (final zoomed in [false, true])
        for (final rotation in [
          MockupRotation.portrait,
          MockupRotation.landscapeLeft,
          MockupRotation.landscapeRight,
        ])
          _maxReferenceCapture(zoomed, rotation),
    ]),
  );

  static MockupCapture _maxReferenceCapture(
    bool zoomed,
    MockupRotation rotation,
  ) {
    final screen = zoomed
        ? _maxZoom
        : const MockupDisplaySpec(
            width: 440,
            height: 956,
            scale: 3,
            radius: 62,
            source: _maxReference,
          );
    final portrait = rotation == MockupRotation.portrait;
    final horizontalInset = zoomed ? 53.0 : 62.0;
    final zoom = zoomed ? 'zoomed' : 'default';
    return MockupCapture(
      id: 'iphone-18-pro-max-reference-$zoom-${rotation.name}',
      source: _maxReference,
      condition: MockupCondition(
        osBuild: 'iOS 27.0 (24A434)',
        sdk: 'SDK 27.1',
        zoom: zoom,
        rotation: rotation,
      ),
      screen: screen,
      window: (
        left: 0,
        top: 0,
        width: portrait ? screen.width : screen.height,
        height: portrait ? screen.height : screen.width,
      ),
      safeInsets: portrait
          ? MockupInsets(
              top: horizontalInset,
              right: 0,
              bottom: zoomed ? 29 : 34,
              left: 0,
            )
          : MockupInsets(
              top: 0,
              right: horizontalInset,
              bottom: 20,
              left: horizontalInset,
            ),
      // The portrait table locates the island relative to the full screen.
      // Landscape references do not specify that screen-relative origin.
      regions: portrait
          ? [
              MockupRegion(.camera, (
                left: zoomed ? 140.33 : 172.67,
                top: 14,
                width: 94.67,
                height: 36.67,
              )),
            ]
          : null,
    );
  }

  /// Duo simulator cover captures and exact-pose public inner references.
  static final iphoneDuo = MockupProfile(
    id: 'iphone-duo',
    label: 'iPhone Duo',
    platform: .ios,
    kind: .foldable,
    coverUntil: 45,
    displayCamera: const CoreFoldDisplayCamera(),
    partialAngle: 135,
    innerRotationOffset: 1,
    sideButtonLengths: (volume: 104, lock: 62),
    displays: const {
      .cover: MockupDisplaySpec(
        width: 466,
        height: 678,
        scale: 3,
        radius: 59,
        corners: _duoCorners,
        cameraArtwork: [_duoCoverCamera],
        source: _coverSource,
      ),
      .inner: MockupDisplaySpec(
        width: 669,
        height: 951,
        scale: 3,
        radius: 59,
        source: _duoReference,
      ),
    },
    defaultCondition: _coverCondition,
    captures: List.unmodifiable([
      const MockupCapture(
        id: 'duo-sim-closed',
        condition: _coverCondition,
        source: _coverSource,
        window: (left: 0, top: 0, width: 466, height: 678),
        safeInsets: _duoInsets,
        regions: [
          MockupRegion(.camera, _duoCoverCamera),
          MockupRegion(.reserved, (left: 382, top: 0, width: 84, height: 174)),
        ],
      ),
      MockupCapture(
        id: 'duo-sim-closed-left',
        condition: _coverCondition.copyWith(rotation: .landscapeLeft),
        source: const MockupSource(
          kind: .simulator,
          reference: 'measurements/v1/duo-sim-closed-left.json',
          date: '2026-11-30',
          version: '1',
        ),
        window: (left: 0, top: 0, width: 678, height: 466),
        safeInsets: _duoInsets,
        corners: (topLeft: 8, topRight: 8, bottomRight: 59, bottomLeft: 59),
        regions: const [
          MockupRegion(.camera, (
            left: 611 + 2 / 3,
            top: 399 + 2 / 3,
            width: 37,
            height: 37,
          )),
          MockupRegion(.reserved, (left: 594, top: 384, width: 84, height: 82)),
        ],
      ),
      const MockupCapture(
        id: 'duo-reference-open',
        condition: _referenceOpen,
        source: _duoReference,
        window: _innerWindow,
        safeInsets: _duoInsets,
        regions: [_innerReserved],
      ),
      for (final camera in [false, true])
        for (final toolbar in [false, true])
          if (camera || toolbar)
            MockupCapture(
              id:
                  'duo-reference-open${camera ? '-camera' : ''}'
                  '${toolbar ? '-toolbar' : ''}',
              condition: _referenceOpen.copyWith(
                innerCamera: camera,
                horizontalToolbar: toolbar,
              ),
              source: _duoReference,
              window: _innerWindow,
              safeInsets: toolbar
                  ? const MockupInsets(top: 82, right: 0, bottom: 34, left: 0)
                  : _duoInsets,
              regions: List.unmodifiable([
                if (camera)
                  const MockupRegion(.camera, (
                    left: 677 + 1 / 3,
                    top: 21,
                    width: 58,
                    height: 37,
                  )),
                if (toolbar)
                  const MockupRegion(.reserved, (
                    left: 807,
                    top: 0,
                    width: 144,
                    height: 82,
                  ))
                else
                  _innerReserved,
              ]),
            ),
      for (final right in [false, true])
        MockupCapture(
          id: 'duo-reference-open-split-${right ? 'right' : 'left'}',
          condition: _referenceOpen.copyWith(
            splitView: true,
            windowMode: right ? 'split-right' : 'split-left',
          ),
          source: _duoReference,
          window: (left: right ? 482 : 0, top: 0, width: 469, height: 669),
          windowCorners: right
              ? (topLeft: 30, topRight: 55, bottomRight: 55, bottomLeft: 30)
              : (topLeft: 55, topRight: 30, bottomRight: 30, bottomLeft: 55),
          safeInsets: right
              ? _duoInsets
              : const MockupInsets(top: 0, right: 0, bottom: 34, left: 0),
          // The right window's local exclusion at x=385 is at screen x=867.
          regions: right ? const [_innerReserved] : const [],
        ),
      const MockupCapture(
        id: 'duo-reference-partial',
        condition: _referencePartial,
        source: _duoReference,
        window: _innerWindow,
        safeInsets: _duoInsets,
        regions: [
          _innerReserved,
          MockupRegion(.foldLine, (
            left: 455.5,
            top: 0,
            width: 40,
            height: 669,
          )),
        ],
      ),
    ]),
  );

  static const _pixelCondition = MockupCondition(
    osBuild: 'Android 15 (AE3A.240806.043 / 12960925)',
    sdk: 'API 35',
    navigation: 'gesture',
  );
  static const _pixelDensity = 2.625;
  static const double _pixelWidth = 1080 / _pixelDensity;
  static const double _pixelHeight = 2400 / _pixelDensity;
  static const _pixelSource = MockupSource(
    kind: .emulator,
    reference: 'measurements/v1/pixel-8-gesture.json',
    date: '2026-11-30',
    version: '1',
  );
  static const _pixelButtonsSource = MockupSource(
    kind: .emulator,
    reference: 'measurements/v1/pixel-8-3-button.json',
    date: '2026-11-30',
    version: '1',
  );
  static const _pixelDisplay = MockupDisplaySpec(
    cameraArtwork: [
      (left: _pixelWidth / 2 - 8, top: 11, width: 16, height: 16),
    ],
    width: _pixelWidth,
    height: _pixelHeight,
    scale: _pixelDensity,
    source: _pixelSource,
    corners: (
      topLeft: 104 / _pixelDensity,
      topRight: 104 / _pixelDensity,
      bottomRight: 102 / _pixelDensity,
      bottomLeft: 102 / _pixelDensity,
    ),
  );
  static const _pixelCutout = MockupRegion(.cutout, (
    left: 479 / _pixelDensity,
    top: 0,
    width: 122 / _pixelDensity,
    height: 132 / _pixelDensity,
  ));

  // Each row supplies its own measured system and cutout insets. Gesture
  // regions are screen-coordinate input ranges and never affect safe layout.
  static MockupCapture _androidPortrait({
    required String id,
    required MockupCondition condition,
    required MockupSource source,
    required MockupDisplaySpec display,
    required double cutoutTopPx,
    required double statusPx,
    required double navigationBarPx,
    required double topGesturePx,
    required double sideGesturePx,
    required double bottomGesturePx,
    MockupRegion? cutout,
    double cutoutBottomPx = 0,
  }) {
    final unit = display.pixelsToLogical;
    final w = display.width;
    final h = display.height;
    final side = unit(sideGesturePx);
    final bottom = unit(bottomGesturePx);
    return MockupCapture(
      id: id,
      condition: condition,
      source: source,
      foldAngleMeasured: false,
      window: (left: 0, top: 0, width: w, height: h),
      systemBars: MockupInsets(
        top: unit(statusPx),
        right: 0,
        bottom: unit(navigationBarPx),
        left: 0,
      ),
      cutoutInsets: MockupInsets(
        top: unit(cutoutTopPx),
        right: 0,
        bottom: unit(cutoutBottomPx),
        left: 0,
      ),
      regions: List.unmodifiable([
        ?cutout,
        if (topGesturePx > 0)
          MockupRegion(.gesture, (
            left: 0,
            top: 0,
            width: w,
            height: unit(topGesturePx),
          )),
        if (bottom > 0)
          MockupRegion(.gesture, (
            left: 0,
            top: h - bottom,
            width: w,
            height: bottom,
          )),
        if (side > 0) ...[
          MockupRegion(.gesture, (left: 0, top: 0, width: side, height: h)),
          MockupRegion(.gesture, (
            left: w - side,
            top: 0,
            width: side,
            height: h,
          )),
        ],
      ]),
    );
  }

  /// Pixel 8 AVD, Android 15, captured at the default display density.
  static final pixel8 = MockupProfile(
    id: 'pixel-8',
    label: 'Pixel 8',
    platform: .android,
    kind: .phone,
    displays: const {.main: _pixelDisplay},
    defaultCondition: _pixelCondition,
    navigationModes: const ['gesture', '3-button'],
    captures: List.unmodifiable([
      _androidPortrait(
        id: 'pixel-8-gesture',
        condition: _pixelCondition,
        display: _pixelDisplay,
        cutout: _pixelCutout,
        cutoutTopPx: 132,
        statusPx: 132,
        topGesturePx: 164,
        source: _pixelSource,
        navigationBarPx: 63,
        sideGesturePx: 78,
        bottomGesturePx: 84,
      ),
      _androidPortrait(
        id: 'pixel-8-3-button',
        condition: _pixelCondition.copyWith(navigation: '3-button'),
        display: _pixelDisplay,
        cutout: _pixelCutout,
        cutoutTopPx: 132,
        statusPx: 132,
        topGesturePx: 164,
        source: _pixelButtonsSource,
        navigationBarPx: 126,
        sideGesturePx: 0,
        bottomGesturePx: 126,
      ),
    ]),
  );

  static const _galaxyCondition = MockupCondition(
    osBuild: 'Android 16 / One UI 8.5 (BP4A.251205.006.S921NKSSGDZG1)',
    sdk: 'API 36',
    navigation: 'gesture',
  );
  static const _galaxySources =
      'https://github.com/easyhooon/windowinsets.info/blob/cdb64db1319472a0205ef32f98700e3441d1dd9e/measurements/galaxy-s/galaxy-s24/recapture-2026-09-28-rotation';
  static const _galaxyGesture = MockupSource(
    kind: .publicReference,
    reference: '$_galaxySources/main-gesture.json',
    date: '2026-09-28',
    version: '1',
  );
  static const _galaxyButtons = MockupSource(
    kind: .publicReference,
    reference: '$_galaxySources/main-threeButton.json',
    date: '2026-09-28',
    version: '1',
  );
  static const _galaxyDisplay = MockupDisplaySpec(
    cameraArtwork: [(left: 173, top: 10, width: 14, height: 14)],
    width: 360,
    height: 780,
    scale: 3,
    radius: 36,
    source: _galaxyGesture,
  );
  static const _galaxyCutout = MockupRegion(.cutout, (
    left: 511 / 3,
    top: 0,
    width: 58 / 3,
    height: 103 / 3,
  ));

  /// Portrait Galaxy S24 measurements from the cited public RTL references.
  static final galaxyS24 = MockupProfile(
    id: 'galaxy-s24',
    label: 'Galaxy S24',
    platform: .android,
    kind: .phone,
    defaultCondition: _galaxyCondition,
    navigationModes: const ['gesture', '3-button'],
    displays: const {.main: _galaxyDisplay},
    captures: List.unmodifiable([
      _androidPortrait(
        id: 'galaxy-s24-gesture',
        condition: _galaxyCondition,
        source: _galaxyGesture,
        display: _galaxyDisplay,
        cutout: _galaxyCutout,
        cutoutTopPx: 103,
        statusPx: 103,
        navigationBarPx: 45,
        topGesturePx: 139,
        sideGesturePx: 90,
        bottomGesturePx: 96,
      ),
      _androidPortrait(
        id: 'galaxy-s24-3-button',
        condition: _galaxyCondition.copyWith(navigation: '3-button'),
        source: _galaxyButtons,
        display: _galaxyDisplay,
        cutout: _galaxyCutout,
        cutoutTopPx: 103,
        statusPx: 103,
        navigationBarPx: 144,
        topGesturePx: 139,
        sideGesturePx: 0,
        bottomGesturePx: 144,
      ),
    ]),
  );

  static const _samsungMeasurements =
      'https://github.com/easyhooon/windowinsets.info/blob/cdb64db1319472a0205ef32f98700e3441d1dd9e/measurements';
  static const _fold7Condition = MockupCondition(
    osBuild: 'Android 16 / One UI 8.5 (BP4A.251205.006.F966USQSBBZG3)',
    sdk: 'API 36',
    display: .inner,
    navigation: 'gesture',
    foldAngle: 180,
  );
  static const _flip7Condition = MockupCondition(
    osBuild: 'Android 16 / One UI 8.5 (BP4A.251205.006.F766NKSSCBZH3)',
    sdk: 'API 36',
    display: .inner,
    navigation: 'gesture',
    foldAngle: 180,
  );
  static const _fold7Path = 'galaxy-fold/galaxy-z-fold7';
  static const _flip7Path = 'galaxy-flip/galaxy-z-flip7';
  static const double _density420 = 420 / 160;

  static MockupSource _samsungSource(String path, String date) => MockupSource(
    kind: .publicReference,
    reference: '$_samsungMeasurements/$path.json',
    date: date,
    version: '1',
  );

  static final _fold7Cover = MockupDisplaySpec(
    cameraArtwork: const [
      (left: 540 / _density420 - 7, top: 12, width: 14, height: 14),
    ],
    width: 1080 / _density420,
    height: 2520 / _density420,
    scale: _density420,
    radius: 13 / _density420,
    source: _samsungSource('$_fold7Path/cover-gesture', '2026-09-22'),
  );
  static final _fold7Inner = MockupDisplaySpec(
    width: 1968 / _density420,
    height: 2184 / _density420,
    scale: _density420,
    radius: 13 / _density420,
    source: _samsungSource(
      '$_fold7Path/recapture-2026-09-25/main-gesture',
      '2026-09-25',
    ),
  );
  static final _flip7Cover = MockupDisplaySpec(
    cameraArtwork: const [
      (left: 201, top: 328, width: 50, height: 50),
      (left: 277, top: 328, width: 50, height: 50),
    ],
    width: 948 / _density420,
    height: 1048 / _density420,
    scale: _density420,
    corners: (
      topLeft: 16 / _density420,
      topRight: 16 / _density420,
      bottomRight: 108 / _density420,
      bottomLeft: 108 / _density420,
    ),
    source: _samsungSource('$_flip7Path/cover-gesture', '2026-09-23'),
  );
  static final _flip7Inner = MockupDisplaySpec(
    cameraArtwork: const [(left: 173, top: 11, width: 14, height: 14)],
    width: 360,
    height: 840,
    scale: 3,
    radius: 22,
    source: _samsungSource('$_flip7Path/main-gesture', '2026-09-23'),
  );

  /// Galaxy Z Fold7 book-style body with independent portrait window records.
  static final galaxyZFold7 = MockupProfile(
    id: 'galaxy-z-fold7',
    label: 'Galaxy Z Fold7',
    kind: .foldable,
    platform: .android,
    displays: Map<MockupDisplay, MockupDisplaySpec>.unmodifiable({
      MockupDisplay.cover: _fold7Cover,
      MockupDisplay.inner: _fold7Inner,
    }),
    defaultCondition: _fold7Condition,
    navigationModes: const ['gesture', '3-button'],
    captures: List.unmodifiable([
      for (final gesture in [true, false]) ...[
        _androidPortrait(
          id: 'fold7-cover-${gesture ? 'gesture' : '3-button'}',
          condition: _fold7Condition.copyWith(
            display: .cover,
            foldAngle: 0,
            navigation: gesture ? 'gesture' : '3-button',
          ),
          source: _samsungSource(
            '$_fold7Path/cover-${gesture ? 'gesture' : 'threeButton'}',
            '2026-09-22',
          ),
          display: _fold7Cover,
          cutout: const MockupRegion(.cutout, (
            left: 510 / _density420,
            top: 0,
            width: 60 / _density420,
            height: 102 / _density420,
          )),
          cutoutTopPx: 102,
          statusPx: 110,
          navigationBarPx: gesture ? 39 : 126,
          topGesturePx: 134,
          sideGesturePx: gesture ? 78 : 0,
          bottomGesturePx: gesture ? 84 : 126,
        ),
        _androidPortrait(
          id: 'fold7-inner-${gesture ? 'gesture' : '3-button'}',
          condition: _fold7Condition.copyWith(
            navigation: gesture ? 'gesture' : '3-button',
          ),
          source: _samsungSource(
            '$_fold7Path/recapture-2026-09-25/main-${gesture ? 'gesture' : 'threeButton'}',
            '2026-09-25',
          ),
          display: _fold7Inner,
          cutoutTopPx: 0,
          statusPx: 89,
          navigationBarPx: gesture ? 39 : 126,
          topGesturePx: 89,
          sideGesturePx: gesture ? 78 : 0,
          bottomGesturePx: gesture ? 84 : 126,
        ),
      ],
    ]),
  );

  /// Galaxy Z Flip7 clamshell, including its lower-right cover exclusion.
  static final galaxyZFlip7 = MockupProfile(
    id: 'galaxy-z-flip7',
    label: 'Galaxy Z Flip7',
    kind: .foldable,
    platform: .android,
    horizontalHinge: true,
    // Presentation handoff near closure, independent of captured postures.
    coverUntil: 18,
    displays: Map<MockupDisplay, MockupDisplaySpec>.unmodifiable({
      MockupDisplay.cover: _flip7Cover,
      MockupDisplay.inner: _flip7Inner,
    }),
    defaultCondition: _flip7Condition,
    navigationModes: const ['gesture', '3-button'],
    captures: List.unmodifiable([
      for (final gesture in [true, false]) ...[
        _androidPortrait(
          id: 'flip7-cover-${gesture ? 'gesture' : '3-button'}',
          condition: _flip7Condition.copyWith(
            display: .cover,
            foldAngle: 0,
            navigation: gesture ? 'gesture' : '3-button',
          ),
          source: _samsungSource(
            '$_flip7Path/cover-${gesture ? 'gesture' : 'threeButton-awake'}',
            '2026-09-23',
          ),
          display: _flip7Cover,
          cutout: const MockupRegion(.cutout, (
            left: 428 / _density420,
            top: 828 / _density420,
            width: 520 / _density420,
            height: 220 / _density420,
          )),
          cutoutTopPx: 0,
          cutoutBottomPx: 220,
          statusPx: 0,
          navigationBarPx: 0,
          topGesturePx: 0,
          sideGesturePx: 0,
          bottomGesturePx: 0,
        ),
        _androidPortrait(
          id: 'flip7-inner-${gesture ? 'gesture' : '3-button'}',
          condition: _flip7Condition.copyWith(
            navigation: gesture ? 'gesture' : '3-button',
          ),
          source: _samsungSource(
            '$_flip7Path/main-${gesture ? 'gesture' : 'threeButton'}',
            '2026-09-23',
          ),
          display: _flip7Inner,
          cutout: const MockupRegion(.cutout, (
            left: 168,
            top: 0,
            width: 24,
            height: 109 / 3,
          )),
          cutoutTopPx: 109,
          statusPx: 109,
          navigationBarPx: gesture ? 45 : 144,
          topGesturePx: 145,
          sideGesturePx: gesture ? 90 : 0,
          bottomGesturePx: 144,
        ),
      ],
    ]),
  );

  static const _flip8Condition = MockupCondition(
    osBuild: 'Android 17 / One UI 9.0',
    sdk: 'API 37',
    display: .inner,
    navigation: 'gesture',
    foldAngle: 180,
  );
  static const _flip8Path = 'galaxy-flip/galaxy-z-flip8';
  static const double _density380 = 380 / 160;
  static final _flip8Cover = MockupDisplaySpec(
    cameraArtwork: const [
      (left: 232, top: 356, width: 70, height: 70),
      (left: 311, top: 356, width: 70, height: 70),
    ],
    width: 948 / _density380,
    height: 1048 / _density380,
    scale: _density380,
    corners: (
      topLeft: 12 / _density380,
      topRight: 12 / _density380,
      bottomRight: 97 / _density380,
      bottomLeft: 97 / _density380,
    ),
    source: _samsungSource(
      '$_flip8Path/recapture-2026-09-23/cover-gesture',
      '2026-09-23',
    ),
  );
  static final _flip8Inner = MockupDisplaySpec(
    cameraArtwork: const [(left: 173, top: 11, width: 14, height: 14)],
    width: 360,
    height: 840,
    scale: 3,
    radius: 22,
    source: _samsungSource('$_flip8Path/main-gesture', '2026-09-22'),
  );

  /// Galaxy Z Flip8 clamshell, including its lower-right cover exclusion.
  static final galaxyZFlip8 = MockupProfile(
    id: 'galaxy-z-flip8',
    label: 'Galaxy Z Flip8',
    kind: .foldable,
    platform: .android,
    horizontalHinge: true,
    // Presentation handoff near closure, independent of captured postures.
    coverUntil: 18,
    displays: Map<MockupDisplay, MockupDisplaySpec>.unmodifiable({
      MockupDisplay.cover: _flip8Cover,
      MockupDisplay.inner: _flip8Inner,
    }),
    defaultCondition: _flip8Condition,
    navigationModes: const ['gesture', '3-button'],
    captures: List.unmodifiable([
      for (final gesture in [true, false]) ...[
        _androidPortrait(
          id: 'flip8-cover-${gesture ? 'gesture' : '3-button'}',
          condition: _flip8Condition.copyWith(
            display: .cover,
            foldAngle: 0,
            navigation: gesture ? 'gesture' : '3-button',
          ),
          source: _samsungSource(
            '$_flip8Path/recapture-2026-09-23/cover-${gesture ? 'gesture' : 'threeButton'}',
            '2026-09-23',
          ),
          display: _flip8Cover,
          cutout: const MockupRegion(.cutout, (
            left: 428 / _density380,
            top: 839 / _density380,
            width: 520 / _density380,
            height: 209 / _density380,
          )),
          cutoutTopPx: 0,
          cutoutBottomPx: 209,
          statusPx: 0,
          navigationBarPx: 114,
          topGesturePx: 0,
          sideGesturePx: gesture ? 71 : 0,
          bottomGesturePx: gesture ? 96 : 114,
        ),
        _androidPortrait(
          id: 'flip8-inner-${gesture ? 'gesture' : '3-button'}',
          condition: _flip8Condition.copyWith(
            navigation: gesture ? 'gesture' : '3-button',
          ),
          source: _samsungSource(
            '$_flip8Path/main-${gesture ? 'gesture' : 'threeButton'}',
            '2026-09-22',
          ),
          display: _flip8Inner,
          cutout: const MockupRegion(.cutout, (
            left: 509 / 3,
            top: 0,
            width: 62 / 3,
            height: 36,
          )),
          cutoutTopPx: 108,
          statusPx: 108,
          navigationBarPx: gesture ? 45 : 144,
          topGesturePx: 144,
          sideGesturePx: gesture ? 90 : 0,
          bottomGesturePx: gesture ? 96 : 144,
        ),
      ],
    ]),
  );

  /// Device menu in documentation order.
  static final List<MockupProfile> models = List.unmodifiable([
    iphone15Pro,
    iphone18ProMax,
    iphoneDuo,
    galaxyZFold7,
    galaxyZFlip7,
    galaxyZFlip8,
    pixel8,
    galaxyS24,
  ]);

  /// Look up a bundled device by its stable model identifier.
  static MockupProfile byId(String id) =>
      models.firstWhere((model) => model.id == id);
}

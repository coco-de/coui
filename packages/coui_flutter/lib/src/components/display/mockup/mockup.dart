import 'package:coui_flutter/coui_flutter.dart';

/// A device, folding device, desktop window, or browser.
abstract interface class Mockup implements Widget {
  /// A window whose toolbar becomes a desktop title bar for a null address.
  const factory Mockup.browser({
    Key? key,
    bool showControls,
    String? addressBar,
    CoreColor? frameColor,
    CoreMockupBrowserStyle? mockupBrowserStyle,
    Widget? child,
  }) = MockupBrowser;

  /// A desktop app window with a title bar and optional window controls.
  const factory Mockup.desktop({
    Key? key,
    bool showControls,
    CoreColor? frameColor,
    CoreMockupBrowserStyle? mockupBrowserStyle,
    Widget? child,
  }) = MockupBrowser.desktop;

  /// A device preview. A profile's rotation and window take precedence over
  /// the decorative [orientation] and automatic system padding.
  const factory Mockup.device({
    required Widget child,
    Key? key,
    CoreMockupDevice device,
    CoreMockupOrientation orientation,
    bool useDeviceResolution,
    CoreMockupDeviceFinish finish,
    double? width,
    bool? showCamera,
    bool? showStatusBar,
    bool? showGestureBar,
    CoreBrightness? screenBrightness,
    CoreMockupDeviceStyle? mockupDeviceStyle,
    CoreColor? frameColor,
    MockupProfileSelection? profile,
    MockupContentFit contentFit,
    bool showSafeArea,
    Set<MockupMeasurement> measurements,
    bool showCutouts,
    bool showHinge,
    bool showSystemBars,
  }) = MockupDevice;

  /// A folding device with one state-preserving content slot.
  const factory Mockup.foldable({
    required Widget child,
    Key? key,
    double foldAngle,
    double? width,
    bool showCamera,
    bool showStatus,
    bool showGestureBar,
    CoreBrightness? screenBrightness,
    CoreMockupFoldableStyle? mockupFoldableStyle,
    CoreColor? frameColor,
    MockupProfileSelection? profile,
    MockupContentFit contentFit,
    bool showSafeArea,
    Set<MockupMeasurement> measurements,
    bool showCutouts,
    bool showHinge,
    bool showSystemBars,
  }) = MockupFoldable;
}

import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/base/ui_events.dart';
import 'package:coui_web/src/components/display/mockup_browser/mockup_browser.dart';
import 'package:coui_web/src/components/display/mockup_device/mockup_device.dart';
import 'package:coui_web/src/components/display/mockup_foldable/mockup_foldable.dart';
import 'package:jaspr/dom.dart' show Styles;
import 'package:jaspr/jaspr.dart';

/// A framed preview with mode-specific construction and one static type.
abstract interface class Mockup implements Component {
  /// Creates a browser preview.
  const factory Mockup.browser({
    bool showControls,
    String? addressBar,
    Component? child,
    CoreMockupBrowserStyle? mockupBrowserStyle,
    CoreColor? frameColor,
    String tag,
    String? id,
    String? classes,
    Styles? css,
    Map<String, String>? attributes,
    Map<String, List<UiEventHandler>>? eventHandlers,
    Key? key,
  }) = MockupBrowser;

  /// A desktop app window with a title bar and optional window controls.
  const factory Mockup.desktop({
    bool showControls,
    Component? child,
    CoreMockupBrowserStyle? mockupBrowserStyle,
    CoreColor? frameColor,
    String tag,
    String? id,
    String? classes,
    Styles? css,
    Map<String, String>? attributes,
    Map<String, List<UiEventHandler>>? eventHandlers,
    Key? key,
  }) = MockupBrowser.desktop;

  /// Creates a device preview.
  const factory Mockup.device({
    required Component child,
    CoreMockupDevice device,
    CoreMockupOrientation orientation,
    CoreMockupDeviceFinish finish,
    double? width,
    bool useDeviceResolution,
    bool? showCamera,
    bool? showStatusBar,
    bool? showGestureBar,
    CoreBrightness? screenBrightness,
    CoreMockupDeviceStyle? mockupDeviceStyle,
    MockupProfileSelection? profile,
    MockupContentFit contentFit,
    bool showSafeArea,
    Set<MockupMeasurement> measurements,
    bool showCutouts,
    bool showHinge,
    bool showSystemBars,
    CoreColor? frameColor,
    String tag,
    String? id,
    String? classes,
    Styles? css,
    Map<String, String>? attributes,
    Map<String, List<UiEventHandler>>? eventHandlers,
    Key? key,
  }) = MockupDevice;

  /// Creates a foldable preview.
  const factory Mockup.foldable({
    required Component child,
    double foldAngle,
    double? width,
    bool showCamera,
    bool showStatus,
    bool showGestureBar,
    CoreBrightness? screenBrightness,
    CoreMockupFoldableStyle? mockupFoldableStyle,
    MockupProfileSelection? profile,
    MockupContentFit contentFit,
    bool showSafeArea,
    Set<MockupMeasurement> measurements,
    bool showCutouts,
    bool showHinge,
    bool showSystemBars,
    CoreColor? frameColor,
    String? id,
    String? classes,
    Styles? css,
    Map<String, String>? attributes,
    Map<String, List<UiEventHandler>>? eventHandlers,
    Key? key,
  }) = MockupFoldable;
}

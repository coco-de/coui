# Mockup measurement sources

Version 1 stores geometry in logical points (UIKit) or dp (Android). The origin is the upper-left of the selected **screen**. Safe insets are distances from the edges of the **window**. Android pixel measurements are divided by the capture density before layout. A four-unit CoUI vector rail surrounds the screen. Frame artwork and hinge animation are CoUI code.

| Device and coverage | Evidence |
|---|---|
| iPhone 15 Pro, portrait and landscape left | CoUI UIKit probe on iOS 27.2 Simulator, build 24B8117, SDK 27.2 |
| iPhone 18 Pro Max, portrait and both landscape directions | CoUI UIKit probe on iOS 27.2 Simulator, build 24B8117, SDK 27.2. Raw JSON includes logical bounds, native bounds, safe insets, reserved rectangles and corner radii. |
| iPhone 18 Pro Max, standard and zoomed display modes, portrait and both landscapes | Selected numeric observations for iOS 27.0 build 24A434, SDK 27.1. Camera bounds are recorded only for the portrait screen. [Measurement reference](https://safearea.info/iphone-18-pro-max) |
| iPhone Duo cover at 0°, portrait and landscape left | CoUI UIKit probe on iOS 27.2 Simulator, build 24B91016s, SDK 27.2 |
| iPhone Duo inner at 135° and 180°, landscape left | Selected Xcode 27.1 public reference observations. OS build unreported. Open also covers the inner camera, horizontal toolbar and individual default split windows. [Source](https://safearea.info/iphone-duo) |
| Pixel 8, portrait, gestural and three-button navigation | CoUI app probe on a Pixel 8 AVD, Google APIs arm64 Android 15, API 35, build AE3A.240806.043/12960925, 420 dpi |
| Galaxy S24, portrait, gestural and three-button navigation | Selected numeric measurements from the public SM-S921N RTL captures, Android 16 / One UI 8.5, API 36. Each catalog record links to its versioned upstream capture. [Source](https://windowinsets.info/galaxy-s24) |
| Galaxy Z Fold7, portrait cover and inner, gesture and three-button navigation | SM-F966U, Android 16 / One UI 8.5, API 36. The inner screen uses the September 25 natural-orientation capture. [Source](https://windowinsets.info/galaxy-z-fold7) |
| Galaxy Z Flip7, portrait cover and inner, gesture and three-button navigation | SM-F766N, Android 16 / One UI 8.5, API 36. Cover and inner display densities are 420 and 480 dpi. [Source](https://windowinsets.info/galaxy-z-flip7) |
| Galaxy Z Flip8, portrait cover and inner, gesture and three-button navigation | SM-F776B, Android 17 / One UI 9.0, API 37. Cover and inner densities are 380 and 480 dpi. [Source](https://windowinsets.info/galaxy-z-flip8) |

The Android camera silhouettes are CoUI vector artwork. Their illustrative lens sizes and positions are independent of the recorded cutout rectangles. On the Flip7 the artwork shows two rear lenses on the cover and one front lens on the inner display. Its preview switches to the cover at 45° as the projected lid fills the foreground. This threshold is a CoUI presentation rule.

For the Galaxy foldables, the closed and fully open presets show the corresponding cover and main window records. These sources identify the active screen and do not report a sensor angle. Intermediate angles have no window record.

The JSON files in `v1/` are original CoUI observations. The public references supply attributed numeric facts. Their datasets, page code, manufacturer artwork and 3D models are not bundled. The catalog compiles into the application and opening a mockup makes no network request.

## Collecting measurements

- **iOS**. Start a default-size simulator, run a full-screen, scene-based UIKit app with a visible status bar and closed keyboard. After layout, read the screen bounds and scale, convert the window bounds to screen coordinates and read `safeAreaInsets`. Obtain each effective corner radius on a full-window view using a container-concentric configuration. Record active `reservedRegionsOfKind(.occlusion)`. On Duo also read `UIHingeInteraction`'s angle and status. Raw `nativeBounds` are in native portrait coordinates even for a landscape interface.
- **Android**. Start a Pixel 8 AVD at default display size and font scale. Run an edge-to-edge, target-35 activity with `LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS`. After the layout settles, read current/maximum window metrics, root window insets for system bars, display cutouts and system gestures, cutout rectangles and rounded corners. Repeat after switching navigation mode. The raw inset arrays are ordered top, right, bottom, left. Rectangles store x, y, width, height in pixels.
- **iPhone Duo page behavior**. A controlled REA browser run observed the cover at 45° and the inner display at 46° in both directions. Its preset buttons select 0°, 135° and 180°. Opening from portrait selects the landscape-left inner screen. These are presentation rules. Only an exact captured condition supplies measured insets. The division band on the partially open inner screen is distinct from an opaque hinge.

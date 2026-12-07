/// The legacy Web refraction adapter.
///
/// Public construction and attach/dispose remain synchronous. The same actual
/// optics/resource driver performs the work; legacy lookup and style writes
/// still happen immediately at the original call sites.
library;

import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/internal/surface_effect_driver_web.dart';
import 'package:web/web.dart' as web;

/// Whether this browser draws an SVG filter named in `backdrop-filter`.
///
/// Blink does. WebKit accepts `url(#filter)` in the list — the query below is
/// true there — and then draws nothing for a list that names a filter: a
/// surface keeps the layer it was first drawn with while the reference is
/// appended to it, and is a tinted rectangle once the browser builds the layer
/// again (hidden and shown, or its node inserted again). The user agent
/// decides, from the one answer Core states and Flutter Web reads as well; the
/// query only confirms that this Blink still accepts the value.
final bool _rendersSvgBackdrop =
    surfaceRefractionBrowserSupported(web.window.navigator.userAgent) &&
    web.CSS.supports('backdrop-filter', 'url("#coui-refraction-probe")');

/// Whether a surface here may be bent at all.
///
/// Where it may not, the surface keeps the material its stylesheet states —
/// the blur, the lift and the rim — and nothing is appended to it.
bool get webSurfaceRefractionSupported => _rendersSvgBackdrop;

/// Drives one surface's legacy refraction.
class SurfaceRefractionRuntime {
  /// Creates a runtime bound to the element carrying [elementId].
  SurfaceRefractionRuntime({required this.elementId}) {
    _driver = _createDriver();
  }

  /// The id of the surface this attaches to.
  final String elementId;
  late final SurfaceEffectDriver _driver;


  // Outside the constructor parameter scope, callbacks read the overridable
  // instance getter only when invoked, at the driver's original read points.
  SurfaceEffectDriver _createDriver() => SurfaceEffectDriver(
    elementId: () => elementId,
    currentElement: () => web.document.getElementById(elementId),
    supportsRefraction: () => webSurfaceRefractionSupported,
    styleTarget: (element) => _LegacySurfaceEffectStyleTarget(element.style),
  );

  /// Attaches immediately, preserving the existing runtime's call ordering.
  void attach(
    CoreSurfaceRefraction? refraction, {
    CoreSurfaceEdgeBevel? rim,
    CoreSurfaceEdgeBevel? rimInDarkMode,
  }) {
    _driver.attach(refraction, rim: rim, rimInDarkMode: rimInDarkMode);
  }

  /// Detaches immediately, preserving the existing runtime's cleanup ordering.
  void dispose() {
    _driver.dispose();
  }
}

final class _LegacySurfaceEffectStyleTarget
    implements SurfaceEffectStyleTarget {
  _LegacySurfaceEffectStyleTarget(this._style);

  final web.CSSStyleDeclaration _style;

  @override
  String getPropertyValue(String name) => _style.getPropertyValue(name);

  @override
  void setProperty(String name, String value) =>
      _style.setProperty(name, value);

  @override
  String removeProperty(String name) => _style.removeProperty(name);
}

/// Whether anything has been generated yet — read by the cache test.
int get refractionMapCacheSize => surfaceEffectMapCacheSize;

/// Empties the cache. For tests that need a known starting point.
void resetRefractionMapCache() => resetSurfaceEffectMapCache();

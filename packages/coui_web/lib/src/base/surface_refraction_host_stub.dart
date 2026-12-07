/// SSR stub for [SurfaceRefractionHost].
///
/// The server emits no refraction at all: the displacement is generated
/// from a measured element, and there is nothing here to measure. Markup
/// that referenced a filter anyway would point at one nothing had built.
library;

/// Stub implementation used during SSR.
class SurfaceRefractionHost {
  SurfaceRefractionHost._();

  /// No-op. There is no document here.
  static void install() {}

  /// No-op. Nothing was installed.
  static void uninstall() {}

  /// The server has no client effect work or DOM lifecycle to await.
  static Future<Object> whenSettled({required Duration timeout}) async =>
      _kServerSettlement;

  /// No client work exists on the server; this is not a client receipt.
  static bool isCurrentSettlement(Object checkpoint) =>
      identical(checkpoint, _kServerSettlement);
}

const Object _kServerSettlement = Object();

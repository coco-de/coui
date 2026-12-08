/// The platform an answer is for.
///
/// The kit has one package for each: `coui_flutter` for [flutter] and
/// `coui_web` for [jaspr]. The examples and the class names of a component
/// are bundled for each platform it supports.
enum PlatformTarget {
  /// Flutter, with `coui_flutter`.
  flutter,

  /// Jaspr, with `coui_web`.
  jaspr;

  /// Parses a target string. Defaults to [flutter] when null/unknown.
  static PlatformTarget parse(String? value) =>
      tryParse(value) ?? PlatformTarget.flutter;

  /// Parses a target string, or returns null when it names no platform.
  ///
  /// Use this where a wrong value must be reported and not read as Flutter.
  static PlatformTarget? tryParse(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'jaspr':
      case 'web':
      case 'coui_web':
        return PlatformTarget.jaspr;
      case 'flutter':
      case 'coui_flutter':
        return PlatformTarget.flutter;
      default:
        return null;
    }
  }
}

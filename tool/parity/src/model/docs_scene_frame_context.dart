/// Closed inputs for the separate, opt-in original six-scene frame producer.
/// This is not a VariantRow body receipt or a source/pair authenticator.
final class DocsSceneFrameContextProfile {
  const DocsSceneFrameContextProfile._();

  factory DocsSceneFrameContextProfile.fromName(String value) {
    if (value != name) {
      throw const FormatException('Unknown six-scene context profile.');
    }
    return originalNormalSixSceneV1;
  }

  static const name = 'original-normal-six-scene-context-v1';
  static const originalNormalSixSceneV1 = DocsSceneFrameContextProfile._();

  int get logicalWidth => 800;
  int get logicalHeight => 1200;
  double get devicePixelRatio => 1;
  double get rasterPixelsPerLogicalPixel => 1;
  // Preserve the original Korean document host, including Playground's root.
  String get localeTag => 'ko';
  String get textDirection => 'ltr';

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'profile': name,
    'view': {
      'logicalWidth': logicalWidth,
      'logicalHeight': logicalHeight,
      'devicePixelRatio': 1,
    },
    'rasterPixelsPerLogicalPixel': 1,
    'localeTag': localeTag,
    'localeScope': 'frame-host-only-not-navigator-or-used-paragraph',
    'direction': textDirection,
    'textScalingPolicy': 'existing-normal-host-no-extra-override',
    'animationPolicy': 'existing-per-route-policy-unchanged',
  };
}

// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `mask`, by variant.
String maskCode(String? variant) {
  return switch (variant) {
    'circle' => _maskCircleExample,
    'heart' => _maskHeartExample,
    'hexagon' => _maskHexagonExample,
    'star' => _maskStarExample,
    'triangle' => _maskTriangleExample,
    _ => _maskDefaultExample,
  };
}

// mask/mask_circle_example.dart
const _maskCircleExample = '''
class MaskCircleExample extends StatelessWidget {
  const MaskCircleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space64,
      height: CoreSpace.space64,
      child: Mask(
        shape: .circle,
        child: Container(color: Theme.of(context).colorScheme.primary.toValue()),
      ),
    );
  }
}''';

// mask/mask_heart_example.dart
const _maskHeartExample = '''
class MaskHeartExample extends StatelessWidget {
  const MaskHeartExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space64,
      height: CoreSpace.space64,
      child: Mask(
        shape: .heart,
        child: Container(color: Theme.of(context).colorScheme.primary.toValue()),
      ),
    );
  }
}''';

// mask/mask_hexagon_example.dart
const _maskHexagonExample = '''
class MaskHexagonExample extends StatelessWidget {
  const MaskHexagonExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space64,
      height: CoreSpace.space64,
      child: Mask(
        shape: .hexagon,
        child: Container(color: Theme.of(context).colorScheme.primary.toValue()),
      ),
    );
  }
}''';

// mask/mask_star_example.dart
const _maskStarExample = '''
class MaskStarExample extends StatelessWidget {
  const MaskStarExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space64,
      height: CoreSpace.space64,
      child: Mask(
        shape: .star,
        child: Container(color: Theme.of(context).colorScheme.primary.toValue()),
      ),
    );
  }
}''';

// mask/mask_triangle_example.dart
const _maskTriangleExample = '''
class MaskTriangleExample extends StatelessWidget {
  const MaskTriangleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space64,
      height: CoreSpace.space64,
      child: Mask(
        shape: .triangle,
        child: Container(color: Theme.of(context).colorScheme.primary.toValue()),
      ),
    );
  }
}''';

// mask/mask_default_example.dart
const _maskDefaultExample = '''
class MaskDefaultExample extends StatelessWidget {
  const MaskDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space64,
      height: CoreSpace.space64,
      child: Mask(
        child: Container(color: Theme.of(context).colorScheme.primary.toValue()),
      ),
    );
  }
}''';

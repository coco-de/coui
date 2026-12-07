// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `mask`, by variant.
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
const _maskCircleExample = r'''
class MaskCircleExample extends StatelessComponent {
  const MaskCircleExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return Mask(
      shape: .circle,
      child: div(
        classes:
            'w-${CoreSpace.scale.space64} h-${CoreSpace.scale.space64} '
            'bg-${cs.primary}',
        [],
      ),
    );
  }
}''';

// mask/mask_heart_example.dart
const _maskHeartExample = r'''
class MaskHeartExample extends StatelessComponent {
  const MaskHeartExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return Mask(
      shape: .heart,
      child: div(
        classes:
            'w-${CoreSpace.scale.space64} h-${CoreSpace.scale.space64} '
            'bg-${cs.primary}',
        [],
      ),
    );
  }
}''';

// mask/mask_hexagon_example.dart
const _maskHexagonExample = r'''
class MaskHexagonExample extends StatelessComponent {
  const MaskHexagonExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return Mask(
      shape: .hexagon,
      child: div(
        classes:
            'w-${CoreSpace.scale.space64} h-${CoreSpace.scale.space64} '
            'bg-${cs.primary}',
        [],
      ),
    );
  }
}''';

// mask/mask_star_example.dart
const _maskStarExample = r'''
class MaskStarExample extends StatelessComponent {
  const MaskStarExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return Mask(
      shape: .star,
      child: div(
        classes:
            'w-${CoreSpace.scale.space64} h-${CoreSpace.scale.space64} '
            'bg-${cs.primary}',
        [],
      ),
    );
  }
}''';

// mask/mask_triangle_example.dart
const _maskTriangleExample = r'''
class MaskTriangleExample extends StatelessComponent {
  const MaskTriangleExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return Mask(
      shape: .triangle,
      child: div(
        classes:
            'w-${CoreSpace.scale.space64} h-${CoreSpace.scale.space64} '
            'bg-${cs.primary}',
        [],
      ),
    );
  }
}''';

// mask/mask_default_example.dart
const _maskDefaultExample = r'''
class MaskDefaultExample extends StatelessComponent {
  const MaskDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return Mask(
      child: div(
        classes:
            'w-${CoreSpace.scale.space64} h-${CoreSpace.scale.space64} '
            'bg-${cs.primary}',
        [],
      ),
    );
  }
}''';

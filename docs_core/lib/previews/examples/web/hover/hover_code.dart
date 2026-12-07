// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `hover`, by variant.
String hoverCode(String? variant) {
  return switch (variant) {
    'chain' => _hoverChainExample,
    'fade' => _hoverFadeExample,
    'shadow' => _hoverShadowExample,
    _ => _hoverDefaultExample,
  };
}

// hover/hover_chain_example.dart
const _hoverChainExample = '''
class HoverChainExample extends StatelessComponent {
  const HoverChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return Hover(
      effect: CoreHoverEffect.scaleUp,
      child: Card(child: const Text('올려 보세요')),
    ).withStyle(
      const CoreHoverStyle(
        scaleUpFactor: 1.15,
        effectDuration: Duration(milliseconds: CoreDuration.moderate),
        waitDuration: Duration(milliseconds: CoreDuration.fast),
        shadowBoxShadow: CoreShadow.xl,
        shadowBaseColor: CoreColor.token(CoreColors.primary),
      ),
    );
  }
}''';

// hover/hover_fade_example.dart
const _hoverFadeExample = '''
class HoverFadeExample extends StatelessComponent {
  const HoverFadeExample({super.key});

  @override
  Component build(BuildContext context) {
    return Hover(
      effect: CoreHoverEffect.fade,
      child: Card(child: const Text('올려 보세요')),
    );
  }
}''';

// hover/hover_shadow_example.dart
const _hoverShadowExample = '''
class HoverShadowExample extends StatelessComponent {
  const HoverShadowExample({super.key});

  @override
  Component build(BuildContext context) {
    return Hover(
      effect: CoreHoverEffect.shadow,
      child: Card(
        cardStyle: const CoreCardStyle(boxShadow: CoreShadow.none),
        child: const Text('올려 보세요'),
      ),
    );
  }
}''';

// hover/hover_default_example.dart
const _hoverDefaultExample = '''
class HoverDefaultExample extends StatelessComponent {
  const HoverDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return Hover(
      effect: CoreHoverEffect.scaleUp,
      child: Card(child: const Text('올려 보세요')),
    );
  }
}''';

// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `loading`, by variant.
String loadingCode(String? variant) {
  return switch (variant) {
    'chain' => _loadingChainExample,
    'dots' => _loadingDotsExample,
    'bar' => _loadingBarExample,
    'pulse' => _loadingPulseExample,
    _ => _loadingDefaultExample,
  };
}

// loading/loading_chain_example.dart
const _loadingChainExample = '''
class LoadingChainExample extends StatelessComponent {
  const LoadingChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Loading().withStyle(
      const CoreLoadingStyle(
        color: CoreColor.token(CoreColors.tertiary),
        trackColor: CoreColor.token(CoreColors.surfaceContainerHighest),
        size: CoreSize.size48,
        strokeWidth: CoreStrokeWidth.stroke4,
      ),
    );
  }
}''';

// loading/loading_dots_example.dart
const _loadingDotsExample = '''
class LoadingDotsExample extends StatelessComponent {
  const LoadingDotsExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Loading(variant: CoreLoadingVariant.dots);
  }
}''';

// loading/loading_bar_example.dart
const _loadingBarExample = '''
class LoadingBarExample extends StatelessComponent {
  const LoadingBarExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Loading(variant: CoreLoadingVariant.bar);
  }
}''';

// loading/loading_pulse_example.dart
const _loadingPulseExample = '''
class LoadingPulseExample extends StatelessComponent {
  const LoadingPulseExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Loading(variant: CoreLoadingVariant.pulse);
  }
}''';

// loading/loading_default_example.dart
const _loadingDefaultExample = '''
class LoadingDefaultExample extends StatelessComponent {
  const LoadingDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Loading();
  }
}''';

// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `divider`, by variant.
String dividerCode(String? variant) {
  return switch (variant) {
    'chain' => _dividerChainExample,
    'vertical' => _dividerVerticalExample,
    'with-child' => _dividerWithChildExample,
    _ => _dividerDefaultExample,
  };
}

// divider/divider_chain_example.dart
const _dividerChainExample = '''
class DividerChainExample extends StatelessWidget {
  const DividerChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider().withStyle(
      const CoreDividerStyle(
        color: CoreColor.token(CoreColors.primary),
        thickness: CoreStrokeWidth.stroke4,
        indent: CoreSpace.space24,
        endIndent: CoreSpace.space24,
      ),
    );
  }
}''';

// divider/divider_vertical_example.dart
const _dividerVerticalExample = '''
class DividerVerticalExample extends StatelessWidget {
  const DividerVerticalExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: CoreSpace.space32,
      child: const Divider(orientation: .vertical),
    );
  }
}''';

// divider/divider_with_child_example.dart
const _dividerWithChildExample = '''
class DividerWithChildExample extends StatelessWidget {
  const DividerWithChildExample({super.key});

  @override
  Widget build(BuildContext context) {
    final ts = Theme.of(context).typography;
    final cs = Theme.of(context).colorScheme;
    return Divider(
      child: DefaultTextStyle.merge(
        style: ts.labelMedium.toValue(theme: Theme.of(context)).copyWith(color: cs.onSurfaceVariant.toValue()),
        child: const Text('또는'),
      ),
    );
  }
}''';

// divider/divider_default_example.dart
const _dividerDefaultExample = '''
class DividerDefaultExample extends StatelessWidget {
  const DividerDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider();
  }
}''';

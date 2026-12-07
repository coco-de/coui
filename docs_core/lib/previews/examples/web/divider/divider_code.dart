// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `divider`, by variant.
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
class DividerChainExample extends StatelessComponent {
  const DividerChainExample({super.key});

  @override
  Component build(BuildContext context) {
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
const _dividerVerticalExample = r'''
class DividerVerticalExample extends StatelessComponent {
  const DividerVerticalExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [const Divider(orientation: .vertical)],
      styles: Styles(raw: {'height': '${CoreSpace.space32}px'}),
    );
  }
}''';

// divider/divider_with_child_example.dart
const _dividerWithChildExample = r'''
class DividerWithChildExample extends StatelessComponent {
  const DividerWithChildExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return Divider(
      child: div(
        [Text('또는')],
        classes: 'text-${CoreTextStyles.labelMedium.name} text-${cs.onSurfaceVariant}',
      ),
    );
  }
}''';

// divider/divider_default_example.dart
const _dividerDefaultExample = '''
class DividerDefaultExample extends StatelessComponent {
  const DividerDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Divider();
  }
}''';

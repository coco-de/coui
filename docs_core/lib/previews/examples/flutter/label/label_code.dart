// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `label`, by variant.
String labelCode(String? variant) {
  return switch (variant) {
    'chain' => _labelChainExample,
    'required' => _labelRequiredExample,
    'with-icon' => _labelWithIconExample,
    'disabled' => _labelDisabledExample,
    _ => _labelDefaultExample,
  };
}

// label/label_chain_example.dart
const _labelChainExample = '''
class LabelChainExample extends StatelessWidget {
  const LabelChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Label(text: '이메일', isRequired: true).withStyle(
      const CoreLabelStyle(
        textStyle: CoreTextStyle.token(
          CoreTextStyles.titleMedium,
          color: CoreColor.token(CoreColors.primary),
        ),
        requiredColor: CoreColor.token(CoreColors.tertiary),
        labelRequiredGapStyle: CoreGapStyle(size: CoreSpace.space12),
        disabledOpacity: CoreOpacity.opacity50,
      ),
    );
  }
}''';

// label/label_required_example.dart
const _labelRequiredExample = '''
class LabelRequiredExample extends StatelessWidget {
  const LabelRequiredExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Label(text: '이메일', isRequired: true);
  }
}''';

// label/label_with_icon_example.dart
const _labelWithIconExample = '''
class LabelWithIconExample extends StatelessWidget {
  const LabelWithIconExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Label(
      text: '이메일',
      icon: Icon(LucideIcons.mail),
    );
  }
}''';

// label/label_disabled_example.dart
const _labelDisabledExample = '''
class LabelDisabledExample extends StatelessWidget {
  const LabelDisabledExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Label(text: '이메일', disabled: true);
  }
}''';

// label/label_default_example.dart
const _labelDefaultExample = '''
class LabelDefaultExample extends StatelessWidget {
  const LabelDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Label(text: '이메일');
  }
}''';

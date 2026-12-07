// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `form-label`, by variant.
String formLabelCode(String? variant) {
  return switch (variant) {
    'chain' => _formLabelChainExample,
    _ => _formLabelDefaultExample,
  };
}

// form_label/form_label_chain_example.dart
const _formLabelChainExample = '''
class FormLabelChainExample extends StatelessWidget {
  const FormLabelChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FormLabel(
      label: const Text('이메일'),
      isRequired: true,
    ).withStyle(
      const CoreFormLabelStyle(
        labelStyle: CoreTextStyle.token(
          CoreTextStyles.titleMedium,
          color: CoreColor.token(CoreColors.primary),
        ),
        requiredColor: CoreColor.token(CoreColors.tertiary),
        requiredIndicatorGapStyle: CoreGapStyle(size: CoreSpace.space12),
      ),
    );
  }
}''';

// form_label/form_label_default_example.dart
const _formLabelDefaultExample = '''
class FormLabelDefaultExample extends StatelessWidget {
  const FormLabelDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FormLabel(label: const Text('이메일'), isRequired: true);
  }
}''';

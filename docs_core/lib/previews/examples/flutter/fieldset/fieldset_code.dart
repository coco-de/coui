// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `fieldset`, by variant.
String fieldsetCode(String? variant) {
  return switch (variant) {
    'chain' => _fieldsetChainExample,
    'outlined' => _fieldsetOutlinedExample,
    'plain' => _fieldsetPlainExample,
    _ => _fieldsetDefaultExample,
  };
}

// fieldset/fieldset_chain_example.dart
const _fieldsetChainExample = r'''
class FieldsetChainExample extends StatelessWidget {
  const FieldsetChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    // Fixed-width wrappers so the preview matches Web's
    // `w-${CoreSpace.scale.space256}` wrapper — the docs preview
    // pane is already centred, we just need a known cross-axis
    // size to keep both platforms visually identical.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 팔레트 미리보기에서는 색을 직접 지정한다.
        SizedBox(
          width: CoreSpace.space256,
          child: Fieldset(
            legend: const Text('계정'),
            children: [
              TextField(
                autofillHints: const [AutofillHints.name],
                placeholder: const Text('이름'),
              ),
              TextField(
                autofillHints: const [AutofillHints.email],
                placeholder: const Text('이메일'),
              ),
            ],
          ).radius16.backgroundColor(.primary),
        ),
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(padding)까지 한 번에.
        SizedBox(
          width: CoreSpace.space256,
          child:
              Fieldset(
                legend: const Text('계정'),
                children: [
                  TextField(
                    autofillHints: const [AutofillHints.name],
                    placeholder: const Text('이름'),
                  ),
                  TextField(
                    autofillHints: const [AutofillHints.email],
                    placeholder: const Text('이메일'),
                  ),
                ],
              ).withStyle(
                const CoreFieldsetStyle(
                  backgroundColor: .tertiary,
                  borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
                  fieldSpacing: CoreSpace.space12,
                  padding: CoreEdgeInsets.symmetric(
                    horizontal: CoreSpace.space24,
                    vertical: CoreSpace.space8,
                  ),
                ),
              ),
        ),
      ],
    );
  }
}''';

// fieldset/fieldset_outlined_example.dart
const _fieldsetOutlinedExample = '''
class FieldsetOutlinedExample extends StatelessWidget {
  const FieldsetOutlinedExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space256,
      child: Fieldset(
        variant: CoreFieldsetVariant.outlined,
        legend: const Text('계정'),
        description: const Text('로그인에 쓰는 정보예요.'),
        children: [
          TextField(
            autofillHints: const [AutofillHints.name],
            placeholder: const Text('이름'),
          ),
          TextField(
            autofillHints: const [AutofillHints.email],
            placeholder: const Text('이메일'),
          ),
        ],
      ),
    );
  }
}''';

// fieldset/fieldset_plain_example.dart
const _fieldsetPlainExample = '''
class FieldsetPlainExample extends StatelessWidget {
  const FieldsetPlainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space256,
      child: Fieldset(
        variant: CoreFieldsetVariant.plain,
        legend: const Text('계정'),
        description: const Text('로그인에 쓰는 정보예요.'),
        children: [
          TextField(
            autofillHints: const [AutofillHints.name],
            placeholder: const Text('이름'),
          ),
          TextField(
            autofillHints: const [AutofillHints.email],
            placeholder: const Text('이메일'),
          ),
        ],
      ),
    );
  }
}''';

// fieldset/fieldset_default_example.dart
const _fieldsetDefaultExample = '''
class FieldsetDefaultExample extends StatelessWidget {
  const FieldsetDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space256,
      child: Fieldset(
        legend: const Text('계정'),
        description: const Text('로그인에 쓰는 정보예요.'),
        children: [
          TextField(
            autofillHints: const [AutofillHints.name],
            placeholder: const Text('이름'),
          ),
          TextField(
            autofillHints: const [AutofillHints.email],
            placeholder: const Text('이메일'),
          ),
        ],
      ),
    );
  }
}''';

// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `form`, by variant.
String formCode(String? variant) => _formDefaultExample;

// form/form_default_example.dart
const _formDefaultExample = '''
class FormDefaultExample extends StatelessComponent {
  const FormDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return Form(
      children: [
        FormField(
          label: '사용자 이름',
          child: TextField(
            onChanged: (_) {},
            autofillHints: const ['username'],
            placeholder: Text('사용자 이름을 입력해 주세요'),
          ),
        ),
        FormField(
          label: '이메일',
          child: TextField(
            onChanged: (_) {},
            autofillHints: const ['email'],
            placeholder: Text('이메일을 입력해 주세요'),
          ),
        ),
        Button(
          variant: CoreButtonVariant.primary,
          onPressed: () {},
          child: Text('제출'),
        ),
      ],
    );
  }
}''';

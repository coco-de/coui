// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `text-field`, by variant.
String textFieldCode(String? variant) {
  return switch (variant) {
    'chain' => _textFieldChainExample,
    'error' => _textFieldErrorExample,
    _ => _textFieldDefaultExample,
  };
}

// text_field/text_field_chain_example.dart
const _textFieldChainExample = '''
class TextFieldChainExample extends StatefulWidget {
  const TextFieldChainExample({super.key});

  @override
  State<TextFieldChainExample> createState() => _TextFieldChainExampleState();
}

class _TextFieldChainExampleState extends State<TextFieldChainExample> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 팔레트 미리보기에서는 색을 직접 지정한다.
        TextField(placeholder: const Text('이메일을 입력해 주세요')).radius16.backgroundColor(.primary),
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(borderWidth)까지 한 번에.
        TextField(placeholder: const Text('이메일을 입력해 주세요')).withStyle(
          const CoreTextFieldStyle(
            borderColor: .tertiary,
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            borderWidth: CoreStrokeWidth.stroke2,
          ),
        ),
      ],
    );
  }
}''';

// text_field/text_field_error_example.dart
const _textFieldErrorExample = '''
class TextFieldErrorExample extends StatefulWidget {
  const TextFieldErrorExample({super.key});

  @override
  State<TextFieldErrorExample> createState() => _TextFieldErrorExampleState();
}

class _TextFieldErrorExampleState extends State<TextFieldErrorExample> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      placeholder: const Text('이메일을 입력해 주세요'),
      errorText: '필수 항목이에요.',
    );
  }
}''';

// text_field/text_field_default_example.dart
const _textFieldDefaultExample = '''
class TextFieldDefaultExample extends StatefulWidget {
  const TextFieldDefaultExample({super.key});

  @override
  State<TextFieldDefaultExample> createState() => _TextFieldDefaultExampleState();
}

class _TextFieldDefaultExampleState extends State<TextFieldDefaultExample> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      placeholder: const Text('이메일을 입력해 주세요'),
    );
  }
}''';

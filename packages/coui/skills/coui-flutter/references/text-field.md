# TextField

Text input field

- Package: `coui_flutter`
- Group: Form
- Documentation: https://coui.cocode.im/components/text-field
- Related: [Select](select.md), [TextArea](text-area.md), [Form](form.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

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
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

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
}
```

### `error`

```dart
import 'package:coui_flutter/coui_flutter.dart';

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
}
```

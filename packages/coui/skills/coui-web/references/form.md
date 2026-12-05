# Form

Form container

- Package: `coui_web`
- Group: Form
- Documentation: https://coui.cocode.im/components/form
- Related: [TextField](text-field.md), [Select](select.md), [Checkbox](checkbox.md), [Button](button.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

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
}
```

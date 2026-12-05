# Formatter

Input formatter factories

- Package: `coui_flutter`
- Group: Form
- Documentation: https://coui.cocode.im/components/formatter
- Related: [TextField](text-field.md), [FormattedInput](formatted-input.md), [NumberInput](number-input.md), [FormField](form-field.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class FormatterDefaultExample extends StatelessWidget {
  const FormatterDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: TextField(
        placeholder: const Text('숫자만 입력 (0–100)'),
        inputFormatters: [TextInputFormatters.integerOnly(min: 0, max: 100)],
      ),
    );
  }
}
```

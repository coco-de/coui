# FormLabel

Form field label

- Package: `coui_web`
- Group: Form
- Documentation: https://coui.cocode.im/components/form-label
- Related: [FormField](form-field.md), [TextField](text-field.md), [Label](label.md), [Form](form.md), [ValidatorHint](validator-hint.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class FormLabelDefaultExample extends StatelessComponent {
  const FormLabelDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return FormLabel(label: Text('이메일'), isRequired: true);
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class FormLabelChainExample extends StatelessComponent {
  const FormLabelChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return FormLabel(
      label: Text('이메일'),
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
}
```

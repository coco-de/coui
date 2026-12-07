# Label

Form field label

- Package: `coui_web`
- Group: Display
- Documentation: https://coui.cocode.im/components/label
- Related: [Form](form.md), [FormField](form-field.md), [Fieldset](fieldset.md), [ValidationBadge](validation-badge.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class LabelDefaultExample extends StatelessComponent {
  const LabelDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Label(text: '이메일');
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class LabelChainExample extends StatelessComponent {
  const LabelChainExample({super.key});

  @override
  Component build(BuildContext context) {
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
}
```

### `required`

```dart
import 'package:coui_web/coui_web.dart';

class LabelRequiredExample extends StatelessComponent {
  const LabelRequiredExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Label(text: '이메일', isRequired: true);
  }
}
```

### `with-icon`

```dart
import 'package:coui_web/coui_web.dart';

class LabelWithIconExample extends StatelessComponent {
  const LabelWithIconExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Label(
      text: '이메일',
      icon: Icon(LucideIcons.mail),
    );
  }
}
```

### `disabled`

```dart
import 'package:coui_web/coui_web.dart';

class LabelDisabledExample extends StatelessComponent {
  const LabelDisabledExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Label(text: '이메일', disabled: true);
  }
}
```

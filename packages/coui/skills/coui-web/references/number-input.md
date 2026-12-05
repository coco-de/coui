# NumberInput

Stepper-style number field

- Package: `coui_web`
- Group: Form
- Documentation: https://coui.cocode.im/components/number-input
- Related: [TextField](text-field.md), [Stepper](stepper.md), [Button](button.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class NumberInputDefaultExample extends StatelessComponent {
  const NumberInputDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return NumberInput(
      label: '인원',
      description: '최대 8명까지 예약할 수 있어요',
      initialValue: 2,
      min: 1,
      max: 8,
      size: CoreNumberInputSize.lg,
      onChanged: (value) => print('Guests: $value'),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class NumberInputChainExample extends StatelessComponent {
  const NumberInputChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return NumberInput(
      label: '인원',
      initialValue: 2,
      min: 1,
      max: 8,
      onChanged: (value) => print('Guests: $value'),
    ).withStyle(
      const CoreNumberInputStyle(
        buttonStyle: CoreButtonStyle(
          borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
        ),
      ),
    );
  }
}
```

### `disabled`

```dart
import 'package:coui_web/coui_web.dart';

class NumberInputDisabledExample extends StatelessComponent {
  const NumberInputDisabledExample({super.key});

  @override
  Component build(BuildContext context) {
    return NumberInput(
      label: '인원',
      initialValue: 2,
      enabled: false,
    );
  }
}
```

### `error`

```dart
import 'package:coui_web/coui_web.dart';

class NumberInputErrorExample extends StatelessComponent {
  const NumberInputErrorExample({super.key});

  @override
  Component build(BuildContext context) {
    return NumberInput(
      label: '인원',
      errorText: '8명을 넘길 수 없어요',
      initialValue: 8,
      min: 1,
      max: 8,
      variant: CoreNumberInputVariant.error,
      onChanged: (value) => print('Guests: $value'),
    );
  }
}
```

### `filled`

```dart
import 'package:coui_web/coui_web.dart';

class NumberInputFilledExample extends StatelessComponent {
  const NumberInputFilledExample({super.key});

  @override
  Component build(BuildContext context) {
    return NumberInput(
      label: '수량',
      initialValue: 1,
      min: 1,
      variant: CoreNumberInputVariant.filled,
      onChanged: (value) => print('Quantity: $value'),
    );
  }
}
```

### `sizes`

```dart
import 'package:coui_web/coui_web.dart';

class NumberInputSizesExample extends StatelessComponent {
  const NumberInputSizesExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        const NumberInput(size: CoreNumberInputSize.sm, initialValue: 1, min: 0),
        const Gap.space12(),
        const NumberInput(size: CoreNumberInputSize.md, initialValue: 1, min: 0),
        const Gap.space12(),
        const NumberInput(size: CoreNumberInputSize.lg, initialValue: 1, min: 0),
      ],
      classes: 'flex flex-col items-start',
    );
  }
}
```

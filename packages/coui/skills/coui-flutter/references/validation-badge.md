# ValidationBadge

Validation status

- Package: `coui_flutter`
- Group: Display
- Documentation: https://coui.cocode.im/components/validation-badge
- Related: [Status](status.md), [TextField](text-field.md), [Form](form.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ValidationBadgeDefaultExample extends StatelessWidget {
  const ValidationBadgeDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const ValidationBadge(
      label: '8자 이상',
      state: CoreValidationState.valid,
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ValidationBadgeChainExample extends StatelessWidget {
  const ValidationBadgeChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const ValidationBadge(
      label: '8자 이상',
      state: CoreValidationState.valid,
    ).withStyle(
      const CoreValidationBadgeStyle(
        validBackgroundColor: CoreColor.token(
          CoreColors.primary,
          opacity: CoreOpacity.opacity10,
        ),
        validBorderColor: CoreColor.token(CoreColors.primary),
        validLabelTextStyle: CoreTextStyle.token(
          CoreTextStyles.labelMedium,
          color: CoreColor.token(CoreColors.primary),
        ),
        borderWidth: CoreStrokeWidth.stroke2,
        iconStyle: CoreIconStyle(
          size: CoreIconSize.size16,
          color: CoreColor.token(CoreColors.primary),
        ),
        iconLabelGapStyle: CoreGapStyle(size: CoreSpace.space8),
      ),
    );
  }
}
```

### `pending`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ValidationBadgePendingExample extends StatelessWidget {
  const ValidationBadgePendingExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const ValidationBadge(
      label: '입력 대기 중',
      state: CoreValidationState.pending,
    );
  }
}
```

### `invalid`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ValidationBadgeInvalidExample extends StatelessWidget {
  const ValidationBadgeInvalidExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const ValidationBadge(
      label: '숫자 포함',
      state: CoreValidationState.invalid,
    );
  }
}
```

### `medium`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ValidationBadgeMediumExample extends StatelessWidget {
  const ValidationBadgeMediumExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const ValidationBadge(
      label: '대문자 1개 이상',
      state: CoreValidationState.valid,
      size: CoreValidationBadgeSize.medium,
    );
  }
}
```

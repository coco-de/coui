# FormattedInput

Masked / segmented input

- Package: `coui_flutter`
- Group: Form
- Documentation: https://coui.cocode.im/components/formatted-input
- Related: [TextField](text-field.md), [InputOtp](input-otp.md), [FormField](form-field.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class FormattedInputDefaultExample extends StatelessWidget {
  const FormattedInputDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FormattedInput.phone(
      onChanged: (value) => debugPrint('Phone: $value'),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class FormattedInputChainExample extends StatelessWidget {
  const FormattedInputChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        FormattedInput.phone(
          onChanged: (value) => debugPrint('Phone: $value'),
        ).radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(borderColor·borderWidth)까지 한 번에.
        FormattedInput.phone(
          onChanged: (value) => debugPrint('Phone: $value'),
        ).withStyle(
          const CoreFormattedInputStyle(
            backgroundColor: CoreColor.token(CoreColors.surfaceContainer),
            borderColor: CoreColor.token(CoreColors.tertiary),
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            borderWidth: CoreStrokeWidth.stroke2,
          ),
        ),
      ],
    );
  }
}
```

### `credit-card`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class FormattedInputCreditCardExample extends StatelessWidget {
  const FormattedInputCreditCardExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FormattedInput.creditCard(
      onChanged: (value) => debugPrint('Card: $value'),
    );
  }
}
```

### `date`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class FormattedInputDateExample extends StatelessWidget {
  const FormattedInputDateExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FormattedInput.date(
      onChanged: (value) => debugPrint('Date: $value'),
    );
  }
}
```

### `korean-phone`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class FormattedInputKoreanPhoneExample extends StatelessWidget {
  const FormattedInputKoreanPhoneExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FormattedInput.koreanPhone(
      onChanged: (value) => debugPrint('Phone: $value'),
    );
  }
}
```

### `verify`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class FormattedInputVerifyExample extends StatelessWidget {
  const FormattedInputVerifyExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FormattedInput.koreanPhone(
      onChanged: (value) => debugPrint('Phone: $value'),
      trailing: Button(
        onPressed: () => debugPrint('Send verification code'),
        variant: .plain,
        size: .sm,
        child: Text('인증번호 보내기').labelMedium,
      ),
    );
  }
}
```

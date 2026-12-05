// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `formatted-input`, by variant.
String formattedInputCode(String? variant) {
  return switch (variant) {
    'chain' => _formattedInputChainExample,
    'credit-card' => _formattedInputCreditCardExample,
    'date' => _formattedInputDateExample,
    'korean-phone' => _formattedInputKoreanPhoneExample,
    'verify' => _formattedInputVerifyExample,
    _ => _formattedInputDefaultExample,
  };
}

// formatted_input/formatted_input_chain_example.dart
const _formattedInputChainExample = r'''
class FormattedInputChainExample extends StatelessComponent {
  const FormattedInputChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        FormattedInput.phone(
          onChanged: (value) => print('Phone: $value'),
        ).radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(borderColor·borderWidth)까지 한 번에.
        FormattedInput.phone(
          onChanged: (value) => print('Phone: $value'),
        ).withStyle(
          const CoreFormattedInputStyle(
            backgroundColor: CoreColor.token(CoreColors.surfaceContainer),
            borderColor: CoreColor.token(CoreColors.tertiary),
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            borderWidth: CoreStrokeWidth.stroke2,
          ),
        ),
      ],
      classes: 'flex flex-col items-start',
    );
  }
}''';

// formatted_input/formatted_input_credit_card_example.dart
const _formattedInputCreditCardExample = r'''
class FormattedInputCreditCardExample extends StatelessComponent {
  const FormattedInputCreditCardExample({super.key});

  @override
  Component build(BuildContext context) {
    return FormattedInput.creditCard(
      onChanged: (value) => print('Card: $value'),
    );
  }
}''';

// formatted_input/formatted_input_date_example.dart
const _formattedInputDateExample = r'''
class FormattedInputDateExample extends StatelessComponent {
  const FormattedInputDateExample({super.key});

  @override
  Component build(BuildContext context) {
    return FormattedInput.date(
      onChanged: (value) => print('Date: $value'),
    );
  }
}''';

// formatted_input/formatted_input_korean_phone_example.dart
const _formattedInputKoreanPhoneExample = r'''
class FormattedInputKoreanPhoneExample extends StatelessComponent {
  const FormattedInputKoreanPhoneExample({super.key});

  @override
  Component build(BuildContext context) {
    return FormattedInput.koreanPhone(
      onChanged: (value) => print('Phone: $value'),
    );
  }
}''';

// formatted_input/formatted_input_verify_example.dart
const _formattedInputVerifyExample = r'''
class FormattedInputVerifyExample extends StatelessComponent {
  const FormattedInputVerifyExample({super.key});

  @override
  Component build(BuildContext context) {
    return FormattedInput.koreanPhone(
      onChanged: (value) => print('Phone: $value'),
      trailing: Button(
        onPressed: () => print('Send verification code'),
        variant: .plain,
        size: .sm,
        child: Text('인증번호 보내기').labelMedium,
      ),
    );
  }
}''';

// formatted_input/formatted_input_default_example.dart
const _formattedInputDefaultExample = r'''
class FormattedInputDefaultExample extends StatelessComponent {
  const FormattedInputDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return FormattedInput.phone(
      onChanged: (value) => print('Phone: $value'),
    );
  }
}''';

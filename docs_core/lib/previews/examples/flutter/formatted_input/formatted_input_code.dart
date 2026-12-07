// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `formatted-input`, by variant.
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
}''';

// formatted_input/formatted_input_credit_card_example.dart
const _formattedInputCreditCardExample = r'''
class FormattedInputCreditCardExample extends StatelessWidget {
  const FormattedInputCreditCardExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FormattedInput.creditCard(
      onChanged: (value) => debugPrint('Card: $value'),
    );
  }
}''';

// formatted_input/formatted_input_date_example.dart
const _formattedInputDateExample = r'''
class FormattedInputDateExample extends StatelessWidget {
  const FormattedInputDateExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FormattedInput.date(
      onChanged: (value) => debugPrint('Date: $value'),
    );
  }
}''';

// formatted_input/formatted_input_korean_phone_example.dart
const _formattedInputKoreanPhoneExample = r'''
class FormattedInputKoreanPhoneExample extends StatelessWidget {
  const FormattedInputKoreanPhoneExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FormattedInput.koreanPhone(
      onChanged: (value) => debugPrint('Phone: $value'),
    );
  }
}''';

// formatted_input/formatted_input_verify_example.dart
const _formattedInputVerifyExample = r'''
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
}''';

// formatted_input/formatted_input_default_example.dart
const _formattedInputDefaultExample = r'''
class FormattedInputDefaultExample extends StatelessWidget {
  const FormattedInputDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FormattedInput.phone(
      onChanged: (value) => debugPrint('Phone: $value'),
    );
  }
}''';

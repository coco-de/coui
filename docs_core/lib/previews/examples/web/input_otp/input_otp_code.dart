// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `input-otp`, by variant.
String inputOtpCode(String? variant) {
  return switch (variant) {
    'chain' => _inputOtpChainExample,
    'editable' => _inputOtpEditableExample,
    'lg' => _inputOtpLgExample,
    _ => _inputOtpDefaultExample,
  };
}

// input_otp/input_otp_chain_example.dart
const _inputOtpChainExample = '''
class InputOtpChainExample extends StatelessComponent {
  const InputOtpChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        InputOtp(length: 6).radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(borderColor·borderWidth)까지 한 번에.
        InputOtp(length: 6).withStyle(
          const CoreInputOtpStyle(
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

// input_otp/input_otp_editable_example.dart
const _inputOtpEditableExample = '''
class InputOtpEditableExample extends StatelessComponent {
  const InputOtpEditableExample({super.key});

  @override
  Component build(BuildContext context) {
    return const InputOtp(
      length: 6,
      initialValue: '123',
      allowCellEditing: true,
    );
  }
}''';

// input_otp/input_otp_lg_example.dart
const _inputOtpLgExample = '''
class InputOtpLgExample extends StatelessComponent {
  const InputOtpLgExample({super.key});

  @override
  Component build(BuildContext context) {
    return InputOtp(length: 6, size: CoreInputOtpSize.lg);
  }
}''';

// input_otp/input_otp_default_example.dart
const _inputOtpDefaultExample = '''
class InputOtpDefaultExample extends StatelessComponent {
  const InputOtpDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return InputOtp(length: 6);
  }
}''';

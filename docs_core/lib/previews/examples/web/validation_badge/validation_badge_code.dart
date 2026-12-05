// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `validation-badge`, by variant.
String validationBadgeCode(String? variant) {
  return switch (variant) {
    'chain' => _validationBadgeChainExample,
    'pending' => _validationBadgePendingExample,
    'invalid' => _validationBadgeInvalidExample,
    'medium' => _validationBadgeMediumExample,
    _ => _validationBadgeDefaultExample,
  };
}

// validation_badge/validation_badge_chain_example.dart
const _validationBadgeChainExample = '''
class ValidationBadgeChainExample extends StatelessComponent {
  const ValidationBadgeChainExample({super.key});

  @override
  Component build(BuildContext context) {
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
}''';

// validation_badge/validation_badge_pending_example.dart
const _validationBadgePendingExample = '''
class ValidationBadgePendingExample extends StatelessComponent {
  const ValidationBadgePendingExample({super.key});

  @override
  Component build(BuildContext context) {
    return const ValidationBadge(
      label: '입력 대기 중',
      state: CoreValidationState.pending,
    );
  }
}''';

// validation_badge/validation_badge_invalid_example.dart
const _validationBadgeInvalidExample = '''
class ValidationBadgeInvalidExample extends StatelessComponent {
  const ValidationBadgeInvalidExample({super.key});

  @override
  Component build(BuildContext context) {
    return const ValidationBadge(
      label: '숫자 포함',
      state: CoreValidationState.invalid,
    );
  }
}''';

// validation_badge/validation_badge_medium_example.dart
const _validationBadgeMediumExample = '''
class ValidationBadgeMediumExample extends StatelessComponent {
  const ValidationBadgeMediumExample({super.key});

  @override
  Component build(BuildContext context) {
    return const ValidationBadge(
      label: '대문자 1개 이상',
      state: CoreValidationState.valid,
      size: CoreValidationBadgeSize.medium,
    );
  }
}''';

// validation_badge/validation_badge_default_example.dart
const _validationBadgeDefaultExample = '''
class ValidationBadgeDefaultExample extends StatelessComponent {
  const ValidationBadgeDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const ValidationBadge(
      label: '8자 이상',
      state: CoreValidationState.valid,
    );
  }
}''';

// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `number-input`, by variant.
String numberInputCode(String? variant) {
  return switch (variant) {
    'chain' => _numberInputChainExample,
    'disabled' => _numberInputDisabledExample,
    'error' => _numberInputErrorExample,
    'filled' => _numberInputFilledExample,
    'sizes' => _numberInputSizesExample,
    _ => _numberInputDefaultExample,
  };
}

// number_input/number_input_chain_example.dart
const _numberInputChainExample = r'''
class NumberInputChainExample extends StatelessWidget {
  const NumberInputChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NumberInput(
      label: '인원',
      initialValue: 2,
      min: 1,
      max: 8,
      onChanged: (value) => debugPrint('Guests: $value'),
    ).withStyle(
      const CoreNumberInputStyle(
        buttonStyle: CoreButtonStyle(
          borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
        ),
      ),
    );
  }
}''';

// number_input/number_input_disabled_example.dart
const _numberInputDisabledExample = '''
class NumberInputDisabledExample extends StatelessWidget {
  const NumberInputDisabledExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NumberInput(
      label: '인원',
      initialValue: 2,
      enabled: false,
    );
  }
}''';

// number_input/number_input_error_example.dart
const _numberInputErrorExample = r'''
class NumberInputErrorExample extends StatelessWidget {
  const NumberInputErrorExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NumberInput(
      label: '인원',
      errorText: '8명을 넘길 수 없어요',
      initialValue: 8,
      min: 1,
      max: 8,
      variant: CoreNumberInputVariant.error,
      onChanged: (value) => debugPrint('Guests: $value'),
    );
  }
}''';

// number_input/number_input_filled_example.dart
const _numberInputFilledExample = r'''
class NumberInputFilledExample extends StatelessWidget {
  const NumberInputFilledExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NumberInput(
      label: '수량',
      initialValue: 1,
      min: 1,
      variant: CoreNumberInputVariant.filled,
      onChanged: (value) => debugPrint('Quantity: $value'),
    );
  }
}''';

// number_input/number_input_sizes_example.dart
const _numberInputSizesExample = '''
class NumberInputSizesExample extends StatelessWidget {
  const NumberInputSizesExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const NumberInput(size: CoreNumberInputSize.sm, initialValue: 1, min: 0),
        const Gap.space12(),
        const NumberInput(size: CoreNumberInputSize.md, initialValue: 1, min: 0),
        const Gap.space12(),
        const NumberInput(size: CoreNumberInputSize.lg, initialValue: 1, min: 0),
      ],
    );
  }
}''';

// number_input/number_input_default_example.dart
const _numberInputDefaultExample = r'''
class NumberInputDefaultExample extends StatelessWidget {
  const NumberInputDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return NumberInput(
      label: '인원',
      description: '최대 8명까지 예약할 수 있어요',
      initialValue: 2,
      min: 1,
      max: 8,
      size: CoreNumberInputSize.lg,
      onChanged: (value) => debugPrint('Guests: $value'),
    );
  }
}''';

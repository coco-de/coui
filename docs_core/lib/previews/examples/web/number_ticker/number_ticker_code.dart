// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `number-ticker`, by variant.
String numberTickerCode(String? variant) {
  return switch (variant) {
    'chain' => _numberTickerChainExample,
    _ => _numberTickerDefaultExample,
  };
}

// number_ticker/number_ticker_chain_example.dart
const _numberTickerChainExample = '''
class NumberTickerChainExample extends StatefulComponent {
  const NumberTickerChainExample({super.key});

  @override
  State<NumberTickerChainExample> createState() => _NumberTickerChainExampleState();
}

class _NumberTickerChainExampleState extends State<NumberTickerChainExample> {
  @override
  Component build(BuildContext context) {
    return NumberTicker(value: 1234, initialValue: 0).withStyle(
      const CoreNumberTickerStyle(
        duration: Duration(milliseconds: CoreDuration.slow),
        textStyle: CoreTextStyle.token(
          CoreTextStyles.headlineSmall,
          color: CoreColor.token(CoreColors.primary),
        ),
      ),
    );
  }
}''';

// number_ticker/number_ticker_default_example.dart
const _numberTickerDefaultExample = '''
class NumberTickerDefaultExample extends StatefulComponent {
  const NumberTickerDefaultExample({super.key});

  @override
  State<NumberTickerDefaultExample> createState() => _NumberTickerDefaultExampleState();
}

class _NumberTickerDefaultExampleState extends State<NumberTickerDefaultExample> {
  @override
  Component build(BuildContext context) {
    return NumberTicker(value: 1234, initialValue: 0);
  }
}''';

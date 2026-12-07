// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `option-item`, by variant.
String optionItemCode(String? variant) {
  return switch (variant) {
    'multiple' => _optionItemMultipleExample,
    'disabled' => _optionItemDisabledExample,
    'chain' => _optionItemChainExample,
    _ => _optionItemDefaultExample,
  };
}

// option_item/option_item_multiple_example.dart
const _optionItemMultipleExample = '''
class OptionItemMultipleExample extends StatelessComponent {
  const OptionItemMultipleExample({super.key});

  @override
  Component build(BuildContext context) {
    return OptionItem(
      selection: .multiple,
      label: const Text('무료 배송'),
      description: const Text('3만원 이상 주문'),
      selected: true,
      onPressed: () {},
    );
  }
}''';

// option_item/option_item_disabled_example.dart
const _optionItemDisabledExample = '''
class OptionItemDisabledExample extends StatelessComponent {
  const OptionItemDisabledExample({super.key});

  @override
  Component build(BuildContext context) {
    return OptionItem(
      label: const Text('품절된 옵션'),
      description: const Text('재고가 없어요'),
      enabled: false,
    );
  }
}''';

// option_item/option_item_chain_example.dart
const _optionItemChainExample = '''
class OptionItemChainExample extends StatelessComponent {
  const OptionItemChainExample({super.key});

  @override
  Component build(BuildContext context) {
    // withStyle full-control — a roomier row on the same label.
    return OptionItem(
      label: const Text('최신순'),
      selected: true,
      onPressed: () {},
    ).withStyle(
      const CoreOptionItemStyle(
        padding: CoreEdgeInsets.symmetric(
          horizontal: CoreSpace.space20,
          vertical: CoreSpace.space12,
        ),
      ),
    );
  }
}''';

// option_item/option_item_default_example.dart
const _optionItemDefaultExample = '''
class OptionItemDefaultExample extends StatelessComponent {
  const OptionItemDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return OptionItem(
      label: const Text('최신순'),
      selected: true,
      onPressed: () {},
    );
  }
}''';

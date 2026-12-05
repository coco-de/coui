// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `option-list`, by variant.
String optionListCode(String? variant) {
  return switch (variant) {
    'chain' => _optionListChainExample,
    _ => _optionListDefaultExample,
  };
}

// option_list/option_list_chain_example.dart
const _optionListChainExample = '''
class OptionListChainExample extends StatelessWidget {
  const OptionListChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    // withStyle full-control — a small gap between the rows.
    return OptionList(
      children: [
        OptionItem(
          label: const Text('최신순'),
          selected: true,
          onPressed: () {},
        ),
        OptionItem(
          label: const Text('인기순'),
          onPressed: () {},
        ),
        OptionItem(
          label: const Text('낮은 가격순'),
          onPressed: () {},
        ),
      ],
    ).withStyle(
      const CoreOptionListStyle(spacing: CoreSpace.space4),
    );
  }
}''';

// option_list/option_list_default_example.dart
const _optionListDefaultExample = '''
class OptionListDefaultExample extends StatelessWidget {
  const OptionListDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return OptionList(
      children: [
        OptionItem(
          label: const Text('최신순'),
          selected: true,
          onPressed: () {},
        ),
        OptionItem(
          label: const Text('인기순'),
          onPressed: () {},
        ),
        OptionItem(
          label: const Text('낮은 가격순'),
          onPressed: () {},
        ),
      ],
    );
  }
}''';

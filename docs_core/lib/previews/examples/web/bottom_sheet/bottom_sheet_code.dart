// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `bottom-sheet`, by variant.
String bottomSheetCode(String? variant) {
  return switch (variant) {
    'close' => _bottomSheetCloseExample,
    'chain' => _bottomSheetChainExample,
    _ => _bottomSheetDefaultExample,
  };
}

// bottom_sheet/bottom_sheet_close_example.dart
const _bottomSheetCloseExample = '''
class BottomSheetCloseExample extends StatelessComponent {
  const BottomSheetCloseExample({super.key});

  @override
  Component build(BuildContext context) {
    return BottomSheet(
      title: const Text('필터'),
      showHandle: false,
      showCloseButton: true,
      showDivider: true,
      onClose: () {},
      content: OptionList(
        children: [
          OptionItem(
            selection: .multiple,
            label: const Text('무료 배송'),
            description: const Text('3만원 이상 주문'),
            selected: true,
            onPressed: () {},
          ),
          OptionItem(
            selection: .multiple,
            label: const Text('오늘 도착'),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}''';

// bottom_sheet/bottom_sheet_chain_example.dart
const _bottomSheetChainExample = '''
class BottomSheetChainExample extends StatelessComponent {
  const BottomSheetChainExample({super.key});

  @override
  Component build(BuildContext context) {
    // withStyle full-control — the sheet on a raised face of its own.
    return BottomSheet(
      title: const Text('정렬'),
      description: const Text('목록을 어떻게 볼지 골라요'),
      content: OptionList(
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
      ),
      footer: BottomActionBar(
        primaryAction: Button(
          variant: .primary,
          size: .xl,
          onPressed: () {},
          child: const Text('적용하기'),
        ),
      ),
    ).withStyle(
      const CoreBottomSheetStyle(
        backgroundColor: CoreColor.token(CoreColors.surfaceContainerLow),
      ),
    );
  }
}''';

// bottom_sheet/bottom_sheet_default_example.dart
const _bottomSheetDefaultExample = '''
class BottomSheetDefaultExample extends StatelessComponent {
  const BottomSheetDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return BottomSheet(
      title: const Text('정렬'),
      description: const Text('목록을 어떻게 볼지 골라요'),
      content: OptionList(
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
      ),
      footer: BottomActionBar(
        primaryAction: Button(
          variant: .primary,
          size: .xl,
          onPressed: () {},
          child: const Text('적용하기'),
        ),
      ),
    );
  }
}''';

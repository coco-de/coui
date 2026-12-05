// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `page-header`, by variant.
String pageHeaderCode(String? variant) {
  return switch (variant) {
    'chain' => _pageHeaderChainExample,
    _ => _pageHeaderDefaultExample,
  };
}

// page_header/page_header_chain_example.dart
const _pageHeaderChainExample = '''
class PageHeaderChainExample extends StatelessComponent {
  const PageHeaderChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return PageHeader(
      eyebrow: const Text('워크스페이스'),
      title: const Text('설정'),
      actions: [Button(onPressed: () {}, child: const Text('변경 사항 저장'))],
    ).withStyle(
      const CorePageHeaderStyle(
        titleTextStyle: CoreTextStyle.token(CoreTextStyles.headlineSmall),
        textSpacing: CoreSpace.space8,
      ),
    );
  }
}''';

// page_header/page_header_default_example.dart
const _pageHeaderDefaultExample = '''
class PageHeaderDefaultExample extends StatelessComponent {
  const PageHeaderDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return PageHeader(
      eyebrow: const Text('워크스페이스'),
      title: const Text('설정'),
      description: const Text('멤버, 결제, 연동을 관리해요.'),
      actions: [
        Button(
          variant: .secondary,
          onPressed: () {},
          child: const Text('취소'),
        ),
        Button(onPressed: () {}, child: const Text('변경 사항 저장')),
      ],
    );
  }
}''';

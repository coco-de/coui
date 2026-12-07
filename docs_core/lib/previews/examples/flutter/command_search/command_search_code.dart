// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `command-search`, by variant.
String commandSearchCode(String? variant) {
  return switch (variant) {
    'chain' => _commandSearchChainExample,
    _ => _commandSearchDefaultExample,
  };
}

// command_search/command_search_chain_example.dart
const _commandSearchChainExample = '''
class CommandSearchChainExample extends StatelessWidget {
  const CommandSearchChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreLayout.layout320,
      child:
          CommandSearch(
            hint: '문서 검색',
            shortcut: const Kbd(keys: ['⌘K']),
            onPressed: () {},
          ).withStyle(
            const CoreCommandSearchStyle(
              backgroundColor: CoreColor.token(
                CoreColors.surfaceContainerHigh,
              ),
              contentGapStyle: CoreGapStyle(size: CoreSpace.space12),
            ),
          ),
    );
  }
}''';

// command_search/command_search_default_example.dart
const _commandSearchDefaultExample = '''
class CommandSearchDefaultExample extends StatelessWidget {
  const CommandSearchDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    // 트리거는 자기 폭을 정하지 않는다 — 앱 바의 가운데 칸 같은 부모가
    // 정한다. 프리뷰에서는 폭 상한(`layout320`)을 부모가 대신 준다.
    return SizedBox(
      width: CoreLayout.layout320,
      child: CommandSearch(
        shortcut: const Kbd(keys: ['⌘K']),
        onPressed: () {},
      ),
    );
  }
}''';

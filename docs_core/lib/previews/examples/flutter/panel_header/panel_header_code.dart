// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `panel-header`, by variant.
String panelHeaderCode(String? variant) {
  return switch (variant) {
    'chain' => _panelHeaderChainExample,
    _ => _panelHeaderDefaultExample,
  };
}

// panel_header/panel_header_chain_example.dart
const _panelHeaderChainExample = '''
class PanelHeaderChainExample extends StatelessWidget {
  const PanelHeaderChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return PanelHeader(
      title: const Text('최근 파일'),
      action: Button(
        variant: .plain,
        size: .sm,
        onPressed: () {},
        child: const Text('모두 보기'),
        trailing: const Icon(
          LucideIcons.chevronRight,
          iconStyle: CoreIconStyle(size: CoreIconSize.size14),
        ),
      ),
    ).withStyle(
      const CorePanelHeaderStyle(
        titleTextStyle: CoreTextStyle.token(CoreTextStyles.titleSmall),
        padding: CoreEdgeInsets.only(bottom: CoreSpace.space12),
      ),
    );
  }
}''';

// panel_header/panel_header_default_example.dart
const _panelHeaderDefaultExample = '''
class PanelHeaderDefaultExample extends StatelessWidget {
  const PanelHeaderDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return PanelHeader(
      title: const Text('최근 파일'),
      action: Button(
        variant: .plain,
        size: .sm,
        onPressed: () {},
        child: const Text('모두 보기'),
        trailing: const Icon(
          LucideIcons.chevronRight,
          iconStyle: CoreIconStyle(size: CoreIconSize.size14),
        ),
      ),
    );
  }
}''';

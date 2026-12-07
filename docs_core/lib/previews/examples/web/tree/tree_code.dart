// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `tree`, by variant.
String treeCode(String? variant) {
  return switch (variant) {
    'chain' => _treeChainExample,
    'selected' => _treeSelectedExample,
    'trailing' => _treeTrailingExample,
    _ => _treeDefaultExample,
  };
}

// tree/tree_chain_example.dart
const _treeChainExample = '''
class TreeChainExample extends StatelessComponent {
  const TreeChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Tree(
          nodes: [
            CoreTreeNode(
              label: '문서',
              expanded: true,
              children: [
                CoreTreeNode(label: '이력서.pdf'),
                CoreTreeNode(label: '자기소개서.pdf'),
              ],
            ),
            CoreTreeNode(
              label: '이미지',
              children: [
                CoreTreeNode(label: '사진.png'),
                CoreTreeNode(label: '배너.jpg'),
              ],
            ),
            CoreTreeNode(label: 'README.md'),
          ],
        )
        .withStyle(
          const CoreTreeStyle(
            nodeBackgroundColor: CoreColor.token(CoreColors.surfaceContainer),
            nodePadding: CoreEdgeInsets.symmetric(
              horizontal: CoreSpace.space12,
              vertical: CoreSpace.space8,
            ),
            indent: CoreSpace.space24,
          ),
        )
        .radius16;
  }
}''';

// tree/tree_selected_example.dart
const _treeSelectedExample = '''
class TreeSelectedExample extends StatelessComponent {
  const TreeSelectedExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Tree(
      nodes: [
        CoreTreeNode(
          label: '문서',
          expanded: true,
          children: [
            CoreTreeNode(label: '이력서.pdf', selected: true),
            CoreTreeNode(label: '자기소개서.pdf'),
          ],
        ),
        CoreTreeNode(
          label: '이미지',
          children: [
            CoreTreeNode(label: '사진.png'),
          ],
        ),
      ],
    );
  }
}''';

// tree/tree_trailing_example.dart
const _treeTrailingExample = '''
class TreeTrailingExample extends StatelessComponent {
  const TreeTrailingExample({super.key});

  @override
  Component build(BuildContext context) {
    return Tree(
      nodes: const [
        CoreTreeNode(
          label: 'src',
          expanded: true,
          children: [
            CoreTreeNode(label: 'app.dart'),
            CoreTreeNode(label: 'button.dart'),
            CoreTreeNode(label: 'legacy.dart'),
            CoreTreeNode(label: 'theme.dart'),
          ],
        ),
        CoreTreeNode(label: 'README.md'),
      ],
      trailingBuilder: (context, node, {required expanded}) => switch (node.label) {
        'app.dart' => const Text('M').labelXs.bold.onWarningContainer,
        'button.dart' => const Text('A').labelXs.bold.onWarningContainer,
        'legacy.dart' => const Text('D').labelXs.bold.onWarningContainer,
        _ => const Component.fragment([]),
      },
    );
  }
}''';

// tree/tree_default_example.dart
const _treeDefaultExample = '''
class TreeDefaultExample extends StatelessComponent {
  const TreeDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return Tree(
      nodes: const [
        CoreTreeNode(
          label: '문서',
          expanded: true,
          children: [
            CoreTreeNode(label: '이력서.pdf'),
            CoreTreeNode(label: '자기소개서.pdf'),
          ],
        ),
        CoreTreeNode(
          label: '이미지',
          children: [
            CoreTreeNode(label: '사진.png'),
            CoreTreeNode(label: '배너.jpg'),
          ],
        ),
        CoreTreeNode(label: 'README.md'),
      ],
    );
  }
}''';

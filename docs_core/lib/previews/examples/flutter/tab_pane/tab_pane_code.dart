// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `tab-pane`, by variant.
String tabPaneCode(String? variant) {
  return switch (variant) {
    'chain' => _tabPaneChainExample,
    'editor-strip' => _tabPaneEditorStripExample,
    _ => _tabPaneExample,
  };
}

// tab_pane/tab_pane_chain_example.dart
const _tabPaneChainExample = '''
class TabPaneChainExample extends StatefulWidget {
  const TabPaneChainExample({super.key});

  @override
  State<TabPaneChainExample> createState() => _TabPaneChainExampleState();
}

class _TabPaneChainExampleState extends State<TabPaneChainExample> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        TabPane(
          tabs: [
            CoreTabItem(
              label: '계정',
              content: Padding(
                padding: const CoreEdgeInsets.all(CoreSpace.space20).toValue(geometry: Theme.of(context).geometry),
                child: Text(
                  '계정 설정을 관리해요.',
                ).bodyMedium.onSurfaceVariant,
              ),
            ),
            CoreTabItem(
              label: '비밀번호',
              content: Padding(
                padding: const CoreEdgeInsets.all(CoreSpace.space20).toValue(geometry: Theme.of(context).geometry),
                child: Text('여기에서 비밀번호를 바꿔요.').bodyMedium.onSurfaceVariant,
              ),
            ),
          ],
          selectedIndex: _index,
          onChanged: (i) => setState(() => _index = i),
        ).radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(borderWidth)까지 한 번에.
        TabPane(
          tabs: [
            CoreTabItem(
              label: '계정',
              content: Padding(
                padding: const CoreEdgeInsets.all(CoreSpace.space20).toValue(geometry: Theme.of(context).geometry),
                child: Text(
                  '계정 설정을 관리해요.',
                ).bodyMedium.onSurfaceVariant,
              ),
            ),
            CoreTabItem(
              label: '비밀번호',
              content: Padding(
                padding: const CoreEdgeInsets.all(CoreSpace.space20).toValue(geometry: Theme.of(context).geometry),
                child: Text('여기에서 비밀번호를 바꿔요.').bodyMedium.onSurfaceVariant,
              ),
            ),
          ],
          selectedIndex: _index,
          onChanged: (i) => setState(() => _index = i),
        ).withStyle(
          const CoreTabPaneStyle(
            backgroundColor: CoreColor.token(CoreColors.tertiary),
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            borderWidth: CoreStrokeWidth.stroke2,
          ),
        ),
      ],
    );
  }
}''';

// tab_pane/tab_pane_editor_strip_example.dart
const _tabPaneEditorStripExample = '''
class TabPaneEditorStripExample extends StatefulWidget {
  const TabPaneEditorStripExample({super.key});

  @override
  State<TabPaneEditorStripExample> createState() => _TabPaneEditorStripExampleState();
}

class _TabPaneEditorStripExampleState extends State<TabPaneEditorStripExample> {
  final List<String> _files = ['main.dart', 'pubspec.yaml', 'README.md'];
  int _index = 0;

  void _handleClose(int index) {
    if (_files.length == 1) return;
    setState(() {
      _files.removeAt(index);
      if (_index >= _files.length) _index = _files.length - 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return TabPane(
      variant: .editorStrip,
      tabs: [
        for (var i = 0; i < _files.length; i++)
          CoreTabItem(
            label: _files[i],
            leading: Icon(LucideIcons.fileCode),
            onClose: () => _handleClose(i),
          ),
      ],
      selectedIndex: _index,
      onChanged: (i) => setState(() => _index = i),
    );
  }
}''';

// tab_pane/tab_pane_example.dart
const _tabPaneExample = '''
class TabPaneExample extends StatefulWidget {
  const TabPaneExample({super.key});

  @override
  State<TabPaneExample> createState() => _TabPaneExampleState();
}

class _TabPaneExampleState extends State<TabPaneExample> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return TabPane(
      tabs: [
        CoreTabItem(
          label: '계정',
          content: Padding(
            padding: const CoreEdgeInsets.all(CoreSpace.space20).toValue(geometry: Theme.of(context).geometry),
            child: Text('계정 설정을 관리해요.').bodyMedium.onSurfaceVariant,
          ),
        ),
        CoreTabItem(
          label: '비밀번호',
          content: Padding(
            padding: const CoreEdgeInsets.all(CoreSpace.space20).toValue(geometry: Theme.of(context).geometry),
            child: Text('여기에서 비밀번호를 바꿔요.').bodyMedium.onSurfaceVariant,
          ),
        ),
      ],
      selectedIndex: _index,
      onChanged: (i) => setState(() => _index = i),
    );
  }
}''';

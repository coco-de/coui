// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `menubar`, by variant.
String menubarCode(String? variant) {
  return switch (variant) {
    'chain' => _menubarChainExample,
    _ => _menubarDefaultExample,
  };
}

// menubar/menubar_chain_example.dart
const _menubarChainExample = '''
class MenubarChainExample extends StatelessComponent {
  const MenubarChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return Menubar(
      menus: const [
        CoreMenubarMenu(
          label: '파일',
          entries: [
            CoreMenubarEntry.action(label: '새로 만들기', shortcut: 'Ctrl+N'),
            CoreMenubarEntry.action(label: '열기', shortcut: 'Ctrl+O'),
            CoreMenubarEntry.divider(),
            CoreMenubarEntry.action(label: '종료'),
          ],
        ),
        CoreMenubarMenu(
          label: '편집',
          entries: [
            CoreMenubarEntry.action(label: '잘라내기', shortcut: 'Ctrl+X'),
            CoreMenubarEntry.action(label: '복사', shortcut: 'Ctrl+C'),
            CoreMenubarEntry.action(label: '붙여넣기', shortcut: 'Ctrl+V'),
          ],
        ),
        CoreMenubarMenu(
          label: '보기',
          entries: [
            CoreMenubarEntry.action(label: '확대'),
            CoreMenubarEntry.action(label: '축소'),
            CoreMenubarEntry.divider(),
            CoreMenubarEntry.action(label: '전체 화면'),
          ],
        ),
      ],
    ).withStyle(
      const CoreMenubarStyle(
        barPadding: CoreEdgeInsets.all(CoreSpace.space8),
        barBorderRadius: CoreBorderRadius.all(CoreRadius.radius16),
        barBorderWidth: CoreStrokeWidth.stroke2,
        barBackgroundColor: CoreColor.token(CoreColors.surfaceContainerHigh),
        barBorderColor: CoreColor.token(CoreColors.primary),
      ),
    );
  }
}''';

// menubar/menubar_default_example.dart
const _menubarDefaultExample = '''
class MenubarDefaultExample extends StatelessComponent {
  const MenubarDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return Menubar(
      menus: const [
        CoreMenubarMenu(
          label: '파일',
          entries: [
            CoreMenubarEntry.action(label: '새로 만들기', shortcut: 'Ctrl+N'),
            CoreMenubarEntry.action(label: '열기', shortcut: 'Ctrl+O'),
            CoreMenubarEntry.divider(),
            CoreMenubarEntry.action(label: '종료'),
          ],
        ),
        CoreMenubarMenu(
          label: '편집',
          entries: [
            CoreMenubarEntry.action(label: '잘라내기', shortcut: 'Ctrl+X'),
            CoreMenubarEntry.action(label: '복사', shortcut: 'Ctrl+C'),
            CoreMenubarEntry.action(label: '붙여넣기', shortcut: 'Ctrl+V'),
          ],
        ),
        CoreMenubarMenu(
          label: '보기',
          entries: [
            CoreMenubarEntry.action(label: '확대'),
            CoreMenubarEntry.action(label: '축소'),
            CoreMenubarEntry.divider(),
            CoreMenubarEntry.action(label: '전체 화면'),
          ],
        ),
      ],
    );
  }
}''';

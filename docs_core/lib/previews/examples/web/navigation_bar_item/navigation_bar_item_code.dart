// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `navigation-bar-item`, by variant.
String navigationBarItemCode(String? variant) {
  return switch (variant) {
    'chain' => _navigationBarItemChainExample,
    'drawer' => _navigationBarItemDrawerExample,
    _ => _navigationBarItemDefaultExample,
  };
}

// navigation_bar_item/navigation_bar_item_chain_example.dart
const _navigationBarItemChainExample = r'''
class NavigationBarItemChainExample extends StatelessComponent {
  const NavigationBarItemChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        NavigationBarItem(
          icon: const Icon(LucideIcons.inbox),
          label: '받은편지함',
          selected: true,
          onPressed: () {},
        ).withStyle(
          const CoreNavigationBarStyle(
            selectedBackgroundColor: CoreColor.token(
              CoreColors.primaryContainer,
            ),
            itemRadius: CoreBorderRadius.all(CoreRadiusRole.panel),
          ),
        ),
      ],
      classes: 'w-full max-w-${CoreLayout.scale.layout240}',
    );
  }
}''';

// navigation_bar_item/navigation_bar_item_drawer_example.dart
const _navigationBarItemDrawerExample = r'''
class NavigationBarItemDrawerExample extends StatefulComponent {
  const NavigationBarItemDrawerExample({super.key});

  @override
  State<NavigationBarItemDrawerExample> createState() => _NavigationBarItemDrawerExampleState();
}

class _NavigationBarItemDrawerExampleState extends State<NavigationBarItemDrawerExample> {
  int _page = 0;

  void _open(BuildContext context) {
    openDrawer<void>(
      context: context,
      side: CoreDrawerSide.left,
      builder: (close) {
        void go(int page) {
          setState(() => _page = page);
          close();
        }

        return Drawer(
          title: '워크스페이스',
          content: div(
            [
              NavigationBarItem(
                icon: const Icon(LucideIcons.house),
                label: '홈',
                selected: _page == 0,
                onPressed: () => go(0),
              ),
              NavigationBarItem(
                icon: const Icon(LucideIcons.inbox),
                label: '받은편지함',
                badge: const Badge(
                  form: CoreBadgeForm.count,
                  tone: CoreBadgeTone.primary,
                  variant: CoreBadgeVariant.filled,
                  size: CoreComponentSize.xs,
                  child: Text('3'),
                ),
                selected: _page == 1,
                onPressed: () => go(1),
              ),
              NavigationBarItem(
                icon: const Icon(LucideIcons.settings),
                label: '설정',
                selected: _page == 2,
                onPressed: () => go(2),
              ),
            ],
            classes: 'flex flex-col gap-${CoreSpace.scale.space2}',
          ),
        );
      },
    );
  }

  @override
  Component build(BuildContext context) {
    return Button(
      variant: CoreButtonVariant.outline,
      leading: const Icon(LucideIcons.menu),
      onPressed: () => _open(context),
      child: const Text('사이드바 열기'),
    );
  }
}''';

// navigation_bar_item/navigation_bar_item_default_example.dart
const _navigationBarItemDefaultExample = r'''
class NavigationBarItemDefaultExample extends StatefulComponent {
  const NavigationBarItemDefaultExample({super.key});

  @override
  State<NavigationBarItemDefaultExample> createState() => _NavigationBarItemDefaultExampleState();
}

class _NavigationBarItemDefaultExampleState extends State<NavigationBarItemDefaultExample> {
  int _page = 0;

  @override
  Component build(BuildContext context) {
    return div(
      [
        NavigationBarItem(
          icon: const Icon(LucideIcons.inbox),
          label: '받은편지함',
          badge: const Badge(
            form: CoreBadgeForm.count,
            tone: CoreBadgeTone.primary,
            variant: CoreBadgeVariant.filled,
            size: CoreComponentSize.xs,
            child: Text('3'),
          ),
          selected: _page == 0,
          onPressed: () => setState(() => _page = 0),
        ),
        NavigationBarItem(
          icon: const Icon(LucideIcons.bell),
          label: '알림',
          selected: _page == 1,
          onPressed: () => setState(() => _page = 1),
        ),
        NavigationBarItem(
          icon: const Icon(LucideIcons.settings),
          label: '설정',
          selected: _page == 2,
          onPressed: () => setState(() => _page = 2),
        ),
        const NavigationBarItem(
          icon: Icon(LucideIcons.lock),
          label: '관리자',
          enabled: false,
        ),
      ],
      classes:
          'flex flex-col w-full max-w-${CoreLayout.scale.layout240} '
          'gap-${CoreSpace.scale.space2}',
    );
  }
}''';

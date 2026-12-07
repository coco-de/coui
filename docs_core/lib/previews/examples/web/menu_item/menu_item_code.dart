// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `menu-item`, by variant.
String menuItemCode(String? variant) {
  return switch (variant) {
    'chain' => _menuItemChainExample,
    'critical' => _menuItemCriticalExample,
    'description' => _menuItemDescriptionExample,
    _ => _menuItemDefaultExample,
  };
}

// menu_item/menu_item_chain_example.dart
const _menuItemChainExample = r'''
class MenuItemChainExample extends StatelessComponent {
  const MenuItemChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        MenuItem(
          onPressed: () {},
          label: const Text('복사'),
          shortcut: const Text('⌘C'),
          leading: const Icon(LucideIcons.copy),
        ).withStyle(
          const CoreMenuItemStyle(
            padding: CoreEdgeInsets.symmetric(
              horizontal: CoreSpace.space16,
              vertical: CoreSpace.space8,
            ),
            contentGapStyle: CoreGapStyle(size: CoreSpace.space12),
            foregroundColor: CoreColor.token(CoreColors.primary),
          ),
        ),
      ],
      classes: 'w-${CoreLayout.scale.layout280}',
    );
  }
}''';

// menu_item/menu_item_critical_example.dart
const _menuItemCriticalExample = r'''
class MenuItemCriticalExample extends StatelessComponent {
  const MenuItemCriticalExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        MenuItem(
          onPressed: () {},
          tone: CoreMenuItemTone.critical,
          label: const Text('삭제'),
          leading: const Icon(LucideIcons.trash2),
        ),
      ],
      classes: 'w-${CoreLayout.scale.layout280}',
    );
  }
}''';

// menu_item/menu_item_description_example.dart
const _menuItemDescriptionExample = r'''
class MenuItemDescriptionExample extends StatelessComponent {
  const MenuItemDescriptionExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        MenuItem(
          onPressed: () {},
          size: CoreMenuItemSize.lg,
          label: const Text('보관'),
          description: const Text('보관 폴더로 옮겨요'),
          leading: const Icon(LucideIcons.archive),
        ),
      ],
      classes: 'w-${CoreLayout.scale.layout280}',
    );
  }
}''';

// menu_item/menu_item_default_example.dart
const _menuItemDefaultExample = r'''
class MenuItemDefaultExample extends StatelessComponent {
  const MenuItemDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    // 행은 자기 폭을 정하지 않는다 — 메뉴 패널이 정한다. 프리뷰에서는
    // 패널 폭 상한(`layout280`)을 부모가 대신 준다.
    return div(
      [
        MenuItem(
          onPressed: () {},
          label: const Text('복사'),
          shortcut: const Text('⌘C'),
          leading: const Icon(LucideIcons.copy),
        ),
      ],
      classes: 'w-${CoreLayout.scale.layout280}',
    );
  }
}''';

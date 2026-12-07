# MenuItem

A single menu row — the unit Menu and Select lay out

- Package: `coui_flutter`
- Group: Menu
- Documentation: https://coui.cocode.im/components/menu-item
- Related: [Menu](menu.md), [DropdownMenu](dropdown-menu.md), [ContextMenu](context-menu.md), [Menubar](menubar.md), [Select](select.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MenuItemDefaultExample extends StatelessWidget {
  const MenuItemDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    // 행은 자기 폭을 정하지 않는다 — 메뉴 패널이 정한다. 프리뷰에서는
    // 패널 폭 상한(`layout280`)을 부모가 대신 준다.
    return SizedBox(
      width: CoreLayout.layout280,
      child: MenuItem(
        onPressed: () {},
        label: const Text('복사'),
        shortcut: const Text('⌘C'),
        leading: const Icon(LucideIcons.copy),
      ),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MenuItemChainExample extends StatelessWidget {
  const MenuItemChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreLayout.layout280,
      child:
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
    );
  }
}
```

### `critical`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MenuItemCriticalExample extends StatelessWidget {
  const MenuItemCriticalExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreLayout.layout280,
      child: MenuItem(
        onPressed: () {},
        tone: CoreMenuItemTone.critical,
        label: const Text('삭제'),
        leading: const Icon(LucideIcons.trash2),
      ),
    );
  }
}
```

### `description`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MenuItemDescriptionExample extends StatelessWidget {
  const MenuItemDescriptionExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreLayout.layout280,
      child: MenuItem(
        onPressed: () {},
        size: CoreMenuItemSize.lg,
        label: const Text('보관'),
        description: const Text('보관 폴더로 옮겨요'),
        leading: const Icon(LucideIcons.archive),
      ),
    );
  }
}
```

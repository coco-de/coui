# DropdownMenu

Dropdown actions

- Package: `coui_flutter`
- Group: Menu
- Documentation: https://coui.cocode.im/components/dropdown-menu
- Related: [Menu](menu.md), [ContextMenu](context-menu.md), [Popup](popup.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DropdownMenuDefaultExample extends StatelessWidget {
  const DropdownMenuDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return DropdownMenu(
      trigger: Button(
        variant: CoreButtonVariant.outline,
        onPressed: () {},
        child: const Text('메뉴 열기'),
      ),
      items: [
        CoreMenuItem.action('프로필', onPressed: () {}),
        CoreMenuItem.action('설정', onPressed: () {}),
        const CoreMenuItem.divider(),
        CoreMenuItem.action('로그아웃', onPressed: () {}),
      ],
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DropdownMenuChainExample extends StatelessWidget {
  const DropdownMenuChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return DropdownMenu(
      trigger: Button(
        variant: CoreButtonVariant.outline,
        onPressed: () {},
        child: const Text('메뉴 열기'),
      ),
      items: [
        CoreMenuItem.action('프로필', onPressed: () {}),
        CoreMenuItem.action('설정', onPressed: () {}),
        const CoreMenuItem.divider(),
        CoreMenuItem.action('로그아웃', onPressed: () {}),
      ],
    ).withStyle(
      const CoreDropdownMenuStyle(
        menuOffset: CoreSpace.space16,
        menuStyle: CoreMenuStyle(
          itemStyle: CoreMenuItemStyle(
            padding: CoreEdgeInsets.symmetric(
              horizontal: CoreSpace.space16,
              vertical: CoreSpace.space8,
            ),
          ),
          labelTextStyle: CoreTextStyle.token(
            CoreTextStyles.labelLarge,
            color: CoreColor.token(CoreColors.primary),
          ),
        ),
      ),
    );
  }
}
```

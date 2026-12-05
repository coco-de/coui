# Icon

Icon display

- Package: `coui_web`
- Group: Icon
- Documentation: https://coui.cocode.im/components/icon
- Related: [Button](button.md), [Badge](badge.md), [FAB](fab.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class IconDefaultExample extends StatelessComponent {
  const IconDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Icon(LucideIcons.house, iconStyle: CoreIconStyle(size: 28));
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class IconChainExample extends StatelessComponent {
  const IconChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Icon(
      LucideIcons.house,
      iconStyle: CoreIconStyle(size: 28),
    ).withStyle(
      const CoreIconStyle(
        size: CoreIconSize.size32,
        color: CoreColor.token(CoreColors.primary),
      ),
    );
  }
}
```

### `search`

```dart
import 'package:coui_web/coui_web.dart';

class IconSearchExample extends StatelessComponent {
  const IconSearchExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Icon(LucideIcons.search, iconStyle: CoreIconStyle(size: 28));
  }
}
```

### `favorite`

```dart
import 'package:coui_web/coui_web.dart';

class IconFavoriteExample extends StatelessComponent {
  const IconFavoriteExample({super.key});

  @override
  Component build(BuildContext context) {
    return Icon(
      LucideIcons.heart,
      iconStyle: const CoreIconStyle(
        size: 28,
        color: CoreColor.token(CoreColors.tertiary),
      ),
    );
  }
}
```

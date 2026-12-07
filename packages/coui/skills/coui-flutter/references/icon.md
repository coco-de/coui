# Icon

Icon display

- Package: `coui_flutter`
- Group: Icon
- Documentation: https://coui.cocode.im/components/icon
- Related: [Button](button.md), [Badge](badge.md), [FAB](fab.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class IconDefaultExample extends StatelessWidget {
  const IconDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Icon(LucideIcons.house, iconStyle: CoreIconStyle(size: 28));
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class IconChainExample extends StatelessWidget {
  const IconChainExample({super.key});

  @override
  Widget build(BuildContext context) {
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
import 'package:coui_flutter/coui_flutter.dart';

class IconSearchExample extends StatelessWidget {
  const IconSearchExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Icon(LucideIcons.search, iconStyle: CoreIconStyle(size: 28));
  }
}
```

### `favorite`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class IconFavoriteExample extends StatelessWidget {
  const IconFavoriteExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Icon(
      LucideIcons.heart,
      iconStyle: CoreIconStyle(
        size: 28,
        color: context.theme.colorScheme.tertiary,
      ),
    );
  }
}
```

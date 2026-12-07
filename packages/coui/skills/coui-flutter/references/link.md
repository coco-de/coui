# Link

Styled link

- Package: `coui_flutter`
- Group: Text
- Documentation: https://coui.cocode.im/components/link
- Related: [Button](button.md), [Text](text.md), [Breadcrumb](breadcrumb.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class LinkDefaultExample extends StatelessWidget {
  const LinkDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Link(
      href: '#',
      child: Text('자세히 보기'),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class LinkChainExample extends StatelessWidget {
  const LinkChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Link(
      href: '#',
      child: Text('자세히 보기'),
    ).withStyle(
      const CoreLinkStyle(
        color: CoreColor.token(CoreColors.secondary),
        underlineColor: CoreColor.token(CoreColors.tertiary),
      ),
    );
  }
}
```

### `external`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class LinkExternalExample extends StatelessWidget {
  const LinkExternalExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Link(
      href: 'https://example.com',
      external: true,
      child: Text('외부 링크'),
    );
  }
}
```

### `icons`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class LinkIconsExample extends StatelessWidget {
  const LinkIconsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Link(
      href: 'https://github.com/coco-de/coui',
      external: true,
      trailing: Icon(LucideIcons.externalLink),
      child: Text('GitHub에서 보기'),
    );
  }
}
```

### `muted`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class LinkMutedExample extends StatelessWidget {
  const LinkMutedExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Link(
      href: '#',
      variant: CoreLinkVariant.muted,
      child: Text('이용약관'),
    );
  }
}
```

### `underline`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class LinkUnderlineExample extends StatelessWidget {
  const LinkUnderlineExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Link(
      href: '#',
      underline: true,
      child: Text('항상 밑줄 표시'),
    );
  }
}
```

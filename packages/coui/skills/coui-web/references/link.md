# Link

Styled link

- Package: `coui_web`
- Group: Text
- Documentation: https://coui.cocode.im/components/link
- Related: [Button](button.md), [Text](text.md), [Breadcrumb](breadcrumb.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class LinkDefaultExample extends StatelessComponent {
  const LinkDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return Link(
      href: '#',
      child: const Text('자세히 보기'),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class LinkChainExample extends StatelessComponent {
  const LinkChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return Link(
      href: '#',
      child: const Text('자세히 보기'),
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
import 'package:coui_web/coui_web.dart';

class LinkExternalExample extends StatelessComponent {
  const LinkExternalExample({super.key});

  @override
  Component build(BuildContext context) {
    return Link(
      href: 'https://example.com',
      external: true,
      child: const Text('외부 링크'),
    );
  }
}
```

### `icons`

```dart
import 'package:coui_web/coui_web.dart';

class LinkIconsExample extends StatelessComponent {
  const LinkIconsExample({super.key});

  @override
  Component build(BuildContext context) {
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
import 'package:coui_web/coui_web.dart';

class LinkMutedExample extends StatelessComponent {
  const LinkMutedExample({super.key});

  @override
  Component build(BuildContext context) {
    return Link(
      href: '#',
      variant: CoreLinkVariant.muted,
      child: const Text('이용약관'),
    );
  }
}
```

### `underline`

```dart
import 'package:coui_web/coui_web.dart';

class LinkUnderlineExample extends StatelessComponent {
  const LinkUnderlineExample({super.key});

  @override
  Component build(BuildContext context) {
    return Link(
      href: '#',
      underline: true,
      child: const Text('항상 밑줄 표시'),
    );
  }
}
```

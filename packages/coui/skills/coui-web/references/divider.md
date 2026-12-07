# Divider

Content divider

- Package: `coui_web`
- Group: Display
- Documentation: https://coui.cocode.im/components/divider
- Related: [Gap](gap.md), [Resizable](resizable.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class DividerDefaultExample extends StatelessComponent {
  const DividerDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Divider();
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class DividerChainExample extends StatelessComponent {
  const DividerChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Divider().withStyle(
      const CoreDividerStyle(
        color: CoreColor.token(CoreColors.primary),
        thickness: CoreStrokeWidth.stroke4,
        indent: CoreSpace.space24,
        endIndent: CoreSpace.space24,
      ),
    );
  }
}
```

### `vertical`

```dart
import 'package:coui_web/coui_web.dart';

class DividerVerticalExample extends StatelessComponent {
  const DividerVerticalExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [const Divider(orientation: .vertical)],
      styles: Styles(raw: {'height': '${CoreSpace.space32}px'}),
    );
  }
}
```

### `with-child`

```dart
import 'package:coui_web/coui_web.dart';

class DividerWithChildExample extends StatelessComponent {
  const DividerWithChildExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return Divider(
      child: div(
        [Text('또는')],
        classes: 'text-${CoreTextStyles.labelMedium.name} text-${cs.onSurfaceVariant}',
      ),
    );
  }
}
```

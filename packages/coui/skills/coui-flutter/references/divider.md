# Divider

Content divider

- Package: `coui_flutter`
- Group: Display
- Documentation: https://coui.cocode.im/components/divider
- Related: [Gap](gap.md), [Resizable](resizable.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DividerDefaultExample extends StatelessWidget {
  const DividerDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider();
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DividerChainExample extends StatelessWidget {
  const DividerChainExample({super.key});

  @override
  Widget build(BuildContext context) {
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
import 'package:coui_flutter/coui_flutter.dart';

class DividerVerticalExample extends StatelessWidget {
  const DividerVerticalExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: CoreSpace.space32,
      child: const Divider(orientation: .vertical),
    );
  }
}
```

### `with-child`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DividerWithChildExample extends StatelessWidget {
  const DividerWithChildExample({super.key});

  @override
  Widget build(BuildContext context) {
    final ts = Theme.of(context).typography;
    final cs = Theme.of(context).colorScheme;
    return Divider(
      child: DefaultTextStyle.merge(
        style: ts.labelMedium.toValue(theme: Theme.of(context)).copyWith(color: cs.onSurfaceVariant.toValue()),
        child: const Text('또는'),
      ),
    );
  }
}
```

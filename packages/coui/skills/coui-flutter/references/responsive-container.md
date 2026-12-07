# ResponsiveContainer

Centred, max-width layout wrapper

- Package: `coui_flutter`
- Group: Layout
- Documentation: https://coui.cocode.im/components/responsive-container
- Related: [Basic](basic.md), [Hidden](hidden.md), [Breakpoint](breakpoint.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ResponsiveContainerDefaultExample extends StatelessWidget {
  const ResponsiveContainerDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return ResponsiveContainer(
      maxWidth: CoreResponsiveContainerMaxWidth.sm,
      child: Card(
        cardStyle: const CoreCardStyle(
          padding: CoreEdgeInsets.all(CoreSpace.space16),
        ),
        child: DefaultTextStyle.merge(
          style: theme.typography.bodyMedium.toValue(theme: theme).copyWith(color: cs.onSurface.toValue()),
          child: const Text(
            '이 내용은 가운데에 놓이고 "sm" 브레이크포인트(640 px)에서 '
            '폭이 멈춰요. 미리보기 크기를 바꿔도 컨테이너는 좌우 여백을 '
            '같게 둔 채 최대 폭 안에 머물러요.',
          ),
        ),
      ),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ResponsiveContainerChainExample extends StatelessWidget {
  const ResponsiveContainerChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return ResponsiveContainer(
      child: Card(
        cardStyle: const CoreCardStyle(
          padding: CoreEdgeInsets.all(CoreSpace.space16),
        ),
        child: DefaultTextStyle.merge(
          style: theme.typography.bodyMedium.toValue(theme: theme).copyWith(color: cs.onSurface.toValue()),
          child: const Text(
            '이 내용은 가운데에 놓이고 "sm" 브레이크포인트(640 px)에서 '
            '폭이 멈춰요. 미리보기 크기를 바꿔도 컨테이너는 좌우 여백을 '
            '같게 둔 채 최대 폭 안에 머물러요.',
          ),
        ),
      ),
    ).withStyle(
      const CoreResponsiveContainerStyle(
        maxWidth: CoreResponsiveContainerMaxWidth.sm,
        centered: true,
        horizontalPadding: CoreEdgeInsets.symmetric(
          horizontal: CoreSpace.space24,
        ),
      ),
    );
  }
}
```

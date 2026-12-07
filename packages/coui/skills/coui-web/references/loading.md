# Loading

Loading spinner

- Package: `coui_web`
- Group: Display
- Documentation: https://coui.cocode.im/components/loading
- Related: [LoadingRegion](loading-region.md), [Skeleton](skeleton.md), [Progress](progress.md), [EmptyState](empty-state.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class LoadingDefaultExample extends StatelessComponent {
  const LoadingDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Loading();
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class LoadingChainExample extends StatelessComponent {
  const LoadingChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Loading().withStyle(
      const CoreLoadingStyle(
        color: CoreColor.token(CoreColors.tertiary),
        trackColor: CoreColor.token(CoreColors.surfaceContainerHighest),
        size: CoreSize.size48,
        strokeWidth: CoreStrokeWidth.stroke4,
      ),
    );
  }
}
```

### `dots`

```dart
import 'package:coui_web/coui_web.dart';

class LoadingDotsExample extends StatelessComponent {
  const LoadingDotsExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Loading(variant: CoreLoadingVariant.dots);
  }
}
```

### `bar`

```dart
import 'package:coui_web/coui_web.dart';

class LoadingBarExample extends StatelessComponent {
  const LoadingBarExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Loading(variant: CoreLoadingVariant.bar);
  }
}
```

### `pulse`

```dart
import 'package:coui_web/coui_web.dart';

class LoadingPulseExample extends StatelessComponent {
  const LoadingPulseExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Loading(variant: CoreLoadingVariant.pulse);
  }
}
```

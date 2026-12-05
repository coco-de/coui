# Loading

Loading spinner

- Package: `coui_flutter`
- Group: Display
- Documentation: https://coui.cocode.im/components/loading
- Related: [LoadingRegion](loading-region.md), [Skeleton](skeleton.md), [Progress](progress.md), [EmptyState](empty-state.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class LoadingDefaultExample extends StatelessWidget {
  const LoadingDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Loading();
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class LoadingChainExample extends StatelessWidget {
  const LoadingChainExample({super.key});

  @override
  Widget build(BuildContext context) {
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
import 'package:coui_flutter/coui_flutter.dart';

class LoadingDotsExample extends StatelessWidget {
  const LoadingDotsExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Loading(variant: CoreLoadingVariant.dots);
  }
}
```

### `bar`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class LoadingBarExample extends StatelessWidget {
  const LoadingBarExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Loading(variant: CoreLoadingVariant.bar);
  }
}
```

### `pulse`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class LoadingPulseExample extends StatelessWidget {
  const LoadingPulseExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Loading(variant: CoreLoadingVariant.pulse);
  }
}
```

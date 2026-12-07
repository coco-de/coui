# Mask

Clip content to a shape

- Package: `coui_flutter`
- Group: Layout
- Documentation: https://coui.cocode.im/components/mask
- Related: [Avatar](avatar.md), [Card](card.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MaskDefaultExample extends StatelessWidget {
  const MaskDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space64,
      height: CoreSpace.space64,
      child: Mask(
        child: Container(color: Theme.of(context).colorScheme.primary.toValue()),
      ),
    );
  }
}
```

### `circle`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MaskCircleExample extends StatelessWidget {
  const MaskCircleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space64,
      height: CoreSpace.space64,
      child: Mask(
        shape: .circle,
        child: Container(color: Theme.of(context).colorScheme.primary.toValue()),
      ),
    );
  }
}
```

### `heart`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MaskHeartExample extends StatelessWidget {
  const MaskHeartExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space64,
      height: CoreSpace.space64,
      child: Mask(
        shape: .heart,
        child: Container(color: Theme.of(context).colorScheme.primary.toValue()),
      ),
    );
  }
}
```

### `hexagon`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MaskHexagonExample extends StatelessWidget {
  const MaskHexagonExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space64,
      height: CoreSpace.space64,
      child: Mask(
        shape: .hexagon,
        child: Container(color: Theme.of(context).colorScheme.primary.toValue()),
      ),
    );
  }
}
```

### `star`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MaskStarExample extends StatelessWidget {
  const MaskStarExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space64,
      height: CoreSpace.space64,
      child: Mask(
        shape: .star,
        child: Container(color: Theme.of(context).colorScheme.primary.toValue()),
      ),
    );
  }
}
```

### `triangle`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class MaskTriangleExample extends StatelessWidget {
  const MaskTriangleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreSpace.space64,
      height: CoreSpace.space64,
      child: Mask(
        shape: .triangle,
        child: Container(color: Theme.of(context).colorScheme.primary.toValue()),
      ),
    );
  }
}
```

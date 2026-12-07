# DotIndicator

Dot indicator

- Package: `coui_flutter`
- Group: Display
- Documentation: https://coui.cocode.im/components/dot-indicator
- Related: [Carousel](carousel.md), [Pagination](pagination.md), [Steps](steps.md), [Progress](progress.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DotIndicatorDefaultExample extends StatefulWidget {
  const DotIndicatorDefaultExample({super.key});

  @override
  State<DotIndicatorDefaultExample> createState() => _DotIndicatorDefaultExampleState();
}

class _DotIndicatorDefaultExampleState extends State<DotIndicatorDefaultExample> {
  int _index = 2;

  @override
  Widget build(BuildContext context) {
    return DotIndicator(
      index: _index,
      length: 5,
      onChanged: (v) => setState(() => _index = v),
    );
  }
}
```

### `vertical`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DotIndicatorVerticalExample extends StatefulWidget {
  const DotIndicatorVerticalExample({super.key});

  @override
  State<DotIndicatorVerticalExample> createState() => _DotIndicatorVerticalExampleState();
}

class _DotIndicatorVerticalExampleState extends State<DotIndicatorVerticalExample> {
  int _index = 2;

  @override
  Widget build(BuildContext context) {
    return DotIndicator(
      index: _index,
      length: 3,
      direction: CoreAxis.vertical,
      onChanged: (v) => setState(() => _index = v),
    );
  }
}
```

### `passive`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DotIndicatorPassiveExample extends StatelessWidget {
  const DotIndicatorPassiveExample({super.key});

  @override
  Widget build(BuildContext context) => const DotIndicator(index: 1, length: 3);
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DotIndicatorChainExample extends StatefulWidget {
  const DotIndicatorChainExample({super.key});

  @override
  State<DotIndicatorChainExample> createState() => _DotIndicatorChainExampleState();
}

class _DotIndicatorChainExampleState extends State<DotIndicatorChainExample> {
  int _index = 2;

  @override
  Widget build(BuildContext context) {
    return DotIndicator(
          index: _index,
          length: 5,
          onChanged: (v) => setState(() => _index = v),
        )
        .withStyle(
          const CoreDotIndicatorStyle(
            activeColor: CoreColor.token(CoreColors.tertiary),
            dotSize: CoreSpace.space16,
            spacing: CoreSpace.space12,
          ),
        )
        .radius16;
  }
}
```

# Clickable examples for Flutter

Interaction wrapper

- Package: `coui_flutter`
- Class: `Clickable`
- Documentation: https://coui.cocode.im/components/clickable

Each example is the code of a preview on the documentation page, with the imports of its file.

## Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ClickableDefaultExample extends StatelessWidget {
  const ClickableDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Clickable(
      onPressed: () {},
      child: Card(child: Text('클릭 가능한 영역').bodyMedium),
    );
  }
}
```

## `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ClickableChainExample extends StatelessWidget {
  const ClickableChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Clickable(
          onPressed: () {},
          child: Card(child: Text('클릭 가능한 영역').bodyMedium),
        )
        .withStyle(
          const CoreClickableStyle(
            disabledOpacity: CoreOpacity.opacity30,
            duration: Duration(milliseconds: CoreDuration.fast),
            pressDuration: Duration(milliseconds: CoreDuration.instant),
          ),
        )
        .radius16;
  }
}
```

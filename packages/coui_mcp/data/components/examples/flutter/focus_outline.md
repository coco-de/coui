# FocusOutline examples for Flutter

Focus ring around a control

- Package: `coui_flutter`
- Class: `FocusOutline`
- Documentation: https://coui.cocode.im/components/focus-outline

Each example is the code of a preview on the documentation page, with the imports of its file.

## Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class FocusOutlineDefaultExample extends StatelessWidget {
  const FocusOutlineDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FocusOutline(
      focused: true,
      child: Card(child: Text('포커스된 요소').bodyMedium),
    );
  }
}
```

## `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class FocusOutlineChainExample extends StatelessWidget {
  const FocusOutlineChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FocusOutline(
          focused: true,
          child: Card(child: Text('포커스된 요소').bodyMedium),
        )
        .withStyle(
          const CoreFocusOutlineStyle(
            borderColor: CoreColor.token(CoreColors.tertiary),
            borderWidth: CoreStrokeWidth.stroke3,
            duration: Duration(milliseconds: CoreDuration.fast),
          ),
        )
        .radius16;
  }
}
```

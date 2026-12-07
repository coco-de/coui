# Countdown examples for Flutter

Count down timer

- Package: `coui_flutter`
- Class: `Countdown`
- Documentation: https://coui.cocode.im/components/countdown

Each example is the code of a preview on the documentation page, with the imports of its file.

## Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CountdownDefaultExample extends StatefulWidget {
  const CountdownDefaultExample({super.key});

  @override
  State<CountdownDefaultExample> createState() => _CountdownDefaultExampleState();
}

class _CountdownDefaultExampleState extends State<CountdownDefaultExample> {
  @override
  Widget build(BuildContext context) {
    return const Countdown(value: 42);
  }
}
```

## `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CountdownChainExample extends StatefulWidget {
  const CountdownChainExample({super.key});

  @override
  State<CountdownChainExample> createState() => _CountdownChainExampleState();
}

class _CountdownChainExampleState extends State<CountdownChainExample> {
  @override
  Widget build(BuildContext context) {
    return const Countdown(value: 42).withStyle(
      const CoreCountdownStyle(
        fontSize: CoreFontSize.s48,
        color: CoreColor.token(CoreColors.primary),
        animationDuration: Duration(milliseconds: CoreDuration.moderate),
      ),
    );
  }
}
```

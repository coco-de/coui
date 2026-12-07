# NumberTicker examples for Flutter

Animated number

- Package: `coui_flutter`
- Class: `NumberTicker`
- Documentation: https://coui.cocode.im/components/number-ticker

Each example is the code of a preview on the documentation page, with the imports of its file.

## Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class NumberTickerDefaultExample extends StatefulWidget {
  const NumberTickerDefaultExample({super.key});

  @override
  State<NumberTickerDefaultExample> createState() => _NumberTickerDefaultExampleState();
}

class _NumberTickerDefaultExampleState extends State<NumberTickerDefaultExample> {
  @override
  Widget build(BuildContext context) {
    return NumberTicker(
      value: 1234,
      initialValue: 0,
    );
  }
}
```

## `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class NumberTickerChainExample extends StatefulWidget {
  const NumberTickerChainExample({super.key});

  @override
  State<NumberTickerChainExample> createState() => _NumberTickerChainExampleState();
}

class _NumberTickerChainExampleState extends State<NumberTickerChainExample> {
  @override
  Widget build(BuildContext context) {
    return NumberTicker(
      value: 1234,
      initialValue: 0,
    ).withStyle(
      const CoreNumberTickerStyle(
        duration: Duration(milliseconds: CoreDuration.slow),
        textStyle: CoreTextStyle.token(
          CoreTextStyles.headlineSmall,
          color: CoreColor.token(CoreColors.primary),
        ),
      ),
    );
  }
}
```

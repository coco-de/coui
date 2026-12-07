# Kbd

Keyboard key

- Package: `coui_flutter`
- Group: Display
- Documentation: https://coui.cocode.im/components/kbd
- Related: [CodeSnippet](code-snippet.md), [Command](command.md), [Tooltip](tooltip.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class KbdDefaultExample extends StatelessWidget {
  const KbdDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Kbd(keys: ['Ctrl', 'C']);
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class KbdChainExample extends StatelessWidget {
  const KbdChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Kbd(keys: ['Ctrl', 'C']).withStyle(
      const CoreKbdStyle(
        keyRadius: CoreBorderRadius.all(CoreRadius.radius9999),
        keyBackgroundColor: CoreColor.token(CoreColors.primaryContainer),
        keyBorderColor: CoreColor.token(CoreColors.primary),
        keyBorderWidth: CoreStrokeWidth.stroke2,
        keyPadding: CoreEdgeInsets.symmetric(
          horizontal: CoreSpace.space12,
          vertical: CoreSpace.space6,
        ),
        keyTextStyle: CoreTextStyle.token(
          CoreTextStyles.labelMedium,
          color: CoreColor.token(CoreColors.onPrimaryContainer),
        ),
      ),
    );
  }
}
```

### `combo`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class KbdComboExample extends StatelessWidget {
  const KbdComboExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Kbd(keys: ['Ctrl', 'Shift', 'P']);
  }
}
```

### `single`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class KbdSingleExample extends StatelessWidget {
  const KbdSingleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Kbd(keys: ['Esc']);
  }
}
```

### `four`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class KbdFourExample extends StatelessWidget {
  const KbdFourExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Kbd(keys: ['⌃', '⇧', '⌘', '4']);
  }
}
```

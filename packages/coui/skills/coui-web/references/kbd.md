# Kbd

Keyboard key

- Package: `coui_web`
- Group: Display
- Documentation: https://coui.cocode.im/components/kbd
- Related: [CodeSnippet](code-snippet.md), [Command](command.md), [Tooltip](tooltip.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class KbdDefaultExample extends StatelessComponent {
  const KbdDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Kbd(keys: ['Ctrl', 'C']);
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class KbdChainExample extends StatelessComponent {
  const KbdChainExample({super.key});

  @override
  Component build(BuildContext context) {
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
import 'package:coui_web/coui_web.dart';

class KbdComboExample extends StatelessComponent {
  const KbdComboExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Kbd(keys: ['Ctrl', 'Shift', 'P']);
  }
}
```

### `single`

```dart
import 'package:coui_web/coui_web.dart';

class KbdSingleExample extends StatelessComponent {
  const KbdSingleExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Kbd(keys: ['Esc']);
  }
}
```

### `four`

```dart
import 'package:coui_web/coui_web.dart';

class KbdFourExample extends StatelessComponent {
  const KbdFourExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Kbd(keys: ['⌃', '⇧', '⌘', '4']);
  }
}
```

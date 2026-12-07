# Selectable Text

User-selectable text

- Package: `coui_flutter`
- Group: Text
- Documentation: https://coui.cocode.im/components/selectable-text
- Related: [Text](text.md), [CodeSnippet](code-snippet.md), [Link](link.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class SelectableTextDefaultExample extends StatelessWidget {
  const SelectableTextDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const SelectableText('이 글자는 선택해서 복사할 수 있어요.');
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class SelectableTextChainExample extends StatelessWidget {
  const SelectableTextChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const SelectableText(
      '이 글자는 선택해서 복사할 수 있어요.',
    ).withStyle(
      const CoreSelectableTextStyle(
        textStyle: CoreTextStyle.token(
          CoreTextStyles.bodyLarge,
          color: CoreColor.token(CoreColors.primary),
        ),
        cursorColor: CoreColor.token(CoreColors.primary),
        cursorWidth: CoreStrokeWidth.stroke3,
        cursorRadius: CoreBorderRadius.all(CoreRadius.radius4),
        selectionColor: CoreColor.token(
          CoreColors.primary,
          opacity: CoreOpacity.opacity25,
        ),
      ),
    );
  }
}
```

### `styled`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class SelectableTextStyledExample extends StatelessWidget {
  const SelectableTextStyledExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const SelectableText(
      '스타일을 바꾼 선택 가능한 글자예요.',
      selectableTextStyle: CoreSelectableTextStyle(
        textStyle: CoreTextStyle(
          fontSize: CoreFontSize.s18,
          fontWeight: CoreFontWeight.semiBold,
        ),
      ),
    );
  }
}
```

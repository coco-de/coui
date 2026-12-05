# OptionList

Option list — OptionItems stacked in one column

- Package: `coui_flutter`
- Group: Form
- Documentation: https://coui.cocode.im/components/option-list
- Related: [OptionItem](option-item.md), [Menu](menu.md), [Select](select.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class OptionListDefaultExample extends StatelessWidget {
  const OptionListDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return OptionList(
      children: [
        OptionItem(
          label: const Text('최신순'),
          selected: true,
          onPressed: () {},
        ),
        OptionItem(
          label: const Text('인기순'),
          onPressed: () {},
        ),
        OptionItem(
          label: const Text('낮은 가격순'),
          onPressed: () {},
        ),
      ],
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class OptionListChainExample extends StatelessWidget {
  const OptionListChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    // withStyle full-control — a small gap between the rows.
    return OptionList(
      children: [
        OptionItem(
          label: const Text('최신순'),
          selected: true,
          onPressed: () {},
        ),
        OptionItem(
          label: const Text('인기순'),
          onPressed: () {},
        ),
        OptionItem(
          label: const Text('낮은 가격순'),
          onPressed: () {},
        ),
      ],
    ).withStyle(
      const CoreOptionListStyle(spacing: CoreSpace.space4),
    );
  }
}
```

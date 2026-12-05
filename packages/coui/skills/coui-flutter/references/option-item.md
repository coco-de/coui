# OptionItem

One choosable row of a list of options — a check for single, a checkbox for multiple

- Package: `coui_flutter`
- Group: Form
- Documentation: https://coui.cocode.im/components/option-item
- Related: [OptionList](option-list.md), [Checkbox](checkbox.md), [MenuItem](menu-item.md), [Select](select.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class OptionItemDefaultExample extends StatelessWidget {
  const OptionItemDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return OptionItem(
      label: const Text('최신순'),
      selected: true,
      onPressed: () {},
    );
  }
}
```

### `multiple`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class OptionItemMultipleExample extends StatelessWidget {
  const OptionItemMultipleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return OptionItem(
      selection: .multiple,
      label: const Text('무료 배송'),
      description: const Text('3만원 이상 주문'),
      selected: true,
      onPressed: () {},
    );
  }
}
```

### `disabled`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class OptionItemDisabledExample extends StatelessWidget {
  const OptionItemDisabledExample({super.key});

  @override
  Widget build(BuildContext context) {
    return OptionItem(
      label: const Text('품절된 옵션'),
      description: const Text('재고가 없어요'),
      enabled: false,
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class OptionItemChainExample extends StatelessWidget {
  const OptionItemChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    // withStyle full-control — a roomier row on the same label.
    return OptionItem(
      label: const Text('최신순'),
      selected: true,
      onPressed: () {},
    ).withStyle(
      const CoreOptionItemStyle(
        padding: CoreEdgeInsets.symmetric(
          horizontal: CoreSpace.space20,
          vertical: CoreSpace.space12,
        ),
      ),
    );
  }
}
```

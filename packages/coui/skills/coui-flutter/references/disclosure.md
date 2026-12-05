# Disclosure

Native <details> section that opens without JavaScript

- Package: `coui_flutter`
- Group: Layout
- Documentation: https://coui.cocode.im/components/disclosure
- Related: [Collapsible](collapsible.md), [Accordion](accordion.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DisclosureDefaultExample extends StatelessWidget {
  const DisclosureDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Disclosure(
      title: 'CoUI는 무엇인가요?',
      open: true,
      content: Text(
        'Flutter와 웹에서 똑같이 보이는 디자인 시스템이에요.',
      ),
    );
  }
}
```

### `group`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DisclosureGroupExample extends StatelessWidget {
  const DisclosureGroupExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const DisclosureGroup(
      items: [
        Disclosure(
          title: 'JavaScript 없이도 동작하나요?',
          open: true,
          content: Text(
            '웹에서는 <details>로 그려서 브라우저가 열어 줘요.',
          ),
        ),
        Disclosure(
          title: '하나를 열면 나머지가 닫히나요?',
          content: Text('아니요. 그렇게 하려면 Accordion을 쓰세요.'),
        ),
        Disclosure(
          title: '머리글에 글자 말고 다른 것도 넣을 수 있나요?',
          content: Text('네. title 대신 trigger 위젯을 넘기면 돼요.'),
        ),
      ],
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class DisclosureChainExample extends StatelessWidget {
  const DisclosureChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Disclosure(
      title: 'CoUI는 무엇인가요?',
      open: true,
      content: Text(
        'Flutter와 웹에서 똑같이 보이는 디자인 시스템이에요.',
      ),
    ).withStyle(
      const CoreDisclosureStyle(
        contentInset: CoreEdgeInsets.all(CoreSpace.space24),
        triggerTextStyle: CoreTextStyle.token(
          CoreTextStyles.titleSmall,
          color: CoreColor.token(CoreColors.primary),
        ),
        iconLabelGapStyle: CoreGapStyle(size: CoreSpace.space12),
        iconStyle: CoreIconStyle(
          size: CoreSize.size20,
          color: CoreColor.token(CoreColors.primary),
        ),
      ),
    );
  }
}
```

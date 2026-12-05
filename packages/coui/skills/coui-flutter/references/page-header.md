# PageHeader

Page head — eyebrow, title and actions

- Package: `coui_flutter`
- Group: Layout
- Documentation: https://coui.cocode.im/components/page-header
- Related: [PanelHeader](panel-header.md), [AppBar](app-bar.md), [Button](button.md), [Scaffold](scaffold.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class PageHeaderDefaultExample extends StatelessWidget {
  const PageHeaderDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return PageHeader(
      eyebrow: const Text('워크스페이스'),
      title: const Text('설정'),
      description: const Text('멤버, 결제, 연동을 관리해요.'),
      actions: [
        Button(
          variant: .secondary,
          onPressed: () {},
          child: const Text('취소'),
        ),
        Button(onPressed: () {}, child: const Text('변경 사항 저장')),
      ],
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class PageHeaderChainExample extends StatelessWidget {
  const PageHeaderChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return PageHeader(
      eyebrow: const Text('워크스페이스'),
      title: const Text('설정'),
      actions: [Button(onPressed: () {}, child: const Text('변경 사항 저장'))],
    ).withStyle(
      const CorePageHeaderStyle(
        titleTextStyle: CoreTextStyle.token(CoreTextStyles.headlineSmall),
        textSpacing: CoreSpace.space8,
      ),
    );
  }
}
```

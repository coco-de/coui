# CommandSearch

Command palette trigger

- Package: `coui_flutter`
- Group: Control
- Documentation: https://coui.cocode.im/components/command-search
- Related: [Command](command.md), [Kbd](kbd.md), [AppBar](app-bar.md), [NavigationBar](navigation-bar.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CommandSearchDefaultExample extends StatelessWidget {
  const CommandSearchDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    // 트리거는 자기 폭을 정하지 않는다 — 앱 바의 가운데 칸 같은 부모가
    // 정한다. 프리뷰에서는 폭 상한(`layout320`)을 부모가 대신 준다.
    return SizedBox(
      width: CoreLayout.layout320,
      child: CommandSearch(
        shortcut: const Kbd(keys: ['⌘K']),
        onPressed: () {},
      ),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CommandSearchChainExample extends StatelessWidget {
  const CommandSearchChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreLayout.layout320,
      child:
          CommandSearch(
            hint: '문서 검색',
            shortcut: const Kbd(keys: ['⌘K']),
            onPressed: () {},
          ).withStyle(
            const CoreCommandSearchStyle(
              backgroundColor: CoreColor.token(
                CoreColors.surfaceContainerHigh,
              ),
              contentGapStyle: CoreGapStyle(size: CoreSpace.space12),
            ),
          ),
    );
  }
}
```

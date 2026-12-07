# Popup

Floating panel container

- Package: `coui_flutter`
- Group: Infra
- Documentation: https://coui.cocode.im/components/popup
- Related: [Popover](popover.md), [DropdownMenu](dropdown-menu.md), [Menu](menu.md), [Tooltip](tooltip.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class PopupDefaultExample extends StatelessWidget {
  const PopupDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Popup(
      children: [
        Padding(
          padding: const CoreEdgeInsets.symmetric(
            horizontal: CoreSpace.space8,
            vertical: CoreSpace.space4,
          ).toValue(geometry: Theme.of(context).geometry),
          child: Text('프로필').bodyMedium,
        ),
        Padding(
          padding: const CoreEdgeInsets.symmetric(
            horizontal: CoreSpace.space8,
            vertical: CoreSpace.space4,
          ).toValue(geometry: Theme.of(context).geometry),
          child: Text('설정').bodyMedium,
        ),
        Padding(
          padding: const CoreEdgeInsets.symmetric(
            horizontal: CoreSpace.space8,
            vertical: CoreSpace.space4,
          ).toValue(geometry: Theme.of(context).geometry),
          child: Text('로그아웃').bodyMedium,
        ),
      ],
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class PopupChainExample extends StatelessWidget {
  const PopupChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        Popup(
          children: [
            Padding(
              padding: const CoreEdgeInsets.symmetric(
                horizontal: CoreSpace.space8,
                vertical: CoreSpace.space4,
              ).toValue(geometry: Theme.of(context).geometry),
              child: Text('프로필').bodyMedium,
            ),
            Padding(
              padding: const CoreEdgeInsets.symmetric(
                horizontal: CoreSpace.space8,
                vertical: CoreSpace.space4,
              ).toValue(geometry: Theme.of(context).geometry),
              child: Text('설정').bodyMedium,
            ),
            Padding(
              padding: const CoreEdgeInsets.symmetric(
                horizontal: CoreSpace.space8,
                vertical: CoreSpace.space4,
              ).toValue(geometry: Theme.of(context).geometry),
              child: Text('로그아웃').bodyMedium,
            ),
          ],
        ).radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(padding)까지 한 번에.
        Popup(
          children: [
            Padding(
              padding: const CoreEdgeInsets.symmetric(
                horizontal: CoreSpace.space8,
                vertical: CoreSpace.space4,
              ).toValue(geometry: Theme.of(context).geometry),
              child: Text('프로필').bodyMedium,
            ),
            Padding(
              padding: const CoreEdgeInsets.symmetric(
                horizontal: CoreSpace.space8,
                vertical: CoreSpace.space4,
              ).toValue(geometry: Theme.of(context).geometry),
              child: Text('설정').bodyMedium,
            ),
            Padding(
              padding: const CoreEdgeInsets.symmetric(
                horizontal: CoreSpace.space8,
                vertical: CoreSpace.space4,
              ).toValue(geometry: Theme.of(context).geometry),
              child: Text('로그아웃').bodyMedium,
            ),
          ],
        ).withStyle(
          const CorePopupStyle(
            backgroundColor: CoreColor.token(CoreColors.tertiary),
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            padding: CoreEdgeInsets.symmetric(
              horizontal: CoreSpace.space24,
              vertical: CoreSpace.space8,
            ),
          ),
        ),
      ],
    );
  }
}
```

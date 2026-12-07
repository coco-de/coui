# Toast

Notification toast

- Package: `coui_web`
- Group: Overlay
- Documentation: https://coui.cocode.im/components/toast
- Related: [Alert](alert.md), [Banner](banner.md), [Dialog](dialog.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class ToastDefaultExample extends StatelessComponent {
  const ToastDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return Toast(
      message: '저장했어요',
      description: '변경 사항을 저장했어요.',
      onDismiss: () {},
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

class ToastChainExample extends StatelessComponent {
  const ToastChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return Toast(
      message: '저장했어요',
      description: '변경 사항을 저장했어요.',
      onDismiss: () {},
    ).withStyle(
      const CoreToastStyle(
        panelBorderRadius: CoreBorderRadius.all(CoreRadius.radius4),
        panelBorderColor: CoreColor.token(CoreColors.primary),
        panelBorderWidth: CoreStrokeWidth.stroke2,
        panelPaddingWithDismiss: CoreEdgeInsets.directional(
          start: CoreSpace.space16,
          top: CoreSpace.space16,
          end: CoreSpace.space48,
          bottom: CoreSpace.space16,
        ),
        messageDescriptionGapStyle: CoreGapStyle(size: CoreSpace.space8),
      ),
    );
  }
}
```

### `destructive`

```dart
import 'package:coui_web/coui_web.dart';

class ToastDestructiveExample extends StatelessComponent {
  const ToastDestructiveExample({super.key});

  @override
  Component build(BuildContext context) {
    return Toast(
      message: '저장하지 못했어요',
      description: '문제가 생겼어요. 다시 시도해 주세요.',
      variant: CoreToastVariant.destructive,
      onDismiss: () {},
    );
  }
}
```

### `no-icon`

```dart
import 'package:coui_web/coui_web.dart';

class ToastNoIconExample extends StatelessComponent {
  const ToastNoIconExample({super.key});

  @override
  Component build(BuildContext context) {
    return Toast(
      message: '저장했어요',
      description: '변경 사항을 저장했어요.',
      variant: CoreToastVariant.success,
      showIcon: false,
      onDismiss: () {},
    );
  }
}
```

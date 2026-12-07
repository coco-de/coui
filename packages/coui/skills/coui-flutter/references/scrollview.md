# ScrollViewInterceptor

Desktop scroll interception

- Package: `coui_flutter`
- Group: Infra
- Documentation: https://coui.cocode.im/components/scrollview
- Related: [ScrollArea](scroll-area.md), [Scrollbar](scrollbar.md), [ScrollableClient](scrollable-client.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ScrollViewInterceptorDefaultExample extends StatelessWidget {
  const ScrollViewInterceptorDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: ScrollViewInterceptor(
        child: ScrollArea(
          scrollAreaStyle: const CoreScrollAreaStyle(maxHeight: 160),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Theme.of(context).geometry.space(CoreSpace.space8),
            children: [
              for (var i = 1; i <= 20; i += 1) Text('항목 $i').bodyMedium,
            ],
          ),
        ),
      ),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ScrollViewInterceptorChainExample extends StatelessWidget {
  const ScrollViewInterceptorChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child:
          ScrollViewInterceptor(
            child: ScrollArea(
              scrollAreaStyle: const CoreScrollAreaStyle(maxHeight: 160),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Theme.of(context).geometry.space(CoreSpace.space8),
                children: [
                  for (var i = 1; i <= 20; i += 1) Text('항목 $i').bodyMedium,
                ],
              ),
            ),
          ).withStyle(
            const CoreScrollViewInterceptorStyle(
              dragSpeed: 0.05,
              maxScrollSpeed: 24,
            ),
          ),
    );
  }
}
```

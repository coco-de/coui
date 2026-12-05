# MediaQuery

Responsive visibility by breakpoint

- Package: `coui_web`
- Group: Layout
- Documentation: https://coui.cocode.im/components/media-query
- Related: [Breakpoint](breakpoint.md), [StageContainer](stage-container.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class MediaQueryDefaultExample extends StatelessComponent {
  const MediaQueryDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    return MediaQueryVisibility(
      minBreakpoint: .md,
      alternateChild: div(
        classes:
            'w-full p-${CoreSpace.scale.space12} '
            'bg-${cs.surfaceContainer} text-${cs.onSurface}',
        [Text('md 미만에서 보여요')],
      ),
      child: div(
        classes:
            'w-full p-${CoreSpace.scale.space12} '
            'bg-${cs.primaryContainer} text-${cs.onPrimaryContainer}',
        [Text('md 이상에서 보여요')],
      ),
    );
  }
}
```

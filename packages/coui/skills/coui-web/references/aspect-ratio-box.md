# AspectRatioBox

Fixed width:height container

- Package: `coui_web`
- Group: Display
- Documentation: https://coui.cocode.im/components/aspect-ratio-box
- Related: [Card](card.md), [ResponsiveContainer](responsive-container.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class AspectRatioBoxDefaultExample extends StatelessComponent {
  const AspectRatioBoxDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      styles: Styles(raw: {'width': '280px', 'max-width': '100%'}),
      [
        AspectRatioBox(
          ratio: 16 / 9,
          child: Card(
            child: div(
              classes: 'flex items-center justify-center w-full h-full',
              [Text('16 : 9').titleMedium],
            ),
          ),
        ),
      ],
    );
  }
}
```

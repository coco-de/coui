# AspectRatioBox

Fixed width:height container

- Package: `coui_flutter`
- Group: Display
- Documentation: https://coui.cocode.im/components/aspect-ratio-box
- Related: [Card](card.md), [ResponsiveContainer](responsive-container.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class AspectRatioBoxDefaultExample extends StatelessWidget {
  const AspectRatioBoxDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: AspectRatioBox(
        ratio: 16 / 9,
        child: Card(
          child: Center(child: Text('16 : 9').titleMedium),
        ),
      ),
    );
  }
}
```

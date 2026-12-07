# LoadingRegion

Announces loading once for an area

- Package: `coui_web`
- Group: Display
- Documentation: https://coui.cocode.im/components/loading-region
- Related: [Skeleton](skeleton.md), [Loading](loading.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class LoadingRegionDefaultExample extends StatefulComponent {
  const LoadingRegionDefaultExample({super.key});

  @override
  State<LoadingRegionDefaultExample> createState() => _LoadingRegionDefaultExampleState();
}

class _LoadingRegionDefaultExampleState extends State<LoadingRegionDefaultExample> {
  @override
  Component build(BuildContext context) {
    return LoadingRegion(
      semanticLabel: '주문 목록을 불러오는 중',
      child: div(classes: 'flex flex-col gap-${CoreSpace.scale.space8}', [
        Skeleton(width: '200px', height: '20px'),
        Skeleton(width: '150px', height: '20px'),
        Skeleton(width: '180px', height: '20px'),
      ]),
    );
  }
}
```

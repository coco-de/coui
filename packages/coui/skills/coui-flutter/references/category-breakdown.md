# CategoryBreakdown

Category share — bars or donut

- Package: `coui_flutter`
- Group: Display
- Documentation: https://coui.cocode.im/components/category-breakdown
- Related: [TrendChart](trend-chart.md), [Progress](progress.md), [Stat](stat.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CategoryBreakdownDefaultExample extends StatelessWidget {
  const CategoryBreakdownDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoryBreakdown(
      semanticLabel: '문의 유형별 분포',
      items: const [
        CoreCategoryBreakdownItem(label: '결제 문의', value: 128, valueLabel: '128건'),
        CoreCategoryBreakdownItem(label: '배송 문의', value: 61, valueLabel: '61건'),
        CoreCategoryBreakdownItem(label: '계정 · 로그인', value: 33, valueLabel: '33건'),
        CoreCategoryBreakdownItem(label: '기타', value: 12, valueLabel: '12건'),
      ],
    );
  }
}
```

### `donut`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CategoryBreakdownDonutExample extends StatelessWidget {
  const CategoryBreakdownDonutExample({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoryBreakdown(
      variant: CoreCategoryBreakdownVariant.donut,
      semanticLabel: '문의 유형별 분포',
      center: const Text('234건').titleMedium.semiBold,
      items: const [
        CoreCategoryBreakdownItem(label: '결제 문의', value: 128, valueLabel: '128건'),
        CoreCategoryBreakdownItem(label: '배송 문의', value: 61, valueLabel: '61건'),
        CoreCategoryBreakdownItem(label: '계정 · 로그인', value: 33, valueLabel: '33건'),
        CoreCategoryBreakdownItem(label: '기타', value: 12, valueLabel: '12건'),
      ],
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class CategoryBreakdownChainExample extends StatelessWidget {
  const CategoryBreakdownChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoryBreakdown(
      semanticLabel: '문의 유형별 분포',
      items: const [
        CoreCategoryBreakdownItem(label: '결제 문의', value: 128, valueLabel: '128건'),
        CoreCategoryBreakdownItem(label: '배송 문의', value: 61, valueLabel: '61건'),
        CoreCategoryBreakdownItem(label: '계정 · 로그인', value: 33, valueLabel: '33건'),
        CoreCategoryBreakdownItem(label: '기타', value: 12, valueLabel: '12건'),
      ],
    ).withStyle(
      const CoreCategoryBreakdownStyle(
        barHeight: CoreSpace.space12,
        rowSpacing: CoreSpace.space16,
      ),
    );
  }
}
```

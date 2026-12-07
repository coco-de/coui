// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `category-breakdown`, by variant.
String categoryBreakdownCode(String? variant) {
  return switch (variant) {
    'donut' => _categoryBreakdownDonutExample,
    'chain' => _categoryBreakdownChainExample,
    _ => _categoryBreakdownDefaultExample,
  };
}

// category_breakdown/category_breakdown_donut_example.dart
const _categoryBreakdownDonutExample = '''
class CategoryBreakdownDonutExample extends StatelessComponent {
  const CategoryBreakdownDonutExample({super.key});

  @override
  Component build(BuildContext context) {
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
}''';

// category_breakdown/category_breakdown_chain_example.dart
const _categoryBreakdownChainExample = '''
class CategoryBreakdownChainExample extends StatelessComponent {
  const CategoryBreakdownChainExample({super.key});

  @override
  Component build(BuildContext context) {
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
}''';

// category_breakdown/category_breakdown_default_example.dart
const _categoryBreakdownDefaultExample = '''
class CategoryBreakdownDefaultExample extends StatelessComponent {
  const CategoryBreakdownDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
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
}''';

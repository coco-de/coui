// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `loading-region`, by variant.
String loadingRegionCode(String? variant) => _loadingRegionDefaultExample;

// loading_region/loading_region_default_example.dart
const _loadingRegionDefaultExample = r'''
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
}''';

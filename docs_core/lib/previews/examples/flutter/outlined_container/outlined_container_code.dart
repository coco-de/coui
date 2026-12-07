// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `outlined-container`, by variant.
String outlinedContainerCode(String? variant) {
  return switch (variant) {
    'chain' => _outlinedContainerChainExample,
    _ => _outlinedContainerDefaultExample,
  };
}

// outlined_container/outlined_container_chain_example.dart
const _outlinedContainerChainExample = '''
class OutlinedContainerChainExample extends StatelessWidget {
  const OutlinedContainerChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        OutlinedContainer(
          containerStyle: const CoreOutlinedContainerStyle(
            padding: CoreEdgeInsets.all(CoreSpace.space16),
          ),
          child: Text('테두리 컨테이너').bodyMedium,
        ).radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(borderWidth)까지 한 번에.
        OutlinedContainer(
          child: Text('직접 지정').bodyMedium,
        ).withStyle(
          const CoreOutlinedContainerStyle(
            borderColor: CoreColor.token(CoreColors.tertiary),
            borderWidth: CoreStrokeWidth.stroke2,
            padding: CoreEdgeInsets.symmetric(
              horizontal: CoreSpace.space24,
              vertical: CoreSpace.space8,
            ),
          ),
        ),
      ],
    );
  }
}''';

// outlined_container/outlined_container_default_example.dart
const _outlinedContainerDefaultExample = '''
class OutlinedContainerDefaultExample extends StatelessWidget {
  const OutlinedContainerDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return OutlinedContainer(
      containerStyle: const CoreOutlinedContainerStyle(
        padding: CoreEdgeInsets.all(CoreSpace.space16),
      ),
      child: Text('테두리 컨테이너').bodyMedium,
    );
  }
}''';

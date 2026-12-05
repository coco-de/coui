// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `step-item`, by variant.
String stepItemCode(String? variant) {
  return switch (variant) {
    'chain' => _stepItemChainExample,
    _ => _stepItemDefaultExample,
  };
}

// step_item/step_item_chain_example.dart
const _stepItemChainExample = '''
class StepItemChainExample extends StatelessWidget {
  const StepItemChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreLayout.layout280,
      child:
          const StepItem(
            title: '테스트 실행',
            status: CoreStepStatus.current,
            trailing: '41초',
          ).withStyle(
            const CoreStepItemStyle(
              padding: CoreEdgeInsets.symmetric(vertical: CoreSpace.space10),
              iconTitleGapStyle: CoreGapStyle(size: CoreSpace.space16),
              titleStyle: CoreTextStyle(
                color: CoreColor.token(CoreColors.primary),
              ),
            ),
          ),
    );
  }
}''';

// step_item/step_item_default_example.dart
const _stepItemDefaultExample = '''
class StepItemDefaultExample extends StatelessWidget {
  const StepItemDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    // 행은 자기 폭을 정하지 않는다 — 호스트가 정한다. 프리뷰에서는
    // 폭 상한(`layout280`)을 부모가 대신 준다.
    return SizedBox(
      width: CoreLayout.layout280,
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: const [
          StepItem(
            title: '의존성 설치',
            status: CoreStepStatus.done,
            trailing: '12초',
          ),
          StepItem(
            title: '테스트 실행',
            status: CoreStepStatus.current,
            trailing: '41초',
          ),
          StepItem(title: '배포', trailing: '대기 중'),
          StepItem(
            title: '린트',
            status: CoreStepStatus.failed,
            trailing: 'exit 1',
          ),
        ],
      ),
    );
  }
}''';

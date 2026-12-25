// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `coach-mark`, by variant.
String coachMarkCode(String? variant) {
  return switch (variant) {
    'spotlight' => _coachMarkSpotlightExample,
    'chain' => _coachMarkChainExample,
    _ => _coachMarkDefaultExample,
  };
}

// coach_mark/coach_mark_spotlight_example.dart
const _coachMarkSpotlightExample = '''
class CoachMarkSpotlightExample extends StatelessWidget {
  const CoachMarkSpotlightExample({super.key});

  // 실제 화면에서는 대상의 RenderBox 에서 잽니다.
  static const _target = Rect.fromLTWH(16, 16, 112, 40);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 352,
      height: 260,
      child: Stacks(
        children: [
          Position(
            left: _target.left,
            top: _target.top,
            width: _target.width,
            height: _target.height,
            child: Button(onPressed: () {}, child: const Text('새로 만들기')),
          ),
          const Position.fill(child: CoachMarkSpotlight(target: _target)),
          Position(
            left: _target.left,
            top: _target.bottom + 8,
            child: CoachMark(
              stepLabel: '1 / 3',
              title: '여기서 시작합니다',
              description: '버튼을 눌러 첫 문서를 만들어 보세요.',
              arrowSide: CoreCoachMarkArrowSide.top,
              arrowOffset: _target.width / 2,
              trailingAction: Button(
                size: CoreComponentSize.sm,
                onPressed: () {},
                child: const Text('다음'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}''';

// coach_mark/coach_mark_chain_example.dart
const _coachMarkChainExample = '''
class CoachMarkChainExample extends StatelessWidget {
  const CoachMarkChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const CoachMark(
          title: '템플릿 고르기',
          description: '비슷한 템플릿에서 시작하면 바꿀 곳만 고치면 됩니다.',
          arrowSide: CoreCoachMarkArrowSide.top,
          arrowOffset: 40,
        )
        .contentPadding(const CoreEdgeInsets.all(CoreSpace.space16))
        .withStyle(
          const CoreCoachMarkStyle(
            panelStyle: CorePopupStyle(
              minWidth: CoreLayout.layout280,
              maxWidth: CoreLayout.layout280,
            ),
            titleStyle: CoreTextStyle(color: CoreColor.primary),
          ),
        );
  }
}''';

// coach_mark/coach_mark_default_example.dart
const _coachMarkDefaultExample = '''
class CoachMarkDefaultExample extends StatelessWidget {
  const CoachMarkDefaultExample({super.key});

  @override
  Widget build(BuildContext context) {
    return CoachMark(
      stepLabel: '1 / 3',
      title: '템플릿 고르기',
      description: '비슷한 템플릿에서 시작하면 바꿀 곳만 고치면 됩니다.',
      arrowSide: CoreCoachMarkArrowSide.top,
      leadingAction: Button(
        variant: CoreButtonVariant.ghost,
        size: CoreComponentSize.sm,
        onPressed: () {},
        child: const Text('건너뛰기'),
      ),
      trailingAction: Button(
        size: CoreComponentSize.sm,
        onPressed: () {},
        child: const Text('다음'),
      ),
      onDismiss: () {},
    );
  }
}''';

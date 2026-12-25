import 'package:coui_flutter/coui_flutter.dart';

/// Default CoachMark example for docs_site Flutter preview.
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
}

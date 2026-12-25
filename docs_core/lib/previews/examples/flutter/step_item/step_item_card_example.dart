import 'package:coui_flutter/coui_flutter.dart';

/// Numbered checklist cards — done, current and still to do.
class StepItemCardExample extends StatelessWidget {
  const StepItemCardExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: CoreLayout.layout320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CoreSpace.space8,
        children: [
          StepItem(
            variant: CoreStepItemVariant.card,
            stepNumber: 1,
            title: '프로젝트 만들기',
            description: '이름과 언어를 정했습니다.',
            status: CoreStepStatus.done,
          ),
          StepItem(
            variant: CoreStepItemVariant.card,
            stepNumber: 2,
            title: '팀원 초대하기',
            description: '초대받은 사람은 바로 의견을 남길 수 있습니다.',
            status: CoreStepStatus.current,
          ),
          StepItem(
            variant: CoreStepItemVariant.card,
            stepNumber: 3,
            title: '첫 배포',
          ),
        ],
      ),
    );
  }
}

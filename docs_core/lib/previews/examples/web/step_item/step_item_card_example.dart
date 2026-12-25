import 'package:coui_web/coui_web.dart';

/// Numbered checklist cards — done, current and still to do.
class StepItemCardExample extends StatelessComponent {
  const StepItemCardExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-space8 w-${CoreLayout.scale.layout320}',
      const [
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
    );
  }
}

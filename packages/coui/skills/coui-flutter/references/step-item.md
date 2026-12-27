# StepItem

One step row — the unit Steps (list) stacks

- Package: `coui_flutter`
- Group: Layout
- Documentation: https://coui.cocode.im/components/step-item
- Related: [Steps](steps.md), [Stepper](stepper.md), [Status](status.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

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
}
```

### `card`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class StepItemCardExample extends StatelessWidget {
  const StepItemCardExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreLayout.layout320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CoreSpace.space8,
        children: [
          const StepItem(
            variant: CoreStepItemVariant.card,
            stepNumber: 1,
            title: '프로젝트 만들기',
            description: '이름과 언어를 정했습니다.',
            status: CoreStepStatus.done,
          ),
          const StepItem(
            variant: CoreStepItemVariant.card,
            stepNumber: 2,
            title: '팀원 초대하기',
            description: '초대받은 사람은 바로 의견을 남길 수 있습니다.',
            status: CoreStepStatus.current,
          ),
          StepItem(
            variant: CoreStepItemVariant.card,
            stepNumber: 3,
            title: '첫 배포 일정을 정하고 팀에 알리기',
            titleWraps: true,
            trailingAction: Button(
              variant: CoreButtonVariant.outline,
              size: CoreComponentSize.sm,
              onPressed: () {},
              child: const Text('하기'),
            ),
          ),
        ],
      ),
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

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
}
```

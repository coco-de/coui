/// Steps 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 플레이그라운드가, 장면은 `<Preview demo="steps/...">` ·
/// `<Card demo>` · `<Anatomy demo>` 가 읽는다. 같은 이름의 Web 파일
/// (`steps_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// 세로 번호 배치는 상자 없이 두어 글의 폭을 갖게 하고, 부모의 폭을 채우는
/// 가로 배치와 목록만 최대 폭을 정한 상자에 담는다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'steps_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _steps;

/// 장면 이름(`steps/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'steps/anatomy': () => const Steps(currentStep: 1, items: page.stepsAnatomyItems),
  'steps/variant-numbered': () => const Steps(currentStep: 2, items: page.stepsSignupItems),
  'steps/variant-list': () => _box(
    const Steps(variant: CoreStepsVariant.list, currentStep: 1, items: page.stepsRunItems),
  ),
  'steps/status': () => const Steps(items: page.stepsStatusItems),
  'steps/status-list': () => _box(
    const Steps(variant: CoreStepsVariant.list, items: page.stepsStatusItems),
  ),
  'steps/mixed-status': () => const Steps(currentStep: 1, items: page.stepsMixedItems),
  'steps/horizontal': () => _box(
    const Steps(currentStep: 1, vertical: false, items: page.stepsCartItems),
    width: page.stepsHorizontalSceneWidth,
  ),
  'steps/narrow': () => _box(
    const Steps(variant: CoreStepsVariant.list, currentStep: 1, items: page.stepsLongItems),
    width: page.stepsCardWidth,
  ),
  'steps/do-failed': () => _box(
    const Steps(variant: CoreStepsVariant.list, currentStep: 1, items: page.stepsFailedItems),
    width: page.stepsCardWidth,
  ),
  'steps/dont-failed': () => _box(
    const Steps(variant: CoreStepsVariant.list, currentStep: 1, items: page.stepsUnmarkedItems),
    width: page.stepsCardWidth,
  ),
  'steps/do-state-text': () => const Steps(currentStep: 1, items: page.stepsStateTextItems),
  'steps/dont-state-text': () => const Steps(currentStep: 1, items: page.stepsStateBareItems),
  'steps/do-horizontal': () => _box(
    const Steps(currentStep: 1, vertical: false, items: page.stepsShortItems),
    width: page.stepsCardWidth,
  ),
  'steps/dont-horizontal': () => _box(
    const Steps(currentStep: 1, vertical: false, items: page.stepsWordyItems),
    width: page.stepsCardWidth,
  ),
  'steps/styled': () => const Steps(currentStep: 2, items: page.stepsCartItems, stepsStyle: page.stepsStyledStyle),
  'steps/related-step-item': () => _box(
    const StepItem(title: '테스트 실행', status: CoreStepStatus.current, trailing: '41초'),
    width: page.stepsRelatedWidth,
  ),
  'steps/related-stepper': () => _box(
    Stepper(
      currentStep: 1,
      onStepChanged: (_) {},
      steps: const [
        CoreStepItem(label: '정보'),
        CoreStepItem(label: '결제'),
        CoreStepItem(label: '확인'),
      ],
    ),
    width: page.stepsRelatedWidth,
  ),
  'steps/related-progress': () => _box(const Progress(value: 0.5), width: page.stepsRelatedWidth),
};

Widget _steps(Map<String, String> props, String? label) {
  final steps = Steps(
    variant: page.stepsPreviewVariant(props),
    currentStep: page.stepsPreviewCurrentStep(props),
    vertical: page.stepsPreviewVertical(props),
    items: page.stepsPreviewItems(props),
  );
  return page.stepsPreviewFillsWidth(props) ? _box(steps) : steps;
}

/// 최대 폭을 정한 상자. 가로 배치와 목록은 받은 폭을 채우므로 넓은 무대에서는
/// [width] 까지만 늘어나고, 좁은 무대에서는 함께 줄어든다.
Widget _box(Widget child, {double width = page.stepsSceneWidth}) => ConstrainedBox(
  constraints: BoxConstraints(maxWidth: width),
  child: child,
);

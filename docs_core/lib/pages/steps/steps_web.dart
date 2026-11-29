/// Steps 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 플레이그라운드가, 장면은 `<Preview demo="steps/...">` ·
/// `<Card demo>` · `<Anatomy demo>` 가 읽는다. 같은 이름의 Flutter 파일
/// (`steps_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// 세로 번호 배치는 상자 없이 두어 글의 폭을 갖게 하고, 부모의 폭을 채우는
/// 가로 배치와 목록만 폭을 정한 상자에 담는다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'steps_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _steps;

/// 장면 이름(`steps/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  // 구조 — 상자에 글보다 넓은 폭을 준다. 상자를 가리키는 번호가 단계의 제목 옆이
  // 아니라 상자 가장자리에 놓이고, 좁은 화면에서는 번호 자리를 남기고 줄어든다.
  'steps/anatomy': () => const Steps(
    currentStep: 1,
    items: page.stepsAnatomyItems,
    css: Styles(raw: {'width': 'min(18rem, calc(100vw - 8rem))'}),
  ),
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

Component _steps(Map<String, String> props, String? label) {
  final steps = Steps(
    variant: page.stepsPreviewVariant(props),
    currentStep: page.stepsPreviewCurrentStep(props),
    vertical: page.stepsPreviewVertical(props),
    items: page.stepsPreviewItems(props),
  );
  return page.stepsPreviewFillsWidth(props) ? _box(steps) : steps;
}

/// 폭을 정한 상자. 무대는 가운데로 모으는 flex 상자라, 폭을 정하지 않으면
/// 부모의 폭을 채우는 모양이 무대 끝까지 늘어나거나 내용 폭으로 줄어든다.
Component _box(Component child, {double width = page.stepsSceneWidth}) => div(
  styles: Styles(raw: {'width': pinnedLengthCss(width), 'max-width': '100%'}),
  [child],
);

/// Stepper 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 플레이그라운드가, 장면은 `<Preview demo="stepper/...">` ·
/// `<Card demo>` · `<Anatomy demo>` 가 읽는다. 같은 이름의 Flutter 파일
/// (`stepper_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'stepper_page.dart' as page;

/// 속성 → Component.
///
/// 단계는 눌러야 바뀌므로 빌더가 현재 단계를 기억한다. 브라우저에서 깨어나는
/// 플레이그라운드에서는 원을 눌러 옮길 수 있다.
WebPropPreviewBuilder? get propPreview =>
    (props, _) => _StepperPreview(props: props);

/// 장면 이름(`stepper/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  // 구조 — 상자에 글보다 넓은 폭을 준다. 상자를 가리키는 번호가 원 옆이 아니라
  // 상자 가장자리에 놓이고, 좁은 화면에서는 번호 자리를 남기고 줄어든다.
  'stepper/anatomy': () => Stepper(
    currentStep: 1,
    orientation: CoreStepperOrientation.vertical,
    onStepChanged: (_) {},
    steps: page.stepperAccountSteps,
    css: const Styles(raw: {'width': 'min(18rem, calc(100vw - 8rem))'}),
  ),
  'stepper/horizontal': () => _box(
    Stepper(currentStep: 1, onStepChanged: (_) {}, steps: page.stepperCheckoutSteps),
  ),
  'stepper/vertical': () => _box(
    Stepper(
      currentStep: 1,
      orientation: CoreStepperOrientation.vertical,
      onStepChanged: (_) {},
      steps: page.stepperDeliverySteps,
    ),
    width: page.stepperVerticalWidth,
  ),
  'stepper/states': () => _box(
    _labelled([
      for (final currentStep in page.stepperStateRows)
        (
          'currentStep: $currentStep',
          Stepper(currentStep: currentStep, onStepChanged: (_) {}, steps: page.stepperShortSteps),
        ),
    ]),
  ),
  'stepper/disabled': () => _box(
    _labelled([
      for (final row in page.stepperDisabledRows)
        (
          row.caption,
          Stepper(
            currentStep: 1,
            enabled: row.enabled,
            onStepChanged: row.navigable ? (_) {} : null,
            steps: page.stepperShortSteps,
          ),
        ),
    ]),
  ),
  'stepper/narrow': () => _box(
    Stepper(currentStep: 1, onStepChanged: (_) {}, steps: page.stepperLongLabelSteps),
    width: page.stepperNarrowWidth,
  ),
  'stepper/do-description': _verticalAccount,
  'stepper/dont-description': () => _box(
    Stepper(currentStep: 1, onStepChanged: (_) {}, steps: page.stepperAccountSteps),
    width: page.stepperNarrowWidth,
  ),
  'stepper/styled': () => _box(
    Stepper(
      currentStep: 1,
      onStepChanged: (_) {},
      steps: page.stepperShortSteps,
      stepperStyle: page.stepperStyledStyle,
    ),
  ),
  'stepper/related-steps': () => const Steps(currentStep: 1, items: page.stepperRelatedSteps),
  'stepper/related-tabs': () => Tabs.labels(
    labels: page.stepperRelatedTabLabels,
    selectedIndex: 0,
    onChanged: (_) {},
  ),
  'stepper/related-progress': () => _box(
    const Progress(value: page.stepperRelatedProgressValue),
    width: CoreSpace.space160,
  ),
};

/// 설명이 있는 세로 가입 단계 — 설명 카드가 쓴다.
Component _verticalAccount() => _box(
  Stepper(
    currentStep: 1,
    orientation: CoreStepperOrientation.vertical,
    onStepChanged: (_) {},
    steps: page.stepperAccountSteps,
  ),
  width: page.stepperVerticalWidth,
);

/// 폭을 정한 상자. 무대는 가운데로 모으는 flex 상자라, 폭을 정하지 않으면
/// Stepper 가 내용 폭으로 줄어든다.
Component _box(Component child, {double width = page.stepperHorizontalWidth}) => div(
  styles: Styles(raw: {'width': pinnedLengthCss(width), 'max-width': '100%'}),
  [child],
);

/// 캡션을 단 줄들을 위아래로 — Flutter 장면과 같은 모양.
Component _labelled(List<(String, Component)> rows) => div(
  styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space20)}),
  [
    for (final (caption, row) in rows)
      div(
        styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space8)}),
        [Text(caption).labelSmall.onSurfaceVariant, row],
      ),
  ],
);

/// 속성으로 그리는 Stepper — 눌러 옮긴 단계를 기억한다.
///
/// 속성: `orientation` · `enabled` 는 위젯 속성 그대로, `currentStep` 은 처음
/// 단계, `onStepChanged=true` 면 원을 눌러 옮기고, `long` 은 둘째 라벨을 길게.
class _StepperPreview extends StatefulComponent {
  const _StepperPreview({required this.props});

  final Map<String, String> props;

  @override
  State<_StepperPreview> createState() => _StepperPreviewState();
}

class _StepperPreviewState extends State<_StepperPreview> {
  late int _currentStep;

  @override
  void initState() {
    super.initState();
    _currentStep = page.stepperPreviewCurrentStep(component.props);
  }

  @override
  void didUpdateComponent(covariant _StepperPreview oldComponent) {
    super.didUpdateComponent(oldComponent);
    // 눌러 옮긴 단계는 `currentStep` 이나 콜백 여부를 바꾸면 처음 값으로 돌린다 —
    // 그래야 코드에 적힌 값과 그림이 어긋나지 않는다.
    if (oldComponent.props['currentStep'] != component.props['currentStep'] ||
        oldComponent.props['onStepChanged'] != component.props['onStepChanged']) {
      _currentStep = page.stepperPreviewCurrentStep(component.props);
    }
  }

  void _handleStepChanged(int index) => setState(() => _currentStep = index);

  @override
  Component build(BuildContext context) {
    final props = component.props;
    final orientation = page.stepperPreviewOrientation(props);
    return _box(
      Stepper(
        currentStep: _currentStep,
        orientation: orientation,
        onStepChanged: page.stepperPreviewNavigable(props) ? _handleStepChanged : null,
        enabled: page.stepperPreviewEnabled(props),
        steps: page.stepperPreviewSteps(props),
      ),
      width: page.stepperWidthFor(orientation),
    );
  }
}

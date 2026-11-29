/// Stepper 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 플레이그라운드가, 장면은 `<Preview demo="stepper/...">` ·
/// `<Card demo>` · `<Anatomy demo>` 가 읽는다. 같은 이름의 Web 파일
/// (`stepper_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'stepper_page.dart' as page;

/// 속성 → Widget.
///
/// 단계는 눌러야 바뀌므로 빌더가 현재 단계를 기억한다 — Web 빌더와 같다.
FlutterPropPreviewBuilder? get propPreview =>
    (props, _) => _StepperPreview(props: props);

/// 장면 이름(`stepper/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'stepper/anatomy': _verticalAccount,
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

/// 설명이 있는 세로 가입 단계 — 구조 장면과 설명 카드가 함께 쓴다.
Widget _verticalAccount() => _box(
  Stepper(
    currentStep: 1,
    orientation: CoreStepperOrientation.vertical,
    onStepChanged: (_) {},
    steps: page.stepperAccountSteps,
  ),
  width: page.stepperVerticalWidth,
);

/// 폭을 정한 상자 — Web 장면의 상자와 같은 폭이고, 자리가 좁으면 줄어든다.
Widget _box(Widget child, {double width = page.stepperHorizontalWidth}) => ConstrainedBox(
  constraints: BoxConstraints(maxWidth: width),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [child],
  ),
);

/// 캡션을 단 줄들을 위아래로 — Web 장면과 같은 모양.
Widget _labelled(List<(String, Widget)> rows) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: CoreSpace.space20,
  children: [
    for (final (caption, row) in rows)
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CoreSpace.space8,
        children: [Text(caption).labelSmall.onSurfaceVariant, row],
      ),
  ],
);

/// 속성으로 그리는 Stepper — 눌러 옮긴 단계를 기억한다.
///
/// 속성: `orientation` · `enabled` 는 위젯 속성 그대로, `currentStep` 은 처음
/// 단계, `onStepChanged=true` 면 원을 눌러 옮기고, `long` 은 둘째 라벨을 길게.
class _StepperPreview extends StatefulWidget {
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
    _currentStep = page.stepperPreviewCurrentStep(widget.props);
  }

  @override
  void didUpdateWidget(covariant _StepperPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 눌러 옮긴 단계는 `currentStep` 이나 콜백 여부를 바꾸면 처음 값으로 돌린다 —
    // 그래야 코드에 적힌 값과 그림이 어긋나지 않는다.
    if (oldWidget.props['currentStep'] != widget.props['currentStep'] ||
        oldWidget.props['onStepChanged'] != widget.props['onStepChanged']) {
      _currentStep = page.stepperPreviewCurrentStep(widget.props);
    }
  }

  void _handleStepChanged(int index) => setState(() => _currentStep = index);

  @override
  Widget build(BuildContext context) {
    final props = widget.props;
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

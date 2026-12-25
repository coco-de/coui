/// StepItem 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 플레이그라운드가, 장면은 `<Preview demo="step-item/...">` ·
/// `<Card demo>` · `<Anatomy demo>` 가 읽는다. 같은 이름의 Flutter 파일
/// (`step_item_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'step_item_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _stepItem;

/// 장면 이름(`step-item/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'step-item/anatomy': () => _box(_row(page.stepItemStatusRows.first), width: page.stepItemNarrowWidth),
  'step-item/statuses': () => _box(_column([for (final sample in page.stepItemStatusRows) _row(sample)])),
  'step-item/ellipsis': () => _host(const [
    StepItem(
      title: page.stepItemLongTitle,
      status: CoreStepStatus.current,
      trailing: page.stepItemEllipsisTrailing,
    ),
  ], width: page.stepItemNarrowWidth),
  'step-item/in-card': () => _host([
    const Text(page.stepItemLogHeading).labelLarge.onSurface,
    const Gap.space4(),
    for (final sample in page.stepItemLogRows) _row(sample),
  ]),
  'step-item/do-status': () => _box(_row(page.stepItemStatusRows.last)),
  'step-item/dont-color-only': () => _box(
    const StepItem(title: page.stepItemColorOnlyTitle).withStyle(page.stepItemRedGlyphStyle),
  ),
  'step-item/related-steps': () => const Steps(currentStep: 1, items: page.stepItemRelatedSteps),
  'step-item/related-stepper': () => _box(
    Stepper(currentStep: 1, onStepChanged: (_) {}, steps: page.stepItemRelatedStepperSteps),
    width: page.stepItemNarrowWidth,
  ),
  'step-item/related-status': () => Status(
    color: CoreStatusColor.success,
    label: const Text(page.stepItemRelatedStatusLabel),
  ),
};

Component _stepItem(Map<String, String> props, String? label) => _host([
  StepItem(
    variant: page.stepItemPreviewVariant(props),
    stepNumber: page.stepItemPreviewNumber(props),
    title: page.stepItemPreviewTitle(props),
    description: page.stepItemPreviewDescription(props),
    status: page.stepItemPreviewStatus(props),
    trailing: page.stepItemPreviewTrailing(props),
  ),
], width: page.stepItemPreviewWidth(props));

/// 장면의 행 하나.
Component _row(page.StepItemSample sample) =>
    StepItem(title: sample.title, status: sample.status, trailing: sample.trailing);

/// 자식을 사이 간격 없이 위아래로 쌓는다.
Component _column(List<Component> children) => div(
  styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column'}),
  children,
);

/// 폭을 정한 상자. 무대는 가운데로 모으는 flex 상자라, 폭을 정하지 않으면 행이
/// 내용 폭으로 줄어든다.
Component _box(Component child, {double width = page.stepItemSceneWidth}) => div(
  styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(width)})'}),
  [child],
);

/// 행이 채우는 폭을 보이는 선 상자 — `StepItem` 은 배경과 테두리를 그리지
/// 않는다. [width] 는 상자 안, 곧 행의 폭이다.
Component _host(List<Component> children, {double width = page.stepItemSceneWidth}) => div(
  styles: Styles(
    raw: {
      'max-width': '100%',
      'padding': '${spaceCss(CoreSpace.space6)} ${spaceCss(CoreSpace.space12)}',
      'border': 'var(--coui-stroke-width-1) solid ${const CoreColor.token(CoreColors.outlineVariant).toValue()}',
      'border-radius': 'var(--coui-radius-12)',
    },
  ),
  [
    div(
      styles: Styles(
        raw: {
          'display': 'flex',
          'flex-direction': 'column',
          'width': pinnedLengthCss(width),
          'max-width': '100%',
        },
      ),
      children,
    ),
  ],
);

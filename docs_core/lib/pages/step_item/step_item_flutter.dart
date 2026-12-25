/// StepItem 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 플레이그라운드가, 장면은 `<Preview demo="step-item/...">` ·
/// `<Card demo>` · `<Anatomy demo>` 가 읽는다. 같은 이름의 Web 파일
/// (`step_item_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// `StepItem` 의 `Row` 는 이름 칸에 `Expanded` 를 쓰므로, 모든 장면은 폭의
/// 상한을 정한 상자에 행을 담는다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'step_item_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _stepItem;

/// 장면 이름(`step-item/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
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
  'step-item/related-status': () => const Status(
    color: CoreStatusColor.success,
    label: Text(page.stepItemRelatedStatusLabel),
  ),
};

Widget _stepItem(Map<String, String> props, String? label) => _host([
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
Widget _row(page.StepItemSample sample) =>
    StepItem(title: sample.title, status: sample.status, trailing: sample.trailing);

/// 자식을 사이 간격 없이 위아래로 쌓는다.
Widget _column(List<Widget> children) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: children,
);

/// 폭의 상한만 정한 상자 — `StepItem` 은 받은 폭을 다 채우므로 상한이 없으면
/// 무대 폭까지 늘어난다.
Widget _box(Widget child, {double width = page.stepItemSceneWidth}) => ConstrainedBox(
  constraints: BoxConstraints(maxWidth: width),
  child: child,
);

/// 선 상자의 좌우 안쪽 여백과 선 두께의 합.
const double _hostInset = 2 * (CoreSpace.space12 + CoreStrokeWidth.stroke1);

/// 행이 채우는 폭을 보이는 선 상자 — `StepItem` 은 배경과 테두리를 그리지
/// 않는다. [width] 는 상자 안, 곧 행의 폭이다.
Widget _host(List<Widget> children, {double width = page.stepItemSceneWidth}) => _box(
  Builder(
    builder: (context) => Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.resolve(const CoreColor.token(CoreColors.outlineVariant)).toValue(),
          width: CoreStrokeWidth.stroke1,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(CoreRadius.radius12)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: CoreSpace.space12, vertical: CoreSpace.space6),
      child: _column(children),
    ),
  ),
  width: width + _hostInset,
);

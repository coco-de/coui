/// StageContainer 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="stage-container/...">` · `<Anatomy demo>` 가 읽는다. 같은
/// 이름의 Web 파일(`stage_container_web.dart`)과 컴포넌트 · 속성 · 장면 이름이
/// 같아야 한다.
///
/// 모든 미리보기는 실제 `StageContainer` 다. `builder` 가 받는 값에는 앱의
/// 밀도와 크기 배율이 이미 반영돼 있어, 테마의 geometry 를 다시 주지 않고 네
/// 변을 그대로 옮긴다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'stage_container_page.dart';

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _stageContainer;

/// 장면 이름(`stage-container/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'stage-container/anatomy': () => _parent(
    kStageContainerAnatomyWidth,
    StageContainer(
      breakpoint: kStageContainerStagedDemo,
      padding: stageContainerDemoPadding(kStageContainerAnatomyInset),
      builder: (context, padding) => _inset(padding, _content(const [kStageContainerAnatomyContent])),
    ),
  ),
  'stage-container/regions': () => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: CoreSpace.space256),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CoreSpace.space16,
      children: [for (final (caption, width) in kStageContainerRegions) _region(caption, width)],
    ),
  ),
};

Widget _stageContainer(Map<String, String> props, String? label) => _parent(
  stageContainerDemoWidth(props),
  StageContainer(
    breakpoint: stageContainerDemoBreakpoint(props),
    padding: stageContainerDemoPadding(stageContainerDemoInset(props)),
    builder: (context, padding) => _inset(padding, _content(stageContainerReadout(padding))),
  ),
);

/// 폭을 정한 부모 — 옅은 바탕과 선. 칸이 [width] 보다 좁으면 칸 폭까지만
/// 넓어진다. 선은 내용 위에 덧그려 StageContainer 가 받는 폭을 줄이지 않는다.
Widget _parent(double width, Widget child) => Builder(
  builder: (context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.resolve(const CoreColor.token(CoreColors.surfaceContainerHighest)).toValue(),
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border.all(color: colors.resolve(const CoreColor.token(CoreColors.outline)).toValue()),
          ),
          child: child,
        ),
      ),
    );
  },
);

/// `builder` 가 받은 여백을 적용한다.
Widget _inset(CoreEdgeInsets padding, Widget child) => Padding(
  padding: EdgeInsets.fromLTRB(padding.left, padding.top, padding.right, padding.bottom),
  child: child,
);

/// 내용 상자 — 한 줄에 글자 하나씩.
Widget _content(List<String> lines) => Builder(
  builder: (context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.resolve(const CoreColor.token(CoreColors.primary)).toValue(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: CoreSpace.space4, vertical: CoreSpace.space12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [for (final line in lines) Text(line, textAlign: TextAlign.center).labelMedium.onPrimary],
      ),
    ),
  ),
);

/// `regions` 장면의 한 줄 — 설명과 그 부모 폭의 StageContainer.
Widget _region(String caption, double width) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: CoreSpace.space8,
  children: [
    Text(caption).labelSmall.onSurfaceVariant,
    _parent(
      width,
      StageContainer(
        breakpoint: kStageContainerStagedDemo,
        padding: stageContainerDemoPadding(kStageContainerInitialInset),
        builder: (context, padding) => _inset(padding, _content([stageContainerContentLabel(width, padding)])),
      ),
    ),
  ],
);

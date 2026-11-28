/// StageContainer 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="stage-container/...">` · `<Anatomy demo>` 가 읽는다. 같은
/// 이름의 Flutter 파일(`stage_container_flutter.dart`)과 컴포넌트 · 속성 · 장면
/// 이름이 같아야 한다.
///
/// 정지 장면의 여백은 그림이다. Web 의 StageContainer 는 브라우저에서 폭을 잰
/// 뒤에야 여백을 계산하는데, 장면은 서버에서 그린 채 깨어나지 않아 기본 여백만
/// 남는다. 그림은 `stageContainerScenePadding` 으로 컴포넌트와 같은 식을 쓴다.
/// 속성 빌더(플레이그라운드)는 실제 `StageContainer` 다. Web 은 여백을 자기
/// 안쪽 `div` 에 적용하므로 `builder` 는 내용 상자만 돌려준다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'stage_container_page.dart';

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _stageContainer;

/// 장면 이름(`stage-container/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'stage-container/anatomy': () => _parent(
    kStageContainerAnatomyWidth,
    _picture(
      stageContainerScenePadding(
        kStageContainerAnatomyWidth,
        breakpoint: kStageContainerStagedDemo,
        base: stageContainerDemoPadding(kStageContainerAnatomyInset),
      ),
      _content(const [kStageContainerAnatomyContent]),
    ),
  ),
  'stage-container/regions': () => div(
    styles: Styles(
      raw: {
        'display': 'flex',
        'flex-direction': 'column',
        'gap': spaceCss(CoreSpace.space16),
        'width': pinnedLengthCss(CoreSpace.space256),
        'max-width': '100%',
      },
    ),
    [for (final (caption, width) in kStageContainerRegions) _region(caption, width)],
  ),
};

Component _stageContainer(Map<String, String> props, String? label) => _parent(
  stageContainerDemoWidth(props),
  StageContainer(
    breakpoint: stageContainerDemoBreakpoint(props),
    padding: stageContainerDemoPadding(stageContainerDemoInset(props)),
    builder: (context, padding) => _content(stageContainerReadout(padding)),
  ),
);

/// 폭을 정한 부모 — 옅은 바탕과 선. 칸이 [width] 보다 좁으면 칸 폭까지만
/// 넓어진다. 선은 `box-shadow` 라 StageContainer 가 재는 폭을 줄이지 않는다.
Component _parent(double width, Component child) {
  final fill = const CoreColor.token(CoreColors.surfaceContainerHighest).toValue();
  final line = const CoreColor.token(CoreColors.outline).toValue();
  return div(
    styles: Styles(
      raw: {
        'width': pinnedLengthCss(width),
        'max-width': '100%',
        'background-color': fill,
        'box-shadow': '0 0 0 ${strokeWidthCss(CoreStrokeWidth.stroke1)} $line',
      },
    ),
    [child],
  );
}

/// 계산한 [padding] 을 그린 정지 그림 — 왼쪽 여백 · 내용 · 오른쪽 여백.
Component _picture(CoreEdgeInsets padding, Component child) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'padding-block': '${pinnedLengthCss(padding.top)} ${pinnedLengthCss(padding.bottom)}',
    },
  ),
  [
    div(attributes: const {'data-docs-part': 'padding'}, styles: _side(padding.left), const []),
    div(
      attributes: const {'data-docs-part': 'content'},
      styles: Styles(raw: {'flex': '1', 'min-width': '0'}),
      [child],
    ),
    div(styles: _side(padding.right), const []),
  ],
);

/// 그림의 좌우 여백 칸. [width] 는 logical px.
Styles _side(double width) => Styles(raw: {'flex': '0 0 ${pinnedLengthCss(width)}'});

/// 내용 상자 — 한 줄에 글자 하나씩.
Component _content(List<String> lines) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'align-items': 'center',
      'text-align': 'center',
      'padding': '${spaceCss(CoreSpace.space12)} ${spaceCss(CoreSpace.space4)}',
      'background-color': const CoreColor.token(CoreColors.primary).toValue(),
    },
  ),
  [for (final line in lines) Text(line).labelMedium.onPrimary],
);

/// `regions` 장면의 한 줄 — 설명과 그 부모 폭의 그림.
Component _region(String caption, double width) {
  final padding = stageContainerScenePadding(
    width,
    breakpoint: kStageContainerStagedDemo,
    base: stageContainerDemoPadding(kStageContainerInitialInset),
  );
  return div(
    styles: Styles(
      raw: {
        'display': 'flex',
        'flex-direction': 'column',
        'align-items': 'flex-start',
        'gap': spaceCss(CoreSpace.space8),
      },
    ),
    [
      Text(caption).labelSmall.onSurfaceVariant,
      _parent(width, _picture(padding, _content([stageContainerContentLabel(width, padding)]))),
    ],
  );
}

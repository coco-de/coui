/// Frame 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="frame/...">` 가 읽는다. 같은 이름의 Flutter 파일(`frame_flutter.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'frame_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _frame;

const _padding = CoreEdgeInsets.all(CoreSpace.space16);
const _radius = CoreBorderRadius.all(CoreRadius.radius8);
const _outline = CoreColor.token(CoreColors.outline);

/// 장면 이름(`frame/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'frame/anatomy': () => _anatomySized(
    Frame(
      direction: CoreFrameDirection.row,
      gap: CoreSpace.space12,
      padding: _padding,
      borderColor: _outline,
      borderRadius: _radius,
      children: [
        for (final (index, item) in page.frameDemoItems.indexed)
          div(attributes: {'data-docs-part': 'child-$index'}, [Text(item)]),
      ],
    ),
  ),
  'frame/direction': () => _captionedStack([
    for (final direction in [CoreFrameDirection.row, CoreFrameDirection.column, CoreFrameDirection.rowReverse])
      (
        direction.name,
        Frame(
          direction: direction,
          gap: CoreSpace.space12,
          padding: _padding,
          borderColor: _outline,
          borderRadius: _radius,
          children: [for (final item in page.frameDemoItems) Text(item)],
        ),
      ),
  ]),
  'frame/surface': () => _captionedStack([
    for (final elevation in CoreFrameElevation.values)
      (
        elevation.name,
        Frame(
          padding: _padding,
          backgroundColor: const CoreColor.token(CoreColors.surfaceContainerLow),
          borderRadius: _radius,
          elevation: elevation,
          child: Text('카드 모양의 면'),
        ),
      ),
  ]),
  'frame/border-style': () => _captionedStack([
    for (final style in CoreFrameBorderStyle.values)
      (
        style.name,
        Frame(
          padding: _padding,
          borderColor: _outline,
          borderWidth: CoreStrokeWidth.stroke2,
          borderStyle: style,
          borderRadius: _radius,
          child: Text('테두리'),
        ),
      ),
  ]),
  'frame/flex': () => _sized(
    Frame(
      direction: CoreFrameDirection.row,
      gap: CoreSpace.space8,
      children: [
        Frame(padding: _padding, borderColor: _outline, child: Text('고정')),
        Frame(
          flex: 1,
          fit: CoreFlexFit.tight,
          padding: _padding,
          borderColor: _outline,
          child: Text('남는 폭'),
        ),
      ],
    ),
  ),
  'frame/related-card': () => Card(variant: CoreCardVariant.outlined, body: Text('카드 본문')),
  'frame/related-button': () => Button(variant: CoreButtonVariant.outline, onPressed: () {}, child: Text('저장')),
};

Component _frame(Map<String, String> props, String? label) {
  final elevated = previewFlag(props, 'elevation');

  return _sized(
    Frame(
      direction: page.frameDemoDirection(props),
      gap: CoreSpace.space8,
      crossAxisAlignment: CoreCrossAxisAlignment.center,
      padding: _padding,
      borderColor: _outline,
      borderStyle: page.frameDemoBorderStyle(props),
      // 점 테두리는 두께를 비우면 Flutter 에서 보이지 않는다.
      borderWidth: page.frameDemoBorderStyle(props) == CoreFrameBorderStyle.dotted ? CoreStrokeWidth.stroke2 : null,
      borderRadius: _radius,
      backgroundColor: elevated ? const CoreColor.token(CoreColors.surface) : null,
      elevation: elevated ? CoreFrameElevation.medium : null,
      children: [for (final item in page.frameDemoItems) Text(item)],
    ),
  );
}

/// 장면의 폭을 정한 상자.
Component _sized(Component child) => div(
  styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(page.frameDemoWidth)})'}),
  [child],
);

/// 위에 이름을 단 조각을 세로로 쌓는다.
Component _captionedStack(List<(String, Component)> entries) => _sized(
  div(
    styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space16)}),
    [
      for (final (caption, child) in entries)
        div(
          styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space8)}),
          [Text(caption).labelSmall.onSurfaceVariant, child],
        ),
    ],
  ),
);

/// 구조 그림의 상자. 구조 그림 영역은 자식 폭에 맞춰 줄어들어 퍼센트 폭이
/// 내용 폭이 되므로, 화면 폭을 기준으로 정한다.
Component _anatomySized(Component child) => div(
  styles: Styles(
    raw: {
      'width': 'min(${pinnedLengthCss(page.frameDemoWidth)}, calc(100vw - ${pinnedLengthCss(CoreSpace.space128)}))',
    },
  ),
  [child],
);

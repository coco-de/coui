/// ResponsiveContainer 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="responsive-container/...">` 가 읽는다. 같은 이름의 Flutter
/// 파일(`responsive_container_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이
/// 같아야 한다.
///
/// Web 에는 상자를 폭에 맞춰 통째로 줄이는 위젯이 없다. 그래서 폭을 비교하는
/// 그림은 최대 폭과 좌우 패딩을 부모에 대한 백분율로 바꿔 `css` 로 덮는다.
/// 가운데 정렬은 컴포넌트가 붙인 것 그대로다. 패딩 장면은 덮지 않고 실제
/// 크기로 그린다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'responsive_container_page.dart';

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _responsiveContainer;

/// 장면 이름(`responsive-container/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'responsive-container/widths': () => _column([
    for (final preset in CoreResponsiveContainerMaxWidth.values)
      _captioned(
        responsiveContainerPresetLabel(preset),
        _scaled(
          _model(
            parentWidth: responsiveContainerSceneWideParent,
            maxWidth: preset,
            padding: CoreEdgeInsets.zero,
            child: _fill(height: responsiveContainerSceneBlockHeight),
          ),
        ),
      ),
  ]),
  'responsive-container/parent': () => _column([
    for (final (parentWidth, caption) in responsiveContainerSceneParents)
      _captioned(
        caption,
        _scaled(
          _model(
            parentWidth: parentWidth,
            maxWidth: responsiveContainerSceneMaxWidth,
            padding: CoreEdgeInsets.zero,
            child: _fill(height: responsiveContainerSceneBlockHeight),
          ),
        ),
      ),
  ]),
  'responsive-container/centered': () => _column([
    _captioned(
      responsiveContainerSceneCenteredCaption,
      _scaled(
        _model(
          parentWidth: responsiveContainerSceneWideParent,
          maxWidth: responsiveContainerSceneMaxWidth,
          padding: CoreEdgeInsets.zero,
          child: _fill(height: responsiveContainerSceneBlockHeight),
        ),
      ),
    ),
    _captioned(
      responsiveContainerSceneStartCaption,
      _scaled(
        _model(
          parentWidth: responsiveContainerSceneWideParent,
          maxWidth: responsiveContainerSceneMaxWidth,
          centered: false,
          padding: CoreEdgeInsets.zero,
          child: _fill(height: responsiveContainerSceneBlockHeight),
        ),
      ),
    ),
  ]),
  'responsive-container/padding': () => _column([
    for (final (caption, padding) in responsiveContainerScenePaddings)
      _captioned(
        caption,
        _parentFrame(
          ResponsiveContainer(
            padding: padding,
            child: _fill(height: CoreSpace.space32, text: 'child'),
          ),
        ),
      ),
  ]),
  'responsive-container/related-responsive-grid': () => _related(
    ResponsiveGrid(
      responsive: false,
      columns: 3,
      cellSpacing: CoreSpace.space8,
      children: [
        for (final text in responsiveContainerRelatedLabels) _fill(height: CoreSpace.space32, text: text),
      ],
    ),
  ),
  'responsive-container/related-responsive-row-column': () => _related(
    ResponsiveRowColumn(
      // 정적 웹 카드는 화면 폭을 0 으로 읽으므로, 두 플랫폼이 같은 가로 그림이 되게 한다.
      switchAt: CoreBreakpointTier.mobile,
      children: [
        for (final text in responsiveContainerRelatedLabels.take(3))
          div(
            styles: Styles(raw: {'width': pinnedLengthCss(CoreSpace.space48)}),
            [_fill(height: CoreSpace.space32, text: text)],
          ),
      ],
    ),
  ),
};

Component _responsiveContainer(Map<String, String> props, String? label) => _column([
  _captioned(
    responsiveContainerPreviewCaption(props),
    _scaled(
      _model(
        parentWidth: responsiveContainerPreviewParentWidth(props),
        maxWidth: responsiveContainerPreviewMaxWidth(props),
        padding: CoreEdgeInsets.symmetric(horizontal: responsiveContainerPreviewPadding(props)),
        child: _fill(height: responsiveContainerPreviewBlockHeight),
      ),
    ),
  ),
]);

/// 폭이 [parentWidth] 인 부모를 줄인 그림 속의 컨테이너. 최대 폭과 좌우 패딩을
/// 부모에 대한 백분율로 바꿔 덮는다 — CSS 의 백분율 패딩은 부모의 폭이
/// 기준이다.
Component _model({
  required int parentWidth,
  required CoreResponsiveContainerMaxWidth maxWidth,
  required CoreEdgeInsets padding,
  required Component child,
  bool? centered,
}) {
  final cap = maxWidth.maxWidth;
  return ResponsiveContainer(
    maxWidth: maxWidth,
    centered: centered,
    padding: padding,
    css: Styles(
      raw: {
        'max-width': cap == null ? '100%' : _percent(cap, parentWidth),
        'padding': '0 ${_percent(padding.left, parentWidth)}',
      },
    ),
    child: child,
  );
}

/// [length] 가 [whole] 에서 차지하는 비율 — CSS 백분율.
String _percent(double length, int whole) => '${(length * 100 / whole).toStringAsFixed(3)}%';

/// 장면의 조각들을 위에서 아래로. 무대의 직계 자식이라 폭을 여기서 정한다 —
/// 안의 그림은 백분율 폭이라 내용으로는 폭이 생기지 않는다.
Component _column(List<Component> children) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'gap': spaceCss(CoreSpace.space16),
      'width': 'min(100%, ${pinnedLengthCss(responsiveContainerFigureWidth)})',
    },
  ),
  children,
);

/// 위에 설명을 단 그림.
Component _captioned(String caption, Component figure) => div(
  styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space4)}),
  [Text(caption).labelSmall.onSurfaceVariant, figure],
);

/// 줄인 부모 — 윤곽 안에 위아래 여백을 두고 컨테이너를 놓는다.
Component _scaled(Component container) => _parentFrame(
  div(styles: Styles(raw: {'padding': '${spaceCss(CoreSpace.space8)} 0'}), [container]),
);

/// 부모의 윤곽. 선은 `outline` 이라 안의 폭을 줄이지 않는다.
Component _parentFrame(Component child) => div(
  styles: Styles(
    raw: {
      'background-color': const CoreColor.token(CoreColors.surface).toValue(),
      'outline':
          '${strokeWidthCss(CoreStrokeWidth.stroke1)} solid '
          '${const CoreColor.token(CoreColors.outline).toValue()}',
    },
  ),
  [child],
);

/// child 자리 — 컨테이너가 넘긴 폭을 채우는 색 상자.
Component _fill({required double height, String? text}) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'align-items': 'center',
      'justify-content': 'center',
      'height': pinnedLengthCss(height),
      'background-color': const CoreColor.token(CoreColors.primaryContainer).toValue(),
    },
  ),
  [if (text != null) Text(text).labelMedium.onPrimaryContainer],
);

/// 관련 컴포넌트 카드의 그림 폭.
Component _related(Component child) => div(
  styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(responsiveContainerRelatedWidth)})'}),
  [child],
);

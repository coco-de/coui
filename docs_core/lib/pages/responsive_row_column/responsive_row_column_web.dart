/// ResponsiveRowColumn 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="responsive-row-column/...">` · `<Card demo>` 가 읽는다. 같은
/// 이름의 Flutter 파일(`responsive_row_column_flutter.dart`)과 컴포넌트 · 속성 ·
/// 장면 이름이 같아야 한다.
///
/// Web 의 `ResponsiveRowColumn` 은 그릴 때 브라우저 창 너비를 읽는다. 본문의
/// 장면은 서버에서만 그려 너비가 0 이므로, `switchAt` 을 비운 장면은 세로이고
/// 가로 그림은 `switchAt: mobile` 로 그린다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'responsive_row_column_page.dart';

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _responsiveRowColumn;

/// 장면 이름(`responsive-row-column/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'responsive-row-column/directions': () => _figures([
    _figure(
      kResponsiveRowColumnRowCaption,
      width: kResponsiveRowColumnRowFrameWidth,
      child: ResponsiveRowColumn(switchAt: CoreBreakpointTier.mobile, children: _stats()),
    ),
    _figure(
      kResponsiveRowColumnColumnCaption,
      width: kResponsiveRowColumnColumnFrameWidth,
      child: ResponsiveRowColumn(children: _stats()),
    ),
  ]),
  'responsive-row-column/cross-axis': () => _figures([
    _figure(
      kResponsiveRowColumnCrossRowCaption,
      width: kResponsiveRowColumnRowFrameWidth,
      child: ResponsiveRowColumn(
        switchAt: CoreBreakpointTier.mobile,
        responsiveRowColumnStyle: kResponsiveRowColumnCrossEndStyle,
        children: _stats(),
      ),
    ),
    _figure(
      kResponsiveRowColumnCrossColumnCaption,
      width: kResponsiveRowColumnColumnFrameWidth,
      child: ResponsiveRowColumn(responsiveRowColumnStyle: kResponsiveRowColumnCrossEndStyle, children: _stats()),
    ),
  ]),
  'responsive-row-column/main-axis': () => _figures([
    for (final alignment in kResponsiveRowColumnMainAxisExamples)
      _figure(
        alignment.name,
        width: kResponsiveRowColumnMainAxisFrameWidth,
        child: ResponsiveRowColumn(
          switchAt: CoreBreakpointTier.mobile,
          responsiveRowColumnStyle: CoreResponsiveRowColumnStyle(mainAxisAlignment: alignment),
          children: _stats(),
        ),
      ),
  ]),
  'responsive-row-column/related-breakpoint': () => _column(
    [
      for (final text in responsiveRowColumnTierLabels()) Badge(variant: CoreBadgeVariant.outlined, child: Text(text)),
    ],
    gap: CoreSpace.space8,
    align: 'center',
  ),
  'responsive-row-column/related-responsive-grid': () => div(
    styles: Styles(raw: {'width': _upTo(kResponsiveRowColumnRelatedWidth)}),
    [
      ResponsiveGrid(
        columns: 2,
        responsive: false,
        cellSpacing: CoreSpace.space8,
        children: [for (final text in kResponsiveRowColumnGridCells) _tile(text)],
      ),
    ],
  ),
  'responsive-row-column/related-responsive-container': () => div(
    styles: Styles(raw: {'width': _upTo(kResponsiveRowColumnRelatedWidth)}),
    [
      OutlinedContainer(
        containerStyle: kResponsiveRowColumnContainerFrameStyle,
        child: ResponsiveContainer(child: _tile(kResponsiveRowColumnContainerLabel)),
      ),
    ],
  ),
};

Component _responsiveRowColumn(Map<String, String> props, String? label) {
  final switchAt = responsiveRowColumnPreviewSwitchAt(props);
  return _column(
    [
      ResponsiveRowColumn(
        switchAt: switchAt,
        responsiveRowColumnStyle: responsiveRowColumnPreviewStyle(props),
        children: _stats(),
      ),
      div(
        styles: const Styles(raw: {'text-align': 'center'}),
        [Text(responsiveRowColumnPreviewCaption(switchAt)).labelSmall.onSurfaceVariant],
      ),
    ],
    gap: CoreSpace.space16,
    width: _upTo(kResponsiveRowColumnPlaygroundWidth),
  );
}

/// 늘어놓는 카드들.
List<Component> _stats() => [for (final (value, name, note) in kResponsiveRowColumnStats) _statCard(value, name, note)];

Component _statCard(String value, String name, String? note) => Card(
  variant: CoreCardVariant.outlined,
  cardStyle: const CoreCardStyle(padding: CoreEdgeInsets.all(CoreSpace.space8)),
  child: div(
    styles: const Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'align-items': 'flex-start'}),
    [
      Text(value).titleMedium.semiBold.onSurface,
      Text(name).bodyMedium.onSurfaceVariant,
      if (note != null) Text(note).labelSmall.onSurfaceVariant,
    ],
  ),
);

/// 설명을 단 그림 여러 개를 위에서 아래로 놓는다.
Component _figures(List<Component> figures) => _column(figures, gap: CoreSpace.space16, align: 'center');

/// 설명과, [child] 가 받은 자리를 보이는 점선 칸. 폭은 [width](logical px)까지다.
Component _figure(String caption, {required double width, required Component child}) => _column(
  [
    Text(caption).labelSmall.onSurfaceVariant,
    OutlinedContainer(containerStyle: kResponsiveRowColumnFrameStyle, child: child),
  ],
  gap: CoreSpace.space8,
  width: _upTo(width),
);

/// 위에서 아래로 쌓는 flex 상자.
Component _column(List<Component> children, {required double gap, String width = '100%', String align = 'stretch'}) =>
    div(
      styles: Styles(
        raw: {
          'display': 'flex',
          'flex-direction': 'column',
          'align-items': align,
          'gap': spaceCss(gap),
          'width': width,
        },
      ),
      children,
    );

/// [width](logical px)까지 넓어지고 부모가 좁으면 줄어드는 CSS 폭.
String _upTo(double width) => 'min(100%, ${pinnedLengthCss(width)})';

/// 관련 컴포넌트 그림의 칸 하나.
Component _tile(String text) => OutlinedContainer(
  containerStyle: const CoreOutlinedContainerStyle(height: kResponsiveRowColumnRelatedTileHeight),
  child: div(
    styles: const Styles(
      raw: {'display': 'flex', 'align-items': 'center', 'justify-content': 'center', 'height': '100%'},
    ),
    [Text(text).labelMedium.onSurface],
  ),
);

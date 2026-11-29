/// ResponsiveGrid 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="responsive-grid/...">` 가 읽는다. 같은 이름의 Flutter
/// 파일(`responsive_grid_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이
/// 같아야 한다.
///
/// 반응형 그리드는 바깥 래퍼의 폭을 보고 열 수를 정하고, 그 래퍼는 내용에서
/// 폭을 받지 못한다. 그래서 그리드 장면은 모두 폭을 정한 부모 안에 둔다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'responsive_grid_page.dart';

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _responsiveGrid;

/// 장면 이름(`responsive-grid/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'responsive-grid/anatomy': () => _sized(
    kResponsiveGridAnatomyWidth,
    ResponsiveGrid(
      columns: kResponsiveGridSceneColumns,
      cellSpacing: kResponsiveGridAnatomySpacing,
      responsive: false,
      children: [
        GridItem(
          colSpan: 2,
          attributes: const {'data-docs-part': 'grid-item'},
          child: _tile(kResponsiveGridAnatomySpanLabel),
        ),
        for (final (index, label) in kResponsiveGridAnatomyCells.indexed)
          _tile(label, attributes: index == 0 ? const {'data-docs-part': 'cell'} : null),
      ],
    ),
  ),
  'responsive-grid/responsive': () => _sized(
    kResponsiveGridPreviewWidth,
    div(styles: const Styles(raw: {'display': 'flex', 'flex-direction': 'column'}), [
      for (final (index, (caption, responsive, breakpoints)) in kResponsiveGridModes.indexed) ...[
        if (index > 0) const Gap.space16(),
        Text(caption).labelSmall.onSurfaceVariant,
        const Gap.space8(),
        ResponsiveGrid(
          columns: kResponsiveGridSceneColumns,
          cellSpacing: kResponsiveGridSceneSpacing,
          responsive: responsive,
          breakpoints: breakpoints,
          children: [for (final label in kResponsiveGridModeCells) _tile(label)],
        ),
      ],
    ]),
  ),
  'responsive-grid/span': () => _sized(
    kResponsiveGridPreviewWidth,
    ResponsiveGrid(
      columns: kResponsiveGridSceneColumns,
      cellSpacing: kResponsiveGridSceneSpacing,
      responsive: false,
      children: [
        for (final (label, colSpan, rowSpan) in kResponsiveGridSpanCells) _spanCell(label, colSpan, rowSpan),
      ],
    ),
  ),
  'responsive-grid/related-responsive-container': () => _sized(
    kResponsiveGridCardWidth,
    ResponsiveContainer(maxWidth: CoreResponsiveContainerMaxWidth.sm, child: _tile(kResponsiveGridContainerLabel)),
  ),
  'responsive-grid/related-responsive-row-column': () => _sized(
    kResponsiveGridCardWidth,
    ResponsiveRowColumn(
      switchAt: CoreBreakpointTier.mobile,
      responsiveRowColumnStyle: const CoreResponsiveRowColumnStyle(mainAxisAlignment: CoreMainAxisAlignment.center),
      children: [
        for (final label in kResponsiveGridRowColumnItems)
          Card(
            variant: CoreCardVariant.outlined,
            child: Text(label),
          ).contentPadding(const CoreEdgeInsets.all(CoreSpace.space12)),
      ],
    ),
  ),
};

Component _responsiveGrid(Map<String, String> props, String? label) {
  final colSpan = responsiveGridPreviewColSpan(props);
  return _sized(
    kResponsiveGridPreviewWidth,
    ResponsiveGrid(
      columns: responsiveGridPreviewColumns(props),
      cellSpacing: responsiveGridPreviewCellSpacing(props),
      responsive: responsiveGridPreviewResponsive(props),
      children: [
        if (colSpan != null) GridItem(colSpan: colSpan, child: _cell('1')),
        for (var i = colSpan == null ? 1 : 2; i <= kResponsiveGridPreviewCells; i++) _cell('$i'),
      ],
    ),
  );
}

/// 플레이그라운드의 칸 — 플레이그라운드 코드의 `cell` 과 같다.
Component _cell(String label) => Card(
  variant: CoreCardVariant.outlined,
  cardStyle: const CoreCardStyle(sizing: CoreCardSizing.expand),
  child: Text(label),
).contentPadding(const CoreEdgeInsets.all(CoreSpace.space8));

/// 높이를 정한 칸 — 칸의 폭을 채우고 글자를 가운데에 둔다. [height] 는 CSS
/// 길이이고, 비우면 한 칸 높이다.
Component _tile(String label, {String? height, Map<String, String>? attributes}) => Card(
  variant: CoreCardVariant.outlined,
  cardStyle: const CoreCardStyle(sizing: CoreCardSizing.expand, padding: CoreEdgeInsets.zero),
  css: Styles(raw: {'height': height ?? pinnedLengthCss(kResponsiveGridCellHeight)}),
  attributes: attributes,
  child: div(
    styles: const Styles(
      raw: {'display': 'flex', 'height': '100%', 'align-items': 'center', 'justify-content': 'center'},
    ),
    [Text(label).labelMedium.onSurface],
  ),
);

/// span 장면의 칸. 그리드는 내용의 높이를 늘리지 않으므로, `rowSpan` 칸은
/// 걸친 행과 그 사이 간격을 더한 높이를 직접 가진다.
Component _spanCell(String label, int? colSpan, int? rowSpan) {
  final rows = rowSpan ?? 1;
  final tile = _tile(
    label,
    height:
        'calc(${pinnedLengthCss(kResponsiveGridCellHeight * rows)} + '
        '${spaceCss(kResponsiveGridSceneSpacing)} * ${rows - 1})',
  );
  return colSpan == null && rowSpan == null ? tile : GridItem(colSpan: colSpan, rowSpan: rowSpan, child: tile);
}

/// 폭이 [width](logical px)인 부모 — 무대가 좁으면 함께 줄어든다.
Component _sized(double width, Component child) => div(
  styles: Styles(raw: {'width': pinnedLengthCss(width), 'max-width': '100%'}),
  [child],
);

/// ResponsiveGrid 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="responsive-grid/...">` 가 읽는다. 같은 이름의 Web
/// 파일(`responsive_grid_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야
/// 한다.
///
/// Flutter 의 그리드는 칸에 폭의 상한만 주고 높이는 제한하지 않는다. 그래서
/// 칸은 `SizedBox` 로 폭을 직접 채운다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'responsive_grid_page.dart';

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _responsiveGrid;

/// 장면 이름(`responsive-grid/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'responsive-grid/anatomy': () => _sized(
    kResponsiveGridAnatomyWidth,
    ResponsiveGrid(
      columns: kResponsiveGridSceneColumns,
      cellSpacing: kResponsiveGridAnatomySpacing,
      responsive: false,
      children: [
        GridItem(colSpan: 2, child: _tile(kResponsiveGridAnatomySpanLabel)),
        for (final label in kResponsiveGridAnatomyCells) _tile(label),
      ],
    ),
  ),
  'responsive-grid/responsive': () => _sized(
    kResponsiveGridPreviewWidth,
    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
      ],
    ),
  ),
  'responsive-grid/span': () => _sized(
    kResponsiveGridPreviewWidth,
    Builder(
      builder: (context) {
        final theme = Theme.of(context);
        // 그리드가 실제로 띄우는 간격 — 테마의 밀도와 크기 배율이 적용된다.
        final spacing = theme.geometry.space(kResponsiveGridSceneSpacing) * theme.scaling;
        return ResponsiveGrid(
          columns: kResponsiveGridSceneColumns,
          cellSpacing: kResponsiveGridSceneSpacing,
          responsive: false,
          children: [
            for (final (label, colSpan, rowSpan) in kResponsiveGridSpanCells)
              _spanCell(label, colSpan, rowSpan, spacing),
          ],
        );
      },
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

Widget _responsiveGrid(Map<String, String> props, String? label) {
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
Widget _cell(String label) => SizedBox(
  width: double.infinity,
  child: Card(
    variant: CoreCardVariant.outlined,
    child: Text(label),
  ).contentPadding(const CoreEdgeInsets.all(CoreSpace.space8)),
);

/// 높이를 정한 칸 — 칸의 폭을 채우고 글자를 가운데에 둔다.
Widget _tile(String label, {double height = kResponsiveGridCellHeight}) => SizedBox(
  width: double.infinity,
  height: height,
  child: Card(
    variant: CoreCardVariant.outlined,
    cardStyle: const CoreCardStyle(padding: CoreEdgeInsets.zero),
    child: Center(child: Text(label).labelMedium.onSurface),
  ),
);

/// span 장면의 칸. 그리드는 내용의 높이를 늘리지 않으므로, `rowSpan` 칸은
/// 걸친 행과 그 사이 간격([spacing])을 더한 높이를 직접 가진다.
Widget _spanCell(String label, int? colSpan, int? rowSpan, double spacing) {
  final rows = rowSpan ?? 1;
  final tile = _tile(label, height: kResponsiveGridCellHeight * rows + spacing * (rows - 1));
  return colSpan == null && rowSpan == null ? tile : GridItem(colSpan: colSpan, rowSpan: rowSpan, child: tile);
}

/// 폭이 [width](logical px)를 넘지 않는 부모.
Widget _sized(double width, Widget child) => ConstrainedBox(
  constraints: BoxConstraints(maxWidth: width),
  child: child,
);

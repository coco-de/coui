/// ResponsiveRowColumn 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="responsive-row-column/...">` · `<Card demo>` 가 읽는다. 같은
/// 이름의 Web 파일(`responsive_row_column_web.dart`)과 컴포넌트 · 속성 · 장면
/// 이름이 같아야 한다.
///
/// 장면의 세로 그림은 [_narrowScreen] 안에 둔다 — `ResponsiveRowColumn` 은 가장
/// 가까운 `MediaQuery` 의 너비로 방향을 고르므로, 창이 넓어도 세로로 남는다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'responsive_row_column_page.dart';

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _responsiveRowColumn;

/// 장면 이름(`responsive-row-column/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'responsive-row-column/directions': () => _figures([
    _figure(
      kResponsiveRowColumnRowCaption,
      width: kResponsiveRowColumnRowFrameWidth,
      child: ResponsiveRowColumn(switchAt: CoreBreakpointTier.mobile, children: _stats()),
    ),
    _figure(
      kResponsiveRowColumnColumnCaption,
      width: kResponsiveRowColumnColumnFrameWidth,
      child: _narrowScreen(ResponsiveRowColumn(children: _stats())),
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
      child: _narrowScreen(
        ResponsiveRowColumn(responsiveRowColumnStyle: kResponsiveRowColumnCrossEndStyle, children: _stats()),
      ),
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
  'responsive-row-column/related-breakpoint': () => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: CoreSpace.space8,
    children: [
      for (final text in responsiveRowColumnTierLabels()) Badge(variant: CoreBadgeVariant.outlined, child: Text(text)),
    ],
  ),
  'responsive-row-column/related-responsive-grid': () => SizedBox(
    width: kResponsiveRowColumnRelatedWidth,
    child: ResponsiveGrid(
      columns: 2,
      responsive: false,
      cellSpacing: CoreSpace.space8,
      children: [for (final text in kResponsiveRowColumnGridCells) _tile(text)],
    ),
  ),
  'responsive-row-column/related-responsive-container': () => SizedBox(
    width: kResponsiveRowColumnRelatedWidth,
    child: OutlinedContainer(
      containerStyle: kResponsiveRowColumnContainerFrameStyle,
      child: ResponsiveContainer(child: _tile(kResponsiveRowColumnContainerLabel)),
    ),
  ),
};

Widget _responsiveRowColumn(Map<String, String> props, String? label) {
  final switchAt = responsiveRowColumnPreviewSwitchAt(props);
  return ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: kResponsiveRowColumnPlaygroundWidth),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CoreSpace.space16,
      children: [
        ResponsiveRowColumn(
          switchAt: switchAt,
          responsiveRowColumnStyle: responsiveRowColumnPreviewStyle(props),
          children: _stats(),
        ),
        Center(child: Text(responsiveRowColumnPreviewCaption(switchAt)).labelSmall.onSurfaceVariant),
      ],
    ),
  );
}

/// 늘어놓는 카드들.
List<Widget> _stats() => [for (final (value, name, note) in kResponsiveRowColumnStats) _statCard(value, name, note)];

Widget _statCard(String value, String name, String? note) => Card(
  variant: CoreCardVariant.outlined,
  cardStyle: const CoreCardStyle(padding: CoreEdgeInsets.all(CoreSpace.space8)),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value).titleMedium.semiBold.onSurface,
      Text(name).bodyMedium.onSurfaceVariant,
      if (note != null) Text(note).labelSmall.onSurfaceVariant,
    ],
  ),
);

/// 설명을 단 그림 여러 개를 위에서 아래로 놓는다.
Widget _figures(List<Widget> figures) =>
    Column(mainAxisSize: MainAxisSize.min, spacing: CoreSpace.space16, children: figures);

/// 설명과, [child] 가 받은 자리를 보이는 점선 칸. 폭은 [width](logical px)까지다.
Widget _figure(String caption, {required double width, required Widget child}) => ConstrainedBox(
  constraints: BoxConstraints(maxWidth: width),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CoreSpace.space8,
    children: [
      Text(caption).labelSmall.onSurfaceVariant,
      OutlinedContainer(containerStyle: kResponsiveRowColumnFrameStyle, child: child),
    ],
  ),
);

/// [child] 가 화면 너비를 [kResponsiveRowColumnNarrowWidth] 로 읽는 자리.
Widget _narrowScreen(Widget child) => Builder(
  builder: (context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(size: Size(kResponsiveRowColumnNarrowWidth, media.size.height)),
      child: child,
    );
  },
);

/// 관련 컴포넌트 그림의 칸 하나.
Widget _tile(String text) => OutlinedContainer(
  containerStyle: const CoreOutlinedContainerStyle(height: kResponsiveRowColumnRelatedTileHeight),
  child: Center(child: Text(text).labelMedium.onSurface),
);

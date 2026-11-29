/// ScrollableClient 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="scrollable-client/...">` 가 읽는다. 같은 이름의 Flutter
/// 파일(`scrollable_client_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// Web 의 ScrollableClient 는 부모를 채우므로 모든 장면이 높이를 정한 칸에
/// 둔다. 서버에서 그린 채로 남는 장면에서는 `builder` 가 다시 불리지 않고
/// `offset` · `viewportSize` 가 0 이다. 두 값이 바뀌는 모습은 속성 빌더
/// (플레이그라운드)에서 보인다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'scrollable_client_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _scrollableClient;

/// 장면 이름(`scrollable-client/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'scrollable-client/anatomy': () => _viewport(
    width: page.sceneAnatomyViewportWidth,
    child: ScrollableClient(
      builder: (context, offset, viewportSize, child) => _sheet(
        columnCount: page.sceneAnatomyColumnCount,
        rowCount: page.sceneAnatomyRowCount,
        headerTop: page.demoPinnedTop(offset.dy),
      ),
    ),
  ),
  'scrollable-client/related-scroll-area': () => _box(
    width: page.sceneScrollAreaWidth,
    child: _framed(
      ScrollArea(
        scrollAreaStyle: const CoreScrollAreaStyle(maxHeight: page.sceneScrollAreaMaxHeight),
        child: div(
          classes: 'flex flex-col',
          styles: Styles(raw: {'padding': spaceCss(CoreSpace.space8)}),
          [
            for (var i = 1; i <= page.sceneScrollAreaRowCount; i += 1)
              Text(page.sceneScrollAreaRowLabel(i)).bodySmall.onSurface,
          ],
        ),
      ),
    ),
  ),
  'scrollable-client/related-table': () => _box(
    width: page.sceneTableWidth,
    child: Table(
      rows: [
        CoreTableRowData<Component>.header(
          cells: [
            CoreTableCellData<Component>(child: Text(page.sceneTableHeader.$1)),
            CoreTableCellData<Component>(child: Text(page.sceneTableHeader.$2)),
          ],
        ),
        for (final (name, count) in page.sceneTableRows)
          CoreTableRowData<Component>(
            cells: [
              CoreTableCellData<Component>(child: Text(name)),
              CoreTableCellData<Component>(child: Text(count)),
            ],
          ),
      ],
    ),
  ),
  'scrollable-client/related-resizable': () => _box(
    width: page.sceneResizableWidth,
    height: page.sceneResizableHeight,
    child: _framed(
      Resizable(
        panes: [
          CoreResizablePaneData<Component>(content: _pane(page.sceneResizablePanes.$1)),
          CoreResizablePaneData<Component>(content: _pane(page.sceneResizablePanes.$2)),
        ],
      ),
    ),
  ),
};

Component _scrollableClient(Map<String, String> props, String? label) {
  final initialOffset = page.demoInitialOffsetOf(props);
  final pinned = page.demoPinsHeader(props);
  final initialOffsetX = page.demoInitialOffsetXOf(props);
  return _viewport(
    // initialOffset 은 처음 한 번만 적용되므로 속성이 바뀌면 새로 만든다.
    key: ValueKey('$initialOffset-$initialOffsetX'),
    width: page.demoViewportWidth,
    child: ScrollableClient(
      verticalDetails: CoreScrollableDetails.vertical(initialOffset: initialOffset),
      horizontalDetails: CoreScrollableDetails.horizontal(initialOffset: initialOffsetX),
      builder: (context, offset, viewportSize, child) => _sheet(
        columnCount: page.demoColumnCount,
        rowCount: page.demoRowCount,
        headerTop: pinned ? page.demoPinnedTop(offset.dy) : 0,
        readout: page.demoReadoutOf(
          dx: offset.dx,
          dy: offset.dy,
          width: viewportSize.width,
          height: viewportSize.height,
        ),
      ),
    ),
  );
}

/// 폭과 높이를 정한 뷰포트 칸. [width] 는 logical px 의 최댓값이다.
Component _viewport({required double width, required Component child, Key? key}) => _box(
  key: key,
  width: width,
  height: page.demoViewportHeight,
  child: _framed(child),
);

/// 폭을 정한 칸. 좁은 무대에서는 줄어든다. [width] · [height] 는 logical px.
Component _box({required double width, required Component child, double? height, Key? key}) => div(
  key: key,
  styles: Styles(
    raw: {
      'width': 'min(100%, ${pinnedLengthCss(width)})',
      'min-width': '0',
      if (height != null) 'height': pinnedLengthCss(height),
    },
  ),
  [child],
);

/// 영역의 경계를 보이는 테두리 — 문서 장면의 장식이다. 부모의 크기를 채우고,
/// 자리를 차지하지 않게 `box-shadow` 로 그린다.
Component _framed(Component child) {
  final line = const CoreColor.token(CoreColors.outlineVariant).toValue();
  return div(
    styles: Styles(
      raw: {
        'height': '100%',
        'background-color': const CoreColor.token(CoreColors.surface).toValue(),
        'box-shadow': '0 0 0 ${strokeWidthCss(CoreStrokeWidth.stroke1)} $line',
      },
    ),
    [child],
  );
}

/// `Resizable` 칸의 글자.
Component _pane(String label) => div(
  classes: 'flex items-center justify-center w-full h-full',
  [Text(label).labelSmall.onSurfaceVariant],
);

/// `builder` 가 돌려주는 내용 — 머리글 한 줄과 본문 줄.
///
/// [headerTop] 은 머리글을 내용의 위에서 내려 놓는 거리(CSS px)이고,
/// [readout] 은 `builder` 가 받은 값을 적는 띠다. `offset` 과 같은 단위라
/// 두 위치는 `px` 로 적는다.
Component _sheet({
  required int columnCount,
  required int rowCount,
  double headerTop = 0,
  ({String text, double left, double top})? readout,
}) => div(
  attributes: const {'data-docs-part': 'content'},
  styles: Styles(
    raw: {'position': 'relative', 'width': pinnedLengthCss(columnCount * page.demoCellWidth)},
  ),
  [
    div(
      attributes: const {'data-docs-part': 'header'},
      styles: Styles(
        raw: {
          'display': 'flex',
          'position': 'relative',
          'top': '${headerTop}px',
          'background-color': const CoreColor.token(CoreColors.surfaceContainer).toValue(),
        },
      ),
      [
        for (var column = 1; column <= columnCount; column += 1)
          _cell(Text(page.demoHeaderLabel(column)).labelMedium.onSurface),
      ],
    ),
    for (var row = 1; row <= rowCount; row += 1)
      div(
        styles: const Styles(raw: {'display': 'flex'}),
        [
          for (var column = 1; column <= columnCount; column += 1)
            _cell(Text(page.demoCellLabel(row, column)).bodySmall.onSurface),
        ],
      ),
    if (readout != null)
      div(
        styles: Styles(
          raw: {
            'position': 'absolute',
            'left': '${readout.left}px',
            'top': '${readout.top}px',
            'display': 'flex',
            'align-items': 'center',
            'height': pinnedLengthCss(page.demoReadoutHeight),
            'padding': '0 ${spaceCss(CoreSpace.space8)}',
            'white-space': 'nowrap',
            'border-radius': radiusCss(CoreRadiusRole.control),
            'background-color': const CoreColor.token(CoreColors.primaryContainer).toValue(),
          },
        ),
        [Text(readout.text).labelSmall.onPrimaryContainer],
      ),
  ],
);

/// 폭과 높이가 정해진 칸 하나.
Component _cell(Component label) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-shrink': '0',
      'align-items': 'center',
      'justify-content': 'center',
      'width': pinnedLengthCss(page.demoCellWidth),
      'height': pinnedLengthCss(page.demoCellHeight),
    },
  ),
  [label],
);

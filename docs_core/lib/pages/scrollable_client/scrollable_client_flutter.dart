/// ScrollableClient 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="scrollable-client/...">` 가 읽는다. 같은 이름의 Web
/// 파일(`scrollable_client_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// 문서 앱은 장면을 높이 제한이 없는 세로 스크롤 안에 놓으므로, 모든
/// ScrollableClient 는 높이를 정한 상자에 둔다. 폭은 `maxWidth` 로 두어 좁은
/// 칸에서 줄어든다. `primary: false` 는 모바일에서 화면의
/// `PrimaryScrollController` 를 이어받지 않게 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'scrollable_client_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _scrollableClient;

/// 장면 이름(`scrollable-client/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'scrollable-client/anatomy': () => _viewport(
    width: page.sceneAnatomyViewportWidth,
    child: ScrollableClient(
      primary: false,
      builder: (context, offset, viewportSize, child) => _Sheet(
        columnCount: page.sceneAnatomyColumnCount,
        rowCount: page.sceneAnatomyRowCount,
        headerTop: page.demoPinnedTop(offset.dy),
      ),
    ),
  ),
  'scrollable-client/related-scroll-area': () => SizedBox(
    width: page.sceneScrollAreaWidth,
    child: _Frame(
      child: ScrollArea(
        scrollAreaStyle: const CoreScrollAreaStyle(maxHeight: page.sceneScrollAreaMaxHeight),
        child: Padding(
          padding: const EdgeInsets.all(CoreSpace.space8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 1; i <= page.sceneScrollAreaRowCount; i += 1)
                Text(page.sceneScrollAreaRowLabel(i)).bodySmall.onSurface,
            ],
          ),
        ),
      ),
    ),
  ),
  'scrollable-client/related-table': () => SizedBox(
    width: page.sceneTableWidth,
    child: Table(
      rows: [
        CoreTableRowData<Widget>.header(
          cells: [
            CoreTableCellData<Widget>(child: Text(page.sceneTableHeader.$1)),
            CoreTableCellData<Widget>(child: Text(page.sceneTableHeader.$2)),
          ],
        ),
        for (final (name, count) in page.sceneTableRows)
          CoreTableRowData<Widget>(
            cells: [
              CoreTableCellData<Widget>(child: Text(name)),
              CoreTableCellData<Widget>(child: Text(count)),
            ],
          ),
      ],
    ),
  ),
  'scrollable-client/related-resizable': () => SizedBox(
    width: page.sceneResizableWidth,
    height: page.sceneResizableHeight,
    child: _Frame(
      child: Resizable(
        panes: [
          CoreResizablePaneData<Widget>(content: _pane(page.sceneResizablePanes.$1)),
          CoreResizablePaneData<Widget>(content: _pane(page.sceneResizablePanes.$2)),
        ],
      ),
    ),
  ),
};

Widget _scrollableClient(Map<String, String> props, String? label) {
  final initialOffset = page.demoInitialOffsetOf(props);
  final pinned = page.demoPinsHeader(props);
  final initialOffsetX = page.demoInitialOffsetXOf(props);
  return _viewport(
    // initialOffset 은 처음 한 번만 적용되므로 속성이 바뀌면 새로 만든다.
    key: ValueKey('$initialOffset-$initialOffsetX'),
    width: page.demoViewportWidth,
    child: ScrollableClient(
      primary: false,
      verticalDetails: CoreScrollableDetails.vertical(initialOffset: initialOffset),
      horizontalDetails: CoreScrollableDetails.horizontal(initialOffset: initialOffsetX),
      builder: (context, offset, viewportSize, child) => _Sheet(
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

/// 높이를 정한 뷰포트 칸. [width] 는 테두리를 뺀 폭의 최댓값이다.
Widget _viewport({required double width, required Widget child, Key? key}) => ConstrainedBox(
  key: key,
  constraints: BoxConstraints(maxWidth: width + CoreStrokeWidth.stroke1 * 2),
  child: _Frame(
    child: SizedBox(height: page.demoViewportHeight, child: child),
  ),
);

/// `Resizable` 칸의 글자.
Widget _pane(String label) => Center(child: Text(label).labelSmall.onSurfaceVariant);

/// 영역의 경계를 보이는 테두리 — 문서 장면의 장식이다.
class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.resolve(const CoreColor.token(CoreColors.surface)).toValue(),
        border: Border.all(color: scheme.resolve(const CoreColor.token(CoreColors.outlineVariant)).toValue()),
      ),
      child: child,
    );
  }
}

/// `builder` 가 돌려주는 내용 — 머리글 한 줄과 본문 줄.
///
/// ScrollableClient 는 내용을 두 축 모두 길이 제한 없이 놓으므로, 모든 칸이
/// 크기를 직접 가진다.
class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.columnCount,
    required this.rowCount,
    this.headerTop = 0,
    this.readout,
  });

  final int columnCount;
  final int rowCount;

  /// 머리글을 내용의 위에서 내려 놓는 거리.
  final double headerTop;

  /// `builder` 가 받은 값을 적는 띠. `null` 이면 그리지 않는다.
  final ({String text, double left, double top})? readout;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final note = readout;
    return Stacks(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: page.demoCellHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var row = 1; row <= rowCount; row += 1)
                _row([
                  for (var column = 1; column <= columnCount; column += 1)
                    Text(page.demoCellLabel(row, column)).bodySmall.onSurface,
                ]),
            ],
          ),
        ),
        Position(
          top: headerTop,
          left: 0,
          child: ColoredBox(
            color: scheme.resolve(const CoreColor.token(CoreColors.surfaceContainer)).toValue(),
            child: _row([
              for (var column = 1; column <= columnCount; column += 1)
                Text(page.demoHeaderLabel(column)).labelMedium.onSurface,
            ]),
          ),
        ),
        if (note != null)
          Position(
            left: note.left,
            top: note.top,
            height: page.demoReadoutHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.resolve(const CoreColor.token(CoreColors.primaryContainer)).toValue(),
                borderRadius: const BorderRadius.all(Radius.circular(CoreRadiusRole.control)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: CoreSpace.space8),
                child: Center(widthFactor: 1, child: Text(note.text).labelSmall.onPrimaryContainer),
              ),
            ),
          ),
      ],
    );
  }

  /// 폭과 높이가 정해진 칸을 가로로 늘어놓은 한 줄.
  Widget _row(List<Widget> labels) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final label in labels)
        SizedBox(
          width: page.demoCellWidth,
          height: page.demoCellHeight,
          child: Center(child: label),
        ),
    ],
  );
}

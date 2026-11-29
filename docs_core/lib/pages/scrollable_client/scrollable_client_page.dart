/// ScrollableClient 페이지 — 플레이그라운드와 미리보기가 같이 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `scrollable_client_web.dart` · `scrollable_client_flutter.dart` 가
/// 그린다. 이 폴더는 `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// ScrollableClient 는 크기가 정해진 자리가 있어야 그려지고, 스크롤할 것이
/// 있어야 보인다. 그래서 모든 장면은 뷰포트의 높이를 정하고, 그보다 큰 표
/// 모양의 내용을 `builder` 에서 돌려준다.
///
/// 플레이그라운드의 속성은 셋이다 — `initialOffset`(세로 축의 처음 위치),
/// `initialOffsetX`(가로 축의 처음 위치), `pinned`(`builder` 의 `offset` 으로
/// 머리글을 위에 두는가).
///
/// Flutter 의 `primary` 와 머리글을 놓는 코드(`Stacks` · `div`)가 두 플랫폼에서
/// 달라 `webCode` 를 따로 둔다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/scrollable-client.md`.
const String slug = 'scrollable-client';

/// 플레이그라운드 뷰포트의 폭(logical px). 좁은 칸에서는 줄어든다.
const double demoViewportWidth = 280;

/// 플레이그라운드와 구조 장면의 뷰포트 높이.
const double demoViewportHeight = CoreSpace.space240;

/// 내용 한 칸의 폭.
const double demoCellWidth = CoreSpace.space80;

/// 내용 한 칸(머리글 포함)의 높이.
const double demoCellHeight = CoreSpace.space32;

/// 플레이그라운드 내용의 열 수 — 뷰포트보다 넓다.
const int demoColumnCount = 8;

/// 플레이그라운드 내용의 줄 수 — 뷰포트보다 높다.
const int demoRowCount = 12;

/// 플레이그라운드에서 고를 수 있는 0 이 아닌 `initialOffset`.
const double demoInitialOffset = CoreSpace.space96;

/// 가로 축에서 고를 수 있는 0 이 아닌 `initialOffset` — 한 열의 폭.
const double demoInitialOffsetX = demoCellWidth;

/// `offset` · `viewportSize` 를 적는 띠의 높이.
const double demoReadoutHeight = CoreSpace.space24;

/// 보이는 영역의 아래 끝에서 띠의 위 끝까지의 거리.
const double demoReadoutInset = CoreSpace.space40;

/// 머리글 [column] 번째 칸의 글자.
String demoHeaderLabel(int column) => '열 $column';

/// [row] 줄 [column] 열 칸의 글자.
String demoCellLabel(int row, int column) => '$row-$column';

/// 속성의 `initialOffset` — 고를 수 있는 값이 아니면 위젯의 기본값(0).
double demoInitialOffsetOf(Map<String, String> props) =>
    props['initialOffset'] == '${demoInitialOffset.toInt()}' ? demoInitialOffset : 0;

/// 속성의 `initialOffsetX` — 고를 수 있는 값이 아니면 위젯의 기본값(0).
double demoInitialOffsetXOf(Map<String, String> props) =>
    props['initialOffsetX'] == '${demoInitialOffsetX.toInt()}' ? demoInitialOffsetX : 0;

/// 속성의 `pinned` — 머리글을 보이는 영역의 위에 두는가.
bool demoPinsHeader(Map<String, String> props) => previewFlag(props, 'pinned');

/// 위에 둔 머리글의 위치. 끝을 넘겨 튕기는 동안의 음수 위치는 0 으로 둔다.
double demoPinnedTop(double offsetDy) => offsetDy < 0 ? 0 : offsetDy;

/// `builder` 가 받은 값을 적는 띠 — 글자와 내용 안에서의 위치.
///
/// 크기를 아직 모르면(`viewportSize` 의 높이가 0) `null` 이라 그리지 않는다.
({String text, double left, double top})? demoReadoutOf({
  required double dx,
  required double dy,
  required double width,
  required double height,
}) {
  if (height <= 0) return null;
  return (
    text: 'offset ${dx.round()}, ${dy.round()} · viewportSize ${width.round()} × ${height.round()}',
    left: dx + CoreSpace.space8,
    top: dy + height - demoReadoutInset,
  );
}

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'initialOffset': '96', 'initialOffsetX': '0', 'pinned': 'true'},
  controls: [
    DocsPlaygroundChoice(label: '세로 initialOffset', prop: 'initialOffset', options: ['0', '96'], segmented: true),
    DocsPlaygroundChoice(label: '가로 initialOffset', prop: 'initialOffsetX', options: ['0', '80'], segmented: true),
    DocsPlaygroundFlag(label: '머리글 위에 두기', on: {'pinned': 'true'}),
  ],
  code: _flutterCode,
  webCode: _webCode,
);

/// 크기 표. ScrollableClient 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

// ─── 장면 ───────────────────────────────────────────────────

/// `scrollable-client/anatomy` 뷰포트의 폭. 내용의 폭보다 조금 넓다.
const double sceneAnatomyViewportWidth = CoreSpace.space256;

/// `scrollable-client/anatomy` 내용의 열 수.
const int sceneAnatomyColumnCount = 3;

/// `scrollable-client/anatomy` 내용의 줄 수.
const int sceneAnatomyRowCount = 8;

/// `scrollable-client/related-scroll-area` 상자의 폭.
const double sceneScrollAreaWidth = CoreSpace.space160;

/// `scrollable-client/related-scroll-area` 의 `maxHeight`.
const double sceneScrollAreaMaxHeight = CoreSpace.space96;

/// `scrollable-client/related-scroll-area` 목록의 줄 수.
const int sceneScrollAreaRowCount = 8;

/// `scrollable-client/related-scroll-area` 의 [index] 번째 글자.
String sceneScrollAreaRowLabel(int index) => '항목 $index';

/// `scrollable-client/related-table` 표의 폭.
const double sceneTableWidth = CoreSpace.space192;

/// `scrollable-client/related-table` 의 머리글 두 칸.
const (String, String) sceneTableHeader = ('품목', '수량');

/// `scrollable-client/related-table` 의 본문 줄.
const List<(String, String)> sceneTableRows = [('연필', '12'), ('공책', '4')];

/// `scrollable-client/related-resizable` 상자의 폭.
const double sceneResizableWidth = CoreSpace.space200;

/// `scrollable-client/related-resizable` 상자의 높이.
const double sceneResizableHeight = CoreSpace.space96;

/// `scrollable-client/related-resizable` 의 두 칸 글자.
const (String, String) sceneResizablePanes = ('목록', '상세');

// ─── 플레이그라운드 코드 ─────────────────────────────────────

/// 기본값과 다른 파라미터 줄 — 두 플랫폼이 같은 이름을 쓴다.
List<String> _clientLines(Map<String, String> props) {
  final initialOffset = demoInitialOffsetOf(props);
  final initialOffsetX = demoInitialOffsetXOf(props);
  return [
    if (initialOffset != 0) ...[
      'verticalDetails: const CoreScrollableDetails.vertical(',
      '  initialOffset: CoreSpace.space${initialOffset.toInt()},',
      '),',
    ],
    if (initialOffsetX != 0) ...[
      'horizontalDetails: const CoreScrollableDetails.horizontal(',
      '  initialOffset: CoreSpace.space${initialOffsetX.toInt()},',
      '),',
    ],
  ];
}

/// `builder` 가 받은 값을 적는 글자 — 두 플랫폼 코드가 같이 쓴다.
const List<String> _readoutTextLines = [
  r"'offset ${offset.dx.round()}, ${offset.dy.round()} · '",
  r"'viewportSize ${viewportSize.width.round()} × '",
  r"'${viewportSize.height.round()}',",
];

String _flutterCode(Map<String, String> props, String? label) {
  final top = demoPinsHeader(props) ? 'offset.dy < 0 ? 0 : offset.dy' : '0';
  return [
    '// header(높이 32) · body 는 직접 만든 위젯입니다. header 에는 바탕색을 둡니다.',
    '// 미리보기의 띠에 칠한 바탕색은 생략했습니다.',
    'SizedBox(',
    '  width: ${demoViewportWidth.toInt()},',
    '  height: CoreSpace.space${demoViewportHeight.toInt()},',
    '  child: ScrollableClient(',
    '    primary: false,',
    for (final line in _clientLines(props)) '    $line',
    '    builder: (context, offset, viewportSize, child) => Stacks(',
    '      children: [',
    '        Padding(',
    '          padding: const EdgeInsets.only(top: CoreSpace.space${demoCellHeight.toInt()}),',
    '          child: body,',
    '        ),',
    '        Position(',
    '          top: $top,',
    '          left: 0,',
    '          child: header,',
    '        ),',
    '        if (viewportSize.height > 0)',
    '          Position(',
    '            left: offset.dx + CoreSpace.space8,',
    '            top: offset.dy + viewportSize.height - CoreSpace.space${demoReadoutInset.toInt()},',
    '            child: Text(',
    for (final line in _readoutTextLines) '              $line',
    '            ).labelSmall,',
    '          ),',
    '      ],',
    '    ),',
    '  ),',
    ')',
  ].join('\n');
}

String _webCode(Map<String, String> props, String? label) {
  return [
    '// header(높이 32) · body 는 직접 만든 컴포넌트입니다. header 에는 바탕색을 둡니다.',
    '// 미리보기의 띠에 칠한 바탕색은 생략했습니다.',
    'div(',
    '  styles: Styles(',
    '    raw: {',
    "      'width': '${demoViewportWidth.toInt()}px',",
    "      'max-width': '100%',",
    "      'height': '${demoViewportHeight.toInt()}px',",
    '    },',
    '  ),',
    '  [',
    '    ScrollableClient(',
    for (final line in _clientLines(props)) '      $line',
    '      builder: (context, offset, viewportSize, child) => div(',
    "        styles: Styles(raw: {'position': 'relative', 'width': 'max-content'}),",
    '        [',
    if (demoPinsHeader(props)) ...[
      '          div(',
      '            styles: Styles(',
      '              raw: {',
      "                'position': 'relative',",
      r"                'top': '${offset.dy < 0 ? 0 : offset.dy}px',",
      '              },',
      '            ),',
      '            [header],',
      '          ),',
    ] else
      '          header,',
    '          body,',
    '          if (viewportSize.height > 0)',
    '            div(',
    '              styles: Styles(',
    '                raw: {',
    "                  'position': 'absolute',",
    r"                  'left': '${offset.dx + CoreSpace.space8}px',",
    "                  'top': '\${offset.dy + viewportSize.height - CoreSpace.space${demoReadoutInset.toInt()}}px',",
    '                },',
    '              ),',
    '              [',
    '                Text(',
    for (final line in _readoutTextLines) '                  $line',
    '                ).labelSmall,',
    '              ],',
    '            ),',
    '        ],',
    '      ),',
    '    ),',
    '  ],',
    ')',
  ].join('\n');
}

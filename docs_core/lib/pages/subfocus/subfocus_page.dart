/// SubfocusScope 페이지 — 플레이그라운드와 장면이 함께 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `subfocus_web.dart` · `subfocus_flutter.dart` 가 그린다. 이 폴더는
/// `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// SubfocusScope 는 자기 겉모습이 없고 항목의 배치도 정하지 않는다. 그래서
/// 플레이그라운드는 `orientation` 에 맞춰 항목을 세로 · 가로 · 2×2 격자로
/// 놓는다. 속성은 둘이다 — `orientation` 과 `enabled`(둘째 항목에만 준다).
/// 비활성 항목은 겉모습이 같으므로 둘째 항목의 글자를 바꿔 알아보게 한다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/subfocus.md`.
const String slug = 'subfocus';

/// 플레이그라운드 항목의 폭(logical px). 폭이 모두 같아야 격자의 열이 맞는다.
/// 가로로 놓은 셋이 좁은 미리보기 칸에도 들어가는 폭이다.
const double kSubfocusItemWidth = CoreSize.size64;

/// 플레이그라운드 항목 카드의 안쪽 여백(logical px).
const double kSubfocusItemPadding = CoreSpace.space8;

/// 플레이그라운드에서 `enabled: false` 를 준 둘째 항목의 글자.
const String kSubfocusSkippedLabel = '제외';

/// `subfocus/anatomy` 장면의 폭(logical px).
const double kSubfocusAnatomyWidth = 200;

/// `subfocus/anatomy` 장면의 항목 — `focusId` 와 글자.
const List<(String, String)> kSubfocusAnatomyItems = [('a', '항목 A'), ('b', '항목 B')];

/// `subfocus/states` 장면의 세 칸 설명.
const List<String> kSubfocusStateCaptions = ['쉬는 항목', '키보드로 온 항목', 'enabled: false'];

/// 상태 · 링 모서리 장면의 카드 글자.
const String kSubfocusStateLabel = '항목';

/// `subfocus/states` 장면의 카드 폭(logical px).
const double kSubfocusStateWidth = 96;

/// `subfocus/grid-move` 장면의 격자 글자 — 놓는 순서대로.
const List<String> kSubfocusGridLabels = ['A', 'B', 'C', 'D'];

/// `subfocus/grid-move` 장면의 두 격자 — 설명과 링을 그릴 항목의 순번.
const List<(String, int)> kSubfocusGridFrames = [('B에 있을 때', 1), ('↓ 를 누른 뒤', 2)];

/// `subfocus/grid-move` 장면의 카드 폭(logical px).
const double kSubfocusGridWidth = 72;

/// `subfocus/ring-radius` 장면의 두 칸 — 설명과 `focusRingRadius`.
const List<(String, CoreBorderRadius)> kSubfocusRingFrames = [
  ('radius4 (기본값)', CoreSubfocusStyle.defaultFocusRingRadius),
  ('radius16', CoreBorderRadius.all(CoreRadius.radius16)),
];

/// `subfocus/ring-radius` 장면의 카드 폭(logical px).
const double kSubfocusRingWidth = 120;

/// `subfocus/related-clickable` 장면의 글자.
const String kSubfocusClickableLabel = '누를 수 있는 영역';

/// `subfocus/related-focus-outline` 장면의 글자.
const String kSubfocusOutlineLabel = '포커스 링';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'orientation': 'vertical'},
  controls: [
    DocsPlaygroundChoice(
      label: 'orientation',
      prop: 'orientation',
      options: ['vertical', 'horizontal', 'both'],
      segmented: true,
    ),
    DocsPlaygroundFlag(label: '둘째 항목 enabled: false', on: {'enabled': 'false'}),
  ],
  code: _subfocusCode,
  webCode: _subfocusWebCode,
);

/// 크기 표. 크기 축이 없는 컴포넌트는 `null`.
///
/// Subfocus 에는 크기 행(`defaultsBySize`)이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

/// 속성의 `orientation` — 없거나 모르는 값은 위젯의 기본값.
CoreSubfocusOrientation subfocusPreviewOrientation(Map<String, String> props) => previewEnum(
  CoreSubfocusOrientation.values,
  props['orientation'],
  CoreSubfocusOrientation.defaultOrientation,
);

/// [orientation] 을 고른 미리보기가 한 줄에 놓는 항목 수.
int subfocusPreviewColumns(CoreSubfocusOrientation orientation) => switch (orientation) {
  CoreSubfocusOrientation.vertical => 1,
  CoreSubfocusOrientation.horizontal => 3,
  CoreSubfocusOrientation.both => 2,
};

/// 플레이그라운드의 항목 — `focusId` · 글자 · `enabled`.
///
/// `both` 는 2×2 격자가 되도록 넷, 나머지는 셋이다.
List<(String, String, bool)> subfocusPreviewItems(Map<String, String> props) {
  final secondEnabled = previewFlag(props, 'enabled', fallback: true);
  return [
    ('a', 'A', true),
    ('b', secondEnabled ? 'B' : kSubfocusSkippedLabel, secondEnabled),
    ('c', 'C', true),
    if (subfocusPreviewOrientation(props) == CoreSubfocusOrientation.both) ('d', 'D', true),
  ];
}

String _subfocusCode(Map<String, String> props, String? label) {
  final orientation = subfocusPreviewOrientation(props);
  final items = subfocusPreviewItems(props);
  if (orientation != CoreSubfocusOrientation.both) {
    final flex = orientation == CoreSubfocusOrientation.horizontal ? 'Row' : 'Column';
    return _scopeCode(orientation, _flexLines(flex, [for (final item in items) ..._flutterItemLines(item)]));
  }
  final columns = subfocusPreviewColumns(orientation);
  return _scopeCode(
    orientation,
    _flexLines('Column', [
      for (var start = 0; start < items.length; start += columns)
        ..._flexLines('Row', [
          for (final item in items.skip(start).take(columns)) ..._flutterItemLines(item),
        ]),
    ]),
  );
}

String _subfocusWebCode(Map<String, String> props, String? label) {
  final orientation = subfocusPreviewOrientation(props);
  final columns = subfocusPreviewColumns(orientation);
  return _scopeCode(orientation, [
    'div(',
    '  [',
    for (final item in subfocusPreviewItems(props))
      for (final line in _webItemLines(item)) '    $line',
    '  ],',
    '  styles: Styles(',
    '    raw: {',
    "      'display': 'grid',",
    "      'grid-template-columns': 'repeat($columns, minmax(0, \${pinnedLengthCss(${kSubfocusItemWidth.toInt()})}))',",
    "      'gap': spaceCss(CoreSpace.space8),",
    '    },',
    '  ),',
    '),',
  ]);
}

/// `SubfocusScope(...)` — [childLines] 는 `child` 에 넣는 위젯의 줄이다.
String _scopeCode(CoreSubfocusOrientation orientation, List<String> childLines) {
  final lines = [
    if (orientation != CoreSubfocusOrientation.defaultOrientation)
      'orientation: CoreSubfocusOrientation.${orientation.name},',
    'child: ${childLines.first}',
    ...childLines.skip(1),
  ];
  return 'SubfocusScope(\n${lines.map((line) => '  $line').join('\n')}\n)';
}

/// Flutter 의 `Row` · `Column` 한 덩어리.
List<String> _flexLines(String flex, List<String> children) => [
  '$flex(',
  '  mainAxisSize: MainAxisSize.min,',
  '  spacing: CoreSpace.space8,',
  '  children: [',
  for (final line in children) '    $line',
  '  ],',
  '),',
];

List<String> _flutterItemLines((String, String, bool) item) {
  final (focusId, text, enabled) = item;
  return [
    'Subfocus(',
    "  focusId: '$focusId',",
    if (!enabled) '  enabled: false,',
    '  child: SizedBox(',
    '    width: ${kSubfocusItemWidth.toInt()},',
    '    child: Card(',
    '      variant: CoreCardVariant.outlined,',
    '      cardStyle: CoreCardStyle(padding: CoreEdgeInsets.all(CoreSpace.space${kSubfocusItemPadding.toInt()})),',
    "      child: Text('$text'),",
    '    ),',
    '  ),',
    '),',
  ];
}

List<String> _webItemLines((String, String, bool) item) {
  final (focusId, text, enabled) = item;
  return [
    'Subfocus(',
    "  focusId: '$focusId',",
    if (!enabled) '  enabled: false,',
    '  child: Card(',
    '    variant: CoreCardVariant.outlined,',
    '    cardStyle: CoreCardStyle(',
    '      sizing: CoreCardSizing.expand,',
    '      padding: CoreEdgeInsets.all(CoreSpace.space${kSubfocusItemPadding.toInt()}),',
    '    ),',
    "    child: Text('$text'),",
    '  ),',
    '),',
  ];
}

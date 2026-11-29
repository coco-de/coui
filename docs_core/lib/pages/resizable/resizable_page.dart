/// Resizable 페이지 — 플레이그라운드와 장면의 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `resizable_web.dart` · `resizable_flutter.dart` 가 그린다. 이 폴더는
/// `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// Resizable 은 부모를 채우므로 모든 미리보기는 크기를 정한 테두리 상자 안에
/// 둔다. 상자의 크기와 패널의 이름 · 비율은 이 파일 한 곳에 두어 두 플랫폼이
/// 같은 그림을 그린다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/resizable.md`.
const String slug = 'resizable';

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'direction': 'horizontal'},
  controls: [
    DocsPlaygroundChoice(label: 'direction', prop: 'direction', options: ['horizontal', 'vertical'], segmented: true),
    DocsPlaygroundFlag(label: 'showDragHandle', on: {'showDragHandle': 'true'}),
    DocsPlaygroundFlag(label: 'optionalDivider', on: {'optionalDivider': 'true'}),
  ],
  code: _resizableCode,
  webCode: _resizableWebCode,
);

/// 크기 표. 크기 축이 없는 컴포넌트는 `null`.
DocsSizeSpec Function()? get sizeSpec => null;

/// 속성의 `direction` → 분할 방향. 없거나 모르는 값은 좌우 분할.
CoreResizableDirection previewDirection(Map<String, String> props) =>
    props['direction'] == 'vertical' ? CoreResizableDirection.vertical : CoreResizableDirection.horizontal;

/// 속성의 `showDragHandle` 이 켜졌는가. 없거나 모르는 값은 끔(생성자 기본값).
bool previewShowDragHandle(Map<String, String> props) => props['showDragHandle'] == 'true';

/// 속성의 `optionalDivider` 가 켜졌는가. 없거나 모르는 값은 끔(생성자 기본값).
bool previewOptionalDivider(Map<String, String> props) => props['optionalDivider'] == 'true';

/// 장면의 패널 하나 — 이름, 처음 비율, 최소 비율(없으면 `null`).
typedef ResizableScenePane = ({String label, double initialSize, double? minSize});

/// 장면 상자의 폭(logical px). 부모가 더 좁으면 그만큼 줄어든다.
const double sceneWidth = 360;

/// 장면 상자의 기본 높이.
const double sceneHeight = CoreSpace.space192;

/// 구조 장면의 높이 — 위쪽 번호가 놓일 자리를 남긴다.
const double sceneAnatomyHeight = CoreSpace.space160;

/// `resizable/optional-divider` 장면의 상자 하나의 높이.
const double smallSceneHeight = CoreSpace.space96;

/// `resizable/split-in-split` 장면의 높이.
const double splitInSplitHeight = CoreSpace.space224;

/// 플레이그라운드 · 구조 · 드래그 핸들 장면의 두 패널.
const List<ResizableScenePane> basicPanes = [
  (label: '영역 1', initialSize: 0.4, minSize: null),
  (label: '영역 2', initialSize: 0.6, minSize: null),
];

/// `resizable/three-panes` 장면의 세 패널.
const List<ResizableScenePane> threePanes = [
  (label: '탐색', initialSize: 0.25, minSize: 0.15),
  (label: '편집', initialSize: 0.5, minSize: 0.3),
  (label: '속성', initialSize: 0.25, minSize: 0.15),
];

/// `resizable/optional-divider` 장면의 두 줄 — 설명과 `optionalDivider` 값.
const List<(String, bool)> optionalDividerRows = [
  ('기본값 (optionalDivider: false)', false),
  ('optionalDivider: true', true),
];

/// `resizable/split-in-split` 장면의 왼쪽 패널.
const ResizableScenePane splitSidebarPane = (label: '탐색기', initialSize: 0.3, minSize: 0.2);

/// `resizable/split-in-split` 장면의 오른쪽 패널이 차지하는 비율.
const double splitMainSize = 0.7;

/// `resizable/split-in-split` 장면의 오른쪽 패널을 위아래로 나눈 두 패널.
const List<ResizableScenePane> splitStackPanes = [
  (label: '에디터', initialSize: 0.65, minSize: 0.3),
  (label: '터미널', initialSize: 0.35, minSize: 0.2),
];

/// `resizable/do-min-size` 장면 — 두 패널 모두 최소 비율이 있다.
const List<ResizableScenePane> minSizePanes = [
  (label: '목록', initialSize: 0.35, minSize: 0.25),
  (label: '내용', initialSize: 0.65, minSize: 0.4),
];

/// `resizable/dont-many-panes` 장면 — 다섯 칸으로 나눈 예.
const List<ResizableScenePane> manyPanes = [
  (label: '패널 1', initialSize: 0.2, minSize: null),
  (label: '패널 2', initialSize: 0.2, minSize: null),
  (label: '패널 3', initialSize: 0.2, minSize: null),
  (label: '패널 4', initialSize: 0.2, minSize: null),
  (label: '패널 5', initialSize: 0.2, minSize: null),
];

/// 켠 속성만 적는 생성자 줄.
List<String> _optionLines(Map<String, String> props) => [
  if (previewDirection(props) == CoreResizableDirection.vertical) 'direction: CoreResizableDirection.vertical,',
  if (previewShowDragHandle(props)) 'showDragHandle: true,',
  if (previewOptionalDivider(props)) 'optionalDivider: true,',
];

String _resizableCode(Map<String, String> props, String? label) => [
  'SizedBox(',
  '  height: CoreSpace.space192,',
  '  child: Resizable(',
  for (final line in _optionLines(props)) '    $line',
  '    panes: [',
  for (final pane in basicPanes) ...[
    '      CoreResizablePaneData(',
    "        content: Center(child: Text('${pane.label}').labelMedium.onSurfaceVariant),",
    '        initialSize: ${pane.initialSize},',
    '      ),',
  ],
  '    ],',
  '  ),',
  ')',
].join('\n');

String _resizableWebCode(Map<String, String> props, String? label) => [
  'div(',
  '  [',
  '    Resizable(',
  for (final line in _optionLines(props)) '      $line',
  '      panes: [',
  for (final pane in basicPanes) ...[
    '        CoreResizablePaneData(',
    '          content: div(',
    "            [Text('${pane.label}').labelMedium.onSurfaceVariant],",
    "            classes: 'flex h-full items-center justify-center',",
    '          ),',
    '          initialSize: ${pane.initialSize},',
    '        ),',
  ],
  '      ],',
  '    ),',
  '  ],',
  r"  styles: Styles(raw: {'height': '${CoreSpace.space192}px'}),",
  ')',
].join('\n');

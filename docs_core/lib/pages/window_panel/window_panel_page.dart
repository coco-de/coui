/// WindowPanel 페이지 — 플레이그라운드와 미리보기가 같이 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `window_panel_web.dart` · `window_panel_flutter.dart` 가 그린다.
/// 이 폴더는 `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// 모든 패널은 폭을 정한 상자 안에 둔다. Flutter 의 타이틀 바는 남는 폭을
/// 제목에 나눠 주므로 폭이 정해지지 않은 곳에는 놓을 수 없다.
///
/// 폭을 주는 둘레의 코드가 플랫폼마다 다르고, 본문도 다르다(Flutter 는
/// `Align` 으로 왼쪽 위에 붙인다). 그래서 `webCode` 를 따로 둔다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/window-panel.md`.
const String slug = 'window-panel';

/// 플레이그라운드와 장면의 패널 폭(logical px).
const double panelWidth = CoreSpace.space256 + CoreSpace.space32;

/// 구조 장면과 카드 장면의 패널 폭.
const double compactWidth = CoreSpace.space256;

/// 구조 장면의 패널 높이. 번호끼리 겹치지 않게 높이를 정한다.
const double anatomyHeight = CoreSpace.space136;

/// 높이를 정한 패널의 높이.
const double fixedHeight = CoreSpace.space160;

/// 패널 제목.
const String title = '편집기';

/// 패널 본문.
const String body = '패널 내용';

/// `actions` 슬롯에 넣는 버튼.
const String saveLabel = '저장';

/// 구조 장면의 본문.
const String anatomyBody = '본문 영역';

/// 상태 장면의 펼친 패널.
const String openTitle = '펼침';

/// 펼친 패널의 본문.
const String openBody = '본문이 보입니다';

/// 상태 장면의 최소화한 패널.
const String minimizedTitle = '최소화';

/// 최소화한 패널의 본문. 최소화한 동안에는 보이지 않는다.
const String minimizedBody = '접힌 본문';

/// 상태 장면의 콜백을 비운 패널.
const String disabledTitle = '콜백 없음';

/// 콜백을 비운 패널의 본문.
const String disabledBody = '버튼이 모두 비활성입니다';

/// 내용 높이를 따르는 패널의 제목.
const String naturalTitle = '내용 높이';

/// 내용 높이를 따르는 패널의 본문 줄.
const List<String> naturalLines = ['첫째 줄', '둘째 줄'];

/// 높이를 정한 패널의 제목.
const String scrollTitle = '높이 160';

/// 높이를 정한 패널의 본문 줄 — 패널보다 길어 스크롤된다.
const List<String> scrollLines = ['항목 1', '항목 2', '항목 3', '항목 4', '항목 5', '항목 6', '항목 7', '항목 8'];

/// 카드 장면의 패널 제목.
const String settingsTitle = '설정';

/// 콜백을 연결한 카드의 본문.
const String doCallbackBody = '닫기 콜백을 연결했습니다';

/// 콜백을 빠뜨린 카드의 본문.
const String dontCallbackBody = '콜백이 없습니다';

/// 닫기 버튼만 바꾼 카드의 본문.
const String closeStyleBody = '닫기 아이콘만 바꿨습니다';

/// `controlButtonStyle` 만 바꾼 카드의 본문.
const String controlStyleBody = '닫기 아이콘은 그대로입니다';

/// 닫기 버튼의 아이콘 색만 바꾼다.
const CoreWindowPanelStyle closeAccentStyle = CoreWindowPanelStyle(
  closeButtonStyle: CoreButtonStyle(foregroundColor: CoreColor.token(CoreColors.error)),
);

/// 최소화 · 최대화 버튼의 아이콘 색을 바꾼다. 닫기 버튼에는 닿지 않는다.
const CoreWindowPanelStyle controlAccentStyle = CoreWindowPanelStyle(
  controlButtonStyle: CoreButtonStyle(foregroundColor: CoreColor.token(CoreColors.error)),
);

/// 최소화 버튼을 보이는가.
bool playgroundMinimizable(Map<String, String> props) => previewFlag(props, 'minimizable');

/// 최대화 버튼을 보이는가.
bool playgroundMaximizable(Map<String, String> props) => previewFlag(props, 'maximizable');

/// 닫기 버튼을 보이는가. 위젯의 기본값처럼 `true` 다.
bool playgroundClosable(Map<String, String> props) => previewFlag(props, 'closable', fallback: true);

/// 처음부터 최소화한 상태인가.
bool playgroundMinimized(Map<String, String> props) => previewFlag(props, 'isMinimized');

/// `actions` 슬롯에 버튼을 넣는가.
bool playgroundActions(Map<String, String> props) => previewFlag(props, 'actions');

/// 컨트롤 버튼에 콜백을 연결하는가.
bool playgroundCallbacks(Map<String, String> props) => previewFlag(props, 'callbacks', fallback: true);

/// 패널의 높이를 [fixedHeight] 로 정하는가.
bool playgroundFixedHeight(Map<String, String> props) => props['height'] == 'fixed';

/// 최소화 버튼이 `isMinimized` 를 뒤집을 수 있는가.
bool playgroundTogglesMinimized(Map<String, String> props) =>
    playgroundMinimizable(props) && playgroundCallbacks(props);

/// 미리보기가 가진 최소화 상태를 처음부터 다시 잡아야 하는 조합을 가리키는 글자.
String playgroundStateKey(Map<String, String> props) =>
    '${playgroundMinimized(props)}-${playgroundTogglesMinimized(props)}';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'minimizable': 'true', 'maximizable': 'true'},
  controls: [
    DocsPlaygroundFlag(label: '최소화 버튼', on: {'minimizable': 'true'}),
    DocsPlaygroundFlag(label: '최대화 버튼', on: {'maximizable': 'true'}),
    DocsPlaygroundFlag(label: '닫기 버튼 끄기', on: {'closable': 'false'}),
    DocsPlaygroundFlag(label: '최소화한 상태', on: {'isMinimized': 'true'}),
    DocsPlaygroundFlag(label: 'actions 슬롯', on: {'actions': 'true'}),
    DocsPlaygroundFlag(label: '콜백 빼기', on: {'callbacks': 'false'}),
    DocsPlaygroundFlag(label: '높이 160 고정', on: {'height': 'fixed'}),
  ],
  code: _flutterCode,
  webCode: _webCode,
);

/// 크기 표. WindowPanel 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

/// 코드에 적는 수 — 정수는 소수점 없이.
String _number(double value) => value == value.roundToDouble() ? '${value.toInt()}' : '$value';

/// 패널 하나의 코드. [web] 이면 본문과 높이를 Web 의 방식으로 적는다.
List<String> _panelLines(Map<String, String> props, {required bool web}) {
  final minimizable = playgroundMinimizable(props);
  final maximizable = playgroundMaximizable(props);
  final closable = playgroundClosable(props);
  final callbacks = playgroundCallbacks(props);
  final toggles = playgroundTogglesMinimized(props);
  return [
    'WindowPanel(',
    if (web && playgroundFixedHeight(props)) "  css: const Styles(raw: {'height': '100%'}),",
    "  title: const Text('$title'),",
    if (playgroundActions(props)) ...[
      '  actions: Button(',
      '    variant: CoreButtonVariant.ghost,',
      '    size: CoreComponentSize.xs,',
      '    onPressed: () {},',
      "    child: const Text('$saveLabel'),",
      '  ),',
    ],
    if (!closable) '  closable: false,',
    if (minimizable) '  minimizable: true,',
    if (maximizable) '  maximizable: true,',
    if (toggles) '  isMinimized: isMinimized,' else if (playgroundMinimized(props)) '  isMinimized: true,',
    if (toggles) '  onMinimize: () => setState(() => isMinimized = !isMinimized),',
    if (callbacks && maximizable) '  onMaximize: () {},',
    if (callbacks && closable) '  onClose: () {},',
    if (web)
      "  child: const Text('$body'),"
    else ...[
      '  child: const Align(',
      '    alignment: Alignment.topLeft,',
      "    child: Text('$body'),",
      '  ),',
    ],
    ')',
  ];
}

/// `isMinimized` 를 뒤집는 코드에는 그 값을 가진 필드를 한 줄로 알린다.
List<String> _stateLines(Map<String, String> props) => [
  if (playgroundTogglesMinimized(props)) '// State 의 필드: bool isMinimized = ${playgroundMinimized(props)};',
];

String _flutterCode(Map<String, String> props, String? label) => [
  ..._stateLines(props),
  'SizedBox(',
  '  width: ${_number(panelWidth)},',
  if (playgroundFixedHeight(props)) '  height: ${_number(fixedHeight)},',
  '  child: ${_panelLines(props, web: false).join('\n  ')},',
  ')',
].join('\n');

String _webCode(Map<String, String> props, String? label) {
  // 16px = 1rem.
  final sizes = [
    "'width': '${_number(panelWidth / 16)}rem'",
    "'max-width': '100%'",
    if (playgroundFixedHeight(props)) "'height': '${_number(fixedHeight / 16)}rem'",
  ];
  return [
    ..._stateLines(props),
    'div(',
    '  styles: Styles(raw: {${sizes.join(', ')}}),',
    '  [',
    '    ${_panelLines(props, web: true).join('\n    ')},',
    '  ],',
    ')',
  ].join('\n');
}

/// Stacks 페이지 — 플레이그라운드와 장면이 함께 읽는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `stack_layout_web.dart` · `stack_layout_flutter.dart` 가 그린다. 이
/// 폴더는 `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// `Stacks` 는 스스로 아무것도 칠하지 않고, Web 에서는 크기를 부모에게서
/// 받는다. 그래서 모든 겹침 장면은 크기를 정한 부모 안에 `Stacks` 를 둔다.
/// 속성은 둘이다 — `alignment`([stackAlignments] 의 이름)와
/// `clipBehavior`(`CoreClipBehavior` 의 이름). 두 플랫폼 빌더와 코드가 같은
/// 뜻으로 읽도록 해석은 이 파일의 [stackAlignmentNameOf] · [stackClipOf] 한
/// 곳에 둔다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/stack-layout.md`.
const String slug = 'stack-layout';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => _playground;

/// 크기 표. Stacks 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

/// `alignment` 선택지 — 이름과 값. 이름은 `CoreAlignment` 의 상수 이름이다.
const Map<String, CoreAlignment> stackAlignments = {
  'topStart': CoreAlignment.topStart,
  'topCenter': CoreAlignment.topCenter,
  'topEnd': CoreAlignment.topEnd,
  'centerStart': CoreAlignment.centerStart,
  'center': CoreAlignment.center,
  'centerEnd': CoreAlignment.centerEnd,
  'bottomStart': CoreAlignment.bottomStart,
  'bottomCenter': CoreAlignment.bottomCenter,
  'bottomEnd': CoreAlignment.bottomEnd,
};

/// 플레이그라운드 스택의 폭 · 높이(logical px). 둘레 여백을 더해도 사이트의
/// Flutter 미리보기 판 높이 안에 들어간다.
const double stackPlaygroundWidth = CoreSpace.space192;

/// 플레이그라운드 스택의 높이.
const double stackPlaygroundHeight = CoreSpace.space120;

/// 플레이그라운드 스택의 둘레 여백 — 스택 밖으로 걸친 배지가 보이는 자리.
const double stackPlaygroundInset = CoreSpace.space16;

/// 좌표 없는 콘텐츠 조각의 폭. Web 의 가운데 정렬은 자식이 쓸 수 있는 폭이 스택
/// 폭의 절반이라, 그 안에 드는 값을 쓴다.
const double stackContentWidth = CoreSpace.space80;

/// 좌표 없는 콘텐츠 조각의 높이.
const double stackContentHeight = CoreSpace.space32;

/// 좌표 없는 콘텐츠 조각의 글.
const String stackContentText = '콘텐츠';

/// 모서리에 걸친 배지의 숫자.
const String stackBadgeText = '3';

/// 배지가 스택 밖으로 나가는 거리.
const double stackBadgeOverhang = CoreSpace.space8;

/// 구조 장면 스택의 폭.
const double stackAnatomyWidth = CoreSpace.space224;

/// 구조 장면 스택의 높이.
const double stackAnatomyHeight = CoreSpace.space128;

/// 정렬 장면이 나란히 보이는 값 — [stackAlignments] 의 이름.
const List<String> stackAlignmentSamples = ['topStart', 'center', 'bottomEnd'];

/// 정렬 장면 스택 하나의 폭.
const double stackSampleWidth = CoreSpace.space96;

/// 정렬 장면 스택 하나의 높이.
const double stackSampleHeight = CoreSpace.space72;

/// 정렬 장면 조각의 폭 — Web 의 가운데 정렬 폭(스택의 절반) 안이다.
const double stackSampleItemWidth = CoreSpace.space40;

/// 정렬 장면 조각의 높이.
const double stackSampleItemHeight = CoreSpace.space24;

/// 정렬 장면 조각의 글.
const String stackSampleItemText = 'A';

/// 좌표 장면 스택의 폭.
const double stackPositionWidth = CoreSpace.space240;

/// 좌표 장면 스택의 높이.
const double stackPositionHeight = CoreSpace.space128;

/// 좌표 장면에서 조각과 가장자리 사이의 거리.
const double stackPositionEdge = CoreSpace.space8;

/// 좌표 장면의 두 모서리 조각의 폭.
const double stackPinnedWidth = CoreSpace.space112;

/// 좌표 장면 조각의 높이.
const double stackPinnedHeight = CoreSpace.space32;

/// 좌표 장면 가운데 띠의 `top`.
const double stackBandTop = CoreSpace.space48;

/// 좌표 장면 왼쪽 위 조각의 글.
const String stackTopLeftText = 'top · left';

/// 좌표 장면 가운데 띠의 글.
const String stackBandText = 'left · right';

/// 좌표 장면 오른쪽 아래 조각의 글.
const String stackBottomRightText = 'right · bottom';

/// 클리핑 장면이 나란히 보이는 값.
const List<CoreClipBehavior> stackClipSamples = [CoreClipBehavior.hardEdge, CoreClipBehavior.none];

/// 클리핑 장면 스택 하나의 폭.
const double stackClipWidth = CoreSpace.space112;

/// 클리핑 장면 스택 하나의 높이.
const double stackClipHeight = CoreSpace.space64;

/// 클리핑 장면에서 모서리에 걸치는 정사각형의 한 변.
const double stackClipMarkSize = CoreSpace.space32;

/// 그 정사각형이 스택 밖으로 나가는 거리.
const double stackClipOverhang = CoreSpace.space12;

/// 그 정사각형의 글.
const String stackClipMarkText = '+';

/// 카드 덱 장면의 층 — 아래 층부터.
const List<String> stackDeckLabels = ['레이어 1', '레이어 2', '레이어 3'];

/// 카드 덱의 폭.
const double stackDeckWidth = CoreSpace.space160;

/// 카드 덱 한 층의 높이.
const double stackDeckCardHeight = CoreSpace.space64;

/// 카드 덱에서 한 층마다 내려가는 거리.
const double stackDeckStep = CoreSpace.space24;

/// 카드 덱 스택의 높이 — 맨 위 층의 아래 끝([stackDeckLabels] 는 셋이다).
const double stackDeckHeight = stackDeckCardHeight + 2 * stackDeckStep;

/// 관련 컴포넌트 카드의 버튼 글.
const String stackRelatedButtonText = '알림';

/// 관련 컴포넌트 카드의 조각 글.
const List<String> stackRelatedItemTexts = ['A', 'B', 'C'];

/// 속성의 `alignment` → [stackAlignments] 의 이름. 없거나 모르는 값은 위젯의
/// 기본값(`topStart`).
String stackAlignmentNameOf(Map<String, String> props) {
  final name = props['alignment'];
  return name != null && stackAlignments.containsKey(name) ? name : 'topStart';
}

/// 속성의 `alignment` → 값.
CoreAlignment stackAlignmentOf(Map<String, String> props) => stackAlignments[stackAlignmentNameOf(props)]!;

/// 속성의 `clipBehavior` — 없거나 모르는 값은 위젯의 기본값(`hardEdge`).
CoreClipBehavior stackClipOf(Map<String, String> props) =>
    previewEnum(CoreClipBehavior.values, props['clipBehavior'], CoreStacksStyle.defaultClipBehavior);

final DocsPlaygroundSpec _playground = DocsPlaygroundSpec(
  initial: {
    'alignment': 'topStart',
    'clipBehavior': CoreStacksStyle.defaultClipBehavior.name,
  },
  controls: [
    DocsPlaygroundChoice(label: 'alignment', prop: 'alignment', options: [...stackAlignments.keys]),
    DocsPlaygroundChoice(
      label: 'clipBehavior',
      prop: 'clipBehavior',
      options: [for (final clip in stackClipSamples) clip.name],
      segmented: true,
    ),
  ],
  code: _stacksCode,
  webCode: _stacksWebCode,
);

String _stacksCode(Map<String, String> props, String? label) => [
  '// background · content 는 앱의 위젯입니다.',
  'SizedBox(',
  '  width: CoreSpace.space${stackPlaygroundWidth.toInt()},',
  '  height: CoreSpace.space${stackPlaygroundHeight.toInt()},',
  '  child: Stacks(',
  ..._stacksArguments(props).map((line) => '    $line'),
  '  ),',
  ')',
].join('\n');

/// Web 은 부모가 `div` 이고, 바탕이 높이까지 채우려면 스스로 높이를 가져야 한다.
String _stacksWebCode(Map<String, String> props, String? label) {
  final size = "'width': '${stackPlaygroundWidth.toInt()}px', 'height': '${stackPlaygroundHeight.toInt()}px'";
  return [
    '// background · content 는 앱의 컴포넌트입니다. background 는 height: 100% 로 둡니다.',
    'div(',
    '  styles: Styles(raw: {$size}),',
    '  [',
    '    Stacks(',
    ..._stacksArguments(props).map((line) => '      $line'),
    '    ),',
    '  ],',
    ')',
  ].join('\n');
}

/// 두 플랫폼이 같이 쓰는 `Stacks` 의 인자 줄 — 기본값과 같은 값은 적지 않는다.
List<String> _stacksArguments(Map<String, String> props) {
  final alignment = stackAlignmentNameOf(props);
  final clip = stackClipOf(props);
  return [
    if (stackAlignmentOf(props) != CoreStacksStyle.defaultAlignment) 'alignment: CoreAlignment.$alignment,',
    if (clip != CoreStacksStyle.defaultClipBehavior) 'clipBehavior: CoreClipBehavior.${clip.name},',
    'children: [',
    '  Position.fill(child: background),',
    '  content,',
    '  Position(',
    '    top: -CoreSpace.space${stackBadgeOverhang.toInt()},',
    '    right: -CoreSpace.space${stackBadgeOverhang.toInt()},',
    '    child: Badge(',
    '      tone: CoreBadgeTone.destructive,',
    '      variant: CoreBadgeVariant.filled,',
    '      form: CoreBadgeForm.count,',
    "      child: Text('$stackBadgeText'),",
    '    ),',
    '  ),',
    '],',
  ];
}

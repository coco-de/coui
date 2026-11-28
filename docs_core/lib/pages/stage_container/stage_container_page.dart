/// StageContainer 페이지 — 플레이그라운드와 장면이 함께 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `stage_container_web.dart` · `stage_container_flutter.dart` 가
/// 그린다. 이 폴더는 `tool/gen_page_registry.dart` 가 찾아 레지스트리에
/// 싣는다.
///
/// StageContainer 는 스스로 그리는 겉모습이 없고 부모 폭으로 여백만 계산한다.
/// 그래서 모든 미리보기는 폭을 정한 부모(옅은 바탕과 선) 안에 내용 자리인 색
/// 상자를 둔다. Flutter 와 Web 플레이그라운드는 실제 StageContainer 이고, Web 의
/// 정지 장면은 같은 식으로 계산한 그림이다. 상자 옆으로 바탕이 보이는 자리가
/// 좌우 여백이다. 기본 단계는 576 부터라 문서의 칸보다 넓으므로 작은 단계를
/// 쓴다.
///
/// 플레이그라운드의 속성은 셋이다 — `width`(부모 폭. StageContainer 의
/// 파라미터가 아니라 둘레의 값이다), `breakpoint`(`staged` · `constant`),
/// `padding`(기본 여백의 좌우 값). variant · 크기 축은 없다.
library;

import 'dart:math' as math;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/stage-container.md`.
const String slug = 'stage-container';

/// 미리보기의 단계 목록.
const List<double> kStageContainerDemoSteps = [CoreSpace.space128, CoreSpace.space176, CoreSpace.space224];

/// `breakpoint=staged` 의 전략. 목록을 받는 이 생성자는 `const` 로 부를 수 없다.
final CoreStageBreakpoint kStageContainerStagedDemo = CoreStagedStageBreakpoint(kStageContainerDemoSteps);

/// `breakpoint=constant` 의 간격.
const double kStageContainerDemoGrid = CoreSpace.space128;

/// `breakpoint=constant` 의 전략. `minSize` 를 간격과 같게 둔다 — 비우면 간격보다
/// 좁은 부모에서 내용 폭이 0 이 된다.
const CoreStageBreakpoint kStageContainerConstantDemo = CoreConstantStageBreakpoint(
  kStageContainerDemoGrid,
  minSize: kStageContainerDemoGrid,
);

/// 플레이그라운드에서 고르는 부모 폭.
const List<double> kStageContainerDemoWidths = [
  CoreSpace.space112,
  CoreSpace.space144,
  CoreSpace.space168,
  CoreSpace.space208,
  CoreSpace.space256,
];

/// 플레이그라운드의 처음 부모 폭.
const double kStageContainerInitialWidth = CoreSpace.space208;

/// 플레이그라운드에서 고르는 기본 여백의 좌우 값.
const List<double> kStageContainerDemoInsets = [CoreSpace.space0, CoreSpace.space8, CoreSpace.space16];

/// 플레이그라운드의 처음 좌우 값. `regions` 장면도 이 값을 쓴다.
const double kStageContainerInitialInset = CoreSpace.space8;

/// `anatomy` 장면의 부모 폭.
const double kStageContainerAnatomyWidth = CoreSpace.space256;

/// `anatomy` 장면의 기본 여백의 좌우 값.
const double kStageContainerAnatomyInset = CoreSpace.space24;

/// `anatomy` 장면의 내용 상자 글자.
const String kStageContainerAnatomyContent = 'builder의 내용';

/// `regions` 장면의 세 줄 — 설명과 부모 폭. 설명의 단계는
/// [kStageContainerDemoSteps] 의 값이다.
const List<(String, double)> kStageContainerRegions = [
  ('부모 112 · 첫 단계 128보다 좁음', CoreSpace.space112),
  ('부모 200 · 단계 176에 맞춤', CoreSpace.space200),
  ('부모 256 · 마지막 단계 224보다 넓음', CoreSpace.space256),
];

const String _staged = 'staged';
const String _constant = 'constant';

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => DocsPlaygroundSpec(
  initial: {
    'width': '${kStageContainerInitialWidth.toInt()}',
    'breakpoint': _staged,
    'padding': '${kStageContainerInitialInset.toInt()}',
  },
  controls: [
    DocsPlaygroundChoice(
      label: '부모 폭',
      prop: 'width',
      options: [for (final width in kStageContainerDemoWidths) '${width.toInt()}'],
      segmented: true,
    ),
    const DocsPlaygroundChoice(label: 'breakpoint', prop: 'breakpoint', options: [_staged, _constant], segmented: true),
    DocsPlaygroundChoice(
      label: 'padding 좌우',
      prop: 'padding',
      options: [for (final inset in kStageContainerDemoInsets) '${inset.toInt()}'],
      segmented: true,
    ),
  ],
  code: _flutterCode,
  webCode: _webCode,
);

/// 크기 표. 크기 축이 없는 컴포넌트는 `null`.
DocsSizeSpec Function()? get sizeSpec => null;

/// 속성의 `width` → 부모 폭. 고를 수 있는 값이 아니면 처음 값.
double stageContainerDemoWidth(Map<String, String> props) =>
    _oneOf(props['width'], kStageContainerDemoWidths, kStageContainerInitialWidth);

/// 속성의 `padding` → 기본 여백의 좌우 값. 고를 수 있는 값이 아니면 처음 값.
double stageContainerDemoInset(Map<String, String> props) =>
    _oneOf(props['padding'], kStageContainerDemoInsets, kStageContainerInitialInset);

/// 속성의 `breakpoint` → 미리보기의 전략. 없거나 모르는 값은 `staged`.
CoreStageBreakpoint stageContainerDemoBreakpoint(Map<String, String> props) =>
    props['breakpoint'] == _constant ? kStageContainerConstantDemo : kStageContainerStagedDemo;

/// 미리보기의 기본 여백 — 좌우는 [horizontal], 위아래는 8.
CoreEdgeInsets stageContainerDemoPadding(double horizontal) =>
    CoreEdgeInsets.symmetric(horizontal: horizontal, vertical: CoreSpace.space8);

/// 플레이그라운드 상자의 두 줄 — `builder` 가 받은 좌우 여백.
List<String> stageContainerReadout(CoreEdgeInsets padding) => [
  '왼쪽 ${padding.left.toStringAsFixed(0)}',
  '오른쪽 ${padding.right.toStringAsFixed(0)}',
];

/// `regions` 장면의 상자 글자 — 부모 폭 [width] 에서 좌우 여백을 뺀 폭.
String stageContainerContentLabel(double width, CoreEdgeInsets padding) =>
    '내용 폭 ${(width - padding.left - padding.right).toStringAsFixed(0)}';

/// 폭이 [width] 인 부모에서 StageContainer 가 계산하는 여백.
///
/// Web 의 정지 장면만 쓴다. 서버에서 그린 화면에서는 컴포넌트가 폭을 재지 않아
/// 기본 여백만 보이므로, 컴포넌트와 같은 식으로 계산해 그림을 그린다. 앱의
/// 밀도는 이 그림에 닿지 않는다.
CoreEdgeInsets stageContainerScenePadding(
  double width, {
  required CoreStageBreakpoint breakpoint,
  required CoreEdgeInsets base,
}) {
  if (width < breakpoint.minSize) return CoreEdgeInsets.only(top: base.top, bottom: base.bottom);
  final step = width > breakpoint.maxSize ? breakpoint.maxSize : breakpoint.getMinWidth(width);
  final half = (width - step) / 2;
  return CoreEdgeInsets.only(
    left: math.max(0.0, base.left + half),
    top: base.top,
    right: math.max(0.0, base.right + half),
    bottom: base.bottom,
  );
}

double _oneOf(String? raw, List<double> options, double fallback) {
  final value = double.tryParse(raw ?? '');
  return value != null && options.contains(value) ? value : fallback;
}

String _flutterCode(Map<String, String> props, String? label) => [
  'SizedBox(',
  '  width: ${_spaceToken(stageContainerDemoWidth(props))},',
  '  child: StageContainer(',
  for (final line in _argumentLines(props)) '    $line',
  '    builder: (context, padding) {',
  '      return Padding(',
  '        padding: padding.toValue(),',
  '        child: PageContent(),',
  '      );',
  '    },',
  '  ),',
  ')',
].join('\n');

String _webCode(Map<String, String> props, String? label) => [
  'div(',
  "  styles: Styles(raw: {'width': '${stageContainerDemoWidth(props).toInt()}px'}),",
  '  [',
  '    StageContainer(',
  for (final line in _argumentLines(props)) '      $line',
  '      // 여백은 StageContainer 가 안쪽 div 에 이미 적용합니다.',
  '      builder: (context, padding) => PageContent(),',
  '    ),',
  '  ],',
  ')',
].join('\n');

/// 두 플랫폼이 같이 쓰는 인자 줄.
List<String> _argumentLines(Map<String, String> props) => [
  if (stageContainerDemoBreakpoint(props) == kStageContainerConstantDemo) ...[
    'breakpoint: const CoreConstantStageBreakpoint(',
    '  ${_spaceToken(kStageContainerDemoGrid)},',
    '  minSize: ${_spaceToken(kStageContainerDemoGrid)},',
    '),',
  ] else ...[
    'breakpoint: CoreStagedStageBreakpoint([',
    for (final step in kStageContainerDemoSteps) '  ${_spaceToken(step)},',
    ']),',
  ],
  'padding: const CoreEdgeInsets.symmetric(',
  '  horizontal: ${_spaceToken(stageContainerDemoInset(props))},',
  '  vertical: CoreSpace.space8,',
  '),',
];

String _spaceToken(double value) => 'CoreSpace.space${value.toInt()}';

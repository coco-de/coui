/// CoachMark 페이지 — 플레이그라운드와 장면이 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `coach_mark_web.dart` · `coach_mark_flutter.dart` 가 그린다. 이 폴더는
/// `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// 속성은 여섯이다: `side`(`CoreCoachMarkArrowSide` 값의 이름) · `offset`(화살표
/// 자리, 없으면 가운데) · `step`(켜면 단계 글) · `skip`(켜면 앞쪽 행동) ·
/// `body`(`long` 이면 긴 설명) · `collapsed`(켜면 한 줄로 접은 카드).
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/coach-mark.md`.
const String slug = 'coach-mark';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => _playground;

/// 크기 표. `CoreCoachMarkStyle` 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

/// 장면이 쓰는 글.
const String demoStep = '1 / 3';
const String demoTitle = '템플릿 고르기';
const String demoBody = '비슷한 템플릿에서 시작하면 바꿀 곳만 고치면 됩니다.';
const String demoLongBody = '비슷한 템플릿에서 시작하면 바꿀 곳만 고치면 됩니다. 고른 뒤에도 언제든 다른 템플릿으로 바꿀 수 있고, 이미 적은 내용은 그대로 남습니다.';
const String demoSkip = '건너뛰기';
const String demoNext = '다음';
const String demoTarget = '새로 만들기';
const String demoDontTitle = '여러 가지를 한 번에';
const String demoDontBody = '왼쪽에서 템플릿을 고르고, 위에서 이름을 바꾸고, 오른쪽에서 팀원을 초대한 다음, 아래의 게시 버튼을 누르고, 설정에서 알림을 켜세요.';

/// `coach-mark/sides` 장면이 나란히 그리는 변.
const List<CoreCoachMarkArrowSide> demoSides = [
  CoreCoachMarkArrowSide.top,
  CoreCoachMarkArrowSide.bottom,
  CoreCoachMarkArrowSide.start,
  CoreCoachMarkArrowSide.end,
];

/// 스포트라이트 장면의 상자와 대상 자리(logical px).
const double demoStageWidth = 352;
const double demoStageHeight = 260;
const double demoTargetInset = CoreSpace.space16;
const double demoTargetWidth = 112;
const double demoTargetHeight = CoreSpace.space40;

/// 화살표 자리 선택지 — `가운데` 는 `arrowOffset: null`.
const List<String> _offsets = ['가운데', '40', '280'];

/// 속성의 `side` → 화살표의 변.
CoreCoachMarkArrowSide demoSideOf(Map<String, String> props) =>
    previewEnum(CoreCoachMarkArrowSide.values, props['side'], CoreCoachMarkArrowSide.defaultSide);

/// 속성의 `offset` → 화살표의 자리. 숫자가 아니면 `null`(가운데).
double? demoOffsetOf(Map<String, String> props) => double.tryParse(props['offset'] ?? '');

/// 속성의 `step` → 단계 글.
String? demoStepOf(Map<String, String> props) => previewFlag(props, 'step') ? demoStep : null;

/// 속성의 `skip` → 앞쪽 행동을 그릴지.
bool demoHasSkip(Map<String, String> props) => previewFlag(props, 'skip');

/// 속성의 `collapsed` → `expanded`.
bool demoExpandedOf(Map<String, String> props) => !previewFlag(props, 'collapsed');

/// 속성의 `body` → 설명.
String demoBodyOf(Map<String, String> props) => props['body'] == 'long' ? demoLongBody : demoBody;

final DocsPlaygroundSpec _playground = DocsPlaygroundSpec(
  initial: {
    'side': CoreCoachMarkArrowSide.top.name,
    'offset': _offsets.first,
    'step': 'true',
    'skip': 'true',
  },
  controls: [
    DocsPlaygroundChoice(
      label: 'arrowSide',
      prop: 'side',
      options: [for (final side in CoreCoachMarkArrowSide.values) side.name],
      segmented: true,
    ),
    const DocsPlaygroundChoice(label: 'arrowOffset', prop: 'offset', options: _offsets, segmented: true),
    const DocsPlaygroundFlag(label: '단계 글', on: {'step': 'true'}),
    const DocsPlaygroundFlag(label: '앞쪽 행동', on: {'skip': 'true'}),
    const DocsPlaygroundFlag(label: '긴 설명', on: {'body': 'long'}),
    const DocsPlaygroundFlag(label: '접기', on: {'collapsed': 'true'}),
  ],
  code: _code,
);

/// 속성 → 코드. 두 플랫폼이 같다. 기본값인 `arrowSide` 는 적지 않는다.
String _code(Map<String, String> props, String? label) {
  final side = demoSideOf(props);
  final offset = demoOffsetOf(props);
  final step = demoStepOf(props);
  return [
    'CoachMark(',
    if (step != null) "  stepLabel: '$step',",
    "  title: '$demoTitle',",
    "  description: '${demoBodyOf(props)}',",
    if (!demoExpandedOf(props)) '  expanded: false,',
    if (side != CoreCoachMarkArrowSide.defaultSide) '  arrowSide: CoreCoachMarkArrowSide.${side.name},',
    if (offset != null) '  arrowOffset: ${offset.toInt()},',
    if (demoHasSkip(props)) ...[
      '  leadingAction: Button(',
      '    variant: CoreButtonVariant.ghost,',
      '    size: CoreComponentSize.sm,',
      '    onPressed: skip,',
      "    child: Text('$demoSkip'),",
      '  ),',
    ],
    '  trailingAction: Button(',
    '    size: CoreComponentSize.sm,',
    '    onPressed: next,',
    "    child: Text('$demoNext'),",
    '  ),',
    '  onDismiss: skip,',
    ')',
  ].join('\n');
}

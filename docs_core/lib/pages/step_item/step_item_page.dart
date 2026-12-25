/// StepItem 페이지 — 플레이그라운드와 장면이 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `step_item_web.dart` · `step_item_flutter.dart` 가 그린다. 이 폴더는
/// `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// 속성은 일곱이다: `variant`(`CoreStepItemVariant` 값의 이름) · `number`(켜면
/// 번호 원) · `description`(켜면 설명) · `status`(`CoreStepStatus` 값의 이름) · `trailing`(켜면 상태에
/// 맞는 오른쪽 글) · `title`(`long` 이면 긴 이름) · `width`(행을 담는 부모의
/// 폭). 해석은 [stepItemPreviewStatus] · [stepItemPreviewTitle] ·
/// [stepItemPreviewTrailing] · [stepItemPreviewWidth] 한 곳에 두어 두 플랫폼의
/// 속성 빌더와 코드가 같은 뜻으로 읽는다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/step-item.md`.
const String slug = 'step-item';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => _playground;

/// 크기 표. 크기 축이 없는 컴포넌트는 `null`.
///
/// `CoreStepItemStyle` 에는 `defaultsBySize` 가 없다.
DocsSizeSpec Function()? get sizeSpec => null;

/// 장면에서 행을 담는 폭(logical px).
const double stepItemSceneWidth = CoreLayout.layout280;

/// 구조 · 말줄임 · Stepper 장면의 좁은 폭(logical px).
const double stepItemNarrowWidth = CoreLayout.layout240;

/// 플레이그라운드의 부모 폭 선택지. 나란히 놓인 미리보기 칸에서도 두 폭이 다르게
/// 그려지도록 하나는 칸보다 좁다.
const List<double> stepItemPreviewWidths = [CoreLayout.layout160, CoreLayout.layout240];

/// 장면의 행 하나 — 이름 · 상태 · 오른쪽 글.
typedef StepItemSample = ({String title, CoreStepStatus status, String trailing});

/// 네 상태를 하나씩 담은 행. 구조 그림은 첫 행(`done`)을, "이렇게 하세요" 카드는
/// 마지막 행(`failed`)을 그린다. 두 상태의 글리프는 패키지에 실려 있어 서버가
/// 그린 마크업에 `<svg>` 가 있고, 구조 번호가 그것을 찾는다.
const List<StepItemSample> stepItemStatusRows = [
  (title: '의존성 설치', status: CoreStepStatus.done, trailing: '12초'),
  (title: '테스트 실행', status: CoreStepStatus.current, trailing: '41초'),
  (title: '배포', status: CoreStepStatus.todo, trailing: '대기 중'),
  (title: '린트', status: CoreStepStatus.failed, trailing: 'exit 1'),
];

/// `step-item/in-card` 장면의 제목.
const String stepItemLogHeading = '배포 기록';

/// `step-item/in-card` 장면의 행.
const List<StepItemSample> stepItemLogRows = [
  (title: '빌드', status: CoreStepStatus.done, trailing: '1분 12초'),
  (title: '통합 테스트', status: CoreStepStatus.failed, trailing: 'exit 1'),
  (title: '배포', status: CoreStepStatus.todo, trailing: '대기 중'),
];

/// 플레이그라운드의 처음 이름.
const String stepItemShortTitle = '테스트 실행';

/// 장면의 어느 상자 폭에도 한 줄로 들어가지 않는 긴 이름.
const String stepItemLongTitle = '모든 지원 플랫폼에서 통합 테스트와 접근성 검사를 차례로 실행';

/// `step-item/ellipsis` 장면의 오른쪽 글.
const String stepItemEllipsisTrailing = '41초';

/// 플레이그라운드가 상태마다 보이는 오른쪽 글.
const Map<CoreStepStatus, String> stepItemTrailingSamples = {
  CoreStepStatus.done: '1분 12초',
  CoreStepStatus.current: '41초',
  CoreStepStatus.todo: '대기 중',
  CoreStepStatus.failed: 'exit 1',
};

/// `step-item/dont-color-only` 장면의 이름 — 상태를 글자로만 적는다.
const String stepItemColorOnlyTitle = '린트 (실패)';

/// `step-item/dont-color-only` 장면의 스타일 — 상태를 주지 않고 글리프 색만 바꾼다.
const CoreStepItemStyle stepItemRedGlyphStyle = CoreStepItemStyle(
  iconStyle: CoreIconStyle(color: CoreColor.token(CoreColors.error)),
);

/// `step-item/related-steps` 장면의 단계.
const List<CoreStepData> stepItemRelatedSteps = [
  CoreStepData(title: '빌드'),
  CoreStepData(title: '테스트'),
  CoreStepData(title: '배포'),
];

/// `step-item/related-stepper` 장면의 단계.
const List<CoreStepItem> stepItemRelatedStepperSteps = [
  CoreStepItem(label: '정보'),
  CoreStepItem(label: '결제'),
  CoreStepItem(label: '확인'),
];

/// `step-item/related-status` 장면의 글.
const String stepItemRelatedStatusLabel = '정상 운영 중';

/// 속성의 `status` → 상태. 없거나 모르는 이름이면 위젯 생성자의 기본값.
CoreStepStatus stepItemPreviewStatus(Map<String, String> props) =>
    previewEnum(CoreStepStatus.values, props['status'], CoreStepStatus.defaultStatus);

/// 플레이그라운드의 번호와 설명.
const int stepItemSampleNumber = 2;
const String stepItemSampleDescription = '실패하면 배포하지 않습니다.';

/// 속성의 `variant` → 변형. 없거나 모르는 이름이면 위젯 생성자의 기본값.
CoreStepItemVariant stepItemPreviewVariant(Map<String, String> props) =>
    previewEnum(CoreStepItemVariant.values, props['variant'], CoreStepItemVariant.defaultVariant);

/// 속성의 `number` → 번호. 켜지 않으면 `null`.
int? stepItemPreviewNumber(Map<String, String> props) => previewFlag(props, 'number') ? stepItemSampleNumber : null;

/// 속성의 `description` → 설명. 켜지 않으면 `null`.
String? stepItemPreviewDescription(Map<String, String> props) =>
    previewFlag(props, 'description') ? stepItemSampleDescription : null;

/// 속성의 `title` → 단계 이름. `long` 이면 긴 이름.
String stepItemPreviewTitle(Map<String, String> props) =>
    props['title'] == 'long' ? stepItemLongTitle : stepItemShortTitle;

/// 속성의 `trailing` → 오른쪽 글. 켜지 않으면 `null`.
String? stepItemPreviewTrailing(Map<String, String> props) =>
    previewFlag(props, 'trailing') ? stepItemTrailingSamples[stepItemPreviewStatus(props)] : null;

/// 속성의 `width` → 부모 폭(logical px). 선택지에 없으면 [stepItemNarrowWidth].
double stepItemPreviewWidth(Map<String, String> props) {
  final px = double.tryParse(props['width'] ?? '');
  return px != null && stepItemPreviewWidths.contains(px) ? px : stepItemNarrowWidth;
}

final DocsPlaygroundSpec _playground = DocsPlaygroundSpec(
  initial: {
    'variant': CoreStepItemVariant.defaultVariant.name,
    'status': CoreStepStatus.current.name,
    'trailing': 'true',
    'width': '${stepItemNarrowWidth.toInt()}',
  },
  controls: [
    DocsPlaygroundChoice(
      label: 'variant',
      prop: 'variant',
      options: [for (final variant in CoreStepItemVariant.values) variant.name],
      segmented: true,
    ),
    DocsPlaygroundChoice(
      label: 'status',
      prop: 'status',
      options: [for (final status in CoreStepStatus.values) status.name],
      segmented: true,
    ),
    const DocsPlaygroundFlag(label: '번호', on: {'number': 'true'}),
    const DocsPlaygroundFlag(label: '설명', on: {'description': 'true'}),
    const DocsPlaygroundFlag(label: '오른쪽 글', on: {'trailing': 'true'}),
    const DocsPlaygroundFlag(label: '긴 이름', on: {'title': 'long'}),
    DocsPlaygroundChoice(
      label: '부모 폭',
      prop: 'width',
      options: [for (final width in stepItemPreviewWidths) '${width.toInt()}'],
      segmented: true,
    ),
  ],
  code: _stepItemCode,
  webCode: _stepItemWebCode,
);

/// 속성 → Flutter 코드. 부모 폭은 `SizedBox` 가 정한다.
String _stepItemCode(Map<String, String> props, String? label) => [
  'SizedBox(',
  '  width: CoreLayout.layout${stepItemPreviewWidth(props).toInt()},',
  '  child: StepItem(',
  for (final line in _stepItemArguments(props)) '    $line',
  '  ),',
  ')',
].join('\n');

/// 속성 → Web 코드. 부모 폭은 `div` 의 클래스가 정한다.
String _stepItemWebCode(Map<String, String> props, String? label) => [
  'div(',
  '  [',
  '    StepItem(',
  for (final line in _stepItemArguments(props)) '      $line',
  '    ),',
  '  ],',
  "  classes: 'w-\${CoreLayout.scale.layout${stepItemPreviewWidth(props).toInt()}}',",
  ')',
].join('\n');

/// 두 플랫폼이 같이 쓰는 `StepItem` 의 인자 줄. 기본값인 `status` 는 적지 않는다.
List<String> _stepItemArguments(Map<String, String> props) {
  final status = stepItemPreviewStatus(props);
  final trailing = stepItemPreviewTrailing(props);
  final variant = stepItemPreviewVariant(props);
  final number = stepItemPreviewNumber(props);
  final description = stepItemPreviewDescription(props);
  return [
    if (variant != CoreStepItemVariant.defaultVariant) 'variant: CoreStepItemVariant.${variant.name},',
    if (number != null) 'stepNumber: $number,',
    "title: '${stepItemPreviewTitle(props)}',",
    if (description != null) "description: '$description',",
    if (status != CoreStepStatus.defaultStatus) 'status: CoreStepStatus.${status.name},',
    if (trailing != null) "trailing: '$trailing',",
  ];
}

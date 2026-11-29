/// Stepper 페이지 — 플레이그라운드와 장면이 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `stepper_web.dart` · `stepper_flutter.dart` 가 그린다. 이 폴더는
/// `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// 속성은 다섯이다. `orientation` · `currentStep` · `enabled` · `onStepChanged`
/// 는 생성자 이름 그대로이고(`onStepChanged=true` 면 콜백을 넘긴다), `long` 은
/// 둘째 단계의 라벨을 길게 한다. 해석은 `stepperPreview` 로 시작하는 함수에
/// 두어 두 플랫폼의 속성 빌더와 코드가 같은 뜻으로 읽는다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/stepper.md`.
const String slug = 'stepper';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => _playground;

/// 크기 표. 크기 축이 없는 컴포넌트는 `null`.
///
/// `CoreStepperStyle` 에는 크기 단계별 기본값(`defaultsBySize`)이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

/// 가로 장면에서 Stepper 를 담는 상자의 폭(logical px).
const double stepperHorizontalWidth = 320;

/// 세로 장면에서 Stepper 를 담는 상자의 폭(logical px).
const double stepperVerticalWidth = 200;

/// 좁은 폭 장면과 카드에서 가로 Stepper 를 담는 상자의 폭(logical px).
const double stepperNarrowWidth = 240;

/// 방향에 맞는 상자 폭.
double stepperWidthFor(CoreStepperOrientation orientation) =>
    orientation == CoreStepperOrientation.vertical ? stepperVerticalWidth : stepperHorizontalWidth;

/// 플레이그라운드 · 구조 장면 · 설명 카드가 그리는 가입 단계.
const List<CoreStepItem> stepperAccountSteps = [
  CoreStepItem(label: '계정', description: '계정 만들기'),
  CoreStepItem(label: '프로필', description: '프로필 설정'),
  CoreStepItem(label: '완료', description: '모두 끝났어요'),
];

/// `stepper/horizontal` 장면의 네 단계.
const List<CoreStepItem> stepperCheckoutSteps = [
  CoreStepItem(label: '기본 정보'),
  CoreStepItem(label: '주소 입력'),
  CoreStepItem(label: '결제 수단'),
  CoreStepItem(label: '확인'),
];

/// `stepper/vertical` 장면의 설명이 있는 단계.
const List<CoreStepItem> stepperDeliverySteps = [
  CoreStepItem(label: '기본 정보', description: '이름과 이메일'),
  CoreStepItem(label: '주소 입력', description: '배송지 설정'),
  CoreStepItem(label: '결제 수단', description: '카드 등록'),
];

/// 상태 · 색 장면에서 쓰는, 라벨만 있는 단계.
const List<CoreStepItem> stepperShortSteps = [
  CoreStepItem(label: '정보'),
  CoreStepItem(label: '결제'),
  CoreStepItem(label: '확인'),
];

/// 긴 라벨 — 플레이그라운드의 "긴 라벨" 과 좁은 폭 장면이 쓴다.
const String stepperLongLabel = '배송지와 연락처 확인';

/// `stepper/narrow` 장면의 단계.
const List<CoreStepItem> stepperLongLabelSteps = [
  CoreStepItem(label: '장바구니 확인'),
  CoreStepItem(label: stepperLongLabel),
  CoreStepItem(label: '결제 수단 등록'),
];

/// `stepper/states` 장면에 줄마다 주는 `currentStep` — 첫 단계, 가운데, 모두 마침.
const List<int> stepperStateRows = [0, 1, 3];

/// `stepper/disabled` 장면의 줄 — 캡션, `enabled`, 콜백을 넘기는지.
const List<({String caption, bool? enabled, bool navigable})> stepperDisabledRows = [
  (caption: '콜백 있음 · enabled: false', enabled: false, navigable: true),
  (caption: '콜백 없음 · enabled 생략', enabled: null, navigable: false),
  (caption: '콜백 없음 · enabled: true', enabled: true, navigable: false),
];

/// `stepper/styled` 장면의 스타일 — "진행 색 바꾸기" 의 코드와 같은 값이다.
const CoreStepperStyle stepperStyledStyle = CoreStepperStyle(
  indicatorActiveColor: CoreColor.token(CoreColors.success),
  indicatorCurrentBorderColor: CoreColor.token(CoreColors.success),
  indicatorIconStyle: CoreIconStyle(color: CoreColor.token(CoreColors.onSuccess)),
  connectorActiveColor: CoreColor.token(CoreColors.success),
  connectorThickness: CoreStrokeWidth.stroke2,
);

/// `stepper/related-steps` 카드의 항목.
const List<CoreStepData> stepperRelatedSteps = [
  CoreStepData(title: '접수'),
  CoreStepData(title: '결제'),
  CoreStepData(title: '발송'),
];

/// `stepper/related-tabs` 카드의 라벨.
const List<String> stepperRelatedTabLabels = ['계정', '알림'];

/// `stepper/related-progress` 카드의 진행률.
const double stepperRelatedProgressValue = 0.5;

/// 속성의 `orientation`. 없거나 모르는 값은 가로.
CoreStepperOrientation stepperPreviewOrientation(Map<String, String> props) =>
    previewEnum(CoreStepperOrientation.values, props['orientation'], CoreStepperOrientation.horizontal);

/// 속성의 `currentStep` — 0 ~ 단계 수로 맞춘다. 단계 수와 같으면 모두 마친 것이다.
int stepperPreviewCurrentStep(Map<String, String> props) =>
    (int.tryParse(props['currentStep'] ?? '') ?? 0).clamp(0, stepperAccountSteps.length);

/// 속성의 `enabled`. `true` · `false` 가 아니면 `null`(콜백을 따른다).
bool? stepperPreviewEnabled(Map<String, String> props) => switch (props['enabled']) {
  'true' => true,
  'false' => false,
  _ => null,
};

/// `onStepChanged` 를 넘기는가.
bool stepperPreviewNavigable(Map<String, String> props) => previewFlag(props, 'onStepChanged');

/// 속성 → 단계. 설명은 설명을 그리는 세로 배치에만 담는다.
List<CoreStepItem> stepperPreviewSteps(Map<String, String> props) {
  final vertical = stepperPreviewOrientation(props) == CoreStepperOrientation.vertical;
  final long = previewFlag(props, 'long');
  return [
    for (final (index, step) in stepperAccountSteps.indexed)
      CoreStepItem(
        label: long && index == 1 ? stepperLongLabel : step.label,
        description: vertical ? step.description : null,
      ),
  ];
}

const DocsPlaygroundSpec _playground = DocsPlaygroundSpec(
  initial: {'orientation': 'horizontal', 'currentStep': '1', 'enabled': 'null', 'onStepChanged': 'true'},
  controls: [
    DocsPlaygroundChoice(
      label: 'orientation',
      prop: 'orientation',
      options: ['horizontal', 'vertical'],
      segmented: true,
    ),
    DocsPlaygroundChoice(label: 'currentStep', prop: 'currentStep', options: ['0', '1', '2', '3'], segmented: true),
    DocsPlaygroundChoice(label: 'enabled', prop: 'enabled', options: ['null', 'true', 'false'], segmented: true),
    DocsPlaygroundFlag(label: 'onStepChanged', on: {'onStepChanged': 'true'}),
    DocsPlaygroundFlag(label: '긴 라벨', on: {'long': 'true'}),
  ],
  code: _stepperCode,
);

/// 속성 → 코드. 기본값과 같은 값은 적지 않는다. 콜백이 있으면 앱이 현재 단계를
/// 가진 모양으로 적고, 처음 값은 주석으로 남긴다.
String _stepperCode(Map<String, String> props, String? label) {
  final currentStep = stepperPreviewCurrentStep(props);
  final enabled = stepperPreviewEnabled(props);
  return [
    'Stepper(',
    if (stepperPreviewNavigable(props)) ...[
      '  currentStep: currentStep, // 처음 값: $currentStep',
      '  onStepChanged: (index) => setState(() => currentStep = index),',
    ] else if (currentStep != 0)
      '  currentStep: $currentStep,',
    if (stepperPreviewOrientation(props) == CoreStepperOrientation.vertical)
      '  orientation: CoreStepperOrientation.vertical,',
    if (enabled != null) '  enabled: $enabled,',
    '  steps: const [',
    for (final step in stepperPreviewSteps(props))
      if (step.description case final description?)
        "    CoreStepItem(label: '${step.label}', description: '$description'),"
      else
        "    CoreStepItem(label: '${step.label}'),",
    '  ],',
    ')',
  ].join('\n');
}

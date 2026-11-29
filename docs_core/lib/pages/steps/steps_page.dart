/// Steps 페이지 — 플레이그라운드와 장면이 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `steps_web.dart` · `steps_flutter.dart` 가 그린다. 이 폴더는
/// `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// 속성은 다섯이다: `variant` · `currentStep` · `vertical` · `description`(설명을
/// 넣는다) · `failed`(세 번째 단계에 `status: failed` 를 준다). 해석은
/// [stepsPreviewItems] 와 그 곁의 함수에 두어 두 플랫폼의 속성 빌더와 코드가
/// 같은 뜻으로 읽는다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/steps.md`.
const String slug = 'steps';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => _playground;

/// 크기 표. 크기 축이 없는 컴포넌트는 `null`.
DocsSizeSpec Function()? get sizeSpec => null;

/// 폭을 채우는 모양(가로 배치 · 목록)을 담는 상자의 폭(logical px).
const double stepsSceneWidth = 320;

/// `steps/horizontal` 장면의 상자 폭(logical px).
const double stepsHorizontalSceneWidth = 360;

/// 카드 장면에서 폭을 채우는 모양을 담는 상자의 폭(logical px).
const double stepsCardWidth = 240;

/// 관련 컴포넌트 카드에서 폭이 좁은 그림을 담는 상자의 폭(logical px).
const double stepsRelatedWidth = 200;

/// 구조 장면의 항목. 장면이 높아지면 위쪽 번호가 무대를 벗어나므로 설명은 첫
/// 항목에만 둔다.
const List<CoreStepData> stepsAnatomyItems = [
  CoreStepData(title: '계정 만들기', description: '이메일로 가입해요'),
  CoreStepData(title: '이메일 인증'),
  CoreStepData(title: '프로필 설정'),
];

/// 설명이 있는 가입 절차 — `steps/variant-numbered`.
const List<CoreStepData> stepsSignupItems = [
  CoreStepData(title: '계정 만들기', description: '이메일로 가입해요'),
  CoreStepData(title: '이메일 인증', description: '받은편지함을 확인해 주세요'),
  CoreStepData(title: '프로필 설정', description: '정보를 입력해 주세요'),
  CoreStepData(title: '완료', description: '시작할 준비가 됐어요'),
];

/// 실행 기록 — `steps/variant-list`. `currentStep: 1` 이면 네 상태가 한 번씩
/// 나온다.
const List<CoreStepData> stepsRunItems = [
  CoreStepData(title: '의존성 설치', trailing: '12초'),
  CoreStepData(title: '테스트 실행', trailing: '41초'),
  CoreStepData(title: '린트', status: CoreStepStatus.failed, trailing: 'exit 1'),
  CoreStepData(title: '배포', trailing: '대기 중'),
];

/// 네 상태를 모두 직접 정한 항목 — 번호 원 · 연결선과 목록 행을 비교한다.
const List<CoreStepData> stepsStatusItems = [
  CoreStepData(title: '코드 받기', status: CoreStepStatus.done, trailing: '8초'),
  CoreStepData(title: '린트', description: '규칙 위반 2건', status: CoreStepStatus.failed, trailing: 'exit 1'),
  CoreStepData(title: '테스트', status: CoreStepStatus.current, trailing: '진행 중'),
  CoreStepData(title: '배포', status: CoreStepStatus.todo, trailing: '대기 중'),
];

/// 상태를 적은 단계와 적지 않은 단계가 섞인 목록 — `steps/mixed-status`.
const List<CoreStepData> stepsMixedItems = [
  CoreStepData(title: '계정 만들기'),
  CoreStepData(title: '이메일 인증'),
  CoreStepData(title: '프로필 설정', status: CoreStepStatus.failed),
];

/// 제목만 있는 주문 절차 — 가로 배치와 스타일 장면.
const List<CoreStepData> stepsCartItems = [
  CoreStepData(title: '장바구니'),
  CoreStepData(title: '배송'),
  CoreStepData(title: '결제'),
  CoreStepData(title: '확인'),
];

/// `steps/narrow` 장면의 항목 — 첫 이름은 한 줄에 들어가지 않는다.
const List<CoreStepData> stepsLongItems = [
  CoreStepData(title: '의존성 설치와 이전 캐시 복원 준비', trailing: '1분 12초'),
  CoreStepData(title: '테스트 실행', trailing: '41초'),
];

/// `steps/do-failed` 카드의 항목 — 실패를 `status` 로 말한다.
const List<CoreStepData> stepsFailedItems = [
  CoreStepData(title: '의존성 설치', trailing: '12초'),
  CoreStepData(title: '테스트 실행', status: CoreStepStatus.failed, trailing: '실패 2건'),
  CoreStepData(title: '배포', trailing: '대기 중'),
];

/// `steps/dont-failed` 카드의 항목 — 실패한 단계에 `status` 가 없다.
const List<CoreStepData> stepsUnmarkedItems = [
  CoreStepData(title: '의존성 설치', trailing: '12초'),
  CoreStepData(title: '테스트 실행', trailing: '실패 2건'),
  CoreStepData(title: '배포', trailing: '대기 중'),
];

/// `steps/do-state-text` 카드의 항목 — 상태를 설명에도 적는다.
const List<CoreStepData> stepsStateTextItems = [
  CoreStepData(title: '주문 접수', description: '완료'),
  CoreStepData(title: '결제', description: '실패 · 카드 승인 거절', status: CoreStepStatus.failed),
  CoreStepData(title: '배송', description: '대기 중'),
];

/// `steps/dont-state-text` 카드의 항목 — 상태가 원 안의 표시와 색에만 있다.
const List<CoreStepData> stepsStateBareItems = [
  CoreStepData(title: '주문 접수'),
  CoreStepData(title: '결제', status: CoreStepStatus.failed),
  CoreStepData(title: '배송'),
];

/// `steps/do-horizontal` 카드의 항목 — 짧은 이름.
const List<CoreStepData> stepsShortItems = [
  CoreStepData(title: '장바구니'),
  CoreStepData(title: '배송'),
  CoreStepData(title: '결제'),
];

/// `steps/dont-horizontal` 카드의 항목 — 긴 이름과 설명.
const List<CoreStepData> stepsWordyItems = [
  CoreStepData(title: '장바구니에 담은 상품 확인', description: '수량과 옵션을 다시 살펴봐요'),
  CoreStepData(title: '받는 사람과 배송지 입력', description: '주소와 연락처를 적어 주세요'),
  CoreStepData(title: '결제 수단 선택과 결제', description: '카드나 계좌를 골라 주세요'),
];

/// `steps/styled` 장면의 스타일 — "사용 예" 의 코드와 같은 값이다.
const CoreStepsStyle stepsStyledStyle = CoreStepsStyle(
  indicatorSize: CoreSize.size32,
  connectorThickness: CoreStrokeWidth.stroke2,
  activeIndicatorColor: CoreColor.token(CoreColors.success),
  activeConnectorColor: CoreColor.token(CoreColors.success),
  activeLabelColor: CoreColor.token(CoreColors.onSuccess),
);

/// 플레이그라운드의 단계 이름.
const List<String> _playgroundTitles = ['의존성 설치', '테스트 실행', '빌드', '배포'];

/// 플레이그라운드의 단계 설명 — 이름과 같은 순서.
const List<String> _playgroundDescriptions = ['패키지를 내려받아요', '단위 테스트를 돌려요', '배포할 파일을 만들어요', '서버에 파일을 올려요'];

/// 목록에서 완료한 단계의 오른쪽 글(걸린 시간) — 이름과 같은 순서.
const List<String> _playgroundDurations = ['12초', '41초', '1분 8초', '23초'];

/// `failed` 를 켰을 때 실패로 두는 단계의 순번.
const int _failedIndex = 2;

/// 플레이그라운드의 처음 `currentStep`.
const int _initialCurrentStep = 2;

/// 속성의 `variant` → 모양. 모르는 값은 기본 모양이다.
CoreStepsVariant stepsPreviewVariant(Map<String, String> props) =>
    previewEnum(CoreStepsVariant.values, props['variant'], CoreStepsVariant.defaultVariant);

/// 속성의 `currentStep` → 순번. 0 … 단계 수 — 단계 수와 같으면 모두 완료다.
int stepsPreviewCurrentStep(Map<String, String> props) =>
    (int.tryParse(props['currentStep'] ?? '') ?? _initialCurrentStep).clamp(0, _playgroundTitles.length);

/// 속성의 `vertical` → 세로 배치 여부. 없으면 세로다.
bool stepsPreviewVertical(Map<String, String> props) => previewFlag(props, 'vertical', fallback: true);

/// 지금 속성의 모양이 부모의 폭을 채우는가 — 목록과 가로 배치는 폭을 정한
/// 상자에 담아 그린다.
bool stepsPreviewFillsWidth(Map<String, String> props) =>
    stepsPreviewVariant(props) == CoreStepsVariant.list || !stepsPreviewVertical(props);

/// 속성 → 항목. 목록일 때만 상태에 맞는 오른쪽 글을 함께 넣는다.
List<CoreStepData> stepsPreviewItems(Map<String, String> props) {
  final isList = stepsPreviewVariant(props) == CoreStepsVariant.list;
  final currentStep = stepsPreviewCurrentStep(props);
  final showDescription = previewFlag(props, 'description');
  final showFailed = previewFlag(props, 'failed');
  return [
    for (final (index, title) in _playgroundTitles.indexed)
      _playgroundItem(
        index: index,
        title: title,
        currentStep: currentStep,
        description: showDescription ? _playgroundDescriptions[index] : null,
        status: showFailed && index == _failedIndex ? CoreStepStatus.failed : null,
        withTrailing: isList,
      ),
  ];
}

CoreStepData _playgroundItem({
  required int index,
  required String title,
  required int currentStep,
  required String? description,
  required CoreStepStatus? status,
  required bool withTrailing,
}) {
  final shown = CoreStepStatus.effective(index: index, currentStep: currentStep, status: status);
  return CoreStepData(
    title: title,
    description: description,
    status: status,
    trailing: withTrailing
        ? switch (shown) {
            CoreStepStatus.done => _playgroundDurations[index],
            CoreStepStatus.current => '진행 중',
            CoreStepStatus.todo => '대기 중',
            CoreStepStatus.failed => 'exit 1',
          }
        : null,
  );
}

final DocsPlaygroundSpec _playground = DocsPlaygroundSpec(
  initial: {
    'variant': CoreStepsVariant.defaultVariant.name,
    'currentStep': '$_initialCurrentStep',
    'vertical': 'true',
    'description': 'true',
  },
  controls: [
    DocsPlaygroundChoice(
      label: 'variant',
      prop: 'variant',
      options: [for (final variant in CoreStepsVariant.values) variant.name],
      segmented: true,
    ),
    DocsPlaygroundChoice(
      label: 'currentStep',
      prop: 'currentStep',
      options: [for (var step = 0; step <= _playgroundTitles.length; step++) '$step'],
      segmented: true,
    ),
    const DocsPlaygroundChoice(label: 'vertical', prop: 'vertical', options: ['true', 'false'], segmented: true),
    const DocsPlaygroundFlag(label: '설명', on: {'description': 'true'}),
    const DocsPlaygroundFlag(label: '세 번째 단계 실패', on: {'failed': 'true'}),
  ],
  code: _stepsCode,
);

/// 속성 → 코드. 기본값과 같은 `variant` · `vertical` 은 적지 않는다.
String _stepsCode(Map<String, String> props, String? label) {
  final variant = stepsPreviewVariant(props);
  return [
    'Steps(',
    if (variant != CoreStepsVariant.defaultVariant) '  variant: CoreStepsVariant.${variant.name},',
    '  currentStep: ${stepsPreviewCurrentStep(props)},',
    if (!stepsPreviewVertical(props)) '  vertical: false,',
    '  items: [',
    for (final item in stepsPreviewItems(props)) ...[
      '    CoreStepData(',
      "      title: '${item.title}',",
      if (item.description case final description?) "      description: '$description',",
      if (item.status case final status?) '      status: CoreStepStatus.${status.name},',
      if (item.trailing case final trailing?) "      trailing: '$trailing',",
      '    ),',
    ],
    '  ],',
    ')',
  ].join('\n');
}

---
title: Stepper
description: 다단계 프로세스를 인터랙티브하게 탐색할 수 있는 스텝 컴포넌트
category: layout
platforms: [flutter, web]
related: [steps, tabs, progress]
tags: [stepper, workflow, form, process]
template: v2
source: layout/stepper
---

# Stepper

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

`Stepper` 는 여러 단계로 나뉜 흐름에서 지금 위치를 번호가 든 원과 연결선으로 보여 줍니다. `onStepChanged` 를 주면 원을 눌러 다른 단계로 옮길 수 있습니다. 값을 바꿔 보며 확인하고, 만들어진 코드를 복사하세요.

`onStepChanged` 를 켠 상태에서 비활성이 아니면 미리보기의 원을 눌러 단계를 옮길 수 있습니다. `enabled` 의 `null` 은 값을 생략한 것과 같습니다. 설명(`description`)은 세로 배치에서만 보입니다.

<Playground component="stepper" />

`Stepper` 는 `currentStep` 을 스스로 바꾸지 않습니다. 원을 누르면 `onStepChanged(index)` 를 부르고, 앱이 그 값을 상태에 저장해 `currentStep` 으로 다시 넘깁니다. `currentStep` 과 `index` 는 0부터 세고, 원 안의 번호는 1부터 셉니다.

```dart
Stepper(
  currentStep: currentStep,
  orientation: CoreStepperOrientation.vertical,
  steps: const [
    CoreStepItem(label: '계정', description: '계정 만들기'),
    CoreStepItem(label: '프로필', description: '프로필 설정'),
    CoreStepItem(label: '완료', description: '모두 끝났어요'),
  ],
  onStepChanged: (index) => setState(() => currentStep = index),
)
```

Flutter와 Web 코드가 같습니다.

## 구조

단계 하나는 원(indicator)과 라벨로 이루어지고, 이웃한 두 원을 연결선이 잇습니다. 모두 `Stepper` 가 그리며, 부분을 바꿔 끼우는 위젯 슬롯은 없습니다. 글은 `CoreStepItem` 의 `label` · `description` 문자열에서 옵니다. 단계마다의 본문 화면과 이전 · 다음 버튼은 그리지 않습니다. 아래 그림은 두 번째 단계가 현재인 세로 배치입니다.

<Anatomy demo="stepper/anatomy">
<AnatomyItem part="container" side="right" name="Container">

단계를 `orientation` 방향으로 늘어놓는 상자입니다. 스스로 칠하는 배경과 테두리는 없습니다.

</AnatomyItem>
<AnatomyItem select="[role=button]" side="left" name="indicator">

기본 지름 24(`indicatorSize`)의 원입니다. 완료한 단계에는 체크 아이콘이, 나머지에는 번호가 들어갑니다. `onStepChanged` 가 있고 비활성이 아니면 이 원이 누를 수 있는 곳이 됩니다.

</AnatomyItem>
<AnatomyItem select="[role=button] + div > div" side="left" name="connector">

이웃한 두 원을 잇는 선입니다. 기본 두께는 1이고, 지나온 구간은 `primary`, 남은 구간은 `outlineVariant` 색입니다.

</AnatomyItem>
<AnatomyItem part="label" side="right" name="label">

`CoreStepItem.label` 입니다. 가로 배치에서는 원 아래 가운데에, 세로 배치에서는 원 옆에 놓입니다.

</AnatomyItem>
<AnatomyItem select="div + div + div > span" side="right" name="description">

선택 사항인 `CoreStepItem.description` 입니다. 세로 배치에서만 라벨 아래에 그립니다.

</AnatomyItem>
</Anatomy>

<a id="변형-variants"></a>

## 방향

`orientation` 으로 `CoreStepperOrientation.horizontal`(기본값)과 `CoreStepperOrientation.vertical` 중 하나를 고릅니다. 모양의 종류(variant)나 크기 단계를 고르는 파라미터는 없습니다. 연결선은 원에 바로 닿습니다. 가로 배치의 원과 반쪽 선 사이 여백인 `connectorMargin` 과 세로 배치의 원 위 · 아래 여백인 `connectorMarginVertical` 은 기본값이 모두 0입니다.

<a id="가로-레이아웃의-단계-칸"></a>

### 가로 배치

<Preview demo="stepper/horizontal" />

```dart
Stepper(
  currentStep: currentStep,
  steps: const [
    CoreStepItem(label: '기본 정보'),
    CoreStepItem(label: '주소 입력'),
    CoreStepItem(label: '결제 수단'),
    CoreStepItem(label: '확인'),
  ],
  onStepChanged: (index) => setState(() => currentStep = index),
)
```

가로 스테퍼는 같은 폭의 단계 칸을 한 줄로 늘어놓습니다.

- 폭이 정해진 줄에서 각 칸은 줄 폭을 똑같이 나눈 값입니다(예: 400 폭의 세 단계는 133.3씩). 칸은 원 지름보다 좁아지지 않습니다.
- 칸 안에서는 원 양옆에 반쪽 연결선이 놓이고, 라벨은 원 아래 가운데에 놓입니다.
- 두 단계 사이의 연결선은 앞 단계의 뒤쪽 반쪽과 뒤 단계의 앞쪽 반쪽이 칸 경계에서 만나 하나로 이어집니다. 첫 단계의 앞쪽 반쪽과 마지막 단계의 뒤쪽 반쪽은 그리지 않지만 폭은 유지해 원이 칸 가운데에 옵니다.
- 칸에 다 들어가지 않는 라벨은 칸 안에서 줄을 바꿉니다.
- Flutter에서는 폭이 정해지지 않은 줄이면 가장 넓은 칸에 맞춰 모든 칸을 같은 폭으로 둡니다.
- `description` 은 그리지 않습니다.

### 세로 배치

<Preview demo="stepper/vertical" />

```dart
Stepper(
  currentStep: currentStep,
  orientation: CoreStepperOrientation.vertical,
  steps: const [
    CoreStepItem(label: '기본 정보', description: '이름과 이메일'),
    CoreStepItem(label: '주소 입력', description: '배송지 설정'),
    CoreStepItem(label: '결제 수단', description: '카드 등록'),
  ],
  onStepChanged: (index) => setState(() => currentStep = index),
)
```

원과 연결선이 한 열에 위아래로 놓이고, 원 옆(읽는 방향의 뒤쪽)에 라벨과 설명이 놓입니다. 원과 글 사이 간격은 `indicatorContentGapStyle`(12), 라벨과 설명 사이 간격은 `descriptionGapStyle`(2)입니다. 연결선은 그 단계의 글 높이를 따라 늘어나고, `connectorMinExtent`(8)보다 짧아지지 않습니다.

### 세로 간격과 제목 정렬

`stepPadding` 의 기본값은 `CoreEdgeInsets.only(bottom: CoreSpace.space20)` 입니다. 마지막 단계에는 이 안쪽 여백을 두지 않습니다.

제목(라벨)의 첫 줄은 원 높이와 첫 줄 높이의 차이를 절반으로 나눈 값(최소 0)만큼 내려갑니다. 이 정렬은 간격 토큰과 별도로 계산하며, 마지막 단계에도 적용합니다. `stepPadding` 을 덮어쓰면 마지막 단계를 뺀 각 단계에서 지정한 네 변이 유지되고, 위쪽 여백에는 이 정렬값이 더해집니다. 여러 줄 제목은 첫 줄을 기준으로 정렬하고, 문단 전체 높이만큼 줄이 높아집니다.

정렬에 쓰는 첫 줄 높이는 Flutter의 `LineMetrics.height` 를 기준으로 논리 픽셀 단위로 반올림한 값입니다. Web도 제목에 최종 적용된 `1lh` 를 정렬 계산 안에서만 같은 단위로 반올림합니다. Web의 실제 줄 높이와 문단 상자는 소수값을 유지하므로, 브라우저 글자 상자의 정확한 가운데와 정렬에 쓴 가운데 사이에는 1픽셀보다 작은 차이가 남을 수 있습니다.

<a id="동작-스펙-behavior"></a>

## 상태

단계의 상태는 `currentStep` 하나로 정해집니다. 단계마다 상태를 따로 주는 값은 없습니다. `CoreStepItem` 은 `label` 과 `description` 만 받으므로, 한 단계만 오류나 비활성으로 표시할 수 없습니다.

<Preview demo="stepper/states" />

### 상태 표시

| 상태 | 해당하는 단계 | 원 | 원 안 | 라벨 색 | 다음 원으로 가는 연결선 |
| --- | --- | --- | --- | --- | --- |
| 완료 | `currentStep` 보다 앞 | `primary` 채움 | `onPrimary` 체크 아이콘 | `onSurface` | `primary` |
| 현재 | `currentStep` | `surface` 채움 + `primary` 1px 테두리 | `onSurface` 번호 | `onSurface` | `outlineVariant` |
| 대기 | `currentStep` 보다 뒤 | `surface` 채움 + `outlineVariant` 1px 테두리 | `onSurfaceVariant` 번호 | `onSurfaceVariant` | `outlineVariant` |

- 번호는 `labelMedium` 역할을 세미볼드로 씁니다.
- 가로 배치의 라벨은 `labelLarge` 역할이고, 현재 단계만 세미볼드입니다.
- 세로 배치의 라벨은 `titleSmall` 역할이고, 세 상태 모두 세미볼드입니다. 그래서 완료 라벨과 현재 라벨은 모양이 같습니다.
- 설명은 상태와 관계없이 `bodySmall` 역할과 `onSurfaceVariant` 색입니다.
- 현재 단계의 채움 · 테두리 · 번호는 `indicatorCurrentColor` · `indicatorCurrentBorderColor` · `indicatorNumberActiveStyle` 이 정합니다. `indicatorActiveColor` 는 완료 단계의 원에만 적용되며, 현재 원과 연결선의 색은 바꾸지 않습니다.

`currentStep` 이 `steps.length` 이상이면 모든 단계를 완료로 그립니다. 모든 단계를 마친 화면은 `currentStep: steps.length` 로 나타냅니다. 음수를 주면 모든 단계를 대기로 그립니다.

### 비활성 상태

`enabled` 를 생략하면(`null`) `onStepChanged` 가 있는지를 따릅니다. `enabled: false` 이거나, `enabled` 를 생략했고 콜백이 없는 스테퍼는 흐려지지 않고 비활성 색으로 그려집니다. 단계의 구성은 그대로입니다.

<Preview demo="stepper/disabled" />

| `enabled` | `onStepChanged` | 색 | 눌러 이동 |
| --- | --- | --- | --- |
| 생략 | 있음 | 상태 색 | 가능 |
| 생략 | 없음 | 비활성 색 | 불가 |
| `true` | 있음 | 상태 색 | 가능 |
| `true` | 없음 | 상태 색 | 불가 |
| `false` | 있음 · 없음 | 비활성 색 | 불가 |

| 비활성일 때의 부분 | 기본 색 |
| --- | --- |
| 완료 원의 채움 | `disabledContainer` |
| 모든 연결선, 현재 · 대기 원의 테두리 | `disabledOutline` |
| 체크 아이콘, 번호, 라벨, 설명 | `disabledContent` (`disabledForegroundColor` 한 값) |
| 현재 · 대기 원의 채움 | `surface` (비활성에서도 같습니다) |

비활성 스테퍼는 원을 `Clickable` 로 감싸지 않으므로 포커스 · 눌림 효과 · 클릭 커서가 없고, 불투명도도 따로 낮추지 않습니다.

<a id="인터랙션"></a>

## 단계 이동

`onStepChanged` 가 있고 비활성이 아니면 모든 단계의 원을 누를 수 있습니다.

- 원을 누르면 그 단계의 번호(0부터)로 `onStepChanged(index)` 를 부릅니다. 현재 단계의 원을 눌러도 부릅니다.
- 완료 여부와 관계없이 모든 원이 똑같이 눌립니다. 아직 도달하지 않은 단계로 건너뛰는 것을 `Stepper` 가 막지 않습니다.
- 누르는 곳은 원입니다. 라벨, 설명, 연결선은 눌리지 않습니다.
- 키보드에서는 `Tab` 순서로 원을 옮겨 다니고 `Enter` · `Space` 로 누릅니다.
- 현재 단계는 앱이 `currentStep` 을 바꿔 넘기기 전까지 그대로입니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

### 이럴 때 씁니다

- 회원가입, 결제, 설정 마법사 등 다단계 폼
- 사용자가 이전 단계로 돌아가거나 특정 단계로 점프할 수 있어야 할 때
- 단계를 누른 결과를 `onStepChanged` 로 받아 처리하는 흐름

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 컴포넌트 |
| --- | --- |
| 눌러 이동하지 않고 진행 상태만 읽기 전용으로 보여 줄 때 | [Steps](/components/steps) |
| 순서나 진행 개념 없이 서로 독립적인 콘텐츠를 바꿔 보여 줄 때 | [Tabs](/components/tabs) |
| 진행률 하나만 보여 줄 때 | [Progress](/components/progress) |

### 상태와 진입 조건은 앱이 관리합니다

`Stepper` 는 폼을 검증하지 않고, 다음 단계로 넘어가도 되는지 판단하지 않습니다. 현재 단계, 단계에 들어갈 수 있는 조건, 단계마다 보여 줄 화면은 앱이 관리합니다.

<a id="do"></a>

### 이동할 수 있는 단계 제한하기

임의의 단계로 건너뛰는 것을 허용할지는 콜백 안에서 검사합니다. 받아들일 이동만 상태에 반영합니다.

```dart
Stepper(
  currentStep: step,
  steps: steps,
  onStepChanged: (index) {
    // 지금 단계와 그 앞 단계로만 이동합니다.
    if (index <= step) setState(() => step = index);
  },
)
```

- 이렇게 막은 단계의 원도 누를 수 있는 모습(클릭 커서 · 포커스 · 눌림 효과)은 그대로입니다. 단계 하나만 누를 수 없게 하는 값은 없습니다.
- 위 코드에서는 앞 단계로 돌아간 뒤에 원래 단계로 다시 건너갈 수 없습니다. 한 번 도달한 단계까지 열어 두려면 가장 멀리 간 번호를 따로 저장해 비교합니다.

<a id="dont"></a>

### 읽기 전용에 빈 콜백을 넘기지 않기

```dart
// 하지 마세요: 읽기 전용 진행 표시가 목적인데 onStepChanged 를 채워 둡니다.
Stepper(
  currentStep: step,
  steps: steps,
  onStepChanged: (_) {},
)
```

`onStepChanged` 가 `null` 이 아니고 비활성이 아니면 모든 원이 `Clickable` 로 감싸집니다. 포커스 링 · 눌림 효과 · 클릭 커서가 생기고, 눌러도 아무 일이 없는 버튼으로 보조 기술에 알려집니다. 읽기 전용 진행 표시에는 [Steps](/components/steps) 를 씁니다.

`Stepper` 의 모양을 읽기 전용으로 써야 하면 콜백을 생략합니다. 이때 `enabled` 도 생략하면 비활성 색으로 그려지므로, 상태 색으로 보이게 하려면 `enabled: true` 를 함께 줍니다.

```dart
Stepper(
  currentStep: step,
  steps: steps,
  enabled: true,
)
```

### 설명이 필요한 단계

<Cards columns="2">
<Card demo="stepper/do-description" tone="do" eyebrow="이렇게 하세요">

설명을 보여야 하면 `orientation: CoreStepperOrientation.vertical` 을 씁니다.

</Card>
<Card demo="stepper/dont-description" tone="dont" eyebrow="이렇게 하지 마세요">

가로 배치에 `description` 을 넣고 화면에 보이기를 기대하지 않습니다. 가로 배치는 설명을 그리지 않습니다.

</Card>
</Cards>

## 배치

### 폭

| 방향 | Flutter | Jaspr Web |
| --- | --- | --- |
| 가로 | 받은 폭을 채우고 칸이 똑같이 나눕니다. 폭이 정해지지 않은 자리에서는 모든 칸을 가장 넓은 칸의 폭으로 둡니다. | 루트가 부모 폭의 100%를 쓰고 칸이 똑같이 나눕니다. |
| 세로 | 부모가 폭을 강제하지 않으면 내용 폭이고 부모의 최대 폭을 넘지 않습니다. 폭을 강제하는 부모에서는 그 폭을 씁니다. | 루트는 폭을 정하지 않은 세로 flex `<div>` 라 부모의 배치를 따릅니다. 블록 부모에서는 폭을 채웁니다. |

### 좁은 너비

<Preview demo="stepper/narrow" />

- 위 장면은 폭 240에 세 단계를 둔 것입니다. 칸이 좁아지면 라벨이 칸 안에서 줄을 바꿉니다.
- 칸은 원 지름보다 좁아지지 않습니다. 원을 모두 놓을 수 없을 만큼 좁은 자리에서는 줄이 밖으로 넘칩니다.
- `Stepper` 는 스스로 스크롤하지 않고, 화면 폭에 따라 방향을 바꾸지도 않습니다. 단계가 많거나 라벨이 긴 화면에서는 앱이 `orientation` 을 세로로 넘깁니다.

### 오른쪽에서 왼쪽으로 읽는 언어

읽는 방향이 오른쪽에서 왼쪽이면 가로 배치는 첫 단계가 오른쪽에 놓이고, 세로 배치는 원이 글의 오른쪽에 놓입니다.

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

겉모습(색 · 크기 · 간격)과 안쪽 부품의 스타일은 전부 `stepperStyle`(`CoreStepperStyle`) 하나로 바꿉니다. 종류를 고르는 값(`orientation`)과 내용 · 동작(`steps` / `currentStep` / `onStepChanged`)은 위젯 · 컴포넌트 파라미터로 직접 넘깁니다.

<a id="시맨틱-vs-스타일"></a>

### 파라미터와 스타일

- **종류 · 내용 · 동작** — 위젯 파라미터 `orientation`, `steps`, `currentStep`, `onStepChanged`, `enabled`
- **원** — `indicatorSize`, `indicatorBorderRadius`, `indicatorActiveColor`, `indicatorCurrentColor`, `indicatorInactiveColor`, `indicatorBorderColor`, `indicatorCurrentBorderColor`, `indicatorInactiveBorderColor`, `indicatorBorderWidth`
- **원 안** — `indicatorIconStyle`, `iconSizeRatio`, `indicatorNumberActiveStyle`, `indicatorNumberInactiveStyle`
- **연결선** — `connectorActiveColor`, `connectorInactiveColor`, `connectorThickness`, `connectorMargin`, `connectorMarginVertical`, `connectorMinExtent`
- **간격** — `indicatorContentGapStyle`, `labelGapStyle`, `descriptionGapStyle`, `stepPadding`
- **라벨과 설명** — `labelStyle`, `labelVerticalStyle`, `labelHorizontalStyle`, `labelActiveStyle`, `labelUpcomingStyle`, `descriptionStyle`
- **비활성** — `indicatorDisabledColor`, `indicatorDisabledBorderColor`, `connectorDisabledColor`, `disabledForegroundColor`
- **누름과 포커스** — `clickableStyle`

`labelStyle` 은 방향과 상태에 따른 라벨 기본값보다 뒤에 합쳐집니다. 여기에 색을 주면 활성 상태의 대기 단계에서도 옅은 색 대신 그 색이 쓰입니다. 비활성 스테퍼의 라벨 색은 `disabledForegroundColor` 가 정합니다.

### 진행 색 바꾸기

<Preview demo="stepper/styled" />

진행을 나타내는 색은 여러 필드가 나눠 정합니다. 완료 원은 `indicatorActiveColor`, 그 위의 체크는 `indicatorIconStyle`, 현재 원의 테두리는 `indicatorCurrentBorderColor`, 지나온 연결선은 `connectorActiveColor` 입니다.

<Split>

<Code language="dart" title="Stepper 하나만 바꾸기">
Stepper(
  currentStep: currentStep,
  steps: steps,
  onStepChanged: goToStep,
  stepperStyle: CoreStepperStyle(
    indicatorActiveColor: CoreColor.token(CoreColors.success),
    indicatorCurrentBorderColor: CoreColor.token(CoreColors.success),
    indicatorIconStyle: CoreIconStyle(
      color: CoreColor.token(CoreColors.onSuccess),
    ),
    connectorActiveColor: CoreColor.token(CoreColors.success),
    connectorThickness: CoreStrokeWidth.stroke2,
  ),
)
</Code>

<Code language="dart" title="앱 전체 기본값 바꾸기">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: CoreComponentTheme(
    stepper: CoreStepperTheme(
      style: CoreStepperStyle(
        indicatorSize: CoreSize.size32,
        connectorThickness: CoreStrokeWidth.stroke2,
      ),
    ),
  ),
)
</Code>

</Split>

두 예제 모두 Flutter와 Web 코드가 같습니다.

### 포커스 링 모양

원을 감싼 `Clickable` 의 포커스 링 모서리는 `clickableStyle` 의 `borderRadius` 를 따르고, 기본값은 4입니다. 링을 원 모양에 맞추려면 다음처럼 줍니다.

```dart
const CoreStepperStyle(
  clickableStyle: CoreClickableStyle(
    borderRadius: CoreBorderRadius.all(CoreRadius.radius9999),
  ),
)
```

<a id="resolve-chain"></a>

### 값이 정해지는 순서

뒤에 있을수록 우선합니다.

```text
CoreStepperStyle 의 디자인 시스템 기본값
  → CoreComponentTheme.stepper.style    // 프로젝트 공통 (CoreStepperTheme)
  → stepperStyle                        // 인스턴스별
```

글자 · 아이콘 · 간격 · 누름 스타일(`labelStyle` · `descriptionStyle` · `indicatorIconStyle` · `labelGapStyle` · `clickableStyle` 등)은 그 안의 필드끼리 같은 순서로 합쳐집니다. 예를 들어 `descriptionStyle` 에 색만 주면 기본 글자 역할은 남습니다.

`Stepper` 가 값을 정하지 않는 부분에는 안에서 쓰는 컴포넌트의 앱 테마가 적용됩니다. 원의 누름 · 포커스에는 `CoreComponentTheme.clickable` 이, 연결선의 들여쓰기(`indent` · `endIndent`)에는 `CoreComponentTheme.divider` 가 닿습니다. Flutter의 원은 `OutlinedContainer` 라서 `CoreComponentTheme.outlinedContainer` 에서 `Stepper` 가 정하지 않는 값(`padding` · `borderStyle` · `backgroundGradient` 등)도 원에 닿습니다. Web의 원은 `<div>` 라 이 테마를 읽지 않습니다.

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기 (체인)

`withStyle` 은 지금의 `stepperStyle` 위에 넘긴 값을 합친 새 `Stepper` 를 돌려줍니다. 생성자의 `stepperStyle` 과 같게 동작하고, 같은 필드는 뒤에 이은 값이 이깁니다. 두 플랫폼 모두 `Stepper` 의 체인 메서드는 `withStyle` 하나입니다. 색이나 모서리를 한 낱말로 바꾸는 getter 와 `contentPadding` · `backgroundColor` · `borderColor` · `borderWidth` 메서드는 없습니다.

<Preview component="stepper" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class StepperChainExample extends StatefulWidget {
  const StepperChainExample({super.key});

  @override
  State<StepperChainExample> createState() => _StepperChainExampleState();
}

class _StepperChainExampleState extends State<StepperChainExample> {
  int _currentStep = 1;

  void handleStepChanged(int index) {
    setState(() {
      _currentStep = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stepper(
      currentStep: _currentStep,
      onStepChanged: handleStepChanged,
      steps: const [
        CoreStepItem(label: '계정', description: '계정 만들기'),
        CoreStepItem(label: '프로필', description: '프로필 설정'),
        CoreStepItem(label: '완료', description: '모두 끝났어요'),
      ],
    ).withStyle(
      const CoreStepperStyle(
        indicatorActiveColor: CoreColor.token(CoreColors.primary),
        indicatorSize: CoreSize.size40,
        connectorThickness: CoreStrokeWidth.stroke6,
        indicatorContentGapStyle: CoreGapStyle(size: CoreSpace.space12),
      ),
    );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class StepperChainExample extends StatefulComponent {
  const StepperChainExample({super.key});

  @override
  State<StepperChainExample> createState() => _StepperChainExampleState();
}

class _StepperChainExampleState extends State<StepperChainExample> {
  int _currentStep = 1;

  void handleStepChanged(int index) {
    setState(() {
      _currentStep = index;
    });
  }

  @override
  Component build(BuildContext context) {
    return Stepper(
      currentStep: _currentStep,
      onStepChanged: handleStepChanged,
      steps: const [
        CoreStepItem(label: '계정', description: '계정 만들기'),
        CoreStepItem(label: '프로필', description: '프로필 설정'),
        CoreStepItem(label: '완료', description: '모두 끝났어요'),
      ],
    ).withStyle(
      const CoreStepperStyle(
        indicatorActiveColor: CoreColor.token(CoreColors.primary),
        indicatorSize: CoreSize.size40,
        connectorThickness: CoreStrokeWidth.stroke6,
        indicatorContentGapStyle: CoreGapStyle(size: CoreSpace.space12),
      ),
    );
  }
}
```

  </TabItem>
</Tabs>
<!-- CHAIN_SNIPPET:END -->

<Note>

이 예제는 가로 배치입니다. 그래서 `description` 은 그려지지 않고, 세로 배치에서만 쓰는 `indicatorContentGapStyle` 은 화면을 바꾸지 않습니다. 가로 배치의 원과 라벨 사이 간격은 `labelGapStyle` 로 바꿉니다. `indicatorActiveColor` 에 준 `primary` 는 기본값과 같습니다.

</Note>

<a id="접근성-accessibility"></a>

## 접근성

`Stepper` 가 보조 기술에 전달하는 내용은 눌러 이동할 수 있는지와 플랫폼에 따라 다릅니다. 아래에서 "이동할 수 있을 때" 는 `onStepChanged` 가 있고 비활성이 아닐 때입니다.

### 역할

| 상황 | Flutter | Jaspr Web |
| --- | --- | --- |
| 이동할 수 있을 때 | 단계의 원마다 `Clickable` 이 `Semantics(button: true, enabled: true)` 를 붙입니다. | 원을 감싼 `<div>` 에 `role="button"` · `tabindex="0"` · `aria-label` 이 붙고, 현재 단계에는 `aria-current="step"` 도 붙습니다. |
| 콜백이 없거나 비활성일 때 | 버튼 역할을 붙이지 않습니다. | 원은 `role` 이 없는 `<div>` 입니다. `aria-current` 도 붙지 않습니다. |

`Stepper` 자신은 목록이나 묶음 역할을 붙이지 않습니다. Flutter 위젯에는 단계 목록, 현재 단계, 완료 여부를 알리는 `Semantics` 가 없고, Web 루트 `<div>` 에는 `list` · `group` 같은 `role` 이 없습니다. 연결선은 장식으로 그린 `Divider` 라 `separator` 역할과 이름이 없습니다.

### 키보드

| 키 | Flutter | Jaspr Web |
| --- | --- | --- |
| `Tab` / `Shift+Tab` | 이동할 수 있을 때 단계의 원마다 따로 멈춥니다. | 이동할 수 있을 때 단계의 원마다 따로 멈춥니다. |
| `Enter` / `Space` | 포커스된 단계의 번호로 `onStepChanged(index)` 를 부릅니다. | 포커스된 단계의 번호로 `onStepChanged(index)` 를 부릅니다. |
| `ArrowLeft` / `ArrowRight` / `ArrowUp` / `ArrowDown` | 단계 간 이동을 만들지 않았습니다. | 단계 간 이동을 만들지 않았습니다. |
| `Home` / `End` | 첫 단계나 마지막 단계로 가는 처리가 없습니다. | 첫 단계나 마지막 단계로 가는 처리가 없습니다. |

컴포넌트가 처리하는 키는 `Enter` 와 `Space` 입니다. 이동할 수 없는 스테퍼에는 키보드로 도달할 수 있는 요소가 없습니다.

### 스크린 리더

- **Web의 버튼 이름** — `aria-label` 은 `CouiLocalizations.stepperStepLabel` 에서 옵니다(영어 "Step 1: 계정", 한국어 "1단계: 계정"). 완료 여부는 이름에 들어가지 않습니다.
- **Web의 라벨 글** — 라벨 글은 버튼 옆에도 그대로 있습니다. 같은 라벨이 버튼 이름과 일반 글, 두 곳에 놓입니다.
- **Flutter의 버튼 내용** — 같은 문구가 `CoUILocalizations.stepperStepLabel` 에 있지만 위젯이 쓰지 않습니다. 현재 · 대기 단계의 버튼 안에 있는 글은 번호뿐입니다. 완료 단계의 버튼 안에는 이름 없는 체크 아이콘만 있어, 버튼 안에서 오는 이름이 없습니다. 라벨은 버튼 밖의 `Text` 이고, 현재 단계를 알리는 표시도 없습니다.
- **내용 순서** — 위젯 트리와 DOM에는 단계 순서대로 놓입니다. 한 단계 안에서는 원, 라벨 순서이고 세로 배치에서는 그 뒤에 설명이 옵니다. 가로 배치는 설명을 그리지 않으므로 읽을 설명도 없습니다.
- **이동할 수 없을 때** — 번호, 라벨, 설명이 일반 글로 놓입니다. 완료 단계는 번호 대신 이름 없는 체크 아이콘을 그립니다. 어느 단계가 현재인지 알리는 역할이나 속성은 없습니다.
- **진행 변화** — 라이브 영역이 없어 `currentStep` 이 바뀌어도 따로 알리지 않습니다.
- **보이지 않는 라벨 사본** — 가로 배치는 라벨 자리를 잡는 보이지 않는 사본 두 개를 함께 그립니다. 두 사본은 Flutter에서 `ExcludeSemantics`, Web에서 `aria-hidden="true"` 로 읽기 대상에서 뺍니다.

#### 진행 상황을 함께 알리기

"3단계 중 2단계" 처럼 전체 진행을 알려야 하면 바깥에서 묶음 이름을 붙입니다. 화면에 보이는 글로도 적으면 모든 사용자가 같은 정보를 얻습니다. 묶음 이름을 읽는 방식은 보조 기술마다 다를 수 있고, 이 방법은 버튼 하나하나의 이름을 바꾸지 않습니다.

<Split>

<Code language="dart" title="Flutter">
Semantics(
  container: true,
  explicitChildNodes: true,
  label: '가입 진행, 3단계 중 2단계: 프로필',
  child: Stepper(
    currentStep: 1,
    steps: steps,
    onStepChanged: goToStep,
  ),
)
</Code>

<Code language="dart" title="Jaspr Web">
Stepper(
  currentStep: 1,
  steps: steps,
  onStepChanged: goToStep,
  attributes: const {
    'role': 'group',
    'aria-label': '가입 진행, 3단계 중 2단계: 프로필',
  },
)
</Code>

</Split>

### 포커스 관리

- 마운트할 때나 `currentStep` 이 바뀔 때 포커스를 옮기지 않습니다. 키보드로 원을 눌러 단계가 바뀌어도 포커스는 그 원에 남습니다.
- 포커스를 가두지 않습니다. 오버레이가 아닌 인라인 진행 표시라, 마지막 원에서 `Tab` 을 누르면 스테퍼 밖으로 나갑니다.
- 이동할 수 있을 때는 단계 수만큼 `Tab` 정지점이 생깁니다. 방향키로 안에서 옮겨 다니는 방식(roving tabindex)을 쓰지 않아, 8단계 스테퍼에는 정지점이 8개 있습니다.
- 비활성이 되거나 콜백이 없어지면 원이 버튼이 아니게 되어 `Tab` 순서에서 빠집니다.
- 포커스 링은 원을 감싼 `Clickable` 의 링입니다. 모서리 값은 [포커스 링 모양](#포커스-링-모양)에서 바꿉니다.

### 알려진 제약

- **Flutter의 원 버튼에는 단계 이름과 현재 단계 표시가 없습니다.** Web의 `aria-label` · `aria-current="step"` 에 해당하는 것이 없어 같은 스테퍼가 플랫폼에 따라 다르게 전달됩니다. 버튼에 이름을 더할 파라미터가 없습니다. 원은 위젯 안에서 만들고, `CoreStepItem` 은 `label` · `description` 만 받으며, Flutter `Stepper` 에는 `Semantics` 값을 받는 파라미터가 없습니다. 전체 진행은 [위의 방법](#진행-상황을-함께-알리기)으로 알립니다.
- **완료 여부를 알리는 글이나 속성이 없습니다.** Web의 버튼 이름에도 들어가지 않고, Flutter의 완료 버튼에는 안에서 오는 이름이 없습니다. 이동할 수 없는 스테퍼에서는 완료 단계의 번호도 사라집니다.
- **비활성 상태를 알리지 않습니다.** 비활성 스테퍼는 원을 버튼으로 만들지 않으며, 두 플랫폼 모두 비활성임을 알리는 `aria-disabled` 나 `Semantics(enabled: false)` 를 붙이지 않습니다.
- **누르는 영역은 원 크기입니다.** 라벨은 눌리지 않습니다. 기본 지름 24는 포인터 대상의 최소 크기 24×24 논리 픽셀에는 맞지만, 터치가 주된 화면에서 권장하는 48×48보다 작습니다. `indicatorSize` 를 24보다 작게 주면 최소 크기에도 못 미칩니다.
- **일부 구분은 색에 기댑니다.** 지나온 연결선과 남은 연결선은 두께가 같고 색(`primary` ↔ `outlineVariant`)만 다릅니다. 현재 단계와 대기 단계의 원은 둘 다 번호가 든 테두리 원이고, 상태에 따라 다른 것은 테두리와 번호의 색입니다. 두 단계의 라벨은 가로 배치에서는 색과 굵기가, 세로 배치에서는 색만 다릅니다. 완료 단계는 체크 아이콘으로도 구분됩니다. 색 강제 모드(forced-colors)는 작성한 색을 시스템 색으로 바꿀 수 있고, Web에는 이 모드를 위한 `Stepper` 전용 스타일이 없습니다. 그래서 지나온 연결선과 남은 연결선, 현재 · 대기 원의 테두리 구분이 사라질 수 있습니다. 진행 상황을 색에만 기대어 전달하지 마세요.
- **비활성 스테퍼에서는 현재 단계와 대기 단계의 원 테두리 · 번호 · 라벨 색이 같습니다.** 기본 스타일에서 가로 배치는 라벨 굵기만 다르고, 세로 배치는 번호를 빼면 두 단계의 모양이 같습니다. 읽기 전용으로 현재 위치를 보여야 하면 `enabled: true` 를 줍니다.
- **Flutter에서 글자 크기를 키워도 원은 커지지 않습니다.** 번호와 라벨은 시스템 글자 크기 설정을 따르지만, 원 지름은 이 설정을 따르지 않습니다.

> 전역 축(동작 줄이기 · 고대비 · 색 강제 모드 · 시맨틱 역할 · 최소 터치 타겟)은
> [접근성](/accessibility) 페이지가 한 곳에서 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

클래스 이름은 두 플랫폼 모두 `Stepper` 이고, `steps` · `currentStep` · `orientation` · `onStepChanged` · `enabled` · `stepperStyle` 의 이름과 `CoreStepperTheme` 이 같습니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 가로 배치를 그리는 방법 | 같은 폭의 칸을 놓는 전용 레이아웃에 단계마다 `Column` 을 둡니다. | `<div>` 의 CSS flex를 쓰고, 칸마다 줄 폭을 똑같이 나눕니다. |
| 세로 배치를 그리는 방법 | 단계마다 `IntrinsicHeight` + `Row` 를 만들어 `Column` 에 쌓습니다. | `<div>` 의 CSS flex와 인라인 스타일을 씁니다. |
| 원 | `OutlinedContainer` | `<div>` |
| 누르기와 연결선 | `Clickable` · `Divider` | `Clickable` · `Divider` |
| 체크 아이콘 | `Icon(LucideIcons.check)`. 크기는 지름 × `iconSizeRatio` 입니다. | 같은 아이콘. 크기를 정수로 반올림합니다. |
| 버튼 이름과 현재 단계 | 컴포넌트가 붙이지 않습니다. | `aria-label` 과 `aria-current="step"` 을 붙입니다. |
| 세로 배치의 폭 | 부모가 강제하지 않으면 내용 폭입니다. | 부모의 CSS 배치를 따릅니다. |
| `theme.scaling` 과 원 지름 | 기본 지름에는 배율을 곱합니다. `indicatorSize` 를 직접 주면 그 값을 그대로 쓰고, 체크 아이콘 크기에는 배율이 곱해집니다. | Web 테마에는 `theme.scaling` 이 없습니다. 원 지름은 `rem` 단위라 브라우저의 루트 글자 크기를 따릅니다. |
| HTML 속성 | 없습니다. | `id` · `classes` · `css` · `attributes` · `eventHandlers` 는 루트 `<div>` 에 적용됩니다. |

<a id="props-parameters"></a>

## API

Flutter와 Jaspr Web이 아래 속성을 같은 이름으로 씁니다.

### `Stepper` 속성

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `steps` | `List<CoreStepItem>` | 필수 | 단계 목록. 넘긴 순서대로 놓습니다. |
| `currentStep` | `int` | `0` | 현재 단계의 번호(0부터). `steps.length` 이상이면 모두 완료로 그립니다. |
| `orientation` | `CoreStepperOrientation` | `.horizontal` | 배치 방향. `horizontal` 또는 `vertical` 입니다. |
| `onStepChanged` | `ValueChanged<int>?` | `null` | 단계의 원을 누르면 그 번호로 부릅니다. |
| `enabled` | `bool?` | `null` | 활성 여부. `null` 이면 `onStepChanged != null` 을 따릅니다. 콜백이 없는 스테퍼는 비활성 색으로 그려집니다. |
| `stepperStyle` | `CoreStepperStyle?` | `null` | 이 인스턴스의 겉모습. 필드는 아래 표에 있습니다. |
| `key` | `Key?` | `null` | 위젯 · 컴포넌트의 키 |

### `CoreStepItem` 필드

두 플랫폼이 같은 클래스를 쓰고, `const` 로 만들 수 있습니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `label` | `String` | 필수 | 단계의 이름 |
| `description` | `String?` | `null` | 라벨 아래의 설명. 세로 배치에서만 그립니다. |

### 웹 전용

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `id` | `String?` | 루트 `<div>` 의 HTML id |
| `classes` | `String?` | 루트에 덧붙이는 CSS 클래스 |
| `css` | `Styles?` | 루트에 덧붙이는 인라인 스타일 |
| `attributes` | `Map<String, String>?` | 루트의 HTML 속성(`role`, `aria-label`, `data-*`) |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | 루트의 DOM 이벤트 처리 |

### 그 밖의 멤버

| 이름 | 설명 |
| --- | --- |
| `withStyle(CoreStepperStyle patch)` | `stepperStyle` 에 `patch` 를 합친 새 `Stepper` 를 돌려줍니다. 겹치는 필드는 `patch` 가 이깁니다. |
| `copyWith({steps, currentStep, orientation, onStepChanged, enabled, stepperStyle, key})` | 바꾼 값으로 사본을 만듭니다. `null` 을 넘긴 항목은 원래 값이 남습니다. Web은 웹 전용 속성도 받습니다. |

### 테마

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `CoreComponentTheme.stepper` | `CoreStepperTheme?` | 앱 전체의 Stepper 테마. `style`(`CoreStepperStyle?`) 하나를 가집니다. |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreStepperStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `indicatorActiveColor` | `CoreColor?` | Indicator (circle) fill colour for the completed steps. Falls back to [defaultIndicatorActiveColor]. |
| `indicatorCurrentColor` | `CoreColor?` | Indicator fill colour for the current step. Falls back to [defaultIndicatorCurrentColor] — the same fill while the stepper is disabled. |
| `indicatorInactiveColor` | `CoreColor?` | Indicator fill colour for upcoming steps. Falls back to [defaultIndicatorInactiveColor]. |
| `indicatorBorderColor` | `CoreColor?` | Indicator border stroke colour — a ring on **every** step's circle, whatever its state. |
| `indicatorCurrentBorderColor` | `CoreColor?` | Ring colour of the current step's circle. Falls back to [defaultIndicatorCurrentBorderColor]; [indicatorBorderColor], when stated, wins over it while the stepper is enabled. |
| `indicatorInactiveBorderColor` | `CoreColor?` | Ring colour of an upcoming step's circle. Falls back to [defaultIndicatorInactiveBorderColor]; [indicatorBorderColor], when stated, wins over it. |
| `indicatorBorderWidth` | `double?` | Indicator border stroke width (logical px). Falls back to [defaultIndicatorBorderWidth] wherever a ring is drawn — the current and upcoming circles always, a completed one only when the caller opts in. |
| `indicatorSize` | `double?` | Indicator diameter (logical px). |
| `indicatorBorderRadius` | `CoreBorderRadius?` | Indicator (circle) corner radius override. Falls back to [defaultIndicatorBorderRadius] (a full circle) when null. |
| `indicatorDisabledColor` | `CoreColor?` | Indicator fill colour of a completed step while the stepper is disabled. Falls back to [defaultIndicatorDisabledColor]. The current and upcoming circles keep [indicatorCurrentColor] / [indicatorInactiveColor] — their fill is the surface either way. |
| `indicatorDisabledBorderColor` | `CoreColor?` | Ring colour of the current and upcoming steps' circles while the stepper is disabled. Falls back to [defaultIndicatorDisabledBorderColor]. |
| `connectorActiveColor` | `CoreColor?` | Connector line colour for completed segments. Falls back to [defaultConnectorActiveColor]. |
| `connectorInactiveColor` | `CoreColor?` | Connector line colour for upcoming segments. Falls back to [defaultConnectorInactiveColor]. |
| `connectorDisabledColor` | `CoreColor?` | Connector line colour while the stepper is disabled — every segment. Falls back to [defaultConnectorDisabledColor]. |
| `connectorThickness` | `double?` | Connector line thickness (logical px). |
| `indicatorContentGapStyle` | `CoreGapStyle?` | Gap between the indicator column and the step content, passed to `Gap(gapStyle: …)` on both platforms. Laid over [defaultIndicatorContentGapStyle]. |
| `stepPadding` | `CoreEdgeInsets?` | Padding below each step content in the vertical layout. Falls back to [defaultStepPadding] when null. |
| `connectorMargin` | `double?` | Margin between a circle and each half-line beside it in the horizontal layout (logical px) — the line leaving the circle's start and the one reaching its end. Falls back to [defaultConnectorMargin] when null. |
| `connectorMarginVertical` | `double?` | Margin above and below a connector in the vertical layout (logical px). Falls back to [defaultConnectorMarginVertical] when null. |
| `labelGapStyle` | `CoreGapStyle?` | Gap between the indicator and its label in the horizontal layout, passed to `Gap(gapStyle: …)` on both platforms. Laid over [defaultLabelGapStyle]. |
| `descriptionGapStyle` | `CoreGapStyle?` | Gap between a step's label and its description, passed to `Gap(gapStyle: …)` on both platforms. Laid over [defaultDescriptionGapStyle]. |
| `connectorMinExtent` | `double?` | Minimum extent (length) of the connector in the vertical layout (logical px). Falls back to [defaultConnectorMinExtent] when null. |
| `iconSizeRatio` | `double?` | Check icon size ratio relative to the indicator diameter. Falls back to [defaultIconSizeRatio] when null. |
| `disabledForegroundColor` | `CoreColor?` | Ink of the check glyph, the step numbers, the labels and the descriptions while the stepper is disabled. Falls back to [defaultDisabledForegroundColor], and wins over the colour the same slot states for an enabled stepper. |
| `labelStyle` | `CoreTextStyle?` | Step label text style override for every step, in either orientation. Merged on top of the orientation default and, on the current step, on top of the [labelActiveStyle] overlay too, so a weight stated here reaches every step, the current one included. |
| `descriptionStyle` | `CoreTextStyle?` | Step description text style override. |
| `indicatorIconStyle` | `CoreIconStyle?` | Indicator icon style (applied when an indicator renders an icon — e.g. checkmark for completed steps). |
| `indicatorNumberActiveStyle` | `CoreTextStyle?` | Current-step indicator number text style override. `null` → [defaultIndicatorNumberActiveStyle]. |
| `indicatorNumberInactiveStyle` | `CoreTextStyle?` | Inactive (pending-step) indicator number text style override. `null` → [defaultIndicatorNumberInactiveStyle]. |
| `labelVerticalStyle` | `CoreTextStyle?` | Step label text style override applied in vertical orientation. `null` → [defaultLabelVerticalStyle]. Merged with [labelStyle] on top (per-instance label override applies regardless of orientation). |
| `labelHorizontalStyle` | `CoreTextStyle?` | Step label text style override applied in horizontal orientation. `null` → [defaultLabelHorizontalStyle]. Merged with [labelStyle] on top. |
| `labelActiveStyle` | `CoreTextStyle?` | Overlay for the current step's label, in either orientation. Merged on top of [defaultLabelActiveStyle]; the result sits between the orientation default and the per-instance [labelStyle]. |
| `labelUpcomingStyle` | `CoreTextStyle?` | Overlay for an upcoming step's label, in either orientation. Merged on top of [defaultLabelUpcomingStyle]; the result sits between the orientation default and the per-instance [labelStyle]. Only the visible label takes it — the invisible layers that reserve the column's width stay the current / reached styles, so an overlay that changes the weight or size of an upcoming label can outgrow them. |
| `clickableStyle` | `CoreClickableStyle?` | Style for each indicator's `Clickable` — press scale, durations, focus ring, disabled opacity. Laid over [defaultClickableStyle] and passed to the `Clickable` as is; the `Clickable` fills in the rest. |

<!-- STYLE_TABLE:END -->

<Note>

표의 설명에 덧붙입니다.

- 세로 배치에서만 쓰는 필드는 `indicatorContentGapStyle`, `stepPadding`, `connectorMarginVertical`, `connectorMinExtent`, `descriptionGapStyle`, `descriptionStyle`, `labelVerticalStyle` 입니다.
- 가로 배치에서만 쓰는 필드는 `connectorMargin`, `labelGapStyle`, `labelHorizontalStyle` 입니다. `labelUpcomingStyle` 설명이 말하는 보이지 않는 라벨 사본도 가로 배치에만 있습니다.
- 비활성 스테퍼의 현재 · 대기 원 테두리는 `indicatorBorderColor` 를 줘도 `indicatorDisabledBorderColor`(없으면 `disabledOutline`)를 씁니다. 완료 원에 두른 `indicatorBorderColor` 는 비활성에서도 남습니다.
- `clickableStyle` 의 `disabledOpacity` 는 적용되지 않습니다. 비활성 스테퍼는 원을 `Clickable` 로 감싸지 않습니다.

</Note>

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="3">
<Card demo="stepper/related-steps" title="Steps">

눌러 이동하지 않는 읽기 전용 진행 상태 표시에 씁니다. 자세한 내용은 [Steps](/components/steps) 를 보세요.

</Card>
<Card demo="stepper/related-tabs" title="Tabs">

순서 없이 독립적인 콘텐츠를 바꿔 보여 줍니다. 자세한 내용은 [Tabs](/components/tabs) 를 보세요.

</Card>
<Card demo="stepper/related-progress" title="Progress">

진행률 하나를 보여 줍니다. 자세한 내용은 [Progress](/components/progress) 를 보세요.

</Card>
</Cards>

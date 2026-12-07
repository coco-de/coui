---
title: Steps
description: 진행 단계를 시각적으로 표시하는 스텝 인디케이터
category: layout
platforms: [flutter, web]
related: [step-item, stepper, progress]
tags: [steps, progress, indicator, workflow]
template: v2
source: layout/steps
---

# Steps

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

`Steps` 는 여러 단계로 된 절차가 어디까지 왔는지 보여 주는 읽기 전용 컴포넌트입니다. 번호 원을 연결선으로 잇는 `numbered`(기본)와, 단계마다 상태 아이콘 · 이름 · 짧은 글을 한 줄씩 쌓는 `list` 두 모양이 있습니다. 값을 바꿔 보며 확인하고, 만들어진 코드를 복사하세요.

`currentStep` 은 0부터 셉니다. 단계가 넷이라 4를 고르면 모든 단계가 완료가 됩니다. `list` 는 `vertical` 을 읽지 않고 설명도 그리지 않아, 두 값을 바꿔도 그림이 그대로입니다. `세 번째 단계 실패` 를 켜면 그 단계는 `currentStep` 과 상관없이 실패로 그려집니다.

<Playground component="steps" />

단계 하나는 `CoreStepData` 이고 `title` 만 필수입니다. `status` 를 비운 단계의 완료 · 진행 중 · 대기는 `currentStep` 하나로 정해집니다.

```dart
Steps(
  currentStep: 2,
  items: [
    CoreStepData(title: '계정 만들기', description: '이메일로 가입해요'),
    CoreStepData(title: '이메일 인증', description: '받은편지함을 확인해 주세요'),
    CoreStepData(title: '프로필 설정', description: '정보를 입력해 주세요'),
    CoreStepData(title: '완료', description: '시작할 준비가 됐어요'),
  ],
)
```

Flutter와 Web 코드가 같습니다.

## 구조

`numbered` 의 단계 하나는 원, 연결선, 글(제목과 설명)로 이루어집니다. 부분을 바꿔 끼우는 위젯 슬롯은 없고, 제목과 설명은 `CoreStepData` 의 문자열에서 옵니다. 아래 그림은 세로 배치입니다.

<Anatomy demo="steps/anatomy">
<AnatomyItem part="container" side="right" name="Container">

단계를 `items` 순서대로 담는 상자입니다. 스스로 칠하는 배경과 테두리는 없습니다.

</AnatomyItem>
<AnatomyItem select="div:has(> svg)" side="top" name="indicator">

단계의 상태를 나타내는 원입니다. 기본 지름은 28입니다. 완료한 단계는 번호 대신 체크를, 실패한 단계는 가위표를 그립니다.

</AnatomyItem>
<AnatomyItem select="span > span" side="left" name="number">

진행 중 · 대기 단계의 번호입니다. 목록에서의 순번(1부터)이고, `labelLarge` 역할에 SemiBold 입니다.

</AnatomyItem>
<AnatomyItem select="div:first-child + div + div" side="left" name="connector">

다음 단계의 원으로 이어지는 선입니다. 기본 두께는 1이고, 마지막 단계에는 없습니다.

</AnatomyItem>
<AnatomyItem part="label" name="title">

단계의 제목입니다. `titleSmall` 역할에 SemiBold 입니다.

</AnatomyItem>
<AnatomyItem select="div:first-child + div + div > div + div > span" side="right" name="description">

선택 사항인 설명입니다. `bodySmall` 역할과 `onSurfaceVariant` 색입니다.

</AnatomyItem>
</Anatomy>

`list` 는 원과 연결선 대신 [StepItem](/components/step-item) 행을 쌓습니다. 행은 앞에서부터 상태 아이콘, 이름, 오른쪽 글(`trailing`)의 순서입니다.

<a id="변형-variants"></a>

## Variant

`variant` 는 배치 모양을 고릅니다. 데이터(`CoreStepData`)와 상태를 정하는 규칙은 두 모양이 같습니다.

### numbered

번호 원과 연결선으로 단계를 잇습니다. 기본값(`CoreStepsVariant.defaultVariant`)이며, 세로와 가로([배치](#배치))를 고를 수 있습니다.

<Preview demo="steps/variant-numbered" />

### 목록 (`variant: list`)

번호 원과 연결선 대신 단계마다 [`StepItem`](/components/step-item) 행을 하나씩 세로로 쌓습니다. 행은 상태 아이콘(완료 `circle-check` · 진행 중 `circle-dot` · 대기 `circle` · 실패 `circle-x`), 한 줄 이름, 행 끝의 오른쪽 글(`trailing`)입니다.

<Preview demo="steps/variant-list" />

```dart
Steps(
  variant: CoreStepsVariant.list,
  currentStep: 1,
  items: [
    CoreStepData(title: '의존성 설치', trailing: '12초'),
    CoreStepData(title: '테스트 실행', trailing: '41초'),
    CoreStepData(title: '린트', status: CoreStepStatus.failed, trailing: 'exit 1'),
    CoreStepData(title: '배포', trailing: '대기 중'),
  ],
)
```

- **늘 세로입니다.** `vertical` 은 `numbered` 만 읽고 `list` 는 무시합니다. `vertical: false` 를 줘도 같은 열이 나옵니다.
- **받은 폭을 채웁니다.** 오른쪽 글이 행 끝에 붙으려면 목록의 폭이 필요하므로, 폭은 목록을 담는 쪽(카드 · 페이지 열)이 정합니다.
- **`description` 은 그리지 않습니다.** 행은 한 줄입니다.
- **행의 치수와 색은 `StepItem` 의 것입니다.** `stepsStyle.stepItemStyle` 로 덮으면 모든 행에 적용됩니다. `list` 는 `CoreStepsStyle` 의 다른 필드를 그리는 데 쓰지 않습니다.

<a id="동작-스펙-behavior"></a>

## 상태

### 상태 표시

단계의 상태는 `status` 를 적었으면 그 값이고, 비웠으면 위치로 정합니다. 위치로 정할 때의 기준은 `currentStep` 입니다.

| 위치 (0부터 센 순번, `status` 를 비운 단계) | 상태 |
| --- | --- |
| 순번 < `currentStep` | 완료 `done` |
| 순번 = `currentStep` | 진행 중 `current` |
| 순번 > `currentStep` | 대기 `todo` |

`currentStep` 이 `items` 의 개수 이상이면 `status` 를 비운 단계가 모두 완료이고, 음수면 모두 대기입니다.

네 상태는 `numbered` 에서 아래처럼 그립니다.

<Preview demo="steps/status" />

| 상태 | 원 | 원 안 | 제목 색 |
| --- | --- | --- | --- |
| `done` | `primary` 채움 | `onPrimary` 체크 | `onSurface` |
| `current` | `primary` 채움 | `onPrimary` 번호 | `onSurface` |
| `todo` | `surface` 채움과 `outlineVariant` 1 두께 테두리 | `onSurfaceVariant` 번호 | `onSurfaceVariant` |
| `failed` | `error` 채움 | `onError` 가위표 | `onSurface` |

- 번호와 제목은 모든 단계가 SemiBold 라 굵기로는 현재 단계를 가르지 않습니다. 대기 단계와는 채운 원과 제목 색으로, 완료한 단계와는 원 안의 번호로 갈립니다.
- 실패한 단계의 제목은 대기 단계처럼 낮추지 않습니다.
- 설명 색은 상태와 상관없이 `onSurfaceVariant` 입니다.

같은 네 상태를 `list` 는 행의 아이콘과 색으로 말합니다. `numbered` 의 완료 원은 `primary` 이지만 `list` 의 완료 아이콘은 `success` 입니다. 행 하나를 따로 쓰는 법은 [StepItem 의 상태](/components/step-item#상태-status)를 보세요.

<Preview demo="steps/status-list" />

| 상태 | 아이콘 | 아이콘 색 | 이름 색 | 오른쪽 글 색 |
| --- | --- | --- | --- | --- |
| `done` | `circle-check` | `success` | `onSurface` | `onSurfaceSubtle` |
| `current` | `circle-dot` | `primary` | `onSurface` | `onSurfaceSubtle` |
| `todo` | `circle` | `onSurfaceSubtle` | `onSurfaceVariant` | `onSurfaceSubtle` |
| `failed` | `circle-x` | `error` | `onSurface` | `onErrorContainer` |

### 단계별 상태 (`status`)

`currentStep` 은 위치로 상태를 정합니다. 앞은 완료, 그 자리는 진행 중, 뒤는 대기입니다. "여기서 멈췄다"(실패)는 어떤 위치로도 말할 수 없으므로, 단계는 자기 `status` 를 직접 가질 수 있습니다.

<Preview demo="steps/mixed-status" />

```dart
Steps(
  currentStep: 1,
  items: [
    CoreStepData(title: '계정 만들기'), // 위치로 → 완료
    CoreStepData(title: '이메일 인증'), // 위치로 → 진행 중
    CoreStepData(title: '프로필 설정', status: CoreStepStatus.failed), // 직접 → 실패
  ],
)
```

`status` 를 가진 단계와 없는 단계는 한 목록에 섞여도 됩니다. 각 단계가 따로 정해집니다. 두 플랫폼 모두 `CoreStepStatus.effective` 라는 같은 규칙을 쓰므로, 일부 단계에만 적은 목록도 두 플랫폼에서 같은 상태가 됩니다. 진행 중(`current`)을 여러 단계에 주는 것도 막지 않습니다.

### 커넥터

- `numbered` 는 단계 사이를 선으로 잇습니다. 세로 배치는 세로선, 가로 배치는 가로선입니다. 선은 원과의 간격만 남기고 두 원 사이를 채웁니다.
- 선의 색은 그 선이 **나가는** 단계의 상태가 정합니다. 완료한 단계에서 나가는 구간은 `activeConnectorColor`(기본 `primary`), 진행 중 · 대기 · 실패 단계에서 나가는 구간은 `connectorColor`(기본 `outlineVariant`)입니다. 다음 단계의 상태는 보지 않습니다.
- 원과 선 사이 간격은 세로 4, 가로 8입니다. 가로 행은 선이 옆으로 뻗으므로 더 넓게 둡니다(`indicatorConnectorGapStyle` · `indicatorConnectorGapHorizontalStyle`).
- `list` 에는 연결선이 없습니다.

### 인터랙션

`Steps` 는 읽기 전용입니다. 단계를 누를 때 부르는 콜백과 비활성(`enabled`) 속성이 없고, 단계마다 hover · pressed · focus 모양을 따로 그리지 않습니다. 눌러서 단계를 옮겨야 하면 [Stepper](/components/stepper)를 씁니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

### 이럴 때 씁니다

- 주문 진행, 배송 추적, 절차 안내처럼 진행 단계를 보여 줄 때
- 각 단계의 완료 · 진행 중 · 대기 · 실패 상태를 눈으로 구분해야 할 때
- 실행 기록 · 배포 로그처럼 단계마다 상태와 짧은 결과(걸린 시간, 사유)를 한 줄씩 알릴 때 (`variant: CoreStepsVariant.list`)

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 컴포넌트 |
| --- | --- |
| 사용자가 단계를 눌러 이동할 때 | [Stepper](/components/stepper) |
| 진행률 하나를 막대로 보여 줄 때 | [Progress](/components/progress) |
| 목록의 행을 하나씩 직접 놓거나 다른 목록에 끼울 때 | [StepItem](/components/step-item) (`list` 가 쌓는 바로 그 행) |
| 정해진 단계 없이 사건을 시간순으로 늘어놓을 때 | [Timeline](/components/timeline) |

### 진행은 앱이 넘깁니다

`Steps` 는 `currentStep` 을 스스로 바꾸지 않습니다. 절차가 다음 단계로 가면 앱이 새 `currentStep`(0부터 세는 순번)이나 새 `items` 를 넘겨 다시 그립니다. `currentStep` 하나만 바꿔도 `status` 를 비운 단계의 색과 아이콘이 함께 바뀌므로, 단계마다 색을 계산할 필요가 없습니다.

<a id="do"></a>

### Steps 와 Stepper

이름이 비슷하지만 서로 다른 컴포넌트입니다. 단계 데이터의 타입과 속성 이름이 달라 그대로 바꿔 쓸 수 없습니다. 진행 상태만 보여 주면 `Steps`, 눌러서 이동해야 하면 `Stepper` 를 씁니다.

| 항목 | `Steps` | `Stepper` |
| --- | --- | --- |
| 하는 일 | 어디까지 왔는지 보여 줍니다. | 단계를 보여 주고, 원을 눌러 이동하게 합니다. |
| 단계 데이터 | `items` 에 `CoreStepData`(`title` · `description` · `status` · `trailing`) | `steps` 에 `CoreStepItem`(`label` · `description`) |
| 단계 상태 | `done` · `current` · `todo` · `failed`. 단계마다 직접 정할 수 있습니다. | `currentStep` 앞은 완료, 그 자리는 현재, 뒤는 대기입니다. 실패 상태가 없습니다. |
| 누르기 | 콜백이 없습니다. | `onStepChanged` 가 누른 원의 순번을 받습니다. |
| 비활성 | 없습니다. | `enabled`. 비우면 `onStepChanged` 가 있을 때만 활성입니다. |
| 방향 | `vertical`. 기본은 세로입니다. | `orientation`. 기본은 가로입니다. |
| 모양 | `variant`: `numbered` · `list` | 번호 원과 연결선 |
| 설명 | `numbered` 는 두 방향 모두 그리고, `list` 는 그리지 않습니다. | 세로 방향에서만 그립니다. |
| 겉모습 | `stepsStyle` | `stepperStyle` |

`enabled` 를 정하지 않은 `Stepper` 를 `onStepChanged` 없이 놓으면 비활성 색으로 그려집니다. 보여 주기만 할 때는 `Steps` 를 씁니다.

<a id="dont"></a>

### 누를 수 있는 것처럼 꾸미지 않기

`Steps` 전체를 누르기 위젯으로 감싸서 단계 이동을 흉내 내지 않습니다. 단계마다 받는 콜백이 없어 어느 단계를 눌렀는지 알 수 없고, 단계는 포커스를 받지 않아 키보드로 고를 수도 없습니다.

<Split>

<Code language="dart" title="이렇게 하세요 — 눌러 이동하면 Stepper">
Stepper(
  currentStep: _step,
  steps: const [
    CoreStepItem(label: '계정'),
    CoreStepItem(label: '프로필'),
    CoreStepItem(label: '완료'),
  ],
  onStepChanged: (index) => setState(() => _step = index),
)
</Code>

<Code language="dart" title="이렇게 하지 마세요 (Flutter)">
// 어느 단계를 눌러도 같은 일이 일어납니다.
GestureDetector(
  onTap: () => setState(() => _step++),
  child: Steps(currentStep: _step, items: items),
)
</Code>

</Split>

### 상태를 전하는 법

<Cards columns="2">
<Card demo="steps/do-failed" tone="do" eyebrow="이렇게 하세요">

실패한 단계에는 `status: CoreStepStatus.failed` 를 줍니다. 아이콘의 모양과 색이 함께 바뀌고, 오른쪽 글에 이유를 덧붙일 수 있습니다.

</Card>
<Card demo="steps/dont-failed" tone="dont" eyebrow="이렇게 하지 마세요">

`currentStep` 만 실패한 자리에 두지 않습니다. 오른쪽 글에 실패를 적어도 아이콘은 진행 중으로 남습니다.

</Card>
<Card demo="steps/do-state-text" tone="do" eyebrow="이렇게 하세요">

상태를 글로도 적습니다. `numbered` 는 `description`, `list` 는 `trailing` 에 적습니다.

</Card>
<Card demo="steps/dont-state-text" tone="dont" eyebrow="이렇게 하지 마세요">

상태를 원 안의 표시와 색에만 맡기지 않습니다. 완료 · 실패 아이콘에는 읽을 이름이 없습니다([스크린 리더](#스크린-리더)).

</Card>
<Card demo="steps/do-horizontal" tone="do" eyebrow="이렇게 하세요">

가로 배치에는 단계 수를 적게 두고 이름을 짧게 씁니다.

</Card>
<Card demo="steps/dont-horizontal" tone="dont" eyebrow="이렇게 하지 마세요">

가로 배치에 긴 이름과 설명을 넣지 않습니다. 단계 칸이 폭을 똑같이 나눠 써서 글이 여러 줄로 꺾입니다. 이런 내용은 세로 배치에 둡니다.

</Card>
</Cards>

## 배치

`numbered` 는 `vertical` 로 방향을 고릅니다. `list` 는 늘 세로입니다.

### 세로 (기본)

`vertical: true` 가 기본입니다. 단계마다 한 줄이고, 줄의 시작 쪽에 원과 연결선이, 그 옆에 제목과 설명이 놓입니다. 원 열과 글 사이는 20이고, 마지막이 아닌 단계는 아래에 32의 여백을 둡니다.

### 가로 (`vertical: false`)

<Preview demo="steps/horizontal" />

```dart
Steps(
  currentStep: 1,
  vertical: false,
  items: [
    CoreStepData(title: '장바구니'),
    CoreStepData(title: '배송'),
    CoreStepData(title: '결제'),
    CoreStepData(title: '확인'),
  ],
)
```

- 원이 한 줄에 놓이고, 원 사이에 가로 연결선이 그려집니다. 각 단계의 제목과 설명은 자기 원 아래에 놓입니다.
- 모든 단계 칸의 폭이 같습니다. 글은 자기 칸 안에서 줄을 바꿉니다.
- 글 위의 간격은 12이고, 마지막이 아닌 단계는 읽는 방향의 끝 쪽에 16의 여백을 둡니다.

### 폭과 높이

| 모양 | Flutter | Jaspr Web |
| --- | --- | --- |
| 세로 `numbered` | 글에 맞춘 폭을 갖고, 부모의 최대 폭을 넘으면 줄을 바꿉니다. 부모가 폭을 정해 주면 그 폭을 씁니다. | 블록 부모에서는 폭을 채우고, 가로 flex 부모에서는 내용에 맞춘 폭이 됩니다. |
| 가로 `numbered` · `list` | 받은 폭을 채웁니다. `Row` 안이나 가로 스크롤처럼 폭이 정해지지 않은 자리에서는 레이아웃 오류가 나므로 `Expanded` 나 `SizedBox` 로 폭을 줍니다. | 루트가 부모 폭의 100%(`w-full`)를 씁니다. 폭을 줄이려면 폭을 정한 상자에 담습니다. |

높이는 두 플랫폼 모두 내용이 정합니다. `Steps` 는 스스로 스크롤하지 않으므로, 단계가 많으면 스크롤 영역에 넣습니다.

### 좁은 너비

<Preview demo="steps/narrow" />

- `list` 는 이름이 길면 한 줄에서 말줄임표로 줄이고, 오른쪽 글은 자기 폭을 지킵니다. 오른쪽 글은 줄어들거나 말줄임표로 끊기지 않아, 행에 남는 자리보다 길면 Flutter 는 `Row` 넘침 오류가 나고 Web 은 글이 행 밖으로 넘칩니다. 짧게 적습니다. 위 장면은 최대 폭 240입니다.
- 세로 `numbered` 는 제목과 설명이 줄을 바꿉니다.
- 가로 `numbered` 는 단계 칸이 함께 좁아집니다. Flutter 에서는 칸의 폭이 원과 양쪽 간격(기본값으로 28 + 8 + 8 = 44)보다 좁아지면 원이 있는 줄이 넘칩니다.
- 화면 폭에 따라 방향이나 모양을 스스로 바꾸지는 않습니다. 좁은 화면에서는 앱이 `vertical` 을 바꿔 넘깁니다.

## 테마와 스타일

겉모습(색 · 크기 · 간격 · 글자)은 `stepsStyle`(`CoreStepsStyle`) 하나로 바꿉니다. 데이터는 `items` · `currentStep`, 모양과 방향은 `variant` · `vertical` 로 따로 넘깁니다.

### 필드가 적용되는 곳

| 대상 | 필드 |
| --- | --- |
| 원 | `indicatorSize`, `indicatorBorderRadius`, `activeIndicatorColor`(완료 · 진행 중), `failedIndicatorColor`, `indicatorColor` · `indicatorBorderColor` · `indicatorBorderWidth`(대기) |
| 원 안 | `activeLabelColor`, `inactiveLabelColor`, `failedLabelColor`, `labelStyle`, `iconSizeRatio` |
| 연결선 | `connectorColor`, `activeConnectorColor`, `connectorThickness` |
| 글 | `titleColor`, `inactiveTitleColor`, `descriptionColor`, `titleStyle`, `currentTitleStyle`, `descriptionStyle` |
| 세로 배치만 | `indicatorContentGapStyle`, `indicatorConnectorGapStyle`, `stepPadding` |
| 가로 배치만 | `indicatorConnectorGapHorizontalStyle`, `stepPaddingHorizontal` |
| `list` 만 | `stepItemStyle` |

`stepItemStyle` 을 뺀 필드는 `numbered` 에만 적용됩니다. `titleStyle` 은 현재 단계를 포함한 모든 제목에 적용되고, 현재 단계만 다르게 하려면 `currentTitleStyle` 을 씁니다. 두 값이 같은 항목을 정하면 `titleStyle` 이 이깁니다. 글자 색은 색 필드로 정합니다.

`stepPadding` 에는 `CoreEdgeInsets.only` 나 `symmetric` 처럼 읽는 방향과 무관한 값을 줍니다. `CoreEdgeInsets.directional` 값을 주면 두 플랫폼 모두 `variant` 와 방향에 상관없이 `ArgumentError` 가 납니다. `stepPaddingHorizontal` 은 좌우 값이 다르면 `CoreEdgeInsets.directional` 로 줍니다. 좌우를 고정한 값은 오른쪽에서 왼쪽으로 읽는 화면에서 Flutter 와 Web 의 여백 위치가 다릅니다.

디자인 시스템 기본값은 `CoreStepsStyle` 의 `default` 로 시작하는 상수(`CoreStepsStyle.defaultIndicatorSize` 등)에 있고, Flutter와 Web이 같은 상수를 읽습니다.

### 밀도

앱의 밀도(`CoUIApp(density:)` · `CoUIWeb(density:)`)는 간격과 여백을 간격 단계에서 한 칸씩 옮깁니다. 4 이하의 간격은 움직이지 않아, 세로 배치의 원과 선 사이 간격(4)은 그대로이고 원 지름도 바뀌지 않습니다.

### 값이 정해지는 순서

뒤에 있을수록 우선합니다.

```text
CoreStepsStyle 의 디자인 시스템 기본값
  → CoreComponentTheme.steps.style                    // 앱 전체 (CoreStepsTheme)
  → CoreComponentTheme.steps.variantStyles[variant]   // variant 마다
  → stepsStyle                                        // 인스턴스별
```

간격(`CoreGapStyle`) · 글자 스타일 · `stepItemStyle` 은 그 안의 필드끼리 같은 순서로 합쳐집니다.

`list` 의 행은 `StepItem` 의 순서를 한 번 더 거칩니다. 위에서 정해진 `stepItemStyle` 이 `StepItem` 테마보다 우선합니다.

```text
StepItem 의 기본값과 상태별 색
  → CoreComponentTheme.stepItem.style
  → CoreComponentTheme.stepItem.statusStyles[status]
  → CoreStepsStyle.stepItemStyle                      // 위 순서로 정해진 Steps 의 값
```

`stepItemStyle` 은 모든 행에 똑같이 적용됩니다. 여기에 아이콘 · 이름 · 오른쪽 글의 색을 적으면 네 상태가 모두 그 색이 됩니다.

### 사용 예

<Preview demo="steps/styled" />

<Split>

<Code language="dart" title="Steps 하나만 바꾸기">
Steps(
  currentStep: 2,
  items: [
    CoreStepData(title: '장바구니'),
    CoreStepData(title: '배송'),
    CoreStepData(title: '결제'),
    CoreStepData(title: '확인'),
  ],
  stepsStyle: CoreStepsStyle(
    indicatorSize: CoreSize.size32,
    connectorThickness: CoreStrokeWidth.stroke2,
    activeIndicatorColor: CoreColor.token(CoreColors.success),
    activeConnectorColor: CoreColor.token(CoreColors.success),
    activeLabelColor: CoreColor.token(CoreColors.onSuccess),
  ),
)
</Code>

<Code language="dart" title="앱 전체 기본값 바꾸기">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: CoreComponentTheme(
    steps: CoreStepsTheme(
      style: CoreStepsStyle(indicatorSize: CoreSize.size32),
      variantStyles: {
        CoreStepsVariant.list: CoreStepsStyle(
          stepItemStyle: CoreStepItemStyle(minHeight: CoreSize.size40),
        ),
      },
    ),
  ),
)
</Code>

</Split>

두 예제 모두 Flutter와 Web 코드가 같습니다.

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기 (체인)

`withStyle` 은 지금의 `stepsStyle` 위에 넘긴 값을 합친 새 `Steps` 를 돌려줍니다. 생성자의 `stepsStyle` 과 같게 동작하고, 같은 필드는 뒤에 이은 값이 이깁니다.

<Preview component="steps" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class StepsChainExample extends StatelessWidget {
  const StepsChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Steps(
      currentStep: 2,
      items: [
        CoreStepData(
          title: '계정 만들기',
          description: '이메일로 가입해요',
        ),
        CoreStepData(
          title: '이메일 인증',
          description: '받은편지함을 확인해 주세요',
        ),
        CoreStepData(
          title: '프로필 설정',
          description: '정보를 입력해 주세요',
        ),
        CoreStepData(
          title: '완료',
          description: '시작할 준비가 됐어요',
        ),
      ],
    ).withStyle(
      const CoreStepsStyle(
        indicatorSize: CoreSize.size40,
        activeIndicatorColor: CoreColor.token(CoreColors.primary),
        connectorThickness: CoreStrokeWidth.stroke4,
        indicatorContentGapStyle: CoreGapStyle(size: CoreSpace.space12),
      ),
    );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class StepsChainExample extends StatelessComponent {
  const StepsChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Steps(
      currentStep: 2,
      items: [
        CoreStepData(
          title: '계정 만들기',
          description: '이메일로 가입해요',
        ),
        CoreStepData(
          title: '이메일 인증',
          description: '받은편지함을 확인해 주세요',
        ),
        CoreStepData(
          title: '프로필 설정',
          description: '정보를 입력해 주세요',
        ),
        CoreStepData(
          title: '완료',
          description: '시작할 준비가 됐어요',
        ),
      ],
    ).withStyle(
      const CoreStepsStyle(
        indicatorSize: CoreSize.size40,
        activeIndicatorColor: CoreColor.token(CoreColors.primary),
        connectorThickness: CoreStrokeWidth.stroke4,
        indicatorContentGapStyle: CoreGapStyle(size: CoreSpace.space12),
      ),
    );
  }
}
```

  </TabItem>
</Tabs>
<!-- CHAIN_SNIPPET:END -->

<a id="접근성-accessibility"></a>

## 접근성

`Steps` 는 읽기 전용이라 조작할 것이 없습니다. 접근성 역할은 모양에 따라 다릅니다.

### 역할

| 모양 | Flutter | Jaspr Web |
| --- | --- | --- |
| `numbered` | 컴포넌트가 붙이는 역할이 없습니다. | 컴포넌트가 붙이는 `role` · `aria-current` 가 없습니다. |
| `list` 루트 | 목록(`list`) 역할 | `role="list"` |
| `list` 행 | 목록 항목(`listItem`) 역할 | `role="listitem"` |
| `list` 의 진행 중인 행 | `selected` | `aria-current="step"` |

진행 중으로 정해진 행이 여럿이면 모두에 이 표시가 붙습니다.

#### 묶음 이름 붙이기

`Steps` 전체에는 접근 가능한 이름이 없습니다. 절차의 이름과 진행 정도를 화면에 보이는 제목으로 적으면 모든 사용자가 같은 정보를 얻습니다. 보조 기술에만 이름을 주려면 아래처럼 씁니다. 묶음 이름을 읽는 방식은 보조 기술마다 다를 수 있습니다.

<Split>

<Code language="dart" title="Flutter">
Semantics(
  container: true,
  explicitChildNodes: true,
  label: '가입 절차, 4단계 중 3번째',
  child: Steps(currentStep: 2, items: signupItems),
)
</Code>

<Code language="dart" title="Jaspr Web">
Steps(
  currentStep: 2,
  items: signupItems,
  attributes: {
    'role': 'group',
    'aria-label': '가입 절차, 4단계 중 3번째',
  },
)
</Code>

</Split>

위의 `role` 은 `numbered` 에 쓰는 값입니다. Web 의 `attributes` 는 컴포넌트가 붙인 속성보다 우선하므로, `list` 에 `role` 을 주면 `role="list"` 를 대신합니다. `list` 에는 `aria-label` 만 줍니다.

### 키보드

없음. 처리하는 키가 없습니다. 누르기 콜백이 없고 누를 수 있는 부분을 만들지 않습니다. 눌러서 이동해야 하면 [Stepper](/components/stepper)를 씁니다.

### 스크린 리더

- **내용 순서** — 위젯 트리와 DOM 에는 `items` 순서대로 놓입니다. `numbered` 의 한 단계 안에서는 원 안의 번호, 제목, 설명의 순서입니다.
- **완료 · 실패 단계 (`numbered`)** — 번호 대신 체크 · 가위표 아이콘을 그립니다. `Icon` 은 두 플랫폼 모두 이름을 붙이지 않으므로, **그 단계의 번호도, 완료했거나 실패했다는 사실도 글로 남지 않고** 제목과 설명만 남습니다.
- **진행 중 · 대기 단계 (`numbered`)** — 둘 다 번호, 제목, 설명입니다. 채운 원과 제목 색의 차이는 글로 전달되지 않습니다.
- **`list`** — 이름과 오른쪽 글이 글로 전달됩니다. 상태 아이콘에도 이름이 없어, 컴포넌트가 상태를 따로 알리는 것은 [역할](#역할) 표의 진행 중 표시뿐입니다. `description` 은 그리지 않으므로 전달되지도 않습니다.
- **변화 알림** — 두 플랫폼 모두 라이브 영역이 없어, `currentStep` 이나 상태가 바뀌어도 알리지 않습니다.

상태를 글로 전하려면 `numbered` 는 `description` 에, `list` 는 `trailing` 에 상태를 적습니다. 두 플랫폼 모두 평범한 글로 그립니다.

### 포커스 관리

없음. 오버레이가 아니고 포커스를 받는 부분이 없습니다. Flutter 위젯은 `Focus` · `FocusNode` 를 만들지 않고 Web 은 `tabindex` 를 붙이지 않아 Tab 으로 멈추는 곳이 생기지 않습니다. `currentStep` 이 바뀌어도 포커스를 옮기지 않습니다.

### 알려진 제약

- **완료 · 실패 · 대기 상태를 읽어 주는 문구가 없습니다.** 아이콘에는 이름이 없고 색은 글로 드러나지 않습니다. `description`(`numbered`)이나 `trailing`(`list`)에 상태를 적습니다.
- **`numbered` 의 진행 중 단계와 대기 단계는 원 안의 표시가 같습니다.** 둘 다 번호를 그려, 원의 채움 · 테두리와 제목 색으로만 갈립니다. 완료와 실패는 번호 대신 서로 다른 아이콘을 그립니다.
- **`numbered` 에는 목록 역할과 현재 단계 표시가 없고, 단계마다 속성을 더할 방법도 없습니다.** Web 의 `attributes` 는 루트 `<div>` 에만 붙고, Flutter `Steps` 에는 속성이나 시맨틱을 받는 파라미터가 없습니다. 단계에 `role="listitem"` 을 붙일 수 없으므로 루트에만 `role="list"` 를 주지 않습니다.
- **`list` 의 진행 중 신호가 플랫폼마다 다릅니다.** Flutter 는 `selected`, Web 은 `aria-current="step"` 입니다. 같은 행을 가리키지만 보조 기술이 읽는 말은 다를 수 있습니다.
- **`list` 의 진행 중 · 대기 아이콘(`circle-dot` · `circle`)은 패키지에 담겨 있지 않습니다.** Flutter 는 앱이 `IconResolver` 에 등록해 두지 않았으면 이 둘을 저장해 둔 캐시나 Iconify API 에서 가져오고, 가져오기 전이나 가져오지 못하면 아이콘 자리를 비워 둡니다. Web 은 `<iconify-icon>` 으로 그리므로 페이지의 `<head>` 에 `iconScript()` 가 있어야 하고, 아이콘 데이터를 받지 못하면 보이지 않습니다. 네트워크가 막힌 환경에서는 `trailing` 에도 상태를 적습니다. `numbered` 의 체크와 가위표는 패키지에 담겨 있습니다.
- **CoUI 라이트 테마에서 `surfaceContainer` 면(filled 카드) 위 `list` 행의 오른쪽 글은 대비가 4.29:1 입니다.** `onSurfaceSubtle` 색이 이 면에서 4.5:1 에 못 미치며, 설계상의 예외로 기록돼 있습니다. 페이지 바탕 위와, 기본 다크의 `surface` · `surfaceContainer` 위에서는 4.5:1 을 넘고, 실패한 행의 오른쪽 글도 다른 색(`onErrorContainer`)이라 해당하지 않습니다.
- **Flutter 에서 원의 지름은 시스템 글자 크기 설정을 따라 커지지 않습니다.** 지름은 `indicatorSize` 와 `theme.scaling` 으로 정해집니다.

> 전역 축(동작 줄이기 · 고대비 · 색 강제 모드 · 시맨틱 역할 · 최소 터치 타겟)은
> [접근성](/accessibility) 페이지가 한 곳에서 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

클래스 이름(`Steps`)과 `items` · `currentStep` · `vertical` · `variant` · `stepsStyle` 은 두 플랫폼이 같습니다. 그리는 방식과 일부 동작은 다음처럼 다릅니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| `numbered` 를 그리는 방법 | `Column` · `Row` 로 놓고, 원은 `OutlinedContainer`, 연결선은 `Divider` 입니다. | `<div>` 에 CSS flex 를 씁니다. 원과 연결선도 `<div>` 입니다. |
| `list` 를 그리는 방법 | `Column`(가로로 늘림)에 `StepItem` 을 쌓습니다. | 전체 폭의 세로 flex `<div>` 에 `StepItem` 을 쌓습니다. |
| `list` 의 접근성 | 목록 · 목록 항목 시맨틱, 진행 중인 행은 `selected` | `role="list"` · `role="listitem"`, 진행 중인 행은 `aria-current="step"` |
| 세로 `numbered` 의 폭 | 글에 맞춥니다. | 블록 부모에서는 폭을 채웁니다. |
| `numbered` 의 체크 · 가위표 | `Icon(LucideIcons.check)` · `Icon(LucideIcons.x)` | 같은 `Icon` 이며 인라인 `<svg>` 로 그립니다. |
| `list` 의 `circle-dot` · `circle` | Iconify API 나 캐시에서 가져옵니다. | `<iconify-icon>` 으로 그리며 `iconScript()` 가 필요합니다. |
| 크기를 키우는 기준 | `theme.scaling` 이 원, 단계 여백, 간격, 연결선 두께에 반영됩니다. | 원, 여백, 간격은 `rem` 이라 브라우저의 루트 글자 크기를 따릅니다. 연결선 두께는 px 라 따르지 않습니다. |
| 배율이 두 번 곱해지는 값 | `theme.scaling` 이 1이 아니면 체크 · 가위표의 크기와 `numbered` 연결선 두께에 배율이 두 번 곱해집니다. 배율이 1.25이면 기본 체크는 17.5가 아니라 약 21.9, 기본 연결선은 1.25가 아니라 약 1.56입니다. | 해당 없습니다. |
| 글자 스타일의 `color` | `labelStyle` · `titleStyle` · `currentTitleStyle` · `descriptionStyle` 의 색은 색 필드의 값(비웠으면 기본값)으로 덮입니다. | 덮이지 않는 경우가 있습니다. 두 플랫폼에서 같게 보이려면 색 필드를 씁니다. |
| HTML 속성 | 없습니다. | `id` · `classes` · `css` · `attributes` · `eventHandlers` 를 루트 `<div>` 에 붙입니다. |
| 테마 | `CoreStepsTheme`(`style` · `variantStyles`) | `CoreStepsTheme`(`style` · `variantStyles`) |

<a id="props-parameters"></a>

## API

Flutter와 Jaspr Web이 같은 이름을 씁니다.

### `Steps` 속성

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `items` | `List<CoreStepData>` | 필수 | 단계 데이터 목록. 넘긴 순서대로 그립니다. |
| `currentStep` | `int` | `0` | 현재 단계의 순번(0부터). `status` 를 비운 단계의 상태를 정합니다. |
| `vertical` | `bool` | `true` | 세로 배치 여부. `numbered` 에서만 읽습니다. `list` 는 늘 세로이고 이 값을 무시합니다. |
| `variant` | `CoreStepsVariant` | `CoreStepsVariant.defaultVariant`(`numbered`) | 배치 모양. 번호 원과 연결선(`numbered`)이나 상태 행 목록(`list`)입니다. |
| `stepsStyle` | `CoreStepsStyle?` | `null` | 이 인스턴스의 겉모습. 필드는 아래 표에 있습니다. |
| `key` | `Key?` | `null` | 위젯 · 컴포넌트의 키 |

### 웹 전용

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `id` | `String?` | `null` | 루트 `<div>` 의 id |
| `classes` | `String?` | `null` | 루트에 더하는 CSS 클래스 |
| `css` | `Styles?` | `null` | 루트에 더하는 인라인 스타일 |
| `attributes` | `Map<String, String>?` | `null` | 루트의 HTML 속성 — `role`, `aria-label`, `data-*` |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | `null` | 루트의 DOM 이벤트 처리기 |

### CoreStepData

두 플랫폼이 같은 클래스를 쓰고, `const` 로 만들 수 있습니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `title` | `String` | 필수 | 단계 제목 |
| `description` | `String?` | `null` | 선택 사항인 부가 설명. `numbered` 만 제목 아래에 그립니다. `list` 행은 한 줄이라 그리지 않습니다. |
| `status` | `CoreStepStatus?` | `null` | 이 단계가 지금 어디에 있는지. `null` 이면 `currentStep` 과 순번으로 정합니다. |
| `trailing` | `String?` | `null` | 행 끝에 붙는 짧은 글(걸린 시간 · 개수 · 사유). `list` 만 그립니다. |

### 값의 종류

| 값 | 뜻 |
| --- | --- |
| `CoreStepsVariant.numbered` | 번호 원과 연결선. 세로나 가로로 놓습니다. 기본값입니다. |
| `CoreStepsVariant.list` | 단계마다 `StepItem` 행 하나. 늘 세로입니다. |
| `CoreStepStatus.done` | 완료 |
| `CoreStepStatus.current` | 진행 중 |
| `CoreStepStatus.todo` | 대기 |
| `CoreStepStatus.failed` | 실패 |

### 그 밖의 멤버

| 이름 | 설명 |
| --- | --- |
| `withStyle(CoreStepsStyle patch)` | `stepsStyle` 에 `patch` 를 합친 새 `Steps` 를 돌려줍니다. 겹치는 필드는 `patch` 가 이깁니다. |
| `copyWith({items, currentStep, vertical, variant, stepsStyle, key})` | 바꾼 값으로 사본을 만듭니다. Web 은 `id` · `classes` · `css` · `attributes` · `eventHandlers` 도 받습니다. |
| `CoreStepStatus.effective(index:, currentStep:, status:)` | 한 단계가 보일 상태를 돌려주는 함수. 두 플랫폼의 `Steps` 가 같은 함수를 씁니다. |

### 테마

`CoreComponentTheme.steps`(`CoreStepsTheme?`)로 앱 전체의 값을 정합니다.

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `style` | `CoreStepsStyle?` | 모든 `Steps` 에 적용하는 값 |
| `variantStyles` | `Map<CoreStepsVariant, CoreStepsStyle>?` | `variant` 마다 `style` 위에 덮는 값 |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreStepsStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `indicatorSize` | `double?` | Indicator circle diameter (logical px). |
| `indicatorBorderRadius` | `CoreBorderRadius?` | Indicator (circle) corner radius override. Falls back to [defaultIndicatorBorderRadius] (a full circle) when null. |
| `stepPadding` | `CoreEdgeInsets?` | Padding below each step content in the vertical layout. Falls back to [defaultStepPadding] when null. |
| `stepPaddingHorizontal` | `CoreEdgeInsets?` | Outer padding around each step content in the horizontal layout — carries the top + right insets (the widget zeroes the right inset on the last item so the connector still ends cleanly). |
| `connectorThickness` | `double?` | Connector line stroke thickness (logical px). |
| `iconSizeRatio` | `double?` | Check icon size ratio relative to the indicator diameter. |
| `connectorColor` | `CoreColor?` | Colour of a connector line that has not been walked yet — the one leading out of a current, upcoming or failed step. Falls back to [defaultConnectorColor]. |
| `activeConnectorColor` | `CoreColor?` | Colour of the connector line leading out of a completed step. Falls back to [defaultActiveConnectorColor]. |
| `indicatorColor` | `CoreColor?` | Inactive indicator fill colour. Falls back to [defaultIndicatorColor]. |
| `indicatorBorderColor` | `CoreColor?` | Ring colour of upcoming indicators. Falls back to [defaultIndicatorBorderColor]. |
| `indicatorBorderWidth` | `double?` | Ring thickness of upcoming indicators. Falls back to [defaultIndicatorBorderWidth]. |
| `activeIndicatorColor` | `CoreColor?` | Active indicator fill colour. Falls back to [defaultActiveIndicatorColor]. |
| `failedIndicatorColor` | `CoreColor?` | Failed step indicator fill colour. Falls back to [defaultFailedIndicatorColor]. |
| `activeLabelColor` | `CoreColor?` | Label colour inside completed / current step indicators (on the active fill). Falls back to [defaultActiveLabelColor]. |
| `inactiveLabelColor` | `CoreColor?` | Label colour inside upcoming step indicators (on the inactive fill). Falls back to [defaultInactiveLabelColor]. |
| `failedLabelColor` | `CoreColor?` | Colour of the cross inside a failed step's indicator (on the failed fill). Falls back to [defaultFailedLabelColor]. |
| `titleColor` | `CoreColor?` | Content title colour of every step that has been reached, and of a failed one. Falls back to [defaultTitleColor]. |
| `inactiveTitleColor` | `CoreColor?` | Content title colour of an upcoming step. Falls back to [defaultInactiveTitleColor]. |
| `descriptionColor` | `CoreColor?` | Content description colour. Falls back to [defaultDescriptionColor]. |
| `labelStyle` | `CoreTextStyle?` | Indicator label typography. Merged on top of [defaultLabelStyle]. |
| `titleStyle` | `CoreTextStyle?` | Content title typography for every step. Merged on top of [defaultTitleStyle], and on the current step on top of the [currentTitleStyle] overlay too, so a weight stated here reaches every step, the current one included. |
| `currentTitleStyle` | `CoreTextStyle?` | Overlay for the current step's title typography. Merged on top of [defaultCurrentTitleStyle]; the result sits between [defaultTitleStyle] and the per-instance [titleStyle]. |
| `descriptionStyle` | `CoreTextStyle?` | Content description typography. Merged on top of [defaultDescriptionStyle]. |
| `indicatorContentGapStyle` | `CoreGapStyle?` | Gap between the indicator column and the step content. Laid over [defaultIndicatorContentGapStyle]. |
| `indicatorConnectorGapStyle` | `CoreGapStyle?` | Gap above and below the connector line inside the indicator column. Laid over [defaultIndicatorConnectorGapStyle]. |
| `indicatorConnectorGapHorizontalStyle` | `CoreGapStyle?` | Gap on either side of the connector line inside the indicator row of the horizontal layout. Laid over [defaultIndicatorConnectorGapHorizontalStyle]; the vertical layout uses [indicatorConnectorGapStyle]. |
| `stepItemStyle` | `CoreStepItemStyle?` | Style of each row in the list layout ([CoreStepsVariant.list]) — the `StepItem` it stacks. Laid over [defaultStepItemStyle] and passed to each row as is; the `StepItem` fills the rest from [CoreStepItemStyle]'s defaults. The status is not set here — each row takes its item's. |

<!-- STYLE_TABLE:END -->

<Note>

표의 설명과 함께 알아 둘 지금의 동작입니다. `stepPadding` 은 아래쪽만이 아니라 준 네 방향의 값을 모두 마지막이 아닌 단계의 글 둘레에 적용합니다. `stepPaddingHorizontal` 도 준 값을 모두 적용하고, 마지막 단계에서만 읽는 방향의 끝 쪽 값을 뺍니다. `iconSizeRatio` 는 체크와 실패 가위표에 함께 적용됩니다. `activeIndicatorColor` 는 완료 · 진행 중 원, `indicatorColor` 는 대기 원의 채움입니다. `indicatorContentGapStyle` 은 세로 배치에서만 읽습니다. `stepItemStyle` 을 뺀 필드는 `numbered` 의 겉모습만 바꿉니다.

</Note>

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="3">
<Card demo="steps/related-step-item" title="StepItem">

`list` 가 쌓는 행 하나입니다. 따로도 씁니다. 자세한 내용은 [StepItem](/components/step-item) 을 보세요.

</Card>
<Card demo="steps/related-stepper" title="Stepper">

단계를 눌러 이동하는 컴포넌트입니다. 자세한 내용은 [Stepper](/components/stepper) 를 보세요.

</Card>
<Card demo="steps/related-progress" title="Progress">

진행률 하나를 막대로 보여 줍니다. 자세한 내용은 [Progress](/components/progress) 를 보세요.

</Card>
</Cards>

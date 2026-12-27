---
title: StepItem
description: 진행 단계 한 줄 — 상태 글리프 · 이름 · 오른쪽 글, Steps 의 list 변형이 쌓는 행
category: layout
platforms: [flutter, web]
related: [steps, stepper, status]
tags: [steps, progress, status, list]
template: v2
source: layout/step_item
---

# StepItem

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

`StepItem` 은 진행 단계 목록의 **행 하나**입니다. 단계가 지금 어디에 있는지를 글리프 하나(완료 · 진행 중 · 대기 · 실패)와 색으로 보여 주고, 단계 이름을 한 줄로 적고, 걸린 시간이나 사유 같은 짧은 글을 행 끝에 붙입니다.

[Steps](/components/steps) 의 `variant: CoreStepsVariant.list` 가 이 행을 세로로 쌓습니다. 행을 하나씩 놓아야 하는 화면(실행 기록, 배포 로그 카드)을 위해 단독으로도 공개되어 있고, Figma 의 `StepItem` 세트와 1:1 로 이어집니다.

`긴 이름` 을 켜면 이름은 말줄임표로 끊기고 오른쪽 글은 그대로 남습니다. `부모 폭` 은 행을 담은 부모의 폭입니다. 바깥 상자 선은 그 폭을 보이려고 미리보기가 그린 것입니다. 기본 행은 배경과 테두리를 그리지 않고, `variant` 를 `card` 로 바꾸면 자기 상자를 그립니다. `current` · `todo` 의 글리프는 실행 중에 가져옵니다([알려진 제약](#알려진-제약)).

<Playground component="step-item" />

```dart
StepItem(
  title: '테스트 실행',
  status: CoreStepStatus.current,
  trailing: '41초',
)
```

`StepItem` 을 만드는 코드는 Flutter 와 Web 이 같습니다. 플레이그라운드 코드에서 다른 것은 폭을 정하는 부모(Flutter `SizedBox`, Web `div`)뿐입니다.

<a id="해부-anatomy"></a>

## 구조

행은 시작부터 끝까지 네 칸입니다. 오른쪽 글과 단추는 줄 때만 있습니다.

```text
[ 글리프 ]  [ 이름 …… ]  [ 오른쪽 글 ]  [ 단추 ]
```

<Anatomy demo="step-item/anatomy">
<AnatomyItem part="container" name="Container">

행 상자입니다. 받은 폭을 채우고, 최소 높이는 32, 안쪽 여백은 위아래 6 · 좌우 0 입니다. 배경과 테두리는 `card` 변형만 그립니다.

</AnatomyItem>
<AnatomyItem part="leading" name="glyph">

`status` 가 정하는 16 크기의 글리프입니다. 완료 `circle-check`, 진행 중 `circle-dot`, 대기 `circle`, 실패 `circle-x` 입니다. 같은 원 계열 넷이라 한 세트로 읽히고, 안쪽 표시(체크 · 점 · 없음 · 가위표)로 갈립니다. 모양은 상태가 정하므로 **바꿔 끼우는 슬롯이 없습니다**. 크기와 색은 스타일 값이지만 모양은 아닙니다.

</AnatomyItem>
<AnatomyItem part="label" name="title">

단계 이름 `title` 입니다. `labelLarge` 역할(14 · 500)의 한 줄이고, 남는 폭을 모두 차지합니다. 길면 줄바꿈하지 않고 **말줄임표로 끊깁니다**. `titleWraps` 를 켜면 줄을 바꿉니다.

</AnatomyItem>
<AnatomyItem select="span + div + span" side="top" name="trailing">

오른쪽 글 `trailing` 입니다. 걸린 시간 · 개수 · 사유처럼 짧은 글을 `labelSmall` 역할(12 · 500)로 적습니다. 자기 폭을 지키며 행 **끝**에 붙습니다. 오른쪽에서 왼쪽으로 쓰는 화면에서는 행의 끝이 왼쪽입니다. `null` 이면 아무것도 그리지 않고, 이름과의 간격도 함께 사라집니다.

</AnatomyItem>
</Anatomy>

연결선은 없습니다. 번호 원을 선으로 잇는 진행 표시는 [Steps](/components/steps) 의 `numbered` 변형이 그립니다. 설명과 번호는 [체크리스트](#체크리스트-checklist)에서 다룹니다.

`title` · `description` · `trailing` 은 문자열이고, 위젯을 받는 자리는 [`trailingAction`](#단추) 하나입니다. 다른 내용이 필요한 목록은 [Menu](/components/menu) 나 [Listing](/components/listing) 을 씁니다.

<a id="상태-status"></a>

## 상태

`status`(`CoreStepStatus`)는 글리프를 고르고, 글리프 · 이름 · 오른쪽 글의 색을 정합니다. 기본값은 가장 조용한 `todo`, 곧 아직 닿지 않은 단계입니다.

<Preview demo="step-item/statuses" />

| `status` | 뜻 | 글리프 | 글리프 색 | 이름 색 | 오른쪽 글 색 |
| --- | --- | --- | --- | --- | --- |
| `done` | 완료 | `circle-check` | `success` | `onSurface` | `onSurfaceSubtle` |
| `current` | 진행 중 | `circle-dot` | `primary` | `onSurface` | `onSurfaceSubtle` |
| `todo` (기본) | 아직 닿지 않음 | `circle` | `onSurfaceSubtle` | `onSurfaceVariant` | `onSurfaceSubtle` |
| `failed` | 실행하다 멈춤 | `circle-x` | `error` | `onSurface` | `onErrorContainer` |

- 실패한 단계의 오른쪽 글은 **왜 실패했는지**를 말하는 자리라 오류 계열의 글자 색 `onErrorContainer` 를 씁니다. CoUI 기본 라이트에서는 글리프의 `error` 보다 한 단 진하고, 기본 다크에서는 두 색이 같습니다.
- 대기 단계는 이름도 한 단 물러납니다(`onSurfaceVariant`). 아직 아무 일도 없었다는 뜻입니다.
- 색만으로 구분하지 않습니다. 네 글리프는 모양이 서로 다릅니다.

### 상태는 위젯이 정합니다

- `status` 는 위젯 파라미터입니다. 테마와 `stepItemStyle` 은 각 상태가 어떻게 **보이는지**만 정하고, 어느 상태인지는 정하지 않습니다.
- `status` 가 글리프를 고릅니다. 색은 상태별 기본값(`defaultsByStatus`) 위에 테마와 `stepItemStyle` 을 얹어 정합니다.
- 행 자체는 누를 수 없고 hover · pressed · focus · disabled 모양이 없습니다. 단계가 어디에 있는지 **보여 주기만** 합니다.

<a id="체크리스트-checklist"></a>

## 체크리스트

할 일을 하나씩 해 나가는 목록에는 번호 · 설명 · 단추 · 카드를 더합니다. 넷은 따로 켤 수 있고, 모두 끄면 위의 행 그대로입니다.

<Preview component="step-item" example="card" />

```dart
StepItem(
  variant: CoreStepItemVariant.card,
  stepNumber: 2,
  title: '팀원 초대하기',
  description: '초대받은 사람은 바로 의견을 남길 수 있습니다.',
  status: CoreStepStatus.current,
)
```

### 번호 원

`stepNumber` 를 주면 글리프 대신 28 크기의 채운 원을 그립니다. 원의 색은 `status` 를 따릅니다.

| `status` | 원의 바탕 | 원 안 |
| --- | --- | --- |
| `done` | `success` | 체크 |
| `current` | `primary` | 번호 |
| `todo` | `surfaceContainerHigh` | 번호 |
| `failed` | `error` | 가위표 |

원의 크기는 글자 크기 설정을 따라 커지지 않습니다. 번호가 원보다 커지면 원 안에 맞춰 줄어듭니다.

### 설명

`description` 은 이름 아래에 `bodySmall` · `onSurfaceVariant` 로 적습니다. 이름과 달리 자르지 않고 줄을 바꿉니다.

### 단추

`trailingAction` 은 행 끝에 두는 위젯입니다. 그 단계를 바로 시작하는 `sm` 크기의 [Button](/components/button) 하나를 둡니다. 오른쪽 글이 있으면 그 뒤에 서고, 간격은 이름 · 오른쪽 글 간격과 같습니다. 누름과 포커스는 단추만 받습니다.

단추가 있으면 이름에 남는 폭이 좁습니다. 이름이 할 일을 말하는 목록에서는 `titleWraps: true` 로 줄을 바꿔 끝까지 보입니다.

```dart
StepItem(
  variant: CoreStepItemVariant.card,
  stepNumber: 3,
  title: '첫 배포 일정을 정하고 팀에 알리기',
  titleWraps: true,
  trailingAction: Button(
    size: CoreComponentSize.sm,
    onPressed: () {},
    child: const Text('하기'),
  ),
)
```

### 카드

`variant: CoreStepItemVariant.card` 는 행을 상자에 담습니다. 안쪽 여백은 위아래 12 · 좌우 16, 간격은 12, 모서리는 12, 테두리는 1px `outlineVariant` 입니다. 진행 중인 카드는 `primaryContainer` 바탕에 `primary` 테두리를 씁니다. 카드끼리의 간격은 부모가 정합니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

### 이럴 때 씁니다

- 파이프라인 · 설치 · 배포처럼 단계마다 **상태(완료 · 진행 중 · 대기 · 실패)** 와 짧은 결과(`12s`, `exit 1`)를 한 줄씩 알릴 때
- `Steps` 의 `list` 변형이 그리는 행을 직접 놓거나, 다른 목록 안에 끼워야 할 때

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 컴포넌트 |
| --- | --- |
| 번호 원과 연결선으로 진행을 보여 줄 때, 또는 이 행의 목록을 데이터로 한 번에 그릴 때 | [Steps](/components/steps) (`numbered` · `list`) |
| 사용자가 단계를 눌러 이동하는 입력 흐름이 필요할 때 | [Stepper](/components/stepper) |
| 단계 목록이 아니라 상태 점 하나가 필요할 때 | [Status](/components/status) |

`Stepper` 의 데이터 클래스 `CoreStepItem` 은 이름이 비슷하지만 **다른 것**입니다. `StepItem` 은 단계가 어디에 있는지만 보여 주고, 누를 수 없습니다.

<a id="do"></a>
<a id="dont"></a>

### 상태를 알리는 법

<Cards columns="2">
<Card demo="step-item/do-status" tone="do" eyebrow="이렇게 하세요">

상태는 `status` 로, 결과는 `trailing` 으로 줍니다. 실패한 단계는 글리프의 모양(`circle-x`)과 색(`error`)이 함께 말하고, 오른쪽 글이 이유를 덧붙입니다.

</Card>
<Card demo="step-item/dont-color-only" tone="dont" eyebrow="이렇게 하지 마세요">

상태를 이름 글자나 색으로 흉내 내지 않습니다. `status` 없이 글리프 색만 바꾸면 모양은 대기(`circle`)로 남습니다. 색 강제 모드처럼 색이 바뀌는 환경에서는 글리프로 상태를 알 수 없습니다.

</Card>
</Cards>

<Split>

<Code language="dart" title="이렇게 하세요">
StepItem(
  title: '린트',
  status: CoreStepStatus.failed,
  trailing: 'exit 1',
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 글리프는 대기 모양 그대로이고 색만 다릅니다
StepItem(title: '린트 (실패)').withStyle(
  const CoreStepItemStyle(
    iconStyle: CoreIconStyle(color: CoreColor.token(CoreColors.error)),
  ),
)
</Code>

</Split>

<a id="동작-스펙-behavior"></a>

## 배치

### 폭

- 행은 **받은 폭을 전부 채웁니다.** 폭은 부모(`Steps` 의 열, 카드, 페이지 열)가 정합니다.
- Flutter 에서는 폭의 상한이 있는 곳에 둡니다. 다른 `Row` 의 직계 자식이나 가로 스크롤 안처럼 상한이 없는 곳에서는 레이아웃 오류가 납니다. `Row` 안에서는 `Expanded` 로 감싸고, 그 밖에서는 `SizedBox` 나 `ConstrainedBox` 로 폭을 정합니다.
- Web 의 루트는 `w-full` 이라 부모 폭의 100%를 씁니다.

### 한 줄

- 이름은 남는 폭을 차지하는 한 줄이고, 길면 말줄임표로 끊깁니다. `titleWraps` 를 켜면 필요한 만큼 줄을 바꿉니다.
- 오른쪽 글은 자기 폭을 지키며 행 끝에 고정됩니다. 이름이 길어져도 오른쪽 글은 밀려나거나 잘리지 않습니다.
- 오른쪽 글은 스스로 줄어들지 않으므로 짧게 적습니다([알려진 제약](#알려진-제약)).

<Preview demo="step-item/ellipsis" />

### 세로 크기

- 최소 높이는 32 입니다. 이름 한 줄은 14 × 1.4 = 19.6 을 정수 픽셀로 올린 20 이라, 위아래 여백 6 씩을 더하면 정확히 32 입니다. 한 줄 행들은 사이 간격 없이 쌓으면 32 간격이 됩니다.
- 최소 높이는 컨트롤 높이 단계가 아니라서 밀도(`CoreDensity`)가 바꾸지 않습니다. 안쪽 여백과 두 간격은 간격 토큰이라 밀도를 따릅니다. 위아래 여백 / 간격은 `compact` 에서 4 / 8, `spacious` 에서 8 / 12 입니다.
- `spacious` 의 한 줄 행은 8 + 20 + 8 = 36 입니다. 최소 높이는 그대로이고 행이 자랍니다. `compact` 의 한 줄 행은 최소 높이 32 를 지킵니다.

### 카드 안에 놓기

행의 좌우 여백이 0 이라, 글리프와 오른쪽 글이 카드의 안쪽 여백이나 페이지 열의 가장자리에 맞춰 놓입니다. 아래 상자 선은 미리보기가 카드 자리를 보이려고 그린 것입니다.

<Preview demo="step-item/in-card" />

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    StepItem(title: '빌드', status: CoreStepStatus.done, trailing: '1분 12초'),
    StepItem(
      title: '통합 테스트',
      status: CoreStepStatus.failed,
      trailing: 'exit 1',
    ),
    StepItem(title: '배포', trailing: '대기 중'),
  ],
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
div(
  [
    StepItem(title: '빌드', status: CoreStepStatus.done, trailing: '1분 12초'),
    StepItem(
      title: '통합 테스트',
      status: CoreStepStatus.failed,
      trailing: 'exit 1',
    ),
    StepItem(title: '배포', trailing: '대기 중'),
  ],
  classes: 'flex flex-col',
)
```

  </TabItem>
</Tabs>

### 데이터로 한 번에 그리기

단계 목록 전체를 데이터로 그릴 때는 행을 직접 쌓지 말고 [Steps](/components/steps) 의 `list` 변형을 씁니다. 목록 역할과 진행 중 표시까지 `Steps` 가 붙입니다. 항목의 상태를 정하는 규칙과 나머지 파라미터는 `Steps` 페이지에 있습니다.

```dart
Steps(
  variant: CoreStepsVariant.list,
  currentStep: 1,
  items: [
    CoreStepData(title: '의존성 설치', trailing: '12초'),
    CoreStepData(title: '테스트 실행', trailing: '41초'),
    CoreStepData(title: '배포', trailing: '대기 중'),
  ],
)
```

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

`StepItem` 의 겉모습은 `CoreStepItemStyle` 하나(`stepItemStyle`)로 바꿉니다. `Steps` 가 `list` 변형으로 이 행을 쌓을 때도 같은 타입의 값을 넘깁니다(`CoreStepsStyle.stepItemStyle`).

<a id="시맨틱-vs-스타일"></a>

### 파라미터와 스타일

- **위젯 파라미터** — `variant`, `status`, `titleWraps`
- **데이터** — `title`, `description`, `stepNumber`, `trailing`
- **위젯 슬롯** — `trailingAction`
- **겉모습(색 · 크기 · 간격)** — `CoreStepItemStyle` 한 곳. 최소 높이, 안쪽 여백, 두 간격, 글리프 · 글자 스타일과 색

### 행의 치수와 `defaultsByStatus`

행의 치수와 글자 역할은 상태와 상관없는 `default*` 상수입니다. 상태가 바꾸는 것은 글리프 · 이름 · 오른쪽 글의 **색**이고, `CoreStepItemStyle.defaultsByStatus` 의 상태별 한 줄에 있습니다. 한 줄의 타입도 `CoreStepItemStyle` 이라, 거기 적힌 필드를 같은 이름으로 덮어씁니다.

| 칸 | 값 |
| --- | --- |
| 최소 높이 | 32. 행 자신의 높이이며 컨트롤 높이 단계가 아닙니다 |
| 안쪽 여백 | 위아래 6 · 좌우 0. 부모(카드 · 페이지 열)의 안쪽 여백에 행이 맞춰 붙습니다 |
| 글리프 · 이름 간격 | 10 |
| 이름 · 오른쪽 글 간격 | 10 |
| 글리프 | 16 |
| 이름 | `labelLarge` (14 · 500 · 줄 높이 1.4) |
| 오른쪽 글 | `labelSmall` (12 · 500 · 줄 높이 1.4) |

<a id="resolve-chain"></a>

### 값이 정해지는 순서

뒤에 있을수록 우선합니다.

```text
CoreStepItemStyle.defaultsFor(variant, status)          // 기본값
  → CoreStepItemTheme.style                              // 프로젝트 공통
  → CoreStepItemTheme.variantStyles[variant]             // 프로젝트 · 변형별
  → CoreStepItemTheme.statusStyles[status]               // 프로젝트 · 상태별
  → stepItemStyle                                        // 인스턴스별
```

`Steps` 가 쌓는 행에서는 `Steps` 가 마지막 자리의 `stepItemStyle` 을 채웁니다. 행마다 따로 주는 자리는 없습니다. 그 값은 아래 순서로 합쳐집니다.

```text
CoreStepsStyle.defaultStepItemStyle                       // 지금은 빈 값
  → CoreStepsTheme.style.stepItemStyle
  → CoreStepsTheme.variantStyles[list].stepItemStyle
  → stepsStyle.stepItemStyle                              // Steps 인스턴스
```

- `iconStyle` · `titleStyle` · `trailingStyle` 과 두 간격 스타일은 필드 단위로 합쳐집니다. 색만 적으면 글자 역할과 크기는 남습니다.
- 색은 상태별 기본색보다 **뒤에** 적용됩니다. `stepItemStyle` · `Steps` 의 `stepItemStyle` 에 색을 적으면 그 부분은 모든 상태에서 같은 색이 됩니다. `CoreStepItemTheme.style` 의 색은 `statusStyles` 에 같은 필드를 적지 않은 상태에 모두 적용됩니다. 글리프 모양은 그대로 상태를 따릅니다.
- 프로젝트 전체에서 한 상태의 색만 바꾸려면 `CoreStepItemTheme.statusStyles` 를 씁니다. `Steps` 의 `stepItemStyle` 에 같은 필드가 있으면 `statusStyles` 보다 우선합니다.

<Code language="dart" title="앱 전체: 오른쪽 간격을 넓히고, 진행 중인 단계의 이름만 굵게">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: CoreComponentTheme(
    stepItem: CoreStepItemTheme(
      style: CoreStepItemStyle(
        titleTrailingGapStyle: CoreGapStyle(size: CoreSpace.space16),
      ),
      statusStyles: {
        CoreStepStatus.current: CoreStepItemStyle(
          titleStyle: CoreTextStyle(fontWeight: CoreFontWeight.semiBold),
        ),
      },
    ),
  ),
)
</Code>

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기 (체인)

`withStyle` 은 지금의 `stepItemStyle` 위에 넘긴 값을 합친 새 `StepItem` 을 돌려줍니다. 생성자의 `stepItemStyle` 인자와 같은 자리이고, 겹치는 필드는 뒤에 적은 값이 이깁니다. `contentPadding(CoreEdgeInsets)` 은 `padding` 만 덮어쓰는 짧은 형태입니다. 두 메서드는 Flutter 와 Web 에 같은 이름으로 있습니다.

<Preview component="step-item" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class StepItemChainExample extends StatelessWidget {
  const StepItemChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CoreLayout.layout280,
      child:
          const StepItem(
            title: '테스트 실행',
            status: CoreStepStatus.current,
            trailing: '41초',
          ).withStyle(
            const CoreStepItemStyle(
              padding: CoreEdgeInsets.symmetric(vertical: CoreSpace.space10),
              iconTitleGapStyle: CoreGapStyle(size: CoreSpace.space16),
              titleStyle: CoreTextStyle(
                color: CoreColor.token(CoreColors.primary),
              ),
            ),
          ),
    );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class StepItemChainExample extends StatelessComponent {
  const StepItemChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        const StepItem(
          title: '테스트 실행',
          status: CoreStepStatus.current,
          trailing: '41초',
        ).withStyle(
          const CoreStepItemStyle(
            padding: CoreEdgeInsets.symmetric(vertical: CoreSpace.space10),
            iconTitleGapStyle: CoreGapStyle(size: CoreSpace.space16),
            titleStyle: CoreTextStyle(
              color: CoreColor.token(CoreColors.primary),
            ),
          ),
        ),
      ],
      classes: 'w-${CoreLayout.scale.layout280}',
    );
  }
}
```

  </TabItem>
</Tabs>
<!-- CHAIN_SNIPPET:END -->

<a id="접근성-accessibility"></a>

## 접근성

`StepItem` 은 보여 주기만 하는 행입니다. 글자로 전해지는 것은 이름과 오른쪽 글이고, 목록 역할과 진행 중 표시는 `Steps` 가 쌓은 행에만 붙습니다.

### 역할

| 놓는 방식 | Flutter | Jaspr Web |
| --- | --- | --- |
| `StepItem` 단독 | 자체 역할이 없는 글자입니다. | 자체 `role` 이 없는 `<div>` 입니다. |
| `Steps` 의 `list` 변형 안 | 목록(list)의 항목(list item) | `role="list"` 안의 `role="listitem"` |
| 그 안의 진행 중인 행 | `selected` | `aria-current="step"` |

- 단독 행은 `status: CoreStepStatus.current` 여도 진행 중 표시를 붙이지 않습니다.
- 직접 쌓은 행들은 목록으로 묶이지 않습니다. 목록으로 읽혀야 하면 `Steps` 의 `list` 변형을 씁니다.

### 키보드

없음. 두 플랫폼 모두 처리하는 키가 없습니다. 행은 누를 수 없고 포커스를 받지 않습니다. `trailingAction` 에 둔 단추는 자기 키 동작과 포커스를 그대로 가집니다. 생성자에 누름 콜백이 없고, Web 생성자는 이벤트 파라미터를 받지 않습니다.

### 스크린 리더

- 이름 · 설명 · 번호 · 오른쪽 글은 문자열이라 글자 그대로 접근성 정보에 들어갑니다.
- **상태는 글리프의 모양과 색으로 전달되고, 상태를 읽어 주는 문구가 없습니다.** 글리프 아이콘에는 접근 가능한 이름이 없습니다.
- 상태를 말로도 알려야 하면 `title` 이나 `trailing` 에 상태가 드러나는 문구를 담습니다(예: `trailing: '실패 · exit 1'`). 두 플랫폼 모두 평범한 글자로 다룹니다.
- `status` 를 바꿔도 따로 알리지 않습니다. 행은 live region 이 아닙니다.
- Web 의 말줄임은 CSS 로 보이는 부분만 자르므로, 이름 전체가 문서에 남습니다.

### 포커스 관리

행 자체에는 없음. 오버레이가 아니고 포커스를 받는 노드가 없어(Flutter 에 `Focus` 없음, Web 에 `tabindex` 없음) 두 플랫폼 모두 Tab 순서의 정지점이 되지 않습니다. 포커스를 옮기거나 가두거나 되돌리지 않고, `status` 가 바뀌어도 포커스는 움직이지 않습니다.

### 알려진 제약

- **상태를 읽어 주는 문구가 없습니다.** 위의 [스크린 리더](#스크린-리더)처럼 글자에 상태를 담아야 합니다.
- **진행 중인 행의 신호가 플랫폼마다 다릅니다.** `Steps` 안에서 Flutter 는 `selected`, Web 은 `aria-current="step"` 입니다. 같은 뜻의 신호지만 스크린 리더가 읽는 말은 같지 않습니다. 단독 행에는 둘 다 없습니다.
- **`current` · `todo` 의 글리프(`circle-dot` · `circle`)는 패키지에 실린 아이콘 데이터에 없습니다.** `done` · `failed` 의 글리프는 실려 있습니다. `Steps` 의 `list` 변형 행도 같습니다.
  - Web 은 두 글리프를 `<iconify-icon>` 으로 그립니다. 페이지 `<head>` 에 `iconScript()` 를 넣어야 하고, 브라우저가 스크립트와 아이콘 데이터를 받아야 보입니다.
  - Flutter 는 두 글리프가 캐시에 없으면 Iconify API 에서 가져옵니다. 가져오기 전이나 가져오지 못했을 때(오프라인 · 차단)는 글리프 자리가 비어 있습니다. 앱을 시작할 때 `IconResolver.instance.preload([LucideIcons.circleDot.id, LucideIcons.circle.id])` 로 미리 받을 수 있고, 네트워크 없이 그려야 하면 `IconResolver.instance.register` 로 두 글리프의 데이터를 직접 등록합니다.
  - 글리프가 비어 있으면, 기본 스타일의 `current` 행과 `todo` 행은 이름 색으로만 갈립니다.
- **오른쪽 글과 단추는 줄어들거나 말줄임표로 끊기지 않습니다.** 행에 남는 자리보다 길면 Flutter 는 `Row` 넘침 오류가 나고, Web 은 행 밖으로 넘칩니다.
- **단추의 이름만으로는 어느 단계인지 알 수 없습니다.** 목록에 「하기」 단추가 여럿이면 단추의 접근성 이름에 단계 이름을 함께 넣습니다.
- **끊긴 이름을 마저 보여 주는 툴팁은 없습니다.**
- **CoUI 기본 라이트에서 `surfaceContainer` 면(채운 카드의 기본 바탕) 위의 오른쪽 글은 4.29:1 입니다.** `done` · `current` · `todo` 행의 오른쪽 글이 쓰는 세 번째 글자 단계(`onSurfaceSubtle`)가 이 면에서 4.5:1 에 못 미치며, 대비 검사의 예외 목록(`contrast_baseline.txt`)에 기록되어 있습니다. `surfaceContainerLow` 위도 4.48:1 로 조금 못 미칩니다. 페이지 면(`surface`) 위와, 기본 다크의 `surface` · `surfaceContainer` 위에서는 4.5:1 을 넘습니다. 실패한 단계의 오른쪽 글은 `onErrorContainer` 라 해당하지 않습니다.
- **CoUI 기본 다크에서 `surfaceContainer` 와 `surfaceBright` 는 같은 색입니다.** 다이얼로그나 팝업 면 위에 채운 카드를 한 겹 더 얹고 행을 담으면 두 면이 구분되지 않습니다.

> 전역 축(동작 줄이기 · 고대비 · 색 강제 모드 · 시맨틱 역할 · 최소 터치 타겟)은
> [접근성](/accessibility) 페이지가 한 곳에서 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

`title` · `titleWraps` · `description` · `stepNumber` · `variant` · `status` · `trailing` · `trailingAction` · `stepItemStyle` 은 두 플랫폼에서 이름과 기본값이 같습니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 클래스 이름 | `StepItem` | `StepItem` |
| 그리는 구조 | `ConstrainedBox` · `Padding` · `Row` 안에 `Icon` · `Gap` · `Text` | flex `<div>` 안에 `Icon` · `Gap` · `<span>` |
| 폭 | 받은 폭을 채웁니다. 폭의 상한이 없으면 레이아웃 오류가 납니다. | `w-full` — 부모 폭의 100% |
| 말줄임 | `maxLines: 1`, `overflow: ellipsis` | `truncate` (한 줄, `text-overflow: ellipsis`) |
| 너무 긴 오른쪽 글 | `Row` 넘침 오류 | 줄바꿈 없이 행 밖으로 넘침 |
| `done` · `failed` 글리프 | 패키지에 실린 데이터 | 패키지에 실린 데이터를 쓴 인라인 `<svg>` |
| `current` · `todo` 글리프 | 캐시에 없으면 Iconify API 에서 가져옵니다. | `<iconify-icon>`. `iconScript()` 가 필요합니다. |
| 크기 | 최소 높이 · 안쪽 여백 · 간격 · 글리프에 `theme.scaling` 이 적용됩니다. | `rem` 단위라 브라우저의 루트 글자 크기를 따릅니다. |
| 목록 항목 표시 (`Steps` 안) | `Steps` 가 행을 목록 항목 시맨틱으로 감쌉니다. | `Steps` 가 행의 `attributes` 에 `role="listitem"` 을 줍니다. |
| 진행 중 표시 (`Steps` 안) | `selected` | `aria-current="step"` |
| HTML 속성 | 없음 | `id` · `classes` · `css` · `attributes` · `tag` |
| 테마 | `CoreStepItemTheme` | `CoreStepItemTheme` |

<a id="props-parameters"></a>

## API

Flutter 와 Jaspr Web 이 같은 속성을 씁니다.

### 속성

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `title` | `String` | 필수 | 단계 이름. 한 줄이고 길면 말줄임표로 끊깁니다. |
| `titleWraps` | `bool` | `false` | 켜면 긴 이름을 끊지 않고 줄을 바꿉니다. |
| `variant` | `CoreStepItemVariant` | `CoreStepItemVariant.defaultVariant` (`row`) | `row` 는 행만, `card` 는 행을 상자에 담습니다. |
| `description` | `String?` | `null` | 이름 아래의 설명. 길면 줄을 바꿉니다. |
| `stepNumber` | `int?` | `null` | 주면 글리프 대신 번호 원을 그립니다. |
| `status` | `CoreStepStatus` | `CoreStepStatus.defaultStatus` (`todo`) | 단계가 지금 어디에 있는지. 글리프와 색을 정합니다. |
| `trailing` | `String?` | `null` | 행 끝의 짧은 글(걸린 시간 · 개수 · 사유). `null` 이면 그 칸과 간격이 없습니다. |
| `trailingAction` | `Widget?` · Web `Component?` | `null` | 행 맨 끝의 단추. `null` 이면 그 칸과 간격이 없습니다. |
| `stepItemStyle` | `CoreStepItemStyle?` | `null` | 이 행의 겉모습을 덮어쓰는 값 |
| `key` | `Key?` | `null` | 위젯 · 컴포넌트의 키 |

### 웹 전용

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `id` | `String?` | `null` | 루트 요소의 id |
| `classes` | `String?` | `null` | 루트에 더하는 클래스 |
| `css` | `Styles?` | `null` | 루트에 더하는 인라인 스타일 |
| `attributes` | `Map<String, String>?` | `null` | 루트의 HTML 속성 |
| `tag` | `String` | `'div'` | 루트 요소의 태그 |

### `CoreStepItemTheme` 필드

`CoreComponentTheme(stepItem: …)` 에 넣습니다. 단독으로 놓은 행과 `Steps` 가 쌓은 행에 모두 적용됩니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `style` | `CoreStepItemStyle?` | `null` | 모든 행에 적용하는 값 |
| `variantStyles` | `Map<CoreStepItemVariant, CoreStepItemStyle>?` | `null` | 변형별 값. `style` 위에 얹습니다. |
| `statusStyles` | `Map<CoreStepStatus, CoreStepItemStyle>?` | `null` | 상태별 값. `variantStyles` 위에 얹습니다. |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreStepItemStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `minHeight` | `double?` | Minimum row height (logical px). Falls back to [defaultMinHeight]. |
| `padding` | `CoreEdgeInsets?` | Content insets. Falls back to [defaultPadding]. |
| `iconTitleGapStyle` | `CoreGapStyle?` | Gap between the glyph and the title. Merged on top of [defaultIconTitleGapStyle]. |
| `titleTrailingGapStyle` | `CoreGapStyle?` | Gap between the title and the trailing note. Merged on top of [defaultTitleTrailingGapStyle]. |
| `iconStyle` | `CoreIconStyle?` | Style of the status glyph — size and colour. Merged on top of [defaultIconStyle] and the status row. |
| `titleStyle` | `CoreTextStyle?` | Title typography and colour. Merged on top of [defaultTitleStyle] and the status row. |
| `trailingStyle` | `CoreTextStyle?` | Trailing-note typography and colour. Merged on top of [defaultTrailingStyle] and the status row. |
| `titleDescriptionGapStyle` | `CoreGapStyle?` | Gap between the title and the description. Merged on top of [defaultTitleDescriptionGapStyle]. |
| `descriptionStyle` | `CoreTextStyle?` | Description typography and colour. Merged on top of [defaultDescriptionStyle]. |
| `containerStyle` | `CoreOutlinedContainerStyle?` | The box around a `card` row — fill, border, radius. Merged on top of the card row of [defaultsByVariant]. A bare row draws no box and ignores it. |
| `indicatorStyle` | `CoreOutlinedContainerStyle?` | The circle a `stepNumber` is drawn in — size, fill, border, radius. Merged on top of [defaultIndicatorStyle] and the status row. |
| `indicatorLabelStyle` | `CoreTextStyle?` | Typography and colour of the number in the circle. Merged on top of [defaultIndicatorLabelStyle] and the status row. |
| `indicatorIconStyle` | `CoreIconStyle?` | Size and colour of the check or cross in the circle. Merged on top of [defaultIndicatorIconStyle] and the status row. |

### `CoreStepItemStyle` 변형별 기본값 (`CoreStepItemStyle`)

| 필드 | `row` | `card` |
|------|------|------|
| `padding` | — | CoreEdgeInsets.symmetric(vertical: CoreSpace.space12, horizon… |
| `iconTitleGapStyle` | — | CoreGapStyle(size: CoreSpace.space12) |
| `containerStyle` | — | CoreOutlinedContainerStyle(backgroundColor: CoreColor.surface… |

<!-- STYLE_TABLE:END -->

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="step-item/related-steps" title="Steps">

번호 원과 연결선(`numbered`), 또는 이 행을 세로로 쌓는 목록(`list`)입니다. 자세한 내용은 [Steps](/components/steps) 를 보세요.

</Card>
<Card demo="step-item/related-stepper" title="Stepper">

사용자가 눌러 이동하는 입력 흐름입니다. 데이터 클래스 `CoreStepItem` 은 `StepItem` 과 별개입니다. 자세한 내용은 [Stepper](/components/stepper) 를 보세요.

</Card>
<Card demo="step-item/related-status" title="Status">

상태 점 하나입니다. 자세한 내용은 [Status](/components/status) 를 보세요.

</Card>
</Cards>

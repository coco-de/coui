---
title: SwipeActions
description: 옆으로 밀면 행 뒤에서 액션이 드러나는 목록 행 — 보관 · 고정 · 삭제 같은 동작을 행에서 바로 실행
category: layout
platforms: [flutter, web]
related: [basic, button, listing, gap]
tags: [interactive, gesture, swipe, list-item]
template: v2
source: layout/swipe_actions
---

# SwipeActions

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

`SwipeActions`는 목록 행을 옆으로 밀면 그 뒤에서 액션 버튼이 드러나는 컴포넌트입니다. 보관 · 고정 · 삭제처럼 한 번에 끝나는 동작을 상세 화면에 들어가지 않고 목록에서 바로 실행할 때 씁니다. 행은 `child`이고, 시작 쪽 가장자리(`leadingActions`)와 끝 쪽 가장자리(`trailingActions`)에 액션을 따로 둡니다. 미리보기의 행을 옆으로 끌어 보고, 만들어진 코드를 복사하세요.

<Playground component="swipe-actions" />

두 행은 처음에 `SwipeActionScope` 안에 있어, 한 행을 밀면 열려 있던 다른 행이 닫힙니다. 설정에 따라 행의 안내 글과 아래 한 줄이 바뀌고, 액션을 실행하면 그 줄에 실행한 액션이 나옵니다. 행을 두른 테두리는 경계를 보이려고 미리보기에서 두른 것으로, `SwipeActions`는 테두리를 그리지 않습니다. 코드의 `mails`와 `archiveMail` · `deleteMail` · `pinMail`은 앱의 데이터와 함수입니다.

행 하나의 기본 사용법은 아래와 같고, 두 플랫폼의 코드가 같습니다.

<Code language="dart" title="Flutter · Jaspr Web">
SwipeActions(
  trailingActions: [
    CoreSwipeAction(
      label: '보관',
      icon: const Icon(LucideIcons.archive),
      onPressed: handleArchive,
    ),
    CoreSwipeAction(
      label: '삭제',
      icon: const Icon(LucideIcons.trash2),
      variant: CoreSwipeActionVariant.destructive,
      onPressed: handleDelete,
    ),
  ],
  child: Basic(
    leading: const Icon(LucideIcons.mail),
    title: const Text('주간 보고서'),
    subtitle: const Text('이번 주 진행 상황을 정리했어요'),
    basicStyle: const CoreBasicStyle(
      padding: CoreEdgeInsets.all(CoreSpace.space16),
    ),
  ),
)
</Code>

첫 번째 액션이 가장 바깥, 곧 행의 가장자리에 가장 가까운 칸입니다. 전체 스와이프(행을 길게 밀어 액션을 바로 실행하는 것)가 실행하는 것도 이 액션입니다. `basicStyle`의 안쪽 여백은 행을 액션 칸보다 높게 만듭니다([행 높이](#행-높이)).

액션은 `Button`으로 그리므로 `Button`의 테마를 바꾸면 액션도 같이 바뀝니다. `SwipeActions`는 버튼이 놓이는 자리와 라벨, 행이 움직이는 거리를 정합니다. 행이 어디까지 따라오는지, 놓았을 때 어디에 멈추는지, 어느 정도 당기면 첫 액션이 실행되는지는 두 플랫폼이 같은 계산을 써서, 행이 같은 거리만큼 당겨져 같은 속도로 놓이면 같은 결과가 나옵니다. 밀기가 시작되는 거리와 놓는 속도를 재는 방법은 [플랫폼마다 다릅니다](#플랫폼-차이).

<a id="구조-anatomy"></a>

## 구조

아래는 시작 쪽 액션 두 개가 드러난 모습입니다. 행 뒤에 놓여 액션을 담는 띠를 이 페이지에서는 발판이라고 부릅니다. 행이 밀려 비켜 준 폭만큼만 발판이 보입니다.

<Anatomy demo="swipe-actions/anatomy">
<AnatomyItem part="container" name="Container">

`SwipeActions`가 차지하는 상자입니다. 테두리는 그리지 않으며, 그림의 테두리는 경계를 보이려고 두른 것입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=row]" side="top" name="child">

옆으로 밀리는 행 본문(`child`)입니다. 밀린 만큼 이동합니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=platter]" side="top" name="platter">

발판. 행 뒤, 가장자리에 놓인 띠입니다. `leadingActions`는 시작 쪽에, `trailingActions`는 끝 쪽에 놓입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=action]" side="top" name="action">

`CoreSwipeAction` 하나가 차지하는 고정 너비 칸입니다. 원형 버튼과 그 아래 라벨이 들어갑니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=icon]" side="top" name="icon">

원형 버튼 안의 글리프(`CoreSwipeAction.icon`)입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=label]" side="right" name="label">

버튼 아래 한 줄 이름(`CoreSwipeAction.label`)입니다.

</AnatomyItem>
</Anatomy>

<Note>

열린 모습은 그림입니다. 행을 코드로 여는 방법이 없어, 안의 `Button` · `Gap` · 글자는 킷의 것을 쓰고 칸 너비와 간격은 `CoreSwipeActionsStyle`의 기본값으로 그렸습니다. `CoreSwipeActionsTheme`에 정한 값은 그림에 반영되지 않습니다. 실제 동작은 플레이그라운드에서 확인하세요.

</Note>

<a id="변형-variants"></a>

## Variant

액션이 무엇을 하는지를 `CoreSwipeAction.variant`로 고릅니다. 고른 값이 `Button`의 variant를 정하므로 모양은 `Button` 테마를 따릅니다.

### 액션 변형

<Preview demo="swipe-actions/variants" />

<Note>

위 미리보기는 발판만 따로 그린 그림입니다. `CoreSwipeActionsTheme`에 정한 값은 반영되지 않습니다.

</Note>

| 값 | 의미 | `Button` variant |
| --- | --- | --- |
| `CoreSwipeActionVariant.defaultVariant` (기본값) | 보관 · 고정 · 표시처럼 일반적인 동작 | `secondary` |
| `CoreSwipeActionVariant.destructive` | 삭제처럼 무언가를 없애는 동작 | `destructive` |

variant는 버튼의 모양을 고릅니다. 전체 스와이프는 variant와 상관없이 그 쪽 첫 액션을 실행하므로, `destructive` 액션이 첫 자리에 있으면 길게 밀 때 실행됩니다.

## 형태

### 라벨 없이

`showLabels: false`는 버튼만 남깁니다. 라벨은 그려지지 않아도 접근 가능한 이름으로 남습니다. 칸의 높이가 버튼 높이만 남으므로 더 낮은 행에도 들어갑니다.

<Preview demo="swipe-actions/labels" />

<Note>

위 미리보기는 발판만 따로 그린 그림입니다. `CoreSwipeActionsTheme`에 정한 값은 반영되지 않습니다.

</Note>

```dart
SwipeActions(
  showLabels: false,
  trailingActions: [
    CoreSwipeAction(
      label: '삭제',
      icon: const Icon(LucideIcons.trash2),
      variant: CoreSwipeActionVariant.destructive,
      onPressed: handleDelete,
    ),
  ],
  child: row,
)
```

## 상태

<Preview demo="swipe-actions/states" />

<Note>

"닫힘"은 실제 `SwipeActions`이고, 열린 두 모습은 [구조](#구조)와 같은 방식의 그림입니다.

</Note>

### 상태 전환

- 행은 닫힘 · 시작 쪽 열림 · 끝 쪽 열림 셋 중 하나에 멈추고, 한 번에 한 쪽만 열립니다.
- 액션이 없는 쪽으로는 밀리지 않습니다.
- 첫 액션이 비활성(`CoreSwipeAction.enabled: false`)이면 그 쪽 전체 스와이프가 꺼집니다. 길게 밀어도 저항을 받다가 열리기만 하고, 다음 액션이 대신 실행되지 않습니다.
- `SwipeActions(enabled: false)`이면 행은 밀리지 않고 늘 닫혀 있으며, 액션은 어느 경로로도 실행되지 않습니다. 발판도 그리지 않습니다. 열려 있던 행을 비활성으로 바꾸면 닫힙니다.
- 액션의 개수가 바뀌면 열린 행은 닫힙니다. 열린 거리가 이전 개수로 정해진 값이기 때문입니다. 개수가 그대로면 액션의 내용이 바뀌어도 열린 채로 있습니다.
- 특정 행을 코드로 열거나 닫는 컨트롤러는 없습니다. [`SwipeActionScope`](#한-번에-한-행만-열기) 안에서는 지금 열려 있는 행을 닫을 수 있습니다.

<a id="동작-스펙-behavior"></a>

## 밀기 동작

수치는 논리 픽셀(Web은 CSS 픽셀)이고 속도는 픽셀/초입니다.

### 인터랙션

- **밀기**: Web은 포인터가 가로로 18 넘게 움직였고 그때까지의 가로 이동이 세로 이동 이상이면 밀기를 시작합니다. 세로 이동이 먼저 18을 넘고 가로보다 크면 그 눌림은 스크롤의 것이라 행은 반응하지 않습니다. 이 거리는 마우스와 터치에 똑같이 씁니다. Flutter는 프레임워크의 가로 드래그 인식에 맡깁니다. 같은 눌림을 다투는 제스처(터치의 세로 스크롤, 행 안의 탭 등)가 있으면 터치 슬롭(밀기로 보기까지 움직여야 하는 거리. 터치는 기본값 `kTouchSlop` 18, 마우스는 1)을 넘어야 밀기가 시작되고, 다투는 것이 없으면 누르는 즉시 인식합니다. 두 플랫폼 모두 `SwipeActions`를 쌓은 목록의 세로 스크롤을 가로채지 않습니다.
- **따라가기**: 발판 너비 안에서는 행이 포인터를 그대로 따라갑니다. 넘어가면 전체 스와이프가 켜진 쪽은 행 너비까지 계속 따라가고, 꺼진 쪽은 넘친 거리의 25%(`CoreSwipeActionsContract.defaultResistance`)만 따라가 늘어나는 듯이 저항합니다.
- **놓기**: 놓은 순간 다음 규칙을 위에서부터 보고, 처음 맞는 것이 결과입니다.
  1. 닫힌 자리(1 이내)이거나 액션이 없는 쪽이면 닫힙니다.
  2. 액션에서 멀어지는 방향으로 400 px/s 이상이면 닫힙니다. 전체 스와이프 거리를 넘겼어도 되돌리는 손길이면 닫히므로, 되돌리던 제스처에서 액션이 실행되지 않습니다.
  3. 전체 스와이프가 켜진 쪽에서 발판을 넘어 전체 스와이프 거리 이상 당겼으면, 그 쪽 **첫 액션**이 실행되고 행이 닫힙니다.
  4. 액션 쪽으로 400 px/s 이상이면, 짧게 당겼어도 열립니다.
  5. 그 밖에는 가까운 자리에 멈춥니다. 발판의 절반 이상 열렸으면 열리고, 아니면 닫힙니다.
- **전체 스와이프 거리**: `fullSwipeThreshold` × 행 너비입니다. 발판이 이미 그 거리 이상이면(액션이 많거나 행이 좁을 때) 열린 위치를 1 넘긴 것만으로는 실행되지 않고, 발판 너비에서 24(`CoreSwipeActionsContract.defaultFullSwipeOvershoot`)를 더 당겨야 실행됩니다. 액션을 여는 손길과 실행하는 손길이 같아지지 않게 하려는 값입니다. 행은 자기 너비보다 멀리 당겨지지 않으므로, 이 경우 발판 너비에 24를 더한 값이 행 너비보다 크면 전체 스와이프가 일어나지 않습니다.
- **열린 행**: 열린 행을 탭하면 `child`에 닿지 않고 행이 닫힙니다. 열린 행에서 다시 밀 수 있고, 그 드래그는 열려 있던 쪽에 묶여 반대쪽 발판으로 넘어가지 않습니다.
- **액션 누르기**: 버튼을 누르면 `onPressed`가 호출되고 행이 닫힙니다. 전체 스와이프가 실행할 때도 같습니다.
- **취소**: 시스템이 포인터를 가져가면(스크롤 시작 · 포인터 취소) 행은 드래그를 시작할 때의 상태(닫힘, 또는 열려 있던 쪽)로 돌아갑니다. 취소된 당김은 거리와 상관없이 액션을 실행하지 않습니다.
- **호버 · 포커스**: 행 자체에는 호버 반응이 없고, `SwipeActions`는 행에 포커스 링을 따로 그리지 않습니다. 액션 버튼은 `Button`의 호버 · 포커스 반응을 그대로 갖습니다.

### 전체 스와이프 끄기

첫 액션이 되돌릴 수 없는 동작이면 `allowsFullSwipe: false`로 길게 밀어 실행되는 길을 막습니다. 발판보다 더 밀면 행이 저항을 받고, 놓으면 보통 열립니다. 액션에서 멀어지는 방향으로 빠르게 놓으면 닫힙니다.

```dart
SwipeActions(
  allowsFullSwipe: false,
  trailingActions: [
    CoreSwipeAction(
      label: '삭제',
      icon: const Icon(LucideIcons.trash2),
      variant: CoreSwipeActionVariant.destructive,
      onPressed: handleDelete,
    ),
  ],
  child: row,
)
```

### 한 번에 한 행만 열기

목록을 `SwipeActionScope`로 감싸면, 안의 한 행이 움직이기 시작하는 순간 열려 있던 다른 행이 닫힙니다. Flutter는 밀기를 인식하는 순간 닫으므로, 같은 눌림을 다투는 제스처가 없으면 다른 행을 누르기만 해도 닫히도록 되어 있습니다. 포커스가 다른 행의 발판에 닿아 그 행이 열릴 때도 같습니다. 범위를 겹쳐 두면 행은 가장 가까운 범위를 따릅니다. 범위가 없으면 행은 서로 독립입니다. 스크롤하거나 행 밖을 탭해도 열린 행은 닫히지 않습니다.

<Preview component="swipe-actions" example="scope" />

<Note>

위 예제는 두 행을 `SwipeActionScope`로 감쌌습니다. 문서 사이트에서는 이 미리보기가 정지 화면이므로, 밀어 보는 것은 플레이그라운드에서 하세요. 예제의 행 본문은 안쪽 여백이 없는 `Basic`이라 액션 칸보다 낮습니다. 그대로 쓰면 발판을 열었을 때 칸의 위아래가 잘리므로, 앱에서는 [행 높이](#행-높이)처럼 여백을 둡니다.

</Note>

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
SwipeActionScope(
  child: Column(
    children: [
      for (final mail in mails) buildRow(mail),
    ],
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
SwipeActionScope(
  child: div(
    classes: 'flex flex-col',
    [
      for (final mail in mails) buildRow(mail),
    ],
  ),
)
```

  </TabItem>
</Tabs>

범위 아래에서는 `SwipeActionScope.maybeOf(context)`로 범위의 상태(`CoreSwipeExclusivity?`)를 얻고, `closeHolder()`로 지금 열려 있거나 밀리는 중인 행을 닫을 수 있습니다. 위에 범위가 없으면 `null`입니다. 닫을 행을 고르거나 행을 여는 방법은 없습니다.

```dart
// SwipeActionScope 아래에 있는 build 메서드에서 얻어 둡니다.
final scope = SwipeActionScope.maybeOf(context);

// 예: 화면에서 다른 작업을 시작할 때 부릅니다.
scope?.closeHolder();
```

### 애니메이션

- **놓은 뒤**: 놓은 행은 `CoreDuration.normal`(200ms)에 걸쳐 멈출 자리로 갑니다. Flutter는 놓는 속도를 이어받는 임계 감쇠 스프링(튕김 없음)이고, Web은 `CoreEasing.enter` 곡선의 CSS 전환(행의 `transform`과 발판의 너비)입니다. 둘 다 넘치지 않고 같은 시간에 멈추지만 곡선이 같지는 않습니다. 스프링은 놓는 속도에서 출발하므로 앞 절반이 더 빠릅니다.
- **드래그 중**: 전환이 없습니다. 행이 포인터를 지연 없이 따라갑니다.
- **전체 스와이프 신호**: `fullSwipeScale`이 `1`보다 크면, 지금 놓으면 첫 액션이 실행될 만큼 당긴 동안 첫 액션 칸이 그 배율로 커집니다. 기본값 `1`은 신호가 없습니다.
- **동작 줄이기**: 동작 줄이기를 켜면 두 플랫폼 모두 멈출 자리로 곧장 건너뜁니다. 드래그가 포인터를 따라가는 것은 그대로입니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

### 언제 쓰나

- 목록의 각 행에서 보관 · 고정 · 삭제처럼 한두 번에 끝나는 동작이 반복될 때
- 터치 화면에서 행마다 버튼을 늘어놓으면 목록이 어수선해질 때. 동작이 행 뒤에 숨었다가 밀면 드러납니다.
- 가장 흔한 동작 하나를 길게 밀어 한 번에 끝내게 하고 싶을 때(전체 스와이프)

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 컴포넌트 |
| --- | --- |
| 동작이 늘 보여야 할 때. 밀기는 눈에 보이지 않는 조작이라 마우스 사용자가 발견하기 어렵습니다. | [Button](/components/button) |
| 동작이 서너 개를 넘어 한 줄 발판에 담기 어려울 때 | [DropdownMenu](/components/dropdown-menu) · [ContextMenu](/components/context-menu) |
| 행의 동작이 아니라, 감싼 영역을 밀어 메뉴나 시트 같은 오버레이 패널을 열 때 | [Swiper](/components/swiper) |

`SwipeActions`는 같은 동작의 지름길로 쓰고, 행에는 눈에 보이는 경로를 따로 두는 편이 좋습니다.

<a id="do"></a>
<a id="dont"></a>

### 액션과 행 구성

**첫 번째 액션에는 되돌릴 수 있는 가장 흔한 동작을 둡니다.** 길게 미는 제스처는 첫 액션을 실행하므로, 실수로 일어나도 되돌릴 수 있어야 합니다. 길게 미는 동작은 한 손으로 스크롤하다가도 일어납니다. 첫 액션이 되돌릴 수 없다면 `allowsFullSwipe: false`로 막거나, 삭제 뒤 실행 취소를 제공합니다.

<Split>

<Code language="dart" title="이렇게 하세요">
SwipeActions(
  trailingActions: [
    CoreSwipeAction(
      label: '보관',
      icon: const Icon(LucideIcons.archive),
      onPressed: handleArchive,
    ),
    CoreSwipeAction(
      label: '삭제',
      icon: const Icon(LucideIcons.trash2),
      variant: CoreSwipeActionVariant.destructive,
      onPressed: handleDelete,
    ),
  ],
  child: row,
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 길게 밀면 확인 없이 삭제됩니다.
SwipeActions(
  trailingActions: [
    CoreSwipeAction(
      label: '삭제',
      icon: const Icon(LucideIcons.trash2),
      variant: CoreSwipeActionVariant.destructive,
      onPressed: handleDelete,
    ),
  ],
  child: row,
)
</Code>

</Split>

**목록은 `SwipeActionScope`로 감싸 한 번에 한 행만 엽니다.** 열린 행이 여럿이면 어느 행의 액션이 눌릴지 알아보기 어렵습니다. 범위가 없으면 행은 서로 닫지 않습니다. 코드는 [한 번에 한 행만 열기](#한-번에-한-행만-열기)에 있습니다.

**라벨은 짧게 씁니다.** 칸 너비는 숫자로 정해져 있어 라벨이 길면 말줄임표로 잘립니다. 접근 가능한 이름은 잘리지 않지만 화면에서는 읽을 수 없습니다. 두세 글자로 줄이거나 `showLabels: false`와 아이콘으로 말합니다. 긴 라벨이 필요하면 `actionWidth`를 함께 키웁니다.

```dart
// 기본 칸 너비(48) 안에 한 줄로 들어가지 않습니다.
CoreSwipeAction(
  label: '읽지 않음으로 표시',
  icon: const Icon(LucideIcons.mailOpen),
  onPressed: handleMarkUnread,
)
```

**`child` 안에는 가로로 움직이는 다른 제스처를 넣지 않습니다.** 가로 슬라이더나 가로 스크롤 영역은 같은 가로 드래그를 다투므로 어느 쪽이 이길지 예측하기 어렵습니다. 행 전체를 미는 제스처가 필요하면 행 안에는 가로 제스처를 두지 않습니다.

## 배치

### 행 높이

발판의 칸은 행의 위아래 가운데에 놓이고, 행보다 높으면 두 플랫폼 모두 위아래가 잘립니다. 칸의 높이는 밀도에 따라 달라지고, 라벨이 있는 칸은 글자 배율에 따라서도 달라집니다.

| 밀도 | 라벨이 있는 칸 (버튼 + 간격 4 + 라벨 한 줄) | `showLabels: false` |
| --- | --- | --- |
| compact | 약 61 | 40 |
| 기본 | 약 69 | 48 |
| spacious | 약 77 | 56 |

[Basic](/components/basic)은 기본 안쪽 여백이 없어, 제목과 부제 두 줄만 담으면 라벨이 있는 칸보다 낮습니다. `basicStyle`로 위아래 여백을 두거나 행의 최소 높이를 칸보다 크게 잡습니다. 낮은 행을 그대로 써야 하면 `showLabels: false`로 아이콘만 그립니다. 그러면 칸이 버튼 높이만 차지해, 기본 밀도에서는 48 이상인 행에 들어갑니다. 여백 없는 두 줄 `Basic`(약 43)은 48보다도 낮으므로, 이 경우에는 `showLabels: false`만으로는 부족하고 여백이나 최소 높이를 함께 둡니다.

```dart
Basic(
  leading: const Icon(LucideIcons.mail),
  title: const Text('주간 보고서'),
  subtitle: const Text('이번 주 진행 상황을 정리했어요'),
  basicStyle: const CoreBasicStyle(
    padding: CoreEdgeInsets.all(CoreSpace.space16),
  ),
)
```

### 열리는 거리

행이 열리는 거리는 칸의 수와 `swipeActionsStyle`의 세 숫자가 정합니다. 칸 너비를 글자로 재지 않고 숫자로 정하기 때문에, 두 플랫폼이 텍스트를 배치하지 않고도 같은 거리를 압니다.

```text
발판 너비 = 2 × platterInset + n × actionWidth + (n − 1) × actionSpacing
```

| 밀도 (기본 스타일, 크기 배율 1) | 액션 1개 | 2개 | 3개 |
| --- | --- | --- | --- |
| compact | 56 | 104 | 152 |
| 기본 | 72 | 132 | 192 |
| spacious | 88 | 160 | 232 |

칸 너비는 컨트롤 높이 단계를, 칸 간격과 발판 안쪽 여백은 간격 단계를 따라 밀도에 맞게 움직입니다. `actionWidth`는 칸 너비를 바꿀 뿐 버튼의 크기 단계(`lg`)는 그대로입니다. 라벨은 칸 너비 안에 한 줄로 그려지고, 넘치면 말줄임표로 잘립니다.

### 양쪽 가장자리

`leadingActions`와 `trailingActions`를 함께 넘기면 행을 어느 쪽으로 미느냐에 따라 다른 발판이 드러납니다. 두 방향은 읽기 방향을 따릅니다. 오른쪽에서 왼쪽으로 쓰는 로케일에서는 좌우가 뒤집힙니다.

```dart
SwipeActions(
  leadingActions: [
    CoreSwipeAction(
      label: '고정',
      icon: const Icon(LucideIcons.pin),
      onPressed: handlePin,
    ),
  ],
  trailingActions: [
    CoreSwipeAction(
      label: '삭제',
      icon: const Icon(LucideIcons.trash2),
      variant: CoreSwipeActionVariant.destructive,
      onPressed: handleDelete,
    ),
  ],
  child: row,
)
```

### 밀려난 행의 경계

Web은 `SwipeActions`의 상자 밖으로 밀려 나간 행을 가로로 잘라 냅니다. Flutter는 밀려난 부분을 상자 밖에도 그립니다. 목록이 화면보다 좁거나 테두리 있는 카드 안에 있으면 Flutter에서는 `ClipRect`로 감쌉니다.

<Code language="dart" title="Flutter">
ClipRect(
  child: SwipeActions(
    trailingActions: actions,
    child: row,
  ),
)
</Code>

### 조합 예제

여러 행을 `SwipeActionScope`로 감싼 목록입니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
SwipeActionScope(
  child: ListView.separated(
    itemCount: mails.length,
    separatorBuilder: (context, index) => const Divider(),
    itemBuilder: (context, index) {
      final mail = mails[index];
      return SwipeActions(
        trailingActions: [
          CoreSwipeAction(
            label: '보관',
            icon: const Icon(LucideIcons.archive),
            onPressed: () => handleArchive(mail),
          ),
        ],
        child: Basic(
          leading: const Icon(LucideIcons.mail),
          title: Text(mail.subject),
          subtitle: Text(mail.preview),
          basicStyle: const CoreBasicStyle(
            padding: CoreEdgeInsets.all(CoreSpace.space16),
          ),
        ),
      );
    },
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
SwipeActionScope(
  child: div(
    classes: 'flex flex-col',
    [
      for (final (index, mail) in mails.indexed) ...[
        if (index > 0) const Divider(),
        SwipeActions(
          trailingActions: [
            CoreSwipeAction(
              label: '보관',
              icon: const Icon(LucideIcons.archive),
              onPressed: () => handleArchive(mail),
            ),
          ],
          child: Basic(
            leading: const Icon(LucideIcons.mail),
            title: Text(mail.subject),
            subtitle: Text(mail.preview),
            basicStyle: const CoreBasicStyle(
              padding: CoreEdgeInsets.all(CoreSpace.space16),
            ),
          ),
        ),
      ],
    ],
  ),
)
```

  </TabItem>
</Tabs>

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

겉모습은 `swipeActionsStyle`(`CoreSwipeActionsStyle`) 하나로 바꿉니다. 발판을 그리는 값(`actionWidth` · `actionSpacing` · `platterInset` · `platterColor`), 라벨(`labelGapStyle` · `labelStyle`), 전체 스와이프 신호(`fullSwipeScale`), 액션 버튼에 그대로 전달되는 `actionButtonStyle`이 있습니다.

액션 버튼의 모양은 `Button`의 것입니다. `defaultVariant`와 `destructive`가 각각 `Button`의 variant를 고르므로, 삭제 액션만 다르게 칠하려면 `Button` 테마의 `destructive` 모양을 바꿉니다. 그 테마는 같은 variant를 쓰는 다른 `Button`에도 적용됩니다. `actionButtonStyle`은 한 행의 모든 액션 버튼에 함께 적용됩니다. 이 필드는 일부러 기본값이 없어서, `null`이면 아무것도 전달하지 않고 각 버튼이 자기 variant의 겉모습을 그대로 그립니다.

### 테마로 덮어쓰기

앱 전체의 기본값은 `CoreComponentTheme.swipeActions`에 둡니다. 두 플랫폼이 같은 코드를 씁니다.

```dart
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: const CoreComponentTheme(
    swipeActions: CoreSwipeActionsTheme(
      style: CoreSwipeActionsStyle(
        platterColor: CoreColor.token(CoreColors.surfaceContainer),
      ),
    ),
  ),
)
```

<a id="resolve-chain"></a>

### 값이 정해지는 순서

뒤로 갈수록 우선합니다. 안쪽 부품의 스타일은 필드 단위로 합쳐집니다.

```text
design system default
  → CoreSwipeActionsTheme.style
  → widget.swipeActionsStyle
```

variant별 자리(`variantStyles`)는 없습니다. 액션의 variant는 `Button`이 그리기 때문입니다.

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

이미 만든 `SwipeActions`에 `withStyle`로 스타일을 덧붙일 수 있습니다. 생성자의 `swipeActionsStyle`과 같게 동작하고, 겹치는 필드는 뒤에 붙인 값이 이깁니다.

<Preview component="swipe-actions" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class SwipeActionsChainExample extends StatelessWidget {
  const SwipeActionsChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SwipeActions(
      trailingActions: [
        CoreSwipeAction(
          label: '보관',
          icon: const Icon(LucideIcons.archive),
          onPressed: () => debugPrint('Archived'),
        ),
        CoreSwipeAction(
          label: '삭제',
          icon: const Icon(LucideIcons.trash2),
          variant: CoreSwipeActionVariant.destructive,
          onPressed: () => debugPrint('Deleted'),
        ),
      ],
      child: Basic(
        leading: const Icon(LucideIcons.mail),
        title: const Text('주간 보고서'),
        subtitle: const Text('이번 주 진행 상황을 정리했어요'),
      ),
    ).withStyle(
      const CoreSwipeActionsStyle(
        platterColor: CoreColor.token(CoreColors.surfaceContainer),
        fullSwipeScale: 1.08,
      ),
    );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class SwipeActionsChainExample extends StatelessComponent {
  const SwipeActionsChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return SwipeActions(
      trailingActions: [
        CoreSwipeAction(
          label: '보관',
          icon: const Icon(LucideIcons.archive),
          onPressed: () => print('Archived'),
        ),
        CoreSwipeAction(
          label: '삭제',
          icon: const Icon(LucideIcons.trash2),
          variant: CoreSwipeActionVariant.destructive,
          onPressed: () => print('Deleted'),
        ),
      ],
      child: Basic(
        leading: const Icon(LucideIcons.mail),
        title: Text('주간 보고서'),
        subtitle: Text('이번 주 진행 상황을 정리했어요'),
      ),
    ).withStyle(
      const CoreSwipeActionsStyle(
        platterColor: CoreColor.token(CoreColors.surfaceContainer),
        fullSwipeScale: 1.08,
      ),
    );
  }
}
```

  </TabItem>
</Tabs>
<!-- CHAIN_SNIPPET:END -->

<Note>

이 예제의 행 본문도 안쪽 여백이 없는 `Basic`입니다. 발판의 칸이 잘리지 않게 하려면 [행 높이](#행-높이)처럼 여백을 둡니다.

</Note>

### 디자이너 판단 값

아래 값은 계산으로 정해지지 않아 디자인 판단으로 고른 값입니다. 대안은 함께 검토한 다른 선택입니다.

| 값 | 기본값 | 대안 | 바꾸는 곳 |
| --- | --- | --- | --- |
| 발판 색 | 투명. 버튼이 색을 갖습니다. | 톤 있는 컨테이너 색(`CoreColors.surfaceContainer` 등). 칸들이 한 띠로 읽힙니다. | `platterColor` |
| 라벨 자리 | 버튼 아래 | 라벨 없이 아이콘만. 버튼 옆에는 두지 않습니다. 고정 너비 칸이 아이콘과 라벨을 나란히 담지 못하고, 글자에 맞춰 늘리면 칸 너비가 글꼴에 따라 달라집니다. | `showLabels` |
| 전체 스와이프 확대 | `1` (확대 없음) | `1.08`. 첫 액션 칸이 커져 "놓으면 실행된다"는 신호가 됩니다. | `fullSwipeScale` |
| 액션 칸 크기 | 컨트롤 높이 단계 `lg`, 48 | 한 단 위 `heightXl`, 56. 기본값은 칸 너비와 버튼 크기가 같은 단계를 읽습니다. | `actionWidth`는 칸 너비만 바꿉니다. 버튼의 크기 단계는 생성자로 바꾸지 않습니다. |
| 칸 간격 · 발판 안쪽 여백 | `CoreSpace.space12` | 4px 격자의 다른 단계(8 · 16) | `actionSpacing` · `platterInset` |
| 느낌 수치 | 던지는 속도 400 px/s · 전체 스와이프 문턱은 행 너비의 0.65 · 발판이 문턱에 닿을 때 더 당겨야 하는 거리 24 · 저항 0.25 | 다른 수치 | 문턱은 `fullSwipeThreshold`. 나머지는 `CoreSwipeActionsContract`의 상수라 앱에서 바꾸는 파라미터가 없습니다. |
| 놓은 뒤 움직이는 시간 | `CoreDuration.normal`, 200ms | `CoreDuration.moderate`, 300ms | 바꾸는 파라미터가 없습니다. |
| 전체 스와이프 기본 | 켜짐 | 꺼짐. 첫 액션이 되돌릴 수 없는 동작일 때 알맞습니다. | `allowsFullSwipe` |
| 기본 액션의 버튼 | 톤 있는 `secondary` | 브랜드 채움의 `primary` | 짝은 `CoreSwipeActionVariant.toButtonVariant`가 정합니다. 모양은 `Button` 테마로 바꿉니다. |

<a id="접근성-accessibility"></a>

## 접근성

### 역할

| 플랫폼 | 역할 |
| --- | --- |
| Flutter | 행에 활성 액션마다 맞춤 시맨틱 액션(`CustomSemanticsAction`)이 걸립니다. 이름은 `CoreSwipeAction.label`이고 비활성 액션은 빠집니다. 발판의 버튼은 `button` 역할에 같은 라벨을 이름으로 갖고, 화면에 보이는 라벨 글자는 시맨틱에서 제외해 두 번 읽히지 않습니다. 발판은 닫힌 행에서도 위젯 트리에 있어(폭 0으로 잘려 있습니다) 키보드가 닿지만, 그 쪽이 열려 화면에 드러나기 전까지 버튼은 시맨틱 트리에서 빠져 있습니다. 화면에 없는 버튼을 스크린 리더가 찾지 않게 하기 위해서이고, 닫힌 행의 액션은 맞춤 액션으로 고릅니다. |
| Jaspr Web | 행의 루트에는 역할이 없습니다. 발판은 DOM에 늘 있고(`display: none`이나 `visibility: hidden`이 아니라 가로로 잘릴 뿐입니다), 각 액션은 `<button>`입니다. 이름은 `aria-label`이 라벨 문자열을 그대로 갖고, 화면에 보이는 라벨 글자는 `aria-hidden`입니다. 비활성 액션은 `disabled` 버튼입니다. 열린 행 위에서 탭을 받는 덮개는 `aria-hidden`입니다. `enabled: false`인 행에는 발판이 없습니다. |

### 키보드

두 플랫폼의 키보드 경로는 같습니다. 밀기는 포인터로 하는 조작이라, 키보드에는 액션에 닿는 길이 따로 있습니다.

| 키 | 동작 |
| --- | --- |
| `Tab` · `Shift+Tab` | 활성 액션은 모두 닫힌 행에서도 포커스를 받습니다. 순서는 시작 쪽 액션(선언한 순서) → 행 본문 → 끝 쪽 액션(선언의 거꾸로)이고, 읽기 방향이 바뀌어도 같습니다. 포커스가 들어가면 그 쪽이 열립니다. 비활성 액션은 정지 지점이 아닙니다. |
| `Enter` · `Space` | 포커스된 액션을 실행하고 행을 닫습니다. |
| `Escape` | 포커스가 행 안에 있을 때 열린 행을 닫고, 포커스가 발판 안에 있었다면 행으로 돌려줍니다. 닫을 것이 없으면 키를 가로채지 않으므로 행을 둘러싼 다이얼로그는 그대로 `Escape`를 받습니다. |

순서는 위치가 아니라 구조로 정합니다. 닫힌 행은 액션을 폭 0으로 잘라 두고, 행보다 액션이 넓으면 두 발판이 서로 겹쳐 놓일 수 있어 위치는 순서를 말해 주지 못합니다. Web은 DOM 순서가, Flutter는 `FocusTraversalOrder`가 같은 순서를 정합니다. 행 본문 안의 순서는 그대로 두고, 본문 전체가 두 발판의 액션 사이에 놓입니다.

### 스크린 리더

- **Flutter**: 행에 붙은 맞춤 액션이 스크린 리더의 액션 메뉴에 라벨로 나옵니다. 하나를 고르면 `onPressed`가 실행되고 행이 닫힙니다. 그래서 드래그를 할 수 없는 사용자도 모든 활성 액션에 닿습니다. 포커스를 받은 버튼의 노드는 포커스 상태를 가지므로 스크린 리더가 키보드를 따라옵니다.
- **Web**: 액션 버튼의 이름은 라벨이고, 포커스가 닿으면 발판이 열려 버튼이 화면에 드러납니다.
- 행이 열리고 닫히는 것 자체는 알리지 않습니다.

### 포커스 관리

- **진입**: 발판의 버튼으로 포커스가 들어오면 포커스가 보이는 자리에 있도록 그 쪽이 열립니다. `SwipeActionScope` 안이라면 이때 행이 범위의 자리를 차지해, 열려 있던 다른 행을 닫습니다.
- **이탈**: 행이 닫힌 채 멈추게 되면, 닫히는 발판의 액션에 있던 포커스는 행으로 돌아옵니다. `Escape`, 액션 실행, 밀거나 튕긴 뒤 놓기, 열린 행의 본문 탭, 같은 범위의 다른 행이 움직이기 시작함, 다시 그리기(아래) 등 무엇이 닫았든 두 플랫폼 모두 같습니다. 포인터는 포커스를 옮기지 않는 경우가 있어(Flutter의 포인터, 브라우저의 터치로 밀기), 그대로 두면 포커스가 폭 0으로 잘린 버튼에 남기 때문입니다. 발판 밖에 있던 포커스(다른 행, 행 본문의 입력, 아무 데도 없는 경우)와 열린 채 멈춘 행의 포커스는 건드리지 않습니다. 액션이 실행되면서 포커스를 다른 곳(편집 필드 등)으로 보냈다면 행은 그것을 되가져가지 않습니다. 포커스가 다른 곳으로 옮겨 가는 것만으로는 행이 닫히지 않습니다.
- **행이 받는 포커스**: 행 자체는 `Tab` 정지 지점이 아니라 포커스를 보낼 수 있는 자리입니다. Web은 루트의 `tabindex="-1"`이고, Flutter는 행의 포커스 노드입니다.
- **다시 그려서 닫힐 때**: 액션 개수가 바뀌거나, 행이 더는 밀 수 없게 되어(`enabled: false`, 액션이 하나도 없음) 행이 닫히거나 발판이 사라질 때도 같습니다. 그대로 두면 포커스가 폭 0으로 잘린 버튼에 남거나, 버튼이 사라지면서 문서로 떨어지기 때문입니다. 액션 개수도 밀 수 있는지 여부도 바뀌지 않는 다시 그리기는 포커스를 옮기지 않고, 같은 다시 그리기로 사라지는 행 본문의 입력에서는 행이 포커스를 가져가지 않습니다. Web은 다시 그리는 도중에는 포커스를 옮기지 않고 그 변경이 문서에 반영된 뒤에 옮깁니다. 그 사이 같은 다시 그리기가 포커스를 다른 요소에 줬다면 그 요소가 갖습니다.
- **밀 수 없는 행**: 액션이 없거나 비활성인 행도 포커스를 보낼 수 있는 자리로 남습니다. Web은 그 행의 루트에도 `tabindex="-1"`을 붙이고 Flutter의 행 포커스 노드는 늘 있습니다. 그래서 이미 행에 있던 포커스는 행이 비활성이 되어도 그대로입니다.
- **트랩**: 없습니다. 포커스는 행 안과 밖을 자유롭게 오갑니다.

### 알려진 제약

- 밀기는 눈에 보이지 않는 조작입니다. 마우스 사용자는 발견하기 어려우므로 같은 동작의 눈에 보이는 경로를 함께 두는 편이 좋습니다.
- `Escape`는 키보드 포커스가 행 안에 있을 때만 닿습니다. 밀어서 연 행에 포커스가 없으면 `Escape`로 닫을 수 없습니다. 이때는 행을 탭하거나 되밀어 닫고, `SwipeActionScope` 안이라면 다른 행을 밀어도 닫힙니다.
- 닫힌 행의 액션은 폭 0으로 잘린 채 포커스를 받는 노드이기 때문에, 방향키로 포커스를 옮기는 환경(데스크톱 · TV의 Flutter)에서는 방향키 탐색도 거기에 닿습니다. 닿는 순간 그 행이 열려 포커스가 보이지 않는 자리에 머물지는 않지만, 목록을 아래로 훑으면 행이 하나씩 열릴 수 있습니다(`SwipeActionScope` 안에서는 앞 행이 닫힙니다). 브라우저에서는 방향키가 포커스를 옮기지 않습니다.
- 특정 행을 열고 닫는 프로그램 API가 없고, 스크롤이나 행 밖 탭으로는 열린 행이 닫히지 않습니다. 코드로 할 수 있는 것은 `SwipeActionScope`에서 지금 열려 있는 행을 닫는 것([한 번에 한 행만 열기](#한-번에-한-행만-열기))입니다.
- Web은 누른 뒤에 첫 액션이 비활성(`CoreSwipeAction.enabled: false`)으로 바뀌어도, 전체 스와이프 거리까지 당겨 놓으면 그 액션을 실행합니다. Flutter는 놓는 순간 다시 확인해 실행하지 않습니다.
- 액션 버튼의 크기는 기본 밀도에서 48 × 48이라 최소 터치 타겟(24 × 24)보다 큽니다.
- 라벨을 그리는 행이 액션 칸(기본 밀도에서 약 69)보다 낮으면 두 플랫폼 모두 칸이 위아래로 잘립니다. 행이 버튼 높이(기본 밀도 48) 이상이면 `showLabels: false`로 아이콘만 그리고, 그보다 낮으면 여백이나 최소 높이를 둡니다([행 높이](#행-높이)).

동작 줄이기 · 고대비 · 색 강제 모드 · 시맨틱 역할 · 최소 터치 타겟처럼 모든 컴포넌트에 걸치는 항목은 [접근성](/accessibility) 페이지에서 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

두 플랫폼이 함께 갖는 생성자 파라미터는 이름과 기본값이 같습니다. 차이는 같은 판단을 각 플랫폼이 어떻게 입력받고 그리는가에 있습니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 드래그 인식 | 프레임워크의 제스처 경쟁이 인식합니다. 다투는 제스처가 있으면 터치 슬롭(터치 기본 18, 마우스 1)을 넘어야 시작하고, 없으면 누르는 즉시 인식합니다. | 포인터 이벤트를 Core의 제스처 판단(`CoreSwipeGesture`)에 넘깁니다. 18 넘게 움직이고 세로 이동에 밀리지 않을 때 시작합니다. `touch-action: pan-y`로 세로 팬은 브라우저에 맡기고, 드래그가 시작된 뒤에야 포인터를 붙잡습니다. 주 포인터의 주 버튼만 받으며, 밀고 있는 동안 두 번째 손가락은 끼어들지 않습니다. |
| 놓는 속도 | 프레임워크가 잰 속도 | Core의 속도 계산 |
| 놓은 뒤 움직임 | 놓는 속도를 이어받는 임계 감쇠 스프링 | `CoreEasing.enter` 곡선의 CSS 전환 |
| 밀려난 행 | 상자 밖으로 나간 부분도 그립니다([밀려난 행의 경계](#밀려난-행의-경계)). | 상자에서 가로로 잘립니다. |
| 스크린 리더에 닿는 방식 | 행의 맞춤 시맨틱 액션. 발판의 버튼은 위젯 트리에 늘 있지만 그 쪽이 열려 드러날 때만 시맨틱 트리에 들어옵니다. | 발판이 DOM에 늘 있는 실제 `<button>`과 `aria-label` |
| 포커스 순서 · `Escape` | `FocusTraversalOrder`가 순서를 정하고, 행의 포커스 노드가 `Escape`를 받고 포커스를 돌려받습니다. | DOM 순서가 곧 순서입니다. `keydown`을 루트에서 받고, 루트의 `tabindex="-1"`이 포커스를 돌려받습니다. 밀 수 없는 행의 루트에도 붙습니다. |
| 닫힌 행의 포커스 반환 | 포커스가 발판 안에 있으면, 닫으라는 요청을 받는 순간과 닫힌 채 멈추는 순간에 행의 포커스 노드에 포커스를 요청합니다. | 행이 열림에서 닫힘으로 바뀔 때(놓은 결과 · 탭 · 다른 행의 이동) 포커스가 발판 안에 있었는지 보고, 지금 하던 일이 끝난 뒤 포커스가 비었거나 아직 발판에 있으면 루트로 옮깁니다. 페이지는 스크롤하지 않습니다(`preventScroll`). |
| 발판 너비 | 밀도와 크기 배율을 적용한 숫자로 계산합니다. | 누를 때나 포커스로 열 때 DOM에서 잽니다. 간격이 CSS 변수라 밀도에 따라 움직이기 때문입니다. |
| 읽기 방향 | `Directionality`를 따릅니다. 방향이 바뀌면 열린 행이 바로 닫힙니다. | 누를 때나 포커스로 열 때 루트 요소의 계산된 `direction`을 읽습니다. |
| 텍스트 입력에서 시작한 눌림 | 따로 거르지 않고 제스처 경쟁이 가릅니다. | `input` · `textarea` · `select` · `contenteditable`에서 시작한 눌림은 캐럿 이동이라 스와이프로 보지 않습니다. |
| 누른 뒤 첫 액션이 비활성이 됨 | 전체 스와이프 거리에서 놓아도 실행하지 않습니다. | 전체 스와이프 거리에서 놓으면 실행합니다. |
| 드래그 직후의 클릭 · 액션의 이벤트 | 해당 없음 | 아래 설명 |
| 위젯 · 컴포넌트를 식별하거나 꾸미는 파라미터 | `key` | `key`에 더해 `id` · `classes` · `css` · `attributes` · `eventHandlers`와 `onClick` 같은 DOM 이벤트 핸들러(Web 전용). 루트 `<div>`로 전달합니다. `onChange` · `onInput`은 불리지 않습니다. |

Web에서 드래그를 놓을 때 브라우저가 보내는 클릭은 삼킵니다. 이 클릭은 `child`와 직접 넘긴 `onClick`에 닿지 않습니다.

액션 버튼에서 올라온 클릭과 키 입력도 `SwipeActions`에 넘긴 `onClick` · `onKeyDown` · `onKeyUp`으로 가지 않습니다. 이 핸들러들은 행 본문을 위한 것이기 때문입니다. 본문 안에 놓인 다른 `SwipeActions`의 액션도 같습니다. Flutter에서는 액션이 눌림을 가져가는 버튼이라 바깥 행의 `onTap`이 울리지 않습니다. 바깥 행 본문 안의 요소에 직접 건 핸들러는 본문 안의 어느 버튼 클릭이든 듣듯이 이것도 듣습니다. 이벤트를 아예 막으면 바깥 클릭으로 닫는 오버레이 같은 조상의 리스너에게서도 숨기게 되기 때문입니다.

<a id="props-parameters"></a>

## API

`W`는 Flutter에서는 `Widget`, Web에서는 Jaspr의 `Component`입니다. `W?`는 비워 둘 수 있는 슬롯입니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `W` | 필수 | 옆으로 밀리는 행 본문 |
| `leadingActions` | `List<CoreSwipeAction<W>>` | `const []` | 시작 쪽 가장자리의 액션. 행을 끝 쪽으로 밀면 드러납니다. 첫 항목이 가장 바깥입니다. |
| `trailingActions` | `List<CoreSwipeAction<W>>` | `const []` | 끝 쪽 가장자리의 액션. 행을 시작 쪽으로 밀면 드러납니다. 첫 항목이 가장 바깥입니다. |
| `allowsFullSwipe` | `bool` | `true` | 길게 밀면 그 쪽 첫 액션을 실행합니다. `false`이면 발판을 넘긴 당김에 저항이 걸리고, 놓아도 액션이 실행되지 않습니다. |
| `fullSwipeThreshold` | `double` | `0.65` | 첫 액션이 실행되는 당김 거리, 행 너비의 비율. 0보다 크고 1 이하여야 합니다(assert). |
| `showLabels` | `bool` | `true` | 버튼 아래에 라벨을 그릴지. `false`여도 라벨은 접근 가능한 이름으로 남습니다. |
| `enabled` | `bool?` | `null` | `null`이면 켜짐. `false`이면 밀리지 않고 늘 닫혀 있습니다. |
| `swipeActionsStyle` | `CoreSwipeActionsStyle?` | `null` | 겉모습을 바꾸는 값 묶음(아래 필드 표) |

### `CoreSwipeAction` 필드

액션 하나는 위젯이 아니라 데이터입니다. 그려지는 모양은 `Button`이 정합니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `label` | `String` | 필수 | 액션의 이름. 버튼 아래에 그려지고(`showLabels`), 어디서나 접근 가능한 이름입니다. |
| `onPressed` | `void Function()` | 필수 | 버튼을 누르거나, 전체 스와이프가 실행하거나, 보조 기술이 고를 때(Flutter는 행의 맞춤 시맨틱 액션) 호출합니다. 행은 닫힙니다. |
| `icon` | `W?` | `null` | 버튼 안의 글리프. 라벨은 버튼 안에 그려지지 않아, 비우면 빈 버튼이 됩니다. |
| `variant` | `CoreSwipeActionVariant` | `defaultVariant` | 액션의 의미. `defaultVariant`와 `destructive`가 있습니다. |
| `enabled` | `bool` | `true` | `false`이면 비활성 버튼으로 그려집니다. 첫 액션이면 그 쪽 전체 스와이프가 꺼지고, Flutter의 맞춤 시맨틱 액션에서 빠집니다. |

### `SwipeActionScope`

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `W` | 필수 | 범위를 함께 쓰는 하위 트리. 안의 `SwipeActions` 행끼리 한 번에 한 행만 열립니다. |

| 정적 메서드 | 돌려주는 값 | 설명 |
| --- | --- | --- |
| `SwipeActionScope.maybeOf(BuildContext context)` | `CoreSwipeExclusivity?` | 가장 가까운 범위의 상태. 위에 범위가 없으면 `null`입니다. |

### 웹 전용 파라미터

Web의 `SwipeActions`가 위 파라미터에 더해 받는 값입니다.

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `id` | `String?` | 루트 `<div>`의 HTML `id` |
| `classes` | `String?` | 루트에 더하는 CSS 클래스 |
| `css` | `Styles?` | 루트에 더하는 인라인 스타일 |
| `attributes` | `Map<String, String>?` | 루트에 더하는 HTML 속성 |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | 루트에 거는 DOM 이벤트 핸들러 |
| `onClick` | `UiMouseEventHandler?` | 행 본문의 클릭. `onMouseEnter` · `onMouseLeave`도 같은 타입으로 받습니다. |
| `onKeyDown` | `UiKeyboardEventHandler?` | 행 본문의 키 누름. `onKeyUp`도 같은 타입으로 받습니다. |
| `onChange` · `onInput` | `UiInputEventHandler?` | 인자는 받지만 지금 코드에서는 불리지 않습니다. `change` · `input` 이벤트는 `eventHandlers`로 받습니다. |

### 그 밖의 멤버

| 이름 | 설명 |
| --- | --- |
| `withStyle(CoreSwipeActionsStyle patch)` | `swipeActionsStyle`에 `patch`를 합친 사본을 돌려줍니다. 겹치는 필드는 `patch`가 이깁니다. |
| `copyWith({child, enabled, …})` | 바꾼 값으로 사본을 만듭니다. 비운 값은 지금 값을 그대로 씁니다. |

### 테마

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `CoreComponentTheme.swipeActions` | `CoreSwipeActionsTheme?` | 앱 전체 기본값. `style: CoreSwipeActionsStyle?` 하나를 가집니다. |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreSwipeActionsStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `actionWidth` | `double?` | The width of one action cell (logical px). `null` → [defaultActionWidth]. |
| `actionSpacing` | `double?` | The space between neighbouring cells (logical px). `null` → [defaultActionSpacing]. |
| `platterInset` | `double?` | The space between a platter end and the cell next to it (logical px). `null` → [defaultPlatterInset]. |
| `platterColor` | `CoreColor?` | The platter's fill. `null` → [defaultPlatterColor]. |
| `labelGapStyle` | `CoreGapStyle?` | The space between a cell's button and its label. `null` → [defaultLabelGapStyle]. |
| `labelStyle` | `CoreTextStyle?` | The label's type and colour. `null` → [defaultLabelStyle]. |
| `fullSwipeScale` | `double?` | The first action's scale during a full-swipe pull, as a factor. `null` → [defaultFullSwipeScale]. |
| `actionButtonStyle` | `CoreButtonStyle?` | Look of the action buttons, passed to each `Button` as is. |

<!-- STYLE_TABLE:END -->

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="2">
<Card title="Basic" href="/components/basic" more="Basic 보기">

행 본문으로 가장 흔히 넣는 슬롯 레이아웃입니다.

</Card>
<Card title="Button" href="/components/button" more="Button 보기">

액션을 그리는 버튼입니다. 액션의 모양은 이 컴포넌트의 테마를 따릅니다.

</Card>
<Card title="Listing" href="/components/listing" more="Listing 보기">

행을 쌓는 목록 컨테이너입니다.

</Card>
<Card title="Gap" href="/components/gap" more="Gap 보기">

행 사이에 간격을 둡니다.

</Card>
</Cards>

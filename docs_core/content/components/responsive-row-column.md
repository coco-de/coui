---
title: ResponsiveRowColumn
description: 화면 너비가 정한 구간 이상이면 자식을 가로로, 그보다 좁으면 세로로 놓는 레이아웃
category: layout
platforms: [flutter, web]
related: [breakpoint, responsive-container, responsive-grid]
tags: [layout, responsive, breakpoint, row, column, flex]
template: v2
source: layout/responsive_row_column
---

# ResponsiveRowColumn

<a id="live-preview"></a>
<a id="기본-사용법"></a>

## 플레이그라운드

`switchAt` · 간격 · 교차축 정렬을 바꿔 보고, 만들어진 코드를 복사하세요. 미리보기 아래 글은 고른 `switchAt`의 전환 기준입니다.

<Playground component="responsive-row-column" />

`ResponsiveRowColumn`은 `children`을 한 방향으로 늘어놓는 레이아웃입니다. 화면 너비가 `switchAt` 구간 이상이면 `Row`처럼 가로로, 그보다 좁으면 `Column`처럼 세로로 놓습니다. 방향을 직접 정하는 속성은 없습니다. `responsive_framework`의 `ResponsiveRowColumn`에 대응하는 CoUI 컴포넌트이고, Flutter와 Jaspr Web이 같은 이름을 씁니다.

```dart
ResponsiveRowColumn(
  responsiveRowColumnStyle: const CoreResponsiveRowColumnStyle(
    spacing: CoreSpace.space12,
  ),
  children: [
    Card(child: Text('조회수 1,204')),
    Card(child: Text('좋아요 86')),
    Card(child: Text('댓글 12')),
  ],
)
```

위 코드는 두 플랫폼에서 같습니다. 플레이그라운드 코드의 `viewsCard` 같은 이름은 화면의 위젯(Web은 컴포넌트)이 들어갈 자리입니다.

<Note>

Jaspr Web과 Flutter 미리보기의 방향은 서로 다를 수 있습니다. 각자 자기가 놓인 화면의 너비를 읽기 때문입니다. Jaspr Web 미리보기는 브라우저 창의 너비를, 문서 사이트의 Flutter 미리보기는 페이지에 끼운 Flutter 화면의 너비를 봅니다. 실제 Flutter 앱에서는 보통 앱 창의 너비입니다. `tablet`이나 `desktop`을 고른 채 브라우저(또는 에뮬레이터) 창의 폭을 그 구간의 경계(`tablet`은 768, `desktop`은 1024) 위아래로 바꾸면, Jaspr Web 미리보기의 방향이 바뀝니다.

</Note>

<a id="동작"></a>
<a id="동작-스펙-behavior"></a>

## 방향 전환

화면 너비를 세 구간(`CoreBreakpointTier`)으로 나누고, 지금 구간이 `switchAt` 이상이면 가로, 그보다 아래면 세로입니다. 너비 단위는 Flutter에서는 논리 픽셀, Web에서는 CSS 픽셀입니다.

| 화면 너비 | 구간 | `switchAt: mobile` | `switchAt: tablet`(기본값) | `switchAt: desktop` |
| --- | --- | --- | --- | --- |
| 768 미만 | `mobile` | 가로 | 세로 | 세로 |
| 768 이상 1024 미만 | `tablet` | 가로 | 가로 | 세로 |
| 1024 이상 | `desktop` | 가로 | 가로 | 가로 |

<Preview demo="responsive-row-column/directions" />

<Note>

위 그림은 두 방향을 나눠 보여 주는 것이라 창 너비를 바꿔도 달라지지 않습니다. 너비에 따른 전환은 [플레이그라운드](#플레이그라운드)에서 확인하세요.

</Note>

<a id="switchat-tier-임계값-override"></a>

### 전환 구간 바꾸기

`switchAt`은 가로로 놓기 시작하는 구간입니다. `mobile`이면 모든 너비에서 가로이고, `desktop`이면 1024 이상에서만 가로입니다.

```dart
ResponsiveRowColumn(
  switchAt: CoreBreakpointTier.desktop, // 1024 이상에서만 가로
  children: [viewsCard, likesCard, commentsCard],
)
```

- 비우면 `CoreResponsiveRowColumnContract.defaultSwitchAt`, 곧 `CoreBreakpointTier.tablet`입니다.
- 겉모습이 아니라 배치 방식을 정하는 값이라 `CoreResponsiveRowColumnStyle`과 테마에는 없고, 위젯에 직접 넘깁니다.
- 구간의 경계(768 · 1024)는 이 컴포넌트에서 바꿀 수 없습니다. `boundaries`를 받지 않고 기본 경계인 `CoreBreakpointContract.defaultBoundaries`를 씁니다.

### 어느 너비를 보는가

- 담고 있는 부모의 폭이 아니라 화면 너비를 봅니다. 넓은 화면의 좁은 패널 안에 두어도, 화면의 구간이 `switchAt` 이상이면 가로입니다.
- 지금 구간은 [Breakpoint](/components/breakpoint)의 `context.breakpointTier`와 같은 판정(`resolveBreakpoint`)으로 구하고, `CoreBreakpointTierOrder.isAtLeast`로 `switchAt`과 비교합니다. 이 컴포넌트만의 경계는 없고, `LayoutBuilder`로 부모 폭을 재지도 않습니다.
- Flutter는 `MediaQuery.widthOf(context)`, 곧 가장 가까운 `MediaQuery`의 너비를 읽습니다. 그 너비가 바뀌면 다시 빌드합니다.
- Jaspr Web은 CSS 미디어 쿼리로 방향을 바꾸지 않습니다. 그릴 때 `window.innerWidth`를 읽어 방향을 고르고, 창의 `resize` 이벤트가 오면 다시 그립니다.
- Jaspr Web의 서버 렌더에는 창이 없어 너비를 0으로 봅니다. 그래서 서버가 만든 HTML은 `switchAt: mobile`이 아니면 세로입니다. `@client` 컴포넌트 안처럼 브라우저에서 실행되는 자리에 두어야 창 너비를 따라갑니다. 서버에서만 그리면 창이 넓어도 세로로 남습니다.

### 방향이 바뀔 때

- 자식은 `children`의 순서 그대로입니다. 순서를 뒤집지 않습니다.
- 방향만 바꾸고 바깥 요소는 그대로 씁니다. Flutter는 같은 `Flex`, Web은 같은 `<div>`라서, 방향이 바뀌었다는 이유로 자식을 새로 만들지 않습니다.
- 방향 전환에는 모션이 없습니다.

<a id="사용-시기"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

한 줄의 자식을 화면 너비에 따라 가로나 세로로 바꿀 때 씁니다.

### 이럴 때 씁니다

- 카드 · 통계 · 폼 필드 묶음을 넓은 화면에서는 가로로, 좁은 화면에서는 세로로 쌓고 싶을 때
- `responsive_framework`의 `ResponsiveRowColumn`을 CoUI 컴포넌트로 바꿀 때
- `context.breakpointTier`처럼 `CoreBreakpointTier`의 세 구간(mobile · tablet · desktop)으로 나누는 다른 코드와 같은 기준을 쓰고 싶을 때

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 열 수를 정하거나, 한 칸이 여러 열 · 행을 차지하는 배치가 필요할 때 | [ResponsiveGrid](/components/responsive-grid) |
| 콘텐츠의 최대 폭만 제한할 때 | [ResponsiveContainer](/components/responsive-container) |
| 담고 있는 부모의 폭에 따라 자식을 통째로 다른 것으로 바꿀 때 | [MediaQuery](/components/media-query)(`MediaQueryVisibility`). 화면이 아니라 담는 폭을 봅니다. |
| 방향이 아닌 것도 화면 구간에 따라 직접 나눠야 할 때 | [Breakpoint](/components/breakpoint) |

<a id="do"></a>
<a id="dont"></a>

### 권장과 금지

<Cards columns="2">
<Card tone="do" eyebrow="이렇게 하세요">

간격은 `spacing`으로 둡니다. 가로일 때는 가로 간격, 세로일 때는 세로 간격이 되므로 방향이 바뀌어도 다시 계산하지 않습니다.

```dart
ResponsiveRowColumn(
  responsiveRowColumnStyle: const CoreResponsiveRowColumnStyle(
    spacing: CoreSpace.space12,
  ),
  children: [viewsCard, likesCard],
)
```

</Card>
<Card tone="dont" eyebrow="이렇게 하지 마세요">

간격을 두려고 자식 사이에 `Gap`을 끼우지 않습니다. `spacing`(기본 8)이 `Gap`의 앞뒤에도 들어가, `Gap`의 길이에 더해집니다.

```dart
ResponsiveRowColumn(
  children: [
    viewsCard,
    const Gap.space12(),
    likesCard,
  ],
)
```

</Card>
<Card tone="do" eyebrow="이렇게 하세요">

정렬은 "지금의 주축과 교차축"으로 생각하고, 가로와 세로 두 모습을 모두 확인합니다. `center`는 두 방향에서 모두 가운데입니다.

```dart
const CoreResponsiveRowColumnStyle(
  crossAxisAlignment: CoreCrossAxisAlignment.center,
)
```

</Card>
<Card tone="dont" eyebrow="이렇게 하지 마세요">

정렬 값이 화면의 한 방향을 늘 가리킨다고 기대하지 않습니다. 교차축 `center`는 가로일 때는 위아래 가운데, 세로일 때는 좌우 가운데입니다.

```dart
// 늘 "위에 맞춤"이 아닙니다. 세로가 되면 시작 쪽(보통 왼쪽) 맞춤입니다.
const CoreResponsiveRowColumnStyle(
  crossAxisAlignment: CoreCrossAxisAlignment.start,
)
```

</Card>
</Cards>

## 배치

### 방향을 따라가는 정렬

두 정렬 필드는 화면의 방향이 아니라 지금의 축을 따릅니다.

| 필드 | 가로일 때 | 세로일 때 |
| --- | --- | --- |
| `mainAxisAlignment` | 좌우 배치 | 위아래 배치 |
| `crossAxisAlignment` | 위아래 맞춤 | 좌우 맞춤 |

아래 두 그림은 같은 `crossAxisAlignment: CoreCrossAxisAlignment.end`입니다. 가로에서는 아래쪽에, 세로에서는 오른쪽에 맞습니다(왼쪽에서 오른쪽으로 읽는 화면).

<Preview demo="responsive-row-column/cross-axis" />

### 주축 정렬

`mainAxisAlignment`는 `start`(기본값) · `end` · `center` · `spaceBetween` · `spaceAround` · `spaceEvenly` 가운데 하나입니다. 주축에 남는 공간이 있어야 차이가 보입니다.

<Preview demo="responsive-row-column/main-axis" />

| 방향 | 남는 공간 |
| --- | --- |
| 가로 | 두 플랫폼 모두 루트가 부모의 폭을 채웁니다. 그 안의 남는 폭을 나눕니다. |
| 세로(Flutter) | 부모의 최대 높이가 정해져 있으면 그 높이를 모두 차지하고 그 안에서 정렬합니다. 세로 스크롤 안처럼 정해져 있지 않으면 보통 자식 높이만큼이라 정렬이 보이지 않습니다. `mainAxisSize`를 받는 속성은 없습니다. |
| 세로(Jaspr Web) | 루트에 높이를 정하지 않아 보통 자식 높이만큼입니다. `css`나 부모의 배치가 루트에 높이를 줘야 정렬이 보입니다. |

### 늘이기

`crossAxisAlignment`를 `stretch`로 두면 자식을 교차축으로 늘입니다.

| 방향 | 동작 |
| --- | --- |
| 세로 | 자식의 폭을 늘입니다. Web은 이때 루트에도 `w-full`을 붙입니다. |
| 가로(Flutter) | 부모가 허락하는 최대 높이까지 자식을 늘입니다. 세로 스크롤 안처럼 높이가 정해지지 않은 곳에서는 레이아웃 오류가 납니다. 가장 높은 자식에 맞추려면 `IntrinsicHeight`로 감쌉니다. |
| 가로(Jaspr Web) | 줄의 높이까지 늘입니다. 높이를 따로 정하지 않으면 보통 가장 높은 자식의 높이입니다. |

<Note>

`Card`를 늘일 때는 두 플랫폼이 다릅니다. 세로의 `stretch`에서 Flutter의 `Card`는 폭이 늘어나지만, Web의 `Card`는 기본 크기가 내용 폭(`w-fit`)이라 늘어나지 않습니다. Web에서도 늘이려면 `cardStyle: CoreCardStyle(sizing: CoreCardSizing.expand)`를 줍니다. 이 값은 가로일 때도 Web `Card`에 `w-full`을 붙여 카드의 폭이 달라집니다.

</Note>

### 가로일 때 자식의 폭

가로 배치는 두 플랫폼 모두 줄을 바꾸지 않습니다.

- Flutter는 자식의 크기를 잴 때 폭을 제한하지 않고, 자식을 줄이지도 않습니다. 자식 폭의 합이 부모보다 넓으면 overflow 오류가 납니다. 긴 글을 담은 자식은 `ConstrainedBox`로 최대 폭을 정하거나, `switchAt`을 높여 더 넓은 화면에서만 가로로 둡니다.
- Jaspr Web의 자식은 CSS 기본값(`flex-shrink: 1`)에 따라 줄어들 수 있어 글이 줄을 바꿉니다. 자식이 더 줄지 못하면 부모 밖으로 넘칠 수 있습니다.
- Flutter의 `Expanded` · `Flexible` 자식은 가로에서 남는 폭을 나눠 갖습니다. 하지만 세로로 바뀌었을 때 부모 높이가 정해지지 않은 곳(세로 스크롤 안)이면 레이아웃 오류가 납니다. 폭이 같은 열이 필요하면 [ResponsiveGrid](/components/responsive-grid)를 쓰세요.

## 테마와 스타일

겉모습은 `responsiveRowColumnStyle`(`CoreResponsiveRowColumnStyle`) 하나로 정합니다. 필드는 간격과 두 정렬뿐이고, 색 · 테두리 · 안쪽 여백은 없습니다.

| 필드 | 비웠을 때 |
| --- | --- |
| `spacing` | `CoreSpace.space8` |
| `mainAxisAlignment` | `CoreMainAxisAlignment.start` |
| `crossAxisAlignment` | `CoreCrossAxisAlignment.center` |

`spacing`은 이웃한 자식 사이마다 같은 크기로 들어갑니다. 앱의 밀도(`CoUIApp(density:)` · `CoUIWeb(density:)`)가 `compact`나 `spacious`면 `CoreSpace` 단계의 간격은 4px 격자에서 한 칸씩 움직입니다. 4 이하는 움직이지 않습니다. 단계 밖의 숫자를 다루는 방식은 [플랫폼 차이](#플랫폼-차이)를 보세요.

### 값이 정해지는 순서

뒤로 갈수록 우선합니다. 필드마다 따로 합치므로, 비운 필드는 앞의 값을 그대로 씁니다.

```text
CoreResponsiveRowColumnStyle.defaultSpacing … defaultCrossAxisAlignment  // 디자인 시스템 기본값
  → CoreComponentTheme.responsiveRowColumn.style                          // 앱 전체
  → responsiveRowColumnStyle                                              // 인스턴스
```

앱 전체의 기본값은 테마에 둡니다.

```dart
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: const CoreComponentTheme(
    responsiveRowColumn: CoreResponsiveRowColumnTheme(
      style: CoreResponsiveRowColumnStyle(spacing: CoreSpace.space16),
    ),
  ),
)
```

### 빠른 덮어쓰기

`withStyle`은 넘긴 값을 `responsiveRowColumnStyle`에 합친 새 `ResponsiveRowColumn`을 돌려줍니다. 겹치는 필드는 뒤에 붙인 값이 이기고, `switchAt`은 그대로입니다. 값마다 따로 있는 짧은 체인 getter는 없습니다.

<Preview component="responsive-row-column" example="chain" />

```dart
ResponsiveRowColumn(
  children: [viewsCard, likesCard, commentsCard],
).withStyle(
  const CoreResponsiveRowColumnStyle(
    spacing: CoreSpace.space24,
    mainAxisAlignment: CoreMainAxisAlignment.center,
    crossAxisAlignment: CoreCrossAxisAlignment.start,
  ),
)
```

위 예제는 `switchAt`을 비워 두었습니다. 문서 사이트의 Web 그림은 서버에서 그린 세로 배치입니다. `mainAxisAlignment: center`가 자식을 좌우 가운데에 모으는 모습은 가로일 때 볼 수 있습니다.

<a id="접근성-accessibility"></a>

## 접근성

`ResponsiveRowColumn`은 자식을 어느 방향으로 놓을지만 바꾸는 레이아웃 래퍼입니다. 동작 줄이기 · 고대비처럼 컴포넌트를 가로지르는 설정은 [전역 접근성 축](/accessibility)에서 다룹니다.

### 역할

없음. 두 플랫폼 모두 역할을 붙이지 않습니다.

| 플랫폼 | 그리는 것 |
| --- | --- |
| Flutter | `Flex` 하나를 돌려줍니다. `Semantics`를 쓰지 않습니다. |
| Jaspr Web | `<div>` 하나이고 `role` · `aria-*`를 스스로 붙이지 않습니다. 넘긴 `attributes`는 그 `<div>`에 그대로 붙습니다. |

묶음이 하나의 그룹으로 읽혀야 하면 그룹과 이름을 직접 붙입니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
Semantics(
  container: true,
  explicitChildNodes: true,
  label: '게시물 통계',
  child: ResponsiveRowColumn(
    children: [viewsCard, likesCard, commentsCard],
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
ResponsiveRowColumn(
  attributes: const {'role': 'group', 'aria-label': '게시물 통계'},
  children: [viewsCard, likesCard, commentsCard],
)
```

  </TabItem>
</Tabs>

### 키보드

없음. 처리하는 키가 없습니다. Web 생성자에는 `onKeyDown` 같은 전용 파라미터가 없으므로, 키 처리가 필요하면 `eventHandlers`로 직접 넣습니다.

### 스크린 리더

컴포넌트가 따로 읽히게 하는 이름이나 글자는 없고, 읽히는 것은 자식의 내용입니다. 방향이 바뀌어도 자식의 순서는 `children` 그대로입니다. 방향이 바뀌었다고 알리는 영역(live region)은 없습니다.

### 포커스 관리

없음. 스스로 포커스를 받지 않습니다. Flutter에는 `Focus` · `FocusNode`가 없고 Web은 `tabindex`를 붙이지 않아 Tab 정지점이 생기지 않습니다. 자식의 포커스 동작은 바꾸지 않고, 포커스를 옮기거나 가두지 않습니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| 공통 | 배치만 바꿉니다. 자식의 논리적 순서를 바꾸지 않고, 자식을 보조 기술에 하나의 그룹으로 묶지도 않습니다. 보이는 순서와 읽는 순서가 달라야 하면 직접 맞춰야 합니다. |
| 공통 | 방향은 화면 너비로만 정합니다. 글자 크기 설정은 판정에 들어가지 않으므로, 글자를 키워 자식이 넓어져도 같은 너비에서는 방향이 같습니다. |
| Flutter | `attributes`처럼 의미 정보를 넘기는 파라미터가 없습니다. 바깥에서 `Semantics`로 감싸야 합니다. |
| Flutter | `crossAxisAlignment: CoreCrossAxisAlignment.baseline`은 쓸 수 없습니다. 안의 `Flex`에 `textBaseline`을 넘기지 않아 오류가 납니다. |
| Jaspr Web | 서버에서만 그리면 `switchAt: mobile`이 아닌 한 창이 넓어도 세로입니다([방향 전환](#방향-전환)). |

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

`children` · `switchAt` · `responsiveRowColumnStyle`의 이름과 기본값, 구간의 경계는 두 플랫폼이 같습니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 그리는 방식 | `Flex`의 `direction` · `spacing` · 정렬 | `<div>` 하나. flex 방향 · 정렬 클래스와 인라인 CSS `gap` |
| 읽는 너비 | 가장 가까운 `MediaQuery`의 너비 | `window.innerWidth` |
| 폭이 바뀔 때 | `MediaQuery` 의존성으로 다시 빌드 | 창의 `resize` 이벤트를 듣고 다시 그림 |
| 서버 렌더 | — | 너비를 0으로 봅니다. `switchAt: mobile`이 아니면 세로이고, 브라우저에서 실행되면 창 너비로 다시 정합니다. |
| 간격 단위 | 논리 픽셀. 밀도를 적용한 뒤 테마의 크기 배율(`scaling`)을 곱합니다. | CSS 길이. `CoreSpace` 단계는 `--coui-space-*` 변수, 그 밖의 숫자는 `rem` 값 |
| 단계 밖 숫자와 밀도 | 4보다 크고 간격 격자의 범위 안이면 `compact` · `spacious`에서 다음 칸으로 옮겨집니다. | 숫자 그대로입니다. 밀도가 닿지 않습니다. |
| 세로일 때 주축 길이 | 부모의 최대 높이가 정해져 있으면 모두 차지 | 높이를 정하지 않음 |
| 세로일 때 루트 폭 | 부모가 폭을 강제하지 않으면 가장 넓은 자식의 폭. `stretch`면 부모의 최대 폭 | `stretch`일 때만 `w-full`. 그 밖에는 폭을 정하지 않아 부모의 배치를 따릅니다. |
| 가로에서 폭이 모자랄 때 | overflow 오류 | 자식이 줄어들 수 있고, 더 줄지 못하면 넘칠 수 있음 |
| 가로의 `stretch` | 부모의 최대 높이까지. 높이가 정해지지 않으면 오류 | 줄의 높이까지 |
| `CoreCrossAxisAlignment.baseline` | 오류 | `items-baseline` |
| 의미 정보 넣기 | 바깥에서 `Semantics`로 감쌉니다. | 루트에 `attributes`를 넘깁니다. |
| 웹 전용 속성 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers`(루트 `<div>`에 붙습니다) |

<a id="props"></a>
<a id="props-parameters"></a>

## API

`W`는 Flutter의 `Widget`, Jaspr Web의 `Component`입니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `children` | `List<W>` | 필수 | 늘어놓을 자식 |
| `switchAt` | `CoreBreakpointTier?` | `null`(`CoreBreakpointTier.tablet`) | 이 구간 이상에서 가로, 미만에서 세로 |
| `responsiveRowColumnStyle` | `CoreResponsiveRowColumnStyle?` | `null` | 이 인스턴스의 간격과 정렬 |

두 플랫폼 모두 `key`를 받습니다. Jaspr Web은 루트 `<div>`에 붙는 `id` · `classes` · `css` · `attributes` · `eventHandlers`도 받습니다.

### 그 밖의 멤버

| 이름 | 설명 |
| --- | --- |
| `withStyle(CoreResponsiveRowColumnStyle patch)` | `responsiveRowColumnStyle`에 `patch`를 합친 사본을 돌려줍니다. 겹치는 필드는 `patch`가 이깁니다. `key`와 `switchAt`은 그대로이고, Jaspr Web은 웹 전용 속성도 그대로입니다. |

### 테마

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `CoreComponentTheme.responsiveRowColumn` | `CoreResponsiveRowColumnTheme?` | 앱 전체 기본값. `style`(`CoreResponsiveRowColumnStyle?`) 하나를 가집니다. `switchAt`은 테마로 정할 수 없습니다. |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreResponsiveRowColumnStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `spacing` | `double?` | Evenly-distributed spacing between children (logical px at 1.0 scaling). This is N-sibling spacing — it flows through the platform-native `Row`/`Column`/`Flex.spacing` API (Flutter) or a `gap-*` utility (Web), not a 1-off `CoreGapStyle` slot (`resolver/scaling-and-gap.md`). |
| `mainAxisAlignment` | `CoreMainAxisAlignment?` | Main-axis alignment — see the class doc for the direction-relative meaning. |
| `crossAxisAlignment` | `CoreCrossAxisAlignment?` | Cross-axis alignment — see the class doc for the direction-relative meaning. |

<!-- STYLE_TABLE:END -->

<Note>

표의 설명과 달리, Web은 `gap-*` 클래스가 아니라 루트 `<div>`의 인라인 `gap` 스타일로 간격을 줍니다. 표가 말하는 "direction-relative"는 같은 정렬 값이 지금의 방향을 따라간다는 뜻입니다([배치](#배치)). `crossAxisAlignment`의 `baseline`은 Flutter에서 쓸 수 없습니다.

</Note>

## 관련 컴포넌트

<Cards columns="3">
<Card demo="responsive-row-column/related-breakpoint" title="Breakpoint">

화면 구간을 값으로 읽습니다. 이 컴포넌트가 방향을 정할 때와 같은 기본 경계를 씁니다. [Breakpoint 문서](/components/breakpoint)

</Card>
<Card demo="responsive-row-column/related-responsive-grid" title="ResponsiveGrid">

행과 열이 있는 격자 배치에 씁니다. 담는 폭에 따라 열 수를 바꿀 수 있습니다. [ResponsiveGrid 문서](/components/responsive-grid)

</Card>
<Card demo="responsive-row-column/related-responsive-container" title="ResponsiveContainer">

콘텐츠 하나의 최대 폭을 제한하는 래퍼입니다. [ResponsiveContainer 문서](/components/responsive-container)

</Card>
</Cards>

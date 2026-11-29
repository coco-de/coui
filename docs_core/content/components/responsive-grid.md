---
title: ResponsiveGrid
description: 자식을 같은 너비의 열에 차례로 놓는 그리드입니다. 그리드의 폭에 따라 열 수가 바뀌고, GridItem으로 한 셀이 여러 열이나 행을 차지합니다.
category: layout
platforms: [flutter, web]
related: [responsive-container, basic]
tags: [grid, layout, responsive, cross-platform]
template: v2
source: layout/responsive_grid
---

# ResponsiveGrid

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

열 수, 간격, 반응형, 첫 셀의 `colSpan`을 바꿔 보며 그리드를 확인하고, 만들어진 코드를 복사하세요. 코드의 `cell`은 셀 하나를 만드는 함수입니다. 셀의 폭을 채우는 방법이 플랫폼마다 달라 두 코드가 다릅니다([셀 채우기](#셀-채우기)).

<Playground component="responsive-grid" />

- 미리보기의 그리드는 폭이 320 이하인 부모 안에 있습니다.
- '열 수 고정'은 `responsive: false`입니다. 끄면 기본값인 `true`가 되고, 이 폭에서는 `columns`와 상관없이 1열이 됩니다.
- '첫 칸 colSpan 2'는 첫 셀을 `GridItem(colSpan: 2)`로 감쌉니다. 이것을 켠 채 '열 수 고정'을 끄면 두 플랫폼의 그림이 달라집니다([열 수보다 큰 colSpan](#열-수보다-큰-colspan)).

아래 기본 사용법은 두 플랫폼의 코드가 같습니다. `responsive`를 적지 않았으므로, 이 그리드는 폭에 따라 1열, 2열, 3열이 됩니다.

```dart
ResponsiveGrid(
  columns: 3,
  cellSpacing: CoreSpace.space16,
  children: [
    for (var i = 1; i <= 6; i++)
      Card(child: Text('항목 $i')).contentPadding(.all(CoreSpace.space16)),
  ],
)
```

`ResponsiveGrid`는 `children`을 너비가 같은 `columns`개의 열에 차례로 놓습니다. `cellSpacing`은 열 사이와 행 사이에 똑같이 적용되며, 가로와 세로를 따로 정하는 속성은 없습니다. 여러 칸을 차지할 셀은 `GridItem`으로 감쌉니다.

## 구조

`ResponsiveGrid`는 스스로 배경, 테두리, 안쪽 여백을 그리지 않습니다. 셀의 겉모습은 자식이 정합니다.

<Anatomy demo="responsive-grid/anatomy">
<AnatomyItem part="container" name="Container">

부모의 폭을 채우고 너비가 같은 열을 만듭니다. 열 사이와 행 사이는 `cellSpacing`만큼 띄웁니다. 행의 높이는 내용에서 나옵니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=cell]" side="right" name="cell">

`children`의 항목 하나입니다. `GridItem`으로 감싸지 않으면 1열 × 1행을 차지합니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=grid-item]" side="top" name="GridItem">

`colSpan`열 × `rowSpan`행을 차지하게 하는 래퍼입니다. 스스로 그리는 겉모습은 없습니다.

</AnatomyItem>
</Anatomy>

열 하나의 너비는 `(그리드 폭 − cellSpacing × (열 수 − 1)) ÷ 열 수`입니다. 내용이 길어도 열의 너비는 서로 같게 유지됩니다.

## 열 수와 반응형

`responsive`(기본값 `true`)이면 그리드에 주어진 폭에 따라 열 수가 바뀝니다. 창이나 화면의 폭이 아니라 부모가 그리드에 준 폭을 봅니다. 그래서 넓은 화면이라도 좁은 패널에 둔 그리드는 좁은 폭의 열 수를 씁니다. `responsive: false`이면 어느 폭에서나 `columns`를 그대로 씁니다.

<Preview demo="responsive-grid/responsive" />

위의 세 그리드는 모두 `columns: 3`이고, 폭이 320 이하인 부모 안에 있습니다.

### 반응형 breakpoint 기본값

| Breakpoint | 그리드에 주어진 폭 | 기본 열 수 |
| --- | --- | --- |
| `xs` | 640 미만 | 1 |
| `sm` | 640 이상 | 1 |
| `md` | 768 이상 | 2 |
| `lg` | 1024 이상 | `columns` |
| `xl` | 1280 이상 | `columns` |
| `xxl` | 1536 이상 | `columns` |

`xs` · `sm`의 1열과 `md`의 2열은 `columns`와 상관없이 정해진 값입니다. 그래서 `columns: 1`로 두어도 폭이 768 이상 1024 미만이면 2열이 됩니다. 어느 폭에서나 한 열이어야 하면 `responsive: false`를 함께 적습니다.

Flutter는 이 경계를 논리 픽셀로 비교합니다. Web은 경계를 16으로 나눈 `rem` 값으로 씁니다. 그래서 Web에서는 브라우저의 기본 글자 크기를 바꾸면 경계도 함께 움직입니다.

### 반응형 커스터마이징

`breakpoints`에 맵을 주면 기본 매핑 대신 그 맵을 씁니다. 반응형인 동안의 열 수는 이 맵에서 나옵니다.

```dart
ResponsiveGrid(
  columns: 6,
  breakpoints: const {
    CoreBreakpoint.xs: 1,
    CoreBreakpoint.sm: 2,
    CoreBreakpoint.md: 3,
    CoreBreakpoint.lg: 4,
    CoreBreakpoint.xl: 5,
    CoreBreakpoint.xxl: 6,
  },
  children: cells,
)
```

- 그리드의 폭이 닿은 항목 가운데 가장 큰 breakpoint의 값을 씁니다. 맵에 없는 breakpoint에서는 그보다 작은 항목의 값이 이어집니다.
- 기본 매핑과 합치지 않습니다. `{CoreBreakpoint.xs: 1, CoreBreakpoint.lg: 4}`는 폭이 1024 미만이면 1열, 그 이상이면 4열입니다.
- `responsive: false`이면 `breakpoints`를 읽지 않습니다.

<Note>

`xs` 항목을 꼭 넣으세요. 폭이 맵의 가장 작은 항목보다 좁으면 두 플랫폼의 열 수가 다릅니다. 예를 들어 `{CoreBreakpoint.md: 2, CoreBreakpoint.lg: 4}`인 그리드의 폭이 320이면, Flutter는 `columns`의 값(`columns`를 비우면 `responsiveGridStyle`이나 테마의 값, 모두 없으면 12)을 쓰고 Web은 가장 작은 항목의 값인 2를 씁니다.

</Note>

<a id="colrow-span"></a>

## 여러 칸 차지하기

자식을 `GridItem`으로 감싸면 `colSpan`열 × `rowSpan`행을 차지합니다. 둘 다 비우면 1입니다. 아래 그림의 번호는 `children`의 순서입니다.

<Preview demo="responsive-grid/span" />

```dart
ResponsiveGrid(
  columns: 3,
  cellSpacing: CoreSpace.space8,
  responsive: false,
  children: [
    GridItem(colSpan: 2, child: first),
    second,
    GridItem(rowSpan: 2, child: third), // third는 두 행을 채우는 높이를 직접 가집니다
    fourth,
    fifth,
    sixth,
    seventh,
  ],
)
```

`colSpan: 2`인 셀의 너비는 열 두 개와 그 사이 간격 하나를 더한 값입니다.

### rowSpan의 높이

`rowSpan`은 여러 행의 자리를 잡을 뿐, 안의 내용을 늘리지 않습니다. 걸친 자리를 채우려면 자식에 `걸친 행 높이의 합 + 간격 × (rowSpan − 1)`만큼의 높이를 직접 줍니다. 위 그림의 3번 칸은 한 칸 높이 40의 두 배에 간격 하나를 더한 높이입니다. Flutter의 실제 간격은 `theme.geometry.space(cellSpacing) * theme.scaling`입니다.

자식이 걸친 자리보다 클 때의 결과는 플랫폼마다 다릅니다([Flutter의 rowSpan 높이](#flutter의-rowspan-높이)).

### GridItem을 놓는 곳

`GridItem`은 `children`의 항목으로 바로 넣습니다. Flutter에서 `Padding`처럼 따로 배치를 하는 위젯으로 감싸면 개발 모드에서 `ParentDataWidget` 오류가 납니다. Web에서 다른 요소로 감싸면 span 스타일이 grid의 직계 자식에 놓이지 않아 적용되지 않습니다. 여백 같은 꾸밈은 `GridItem`의 `child` 안에 둡니다.

### 열 수보다 큰 colSpan

Flutter는 `colSpan`을 지금 열 수로 줄입니다. Web은 `grid-column: span N`을 그대로 쓰므로, 선언한 열 밖에 열이 더 생겨 배치가 달라집니다. `rowSpan`에는 상한이 없습니다.

<a id="동작-스펙-behavior"></a>

## 배치 순서

### 배치 알고리즘

셀은 `children` 순서대로 한 행을 옆으로 채운 다음 아래 행으로 갑니다. span 때문에 빈칸이 생길 때는 다음 셀의 자리를 찾는 방법이 플랫폼마다 다릅니다.

| 플랫폼 | 자리를 찾는 방법 | 남은 빈칸 |
| --- | --- | --- |
| Flutter | 셀마다 첫 행의 첫 열부터 훑어, `colSpan × rowSpan`이 모두 비어 있는 첫 자리에 놓습니다. | 뒤의 셀이 앞의 빈칸에 들어갈 수 있습니다. |
| Jaspr Web | CSS Grid의 기본 자동 배치(`grid-auto-flow: row`)입니다. 앞 셀을 놓은 자리에서 뒤로만 찾습니다. | 지나간 빈칸은 비워 둡니다. |

`columns: 3`에 A(`colSpan: 2`), B(`colSpan: 2`), C를 차례로 놓으면 다음과 같습니다.

```text
Flutter     Jaspr Web
A A C       A A ·
B B ·       B B C
```

차례로 놓는 동안 빈칸이 한 번도 생기지 않으면 두 플랫폼의 자리가 같습니다. Web에서도 빈칸을 채우려면 `css`로 `grid-auto-flow: row dense`를 더합니다. 이렇게 하면 화면에 보이는 순서가 DOM 순서와 달라질 수 있습니다([스크린 리더](#스크린-리더)).

<Code language="dart" title="Jaspr Web — 빈칸 채우기">
ResponsiveGrid(
  columns: 3,
  responsive: false,
  css: const Styles(raw: {'grid-auto-flow': 'row dense'}),
  children: cells,
)
</Code>

행의 높이는 보통 그 행에서 한 행만 차지하는 셀 가운데 가장 큰 것이 정합니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

열 수를 직접 정하고, 필요하면 셀마다 span을 주는 반응형 배치에 씁니다.

- 대시보드처럼 여러 행과 열에 카드나 모듈을 놓을 때
- 그리드에 주어진 폭에 따라 열 수가 달라져야 할 때
- `Wrap`이나 flex보다 열 수를 분명하게 정하고 싶을 때

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 콘텐츠 하나의 최대 폭을 제한하고 가운데에 놓을 때 | [ResponsiveContainer](/components/responsive-container) |
| 한 묶음을 화면 폭 구간에 따라 가로와 세로로 바꿀 때 | [ResponsiveRowColumn](/components/responsive-row-column) |
| 한 줄에 놓기만 할 때 | Flutter의 `Row`, Web의 flex |
| 셀의 너비가 내용에 따라 달라야 할 때 | Flutter의 `Wrap`, Web의 `flex-wrap` |
| 행과 열에 뜻이 있거나, 행 · 열을 고정해야 하는(`frozenCells`) 데이터 표를 만들 때 | [Table](/components/table) |
| 폭을 breakpoint 단계에 맞추고, 남는 폭을 좌우 패딩으로 계산해야 할 때 | [StageContainer](/components/stage-container) |
| 사용자가 영역의 비율을 직접 조절해야 할 때 | [Resizable](/components/resizable) |
| 항목이 많아 보이는 것만 만들어야 할 때 | Flutter의 `GridView.builder`처럼 필요한 항목만 만드는 목록. `ResponsiveGrid`는 `children`을 모두 만듭니다. |

<a id="do"></a>
<a id="dont"></a>

### span이 있으면 열 수 확인하기

`colSpan`이 있는 레이아웃을 breakpoint마다 열 수가 바뀌게 두면, 좁은 폭에서 `colSpan`이 실제 열 수를 넘을 수 있습니다. 배치가 span의 관계에 기댄다면 `responsive: false`로 열 수를 고정하는 편이 안전합니다.

<Split>

<Code language="dart" title="이렇게 하세요">
// 4열로 고정해, colSpan이 늘 열 수 이하입니다.
ResponsiveGrid(
  columns: 4,
  responsive: false,
  children: [
    GridItem(colSpan: 2, child: wide),
    second,
    third,
  ],
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 폭이 좁아지면 열은 2개, 1개로 줄지만 colSpan은 4로 남습니다.
ResponsiveGrid(
  columns: 4,
  responsive: true,
  children: [
    GridItem(colSpan: 4, child: wide),
    second,
    third,
  ],
)
</Code>

</Split>

오른쪽 코드는 폭이 좁아져 열이 줄면 Flutter와 Web의 결과가 갈립니다([열 수보다 큰 colSpan](#열-수보다-큰-colspan)).

## 배치

두 플랫폼 모두 그리드는 부모의 폭을 채우고, 높이는 보통 내용에서 나옵니다.

### 셀 채우기

셀 안에서 자식이 차지하는 크기는 플랫폼마다 다릅니다.

| 플랫폼 | 자식의 크기 |
| --- | --- |
| Flutter | 폭은 셀 너비가 상한이고 높이에는 제한이 없습니다. 그리드는 자식을 늘리지 않으며, 자식은 이 한도 안에서 스스로 정한 크기로 그려집니다. |
| Jaspr Web | CSS Grid의 기본값에 따라, 폭과 높이를 정하지 않은 직계 자식은 셀의 폭과 행의 높이까지 늘어납니다. 기본 `Card`처럼 스스로 폭을 내용에 맞추는 자식은 그 폭을 지킵니다. |

두 플랫폼에서 셀의 폭을 똑같이 채우려면 다음처럼 적습니다. `child`에 `Text` 하나만 넣은 Flutter `Card`는 `sizing: CoreCardSizing.expand`만으로는 셀을 채우지 않습니다. 그리드가 폭의 상한만 주기 때문입니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
ResponsiveGrid(
  columns: 3,
  responsive: false,
  children: [
    for (final label in labels)
      SizedBox(
        width: double.infinity,
        child: Card(variant: CoreCardVariant.outlined, child: Text(label)),
      ),
  ],
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
ResponsiveGrid(
  columns: 3,
  responsive: false,
  children: [
    for (final label in labels)
      Card(
        variant: CoreCardVariant.outlined,
        cardStyle: const CoreCardStyle(sizing: CoreCardSizing.expand),
        child: Text(label),
      ),
  ],
)
```

  </TabItem>
</Tabs>

같은 행의 셀 높이를 두 플랫폼에서 맞추려면 자식에 높이를 직접 정합니다. Flutter의 셀은 높이에 제한이 없으므로, `ListView` 같은 스크롤 영역이나 `Expanded`를 쓰는 `Column`도 높이를 정해서 넣습니다. Web의 `GridItem`은 자신이 셀 크기로 늘어나도 그 안의 `child`를 세로로 늘리지 않습니다.

### 부모의 폭과 높이

| 부모의 조건 | 결과와 해결 방법 |
| --- | --- |
| Flutter: 폭에 한도가 없는 부모(`Row`에서 `Expanded` · `Flexible` 없이 둔 자식, 가로 스크롤) | 그리드의 폭이 0이 됩니다. `Expanded`로 감싸거나 부모의 폭을 정합니다. |
| Flutter: 그리드보다 낮은 부모 | 그리드는 스스로 스크롤하지 않고, 넘치는 셀을 자르거나 오버플로 줄무늬로 알리지도 않습니다. 길어질 수 있으면 `SingleChildScrollView` 같은 스크롤 영역에 둡니다. |
| Flutter: 자식의 내용 크기를 묻는 부모(`IntrinsicWidth` · `IntrinsicHeight`) | 그리드가 `LayoutBuilder`를 써서 개발 모드에서 레이아웃 오류가 납니다. 기본 `Card`도 부모가 폭을 고정하지 않으면 `IntrinsicWidth`를 씁니다. 그리드를 담는 `Card`에는 `sizing: CoreCardSizing.expand`를 줍니다. |
| Jaspr Web: 내용만큼만 넓어지는 부모(`w-fit`, 인라인 블록, 폭을 정하지 않은 flex 항목 등) | `responsive`인 그리드의 바깥 래퍼는 내용으로 폭을 만들지 않아, 폭이 0이 되거나 1열에 머물 수 있습니다. 부모의 폭을 정합니다. |
| Jaspr Web: 그리드보다 높은 가로 flex 부모 | `responsive: false`인 그리드는 `align-self: stretch`라서 부모의 높이까지 늘어나고, 행도 남는 높이만큼 늘어납니다. 내용 높이를 지키려면 그리드를 `div`로 한 번 감쌉니다. |

Web에서 `responsive`인 그리드는 바깥 래퍼 `div`의 폭을 보고 열 수를 정합니다. `css`와 `classes`는 안쪽 grid에 붙으므로, 열 수의 기준이 되는 폭을 바꾸려면 부모의 폭을 정합니다.

### 그리드 안의 그리드

Web에서는 `responsive` 그리드 안에 `responsive: false`인 그리드를 넣으면, 안쪽 그리드가 자기 `columns` 대신 바깥 그리드의 현재 열 수를 따릅니다. 안쪽 열 수를 CSS 변수로 물려받기 때문입니다. Flutter는 두 그리드가 각자의 열 수를 씁니다.

두 플랫폼에서 안쪽 열 수를 고정하려면, 안쪽 그리드를 반응형(`responsive`의 기본값 `true`)으로 두고 `xs` 하나만 적은 `breakpoints`를 줍니다. 이때는 안쪽 그리드도 반응형이므로 위의 [부모의 폭과 높이](#부모의-폭과-높이)가 그대로 적용됩니다.

```dart
ResponsiveGrid(
  breakpoints: const {CoreBreakpoint.xs: 3}, // 어느 폭에서나 3열
  children: cells,
)
```

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

그리드에는 색, 테두리, 여백 설정이 없습니다. `CoreResponsiveGridStyle`이 담는 값은 `columns`, `cellSpacing`, `responsive`, `breakpoints` 네 가지이며, 생성자의 같은 이름 파라미터와 뜻이 같습니다.

<Split>

<Code language="dart" title="그리드 하나">
ResponsiveGrid(
  responsiveGridStyle: const CoreResponsiveGridStyle(
    columns: 4,
    cellSpacing: CoreSpace.space24,
  ),
  children: cells,
)
</Code>

<Code language="dart" title="앱 전체 기본값">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: const CoreComponentTheme(
    responsiveGrid: CoreResponsiveGridTheme(
      style: CoreResponsiveGridStyle(cellSpacing: CoreSpace.space12),
    ),
  ),
)
</Code>

</Split>

이렇게 만든 `ThemeData`는 Flutter에서는 `CoUIApp`의 `theme`에, Web에서는 `CoUIWeb`의 `theme`에 넘깁니다.

### 값이 정해지는 순서

필드마다 따로 정해지며, 뒤로 갈수록 우선합니다.

```text
CoreResponsiveGridStyle.defaultColumns · defaultCellSpacing · defaultResponsive  // 디자인 시스템 기본값
  → CoreComponentTheme.responsiveGrid.style           // 앱 전체
  → responsiveGridStyle                               // 그리드 하나
  → columns · cellSpacing · responsive · breakpoints  // 생성자의 낱개 파라미터
```

`breakpoints`를 어디에도 적지 않으면, 위 순서로 정해진 `columns`로 기본 매핑을 만듭니다. `breakpoints`는 항목끼리 합치지 않고 맵 전체가 바뀝니다.

### 간격에 적용되는 값

| 플랫폼 | `cellSpacing`을 그리는 값 |
| --- | --- |
| Flutter | 테마의 밀도를 적용한 뒤 크기 배율을 곱합니다. 밀도가 `compact`나 `spacious`면 4보다 큰 값이 4px 격자를 따라 옮겨질 수 있습니다. |
| Jaspr Web | `CoreSpace` 단계의 값이면 `--coui-space-*` CSS 변수를 쓰고, 그 밖의 값은 숫자 그대로 `rem`으로 바꿉니다. |

### 빠른 덮어쓰기

`withStyle`은 `responsiveGridStyle`에 값을 덧붙인 사본을 돌려줍니다. 여러 번 부르면 겹치는 필드는 뒤의 값이 이깁니다.

```dart
ResponsiveGrid(children: cells).withStyle(
  const CoreResponsiveGridStyle(
    columns: 2,
    cellSpacing: CoreSpace.space24,
    responsive: false,
  ),
)
```

생성자의 낱개 파라미터는 `withStyle`로 넣은 값보다 우선합니다. 예를 들어 `columns: 3`을 적은 그리드는 `withStyle`로 `columns: 2`를 더해도 3입니다.

<a id="접근성-accessibility"></a>

## 접근성

### 역할

없음. `ResponsiveGrid`와 `GridItem`은 두 플랫폼 모두 배치만 맡고 역할을 더하지 않습니다. 자식이 가진 의미는 그대로 전달됩니다.

| 플랫폼 | 그리는 것 |
| --- | --- |
| Flutter | `Semantics`를 붙이지 않습니다. `ResponsiveGrid`는 `LayoutBuilder` 안에서 자식 여럿을 배치하는 렌더 객체 하나를 만들고, `GridItem`은 렌더 객체를 더하지 않고 span 값만 전달합니다. |
| Jaspr Web | `ResponsiveGrid`는 grid 스타일을 가진 `div`를 그리고 스스로 `role`이나 `aria-*`를 붙이지 않습니다. `GridItem`도 `div`로 자식을 한 겹 감싸며 span 스타일만 더합니다. `responsive`면 `@container` 규칙을 담은 `<style>` 요소와 바깥 래퍼 `div`가 더해지는데, `<style>`은 접근성 트리에 나타나지 않고 래퍼에도 역할이 없습니다. |

### 키보드

없음. 두 플랫폼 모두 그리드가 처리하는 키가 없고, 화살표 키로 셀 사이를 옮기는 동작도 없습니다. 그리드는 포커스를 받지 않으므로 `Tab`은 자식이 만든 정지점 사이만 이동합니다.

### 스크린 리더

그리드라고 안내하지 않습니다. 두 플랫폼 어느 쪽도 `grid`나 `table` 역할, 행과 열의 위치를 알려 주지 않습니다. 보조 기술에는 자식들이 평평하게 나열됩니다.

| 플랫폼 | 읽는 순서 |
| --- | --- |
| Jaspr Web | DOM 순서, 곧 `children` 순서입니다. CSS Grid는 화면의 위치만 정하고 DOM의 순서를 바꾸지 않습니다. 그래서 `responsive`로 열 수가 4, 2, 1로 바뀌어도 읽는 순서는 같습니다. |
| Flutter | 그리드가 순서를 따로 정하지 않아 Flutter가 화면에 놓인 위치를 기준으로 정합니다. 여러 행을 차지한 셀이 있거나 뒤의 셀이 앞의 빈칸에 들어가면 `children` 순서와 다를 수 있습니다. |

### 포커스 관리

| 항목 | 동작 |
| --- | --- |
| 진입 | 오버레이가 아니므로 포커스를 옮기지 않습니다. |
| 이탈 | 해당 없습니다. |
| 트랩 | 없습니다. 두 플랫폼 모두 포커스를 가두지 않습니다. Flutter에는 `Focus`나 `FocusScope`가 없고 Web은 스스로 `tabindex`를 붙이지 않아, 그리드는 정지점이 아닙니다. |
| 이동 순서 | Web은 자식에 순서를 따로 정하지 않았다면 DOM 순서입니다. Flutter는 앱의 포커스 순회 정책이 정하며, `CoUIApp` 안의 기본 정책(`ReadingOrderTraversalPolicy`)은 화면의 위치를 따릅니다. |

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| 공통 | 표의 구조가 보조 기술에 전달되지 않습니다. 화면에는 행과 열로 보이지만 "3행 2열" 같은 위치도, `colSpan` · `rowSpan`으로 합쳐진 모양도 안내되지 않습니다. 데이터에 행과 열의 관계가 있으면 [Table](/components/table)을 쓰세요. |
| 공통 | 컨테이너에 역할이나 이름만 더하려면 Web은 `ResponsiveGrid(attributes: {...})`로 grid `div`에 속성을 붙입니다. Flutter의 `ResponsiveGrid`에는 `attributes`나 `Semantics`를 받는 파라미터가 없어 `Semantics`로 직접 감싸야 합니다. 어느 방법을 써도 셀의 행과 열 위치는 안내되지 않습니다. |
| Jaspr Web | `grid-auto-flow: row dense`를 더하면 화면에 보이는 순서와 읽는 순서, `Tab` 순서가 달라질 수 있습니다. 순서에 뜻이 있으면 쓰지 마세요. |
| Flutter | 글자를 키워 `rowSpan` 셀의 내용이 걸친 자리보다 커지면 아래 내용과 겹칠 수 있습니다([Flutter의 rowSpan 높이](#flutter의-rowspan-높이)). |

모든 컴포넌트에 공통으로 적용되는 축은 [전역 접근성 축](/accessibility)에 있습니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

클래스 이름(`ResponsiveGrid` · `GridItem`)과 레이아웃 파라미터, 테마(`CoreResponsiveGridTheme`)는 두 플랫폼이 같습니다. 그리는 방식과 일부 결과가 다릅니다.

### 렌더링

- **Flutter**: 자식 여럿을 배치하는 `MultiChildRenderObjectWidget`과 전용 렌더 객체 `RenderGrid`로 그립니다. 행마다 어느 열이 찼는지를 비트 값으로 기록해 span이 들어갈 자리를 찾습니다.
- **Jaspr Web**: CSS Grid(`display: grid`, `grid-template-columns: repeat(N, minmax(0, 1fr))`)로 그립니다. `responsive`면 `@container (min-width: ...)` 규칙으로 열 수를 바꿉니다. 열 수를 바꾸는 일은 브라우저의 CSS가 맡습니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 반응형의 기준 | `LayoutBuilder`가 알려 주는, 부모가 준 폭의 상한 | `@container`가 읽는 바깥 래퍼의 폭. 경계는 `rem` 값입니다. |
| span 전달 | `GridItem`이 span 값을 그리드의 렌더 객체에 전달합니다. | `GridItem`의 `div`에 `grid-column: span N` · `grid-row: span N`을 씁니다(2 이상일 때). |
| 열 수보다 큰 `colSpan` | 열 수로 줄입니다. | 그대로 써서 열이 더 생깁니다. |
| 빈칸 | 뒤의 셀이 앞의 빈칸에 들어갈 수 있습니다. | 지나간 빈칸은 비워 둡니다. |
| 자식의 크기 | 늘리지 않고 자기 크기로 그립니다. | 크기를 정하지 않은 직계 자식은 셀의 폭과 행의 높이까지 늘어납니다. |
| `rowSpan` 셀이 걸친 행보다 클 때 | 걸친 행 가운데 마지막 행을 늘립니다. 아래의 제약이 있습니다. | CSS Grid 규칙에 따라 행의 높이를 늘립니다. |
| 폭이 `breakpoints`의 가장 작은 항목보다 좁을 때 | `columns`의 값 | 가장 작은 항목의 값 |
| `cellSpacing` | 밀도와 크기 배율을 적용합니다. | `CoreSpace` 단계는 CSS 변수, 그 밖은 `rem` |
| 오른쪽에서 왼쪽으로 쓰는 방향 | `Directionality`를 읽지 않아 항상 왼쪽 열부터 놓습니다. | CSS의 `direction`을 따라, `rtl`이면 오른쪽 열부터 놓습니다. |
| 열 수의 상한 | 63. 넘기면 개발 모드에서 단언(assert) 오류가 납니다. JavaScript로 컴파일한 Flutter 웹은 비트 연산이 32비트라, 열이 32개를 넘으면 찬 칸을 계산하는 부분이 어긋날 수 있습니다. | 따로 검사하지 않습니다. |
| 그리드 밖의 `GridItem` | 오류가 납니다. | 보통의 `div`로 남습니다. |
| 그리드 안의 그리드 | 각자의 열 수를 씁니다. | `responsive` 그리드 안의 `responsive: false` 그리드는 바깥의 열 수를 따릅니다([그리드 안의 그리드](#그리드-안의-그리드)). |
| 웹 전용 파라미터 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers`. `classes` · `css` · `attributes` · `eventHandlers`는 grid `div`에 붙으며, `responsive`일 때는 안쪽 `div`입니다. |
| `GridItem.copyWith` | 없습니다. | 있습니다. |

### Flutter의 rowSpan 높이

Flutter에서 `rowSpan` 셀의 높이가 걸친 자리(행 높이의 합과 사이 간격)보다 크면, 그리드가 행을 늘려도 그 셀에 마련하는 높이가 셀보다 최대 `간격 × (rowSpan − 1)`만큼 모자랄 수 있습니다. 그만큼 아래 행과의 간격이 줄거나 셀이 겹치고, 셀이 마지막 행까지 걸쳐 있으면 그리드 아래로 삐져나올 수 있습니다. 셀의 높이를 걸친 자리 이하로 두면 생기지 않습니다.

<a id="레거시-vs-통일-비교-migration-notes"></a>

### 이전 이름 `Grid`

이전 버전의 Web CoUI를 쓰는 코드에는 이 컴포넌트가 `Grid`라는 이름이었을 수 있습니다. Web도 Flutter와 같은 `ResponsiveGrid`로 이름을 바꿔, 반응형이라는 성격이 이름에 드러납니다. 파라미터는 같으므로 `Grid(...)`를 `ResponsiveGrid(...)`로 클래스 이름만 바꾸면 됩니다.

<a id="props-parameters"></a>

## API

`W`는 셀 콘텐츠의 타입으로, Flutter에서는 `Widget`, Web에서는 `Component`입니다. `colSpan`과 `rowSpan`의 단위는 칸 수이고, `cellSpacing`의 단위는 논리 픽셀입니다.

### ResponsiveGrid

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `children` | `List<W>` | 필수 | 그리드의 셀. 목록 순서대로 놓습니다. |
| `columns` | `int?` | `12` | 열 수. 반응형 기본 매핑에서는 `lg` 이상의 열 수입니다. 비우면 `responsiveGridStyle`, 테마, `12` 순으로 찾습니다. 1 이상이어야 합니다. |
| `cellSpacing` | `double?` | `CoreSpace.space16` | 열 사이와 행 사이의 간격. 비우면 `responsiveGridStyle`, 테마, 기본값 순으로 찾습니다. 0 이상이어야 합니다. |
| `responsive` | `bool?` | `true` | 그리드의 폭에 따라 열 수를 바꿀지 정합니다. 비우면 `responsiveGridStyle`, 테마, 기본값 순으로 찾습니다. |
| `breakpoints` | `Map<CoreBreakpoint, int>?` | 기본 매핑 | breakpoint별 열 수. 비우면 `responsiveGridStyle`, 테마, [기본 매핑](#반응형-breakpoint-기본값) 순으로 찾습니다. |
| `responsiveGridStyle` | `CoreResponsiveGridStyle?` | `null` | `columns` · `cellSpacing` · `responsive` · `breakpoints`를 한 묶음으로 이 그리드에 줍니다. 테마보다 우선하고, 낱개 파라미터가 있으면 그 값이 이깁니다. |

`columns`와 `cellSpacing`의 범위는 개발 모드의 단언(assert)으로 검사합니다. 두 플랫폼 모두 `key`를 받고, Web은 `id` · `classes` · `css` · `attributes` · `eventHandlers`도 받습니다. `css`는 인라인 스타일이며 그리드의 기본 스타일과 같은 속성을 적으면 우선합니다.

### GridItem

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `W` | 필수 | 셀의 내용 |
| `colSpan` | `int?` | `1` | 차지할 열 수. 1 이상이어야 합니다. |
| `rowSpan` | `int?` | `1` | 차지할 행 수. 1 이상이어야 합니다. |

`GridItem`도 `key`를 받고, Web은 `id` · `classes` · `css` · `attributes` · `eventHandlers`를 `GridItem`의 `div`에 붙입니다.

### 그 밖의 멤버

| 이름 | 설명 |
| --- | --- |
| `withStyle(CoreResponsiveGridStyle patch)` | `responsiveGridStyle`에 `patch`를 합친 `ResponsiveGrid` 사본을 돌려줍니다. 겹치는 필드는 `patch`가 이깁니다. |
| `copyWith(...)` | 넘긴 값만 바꾼 사본을 만듭니다. `ResponsiveGrid`는 두 플랫폼에 있고, `GridItem`은 Web에만 있습니다. |

### 테마와 기본값

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `CoreComponentTheme.responsiveGrid` | `CoreResponsiveGridTheme?` | 이 컴포넌트의 테마 자리 |
| `CoreResponsiveGridTheme.style` | `CoreResponsiveGridStyle?` | 앱 전체에 적용할 값 |
| `CoreResponsiveGridStyle.defaultColumns` | `int` | `12` |
| `CoreResponsiveGridStyle.defaultCellSpacing` | `double` | `CoreSpace.space16`(16) |
| `CoreResponsiveGridStyle.defaultResponsive` | `bool` | `true` |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreResponsiveGridStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `columns` | `int?` | Column count at the widest breakpoint override. `null` defers to [defaultColumns]. |
| `cellSpacing` | `double?` | Inter-cell spacing override applied uniformly between every column and every row (logical px). `null` defers to [defaultCellSpacing]. N-sibling distribution — `xxxSpacing` name per CLAUDE.md (the rendered value is fed straight to `RenderGrid` / CSS `gap`). |
| `responsive` | `bool?` | Whether responsive breakpoints are enabled override. `null` defers to [defaultResponsive]. |
| `breakpoints` | `Map<CoreBreakpoint, int>?` | Optional explicit breakpoint-to-column mapping override. `null` defers to the computed default curve (1 col below `md`, 2 cols below `lg`, full [columns] at `lg` and above). |

<!-- STYLE_TABLE:END -->

<Note>

위 표에서 `cellSpacing`의 값이 그대로 화면에 쓰인다는 설명은 지금 동작과 다릅니다. Flutter는 테마의 밀도와 크기 배율을 적용하고, Web은 CSS 변수나 `rem` 값으로 바꿔 씁니다([간격에 적용되는 값](#간격에-적용되는-값)). 표의 `null` 설명도 낱개 필드 하나의 뜻입니다. 실제로는 [값이 정해지는 순서](#값이-정해지는-순서)에 따라 앞 단계의 값을 먼저 찾습니다.

</Note>

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="responsive-grid/related-responsive-container" title="ResponsiveContainer" href="/components/responsive-container" more="ResponsiveContainer 보기">

콘텐츠 하나를 최대 폭 안에 두는 래퍼입니다.

</Card>
<Card demo="responsive-grid/related-responsive-row-column" title="ResponsiveRowColumn" href="/components/responsive-row-column" more="ResponsiveRowColumn 보기">

한 묶음을 화면 폭 구간에 따라 가로나 세로로 놓습니다.

</Card>
</Cards>

영역 하나를 `leading` · `title` · `content` 같은 슬롯으로 나눌 때는 [Basic](/components/basic)을 씁니다.

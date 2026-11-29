---
title: Stacks
description: 자식을 z 축으로 겹쳐 쌓는 레이아웃입니다. 좌표로 놓을 자식은 Position으로 감쌉니다.
category: layout
platforms: [flutter, web]
related: [group, resizable]
tags: [stack, layout, layer, z-stack, positioned]
template: v2
source: layout/stacks
---

# Stacks

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

`alignment`와 `clipBehavior`를 바꿔 보며 겹침을 확인하고, 만들어진 코드를 복사하세요. 크기를 정한 부모 안에서 세 자식을 겹칩니다. 맨 아래는 바탕(`Position.fill`), 그 위는 좌표를 정하지 않은 `콘텐츠`, 맨 위는 오른쪽 위 모서리 밖으로 8만큼 걸친 배지입니다.

<Playground component="stack-layout" />

`alignment`는 좌표를 정하지 않은 `콘텐츠`만 옮깁니다. 바탕과 배지는 `Position`이 정한 자리에 남습니다. 처음 값인 `hardEdge`는 스택 밖으로 나간 배지 부분을 잘라 내고, `none`은 그 부분까지 보여 줍니다. 코드의 `background` · `content`는 앱에서 정하는 위젯(웹은 컴포넌트)입니다.

`Stacks`는 자식을 적은 순서대로 겹쳐 그립니다. 위젯 클래스 이름은 두 플랫폼 모두 `Stacks`이고, 좌표로 놓는 자식은 `Position`입니다. `StackLayout`은 이 페이지를 가리키는 이름(주소 `/components/stack-layout`)일 뿐이고, 그런 클래스는 어느 플랫폼에도 없습니다.

```dart
// 좌표를 정하지 않은 background 위에 badge 를 얹습니다. 둘 다 앱에서 정하는 값입니다.
Stacks(
  children: [
    background,
    Position(
      top: CoreSpace.space8,
      right: CoreSpace.space8,
      child: badge,
    ),
  ],
)
```

두 플랫폼에서 이 코드의 모양은 같고, `children`의 타입만 `List<Widget>`과 `List<Component>`로 다릅니다. 다만 스택의 크기가 정해지는 방식이 다릅니다. 웹에서는 부모의 폭과 높이를 정해 두어야 합니다([스택의 크기](#스택의-크기)).

## 구조

<Anatomy demo="stack-layout/anatomy">
<AnatomyItem part="container" name="Stacks">

겹침의 기준이 되는 상자입니다. `Position`의 좌표는 이 상자의 가장자리에서 잽니다. 색 · 선 · 여백은 스스로 그리지 않습니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=fill]" side="right" name="fill">

`Position.fill`입니다. 네 가장자리와의 거리가 0인 층입니다. 첫 번째로 적어 맨 아래에 깔립니다. 그림의 면과 선은 이 층의 자식이 그린 것입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=aligned]" side="top" name="좌표 없는 자식">

`Position`으로 감싸지 않은 자식입니다. 놓이는 자리는 `alignment`가 정합니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=positioned]" side="top" name="Position">

좌표를 직접 정한 자식입니다. 마지막에 적어 맨 위에 그려집니다. 이 그림은 `clipBehavior: CoreClipBehavior.none`이라 모서리 밖으로 나간 부분도 보입니다.

</AnatomyItem>
</Anatomy>

<a id="동작-스펙-behavior"></a>

### 겹치는 순서와 맡는 일

- 자식은 `children`에 적은 순서대로 그려, 마지막 자식이 가장 위에 놓입니다.
- `Position` 자식은 스택 가장자리를 기준으로 한 좌표와 크기를 씁니다. 나머지 자식은 `alignment`가 자리를 정하고, `fit`이 크기를 맞추는 방식을 정합니다. 웹에서 `fit`이 바꾸는 것은 [fit](#fit)을 보세요.
- `Position.fill`은 네 가장자리 거리의 기본값이 0이고, 폭 · 높이 인자를 받지 않습니다.
- `Stacks`가 맡는 일은 겹침과 클리핑뿐입니다. 포커스 가두기, 모달처럼 아래 층을 막는 일, 선택 상태는 만들지 않습니다.

## 정렬

`alignment`는 `Position`이 아닌 자식을 놓을 자리입니다. 기본값은 `CoreAlignment.topStart`이고, 좌표를 정하지 않은 자식 모두에 같은 값이 적용됩니다. Flutter에서는 `Position`에서 위치를 비운 축도 이 값을 따릅니다([좌표](#좌표)).

<Preview demo="stack-layout/alignment" />

이름이 있는 값은 `topStart` · `topCenter` · `topEnd` · `centerStart` · `center` · `centerEnd` · `bottomStart` · `bottomCenter` · `bottomEnd` 아홉 개입니다. `CoreAlignment(x, y)`로 직접 만들 수도 있습니다. `x`는 -1(시작)부터 1(끝)까지, `y`는 -1(위)부터 1(아래)까지의 값입니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| `Start` · `End` | 읽는 방향을 따릅니다. 오른쪽에서 왼쪽으로 읽으면 `topStart`가 오른쪽 위입니다. | 읽는 방향과 상관없이 `Start`는 왼쪽, `End`는 오른쪽입니다. |
| -1 · 0 · 1이 아닌 값 | 값의 비율대로 놓입니다. | 부호만 읽습니다. 음수는 왼쪽(위), 0은 가운데, 양수는 오른쪽(아래)입니다. |
| `x`가 0인 정렬에서 자식의 폭 | 가운데 정렬이라서 쓸 수 있는 폭이 줄지는 않습니다. | 폭을 정하지 않은 자식이 쓸 수 있는 폭은 스택 폭의 절반입니다. 줄을 바꿀 수 있는 긴 글은 그 안에서 줄바꿈합니다. |

`textDirection`(`CoreTextDirection.ltr` · `CoreTextDirection.rtl`)은 두 플랫폼에서 닿는 범위가 다릅니다.

| 플랫폼 | `textDirection`이 하는 일 |
| --- | --- |
| Flutter | 이 스택의 `Start` · `End`가 왼쪽과 오른쪽 중 어디인지를 정합니다. 비우면 주변의 `Directionality`를 따릅니다. 자식의 글 방향은 바꾸지 않습니다. |
| Jaspr Web | 루트에 `dir="ltr"` 또는 `dir="rtl"` 속성을 붙입니다. 안에 있는 글과 가로 배치는 이 방향을 이어받지만, 정렬의 왼쪽 · 오른쪽은 바뀌지 않습니다. |

`Position`의 `left` · `right`는 두 플랫폼 모두 읽는 방향과 상관없는 실제 왼쪽 · 오른쪽입니다.

## 좌표

`Position`은 자식을 스택 가장자리에서 잰 거리와 크기로 놓습니다. 모든 값은 논리 px입니다. 웹은 값을 16으로 나눠 `rem`으로 씁니다.

<Preview demo="stack-layout/position" />

그림의 가운데 띠는 `left`와 `right`를 함께 정해 폭이 정해진 것입니다.

```dart
// first · band · last 는 앱에서 정하는 값입니다.
Stacks(
  children: [
    Position(
      top: CoreSpace.space8,
      left: CoreSpace.space8,
      child: first,
    ),
    Position(
      left: CoreSpace.space8,
      right: CoreSpace.space8,
      top: CoreSpace.space48,
      height: CoreSpace.space32,
      child: band,
    ),
    Position(
      right: CoreSpace.space8,
      bottom: CoreSpace.space8,
      child: last,
    ),
  ],
)
```

| 경우 | Flutter | Jaspr Web |
| --- | --- | --- |
| 마주 보는 두 값(`left`와 `right`, `top`과 `bottom`) | 그 축의 크기가 정해집니다. | 그 축의 크기가 정해집니다. |
| 정해진 크기가 자식에 닿는 방식 | 자식이 그 크기를 받습니다. | 크기는 `Position`의 `<div>`가 갖고, 자식은 자기 크기 규칙대로 그려집니다. 블록 요소는 폭이 따라 늘어나지만, 높이까지 채우려면 자식에 `height: 100%`를 둡니다. |
| 크기를 정하지 않은 축 | 자식에게 한계 없이 크기를 맡깁니다. 긴 `Text`는 줄바꿈 없이 스택 밖으로 나갈 수 있습니다. | 내용에 맞추되, 남은 폭 안에서 줄바꿈합니다. |
| 위치를 정하지 않은 축(예: `top`만 정했을 때의 가로) | `alignment`를 따릅니다. | `alignment`를 따르지 않고 시작 모서리 쪽에 놓습니다. 세로는 위, 가로는 글 방향의 시작 쪽입니다. |
| 값을 하나도 주지 않은 `Position` | 좌표를 정하지 않은 자식처럼 `alignment`와 `fit`을 따르고, 스택의 크기를 정할 때도 들어갑니다. | 시작 모서리에 놓이고 `alignment`를 따르지 않습니다. |
| 한 축에 세 값(`left` · `right` · `width` 또는 `top` · `bottom` · `height`) | 디버그 빌드에서 assert 오류가 납니다. | CSS 규칙에 따라 한 값이 무시됩니다. |

한 축에는 세 값을 함께 주지 않습니다. `child`는 반드시 적어야 하지만 `null`일 수 있습니다. `null`이면 Flutter는 빈 상자를, 웹은 빈 `<div>`를 그립니다.

### Position을 두는 곳

| 플랫폼 | 두는 곳 |
| --- | --- |
| Flutter | `Stacks` 아래에 둡니다. `StatelessWidget` · `StatefulWidget`으로 감싸도 좌표가 적용됩니다. `Padding`처럼 레이아웃을 직접 하는 위젯을 사이에 두거나, `Stacks`(또는 Flutter의 `Stack`) 밖에 두면 `Incorrect use of ParentDataWidget` 오류가 납니다. |
| Jaspr Web | `children`에 직접 넣습니다. `Stacks`는 `children`의 항목이 `Position`인지 타입으로 확인합니다. 다른 컴포넌트로 감싸 넣으면 좌표를 정하지 않은 자식으로 다뤄, 좌표의 기준이 스택이 아니라 그 자식을 감싼 래퍼가 됩니다. 감싼 컴포넌트가 `Position` 하나만 그리면 래퍼에는 크기가 없습니다. `Stacks` 밖에 두면 위치 기준이 되는 가장 가까운 조상을 기준으로 놓이는 absolute `<div>`입니다. |

### 전체를 채우기

`Position.fill`은 `top` · `right` · `bottom` · `left`의 기본값이 0인 생성자라, 그대로 쓰면 자식이 스택 전체를 덮습니다. Flutter의 `Positioned`가 가진 `fill` 생성자에 대응합니다. 네 값은 기본값이므로 필요한 값만 바꿀 수 있습니다. `width` · `height`는 받지 않습니다.

```dart
// backdrop · sheet 는 앱에서 정하는 값입니다.
Stacks(
  children: [
    Position.fill(child: backdrop),
    // 위쪽만 48 아래에서 시작합니다.
    Position.fill(top: CoreSpace.space48, child: sheet),
  ],
)
```

웹에서는 감싼 `<div>`가 스택을 채우므로, 자식이 높이까지 채우려면 `height: 100%`가 필요합니다.

### 카드 덱

층이 조금씩 어긋나 쌓인 카드 덱은 자식을 모두 `Position`으로 감싸고 `top: i * offset`처럼 층마다 좌표를 더해 만듭니다. 층의 간격을 자동으로 벌려 주는 파라미터는 없습니다.

<Preview demo="stack-layout/deck" />

그림의 층은 단순한 상자입니다. 아래 코드는 층에 `Card`를 씁니다. `labels`는 앱의 데이터입니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
SizedBox(
  width: CoreSpace.space160,
  height: CoreSpace.space160,
  child: Stacks(
    children: [
      for (var i = 0; i < labels.length; i++)
        Position(
          top: i * CoreSpace.space24,
          left: CoreSpace.space0,
          right: CoreSpace.space0,
          child: Card(
            cardStyle: const CoreCardStyle(
              sizing: CoreCardSizing.expand,
              padding: CoreEdgeInsets.symmetric(
                horizontal: CoreSpace.space12,
                vertical: CoreSpace.space4,
              ),
            ),
            child: Text(labels[i]),
          ),
        ),
    ],
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
div(
  styles: Styles(raw: {'width': '160px', 'height': '160px'}),
  [
    Stacks(
      children: [
        for (var i = 0; i < labels.length; i++)
          Position(
            top: i * CoreSpace.space24,
            left: CoreSpace.space0,
            right: CoreSpace.space0,
            child: Card(
              cardStyle: const CoreCardStyle(
                sizing: CoreCardSizing.expand,
                padding: CoreEdgeInsets.symmetric(
                  horizontal: CoreSpace.space12,
                  vertical: CoreSpace.space4,
                ),
              ),
              child: Text(labels[i]),
            ),
          ),
      ],
    ),
  ],
)
```

  </TabItem>
</Tabs>

## 스택의 크기

`Stacks`에는 `width` · `height` 파라미터가 없고, 크기가 정해지는 방식이 두 플랫폼에서 다릅니다. 두 곳에서 같은 크기를 원하면 부모의 폭과 높이를 정하세요.

| 경우 | Flutter | Jaspr Web |
| --- | --- | --- |
| 좌표를 정하지 않은 자식이 있을 때 | 그중 가장 큰 폭과 높이에 맞춥니다. 부모가 요구하는 최소 크기보다 작아지지는 않습니다. | 자식의 크기를 따르지 않습니다. 기본값에서는 루트 `<div>`에 `width: 100%` · `height: 100%`를 둡니다. |
| `Position` 자식만 있을 때 | 부모가 허락하는 가장 큰 크기가 됩니다. | 위와 같습니다. |
| 부모가 높이를 정해 주지 않을 때 | 좌표를 정하지 않은 자식이 있으면 그 높이를 따릅니다. `Position` 자식만 있는데 부모가 높이를 제한하지 않으면(`Column` 안, 세로 스크롤 안) 레이아웃 오류가 납니다. | 루트의 높이가 0이 됩니다. 기본값 `hardEdge`에서는 아무것도 보이지 않습니다. |

웹에서는 모든 자식이 absolute로 놓여 루트의 크기에 들어가지 않습니다. 내용에 맞춰 폭이 줄어드는 부모 안에서는 폭도 0이 될 수 있습니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
// backdrop · content 는 앱에서 정하는 값입니다.
SizedBox(
  width: CoreSpace.space240,
  height: CoreSpace.space160,
  child: Stacks(
    children: [
      Position.fill(child: backdrop),
      content,
    ],
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
// backdrop · content 는 앱에서 정하는 값입니다. backdrop 은 height: 100% 로 둡니다.
// 부모 대신 css 로 루트의 크기를 정할 수도 있습니다.
Stacks(
  css: Styles(raw: {'width': '240px', 'height': '160px'}),
  children: [
    Position.fill(child: backdrop),
    content,
  ],
)
```

  </TabItem>
</Tabs>

### fit

`fit`의 기본값은 `CoreStackFit.loose`입니다. 두 플랫폼에서 이 값이 바꾸는 것이 다릅니다.

| 값 | Flutter | Jaspr Web |
| --- | --- | --- |
| `loose` | 좌표를 정하지 않은 자식이 부모의 최대 크기 안에서 자기 크기를 정합니다. | 루트에 `width: 100%` · `height: 100%`를 둡니다. |
| `expand` | 좌표를 정하지 않은 자식이 부모의 최대 크기로 늘어납니다. 부모가 폭과 높이를 모두 제한해야 합니다. | `loose`와 결과가 같습니다. 좌표를 정하지 않은 자식은 늘어나지 않으므로, 채울 층은 `Position.fill`에 넣습니다. |
| `passthrough` | 부모의 크기 제약을 좌표를 정하지 않은 자식에 그대로 넘깁니다. | 루트에 폭과 높이를 두지 않습니다. 일반 블록 부모 안에서는 폭만 채우고 높이는 0입니다. 부모가 늘여 주지 않는 방향은 크기가 없습니다. |

## 클리핑

`clipBehavior`는 스택 밖으로 나간 부분을 자를지 정합니다. 기본값은 `CoreClipBehavior.hardEdge`입니다.

<Preview demo="stack-layout/clip" />

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 값 | 네 값이 Flutter의 같은 이름 `Clip` 값이 됩니다. | `none`은 `overflow: visible`이고, 나머지 셋은 모두 `overflow: hidden`입니다. |
| 자르는 때 | `Position` 자식의 상자가 스택 밖으로 나갔을 때 자릅니다. 모든 상자가 안에 있고 그림자만 밖으로 번지면 자르지 않습니다. | `none`이 아니면 그림자처럼 상자 밖에 칠하는 것까지, 밖으로 나간 부분은 늘 잘립니다. |
| `none`일 때 밖으로 나간 부분 누르기 | 보이더라도 스택 크기 밖에서는 누름을 받지 않습니다. | 보이는 부분에서 누름을 받을 수 있습니다. |

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

콘텐츠와 배지 · 스크림처럼 같은 영역에 겹칠 요소에 `Stacks`를 씁니다.

- 자식을 z 축으로 겹쳐야 할 때(배지, 오버레이, 카드 덱)
- 같은 생성자 파라미터로 두 플랫폼에서 겹침을 만들 때. 크기와 정렬은 [플랫폼 차이](#플랫폼-차이)를 함께 확인합니다.
- 자식의 좌표를 `Position`으로 직접 정하고 싶을 때

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 흐름 방향과 간격을 가진 배치 | [Frame](/components/frame) |
| 사용자가 pane 크기를 조절해야 하는 분할 영역 | [Resizable](/components/resizable) |
| 요소 하나의 모서리에 배지나 상태 점 하나를 얹기 | [Indicator](/components/indicator) |

<a id="do"></a>

### 좌표가 필요한 자식만 `Position`으로 감싸기

좌표가 필요한 자식만 `Position`으로 감싸고, 나머지는 `alignment`에 맡깁니다. 어느 자식이 좌표를 갖는지가 코드에 드러납니다. 웹에서 `alignment`가 다르게 동작하는 경우는 [정렬](#정렬)을 보세요.

<Code language="dart" title="이렇게 하세요">
Stacks(
  alignment: CoreAlignment.center,
  children: [
    background, // alignment 가 자리를 정합니다.
    Position(top: CoreSpace.space8, right: CoreSpace.space8, child: badge),
  ],
)
</Code>

<a id="dont"></a>

### 덮은 아래쪽을 그대로 두지 않기

`Stacks`는 가려진 층을 보조 기술에서 숨기거나 비활성으로 만들지 않습니다. 화면에서 완전히 덮인 폼도 Tab으로 닿고 스크린 리더가 읽습니다.

<Code language="dart" title="이렇게 하지 마세요">
// 화면은 덮었지만 interactiveForm 은 여전히 Tab 으로 닿고 읽힙니다.
Stacks(
  children: [
    interactiveForm,
    Position.fill(child: modalOverlay),
  ],
)
</Code>

아래쪽을 막아야 하면 직접 막습니다. Flutter는 아래 자식을 `ExcludeFocus`와 `ExcludeSemantics`로 감싸고, 웹은 아래 영역을 감싼 요소에 `inert` 속성을 둡니다.

### 전체를 채울 때는 `Position.fill`

네 값을 0으로 반복해 적는 대신 `Position.fill`을 쓰면, 스택 전체를 채우려는 뜻이 코드에 그대로 드러납니다. `Position.fill`은 `width` · `height`를 받지 않아 두 인자를 넘기면 컴파일되지 않습니다. 크기를 정해야 하면 `Position`에 `width`와 `height`를 넘깁니다.

<Split>

<Code language="dart" title="이렇게 하세요">
Position.fill(child: backdrop)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 같은 뜻을 0 네 개로 풀어 적었습니다.
Position(top: 0, right: 0, bottom: 0, left: 0, child: backdrop)
</Code>

</Split>

<a id="theming"></a>
<a id="스타일-시스템-style-system"></a>
<a id="테마-커스터마이징-theme-customization"></a>

## 테마와 스타일

`Stacks`는 색 · 선 · 여백을 그리지 않습니다. 모습은 자식이 그리고, 스택은 겹치는 방식을 정합니다. 인스턴스마다 넘기는 스타일 파라미터는 없고, `alignment` · `fit` · `clipBehavior` · `textDirection`을 위젯 파라미터로 직접 받습니다.

웹은 `classes`와 `css`로 루트 `<div>`에 CSS를 더할 수 있습니다. `css`는 컴포넌트가 정하는 `overflow` · `width` · `height` 뒤에 합쳐지므로, 같은 속성은 `css`의 값이 우선합니다.

### 테마 값은 반영되지 않습니다

`CoreComponentTheme`에는 `stacks` 자리(`CoreStacksTheme`)가 있고, 그 안의 `style`(`CoreStacksStyle`) 하나에 `alignment` · `fit` · `clipBehavior`를 담을 수 있습니다. `textDirection`은 테마에 없고 위젯 파라미터로만 받습니다.

<Note>

지금은 두 플랫폼 모두 이 테마 값이 `Stacks`를 바꾸지 않습니다. 생성자의 `alignment` · `fit` · `clipBehavior`에 기본값이 있어 위젯 값이 늘 채워지고, 위젯 값이 테마 값보다 우선하기 때문입니다. 값을 바꾸려면 위젯에 직접 넘기세요. 여러 곳에 같은 값이 필요하면 앱의 위젯이나 함수로 한 번 감쌉니다.

</Note>

<a id="접근성-accessibility"></a>

## 접근성

`Stacks`는 접근성 정보를 만들지 않는 순수 레이아웃 래퍼입니다. 보조 기술이 읽는 내용은 자식이 만든 것이고, 스택은 아무것도 보태지 않습니다.

### 역할

| 플랫폼 | 내용 |
| --- | --- |
| Flutter | `Stacks`는 프레임워크의 `Stack`을, `Position`은 `Positioned`를 만듭니다. `Semantics` 노드를 하나도 더하지 않습니다. |
| Jaspr Web | 루트는 평범한 `<div>`이고, `Position`이 아닌 자식은 래퍼 `<div>`로 한 번 더 감쌉니다. `role` · `aria-*` · `tabindex`를 붙이지 않습니다. `id` · `class` · `style`을 빼면 컴포넌트가 스스로 만드는 속성은 `textDirection`에서 온 `dir="ltr"` · `dir="rtl"` 하나이고, `textDirection`을 주면 `attributes`의 `dir`보다 우선합니다. 그 밖의 `attributes`는 넘긴 그대로 붙습니다. |

겹친 영역에 역할(`region` · `group` 등)이나 이름이 필요하면 직접 감싸서 붙입니다. 웹은 `attributes`로 루트에 붙일 수도 있습니다.

### 키보드

없음. 처리하는 키가 없고, 두 플랫폼 모두 키 처리 코드를 두지 않습니다. 웹의 `Stacks` · `Position` 생성자는 `onKeyDown` · `onKeyUp` 파라미터를 받지 않습니다. DOM 이벤트를 연결하려면 `eventHandlers`를 씁니다. 컴포넌트가 스스로 연결하는 이벤트는 없습니다.

### 스크린 리더

스택 자신은 읽히지 않습니다. 읽는 순서는 겹침의 위아래(z 순서)를 나타내지 않습니다.

| 플랫폼 | 읽는 순서 |
| --- | --- |
| Flutter | `Stacks`는 시맨틱 노드를 만들지 않습니다. 자식 노드의 읽는 순서는 프레임워크가 화면에 놓인 위치(위에서 아래, 같은 높이에서는 읽는 방향)를 바탕으로 정하므로 `children` 순서와 다를 수 있습니다. 순서가 뜻을 가지면 `Semantics`의 `sortKey`로 정합니다. |
| Jaspr Web | DOM 순서, 곧 `children` 순서입니다. 시각적 z 순서나 `alignment`로 정해지지 않습니다. 마지막 자식은 맨 위에 그려져도 마지막에 읽힙니다. |

### 포커스 관리

없음. 스택은 포커스를 받지 않습니다. `FocusNode`도 `tabindex`도 두지 않고, 포커스를 가두거나 되돌리거나 순서를 다시 정하지 않습니다. 자식은 각자 가진 포커스 가능 여부를 그대로 유지합니다. Tab 순서는 웹에서는 DOM 순서(자식에 `tabindex`를 따로 주지 않았을 때)이고, Flutter에서는 기본 순회 규칙에 따라 화면에 놓인 위치를 따릅니다.

### 알려진 제약

- 겹친 자식은 모두 동시에 트리에 남습니다. 가려진 층에 `inert`나 `ExcludeSemantics`를 두지 않아, 완전히 덮여 보이지 않는 층도 읽히고 Tab으로 닿습니다. 콘텐츠 위에 덮개를 올릴 때 가려진 쪽을 막는 일은 직접 해야 합니다([덮은 아래쪽을 그대로 두지 않기](#덮은-아래쪽을-그대로-두지-않기)).
- 역할 · 이름 · 묶음 정보가 없어, 스택은 스크린 리더의 구조 목록에 나타나지 않습니다.

이 컴포넌트가 직접 다루지 않는 접근성 주제는 [전역 접근성 축](/accessibility)에 있습니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

생성자의 공통 파라미터 이름과 기본값은 같지만, 크기와 위치를 정하는 방식에는 차이가 있습니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 스택 배치 | 프레임워크의 `Stack` | 루트 `<div>`와, `Position`이 아닌 자식마다 두는 배치 래퍼 `<div>` |
| 위치 지정 | 프레임워크의 `Positioned` | absolute로 놓는 `<div>`. 값은 16으로 나눈 `rem` |
| 스택의 크기 | 좌표를 정하지 않은 자식에 맞춥니다. 그런 자식이 없으면 부모의 최대 크기 | 자식과 상관없이 부모에게서 받습니다([스택의 크기](#스택의-크기)). |
| `fit` | 좌표를 정하지 않은 자식의 크기를 맞추는 방식 | 루트의 폭 · 높이만 바꿉니다. `loose`와 `expand`가 같습니다([fit](#fit)). |
| `alignment` | 읽는 방향과 중간 값의 비율을 따릅니다. | 가로 세 자리와 세로 세 자리를 곱한 아홉 자리입니다([정렬](#정렬)). |
| `Position`에서 위치를 비운 축 | `alignment`를 따릅니다. | 시작 모서리 쪽입니다([좌표](#좌표)). |
| 크기가 정해진 `Position`의 자식 | 그 크기를 받습니다. | 감싼 `<div>`가 그 크기를 갖습니다. |
| `Position`을 두는 곳 | `Stacks` 아래. Stateless · Stateful 위젯으로 감쌀 수 있습니다. | `children`에 직접 |
| 클리핑 | `Clip` 값을 넘깁니다. `Position` 자식이 밖으로 나갔을 때 자릅니다. | CSS `overflow`. `none`이 아니면 밖으로 나간 부분을 늘 자릅니다([클리핑](#클리핑)). |
| `textDirection` | 정렬의 방향에만 씁니다. | 루트의 `dir="ltr"` · `dir="rtl"` 속성 |
| 웹 전용 파라미터 | 없음 | `id` · `classes` · `css` · `attributes` · `eventHandlers` |

### 두 플랫폼에서 같게 보이게

- 부모의 폭과 높이를 정합니다.
- 스택을 채우는 층은 `Position.fill`에 넣고, 웹의 자식에는 `height: 100%`를 둡니다.
- `Position`에는 가로와 세로의 위치를 모두 적어, `alignment`에 맡기는 축을 남기지 않습니다. 크기를 정했다면 웹의 자식도 그 크기를 채우게 합니다.
- `Position`은 `children`에 직접 넣습니다.
- 오른쪽에서 왼쪽으로 읽는 화면에서는 `alignment`의 `Start` · `End`가 두 플랫폼에서 서로 반대쪽이 됩니다. 두 곳의 자리가 같아야 하면 `Position`의 `left` · `right`로 정합니다.

<a id="레거시-vs-통일-비교-migration-notes"></a>

## 옛 이름에서 옮기기

예전 Web CoUI를 쓰던 코드에서는 이 두 컴포넌트의 이름이 Flutter 자체 위젯(z 축으로 겹치는 `Stack`과 좌표를 정하는 `Positioned`)과 같았을 수 있습니다. Flutter 자체 위젯과 이름이 겹치면 프레임워크의 이름과 부딪히므로, 지금은 `Stacks` · `Position`입니다.

| 항목 | 옛 이름 | 지금 이름 |
| --- | --- | --- |
| 이름 있는 파라미터 | 같음 | 같음 |
| Flutter · Dart 자체 위젯과의 이름 | 겹침 | 겹치지 않음 |

옮길 때는 옛 이름을 각각 `Stacks` · `Position` · `Position.fill`로 바꿉니다. 파라미터는 그대로입니다.

<a id="props-parameters"></a>

## API

두 플랫폼의 공통 파라미터는 이름과 기본값이 같습니다. 표의 `Widget`은 웹에서 `Component`입니다. 위치와 크기의 숫자는 논리 px입니다. 두 플랫폼의 모든 생성자는 `key`도 받습니다.

### Stacks 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `children` | `List<Widget>` | 필수 | 겹칠 자식. 마지막 자식이 맨 위입니다. 웹은 `List<Component>`입니다. |
| `alignment` | `CoreAlignment` | `CoreAlignment.topStart` | `Position`이 아닌 자식을 놓을 자리([정렬](#정렬)) |
| `fit` | `CoreStackFit` | `CoreStackFit.loose` | 크기를 맞추는 방식. 플랫폼마다 바꾸는 것이 다릅니다([fit](#fit)). |
| `clipBehavior` | `CoreClipBehavior` | `CoreClipBehavior.hardEdge` | 스택 밖으로 나간 부분을 자르는 방식([클리핑](#클리핑)) |
| `textDirection` | `CoreTextDirection?` | `null` | `ltr` · `rtl` 읽는 방향. 플랫폼마다 닿는 범위가 다릅니다([정렬](#정렬)). |

<a id="position"></a>

### Position 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `Widget?` | 필수 인자(`null` 가능) | 위치를 정할 자식. 웹은 `Component?`입니다. |
| `top` | `double?` | `null` | 스택 위쪽 가장자리에서의 거리 |
| `right` | `double?` | `null` | 스택 오른쪽 가장자리에서의 거리 |
| `bottom` | `double?` | `null` | 스택 아래쪽 가장자리에서의 거리 |
| `left` | `double?` | `null` | 스택 왼쪽 가장자리에서의 거리 |
| `width` | `double?` | `null` | 폭 |
| `height` | `double?` | `null` | 높이 |

### `Position.fill`

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `Widget?` | 필수 인자(`null` 가능) | 스택을 채울 자식. 웹은 `Component?`입니다. |
| `top` | `double?` | `0.0` | 위쪽 가장자리에서의 거리 |
| `right` | `double?` | `0.0` | 오른쪽 가장자리에서의 거리 |
| `bottom` | `double?` | `0.0` | 아래쪽 가장자리에서의 거리 |
| `left` | `double?` | `0.0` | 왼쪽 가장자리에서의 거리 |

`width` · `height`는 이 생성자의 파라미터가 아니며 값은 늘 `null`입니다.

### Web 전용 파라미터

웹의 `Stacks` · `Position` · `Position.fill`은 루트 `<div>`에 쓰는 아래 파라미터를 더 받습니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `id` | `String?` | `null` | 루트의 `id` |
| `classes` | `String?` | `null` | 컴포넌트의 클래스 뒤에 덧붙이는 CSS 클래스 |
| `css` | `Styles?` | `null` | 루트의 인라인 스타일. 같은 속성은 이 값이 우선합니다. |
| `attributes` | `Map<String, String>?` | `null` | 루트의 HTML 속성 |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | `null` | DOM 이벤트 이름별 처리 함수 |

웹의 `Stacks` · `Position`에는 일부 값을 바꾼 사본을 만드는 `copyWith`도 있습니다.

`package:coui_web/coui_web.dart`는 jaspr의 `Position`을 가리고 내보냅니다. `package:jaspr/dom.dart`를 따로 import하는 파일에서는 그 import에 `hide Position`을 붙여야 두 이름이 부딪히지 않습니다.

### 값 목록

- `CoreAlignment`: 이름이 있는 상수 아홉 개([정렬](#정렬))와 `CoreAlignment(x, y)`
- `CoreStackFit`: `loose` · `expand` · `passthrough`
- `CoreClipBehavior`: `none` · `hardEdge` · `antiAlias` · `antiAliasWithSaveLayer`
- `CoreTextDirection`: `ltr` · `rtl`

## 관련 컴포넌트

<Cards columns="2">
<Card demo="stack-layout/related-indicator" title="Indicator">

다른 요소의 모서리나 가장자리에 작은 항목 하나를 겹칩니다. 좌표를 직접 계산하지 않아도 됩니다. [Indicator 문서](/components/indicator)

</Card>
<Card demo="stack-layout/related-frame" title="Frame">

방향 · 간격 · 정렬을 가진 레이아웃 프레임입니다. 겹치지 않고 늘어놓을 때 씁니다. [Frame 문서](/components/frame)

</Card>
<Card demo="stack-layout/related-resizable" title="Resizable">

나눈 영역의 크기를 사용자가 조절하는 분할 패널입니다. [Resizable 문서](/components/resizable)

</Card>
</Cards>

---
title: ScrollableClient
description: 오프셋을 builder에 전달하는 2D 스크롤 뷰포트
category: layout
platforms: [flutter, web]
related: [table, resizable]
tags: [scroll, viewport, 2d, table, virtualization]
template: v2
source: layout/scrollable_client
---

# ScrollableClient

<a id="live-preview"></a>

## 플레이그라운드

세로 · 가로 `initialOffset`과 머리글 위에 두기를 바꿔 보고, 상자 안을 가로 · 세로로 스크롤해 보세요.

<Playground component="scrollable-client" />

`ScrollableClient`는 크기가 정해진 영역을 가로 · 세로 두 방향으로 스크롤하고, 현재 스크롤 위치 `offset`과 보이는 영역의 크기 `viewportSize`를 `builder`에 넘깁니다. `builder`가 돌려준 것이 스크롤되는 내용입니다. `Table`의 고정 행 · 열이나 보이는 부분만 골라 그리는 화면처럼, 스크롤 위치에 맞춰 다르게 그려야 하는 곳에 씁니다.

- 머리글은 컴포넌트가 주는 부품이 아닙니다. `builder`가 받은 `offset.dy`만큼 머리글을 내려 위에 남게 한 것이고, **머리글 위에 두기**를 끄면 내용과 함께 올라갑니다.
- 상자 아래쪽의 띠는 `builder`가 받은 `offset`과 `viewportSize`를 적은 것입니다.
- `initialOffset`은 `verticalDetails` · `horizontalDetails`에 넣는 값이고, 처음 한 번만 적용됩니다.
- Flutter의 스크롤바는 스크롤하는 동안 보입니다.
- Flutter 코드에 `primary: false`를 둔 이유는 [Flutter 모바일의 `primary`](#flutter-모바일의-primary)에 있습니다. Web에는 이 파라미터가 없습니다.

## 구조

<Anatomy demo="scrollable-client/anatomy">
<AnatomyItem part="container" name="뷰포트">

크기가 정해진 스크롤 영역입니다. 컴포넌트가 그리는 겉모습은 스크롤바와 포커스 링입니다. 배경과 테두리는 그리지 않으며, 그림의 테두리는 영역의 경계를 보이려고 더한 것입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=content]" side="right" name="내용">

`builder`가 돌려준 것 전체입니다. 뷰포트보다 크면 넘치는 방향으로 스크롤됩니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=header]" side="right" name="머리글">

내용 안에 직접 만든 부분입니다. `builder`가 받은 `offset`으로 위치를 옮기면 스크롤해도 제자리에 남습니다.

</AnatomyItem>
</Anatomy>

<Note>

Web의 구조 그림은 브라우저에서 실행되지 않는 화면입니다. 안을 스크롤해도 `builder`가 다시 불리지 않아 머리글이 따라오지 않습니다. 동작은 [플레이그라운드](#플레이그라운드)에서 확인하세요.

</Note>

<a id="기본-사용법-basic-usage"></a>
<a id="동작-스펙-behavior"></a>

## builder가 받는 값

`builder`는 인자 네 개를 받아 스크롤 영역의 내용을 돌려줍니다. 두 플랫폼의 인자 순서가 같고, 타입은 플랫폼의 것을 씁니다. 함수 타입의 이름은 두 플랫폼 모두 `ScrollableBuilder`입니다.

| 인자 | Flutter | Jaspr Web | 값 |
| --- | --- | --- | --- |
| `context` | `Object` | `Object` | 빌드 컨텍스트입니다. 선언 타입이 `Object`라 `Theme.of`처럼 `BuildContext`를 받는 곳에는 그대로 넘길 수 없습니다. `context as BuildContext`로 바꾸거나, 따로 만든 위젯 · 컴포넌트의 `build`에서 읽습니다. |
| `offset` | `Offset` | `ScrollableOffset` — `({double dx, double dy})` | 가로 · 세로 스크롤 위치(논리 px) |
| `viewportSize` | `Size` | `ScrollableSize` — `({double width, double height})` | 보이는 영역의 크기(논리 px) |
| `child` | `Widget?` | `Component?` | 생성자의 `child`를 그대로 넘긴 것 |

두 플랫폼 모두 `offset.dx` · `offset.dy` · `viewportSize.width` · `viewportSize.height`로 읽습니다.

### 값이 갱신되는 때

| 상황 | Flutter | Jaspr Web |
| --- | --- | --- |
| 스크롤 | 스크롤 위치가 바뀔 때마다 `builder`를 다시 부릅니다. | 영역의 `scroll` 이벤트에서 위치나 크기가 달라졌으면 다시 부릅니다. |
| 첫 호출 | 실제 `viewportSize`를 받습니다. | `offset`과 `viewportSize`가 모두 0입니다. 브라우저에 붙은 직후 크기를 재서 다시 부릅니다. 서버에서 그린 채 실행되지 않는 화면은 0으로 남습니다. |
| 영역의 크기만 바뀜 | 다음 프레임에 새 크기로 다시 부릅니다. | 크기를 다시 재지 않아, 다음 스크롤까지 이전 값입니다. |

- Web의 `viewportSize`는 영역의 `clientWidth` · `clientHeight`라, 자리를 차지하는 스크롤바의 폭은 빠집니다.
- Flutter의 `offset`은 스크롤 위치 값 그대로입니다. `CoUIApp`의 기본 스크롤처럼 끝을 넘겨 튕기는 동안에는 0보다 작거나 마지막 위치보다 클 수 있습니다.

### 머리글 고정 예제

`offset`을 쓰는 가장 작은 예입니다. 스크롤 위치와 관계없는 머리글은 `child`로 넘기고, `builder`에서는 위치만 옮깁니다. `OrderHeader`(높이 32, 바탕색 있음)와 `OrderRows`는 직접 만든 위젯 · 컴포넌트입니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
SizedBox(
  height: CoreSpace.space240,
  child: ScrollableClient(
    primary: false,
    child: const OrderHeader(),
    builder: (context, offset, viewportSize, child) => Stacks(
      children: [
        const Padding(
          padding: EdgeInsets.only(top: CoreSpace.space32),
          child: OrderRows(),
        ),
        // 스크롤한 만큼 머리글을 내려 보이는 영역의 위에 둡니다.
        Position(
          top: offset.dy < 0 ? 0 : offset.dy,
          left: 0,
          child: child,
        ),
      ],
    ),
  ),
)
```

`overscroll`이 `false`(기본)인 Flutter에서 아래 끝을 넘겨 당기는 동안에는 내용은 멈춰 있지만 `offset`은 계속 커집니다. 이 예제의 머리글은 그만큼 내려갈 수 있습니다.

  </TabItem>
  <TabItem label="Web" value="web">

```dart
div(
  styles: Styles(raw: {'height': pinnedLengthCss(CoreSpace.space240)}),
  [
    ScrollableClient(
      child: const OrderHeader(),
      builder: (context, offset, viewportSize, child) => div(
        styles: const Styles(
          raw: {'position': 'relative', 'width': 'max-content'},
        ),
        [
          // 스크롤한 만큼 머리글을 내려 보이는 영역의 위에 둡니다.
          div(
            styles: Styles(
              raw: {'position': 'relative', 'top': '${offset.dy}px'},
            ),
            [?child],
          ),
          const OrderRows(),
        ],
      ),
    ),
  ],
)
```

  </TabItem>
</Tabs>

## 스크롤 축

`verticalDetails`와 `horizontalDetails`는 `CoreScrollableDetails`입니다. 축마다 진행 방향 `direction`과 처음 위치 `initialOffset`을 정합니다.

```dart
ScrollableClient(
  // Flutter 모바일에서 세로 처음 위치를 적용하려면 primary: false 도 둡니다.
  verticalDetails: const CoreScrollableDetails.vertical(
    initialOffset: CoreSpace.space96,
  ),
  horizontalDetails: const CoreScrollableDetails.horizontal(
    initialOffset: CoreSpace.space48,
  ),
  builder: (context, offset, viewportSize, child) => canvasContent,
)
```

- `initialOffset`은 처음 한 번만 적용됩니다. 나중에 값을 바꿔도 스크롤 위치는 움직이지 않습니다. 다시 적용하려면 `key`를 바꿔 컴포넌트를 새로 만듭니다.
- Web의 `initialOffset`은 브라우저에서 컴포넌트가 붙은 뒤에 적용됩니다. 서버에서 그린 채 실행되지 않는 화면에는 적용되지 않습니다.
- Flutter에서 이후의 위치를 코드로 옮기려면 컴포넌트를 처음 만들 때부터 `flutterVerticalDetails` · `flutterHorizontalDetails`에 `ScrollController`를 넘깁니다. Web에는 위치를 코드로 옮기는 파라미터가 없습니다.
- `verticalDetails`에는 세로 방향(`down` · `up`), `horizontalDetails`에는 가로 방향(`right` · `left`)을 넣습니다. Flutter는 디버그 빌드에서 이 조건을 `assert`로 확인합니다.

### 역방향 축

`CoreScrollableDetails.verticalReverse()`(`up`)와 `CoreScrollableDetails.horizontalReverse()`(`left`)는 축의 진행 방향을 뒤집습니다.

- Flutter는 프레임워크의 축 방향을 씁니다. 위치 0에서 세로는 내용의 아래 끝, 가로는 오른쪽 끝이 보입니다.
- Web은 내용을 감싼 상자를 CSS `transform`으로 뒤집습니다. 글자를 포함한 내용 전체가 거울상으로 보이며, 컴포넌트가 안쪽 내용을 다시 뒤집어 주지는 않습니다.
- 두 플랫폼 모두 `↓` · `→` 키는 역방향 축에서도 `offset`을 늘립니다. Flutter에서는 내용이 화면에서 움직이는 방향이 정방향 축과 반대입니다. Web은 스크롤 상자 자체를 뒤집지 않아 화면에서 움직이는 방향은 정방향 축과 같고, 내용의 순서와 모양만 거울상입니다. 다만 가로 역방향 축은 영역보다 넓은 내용을 스크롤하지 못합니다([알려진 제약](#알려진-제약)).

### `mainAxis`

`mainAxis`는 Flutter에서 `PrimaryScrollController`를 연결할 축을 정합니다. Web은 이 값을 읽지 않습니다. 두 플랫폼 모두 대각선 드래그 방식은 `mainAxis`가 아니라 `diagonalDragBehavior`가 정합니다.

## 대각선 드래그

`diagonalDragBehavior`는 한 번의 끌기가 두 축을 함께 움직일 수 있는지 정합니다. 기본값은 `CoreDiagonalDragBehavior.none`입니다.

| 값 | Flutter | Jaspr Web |
| --- | --- | --- |
| `none` | 끌기가 한 축에 묶이고, 손을 뗄 때까지 유지됩니다. | 축을 묶는 처리가 없습니다. 브라우저의 기본 스크롤을 따릅니다. |
| `weightedEvent` | 끌기를 처음 판정한 비중이 손을 뗄 때까지 유지됩니다. | 아래 설명을 보세요. |
| `weightedContinuous` | 끄는 동안 갱신될 때마다 다시 판정합니다. | `weightedEvent`와 같게 처리합니다. |
| `free` | 모든 방향으로 자유롭게 움직입니다. | `none`과 같습니다. |

Web에서 `weightedEvent` · `weightedContinuous`는 포인터가 6px 이상 움직이면 더 많이 움직인 축을 기억하고, 그다음에 다시 그릴 때 `touch-action`을 그 축으로 좁힙니다. 축을 기억하는 것만으로는 다시 그리지 않으므로, 이 두 값으로 진행 중인 끌기가 한 축에 묶인다고 기대하지 마세요.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

다음 경우에 씁니다.

- 가로와 세로를 함께 스크롤하는, 크기가 정해진 영역을 만들 때
- 현재 스크롤 위치에 맞춰 내용을 다르게 그려야 할 때. 표의 고정 머리글 · 고정 열이나 보이는 부분만 그리는 목록이 예입니다.
- Web과 Flutter에서 같은 모양의 `builder`로 스크롤 영역을 만들 때

보이는 부분을 컴포넌트가 골라 주지는 않습니다. `builder`가 돌려준 것이 내용 전체가 됩니다. 보이는 부분만 그리려면 `offset`과 `viewportSize`로 `builder` 안에서 고르고, 스크롤 범위가 유지되도록 내용의 전체 크기는 그대로 둡니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 한 방향으로만 스크롤하고, 위치에 따라 다시 그릴 필요가 없을 때 | [ScrollArea](/components/scroll-area). 디자인 시스템 스크롤바도 필요 없으면 Flutter의 `SingleChildScrollView`나 웹의 `overflow: auto` 상자로 충분합니다. |
| 넘치는 내용을 자동으로 왕복해 보여 줄 때 | [OverflowMarquee](/components/overflow-marquee) |
| 이미 있는 스크롤 영역의 스크롤바만 꾸밀 때 | [Scrollbar](/components/scrollbar) |
| 마우스 가운데 버튼으로 자동 스크롤을 더할 때 | [ScrollViewInterceptor](/components/scrollview) |
| 끌어서 칸의 크기를 나눠 조절할 때 | [Resizable](/components/resizable) |

<a id="do"></a>
<a id="dont"></a>

### 정적인 내용은 `child`로 넘기기

`builder`는 스크롤할 때마다 불립니다. 스크롤 위치와 관계없는 무거운 부분을 `builder` 안에서 만들면 그때마다 다시 빌드됩니다. 생성자의 `child`로 넘기면 같은 인스턴스가 `builder`에 전달되므로 스크롤 때문에 다시 빌드되지 않습니다. `SheetHeader`와 `SheetView`는 직접 만든 위젯 · 컴포넌트입니다.

<Split>

<Code language="dart" title="이렇게 하세요">
ScrollableClient(
  child: const SheetHeader(),
  builder: (context, offset, viewportSize, child) =>
      SheetView(header: child, offset: offset),
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
ScrollableClient(
  // 위치와 관계없는 머리글을 호출할 때마다 새로 만듭니다.
  builder: (context, offset, viewportSize, child) =>
      SheetView(header: SheetHeader(), offset: offset),
)
</Code>

</Split>

### 두 축을 함께 끌어야 하면 `free`

기본값 `none`에서는 Flutter의 한 번의 끌기가 한 축만 움직입니다. 캔버스나 큰 표처럼 두 축이 함께 반응해야 하는 화면은 `free`를 정합니다. 정하지 않으면 사용자는 비스듬히 끈 동작이 먹지 않는다고 느낄 수 있습니다. Web에서의 차이는 [대각선 드래그](#대각선-드래그)를 보세요.

<Split>

<Code language="dart" title="이렇게 하세요">
ScrollableClient(
  diagonalDragBehavior: CoreDiagonalDragBehavior.free,
  builder: (context, offset, viewportSize, child) => canvasContent,
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 두 축이 함께 움직여야 하는데 기본값 none 에 맡깁니다.
ScrollableClient(
  builder: (context, offset, viewportSize, child) => canvasContent,
)
</Code>

</Split>

## 배치

`ScrollableClient`는 스스로 크기를 정하지 않습니다. 폭과 높이를 정할 수 있는 자리에 둡니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 영역의 크기 | 부모가 허락하는 최대 폭 · 높이를 차지합니다. 세로 스크롤 뷰 안이나 `Column`의 직계 자식처럼 높이 제한이 없는 자리에서는 레이아웃 오류가 납니다. `SizedBox`나 `Expanded`로 크기를 정합니다. | 부모의 폭 · 높이를 채웁니다. 부모의 높이가 정해지지 않으면 영역이 내용만큼 길어져 영역 안에서 세로로 스크롤되지 않습니다. |
| 내용의 크기 | `builder`의 결과를 두 축 모두 최대 길이 제한 없이 배치합니다. 그래서 `Expanded`나 `double.infinity`로 남은 길이를 채울 수 없고, 내용이 크기를 직접 가져야 합니다. | 브라우저의 레이아웃을 따릅니다. 블록 요소는 폭을 정하지 않으면 영역의 폭에서 줄바꿈하므로, 가로로 스크롤하려면 내용의 폭을 정하거나 줄바꿈을 막습니다. |
| 영역보다 작은 내용 | 최소 크기가 뷰포트라, 더 작게 정해도 뷰포트 크기까지 늘어납니다. | 정방향 축에서는 컴포넌트가 내용에 최소 크기를 두지 않고 CSS 레이아웃이 크기를 정합니다. 역방향 축이 있으면 내용을 감싼 상자가 최소한 뷰포트 크기를 가집니다. |

## 테마와 스타일

생성자에는 Style 파라미터가 없고, 의미 체인도 없습니다. 바꿀 수 있는 겉모습은 스크롤바와 포커스 링이며, 테마의 `CoreComponentTheme.scrollableClient`에 둔 `style`(`CoreScrollableClientStyle`)로 바꿉니다. 필드는 [`CoreScrollableClientStyle` 필드](#corescrollableclientstyle-필드)에 있습니다. 배경과 테두리가 필요하면 바깥에 따로 그립니다.

기본 스크롤바는 두께 8, 모서리 4이고, thumb은 `onSurface`의 50%, 트랙은 `surfaceContainer`입니다. 포커스 링은 다른 컴포넌트와 같은 기본값입니다.

### 앱 전체 값 바꾸기

<Code language="dart" title="Flutter · Web 공통">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: const CoreComponentTheme(
    scrollableClient: CoreScrollableClientTheme(
      style: CoreScrollableClientStyle(
        scrollbarThickness: CoreSpace.space6,
        scrollbarThumbColor: CoreColor.token(CoreColors.primary),
        focusOutlineStyle: CoreFocusOutlineStyle(
          ringOpacity: CoreOpacity.opacity50,
        ),
      ),
    ),
  ),
)
</Code>

### 값이 정해지는 순서

뒤의 값이 우선합니다. 위젯 하나에만 적용하는 단계는 없습니다. 화면의 일부만 바꾸려면 그 부분을 다른 테마로 감쌉니다.

```text
CoreScrollableClientStyle.defaultX               // 디자인 시스템 기본값
  → CoreComponentTheme.scrollableClient.style    // 테마
```

### 플랫폼마다 닿는 범위

- `scrollbarThumbColor` · `scrollbarTrackColor`는 두 플랫폼에 반영됩니다.
- `scrollbarThickness` · `scrollbarRadius`는 Flutter에 반영됩니다. 다만 현재 Flutter 구현은 테마의 `scaling`이 1이 아니면 두께에 배율을 두 번 곱합니다.
- Flutter의 `scrollbarThumbColor`와 `scrollbarThickness`는 가만히 있는 thumb의 값입니다. 포인터를 올리거나 thumb을 끄는 동안의 색과 두께는 `CoreComponentTheme.scrollbar`의 `hoverThumbColor` · `hoverThickness`를, 없으면 `Scrollbar`의 기본값을 따릅니다.
- Web은 `scrollbarThickness` · `scrollbarRadius`를 WebKit 계열의 스크롤바 설정에만 전달합니다. 표준 `scrollbar-width`를 우선하는 브라우저에서는 브라우저의 얇은 스크롤바가 쓰여 두 값이 보이지 않을 수 있습니다.
- Flutter에서 이 영역의 thumb 색 · 두께 · 모서리와 트랙 색은 `CoreComponentTheme.scrollbar`에 같은 항목을 정해도 이 컴포넌트의 값이 우선합니다.
- 링의 `align` · `borderColor` · `borderWidth` · `offsetColor`는 두 플랫폼 모두 `CoreComponentTheme.focusOutline`이 아니라 이 컴포넌트의 `focusOutlineStyle`(비우면 공통 기본값)을 따릅니다. Web은 이 네 값과 `ringOpacity`를 읽습니다. `ringOpacity`를 비우면 Flutter는 `CoreComponentTheme.focusOutline`의 값을 따르고, Web은 그 테마를 읽지 않고 공통 기본값을 씁니다.

<a id="접근성-accessibility"></a>

## 접근성

가로 · 세로 스크롤 영역에 이름을 붙이고, 키보드로도 닿아 스크롤할 수 있게 합니다.

### 역할

뷰포트는 **이름을 가진 하나의 그룹**입니다. 두 플랫폼이 같은 `CoreScrollableClientContract.semanticRole`(`CoreSemanticRole.group`)을 읽습니다.

- **Web** — 루트 `<div>`에 `role="group"`, `aria-label`, `tabindex="0"`을 둡니다.
- **Flutter** — 같은 역할을 `CoUISemantics`로 전합니다. Flutter에는 `group`에 대응하는 역할이 없어 **시맨틱 컨테이너 경계**(`container`)로 표현합니다. 이름은 붙지만 스크린 리더가 "그룹"이라고 읽지는 않습니다.

Web은 호출자가 `attributes`에 넘긴 `role` · `aria-label` · `tabindex`가 컴포넌트의 기본값보다 우선합니다. 콘텐츠가 키를 직접 쓰는 캔버스류는 `attributes: {'tabindex': '-1'}`로 뷰포트를 Tab 순서에서 뺄 수 있습니다.

### 키보드

두 플랫폼이 같은 Core 함수 `resolveScrollableKeyIntent`로 키와 이동량을 정합니다. Flutter에만 `LogicalKeyboardKey`를 DOM 키 이름으로 바꾸는 단계가 있습니다.

| 키 | 동작 |
| --- | --- |
| `↑` / `↓` | 세로로 50 논리 px씩(`keyboardLineStep`) |
| `←` / `→` | 가로로 50 논리 px씩 |
| `PageUp` / `PageDown` | 세로로 뷰포트 높이의 0.8배(`keyboardPageStepFraction`)씩 |
| `Home` / `End` | 세로 축의 위치 0 / 마지막 위치 |
| 가로 축의 처음 · 끝 · 페이지 이동 | 없음 |

- **뷰포트 자신에 포커스가 있을 때만** 처리합니다. 안쪽의 입력 필드에 포커스가 있으면 컴포넌트가 키를 가져가지 않아, 화살표 · `Home` · `End`는 입력 커서를 움직입니다.
- `Alt` · `Ctrl` · `Cmd`(`Meta`)를 함께 누른 조합은 처리하지 않습니다.
- 키를 누르고 있으면 계속 스크롤합니다.
- 끝에 닿아 더 움직일 수 없는 키는 **소비하지 않습니다**. Web은 기본 동작을 막지 않아, 바깥 스크롤러로 이어지는지는 브라우저의 기본 동작을 따릅니다. Flutter는 키를 상위로 넘기며, 이후의 동작은 상위의 단축키 설정이 정합니다.
- Web은 `onKeyDown`을 먼저 실행하고, 거기서 `preventDefault`한 키는 처리하지 않습니다.
- Flutter의 기본 스크롤 동작은 2D 스크롤에서 안쪽 가로 축만 찾으므로, 컴포넌트가 두 축의 키를 직접 처리합니다.

### 스크린 리더

- 영역의 이름은 `semanticLabel`입니다. 비우면 현재 로케일의 `scrollableClientLabel`(한국어 "스크롤 영역", 영어 "Scrollable region")을 씁니다. 이름 없는 영역은 알아볼 수 없어 기본 이름을 둡니다. 한 화면에 여러 개를 두면 `semanticLabel`로 구분하세요.
- 스크롤 위치가 바뀌었다고 알리는 **live region은 없습니다**.
- Flutter에서 스크롤 위치 · 범위와 스크린 리더의 스크롤 동작은 `TwoDimensionalScrollable`이 제공합니다. Web의 컴포넌트는 스크롤 위치를 알리는 속성을 따로 더하지 않습니다.
- Flutter는 `showScrollbar`가 `true`면 스크롤바가 축마다 슬라이더 형태의 접근성 노드를 하나씩 더합니다. 위치를 백분율로 알리고, 움직일 수 있을 때 10%씩 늘리고 줄이는 동작을 제공합니다.

### 포커스 관리

- **진입 · 이탈 · 가두기** — 없습니다. 오버레이가 아니므로 포커스를 스스로 옮기거나 가두지 않고, `Tab`은 뷰포트를 지나 빠져나갑니다.
- 뷰포트 자신이 **Tab 정지점 하나**이고, 키보드로 닿으면 포커스 링으로 위치를 보입니다(WCAG 2.4.7). Web은 `tabindex="0"`, Flutter는 `FocusableActionDetector`와 전용 `FocusNode`입니다. 안쪽의 포커스 가능한 요소는 각각 따로 정지점입니다.
- **포인터로 누르면** 뷰포트가 포커스를 받습니다. Flutter는 뷰포트나 안쪽 요소에 이미 포커스가 있으면 그대로 두고, 아니면 누르는 순간 포커스를 가져옵니다. `keyboardDismissBehavior`가 `manual`이어도 바깥 입력 필드의 포커스가 옮겨 옵니다. Web은 브라우저가 `tabindex`가 있는 요소를 누를 때 포커스를 줍니다.
- **포커스 링** — Web은 `:focus-visible`일 때만 `outline`으로 그리므로 마우스로 누를 때는 보통 보이지 않습니다. Flutter는 `onShowFocusHighlight` 신호로 `FocusOutline`을 켭니다. 이 신호는 터치로 조작한 뒤에는 링을 숨기지만, 마우스 입력만으로는 강조 방식을 바꾸지 않습니다. 그래서 데스크톱처럼 포커스 강조가 기본으로 켜진 곳에서는 마우스로 눌러도 링이 뜹니다.
- Flutter의 이 신호는 안쪽 컨트롤이 포커스를 가진 경우도 포함합니다. 그래서 안쪽 입력 필드에 포커스가 있을 때도 뷰포트의 링이 보일 수 있습니다. Web의 `:focus-visible` 링은 뷰포트 자신이 포커스를 가질 때만 붙습니다.
- 링의 값은 두 플랫폼 모두 같은 `CoreFocusOutlineStyle` 자리(`focusOutlineStyle`)에서 읽습니다. 바꾸는 방법은 [테마와 스타일](#테마와-스타일)에 있습니다.
- `keyboardDismissBehavior: CoreKeyboardDismissBehavior.onDrag`는 모바일의 화면 키보드를 닫을 때 씁니다. Flutter는 끌어서 스크롤 위치가 바뀔 때, 같은 포커스 범위 안의 컨트롤이 포커스를 갖고 있으면 `unfocus()`합니다. Web은 포인터를 누른 상태에서 `scroll` 이벤트가 오면 현재 포커스를 가진 요소를 `blur()`합니다. 해제한 뒤에 다른 컨트롤로 포커스를 옮기지는 않습니다.

### 알려진 제약

- **뷰포트를 Tab 순서에서 빼는 방법이 다릅니다.** Web은 `attributes`에 `tabindex="-1"`을 넘기면 됩니다. Flutter 생성자에는 포커스 파라미터가 없고 컴포넌트가 늘 포커스 노드를 두므로 밖에서 감싸야 합니다. `ExcludeFocusTraversal`을 쓰거나, `Focus(descendantsAreTraversable: false)`를 씁니다. `Focus`를 쓸 때는 `skipTraversal: true`도 두어야 `Focus` 자신이 새 정지점이 되지 않습니다. 두 방법 모두 안쪽의 컨트롤까지 Tab 순서에서 빠집니다. 콘텐츠가 화살표를 직접 쓰는 캔버스 · 편집기에서 필요할 수 있습니다.
- **Web의 가로 역방향 축(`horizontalReverse`)은 영역보다 넓은 내용을 가로로 스크롤하지 못합니다.** 뒤집은 상자 밖으로 넘친 부분이 스크롤할 수 없는 왼쪽으로 옮겨 가서, 화살표 키와 스크롤바로도 닿지 않습니다. 세로 역방향 축은 스크롤됩니다.
- **`Home` · `End` · `PageUp` · `PageDown`은 세로 축 전용입니다.** 가로로만 스크롤하는 뷰포트에는 양 끝으로 가는 키가 없어 화살표로 한 걸음씩 움직입니다.
- **`PageUp` · `PageDown`은 뷰포트 높이를 알기 전에는 컴포넌트가 처리하지 않습니다.** 이동량을 높이로 계산하므로 높이가 0이면 아무것도 요청하지 않습니다.
- Flutter 스크롤바가 더하는 슬라이더 형태의 접근성 노드에는 이름이 없습니다.

모션 감소 · 고대비 · 최소 터치 타깃처럼 모든 컴포넌트에 공통으로 적용되는 축은 [전역 접근성 축](/accessibility)에 정리되어 있습니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

생성자의 공통 이름은 같고, 스크롤은 각 플랫폼의 방식으로 동작합니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| `builder`의 위치 · 크기 | `Offset` · `Size` | `(dx, dy)` · `(width, height)` record |
| 스크롤 방식 | `TwoDimensionalScrollable`과 축별 `ScrollController` | 브라우저의 `overflow` 스크롤과 `scroll` · 포인터 이벤트 |
| 첫 `viewportSize` · 크기 변경 | 처음부터 실제 크기이고, 크기가 바뀌면 갱신합니다. | 처음에는 0이고, 크기만 바뀌면 다음 스크롤까지 갱신하지 않습니다. |
| 역방향 축 | 프레임워크의 축 방향 | CSS `transform`으로 뒤집어 내용이 거울상이 됩니다. |
| `mainAxis` | `PrimaryScrollController`를 연결할 축 | 읽지 않습니다. |
| `overscroll: false` | 끝을 넘겨 당겨도 내용을 그리는 위치는 범위 안에 둡니다. | `overscroll-behavior: contain`을 두어 스크롤이 바깥으로 이어지지 않게 합니다. |
| `overscroll: true` | 내용이 스크롤 위치를 그대로 따라, 스크롤 물리가 허용하면 끝을 넘어 움직입니다. | 브라우저의 기본값을 씁니다. |
| `clipBehavior`의 `none` | `Clip.none`은 영역 밖으로 넘친 부분도 그리며, 스크롤은 그대로입니다. | `CoreClip.none`은 `overflow: visible`이라 영역이 스크롤되지 않습니다. |
| 그 밖의 `clipBehavior` | 넘긴 `Clip` 값으로 자릅니다. | 모두 `overflow: auto`로 같습니다. |
| 스크롤바 | CoUI `Scrollbar` 두 개(축마다 하나). 스크롤하는 동안 보입니다. | 브라우저 스크롤바에 색과 두께를 정합니다. 보이는 시점은 브라우저와 OS를 따릅니다. |
| `showScrollbar: false` | 스크롤바를 두지 않고 스크롤은 유지합니다. | 스크롤바를 숨기고 스크롤은 유지합니다. |
| 포커스 · 키보드 | `FocusNode`, Core의 키 매핑, `FocusOutline` | `tabindex`, DOM `keydown`, 같은 Core 키 매핑, `:focus-visible` |
| 플랫폼 전용 설정 | `flutterVerticalDetails` · `flutterHorizontalDetails` · `primary` · `dragStartBehavior` | HTML 속성 · class · 스타일 · 이벤트 파라미터([Web 전용](#web-전용)) |

### Flutter 모바일의 `primary`

`primary`가 `null`이면, `flutterVerticalDetails` · `flutterHorizontalDetails`에 `controller`가 없고 `mainAxis` 방향의 `PrimaryScrollController`를 자동으로 이어받는 자리일 때 `true`처럼 동작합니다. Flutter가 화면(route)마다 두는 `PrimaryScrollController`는 Android · iOS · Fuchsia의 세로 스크롤에 자동으로 연결됩니다. 그 사이의 다른 스크롤 뷰가 먼저 이어받은 자리는 해당하지 않습니다.

현재 구현은 이렇게 연결된 주축에서도 스크롤바와 `initialOffset`을 컴포넌트 내부의 `controller`에 맡기는데, 이 `controller`에는 스크롤 위치가 붙지 않습니다. 그래서 다음이 생깁니다. `primary: true`를 직접 준 경우도 같습니다.

- 주축의 `initialOffset`이 적용되지 않습니다.
- `showScrollbar`가 `true`면 주축의 thumb을 끌 수 없습니다. 디버그 빌드에서는 스크롤할 때 `Scrollbar`의 `controller`에 연결된 스크롤 위치가 없다는 Flutter 오류가 보고됩니다.

`primary: false`를 주면 내부 `controller`가 스크롤을 맡아 두 문제가 생기지 않습니다. 화면의 `PrimaryScrollController`로 이 영역을 움직일 필요가 없다면 `primary: false`를 두세요.

### Web의 `hitTestBehavior`와 이벤트

- `opaque`와 `translucent`는 Web에서 같게 동작합니다.
- `deferToChild`는 뷰포트 루트에 `pointer-events: none`을 둡니다. 이 CSS 속성은 자식에게 상속되므로, 내용에서 `pointer-events: auto`를 직접 정하지 않은 요소는 누르기 · 휠 · 터치 입력을 받지 않습니다.
- `eventHandlers`에 넣은 `scroll` · `pointerdown` · `pointermove` · `pointerup` · `pointercancel`은 컴포넌트의 처리로 바뀌어 불리지 않습니다.

<a id="props-parameters"></a>

## API

`W`는 Flutter의 `Widget`, Web의 `Component`입니다. `Off`와 `Sz`는 [builder가 받는 값](#builder가-받는-값)의 위치 · 크기 타입입니다. 공통 파라미터는 두 플랫폼이 같은 이름을 쓰고, 길이는 논리 px입니다. 두 플랫폼 모두 `key`도 받습니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `builder` | `CoreScrollableBuilder<W, Off, Sz>` | 필수 | `(context, offset, viewportSize, child)`를 받아 스크롤 영역의 내용을 만듭니다. |
| `child` | `W?` | `null` | `builder`의 네 번째 인자로 그대로 넘깁니다. 스크롤 위치와 관계없는 부분을 매번 새로 만들지 않을 때 씁니다. |
| `mainAxis` | `CoreAxis` | `CoreAxis.vertical` | Flutter에서 `PrimaryScrollController`를 연결할 주축입니다. Web은 읽지 않습니다. |
| `verticalDetails` | `CoreScrollableDetails` | `CoreScrollableDetails.vertical()` | 세로 축의 `direction`과 `initialOffset`입니다. |
| `horizontalDetails` | `CoreScrollableDetails` | `CoreScrollableDetails.horizontal()` | 가로 축의 `direction`과 `initialOffset`입니다. |
| `diagonalDragBehavior` | `CoreDiagonalDragBehavior?` | `null` → `none` | [대각선 드래그](#대각선-드래그) 방식입니다. |
| `overscroll` | `bool?` | `null` → `false` | 끝을 넘는 스크롤의 처리입니다. 플랫폼마다 뜻이 다릅니다([플랫폼 차이](#플랫폼-차이)). |
| `clipBehavior` | Flutter `Clip?` · Web `CoreClip?` | `null` → `hardEdge` | 넘친 내용을 자르는 방식입니다. Web의 `CoreClip.none`은 스크롤도 끕니다. |
| `hitTestBehavior` | `CoreHitTestBehavior?` | `null` → `opaque` | 포인터 입력을 받는 방식입니다. |
| `keyboardDismissBehavior` | `CoreKeyboardDismissBehavior?` | `null` → `manual` | 끌어서 스크롤할 때 포커스(화면 키보드)를 해제할지 정합니다. |
| `showScrollbar` | `bool?` | `null` → `true` | 디자인 시스템 스크롤바를 보일지 정합니다. `false`여도 스크롤은 됩니다. |
| `semanticLabel` | `String?` | `null` | 뷰포트의 접근성 이름입니다. `null`이면 현재 로케일의 `scrollableClientLabel`을 씁니다. |

위의 동작 기본값은 **테마로 바꿀 수 없습니다**. `CoreScrollableClientTheme`은 겉모습을 담는 `style`만 갖습니다. `diagonalDragBehavior` · `overscroll` · `hitTestBehavior` · `keyboardDismissBehavior` · `showScrollbar`의 기본값은 `CoreScrollableClientContract`의 `static const`라 Flutter와 Web이 같은 값을 읽고, `clipBehavior`의 `hardEdge`는 각 플랫폼 코드에 있습니다.

값의 종류는 다음과 같습니다.

- `CoreAxis` — `horizontal` · `vertical`
- `CoreDiagonalDragBehavior` — `none` · `weightedEvent` · `weightedContinuous` · `free`
- `CoreClip` — `none` · `hardEdge` · `antiAlias` · `antiAliasWithSaveLayer`. Web에서는 뒤의 셋이 같습니다.
- `CoreHitTestBehavior` — `deferToChild` · `opaque` · `translucent`
- `CoreKeyboardDismissBehavior` — `manual` · `onDrag`

### Flutter 전용

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `flutterVerticalDetails` | `ScrollableDetails?` | `null` | 세로 축의 `controller` · `physics` · `decorationClipBehavior` 같은 Flutter 설정입니다. 방향은 `verticalDetails`의 값을 씁니다. 처음 만들 때 넘긴 `controller`를 계속 넘기는 동안에는 컴포넌트가 dispose하지 않습니다. 도중에 빼거나 새로 더하지 마세요(처음에 넘긴 뒤 빼면 컴포넌트가 dispose합니다). |
| `flutterHorizontalDetails` | `ScrollableDetails?` | `null` | 가로 축의 같은 설정입니다. 방향은 `horizontalDetails`의 값을 씁니다. |
| `primary` | `bool?` | `null` | 주축에 `PrimaryScrollController`를 쓸지 정합니다. `null`일 때의 동작은 [Flutter 모바일의 `primary`](#flutter-모바일의-primary)를 보세요. |
| `dragStartBehavior` | `DragStartBehavior?` | `null` → `DragStartBehavior.start` | Flutter 제스처에서 끌기의 시작 위치를 정하는 방식입니다. |

### Web 전용

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `id` | `String?` | 루트 `<div>`의 HTML id입니다. |
| `classes` | `String?` | 루트에 더하는 class입니다. |
| `css` | `Styles?` | 루트에 더하는 스타일입니다. |
| `attributes` | `Map<String, String>?` | 루트에 더하는 HTML 속성입니다. `role` · `aria-label` · `tabindex`도 덮어쓸 수 있습니다. |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | 이름으로 지정하는 이벤트 처리입니다. `scroll`과 네 가지 포인터 이벤트는 [불리지 않습니다](#web의-hittestbehavior와-이벤트). |
| `onKeyDown` | `UiKeyboardEventHandler?` | 컴포넌트의 키 처리보다 먼저 실행합니다. `preventDefault`하면 컴포넌트는 그 키로 스크롤하지 않습니다. |
| `onKeyUp` | `UiKeyboardEventHandler?` | `keyup` 이벤트입니다. |
| `onClick` | `UiMouseEventHandler?` | `click` 이벤트입니다. |
| `onMouseEnter` | `UiMouseEventHandler?` | `mouseenter` 이벤트입니다. |
| `onMouseLeave` | `UiMouseEventHandler?` | `mouseleave` 이벤트입니다. |

공통 Web 파라미터인 `onInput` · `onChange`는 생성자가 받지만 지금 코드에서는 불리지 않습니다. `input` · `change` 이벤트는 `eventHandlers`로 받습니다.

### `CoreScrollableDetails`

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `direction` | `CoreAxisDirection` | 생성자에 따름 | `up` · `down` · `left` · `right`. 기본 생성자에서는 필수입니다. |
| `initialOffset` | `double` | `0` | 이 축의 처음 스크롤 위치(논리 px)입니다. |

| 이름 있는 생성자 | `direction` |
| --- | --- |
| `CoreScrollableDetails.vertical()` | `down` |
| `CoreScrollableDetails.verticalReverse()` | `up` |
| `CoreScrollableDetails.horizontal()` | `right` |
| `CoreScrollableDetails.horizontalReverse()` | `left` |

### 테마

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `CoreComponentTheme.scrollableClient` | `CoreScrollableClientTheme?` | 앱의 `ScrollableClient`에 적용하는 테마 자리입니다. |
| `CoreScrollableClientTheme.style` | `CoreScrollableClientStyle?` | 스크롤바와 포커스 링의 값입니다. |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreScrollableClientStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `scrollbarThickness` | `double?` | Scrollbar thumb / track thickness override (logical px). `null` defers to [defaultScrollbarThickness]. |
| `scrollbarRadius` | `double?` | Scrollbar thumb / track corner radius override (logical px). `null` defers to [defaultScrollbarRadius]. |
| `scrollbarThumbColor` | `CoreColor?` | Scrollbar thumb colour override. `null` defers to [defaultScrollbarThumbColor]. |
| `scrollbarTrackColor` | `CoreColor?` | Scrollbar track colour override. `null` defers to [defaultScrollbarTrackColor]. |
| `focusOutlineStyle` | `CoreFocusOutlineStyle?` | Focus-ring override for the viewport itself. The viewport takes keyboard focus (it is scrollable by arrow keys), so it draws the shared ring — Flutter through `FocusOutline`, Web through a scoped `:focus-visible` `outline` rule. `null` (or any unset field on the slot) defers to [defaultFocusOutlineStyle]. |

<!-- STYLE_TABLE:END -->

<Note>

`ScrollableClient` 생성자에는 이 Style을 받는 파라미터가 없습니다. 표의 필드는 `CoreComponentTheme.scrollableClient`의 `style`로만 바꿉니다. 플랫폼마다 반영되는 범위는 [플랫폼마다 닿는 범위](#플랫폼마다-닿는-범위)를 보세요.

</Note>

## 관련 컴포넌트

<Cards columns="3">
<Card demo="scrollable-client/related-scroll-area" title="ScrollArea">

한 방향으로 스크롤하는 영역에 CoUI 스크롤바를 둡니다. [ScrollArea 보기](/components/scroll-area)

</Card>
<Card demo="scrollable-client/related-table" title="Table">

`offset.dx` · `offset.dy`를 `horizontalOffset` · `verticalOffset`에 넘겨 `frozenCells`(고정 행 · 열)를 만들 때 함께 씁니다. [Table 보기](/components/table)

</Card>
<Card demo="scrollable-client/related-resizable" title="Resizable">

사용자가 끌어서 크기를 조절하는 분할 칸입니다. [Resizable 보기](/components/resizable)

</Card>
</Cards>

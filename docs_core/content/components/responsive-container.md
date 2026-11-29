---
title: ResponsiveContainer
description: 최대 너비 제약과 수평 중앙 정렬을 제공하는 반응형 컨테이너
category: layout
platforms: [flutter, web]
related: [basic, hidden, breakpoint]
tags: [layout, container, responsive, breakpoint]
template: v2
source: layout/responsive_container
---

# ResponsiveContainer

<a id="live-preview"></a>

## 플레이그라운드

최대 폭 · 좌우 패딩 · 부모 폭을 바꿔 보며 컨테이너의 자리를 확인하고, 만들어진 코드를 복사하세요.

<Playground component="responsive-container" />

`ResponsiveContainer`는 최대 폭을 정하고, 상자를 가로 가운데에 놓고, 좌우에 패딩을 두는 레이아웃 래퍼입니다. 스스로는 색이나 테두리를 칠하지 않습니다. '부모 폭'은 컨테이너의 속성이 아니라 컨테이너를 감싼 부모의 폭이라 코드에는 나오지 않습니다.

<Note>

최대 폭 프리셋은 가장 좁은 것도 640이라, 폭을 비교하는 그림은 넓은 부모를 줄여 그린 축척 그림입니다. 윤곽선이 부모이고 색 상자가 `child`입니다. Flutter 그림은 실제 폭으로 그린 뒤 통째로 줄이고, Web 그림은 최대 폭과 좌우 패딩을 부모에 대한 백분율로 바꿔 그립니다.

</Note>

## 기본 사용법

페이지 본문 · 긴 글 · 폼 · 카드 목록의 바깥을 감쌀 때 씁니다. 최대 폭이 정해진 상자를 가로 가운데에 놓는 일(Flutter의 `ConstrainedBox`와 `Align`, CSS의 `max-width`와 좌우 `auto` 여백)과 좌우 패딩을 한 번에 맡깁니다. Tailwind의 `container` 유틸리티와 비슷한 자리입니다.

<Preview component="responsive-container" example="default" />

위 예제의 최대 폭은 `sm`(640)입니다. 미리보기 칸이 그보다 좁으면 컨테이너는 칸의 폭을 다 쓰고, 넓으면 640에서 멈춰 가운데에 놓입니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
ResponsiveContainer(
  maxWidth: CoreResponsiveContainerMaxWidth.sm,
  child: Card(
    cardStyle: const CoreCardStyle(
      padding: CoreEdgeInsets.all(CoreSpace.space16),
    ),
    child: Text('가운데에 놓인 최대 폭 콘텐츠예요.'),
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
ResponsiveContainer(
  maxWidth: CoreResponsiveContainerMaxWidth.sm,
  child: Card(
    child: div([Text('가운데에 놓인 최대 폭 콘텐츠예요.').bodyMedium.onSurface]),
  ),
)
```

  </TabItem>
</Tabs>

<a id="동작"></a>
<a id="동작-스펙-behavior"></a>

## 최대 폭

`maxWidth`는 숫자가 아니라 `CoreResponsiveContainerMaxWidth` 프리셋을 받습니다. `sm`부터 `xxl`까지의 값은 `CoreBreakpoint`에서 이름이 같은 단계의 폭과 같습니다. 아무 곳에서도 정하지 않으면 `xl`(1280)입니다.

| 프리셋 | 최대 폭 (논리 px) |
| --- | --- |
| `sm` | 640 |
| `md` | 768 |
| `lg` | 1024 |
| `xl` | 1280 (기본값) |
| `xxl` | 1536 |
| `full` | 제한 없음 |

<Preview demo="responsive-container/widths" />

위 그림은 폭 1600인 부모에 프리셋을 하나씩 넣은 것입니다. 상자의 폭이 보이도록 패딩은 0으로 두었습니다.

프리셋에 없는 폭은 `maxWidth`로 넘길 수 없습니다. Web은 `css`에 `max-width`를 직접 적으면 컴포넌트의 값보다 우선합니다. Flutter에는 그런 파라미터가 없으므로 `Align`과 `ConstrainedBox`로 직접 구성합니다.

### 폭이 정해지는 방식

컨테이너가 최대 폭과 비교하는 것은 화면 폭이 아니라 **부모가 내준 폭**입니다.

| 부모의 폭 | 컨테이너의 폭 |
| --- | --- |
| 최대 폭보다 넓음 | 최대 폭에서 멈춥니다. `centered`가 켜져 있으면 가운데에 놓여 남는 폭이 좌우로 같게 나뉩니다. |
| 최대 폭 이하 | 부모의 폭을 다 씁니다. 좌우 패딩은 그대로입니다. |
| 최대 폭이 `full` | 상한 없이 부모의 폭을 다 씁니다. 좌우 패딩은 그대로입니다. |

<Preview demo="responsive-container/parent" />

위의 두 컨테이너는 모두 `md`(768)이고 부모의 폭만 다릅니다. 패딩은 0으로 두었습니다.

최대 폭은 패딩을 포함한 상자의 폭입니다. 그래서 `child`가 받는 폭은 컨테이너의 폭에서 좌우 패딩을 뺀 값입니다. Web은 페이지의 `box-sizing`에 따라 달라지므로 [Web의 box-sizing](#web의-box-sizing)을 확인하세요.

부모의 폭이 고정돼 있거나 한도가 없으면 Flutter의 결과가 위 표와 달라질 수 있습니다. [배치](#배치)를 보세요.

<a id="responsivemaxwidth-tier별-max-width-override"></a>

## 화면 폭에 따른 최대 폭

`responsiveMaxWidth`에 `CoreBreakpointTier` 단계별 프리셋을 적으면 화면 폭의 단계에 따라 최대 폭이 바뀝니다. 좁은 화면에서는 제한 없이(`full`) 두고 넓은 화면에서만 폭을 제한하는 식입니다.

| 단계 | 화면 폭 |
| --- | --- |
| `mobile` | 768 미만 |
| `tablet` | 768 이상 1024 미만 |
| `desktop` | 1024 이상 |

이 경계는 [Breakpoint](/components/breakpoint)의 기본 경계이며, 이 컴포넌트에는 경계를 바꾸는 파라미터가 없습니다. 단계를 정하는 것은 부모의 폭이 아니라 화면(창)의 폭입니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
ResponsiveContainer(
  // 맵에 없는 단계(tablet)는 이 값을 씁니다.
  maxWidth: CoreResponsiveContainerMaxWidth.lg,
  responsiveMaxWidth: const {
    CoreBreakpointTier.mobile: CoreResponsiveContainerMaxWidth.full,
    CoreBreakpointTier.desktop: CoreResponsiveContainerMaxWidth.xl,
  },
  child: Card(
    cardStyle: const CoreCardStyle(
      padding: CoreEdgeInsets.all(CoreSpace.space16),
    ),
    child: Text('화면 폭의 단계에 따라 최대 폭이 바뀌어요.'),
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
ResponsiveContainer(
  // 맵에 없는 단계(tablet)는 이 값을 씁니다.
  maxWidth: CoreResponsiveContainerMaxWidth.lg,
  responsiveMaxWidth: const {
    CoreBreakpointTier.mobile: CoreResponsiveContainerMaxWidth.full,
    CoreBreakpointTier.desktop: CoreResponsiveContainerMaxWidth.xl,
  },
  child: Card(
    child: div([
      Text('화면 폭의 단계에 따라 최대 폭이 바뀌어요.').bodyMedium.onSurface,
    ]),
  ),
)
```

  </TabItem>
</Tabs>

- 지금 단계가 맵에 있으면 그 프리셋을 씁니다. 없으면 그 단계만 `maxWidth`를 쓰고, `maxWidth`도 없으면 [값이 정해지는 순서](#값이-정해지는-순서)에 따라 스타일 · 테마의 값, 마지막으로 `xl`을 씁니다. 일부 단계만 적어도 됩니다.
- `responsiveMaxWidth`를 생성자 · 스타일 · 테마 어디에도 두지 않으면(기본) 화면 폭을 읽지 않고 `maxWidth`만 씁니다.
- 고른 프리셋은 `maxWidth`처럼 부모의 폭과 비교합니다.

### 화면 폭이 바뀔 때

| 플랫폼 | 동작 |
| --- | --- |
| Flutter | `MediaQuery`의 화면 폭을 읽습니다. 폭이 바뀌면 컨테이너가 다시 그려집니다. |
| Jaspr Web | 컨테이너를 그리는 시점의 `window.innerWidth`를 읽습니다. 컨테이너는 창 크기 변화를 스스로 듣지 않아, 다른 이유로 다시 그려지기 전에는 마지막으로 정한 최대 폭이 남습니다. 서버 렌더는 창 폭을 알 수 없어 `mobile` 단계로 정합니다. |

Web에서 창 크기를 따라가야 하면, 브라우저에서 실행되는 상위 컴포넌트가 창 크기 변화를 듣고 다시 그리게 합니다. 서버에서만 그리는 정적인 부분에는 적용되지 않습니다. `listenForViewportResize`는 구독을 해제하는 함수를 돌려줍니다.

<Code language="dart" title="Web — 창 크기를 따라 다시 그리기">
class LivePageFrame extends StatefulComponent {
  const LivePageFrame({required this.child, super.key});

  final Component child;

  @override
  State<LivePageFrame> createState() => _LivePageFrameState();
}

class _LivePageFrameState extends State<LivePageFrame> {
  void Function()? _stopListening;

  @override
  void initState() {
    super.initState();
    _stopListening = listenForViewportResize(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _stopListening?.call();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    return ResponsiveContainer(
      responsiveMaxWidth: const {
        CoreBreakpointTier.mobile: CoreResponsiveContainerMaxWidth.full,
        CoreBreakpointTier.desktop: CoreResponsiveContainerMaxWidth.xl,
      },
      child: component.child,
    );
  }
}
</Code>

## 패딩

`padding`을 어디에서도 정하지 않으면 좌우는 `CoreSpace.space16`, 위아래는 0입니다.

<Preview demo="responsive-container/padding" />

위 그림은 줄이지 않은 실제 크기입니다. 윤곽선이 부모이고, 부모가 기본 최대 폭 `xl`보다 좁아 컨테이너는 부모의 폭을 다 씁니다.

- `padding`을 주면 기본값에 더하지 않고 **통째로 바꿉니다.** 그래서 `CoreEdgeInsets.symmetric(vertical: …)`처럼 위아래만 적으면 좌우 패딩이 0이 됩니다.
- 네 변을 모두 적용합니다. `CoreEdgeInsets.all`이나 `CoreEdgeInsets.only(top: …)`에 적은 위아래 값도 들어갑니다.
- `CoreEdgeInsets.directional`(start · end)은 받지 못합니다. 두 플랫폼 모두 컨테이너를 그릴 때 `ArgumentError`가 납니다. 좌우를 따로 정하려면 `CoreEdgeInsets.only`나 `CoreEdgeInsets.fromLTRB`를 씁니다.

<a id="사용-시기"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

하나의 콘텐츠에 최대 폭과 가운데 정렬을 줄 때 씁니다. 클릭 · 선택 · 상태 변화를 알리는 콜백은 따로 없습니다.

### 언제 쓰나

- 넓은 모니터에서 본문이 읽기 좋은 폭을 넘지 않게 할 때
- 폼 · 카드 목록 · 블로그 글의 바깥 경계를 둘 때
- 좌우 여백을 일관되게 두고 싶을 때(기본 `CoreSpace.space16`)

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 단계에 맞춰 남는 폭을 좌우 패딩으로 계산해 `builder`에 넘길 때 | [StageContainer](/components/stage-container) |
| 자식들을 화면 폭의 단계에 따라 가로 · 세로로 바꿔 놓을 때 | [ResponsiveRowColumn](/components/responsive-row-column) |
| 여러 칸을 열로 나눠 배치할 때 | [ResponsiveGrid](/components/responsive-grid) |
| 담고 있는 부모의 폭에 따라 위젯 자체를 보이거나 바꿀 때 | [MediaQuery](/components/media-query) |
| 지금 화면의 단계만 알면 될 때 | [Breakpoint](/components/breakpoint) |

<a id="do"></a>

### 내용에 맞는 프리셋

기본값 `xl`(1280)은 일반적인 페이지 폭에 맞춘 값입니다. 긴 글이나 폼은 한 줄이 너무 길어지지 않게 `sm` · `md`를 고릅니다. 카드 그리드 · 대시보드처럼 가로 공간이 많이 필요한 콘텐츠에는 `xl`보다 넓은 `xxl`이 더 잘 맞습니다.

<Split>

<Code language="dart" title="글과 폼은 좁게">
ResponsiveContainer(
  maxWidth: CoreResponsiveContainerMaxWidth.sm,
  child: form,
)
</Code>

<Code language="dart" title="카드 그리드는 기본값보다 넓게">
ResponsiveContainer(
  maxWidth: CoreResponsiveContainerMaxWidth.xxl,
  child: cardGrid,
)
</Code>

</Split>

<a id="dont"></a>

### 가운데 본문에는 centered를 끄지 않기

넓은 화면에서 가운데에 놓인 본문을 원하면 `centered`를 적지 않습니다(기본 `true`). 끈 컨테이너가 어디에 놓이는지는 [배치](#배치)를 보세요.

<Split>

<Code language="dart" title="이렇게 하세요">
ResponsiveContainer(
  maxWidth: CoreResponsiveContainerMaxWidth.md,
  child: pageBody,
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 가운데에 놓일 본문인데 가운데 정렬을 껐습니다.
ResponsiveContainer(
  maxWidth: CoreResponsiveContainerMaxWidth.md,
  centered: false,
  child: pageBody,
)
</Code>

</Split>

## 배치

### 가운데 정렬

`centered`(기본 `true`)는 가로 가운데 정렬입니다.

<Preview demo="responsive-container/centered" />

위 그림은 둘 다 폭 1600인 부모 안의 `md`이고 패딩은 0입니다. Flutter의 아래쪽 그림은 `Align`으로 감싸 그렸습니다. 그림의 부모가 폭을 고정하므로, 감싸지 않으면 [최대 폭이 적용되지 않습니다](#flutter에서-부모의-조건).

| `centered` | Flutter | Jaspr Web |
| --- | --- | --- |
| `true` | `Align(alignment: Alignment.topCenter)`를 더합니다. | 좌우 `margin`을 `auto`로 둡니다. |
| `false` | `Align`을 더하지 않습니다. 위치는 부모의 정렬이 정합니다. 예를 들어 `Column`의 기본 정렬에서는 그대로 가운데에 보입니다. | 좌우 `margin`을 붙이지 않습니다. 일반 블록 부모에서는 글이 시작하는 쪽에 붙고, flex · grid 부모에서는 부모의 정렬을 따릅니다. |

왼쪽에 놓으려면 다음처럼 적습니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
Align(
  alignment: AlignmentDirectional.topStart,
  child: ResponsiveContainer(
    maxWidth: CoreResponsiveContainerMaxWidth.md,
    centered: false,
    child: pageBody,
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
// 일반 블록 부모 안에서
ResponsiveContainer(
  maxWidth: CoreResponsiveContainerMaxWidth.md,
  centered: false,
  child: pageBody,
)
```

  </TabItem>
</Tabs>

### Flutter에서 부모의 조건

Flutter의 컨테이너는 부모가 주는 폭 · 높이의 조건에 따라 결과가 달라집니다.

| 부모의 조건 | `centered: true` | `centered: false` |
| --- | --- | --- |
| 폭에 한도만 있음 (`Column`의 기본 정렬 등) | 한도 안에서 최대 폭까지 넓어지고 가운데에 놓입니다. | 한도 안에서 최대 폭까지 넓어지고, 위치는 부모가 정합니다. |
| 폭이 고정됨 (세로 `ListView`의 항목, `CrossAxisAlignment.stretch`인 `Column`, 폭을 정한 `SizedBox`) | 최대 폭이 적용되고 가운데에 놓입니다. | **최대 폭이 적용되지 않고** 부모의 폭이 됩니다. |
| 폭에 한도가 없음 (`Row`의 자식, 가로 스크롤) | 프리셋의 폭이 됩니다. `full`은 레이아웃 오류가 납니다. | `centered: true`와 같습니다. |
| 높이에 한도가 있음 (`Center`, 높이를 정한 `SizedBox`) | 컨테이너가 높이의 한도를 모두 차지하고 `child`는 위쪽에 놓입니다. `Center`로 감싸도 세로 가운데에 놓이지 않습니다. | `Align`이 없어 부모의 높이 조건이 위아래 패딩을 뺀 채 `child`까지 내려갑니다. |

`Row` 안에서는 프리셋의 폭이 `Row`보다 넓으면 넘칩니다. `Expanded`로 감싸 폭을 정해 주세요. `Expanded`는 폭을 고정하므로, 이때 `centered: false`인 컨테이너는 표의 '폭이 고정됨'처럼 최대 폭을 쓰지 않습니다.

Web의 컨테이너는 높이를 따로 정하지 않습니다. 높이는 CSS 배치 규칙을 따르며, 일반 블록 부모에서는 내용의 높이입니다.

## 테마와 스타일

컨테이너에는 색이나 모서리 같은 겉모습 값이 없습니다. 스타일의 필드는 최대 폭, 화면 단계별 최대 폭, 가운데 정렬, 패딩 넷입니다. 컨테이너 하나는 `responsiveContainerStyle`로, 앱 전체는 테마로 바꿉니다.

<Split>

<Code language="dart" title="컨테이너 하나">
ResponsiveContainer(
  responsiveContainerStyle: const CoreResponsiveContainerStyle(
    maxWidth: CoreResponsiveContainerMaxWidth.md,
    horizontalPadding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space24),
  ),
  child: pageBody,
)
</Code>

<Code language="dart" title="앱 전체 기본값 바꾸기">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: const CoreComponentTheme(
    responsiveContainer: CoreResponsiveContainerTheme(
      style: CoreResponsiveContainerStyle(
        maxWidth: CoreResponsiveContainerMaxWidth.lg,
        horizontalPadding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space24),
      ),
    ),
  ),
)
</Code>

</Split>

### 값이 정해지는 순서

뒤로 갈수록 우선합니다. 필드마다 따로 정해집니다. 패딩은 생성자에서는 `padding`, 스타일에서는 `horizontalPadding`이라는 이름입니다.

```text
디자인 시스템 기본값                               // xl · 가운데 정렬 · 좌우 16
  → CoreComponentTheme.responsiveContainer.style  // 앱 전체
  → responsiveContainerStyle                      // 컨테이너 하나
  → maxWidth · centered · padding                 // 생성자에 직접 적은 값
```

최대 폭에는 한 단계가 더 있습니다. `responsiveMaxWidth`는 생성자, `responsiveContainerStyle`, 테마의 순서로 값이 있는 첫 번째 **맵 하나를 통째로** 고릅니다. 맵끼리 단계별로 합치지 않습니다. 고른 맵에 지금 단계가 있으면 위 순서로 정한 `maxWidth`보다 우선합니다. 그래서 테마에 `responsiveMaxWidth`를 두면, 컨테이너에 `maxWidth`를 직접 적어도 맵에 있는 단계에서는 맵의 값이 쓰입니다.

### 빠른 덮어쓰기

이미 만든 컨테이너에 `withStyle`로 스타일을 덧붙일 수 있습니다. 덧붙인 값은 `responsiveContainerStyle`에 합쳐지고, 겹치는 필드는 뒤에 붙인 값이 이깁니다. 생성자에 직접 적은 값은 짝이 되는 스타일 필드보다 우선합니다. 예를 들어 생성자에 `maxWidth`를 적은 컨테이너는 `withStyle`의 `maxWidth`로는 바뀌지 않습니다.

<Preview component="responsive-container" example="chain" />

```dart
ResponsiveContainer(child: pageBody).withStyle(
  const CoreResponsiveContainerStyle(
    maxWidth: CoreResponsiveContainerMaxWidth.sm,
    centered: true,
    horizontalPadding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space24),
  ),
)
```

<a id="접근성-accessibility"></a>

## 접근성

최대 폭 · 가운데 정렬 · 패딩만 맡는 상자라 보조 기술에 더하는 것이 없습니다.

### 역할

없음. 두 플랫폼 모두 컨테이너가 스스로 붙이는 역할이 없습니다.

| 플랫폼 | 그리는 것 |
| --- | --- |
| Flutter | `ConstrainedBox` 안에 전체 폭 `SizedBox`와 `Padding`을 두고, 가운데 정렬이면 바깥에 `Align`을 더합니다. `Semantics`를 붙이지 않습니다. |
| Jaspr Web | `<main>` · `<section>` 같은 의미 요소가 아니라 `<div>` 하나입니다. `role` · `aria-*`를 스스로 붙이지 않고, 직접 넘긴 `attributes`는 그대로 붙입니다. |

그래서 페이지의 바깥 틀로 써도 랜드마크 목록에 나타나지 않습니다. 이 영역을 랜드마크로 만들려면 직접 붙여야 합니다. 본문 랜드마크는 한 화면에 하나만 둡니다. CoUI `Scaffold`의 본문 안에서는 따로 붙이지 않습니다. Scaffold가 이미 본문(main) 랜드마크를 붙입니다(`mainLandmark`의 기본값은 `true`). 아래는 그런 틀이 없는 화면에서 본문 랜드마크를 붙이는 예입니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
import 'package:flutter/semantics.dart' show SemanticsRole;

Semantics(
  container: true,
  role: SemanticsRole.main,
  label: '본문',
  child: ResponsiveContainer(child: pageBody),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
ResponsiveContainer(
  attributes: const {'role': 'main'},
  child: pageBody,
)
```

  </TabItem>
</Tabs>

### 키보드

없음. 컨테이너가 처리하는 키가 없습니다.

### 스크린 리더

컨테이너가 더하는 이름 · 설명이 없고, `child`의 내용이 읽힙니다. 화면 폭의 단계가 바뀌어 최대 폭이 달라져도 **알림이 없습니다.** 레이아웃의 변화는 눈에만 보입니다.

### 포커스 관리

없음. 컨테이너는 포커스를 받지 않습니다. Flutter에는 `FocusNode` · `Focus` · `FocusScope`가 없고, Web은 스스로 `tabindex`를 붙이지 않아 Tab 순서에 끼어들지 않습니다. 이름에 '반응형'이 있지만 화면 폭의 단계는 그릴 때 폭을 읽어 정할 뿐이고, 조작할 수 있는 요소가 생기지 않습니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| 공통 | 랜드마크 역할이 없습니다. `Scaffold` 없이 페이지 본문의 래퍼로 쓴다면 [역할](#역할)의 예처럼 직접 붙여야 합니다. |
| Flutter | 생성자에 `attributes`나 시맨틱 파라미터가 없어 바깥을 `Semantics`로 감싸야 합니다. Web은 `attributes`로 줄 수 있어 두 플랫폼의 방법이 다릅니다. |
| 공통 | 포커스 관리, 키보드 조작, 레이아웃 변화 알림이 없습니다. |

동작 줄이기 · 고대비 · 색 강제 모드처럼 모든 컴포넌트에 공통인 항목은 [전역 접근성 축](/accessibility)에 있습니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

생성자의 이름과 최대 폭 프리셋은 두 플랫폼이 같습니다. 길이를 계산하고 그리는 방식은 각 플랫폼을 따르므로, 같은 숫자만으로 마지막 픽셀까지 같다고 보지는 마세요.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 그리는 방식 | `ConstrainedBox` · 전체 폭 `SizedBox` · `Padding`. `centered`면 `Align(topCenter)`를 더합니다. | `div` 하나에 `w-full` 클래스와 인라인 `max-width` · `padding`. `centered`면 좌우 `margin: auto`를 더합니다. |
| 최대 폭의 길이 | 프리셋의 값에 `theme.scaling`을 곱한 논리 px | 프리셋의 값을 16으로 나눈 `rem`(`full`은 `100%`). 브라우저의 루트 글자 크기를 따릅니다. |
| 패딩과 밀도 | `compact` · `spacious` 밀도는 4보다 큰 값을 4px 격자의 단계로 옮기고, 그 뒤 `theme.scaling`을 곱합니다. | `CoreSpace` 단계의 값은 `--coui-space-*` 변수라 밀도를 따릅니다. 단계 밖의 값은 `rem` 그대로라 밀도가 닿지 않습니다. |
| 최대 폭과 패딩 | 패딩은 늘 최대 폭 안쪽입니다. | 페이지가 `box-sizing: border-box`일 때 안쪽입니다. [아래](#web의-box-sizing)를 보세요. |
| 폭이 고정된 부모 + `centered: false` | 최대 폭이 적용되지 않습니다. | 최대 폭이 적용됩니다. |
| 높이에 한도가 있는 부모 + `centered: true` | 높이의 한도를 모두 차지합니다. | 컨테이너는 높이를 정하지 않습니다. |
| 폭에 한도가 없는 부모 | 프리셋의 폭. `full`은 레이아웃 오류입니다. | CSS 배치 규칙을 따릅니다. |
| `responsiveMaxWidth`가 읽는 폭 | `MediaQuery`의 화면 폭. 바뀌면 다시 그립니다. | 그릴 때의 `window.innerWidth`. 창 크기 변화는 스스로 듣지 않고, 서버 렌더는 `mobile` 단계입니다. |
| 웹 전용 파라미터 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers` |

### Web의 box-sizing

컨테이너는 `box-sizing`을 정하지 않습니다. 킷의 Tailwind 설정(`ThemeConfig.tailwindConfig`)은 Tailwind의 기본 초기화(preflight)를 끄므로, 페이지에 `border-box` 초기화가 따로 없으면 브라우저 기본값인 `content-box`가 됩니다. 이때는 좌우 패딩이 `width: 100%`와 `max-width`의 **바깥**에 더해집니다. standard 밀도의 기본 패딩이면 컨테이너가 최대 폭보다 32px 넓어지고, 일반 블록 부모가 좁으면 부모를 32px 넘어 가로 스크롤이 생길 수 있습니다. 페이지에 다음 초기화를 두세요.

```css
*, *::before, *::after {
  box-sizing: border-box;
}
```

<a id="레거시-vs-통일-비교-migration-notes"></a>

### `Container`에서 옮기기

CoUI Web 패키지에는 `Container`라는 이름의 컴포넌트가 없습니다. 최대 폭 래퍼의 이름은 두 플랫폼 모두 `ResponsiveContainer`입니다. 크기 · 여백 · 장식을 함께 정하는 Flutter의 `Container` 위젯과 이름이 겹치지 않고, 반응형 최대 폭 상자라는 성격이 이름에 드러납니다. 예전 코드가 CoUI Web의 `Container`를 최대 폭 래퍼로 쓰고 있다면 클래스 이름을 `ResponsiveContainer`로 바꾸고, 넘기던 파라미터가 [API](#api) 표의 이름 · 타입과 맞는지 확인하세요.

<a id="props"></a>
<a id="props-parameters"></a>

## API

### 생성자

Flutter와 Jaspr Web이 같은 이름을 씁니다. `null`로 둔 값은 [값이 정해지는 순서](#값이-정해지는-순서)에 따라 스타일 · 테마의 값을 쓰고, 어디에도 없으면 표의 기본값을 씁니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | Flutter `Widget`, Web `Component` | 필수 | 감싸는 콘텐츠 |
| `maxWidth` | `CoreResponsiveContainerMaxWidth?` | `null` (`xl`) | 최대 폭 프리셋. `sm`(640) · `md`(768) · `lg`(1024) · `xl`(1280) · `xxl`(1536) · `full`(제한 없음) |
| `responsiveMaxWidth` | `Map<CoreBreakpointTier, CoreResponsiveContainerMaxWidth>?` | `null` (쓰지 않음) | 화면 폭의 단계별 최대 폭. 맵에 없는 단계는 `maxWidth`를 씁니다. |
| `centered` | `bool?` | `null` (`true`) | 가로 가운데 정렬 |
| `padding` | `CoreEdgeInsets?` | `null` (좌우 `CoreSpace.space16`) | 안쪽 패딩. 네 변의 값을 모두 적용합니다. `CoreEdgeInsets.directional`은 받지 못합니다. |
| `responsiveContainerStyle` | `CoreResponsiveContainerStyle?` | `null` | 컨테이너 하나의 스타일 |

두 플랫폼 모두 `key`를 받고 `const` 생성자입니다. Web은 바깥 `div`에 붙는 `id` · `classes` · `css` · `attributes` · `eventHandlers`도 받습니다. `classes`는 컴포넌트의 클래스에 덧붙고, `css`는 컴포넌트의 인라인 스타일보다 우선합니다.

### 그 밖의 멤버

| 이름 | 설명 |
| --- | --- |
| `withStyle(CoreResponsiveContainerStyle patch)` | `responsiveContainerStyle`에 `patch`를 합친 사본을 돌려줍니다. 겹치는 필드는 `patch`가 이깁니다. |
| `copyWith({...})` | 넘긴 값만 바꾼 사본을 만듭니다. `null`을 넘긴 값은 지금 값을 유지합니다. Web은 `id` · `classes` · `css` · `attributes` · `eventHandlers`도 바꿀 수 있습니다. |

### 테마와 기본값

| 이름 | 타입 · 값 | 설명 |
| --- | --- | --- |
| `CoreComponentTheme.responsiveContainer` | `CoreResponsiveContainerTheme?` | 이 컴포넌트의 테마 자리 |
| `CoreResponsiveContainerTheme.style` | `CoreResponsiveContainerStyle?` | 앱의 모든 컨테이너에 적용하는 스타일 |
| `CoreResponsiveContainerStyle.defaultMaxWidth` | `CoreResponsiveContainerMaxWidth.xl` | 최대 폭의 기본값 |
| `CoreResponsiveContainerStyle.defaultCentered` | `true` | 가운데 정렬의 기본값 |
| `CoreResponsiveContainerStyle.defaultHorizontalPadding` | 좌우 `CoreSpace.space16` | 패딩의 기본값 |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreResponsiveContainerStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `maxWidth` | `CoreResponsiveContainerMaxWidth?` | Max-width preset. |
| `centered` | `bool?` | Whether the container is horizontally centred inside its parent. |
| `horizontalPadding` | `CoreEdgeInsets?` | Horizontal padding. |

<!-- STYLE_TABLE:END -->

<Note>

위 표에는 `responsiveMaxWidth` 필드가 빠져 있습니다. `CoreResponsiveContainerStyle`에는 `responsiveMaxWidth` 필드도 있어 필드는 모두 넷입니다. 이 필드의 타입은 `CoreBreakpointTier`를 키로, `CoreResponsiveContainerMaxWidth`를 값으로 갖는 nullable `Map`입니다. 또 `horizontalPadding`은 이름이나 설명과 달리 네 변의 값을 모두 적용합니다.

</Note>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="responsive-container/related-responsive-grid" title="ResponsiveGrid" href="/components/responsive-grid" more="ResponsiveGrid 보기">

여러 칸을 열로 나눠 놓습니다. 콘텐츠 하나의 최대 폭만 정할 때는 ResponsiveContainer를 씁니다.

</Card>
<Card demo="responsive-container/related-responsive-row-column" title="ResponsiveRowColumn" href="/components/responsive-row-column" more="ResponsiveRowColumn 보기">

화면 폭의 단계에 따라 자식들을 가로나 세로로 놓습니다.

</Card>
</Cards>

앞뒤 슬롯 사이에 제목 · 부제목 · 내용을 세로로 쌓아 한 줄에 놓는 틀은 [Basic](/components/basic)이고, `hidden` 값에 따라 자식을 접었다 펴는 래퍼는 [Hidden](/components/hidden)입니다.

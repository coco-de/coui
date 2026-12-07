---
title: Resizable
description: 드래그로 패널 크기를 조절할 수 있는 분할 패널 컴포넌트
category: layout
platforms: [flutter, web]
related: [divider]
tags: [resizable, split, panel, layout]
template: v2
source: layout/resizable
---

# Resizable

<a id="live-preview"></a>

## 플레이그라운드

방향, 드래그 핸들, 선 숨기기를 바꿔 보며 확인하고, 만들어진 코드를 복사하세요. 구분선을 끌거나, `Tab` 으로 구분선에 옮겨 간 뒤 화살표 키를 누르면 크기가 바뀝니다.

<Playground component="resizable" />

`Resizable`은 `panes`의 패널 사이마다 구분선을 두고, 구분선을 옮겨 양옆 두 패널의 크기를 바꿉니다. `initialSize` · `minSize` · `maxSize`와 `onResize`가 넘기는 값은 모두 `Resizable` 전체에 대한 비율(0.0~1.0)이며 논리 픽셀이 아닙니다.

<Note>

미리보기의 테두리 상자는 `Resizable`이 차지하는 범위를 보여 주려고 둔 것이라 코드에는 없습니다. `Resizable`은 부모를 채우므로 [부모의 크기](#부모의-크기)를 정해야 합니다. Web 미리보기에서 `optionalDivider`를 켜면 포인터를 올리거나 키보드 포커스를 줘도 선이 나타나지 않고, 끄는 동안에만 보입니다. [선 숨기기](#선-숨기기)를 보세요.

</Note>

<a id="기본-사용법-basic-usage"></a>

### 기본 코드

`panes`에 `CoreResizablePaneData`를 놓이는 순서대로 넘깁니다. 아래 코드는 크기가 정해진 부모 안에 둡니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
// 좌우 분할
Resizable(
  panes: [
    CoreResizablePaneData(
      content: SidebarPanel(),
      initialSize: 0.3,
    ),
    CoreResizablePaneData(
      content: MainContentPanel(),
      initialSize: 0.7,
    ),
  ],
)
```

```dart
// 상하 분할 (최소 · 최대 제한 포함)
Resizable(
  direction: CoreResizableDirection.vertical,
  onResize: (sizes) => saveLayout(sizes),
  panes: [
    CoreResizablePaneData(
      content: EditorPanel(),
      initialSize: 0.6,
      minSize: 0.2,
    ),
    CoreResizablePaneData(
      content: TerminalPanel(),
      initialSize: 0.4,
      minSize: 0.1,
      maxSize: 0.6,
    ),
  ],
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
// 좌우 분할
Resizable(
  panes: [
    CoreResizablePaneData<Component>(
      content: div(
        [Text('사이드바').bodyMedium.onSurface],
        classes: 'flex items-center justify-center h-full',
      ),
      initialSize: 0.3,
    ),
    CoreResizablePaneData<Component>(
      content: div(
        [Text('메인 콘텐츠').bodyMedium.onSurface],
        classes: 'flex items-center justify-center h-full',
      ),
      initialSize: 0.7,
    ),
  ],
)
```

```dart
// 상하 분할
Resizable(
  direction: CoreResizableDirection.vertical,
  panes: [
    CoreResizablePaneData<Component>(
      content: div([Text('에디터').bodyMedium.onSurface]),
      initialSize: 0.6,
    ),
    CoreResizablePaneData<Component>(
      content: div([Text('터미널').bodyMedium.onSurface]),
      initialSize: 0.4,
    ),
  ],
)
```

  </TabItem>
</Tabs>

## 구조

패널은 구분선 자리를 따로 비우지 않고 맞붙습니다. 구분선과 손잡이는 패널 경계 위에 겹쳐 놓여 레이아웃 폭을 차지하지 않습니다. 아래 그림은 `showDragHandle: true`인 좌우 분할입니다.

<Anatomy demo="resizable/anatomy">
<AnatomyItem part="container" name="Container">

`Resizable`이 차지하는 영역입니다. 패널을 `direction` 방향으로 놓습니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part='resizable-pane']" side="top" name="pane">

`CoreResizablePaneData.content`에 넣은 패널 내용입니다.

</AnatomyItem>
<AnatomyItem select="[role=separator]" side="top" name="divider">

패널 경계에 놓이는 구분선의 잡는 영역입니다. 끌기와 키보드 포커스를 받습니다. 패널이 n개면 구분선은 n-1개이고, 패널이 하나면 없습니다.

</AnatomyItem>
<AnatomyItem select="[role=separator] > div:first-child" side="left" name="line">

경계에 그리는 선입니다. 평상시 두께는 1입니다.

</AnatomyItem>
<AnatomyItem select="[role=separator] > div:last-child" side="right" name="handle">

`showDragHandle: true`일 때만 그리는 알약 모양 손잡이입니다. 안의 점 아이콘은 `LucideIcons.gripVertical`이고, 좌우 분할에서는 90° 돌려 그립니다.

</AnatomyItem>
</Anatomy>

<a id="수직-분할"></a>

## 방향

`direction`은 패널을 나누는 방향입니다. 타입은 `CoreResizableDirection`이고 기본값은 `horizontal`입니다.

<VariantRow name="horizontal" component="resizable" props="direction=horizontal">

패널을 좌우로 놓습니다. 구분선은 세로선이고 좌우로 움직입니다.

</VariantRow>

<VariantRow name="vertical" component="resizable" props="direction=vertical">

패널을 위아래로 놓습니다. 구분선은 가로선이고 위아래로 움직입니다.

</VariantRow>

```dart
Resizable(
  direction: CoreResizableDirection.vertical,
  panes: panes,
)
```

화면에 있는 `Resizable`의 `direction`만 바꾸면 사용자가 맞춘 비율과 패널 내용의 상태가 그대로 남고, 같은 비율을 새 방향에 적용합니다.

<a id="드래그-핸들-터치"></a>

## 드래그 핸들

`showDragHandle: true`는 패널 경계 위에 알약형 그랩 핸들을 띄웁니다. 선은 얇게 두어 콘텐츠 영역을 넓게 쓰고, 핸들은 콘텐츠 위에 떠서 터치로 잡기 쉽도록 넓은 영역을 갖습니다.

<Preview demo="resizable/drag-handle" />

```dart
Resizable(
  showDragHandle: true,
  panes: panes,
)
```

| 항목 | `false` (기본) | `true` |
| --- | --- | --- |
| 보이는 것 | 얇은 선 | 선과 알약형 손잡이. 좌우 분할은 폭 16 · 높이 40, 상하 분할은 폭 40 · 높이 16 |
| 잡는 영역의 두께 | 8 | 24 |
| 두께를 바꾸는 필드 | `dividerHitExtent` | `handleHitExtent` |
| 맞는 입력 | 마우스처럼 정밀한 포인터 | 터치 |

- 잡는 영역은 손잡이 모양만이 아니라 구분선 전체 길이를 따라 이어지는 띠입니다.
- `Resizable`은 플랫폼을 보고 이 값을 자동으로 바꾸지 않습니다. 터치로 쓰는 화면에서는 직접 켜세요.
- Web에서 터치로 끄는 동작에는 [알려진 제약](#알려진-제약)이 있습니다.

## 패널 비율

패널은 셋 이상도 놓을 수 있고, 구분선은 경계마다 하나씩 생깁니다.

<Preview demo="resizable/three-panes" />

```dart
Resizable(
  panes: [
    CoreResizablePaneData(
      content: NavigationPane(),
      initialSize: 0.25,
      minSize: 0.15,
    ),
    CoreResizablePaneData(
      content: EditorPane(),
      initialSize: 0.5,
      minSize: 0.3,
    ),
    CoreResizablePaneData(
      content: InspectorPane(),
      initialSize: 0.25,
      minSize: 0.15,
    ),
  ],
)
```

- 구분선을 옮기면 양옆 두 패널의 크기만 바뀝니다. 두 패널의 합은 그대로라 다른 패널은 움직이지 않습니다.
- 구분선이 갈 수 있는 범위는 앞 패널과 뒤 패널의 `minSize` · `maxSize`를 함께 만족하는 구간입니다. 범위를 넘게 끌면 한계 값에서 멈춥니다.
- `minSize`가 없는 패널은, 이웃 패널의 `maxSize`가 막지 않으면 크기가 0이 될 때까지 줄일 수 있습니다.

### 크기 정규화 — 선언은 의도이지 결과가 아니다

`panes`는 손으로 쓰는 값이라 숫자가 서로 모순될 수 있습니다. 비율의 합이 1이 아니거나, `initialSize`가 자기 `minSize` · `maxSize` 밖이거나, 최소값들이 전체보다 큰 공간을 요구하는 경우입니다. 어느 쪽이든 **그리기 전에 정규화**하므로, 화면에 그리는 비율과 스크린 리더에 알리는 비율이 같은 값에서 나옵니다.

| 선언 | 실제 레이아웃 |
| --- | --- |
| `[0.3 \| 0.3]` (합 0.6) | `[0.5 \| 0.5]`. 합이 전체가 되도록 맞춥니다. |
| `[0.3 minSize .5 \| 0.7]` | `[0.5 \| 0.5]`. 최소값까지 올리고 그만큼 이웃이 줄어듭니다. |
| `[0.9 maxSize .6 \| 0.1]` | `[0.6 \| 0.4]`. 최대값까지 내리고 그만큼 이웃이 늘어납니다. |
| `[0.5 minSize .5 \| 0.5 minSize .6]` | 두 최소값이 110%를 요구하므로 같은 비율로 줄여 약 `[0.45 \| 0.55]`로 놓습니다. 두 값이 최소값이 되어 구분선은 움직일 여지가 없습니다. |

- 최대값의 합이 전체를 채우지 못하면 최대값도 같은 비율로 늘립니다.
- 유한한 `minSize` · `maxSize`는 0~1 범위로 맞춥니다. `maxSize`가 `minSize`보다 작으면 `minSize`까지 올립니다. 제한이 없으면 값을 생략합니다. `double.infinity`처럼 유한하지 않은 값은 0으로 다루므로, `maxSize`에 주면 그 패널은 `minSize`보다 커지지 않습니다.
- `initialSize`의 기본값은 0.5입니다. 합이 1이 되도록 나누므로, 세 패널 모두 생략하면 3분의 1씩 놓입니다. 0 이하인 값은 0으로 보고, 모든 값이 0 이하면 똑같이 나눕니다.

### onResize 로 크기 저장하기

`onResize`는 패널 순서대로 담은 전체 비율 목록을 넘깁니다. 이 값도 정규화된 비율이라 합이 1입니다. 저장했다가 `initialSize`로 되돌리면 `minSize` · `maxSize`가 같은 한 같은 레이아웃이 됩니다.

| 구분 | 때 |
| --- | --- |
| 부릅니다 | 끌어서 크기가 바뀔 때마다(한 번 끄는 동안에도 여러 번), 화살표 키로 크기가 바뀔 때마다. Flutter는 접근성의 늘리기 · 줄이기 동작에서도 부릅니다. |
| 부르지 않습니다 | 처음 그릴 때, `panes` 선언이 바뀌어 다시 맞출 때, 구분선이 한계에 닿아 크기가 그대로일 때 |

끌기가 끝난 것을 알리는 콜백은 따로 없습니다. 저장하는 작업이 무거우면 값이 잠시 멈춘 뒤 마지막 값만 저장하세요.

```dart
Resizable(
  onResize: (sizes) => preferences.saveSizes(sizes),
  panes: panes,
)
```

### 선언이 바뀔 때

- 패널 수나 어느 패널의 `initialSize` · `minSize` · `maxSize`가 달라지면 새 선언으로 다시 정규화합니다. 사용자가 맞춘 크기는 남지 않습니다.
- `content`만 바뀐 다시 그리기는 사용자가 맞춘 크기를 유지합니다.
- 화면 폭 같은 값으로 `initialSize`나 제한을 계산하면, 그 값이 바뀔 때마다 새 선언의 크기로 돌아갑니다.
- 크기를 코드에서 바꾸는 컨트롤러는 없습니다. 같은 선언을 다시 넘겨도 처음 비율로 돌아가지 않으므로, 처음 상태가 필요하면 `key`를 바꿔 새로 만듭니다.

<a id="동작-스펙-behavior"></a>

## 상태

| 상태 | 구분선 | 손잡이 (`showDragHandle: true`) |
| --- | --- | --- |
| 평상시 | 두께 1, `outlineVariant` | `outline` |
| 포인터를 올림 | 두께 1, `outline` | `dividerHoverColor`. 기본값이 `outline`이라 색은 그대로입니다. |
| 끄는 중 | 두께 2, `primary` | Flutter는 `primary`가 됩니다. Web은 손잡이 색이 `primary`로 바뀌지 않습니다. |
| 키보드 포커스 | 평상시 선과 공통 포커스 링 | `dividerHoverColor`. 기본값이 `outline`이라 색은 그대로입니다. |

잡는 영역의 두께는 선 두께와 별개라 상태가 바뀌어도 그대로입니다.

### 선 숨기기

`optionalDivider: true`는 평상시의 선을 투명하게 둡니다. 선이 늘 보이면 화면이 복잡해지는 곳에 씁니다. 숨겨도 잡는 영역, 커서, 끌기, 키보드 조작은 같습니다. `showDragHandle: true`의 손잡이는 숨기지 않습니다.

<Preview demo="resizable/optional-divider" />

```dart
Resizable(
  optionalDivider: true,
  panes: panes,
)
```

| 선이 나타나는 때 | Flutter | Jaspr Web |
| --- | --- | --- |
| 포인터를 올림 | 나타납니다. | 나타나지 않습니다. |
| 키보드 포커스 | 선과 포커스 링이 나타납니다. | 포커스 링은 보이지만 선은 나타나지 않습니다. |
| 끄는 중 | 나타납니다. | 나타납니다. |

### 인터랙션

- **드래그**: 구분선을 끌면 양옆 두 패널의 크기가 바로 바뀝니다.
- **커서**: 좌우 분할은 `col-resize`, 상하 분할은 `row-resize`입니다. Flutter는 `SystemMouseCursors.resizeColumn` · `resizeRow`를 씁니다.
- **최소 · 최대 제한**: 범위를 넘는 이동은 한계 값에서 멈춥니다.
- **이동 계산**: 직전 포인터 위치에서 움직인 만큼을 더합니다. 한계를 지나쳐 끌던 포인터가 방향을 바꾸면, 포인터가 한계 위치까지 되돌아오기 전에도 구분선이 바로 움직입니다.
- **드래그 핸들**: `showDragHandle: false`면 선 둘레의 잡는 영역이, `true`면 손잡이가 놓인 더 두꺼운 영역이 끌기를 받습니다. 두 경우 모두 패널은 맞붙고 선과 손잡이는 경계 위에 겹쳐 놓입니다.

### 상태 전환

- `idle` → `dragging`: 구분선 끌기를 시작합니다.
- `dragging` → `idle`: 포인터를 떼거나 끌기가 취소됩니다(Web의 `pointercancel`, Flutter의 drag cancel).
- 끄는 중에는 포인터가 구분선 밖으로 나가도 계속 따라갑니다. Web은 `document`에서 포인터 이동을 추적합니다.

### 애니메이션

- 패널 크기는 애니메이션 없이 바로 바뀝니다.
- 구분선과 손잡이의 색은 `CoreDuration.fast`(150ms) 동안 바뀝니다. 시간은 `transitionDuration`으로 바꿉니다. Flutter에서 `showDragHandle: false`이면 선 두께도 같은 시간 동안 바뀝니다.
- 동작 줄이기를 켜면 기본 설정에서는 색이 바로 바뀝니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

### 언제 쓰나

- IDE, 코드 에디터, 대시보드처럼 사용자가 패널 크기를 직접 조정해야 할 때
- 좌우나 상하로 나눈 레이아웃에서 각 패널의 비율을 사용자가 고르게 할 때
- 세 개 이상의 패널을 유연하게 나눠 배치할 때

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 크기 조절 없이 눈에 보이는 구분선만 필요할 때 | [Divider](/components/divider) |
| 비율이 고정된 레이아웃일 때 | Flutter의 `Row` · `Column`, Web의 flex `div` |
| 화면 폭에 따라 행과 열 배치를 바꿀 때 | [ResponsiveRowColumn](/components/responsive-row-column) |
| 셀을 격자로 배치할 때 | [ResponsiveGrid](/components/responsive-grid) |
| 떠 있는 창의 위치 · 크기 · 스냅이 필요할 때 | [Window](/components/window) |
| 표의 행 · 열 크기를 조절할 때 | [ResizableTable](/components/table) |

### 패널을 나눌 때

<a id="do"></a>
<a id="dont"></a>

<Cards columns="2">
<Card demo="resizable/do-min-size" tone="do" eyebrow="이렇게 하세요" title="최소 크기를 정합니다">

`minSize`로 패널이 너무 좁아지지 않게 합니다. 최소 크기가 없으면 사용자가 패널을 완전히 닫아 콘텐츠에 접근하지 못할 수 있습니다.

</Card>
<Card demo="resizable/dont-many-panes" tone="dont" eyebrow="이렇게 하지 마세요" title="너무 많이 나누지 않습니다">

패널이 4개를 넘으면 각 패널이 너무 좁아져 콘텐츠를 보여 주기 어렵습니다.

</Card>
<Card tone="do" eyebrow="이렇게 하세요" title="사용자가 맞춘 크기를 저장합니다">

[`onResize`](#onresize-로-크기-저장하기)로 받은 값을 저장하면 다음 방문에도 같은 레이아웃을 보여 줄 수 있습니다.

</Card>
</Cards>

```dart
Resizable(
  panes: [
    CoreResizablePaneData(
      content: SidebarPanel(),
      initialSize: 0.3,
      minSize: 0.2,
    ),
    CoreResizablePaneData(
      content: ContentPanel(),
      initialSize: 0.7,
    ),
  ],
)
```

## 배치

### 부모의 크기

`Resizable`은 부모를 채웁니다. 크기를 스스로 정하지 않으므로 부모에서 정합니다.

| 플랫폼 | 필요한 것 |
| --- | --- |
| Flutter | 패널이 둘 이상이면 폭과 높이가 모두 정해지는 자리에 둡니다. `Column` 바로 아래나 세로 스크롤 안처럼 높이 제한이 없는 자리에서는 레이아웃 오류가 납니다. `SizedBox`로 높이를 정하거나, `Column`에서는 `Expanded`로 남은 높이를 줍니다. `Row` 안에서는 폭도 같은 방법으로 정합니다. |
| Jaspr Web | 바깥 상자가 부모의 폭과 높이를 100%로 따릅니다. 높이를 정한 부모 안에 둡니다. |

Flutter의 `Resizable`은 `LayoutBuilder`로 부모의 크기를 잽니다. `IntrinsicHeight` · `IntrinsicWidth`처럼 자식의 크기를 먼저 묻는 위젯 아래에서는, 그 방향의 크기를 정한 `SizedBox` 없이 두면 오류가 납니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
SizedBox(
  height: CoreSpace.space256,
  child: Resizable(panes: panes),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
div(
  [Resizable(panes: panes)],
  styles: Styles(raw: {'height': '${CoreSpace.space256}px'}),
)
```

  </TabItem>
</Tabs>

### 분할 안의 분할

패널의 `content`에 다른 `Resizable`을 넣으면 IDE처럼 좌우 분할 안에 상하 분할을 둘 수 있습니다. 각 `Resizable`은 자기 비율, 구분선, `onResize`를 따로 갖습니다.

<Preview demo="resizable/split-in-split" />

```dart
Resizable(
  panes: [
    CoreResizablePaneData(
      content: ExplorerPane(),
      initialSize: 0.3,
      minSize: 0.2,
    ),
    CoreResizablePaneData(
      content: Resizable(
        direction: CoreResizableDirection.vertical,
        panes: [
          CoreResizablePaneData(
            content: EditorPane(),
            initialSize: 0.65,
            minSize: 0.3,
          ),
          CoreResizablePaneData(
            content: TerminalPane(),
            initialSize: 0.35,
            minSize: 0.2,
          ),
        ],
      ),
      initialSize: 0.7,
    ),
  ],
)
```

### 패널 안의 내용

- 구분선의 잡는 영역은 경계를 가운데에 두고 양옆 패널 위에 반씩 겹칩니다. 기본값이면 4씩, 손잡이를 켜면 12씩입니다. 패널 가장자리에 누를 컨트롤을 두지 말고 안쪽 여백을 주세요.
- `Resizable`은 패널에 스크롤을 만들지 않습니다. 내용이 길면 패널 안에 스크롤 영역을 직접 둡니다.
- 내용이 놓이는 위치와 넘칠 때의 모습은 [플랫폼 차이](#플랫폼-차이)를 보세요.

<a id="스타일-시스템-resizablestyle"></a>
<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

`direction` · `showDragHandle` · `optionalDivider`는 위젯 속성으로 고르고, 색 · 두께 · 크기 같은 겉모습은 `resizableStyle`로 덮어씁니다.

### `resizableStyle` 슬롯

`resizableStyle`의 타입은 `CoreResizableStyle`입니다. 앱 전체 기본값은 `CoreComponentTheme.resizable`에 둡니다.

<Split>

<Code language="dart" title="Resizable 하나만 바꾸기">
Resizable(
  panes: panes,
  resizableStyle: CoreResizableStyle(
    dividerColor: CoreColor.token(CoreColors.outline),
    dividerHoverColor: CoreColor.token(CoreColors.tertiary),
    dividerHitExtent: CoreSpace.space12,
  ),
)
</Code>

<Code language="dart" title="앱 전체 기본값 바꾸기">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: CoreComponentTheme(
    resizable: CoreResizableTheme(
      style: CoreResizableStyle(dividerHitExtent: CoreSpace.space24),
    ),
  ),
)
</Code>

</Split>

### 기본값

| 바꿀 것 | 필드 | 기본값 |
| --- | --- | --- |
| 선 색 · 두께 | `dividerColor` · `dividerThickness` | `outlineVariant` · 1 |
| 포인터를 올린 색 | `dividerHoverColor` | `outline` |
| 끄는 동안의 두께 · 색 | `dividerDraggingThickness` · `dividerDraggingColor` | 2 · `primary` |
| 포커스 링 | `focusOutlineStyle` | `FocusOutline`의 기본값 |
| 색이 바뀌는 시간 | `transitionDuration` | 150ms |
| 잡는 영역의 두께 | `dividerHitExtent` | 8 |
| 손잡이를 켰을 때 잡는 영역의 두께 | `handleHitExtent` | 24 |
| 손잡이의 긴 변 · 짧은 변 | `handleLength` · `handleBreadth` | 40 · 16 |
| 손잡이 색 | `handleColor` | `outline` |
| 점 아이콘 색 · 크기 | `handleIconColor` · `handleIconSize` | `onSurfaceVariant` · 12 |

손잡이의 모서리는 `handleBreadth`의 절반이라 알약 모양이 되고, 서페이스 스타일의 모서리 설정을 따릅니다.

<a id="resolve-chain"></a>

### 값이 정해지는 순서

뒤로 갈수록 우선하고, 값은 필드마다 따로 합칩니다.

```text
design system default (CoreResizableStyle.defaultX)
  → CoreResizableTheme.style         // 프로젝트 공통
  → widget.resizableStyle            // 인스턴스별
```

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

이미 만든 `Resizable` 인스턴스에 `withStyle`로 스타일을 덧붙일 수 있습니다. 생성자의 `resizableStyle`과 같은 필드를 받고, 겹치는 필드는 나중에 붙인 값이 이깁니다.

<Preview component="resizable" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class ResizableChainExample extends StatelessWidget {
  const ResizableChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textStyle = theme.typography.bodyMedium
        .toValue(theme: theme)
        .copyWith(
          color: scheme.onSurface.toValue(),
        );
    return SizedBox(
      height: 200,
      child:
          Resizable(
            panes: [
              CoreResizablePaneData(
                content: Container(
                  color: scheme.surfaceContainer.toValue(),
                  alignment: Alignment.center,
                  child: Text('영역 1', style: textStyle),
                ),
                initialSize: 0.4,
              ),
              CoreResizablePaneData(
                content: Container(
                  color: scheme.surfaceContainerHigh.toValue(),
                  alignment: Alignment.center,
                  child: Text('영역 2', style: textStyle),
                ),
                initialSize: 0.6,
              ),
            ],
          ).withStyle(
            const CoreResizableStyle(
              dividerThickness: CoreStrokeWidth.stroke6,
              dividerColor: CoreColor.token(CoreColors.primary),
              dividerHoverColor: CoreColor.token(CoreColors.tertiary),
              handleLength: CoreSize.size32,
            ),
          ),
    );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class ResizableChainExample extends StatelessComponent {
  const ResizableChainExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.colorScheme;
    return div(
      [
        Resizable(
          panes: [
            CoreResizablePaneData<Component>(
              content: div(
                [Text('영역 1')],
                classes:
                    'flex items-center justify-center bg-${cs.surfaceContainer} text-${cs.onSurface} text-${CoreTextStyles.bodyMedium.name} h-full',
              ),
              initialSize: 0.4,
            ),
            CoreResizablePaneData<Component>(
              content: div(
                [Text('영역 2')],
                classes:
                    'flex items-center justify-center bg-${cs.surfaceContainerHigh} text-${cs.onSurface} text-${CoreTextStyles.bodyMedium.name} h-full',
              ),
              initialSize: 0.6,
            ),
          ],
        ).withStyle(
          const CoreResizableStyle(
            dividerThickness: CoreStrokeWidth.stroke6,
            dividerColor: CoreColor.token(CoreColors.primary),
            dividerHoverColor: CoreColor.token(CoreColors.tertiary),
            handleLength: CoreSize.size32,
          ),
        ),
      ],
      classes: 'coui-resizable-preview',
      styles: Styles(raw: {'width': '100%', 'height': '200px'}),
    );
  }
}
```

  </TabItem>
</Tabs>
<!-- CHAIN_SNIPPET:END -->

<Note>

이 예제는 `showDragHandle`을 켜지 않으므로 `handleLength`는 화면에 나타나지 않습니다.

</Note>

<a id="접근성-accessibility"></a>

## 접근성

구분선은 포커스를 받는 컨트롤입니다. ARIA APG의 window splitter 패턴을 바탕으로 해, 마우스나 터치 없이 키보드만으로 패널 크기를 조절할 수 있습니다.

### 역할

| 플랫폼 | 역할 |
| --- | --- |
| Flutter | 구분선마다 `Semantics(slider: true)` 노드를 두고 `value` · `increasedValue` · `decreasedValue` · `minValue` · `maxValue`를 채웁니다. Flutter에는 ARIA `separator`에 해당하는 역할이 없어 `slider`가 가장 가까운 방식입니다. |
| Jaspr Web | 구분선 `<div>`에 `role="separator"`, `aria-orientation`(좌우 분할이면 `vertical`, 상하 분할이면 `horizontal`), `aria-valuenow` · `aria-valuemin` · `aria-valuemax` · `aria-valuetext`, `tabindex="0"`을 붙입니다. |

`Resizable`은 바깥 상자와 패널에 역할을 붙이지 않습니다. Web의 바깥 `<div>`와 패널 `<div>`에는 기본 `role`이 없고, Flutter의 패널은 `Expanded`로만 감싸 따로 시맨틱 경계를 만들지 않습니다.

### 키보드

| 키 | 좌우 분할 | 상하 분할 |
| --- | --- | --- |
| `Tab` | 구분선마다 정지점 하나 | 구분선마다 정지점 하나 |
| `←` / `→` | 1%씩 이동 | 없음 |
| `↑` / `↓` | 없음 | 1%씩 이동 |
| `Home` / `End` | 없음 | 없음 |
| `Enter` (접기 · 복원) | 없음 | 없음 |
| `F6` (패널 사이 이동) | 없음 | 없음 |

- 한 번 누를 때 `Resizable` 전체의 1%를 옮깁니다(`CoreResizableContract.defaultKeyboardStepFraction`). `Slider` · `Range`의 기본 화살표 이동량(범위의 1%)과 같은 규칙입니다. 키를 누르고 있으면 반복해서 움직입니다.
- `→`와 `↓`는 앞 패널을 늘리고, `←`와 `↑`는 줄입니다. 오른쪽에서 왼쪽으로 읽는 화면은 [알려진 제약](#알려진-제약)을 보세요.
- `minSize` · `maxSize` 제한은 끌기와 키보드에 똑같이 적용됩니다.
- `Resizable`은 표의 이동 키만 처리합니다. Flutter는 `Shortcuts` · `Actions`로 받고, Web은 처리한 키의 기본 동작을 막습니다(`preventDefault`). Flutter는 `Shift` 같은 보조키를 함께 누른 화살표를 처리하지 않지만, Web은 처리합니다.
- Flutter는 `onIncrease` · `onDecrease`를 연결해, VoiceOver · TalkBack의 "조절 가능" 쓸기 동작도 같은 만큼 움직입니다.

### 스크린 리더

구분선의 이름은 `resizableDividerLabel` 로케일 문구입니다. 영어는 `Resize panels`, 한국어는 `패널 크기 조절`입니다. Web은 `aria-label`, Flutter는 `Semantics(label:)`에 넣습니다.

값은 **구분선 앞(왼쪽 또는 위쪽) 패널의 현재 비율**을 백분율로 알립니다. 읽는 문장은 `resizableDividerPositionLabel(percent)` 로케일 문구(영어 `Divider at 30%`, 한국어 `분할선 30%`)이고, Web은 `aria-valuetext`, Flutter는 `value` · `increasedValue` · `decreasedValue`에 넣습니다. 숫자 값과 경계(Web `aria-valuenow` · `aria-valuemin` · `aria-valuemax`, Flutter `minValue` · `maxValue`)는 번역하지 않습니다.

최솟값과 최댓값은 앞 패널의 `minSize` · `maxSize`만이 아니라 **양옆 패널의 제한을 함께 만족하는 범위**입니다. 뒤 패널의 `minSize` 때문에 앞 패널이 더 커지지 못하는 경우까지 `aria-valuemax`와 `maxValue`에 반영합니다.

값 변화를 알리는 별도의 live region은 없습니다. 구분선의 값 속성을 갱신하는 것이 전부라, 구분선에 포커스를 두지 않고 마우스로 끌어 바꾼 값은 따로 알리지 않습니다. 구분선의 방향은 Web이 `aria-orientation`으로 알리고, Flutter의 `Resizable`은 방향 정보를 따로 넣지 않습니다.

### 포커스 관리

- **진입 · 이탈 · 가두기**: 없습니다. 오버레이가 아니므로 `Tab`으로 구분선을 지나 그대로 빠져나갑니다.
- 구분선 수(`panes.length - 1`)만큼 탭 정지점이 생깁니다. Flutter는 구분선마다 `FocusNode`를 하나 두고, Web은 구분선마다 `tabindex="0"`을 붙입니다.
- 얇은 선이든 `showDragHandle: true`의 손잡이든, 끌기를 받는 영역이 키보드 포커스도 받습니다.
- Web은 패널을 모두 놓은 뒤에 구분선을 놓습니다. 그래서 `Tab` 순서는 모든 패널 안의 컨트롤을 지난 다음 첫 구분선, 둘째 구분선 순입니다. Flutter는 앱의 포커스 이동 순서 규칙을 따릅니다.
- `Resizable`은 포커스를 코드로 옮기지 않습니다. 나타날 때도, 끌기를 시작할 때도 같습니다.
- 키보드 포커스가 있는 구분선의 선 둘레에 `FocusOutline` 링을 그립니다. Web은 `:focus-visible`일 때만 그립니다. 포인터가 구분선을 벗어나도 키보드 포커스의 링은 남습니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| 공통 | 모든 구분선의 이름이 같습니다. 패널이 셋 이상이어도 어느 두 패널 사이인지 이름으로 구별하지 않고, 구분선마다 이름을 정하는 파라미터도 없습니다. 어느 패널인지는 패널의 제목처럼 내용에서 알려 주세요. |
| 공통 | 구분선과 그 구분선이 바꾸는 패널이 코드로 연결돼 있지 않습니다. Web에는 `aria-controls`가 없고, 가리킬 `id`나 역할이 패널에도 없습니다. |
| 공통 | 기본 구분선의 포인터 타깃 두께가 8(`defaultDividerHitExtent`, `CoreSpace.space8`)이라 WCAG 2.2의 최소 타깃 24(`CoreTouchTarget.minimum`)에 못 미칩니다. `showDragHandle: true`를 켜면 24(`defaultHandleHitExtent`)가 되고, `resizableStyle: CoreResizableStyle(dividerHitExtent: …)`로 직접 넓힐 수도 있습니다. |
| 공통 | 패널이 셋 이상이면 알리는 백분율은 시작 지점에서 구분선까지의 위치가 아니라 바로 앞 패널 하나의 크기입니다. 예를 들어 `[0.25, 0.5, 0.25]`의 둘째 구분선은 75% 위치에 있지만 50%로 알립니다. |
| 공통 | 오른쪽에서 왼쪽으로 읽는 화면의 좌우 분할은 패널이 오른쪽부터 놓이지만, 구분선의 위치와 이동 방향은 왼쪽부터 계산합니다. 구분선이 실제 경계를 좌우로 뒤집은 자리에 놓여 대칭이 아닌 배치에서는 경계에서 벗어나고, 끌기와 `←` · `→`는 경계를 반대 방향으로 움직입니다. 상하 분할에는 해당하지 않습니다. |
| Jaspr Web | `optionalDivider: true`인 선은 포인터를 올리거나 키보드 포커스를 줘도 나타나지 않습니다. 키보드 포커스 링은 보입니다. |
| Jaspr Web | 구분선은 `Alt`나 `Meta` 같은 보조키를 함께 눌러도 이동 축의 화살표를 처리하고 기본 동작을 막습니다. 구분선에 포커스가 있으면 같은 조합의 브라우저 단축키가 동작하지 않을 수 있습니다. |
| Jaspr Web | 구분선에는 `touch-action` 설정이 없습니다. 터치 화면에서 브라우저가 손가락의 움직임을 스크롤로 가져가면(`pointercancel`) 끌기가 그 자리에서 끝납니다. |

모션 감소, 고대비, 최소 터치 타깃처럼 모든 컴포넌트에 공통으로 적용되는 축은 [전역 접근성 축](/accessibility)에 정리돼 있습니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

클래스 이름(`Resizable`)과 생성자의 공통 파라미터 이름, 크기를 계산하는 방식은 같고, 아래 항목이 다릅니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 패널 타입 | `CoreResizablePaneData<Widget>` | `CoreResizablePaneData<Component>` |
| 레이아웃 | `LayoutBuilder` + `Flex` + `Expanded`. 구분선은 `Stacks`로 경계 위에 겹칩니다. | CSS `flex`와 비율 기반 `flex-grow`. 구분선은 경계 위에 겹쳐 놓습니다. |
| 부모의 크기 | 패널이 둘 이상이면 폭과 높이가 모두 정해져야 합니다. | 부모의 높이를 정해야 합니다. |
| 끌기 감지 | `GestureDetector`의 가로 · 세로 끌기 | 구분선의 `pointerdown` 다음에 `document`의 `pointermove` · `pointerup` · `pointercancel` |
| 끌기를 시작하는 마우스 버튼 | 주 버튼(보통 왼쪽)만 | 버튼을 가리지 않아 오른쪽 · 가운데 버튼으로도 시작합니다. |
| 보조키를 함께 누른 화살표 | 처리하지 않습니다. | 처리하고 기본 동작을 막습니다. |
| 구분선의 의미 | `Semantics(slider: true)` | `role="separator"`와 `aria-orientation` |
| 접근성의 늘리기 · 줄이기 동작 | `onIncrease` · `onDecrease` | 따로 연결하지 않습니다. |
| `optionalDivider`의 선 | 포인터를 올림 · 키보드 포커스 · 끄는 중에 보입니다. | 끄는 중에만 보입니다. |
| 끄는 동안의 손잡이 색 | `dividerDraggingColor` | `dividerDraggingColor`를 적용하지 않습니다. |
| 선 두께가 바뀔 때 | `showDragHandle: false`이면 색과 함께 전환하고, `true`면 바로 바뀝니다. | 두께는 바로 바뀌고 색만 전환합니다. |
| 패널 내용의 위치 | 나누지 않는 방향으로 패널을 채우지 않는 내용은 가운데에 놓습니다. 좌우 분할이면 세로 가운데입니다. | 패널의 위쪽부터 놓습니다. 가운데에 두려면 내용 상자의 높이를 채우고 정렬합니다. |
| 패널보다 큰 내용 | 자르지 않습니다. `Row`처럼 줄어들지 않는 내용은 오버플로 오류가 날 수 있습니다. | 패널 밖을 잘라냅니다(`overflow: hidden`). |
| 패널 글자의 줄바꿈 | `Resizable`이 따로 바꾸지 않습니다. | 낱말 중간에서도 줄을 바꿉니다(`word-break: break-all`). |
| 웹 전용 파라미터 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers`와 DOM 이벤트 |

<a id="props-parameters"></a>

## API

`W`는 패널 내용의 타입으로, Flutter에서는 `Widget`, Web에서는 `Component`입니다. 크기와 `onResize` 값은 `Resizable` 전체에 대한 비율이며 논리 픽셀 치수와 다릅니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `panes` | `List<CoreResizablePaneData<W>>` | 필수 | 나눌 패널 목록 |
| `direction` | `CoreResizableDirection` | `horizontal` | 분할 방향(`horizontal` · `vertical`) |
| `onResize` | `void Function(List<double> sizes)?` | `null` | 크기가 바뀔 때 전체 패널의 비율을 받는 콜백 |
| `showDragHandle` | `bool` | `false` | `true`면 패널 경계 위에 알약형 그랩 핸들을 띄웁니다(터치에 맞음). 패널은 틈 없이 맞붙고, 핸들은 콘텐츠 위에 떠서 레이아웃 폭을 차지하지 않습니다. `false`면 얇은 선 둘레의 영역이 끌기를 받습니다(포인터에 맞음). |
| `optionalDivider` | `bool` | `false` | 평상시의 선을 숨깁니다. 잡는 영역과 크기 조절은 그대로입니다. 선이 다시 나타나는 때는 [플랫폼마다 다릅니다](#선-숨기기). |
| `resizableStyle` | `CoreResizableStyle?` | `null` | 구분선과 손잡이의 겉모습을 바꾸는 값 묶음 |

### `CoreResizablePaneData<W>`

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `content` | `W` | 필수 | 패널 내용 |
| `initialSize` | `double` | `0.5` | 처음 크기 비율(0.0~1.0). 적은 값이 그대로 그려지는 것이 아니라 [크기 정규화](#크기-정규화-선언은-의도이지-결과가-아니다)를 거칩니다. |
| `minSize` | `double?` | `null` | 최소 크기 비율. 패널들의 최소값 합이 전체를 넘으면 같은 비율로 줄입니다. |
| `maxSize` | `double?` | `null` | 최대 크기 비율. 패널들의 최대값 합이 전체를 못 채우면 같은 비율로 늘립니다. |

### 웹 전용 파라미터

DOM 이벤트와 아래 값은 `Resizable`의 바깥 `<div>`에 붙습니다.

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `id` | `String?` | 바깥 요소의 HTML `id` |
| `classes` | `String?` | 바깥 요소에 더할 CSS 클래스 |
| `css` | `Styles?` | 바깥 요소에 더할 인라인 스타일 |
| `attributes` | `Map<String, String>?` | 바깥 요소에 더할 HTML 속성 |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | 바깥 요소에 더할 이벤트 처리기 |
| `onClick` · `onMouseEnter` · `onMouseLeave` | `UiMouseEventHandler?` | 마우스 이벤트 |
| `onInput` · `onChange` | `UiInputEventHandler?` | 인자는 받지만 지금 코드에서는 불리지 않습니다. `input` · `change` 이벤트는 `eventHandlers`로 받습니다 |
| `onKeyDown` · `onKeyUp` | `UiKeyboardEventHandler?` | 키보드 이벤트 |

### 그 밖의 멤버

| 이름 | 설명 |
| --- | --- |
| `withStyle(CoreResizableStyle patch)` | `resizableStyle`에 `patch`를 합친 사본을 돌려줍니다. 겹치는 필드는 `patch`가 이깁니다. |
| `copyWith({panes, direction, …})` | 준 값만 바꾼 사본을 만듭니다. |

### 테마

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `CoreComponentTheme.resizable` | `CoreResizableTheme?` | 앱 전체 기본값. `style: CoreResizableStyle?` 하나를 가집니다. |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreResizableStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `dividerThickness` | `double?` | Divider stroke thickness override (logical px). |
| `dividerHitExtent` | `double?` | Divider hit-test region extent override (logical px). |
| `dividerColor` | `CoreColor?` | Divider stroke colour override. |
| `dividerHoverColor` | `CoreColor?` | Divider stroke colour on hover override. |
| `dividerDraggingThickness` | `double?` | Divider stroke thickness while dragged override (logical px). |
| `dividerDraggingColor` | `CoreColor?` | Divider stroke colour while dragged override. |
| `focusOutlineStyle` | `CoreFocusOutlineStyle?` | Keyboard focus ring override, forwarded to the composed `FocusOutline`. `null` defers to [defaultFocusOutlineStyle]. |
| `transitionDuration` | `Duration?` | Divider colour crossfade duration override. |
| `handleHitExtent` | `double?` | Enlarged hit-test extent override used when the drag handle is shown (logical px). |
| `handleLength` | `double?` | Grab-handle length along the divider axis override (logical px). |
| `handleBreadth` | `double?` | Grab-handle breadth across the divider axis override (logical px). |
| `handleColor` | `CoreColor?` | Grab-handle background colour override. |
| `handleIconColor` | `CoreColor?` | Drag-dot icon colour inside the grab handle override. |
| `handleIconSize` | `double?` | Drag-dot icon size inside the grab handle override (logical px). |

<!-- STYLE_TABLE:END -->

<Note>

표의 설명에 없는 동작은 이렇습니다. `dividerHitExtent`는 `showDragHandle: false`일 때의 잡는 영역이고, `true`면 `handleHitExtent`를 씁니다. `handle`로 시작하는 필드는 `showDragHandle: true`일 때만 쓰입니다. `dividerHoverColor`는 포인터를 올리거나 키보드 포커스를 받은 손잡이의 색도 바꾸며, Flutter에서 `optionalDivider: true`인 선은 키보드 포커스 때도 이 색으로 나타납니다. `dividerDraggingColor`는 Flutter에서 끄는 동안의 손잡이 색에도 쓰입니다. `transitionDuration`은 손잡이 색이 바뀌는 시간이기도 하고, Flutter에서 `showDragHandle: false`이면 선 두께가 바뀌는 시간이기도 합니다. `optionalDivider: true`면 `dividerColor`는 쓰이지 않고 평상시의 선은 투명합니다.

</Note>

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="3">
<Card title="Divider" href="/components/divider" more="Divider 보기">

크기 조절 없이 콘텐츠 영역 사이에 단순한 구분선을 둘 때 씁니다.

</Card>
<Card title="ResponsiveRowColumn" href="/components/responsive-row-column" more="ResponsiveRowColumn 보기">

화면 폭에 따라 행과 열 배치를 바꿀 때 씁니다.

</Card>
<Card title="Window" href="/components/window" more="Window 보기">

떠 있는 창의 위치와 크기를 사용자가 바꾸게 할 때 씁니다.

</Card>
</Cards>

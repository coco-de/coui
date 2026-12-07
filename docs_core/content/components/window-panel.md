---
title: WindowPanel
description: 타이틀 바 + 컨트롤(최소화/최대화/닫기) + 콘텐츠 영역을 가진 윈도우 스타일 패널
category: layout
platforms: [flutter, web]
related: [window, dialog, drawer, card]
tags: [window, panel, titlebar, shell]
template: v2
source: layout/window_panel
---

# WindowPanel

`WindowPanel` 은 데스크탑 앱 창을 닮은 틀입니다. 타이틀 바, 선택해서 넣는 `actions` 슬롯, 최소화 · 최대화 · 닫기 버튼, 본문 영역으로 이루어집니다. 혼자 써도 되고, 창을 관리하는 코드의 틀로 써도 됩니다. [Window](/components/window) 도 창 하나의 틀을 이 컴포넌트로 그립니다.

패널은 창 상태를 저장하지 않습니다. 버튼을 누르거나 타이틀 바를 끌면 넘겨받은 콜백을 부를 뿐이고, 본문을 숨길지, 어디에 얼마나 크게 놓을지는 앱이 정합니다.

<a id="live-preview"></a>

## 플레이그라운드

버튼 구성 · 최소화 상태 · `actions` · 콜백 연결 · 높이를 바꿔 보며 패널을 확인하고, 만들어진 코드를 복사하세요. 미리보기의 최소화 버튼은 `isMinimized` 를 뒤집도록 연결했고, 최대화와 닫기에는 빈 콜백을 넣었습니다. 그래서 두 버튼을 눌러도 패널의 크기는 그대로이고 패널이 사라지지도 않습니다. 코드의 빈 콜백 자리에는 앱의 동작을 넣습니다.

<Playground component="window-panel" />

## 구조

<Anatomy demo="window-panel/anatomy">
<AnatomyItem part="container" side="left" name="frame">

창 틀. 테두리 · 모서리 · 바탕 · 그림자를 그리고, 안쪽 내용을 둥근 모서리에 맞춰 자릅니다.

</AnatomyItem>
<AnatomyItem select="[role=dialog] > div:first-child" side="left" name="title bar">

타이틀 바. 기본 높이는 32, 좌우 여백은 12 입니다. 아래 구분선 없이 바탕색으로 본문과 나눕니다. 끌기와 두 번 누르기 콜백을 받는 영역입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=title]" side="top" name="title">

제목 슬롯. 남는 폭을 차지합니다. 글자는 한 줄로 놓고 넘치면 말줄임표로 자릅니다. 비워도 버튼은 오른쪽에 남습니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=actions]" side="top" name="actions">

선택 슬롯. 제목과 컨트롤 버튼 사이에 놓이며 기본 버튼을 대신하지 않습니다. 타이틀 바 높이 안에 들어가는 작은 컨트롤을 넣습니다. 그림은 `CoreComponentSize.xs` 버튼입니다.

</AnatomyItem>
<AnatomyItem select="[role=dialog] > div:first-child > div:last-child" side="top" name="controls">

최소화 · 최대화 · 닫기 순서의 버튼 줄. 버튼은 20×20 이고 아이콘은 12 입니다. `minimizable` · `maximizable` · `closable` 로 하나씩 켜고 끕니다.

</AnatomyItem>
<AnatomyItem select="[role=dialog] > div:last-child" side="right" name="content">

본문 슬롯(`child`). 기본 안쪽 여백은 12 입니다. `child` 가 없거나 `isMinimized` 가 `true` 면 이 영역을 그리지 않습니다.

</AnatomyItem>
</Anatomy>

<a id="동작-스펙-behavior"></a>

## 상태

<Preview demo="window-panel/states" />

그림의 세 패널은 위에서부터 펼친 상태, 최소화한 상태, 콜백을 비운 상태입니다.

| 상태 | 정하는 것 | 모습 |
| --- | --- | --- |
| 펼침 | `isMinimized: false`(기본) | 타이틀 바 아래에 본문을 그립니다. |
| 최소화 | `isMinimized: true` | 본문 영역을 그리지 않고 타이틀 바를 남깁니다. |
| 비활성 버튼 | 표시한 버튼의 콜백이 `null` | 아이콘을 비활성 색(`disabledContent`)으로 그리고, 누를 수 없습니다. |
| 버튼 Hover | 활성 버튼에 포인터를 올림 | 최소화 · 최대화는 `surfaceContainerHigh` 바탕에 `onSurface` 아이콘, 닫기는 `error` 바탕에 `onError` 아이콘입니다. |

### 버튼과 콜백

- `closable`(기본 `true`) · `minimizable`(기본 `false`) · `maximizable`(기본 `false`)은 버튼을 **표시할지** 정합니다.
- 누를 수 있는지는 대응하는 `onClose` · `onMinimize` · `onMaximize` 가 있는지로 정해집니다. `closable` 은 따로 켜지 않아도 되지만, `onClose` 를 주지 않으면 닫기 버튼이 비활성으로 그려집니다. Web 은 `disabled` 와 `tabindex="-1"`, Flutter 는 `enabled: false` 입니다.
- 버튼은 콜백만 부릅니다. 최소화하려면 `onMinimize` 에서 앱의 값을 바꾸고 `isMinimized` 로 다시 넘깁니다. `onClose` 도 패널을 지우지 않으므로 앱이 화면에서 뺍니다.
- 최대화 상태를 받는 파라미터는 없습니다. 최대화 버튼의 아이콘은 늘 같고, `onMaximize` 가 할 일은 앱이 정합니다.

### 최소화한 동안의 본문

- 최소화하면 `child` 를 화면에서 빼고, 펼치면 새로 만듭니다. 본문 안에만 둔 입력값이나 스크롤 위치는 남지 않으므로, 유지할 값은 패널 밖에서 보관합니다.
- [높이를 정한 패널](#높이)은 최소화해도 그 높이를 유지합니다. 타이틀 바 높이로 줄이려면 최소화할 때 정한 높이도 함께 풉니다.

## 타이틀 바 끌기와 두 번 누르기

타이틀 바의 콜백은 [Window](/components/window) 가 창을 끌어 옮기고 두 번 눌러 최대화할 때 쓰는 것과 같습니다. 패널은 위치나 크기를 바꾸지 않고 이벤트를 알립니다. 콜백을 주지 않으면 타이틀 바에 끌기나 두 번 누르기 처리를 붙이지 않습니다.

| 콜백 | 받는 값 |
| --- | --- |
| `onTitleBarDragStart` | 타이틀 바 왼쪽 위에서 잰 위치(`localPosition`)와 전체 좌표(`globalPosition`) |
| `onTitleBarDragUpdate` | 직전 이동 뒤로 움직인 양(`delta`)과 전체 좌표(`globalPosition`) |
| `onTitleBarDragEnd` · `onTitleBarDragCancel` | 없음 |
| `onTitleBarDoubleTap` | 없음 |

- 좌표와 이동량은 `CoreOffset` 이고 단위는 logical px(Web 은 CSS px)입니다.
- Web 의 `localPosition` 은 누른 자리이고, `globalPosition` 은 끌기가 시작된 순간(2px 이상 움직인 뒤)의 포인터 위치입니다. Flutter 는 두 값이 같은 순간의 위치입니다.
- 끌기의 끝과 취소 중 어느 콜백이 불리는지는 [플랫폼마다 다릅니다](#플랫폼-차이). 정리할 일은 `onTitleBarDragEnd` 와 `onTitleBarDragCancel` 양쪽에 둡니다. 위치는 `onTitleBarDragUpdate` 의 이동량으로 바꿉니다.
- `onTitleBarDoubleTap` 은 `maximizable` 과 따로 동작합니다. 버튼을 보이지 않아도 콜백을 주면 불립니다.
- 활성 컨트롤 버튼을 빠르게 두 번 눌러도 `onTitleBarDoubleTap` 은 불리지 않습니다. `actions` 에 넣은 컨트롤은 [플랫폼마다 다릅니다](#플랫폼-차이).

<Code language="dart" title="Flutter · Jaspr Web">
// offset 과 isMaximized 는 State 의 필드, closePanel 은 앱의 함수입니다.
// 패널을 offset 만큼 옮겨 놓는 배치는 앱이 만듭니다.
WindowPanel(
  title: const Text('편집기'),
  maximizable: true,
  onMaximize: () => setState(() => isMaximized = !isMaximized),
  onTitleBarDoubleTap: () => setState(() => isMaximized = !isMaximized),
  onTitleBarDragUpdate: (delta, globalPosition) => setState(
    () => offset = CoreOffset(offset.dx + delta.dx, offset.dy + delta.dy),
  ),
  onClose: closePanel,
  child: const Text('패널 내용'),
)
</Code>

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

**이럴 때 씁니다**

- 문서나 데모에서 데스크탑 UI 를 보여 줄 때
- 툴바 · 사이드바 위에 얹는 보조 패널처럼, 개발 도구형 UI 에 창 모양이 필요할 때
- 정적인 창 모양의 틀이 필요하거나, 타이틀 바를 앱이 관리하는 상태에 연결할 때
- `Window` · `WindowNavigator` 같은 창 관리 코드를 만들며 창의 틀이 필요할 때

**다른 컴포넌트가 맞을 때**

- 이동 · 크기 조절 · 최대화 · 스냅을 갖춘 여러 창이 필요하면 [Window](/components/window)
- 흐름을 멈추고 답을 받는 모달이면 [Dialog](/components/dialog)
- 화면 가장자리에서 밀어 여는 패널이면 [Drawer](/components/drawer)
- 창 모양이 필요 없는 콘텐츠 묶음이면 [Card](/components/card)

<a id="do"></a>
<a id="dont"></a>

<Cards columns="2">
<Card demo="window-panel/do-callbacks" tone="do" eyebrow="이렇게 하세요" title="버튼과 콜백 짝짓기">

닫기 버튼은 기본으로 보입니다. `onClose` 를 함께 넘겨야 누를 수 있습니다. 최소화 · 최대화 버튼도 켤 때 콜백을 같이 줍니다.

</Card>
<Card demo="window-panel/dont-no-callbacks" tone="dont" eyebrow="이렇게 하지 마세요" title="버튼만 켜고 콜백 비우기">

`minimizable` · `maximizable` 만 켜고 콜백을 주지 않으면, 눌러도 반응이 없는 비활성 버튼이 남습니다.

</Card>
<Card demo="window-panel/do-close-style" tone="do" eyebrow="이렇게 하세요" title="닫기 버튼만 따로 바꾸기">

닫기 버튼만 강조하려면 `closeButtonStyle` 을 바꿉니다. 최소화 · 최대화 버튼은 그대로입니다.

</Card>
<Card demo="window-panel/dont-control-style" tone="dont" eyebrow="이렇게 하지 마세요" title="한 스타일로 세 버튼 바꾸려 하기">

`controlButtonStyle` 은 최소화 · 최대화 버튼에만 적용됩니다. 닫기 버튼은 `closeButtonStyle` 을 따로 읽으므로 그대로 남습니다.

</Card>
</Cards>

<a id="기본-사용법-basic-usage"></a>

### 가져오기와 기본 사용

<Code language="dart" title="Flutter">
import 'package:coui_flutter/coui_flutter.dart';
</Code>

<Code language="dart" title="Jaspr Web">
import 'package:coui_web/coui_web.dart';
</Code>

<Code language="dart" title="Flutter · Jaspr Web">
// isMinimized 는 State 의 필드, toggleMaximized 와 closePanel 은 앱의 함수입니다.
WindowPanel(
  title: const Text('편집기'),
  minimizable: true,
  maximizable: true,
  isMinimized: isMinimized,
  onMinimize: () => setState(() => isMinimized = !isMinimized),
  onMaximize: toggleMaximized,
  onClose: closePanel,
  child: const Text('패널 내용'),
)
</Code>

생성자 파라미터는 두 플랫폼이 같이 쓰고, `title` · `actions` · `child` 의 타입이 Flutter 에서는 `Widget`, Web 에서는 `Component` 입니다. Web 에는 [HTML 용 파라미터](#web-전용-파라미터)가 더 있습니다.

## 배치

### 폭

- Flutter: 타이틀 바가 남는 폭을 제목에 나눠 주므로 폭이 정해진 곳에 둡니다. `Row` 의 직접 자식처럼 폭에 제한이 없는 곳에서는 레이아웃 오류가 납니다. `SizedBox` 나 `Expanded` 로 폭을 정합니다.
- Flutter: 패널은 안에서 `LayoutBuilder` 를 씁니다. `IntrinsicWidth` · `IntrinsicHeight` 처럼 자식의 크기를 미리 재는 부모가 패널에까지 크기를 물으면 레이아웃 오류가 납니다.
- Web: 루트가 `div` 라 폭은 부모의 레이아웃을 따릅니다. 가로 flex 부모 안에서는 폭을 따로 정합니다.

### 높이

<Preview demo="window-panel/fixed-height" />

위 패널은 높이를 정하지 않아 타이틀 바와 본문을 더한 높이가 되고, 아래 패널은 높이를 160 으로 정해 본문이 남은 자리를 씁니다. 본문이 그 자리보다 길면 본문 영역 안에서 스크롤합니다.

- Flutter: `SizedBox(height: …, child: …)` 처럼 높이가 하나로 정해진 부모에서 본문이 세로로 스크롤합니다. `ConstrainedBox` 로 최대 높이만 주면 본문을 내용 높이 그대로 놓아, 넘칠 때 레이아웃 오류가 납니다.
- Web: 패널의 루트에 높이를 줍니다. 감싸는 블록 요소에만 높이를 주면 루트가 따라 늘지 않으므로, 아래처럼 `css` 로 높이를 채웁니다.

<Split>

<Code language="dart" title="Flutter">
SizedBox(
  width: 288,
  height: 160,
  child: WindowPanel(
    title: const Text('기록'),
    onClose: closePanel,
    child: const Text('긴 내용'),
  ),
)
</Code>

<Code language="dart" title="Jaspr Web">
div(
  styles: Styles(raw: {'width': '18rem', 'max-width': '100%', 'height': '10rem'}),
  [
    WindowPanel(
      css: const Styles(raw: {'height': '100%'}),
      title: const Text('기록'),
      onClose: closePanel,
      child: const Text('긴 내용'),
    ),
  ],
)
</Code>

</Split>

### 본문

- 폭을 채우지 않는 본문은 Flutter 에서 가로 가운데에, Web 에서 왼쪽에 놓입니다. Flutter 에서 왼쪽 위에 두려면 `Align(alignment: Alignment.topLeft, …)` 로 감쌉니다.
- Flutter 의 본문은 높이의 상한이 없는 자리에 놓입니다. `Expanded` 를 둔 `Column` 이나 높이를 정하지 않은 `ListView` 를 바로 넣으면 레이아웃 오류가 납니다.
- 본문을 가장자리까지 채우려면 `contentPadding` 을 `CoreEdgeInsets.zero` 로 둡니다.

<a id="스타일-시스템-corewindowpanelstyle"></a>
<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

### `CoreWindowPanelStyle` 슬롯

패널의 겉모습(색 · 크기 · 간격)과 컨트롤 버튼 · 아이콘의 스타일은 `windowPanelStyle` 하나로 바꿉니다. 필드 전체는 [API 의 필드 표](#corewindowpanelstyle-필드)에 있습니다.

| 바꾸는 것 | 필드 | 기본값 |
| --- | --- | --- |
| 창 틀의 모서리 | `borderRadius` | 12(`CoreRadiusRole.panel`) |
| 창 틀의 바탕 · 테두리 색 | `surfaceColor` · `borderColor` | `surface` · `outlineVariant` |
| 창 틀의 테두리 두께 | `containerBorderWidth` | 1 |
| 그림자의 모양 · 색 | `shadow` · `shadowColor` | `CoreShadow.md` · `shadow` |
| 타이틀 바의 색 · 높이 · 여백 | `titleBarColor` · `titleBarHeight` · `titleBarPadding` | `surfaceContainer` · 32 · 좌우 12 |
| 제목 글자 | `titleStyle` | `labelLarge`, medium, `onSurface` |
| 본문의 여백 · 글자 | `contentPadding` · `contentStyle` | 12 · `bodyMedium`, `onSurface` |
| 컨트롤 버튼 사이 | `controlSpacing` | 4 |
| 최소화 · 최대화 버튼 | `controlButtonStyle` | 20×20, 안쪽 여백 0, 모서리 4. 아이콘 `onSurfaceVariant`, Hover 는 `surfaceContainerHigh` 바탕에 `onSurface` |
| 닫기 버튼 | `closeButtonStyle` | 크기와 평소 색은 같고, Hover 는 `error` 바탕에 `onError` |
| 버튼 아이콘 크기 | `controlIconStyle` | 12 |

`titleStyle` · `contentStyle` · `controlButtonStyle` · `closeButtonStyle` · `controlIconStyle` 은 적은 필드만 기본값 위에 합칩니다.

### 닫기 버튼만 바꾸기

<Code language="dart" title="Flutter · Jaspr Web">
WindowPanel(
  title: const Text('설정'),
  onClose: closePanel,
  windowPanelStyle: const CoreWindowPanelStyle(
    closeButtonStyle: CoreButtonStyle(
      foregroundColor: CoreColor.token(CoreColors.error),
    ),
  ),
)
</Code>

닫기 버튼의 Hover 바탕은 기본이 `error` 입니다. `hoverForegroundColor` 만 `error` 로 바꾸면 Hover 한 아이콘이 바탕과 같은 색이 됩니다.

최소화 · 최대화 버튼의 모습은 `controlButtonStyle` 로 바꿉니다. 닫기 버튼에는 닿지 않습니다.

<Code language="dart" title="Flutter · Jaspr Web">
WindowPanel(
  title: const Text('설정'),
  onMinimize: minimizePanel,
  onMaximize: maximizePanel,
  windowPanelStyle: const CoreWindowPanelStyle(
    controlButtonStyle: CoreButtonStyle(
      foregroundColor: CoreColor.token(CoreColors.error),
    ),
  ),
)
</Code>

<a id="theming"></a>
<a id="테마-커스터마이징-theme-customization"></a>

### 앱 전체 기본값

`CoreComponentTheme` 의 `windowPanel` 에 `CoreWindowPanelTheme` 를 넣고, 앱 테마의 `coreComponentTheme` 으로 넘깁니다.

<Code language="dart" title="Flutter · Jaspr Web">
const CoreComponentTheme(
  windowPanel: CoreWindowPanelTheme(
    style: CoreWindowPanelStyle(
      borderRadius: CoreBorderRadius.all(CoreRadius.radius8),
      titleBarColor: CoreColor.token(CoreColors.surfaceContainerHigh),
    ),
  ),
)
</Code>

### 값이 정해지는 순서

뒤에 적힌 것이 앞의 것을 덮습니다.

1. `CoreWindowPanelStyle` 의 기본값
2. `CoreWindowPanelTheme.style`
3. 패널의 `windowPanelStyle`

`Window` 안의 창 틀도 `WindowPanel` 이라 이 테마를 읽습니다. 다만 `Window` 가 넘기는 값이 테마보다 앞서며, 모서리는 늘 넘기므로 이 테마의 `borderRadius` 는 창에 닿지 않습니다. 창에서 어느 값이 앞서는지는 [Window 의 값이 정해지는 순서](/components/window#값이-정해지는-순서)에 있습니다.

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기 (체인)

이미 만든 `WindowPanel` 에 `withStyle` 을 붙이면 넘긴 값을 `windowPanelStyle` 에 합친 새 패널을 돌려줍니다. 겹치는 필드는 나중에 적은 값이 이깁니다. 두 플랫폼의 체인은 같습니다.

- `.radius4` · `.radius16` · `.radius9999` 처럼 `CoreRadius` 토큰과 이름이 같은 getter 는 `borderRadius` 를 그 값으로 바꿉니다.
- `borderColor(color)` 는 창 틀의 테두리 색을 바꿉니다.
- 바탕색 · 본문 여백 · 테두리 두께에는 전용 체인 메서드가 없으므로 `withStyle` 을 씁니다.

<Preview component="window-panel" example="chain" />

이 예제의 최대화와 닫기 콜백은 최소화를 푸는 일을 합니다. 두 버튼에 실제로 어떤 동작을 줄지는 앱이 정합니다.

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class WindowPanelChainExample extends StatefulWidget {
  const WindowPanelChainExample({super.key});

  @override
  State<WindowPanelChainExample> createState() => _WindowPanelChainExampleState();
}

class _WindowPanelChainExampleState extends State<WindowPanelChainExample> {
  bool _minimized = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      child:
          WindowPanel(
                title: const Text('편집기'),
                minimizable: true,
                maximizable: true,
                isMinimized: _minimized,
                onMinimize: () => setState(() => _minimized = !_minimized),
                onMaximize: () => setState(() => _minimized = false),
                onClose: () => setState(() => _minimized = false),
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('패널 내용'),
                ),
              )
              .withStyle(
                const CoreWindowPanelStyle(
                  titleBarColor: CoreColor.token(CoreColors.tertiaryContainer),
                  titleBarHeight: CoreSpace.space40,
                  contentPadding: CoreEdgeInsets.all(CoreSpace.space24),
                ),
              )
              .radius16,
    );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class WindowPanelChainExample extends StatefulComponent {
  const WindowPanelChainExample({super.key});

  @override
  State<WindowPanelChainExample> createState() => _WindowPanelChainExampleState();
}

class _WindowPanelChainExampleState extends State<WindowPanelChainExample> {
  bool _minimized = false;

  @override
  Component build(BuildContext context) {
    return div(
      [
        WindowPanel(
              title: Text('편집기'),
              minimizable: true,
              maximizable: true,
              isMinimized: _minimized,
              onMinimize: () => setState(() => _minimized = !_minimized),
              onMaximize: () => setState(() => _minimized = false),
              onClose: () => setState(() => _minimized = false),
              child: Text('패널 내용'),
            )
            .withStyle(
              const CoreWindowPanelStyle(
                titleBarColor: CoreColor.token(CoreColors.tertiaryContainer),
                titleBarHeight: CoreSpace.space40,
                contentPadding: CoreEdgeInsets.all(CoreSpace.space24),
              ),
            )
            .radius16,
      ],
      styles: Styles(
        // `max-width: 100%` clamps the fixed demo width inside narrow
        // preview panes — mirrors how the Flutter twin's `SizedBox`
        // width is clamped by its parent constraints.
        raw: const {'width': '${320 / 16}rem', 'max-width': '100%'},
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

### 역할

- 루트의 역할은 두 플랫폼이 다릅니다. Web 은 루트 `<div>` 에 `role="dialog"` 와 `aria-label` 을 붙입니다. `aria-modal` · `aria-expanded` · `aria-controls` 는 붙이지 않습니다. Flutter 는 역할 없이 `Semantics(container: true, label: …)` 로 감쌉니다.
- 루트의 이름은 두 플랫폼 모두 현재 언어의 "창" 입니다(기본 `Window`, 한국어 `창`).
- Web 에서 `attributes` 에 `role` 을 넘기면 `dialog` 대신 그 값이 붙습니다. `aria-label` 은 넘겨도 현재 언어의 이름으로 덮어씁니다.
- 컨트롤 버튼은 Flutter 에서 `Semantics(button: true, label: …)`, Web 에서 `<button type="button">` 과 `aria-label` 을 가집니다. 비활성 버튼은 Flutter 에서 `enabled: false`, Web 에서 `disabled` · `tabindex="-1"` · `aria-disabled="true"` 입니다.
- 패널은 타이틀 바 · 제목 영역 · 컨트롤 줄 · 본문 영역에 `role` 이나 `aria-*` 를 붙이지 않고, Flutter 에서도 역할이나 라벨을 주지 않습니다. 제목은 heading 으로 표시하지 않습니다.

### 키보드

| 키 | 동작 |
| --- | --- |
| `Enter` | 포커스한 컨트롤 버튼(최소화 · 최대화 · 닫기)을 실행합니다. |
| `Space` | 포커스한 컨트롤 버튼을 실행합니다. |
| `Escape` | 패널에는 이 키의 동작이 없습니다. |

패널 자체는 키를 처리하지 않습니다. `Enter` 와 `Space` 는 컨트롤 버튼의 동작입니다(Web 은 네이티브 `<button>`). 타이틀 바 끌기와 두 번 누르기는 포인터로만 합니다. Web 은 문서 순서에 따라 `actions` 의 컨트롤, 최소화 · 최대화 · 닫기, 본문의 컨트롤 순으로 `Tab` 이 지나갑니다.

### 스크린 리더

- Web 은 루트를 "창" 이라는 이름의 dialog 로 알립니다. `aria-modal` 도 포커스 가두기도 없어 탐색 범위는 제한되지 않습니다. Flutter 는 같은 이름을 가진 컨테이너입니다.
- 버튼 이름은 현재 언어를 따릅니다. 한국어에서는 두 플랫폼 모두 "최소화" · "최대화" · "닫기" 입니다. 상태가 바뀌어도 이름은 그대로입니다.
- 제목 · `actions` · 본문에는 패널이 그룹 역할이나 라벨을 더하지 않으며, 넣은 내용이 그대로 읽힙니다.
- 최소화하거나 펼칠 때 따로 알리지 않습니다.

### 포커스 관리

- 패널 루트는 포커스를 받지 않습니다. Flutter 패널에는 `FocusNode` 나 `FocusScope` 가 없고, Web 루트에는 `tabindex` 가 없습니다.
- 포커스 가두기, 나타날 때의 첫 포커스, 닫을 때의 포커스 되돌리기, 배경의 `inert` 처리는 없습니다. Web 이 `role="dialog"` 를 붙여도 같습니다.
- 패널이 포커스를 받도록 만든 부분은 활성 컨트롤 버튼입니다. 비활성 버튼은 `Tab` 순서에서 빠집니다. `actions` · `child` 에 넣은 컨트롤은 각자의 방식대로 포커스를 받습니다.
- 최소화하면 본문이 화면에서 빠지며, 패널은 포커스를 다른 곳으로 옮기지 않습니다. 앱 코드가 본문에 포커스가 있을 때 최소화한다면 다음 포커스 위치도 함께 정합니다.
- Web 의 본문 영역은 넘치면 스크롤하지만 `tabindex` 를 붙이지 않습니다. 키보드로 스크롤할 수 있는지는 브라우저에 달려 있으므로, 포커스를 받는 요소가 없는 긴 본문은 대상 브라우저에서 확인합니다.

### 알려진 제약

- 컨트롤 버튼은 20×20 으로 그리고, 포인터는 24×24 범위까지 받습니다. 기본 버튼 간격 4 에서는 이웃 버튼의 범위가 간격 가운데서 맞닿아 겹치지 않습니다. `controlSpacing` 을 더 줄이면 범위가 겹치고, 겹친 자리는 오른쪽 버튼이 받습니다. Flutter 에서는 첫 버튼의 왼쪽 바깥과 마지막 버튼의 오른쪽 바깥으로는 넓힌 범위가 닿지 않습니다. 컨트롤 줄이 거기서 끝나기 때문입니다.
- 패널을 옮기는 키보드 방법이 없습니다. 타이틀 바 끌기와 두 번 누르기는 포인터 전용입니다. 여기에 연결한 동작은 버튼처럼 키보드로 쓸 수 있는 컨트롤로도 제공합니다.
- `Escape` 로 닫히지 않습니다. 필요하면 앱에서 키 처리를 더합니다.
- Web 의 `role="dialog"` 는 패널의 동작보다 많은 것을 뜻합니다. 모달로 다뤄야 하면 포커스 가두기 · 첫 포커스 · 포커스 되돌리기 · 배경 비활성화를 앱에서 구현하거나, [Dialog](/components/dialog) 를 씁니다.
- 최소화 상태는 보조 기술에 전달되지 않습니다. `aria-expanded`, Flutter 의 펼침 상태 시맨틱, 실시간 알림 없이 본문이 사라집니다.
- 타이틀 바는 별도 영역이나 끌기 핸들로 알려지지 않습니다.
- 루트의 이름은 `title` 이 아니라 "창" 이라는 일반 이름입니다. 한 화면에 패널을 여러 개 놓으면 이 이름으로는 구분할 수 없으므로, 구분이 필요하면 패널 바깥을 감싸 라벨을 붙입니다. Web 의 `attributes` 로 넘긴 `aria-label` 은 적용되지 않습니다.

동작 줄이기 · 고대비 · 색 강제 모드 · 최소 터치 대상처럼 모든 컴포넌트에 함께 적용되는 항목은 [전역 접근성 축](/accessibility)에 있습니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

| 항목 | Flutter | Web |
| --- | --- | --- |
| 창 틀과 본문 | `OutlinedContainer` 안에 타이틀 바와 본문 위젯을 놓습니다. | 루트 `<div role="dialog">` 안에 타이틀 바와 본문 `<div>` 를 놓습니다. |
| 폭을 채우지 않는 본문 | 가로 가운데에 놓입니다. | 왼쪽에 놓입니다. |
| 높이를 정한 본문의 스크롤 | 높이가 하나로 정해진 부모에서 세로로 스크롤합니다. | 루트에 높이를 주면 본문 영역(`overflow: auto`)에서 스크롤합니다. |
| `controlSpacing` 이 닿는 곳 | 컨트롤 버튼 사이 | 컨트롤 버튼 사이, 그리고 제목 영역 · `actions` · 컨트롤 줄 사이 |
| 비활성 버튼에 포인터를 올리기 | 모습이 바뀌지 않습니다. | Hover 바탕(최소화 · 최대화는 `surfaceContainerHigh`, 닫기는 `error`)이 칠해지고 아이콘은 `disabledContent` 로 남습니다. |
| 끌기 훅 | `GestureDetector` 의 pan 콜백 | 타이틀 바의 `pointerdown` 뒤 문서의 이동 · 종료 이벤트 |
| 끌기를 시작하는 때 | Flutter 의 pan 제스처 인식 기준 | 누른 자리에서 2px 이상 움직였을 때 |
| 끌기를 시작하는 버튼 | pan 제스처의 주 버튼 | 눌린 마우스 버튼을 확인하지 않습니다. |
| `globalPosition` 의 기준 | Flutter 의 전역 좌표 | 브라우저 뷰포트 좌표(`clientX` · `clientY`) |
| 끌기 끝과 취소 | `GestureDetector` 의 `onPanEnd` · `onPanCancel` 에 연결합니다. 끌기로 인정된 뒤에는 포인터가 취소돼도 `onTitleBarDragEnd` 를, 인정되기 전에 끝나면 `onTitleBarDragCancel` 을 부릅니다. | 끌기가 시작되기 전에는 둘 다 부르지 않습니다. 시작한 뒤 포인터를 놓으면 `onTitleBarDragEnd`, 브라우저가 포인터를 취소하면 `onTitleBarDragCancel` 을 부르고, 이 콜백이 없으면 `onTitleBarDragEnd` 를 부릅니다. |
| 두 번 누르기 훅 | 타이틀 바를 누른 간격이 `kDoubleTapTimeout`(300ms) 안인지 셉니다. | DOM 의 `dblclick` |
| `actions` 의 활성 버튼을 빠르게 두 번 누르기 | `onTitleBarDoubleTap` 은 불리지 않습니다. | `onTitleBarDoubleTap` 도 불립니다. |
| `actions` 에서 시작한 포인터 이벤트 | 안쪽 컨트롤과 타이틀 바가 Flutter 의 제스처 규칙으로 나눠 받습니다. | `pointerdown` 이 타이틀 바까지 올라가, 끌기 콜백이 있으면 여기서도 끌기가 시작됩니다. |
| 제목 글자 선택 막기 | 타이틀 바 전체를 `SelectionContainer.disabled` 로 감쌉니다. | 제목 요소에 `user-select` 를 끄는 CSS 를 둡니다. |
| 크기 단위 | 타이틀 바 높이 · 안쪽 여백 · 버튼 간격에 테마의 `scaling` 을 곱합니다. | 타이틀 바 높이는 `rem` 이라 브라우저의 기본 글자 크기를 따릅니다. |
| 추가 파라미터 | `key` | `key` 와 [HTML 용 파라미터](#web-전용-파라미터) |

<a id="props-parameters"></a>

## API

`W` 는 Flutter 에서 `Widget`, Web 에서 `Component` 입니다.

### `WindowPanel` 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `title` | `W?` | `null` | 타이틀 바에 표시할 내용 |
| `child` | `W?` | `null` | 본문. `isMinimized` 가 `true` 면 그리지 않습니다. |
| `actions` | `W?` | `null` | 타이틀 바 오른쪽, 기본 컨트롤 버튼 앞에 놓는 슬롯 |
| `closable` | `bool` | `true` | 닫기 버튼 표시 |
| `minimizable` | `bool` | `false` | 최소화 버튼 표시 |
| `maximizable` | `bool` | `false` | 최대화 버튼 표시 |
| `onClose` | `CoreVoidCallback?` | `null` | 닫기 버튼의 콜백. 없으면 버튼이 비활성입니다. |
| `onMinimize` | `CoreVoidCallback?` | `null` | 최소화 버튼의 콜백. 없으면 버튼이 비활성입니다. |
| `onMaximize` | `CoreVoidCallback?` | `null` | 최대화 버튼의 콜백. 없으면 버튼이 비활성입니다. |
| `isMinimized` | `bool` | `false` | 본문을 숨기고 타이틀 바를 남깁니다. |
| `windowPanelStyle` | `CoreWindowPanelStyle?` | `null` | 창 틀 · 타이틀 바 · 본문 · 컨트롤 버튼의 겉모습을 바꾸는 값 묶음 |

`CoreVoidCallback` 은 `void Function()` 입니다.

### 타이틀 바 제스처 콜백

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `onTitleBarDragStart` | `CoreTitleBarDragStartCallback?` | `null` | 끌기 시작. `(localPosition, globalPosition)` 을 받습니다. |
| `onTitleBarDragUpdate` | `CoreTitleBarDragUpdateCallback?` | `null` | 끌며 이동. `(delta, globalPosition)` 을 받습니다. |
| `onTitleBarDragEnd` | `CoreTitleBarDragEndCallback?` | `null` | 끌기 종료 |
| `onTitleBarDragCancel` | `CoreTitleBarDragEndCallback?` | `null` | 끌기 취소 |
| `onTitleBarDoubleTap` | `CoreVoidCallback?` | `null` | 타이틀 바 두 번 누르기. 최대화와 복원을 번갈아 할 때 씁니다. |

### `CoreOffset`

끌기 콜백이 받는 좌표와 이동량입니다. `CoreOffset(dx, dy)` 로 만들고, `CoreOffset.zero` 는 원점입니다.

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `dx` | `double` | 가로 값(logical px) |
| `dy` | `double` | 세로 값(logical px) |

### Web 전용 파라미터

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `id` | `String?` | 루트 요소의 HTML id |
| `classes` | `String?` | 루트에 더하는 CSS 클래스 |
| `css` | `Styles?` | 루트에 더하는 인라인 스타일 |
| `attributes` | `Map<String, String>?` | 루트에 더하는 HTML 속성 |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | 루트에 연결하는 DOM 이벤트 처리기 |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreWindowPanelStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `borderRadius` | `CoreBorderRadius?` | Corner radius applied to the outer window frame. |
| `titleBarColor` | `CoreColor?` | Custom title bar background colour. |
| `titleBarHeight` | `double?` | Custom title bar height (pre-scaling). |
| `titleBarPadding` | `CoreEdgeInsets?` | Custom padding inside the title bar (pre-scaling). |
| `contentPadding` | `CoreEdgeInsets?` | Custom content area padding (pre-scaling). |
| `controlSpacing` | `double?` | Custom spacing between adjacent control buttons (pre-scaling). |
| `containerBorderWidth` | `double?` | Custom container border width (logical/CSS px) — drives both the outer frame border and the inner title-bar radius shrink. |
| `shadowColor` | `CoreColor?` | Custom base colour of the drop shadow (e.g. a tinted shadow). |
| `shadow` | `List<CoreShadowLayer>?` | Custom frame drop-shadow layer geometry (tinted by [shadowColor]). |
| `surfaceColor` | `CoreColor?` | Custom outer window frame background colour. |
| `borderColor` | `CoreColor?` | Custom border colour for the outer frame. |
| `titleStyle` | `CoreTextStyle?` | Custom title text typography (role + colour + weight overlay). |
| `contentStyle` | `CoreTextStyle?` | Custom content area typography (role + colour). |
| `controlButtonStyle` | `CoreButtonStyle?` | Custom look for the non-close control buttons (minimize / maximize) — a `Button` style, passed to the `Button` as is so the button sets its own final look. |
| `closeButtonStyle` | `CoreButtonStyle?` | Custom look for the close control button — a `Button` style. |
| `controlIconStyle` | `CoreIconStyle?` | Custom control button icon size (colour follows the button's per-state foreground) — an `Icon` style. |

<!-- STYLE_TABLE:END -->

<Note>

위 표의 설명에 더해 알아 둘 동작입니다.

- `controlSpacing`: Web 에서는 컨트롤 버튼 사이뿐 아니라 타이틀 바의 제목 영역 · `actions` · 컨트롤 줄 사이 간격에도 씁니다.
- `controlButtonStyle` · `closeButtonStyle`: 넘긴 값이 그대로 전부를 대신하지 않습니다. 패널의 기본 버튼 모습 위에 적은 필드를 합친 값을 `Button` 에 넘깁니다.

</Note>

## 관련 컴포넌트

<Cards columns="2">
<Card title="Window" href="/components/window" more="문서 보기">

이동 · 크기 조절 · 스냅을 갖춘 여러 창을 관리합니다. 창 틀은 `WindowPanel` 이 그립니다.

</Card>
<Card title="Dialog" href="/components/dialog" more="문서 보기">

확인이나 입력을 받는 동안 흐름을 멈추는 모달 대화상자입니다.

</Card>
<Card title="Drawer" href="/components/drawer" more="문서 보기">

화면 가장자리에서 밀어 여는 패널입니다.

</Card>
<Card title="Card" href="/components/card" more="문서 보기">

창 모양 없이 콘텐츠를 묶는 카드입니다.

</Card>
</Cards>

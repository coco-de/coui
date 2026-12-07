---
title: Clickable
description: 임의의 child 를 인터랙티브하게 만드는 크로스플랫폼 클릭 래퍼 (인프라)
category: infra
platforms: [flutter, web]
related: [button, outlined-container, focus-outline]
tags: [infra, interaction, click, hover, focus]
template: v2
source: infra/clickable
---

# Clickable

<a id="live-preview"></a>
<a id="사용법"></a>

## 플레이그라운드

카드를 눌러 `onPressed`가 불리는 것을 보고, 값을 바꾼 뒤 만들어진 코드를 복사하세요. 코드는 두 플랫폼에서 그대로 씁니다. 코드의 `increment`는 누른 횟수 `count`를 올리고 화면을 다시 그리는 앱의 함수입니다.

<Playground component="clickable" />

`pressedScale`의 차이는 마우스나 손가락으로 누를 때 보이고, 포커스 링은 키보드(`Tab`)로 포커스를 옮겨 오면 보입니다. `borderRadius`를 `radius16`으로 둔 것은 링의 모서리를 `Card`의 모서리에 맞추려는 것입니다.

`Clickable`은 `child`를 감싸 누를 수 있게 만드는 인프라 부품입니다. 커서, 포커스 링, 누름 피드백, 키보드 활성화(`Enter` · `Space`), 버튼 역할을 맡습니다. 글자색 · 배경 · 테두리 · 여백 같은 모양은 정하지 않으므로 `child`에서 정합니다.

Flutter의 `Button`과 두 플랫폼의 `Checkbox` · `Toggle` 같은 컴포넌트가 이 위에 만들어져 있습니다. Jaspr Web의 `Button`은 `Clickable`을 쓰지 않고 `<button>`이나 `<a>`를 직접 그립니다. 앱에서 직접 쓸 일은 드뭅니다. 커스텀 클릭 영역을 만들 때 `GestureDetector`를 바로 쓰는 대신 사용하면 클릭 · 키보드 · 포커스 · 비활성 처리를 두 플랫폼에서 같은 이름의 API로 받습니다. 길게 누르기와 보조 버튼 같은 세부 제스처는 [플랫폼마다 다릅니다](#플랫폼마다-불리는-콜백).

```dart
Clickable(
  onPressed: () {},
  child: Card(child: Text('클릭 가능한 영역').bodyMedium),
)
```

## 구조

<Anatomy demo="clickable/anatomy">
<AnatomyItem part="container" name="Clickable">

`child`를 감싼 바깥 영역입니다. 커서, 누름 피드백, 비활성 흐림, 포커스 링이 여기에 걸립니다. 스스로 그리는 배경이나 테두리, 여백은 없습니다.

</AnatomyItem>
<AnatomyItem part="label" name="child">

평소에 화면에 보이는 내용입니다. 이 그림에서는 테두리 `Card`와 그 안의 글자입니다. 글자는 접근 가능한 이름이 됩니다.

</AnatomyItem>
</Anatomy>

<a id="동작-스펙-behavior"></a>

## 상태

<Preview demo="clickable/states" />

| 상태 | 켜지는 때 | 달라지는 것 |
| --- | --- | --- |
| 기본 | `enabled: true`(기본값) | 누를 수 있다는 커서가 나옵니다. 모양은 `child` 그대로입니다 |
| 호버 | 포인터를 올릴 때 | 모양은 바꾸지 않고 `onHover`로 알립니다. Flutter에서 `engageOnHover`를 켠 경우는 [Flutter 전용](#flutter-전용)을 보세요 |
| 누름 | 누르는 동안, 키보드로 활성화한 직후(Jaspr Web의 예외는 [알려진 제약](#알려진-제약)) | 기본값에서는 0.97배(`pressedScale`)로 줄어듭니다 |
| 포커스 | 키보드로 포커스를 옮겼을 때 | 포커스 링이 나타납니다 |
| 비활성 | `enabled: false` | 전체 불투명도가 50%(`disabledOpacity`)가 되고, 누를 수 없다는 커서가 나옵니다 |

<Note>

그림의 세 번째 칸은 `FocusOutline(focused: true)`로 그려 둔 링입니다. `Clickable`의 링은 키보드로 포커스를 옮겼을 때 나타납니다.

</Note>

### 비활성

- `enabled: false`는 누르기와 관련된 콜백(`onPressed` · `onDoubleTap` · `onLongPress`, 누름 · 보조 버튼 콜백)을 막고 포커스 이동에서 뺍니다. `onHover`는 [플랫폼마다 다릅니다](#플랫폼마다-불리는-콜백).
- `onPressed`를 `null`로 두는 것은 비활성이 아닙니다. 커서, 포커스, 누름 모습, 활성 상태의 버튼 안내가 그대로 남습니다. 누를 수 없게 하려면 `enabled: false`를 줍니다.
- `Clickable`은 선택이나 체크 같은 상태를 스스로 갖거나 바꾸지 않습니다. 상태는 앱이나 감싸는 컴포넌트가 들고 `onPressed`에서 바꿉니다.
- Flutter에서는 실행 중에 `enabled` · `focusOutline`을 바꾸거나 `marginAlignment`, 스타일의 `pressedTranslate` · `pressedBoxShadow`를 넣고 빼면, 감싸는 위젯 구성이 달라져 `child`가 다시 만들어질 수 있습니다. 남아야 하는 상태는 `Clickable` 바깥에 두세요.

### 누름 피드백

`enableFeedback`(기본 `true`)이 켜져 있으면 누르는 동안 `pressedScale` 배율로 줄어듭니다. `pressedTranslate`와 `pressedBoxShadow`를 정했다면 이동과 그림자도 함께 적용합니다. 전환 시간은 `clickableStyle`의 `pressDuration`(`Duration`, 기본 100ms)이고, `pressedScale`은 단위 없는 배율입니다.

`enableFeedback: false`는 누름 모습을 끕니다. Flutter에서는 탭 소리와 `TapSemanticEvent`도 보내지 않습니다. Flutter의 탭 소리는 Android · iOS · Fuchsia에서 테마의 `tapSoundEnabled`(기본 `true`)가 켜져 있을 때 `onPressed`와 함께 납니다.

키보드로 활성화할 때의 누름 모습은 다음과 같습니다.

| 키 | Flutter | Jaspr Web |
| --- | --- | --- |
| `Space` | 활성화할 때마다 `pressDuration` 동안 보입니다 | 키를 누르고 있는 동안 보입니다. `onPressed`가 `Clickable`을 다시 그리면 보이지 않습니다 |
| `Enter` | 활성화할 때마다 `pressDuration` 동안 보입니다 | 활성화할 때마다 `pressDuration` 동안 보입니다. `onPressed`가 `Clickable`을 다시 그리면 보이지 않습니다 |

Jaspr Web의 누름 모습은 `CoUIWeb` 루트가 함께 싣는 CSS 규칙이 그리므로, `CoUIWeb` 아래에 두어야 보입니다. Web에서는 마우스처럼 올려 둘 수 있는 포인터를 누른 채 밖으로 끌면 누름 모습이 풀립니다.

## 제스처와 콜백

### 활성화

`onPressed`는 클릭 · 탭으로, 그리고 포커스가 있을 때 `Enter` · `Space`로 불립니다. 인자는 없습니다. Jaspr Web에서 키 입력은 `Clickable` 자신에서 난 것만 받지만, `click`은 안쪽 요소에서 올라온 것도 받습니다.

### 두 번 누르기

`onDoubleTap`을 주면 두 번째 누름은 `onPressed` 대신 `onDoubleTap`으로 옵니다. 첫 누름의 `onPressed`는 두 번째 누름을 기다리지 않고 바로 불리므로, `onDoubleTap`을 더해도 한 번 누르기는 늦어지지 않습니다. 빠르게 두 번 누르면 `onPressed` 한 번과 `onDoubleTap` 한 번입니다. 키보드 활성화는 늘 `onPressed` 한 번으로 칩니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 두 번 누르기 판정 | 두 번의 누름이 시작된 간격이 300ms 미만일 때입니다. 처리한 시각이 아니라 포인터 이벤트에 담긴 시각으로 잽니다 | 브라우저가 세는 클릭 횟수와 `dblclick` 이벤트를 따릅니다 |
| `onPressed` 없이 `onDoubleTap`만 줄 때 | 불리지 않습니다. `onPressed`도 함께 주세요 | 불립니다 |

Flutter에서 시각이 담기지 않은 합성 이벤트(자동화 도구 · 테스트)는 처리한 시각으로 잽니다. 이런 누름은 시각이 담긴 누름과 짝이 되지 않습니다.

### 길게 누르기

| 플랫폼 | 동작 |
| --- | --- |
| Flutter | `GestureDetector`의 길게 누르기입니다. `onLongPress`로 길게 누르기가 인정되면 그 누름의 `onPressed`는 불리지 않습니다. 시작 · 이동 · 끝 콜백과 보조 · 가운데 버튼의 길게 누르기도 받습니다 |
| Jaspr Web | `onLongPress`만 부릅니다. 마우스 버튼을 누른 채(`mousedown`) 500ms가 지나면 부르고, 그 전에 놓거나 포인터가 밖으로 나가면 취소합니다. 어느 마우스 버튼인지는 가리지 않습니다. 부른 뒤 같은 영역에서 주 버튼을 놓으면 `click`이 이어져 `onPressed`도 불립니다. 키보드에는 길게 누르기가 없습니다 |

<Note>

Web에서 한 영역에 `onPressed`와 `onLongPress`를 함께 주면 길게 누른 뒤에 두 콜백이 모두 불릴 수 있습니다. 두 동작이 이어서 실행되면 안 되는 화면에서는 두 콜백을 함께 주지 마세요.

</Note>

### 플랫폼마다 불리는 콜백

| 콜백 | Flutter | Jaspr Web |
| --- | --- | --- |
| `onPressed` · `onDoubleTap` · `onLongPress` | 부릅니다 | 부릅니다. 위의 차이가 있습니다 |
| `onHover` | 마우스처럼 올려 둘 수 있는 포인터가 드나들 때 부릅니다. 비활성이거나 Flutter가 터치 입력 모드이면 `true`를 알리지 않습니다 | `mouseenter` · `mouseleave`에 부릅니다. 비활성이어도 부릅니다 |
| `onFocus` | 포커스 표시를 보일 때를 따릅니다. 터치 입력 모드에서는 `true`를 알리지 않습니다. `child` 안의 요소가 포커스를 받아도 `true`를 알립니다 | `focusin` · `focusout`에 부릅니다. 안쪽 요소가 포커스를 얻거나 잃어도 부릅니다 |
| `onTapDown` · `onTapUp` · `onTapCancel` | 부릅니다 | 부르지 않습니다 |
| `onSecondaryTapDown` · `onSecondaryTapUp` · `onSecondaryTapCancel` | 부릅니다 | 부르지 않습니다 |
| `onTertiaryTapDown` · `onTertiaryTapUp` · `onTertiaryTapCancel` | 부릅니다 | 부르지 않습니다 |
| `onLongPressStart` · `onLongPressMoveUpdate` · `onLongPressUp` · `onLongPressEnd` | 부릅니다 | 부르지 않습니다 |
| `onSecondaryLongPress` · `onTertiaryLongPress` | 부릅니다 | 부르지 않습니다 |

Web은 부르지 않는 콜백도 생성자에서 받기는 합니다. 필요하면 `eventHandlers`로 `pointerdown` · `pointerup` · `contextmenu` 같은 DOM 이벤트를 직접 듣습니다. 이렇게 직접 단 처리기는 `enabled: false`여도 `Clickable`이 막지 않습니다.

<Code language="dart" title="Jaspr Web — 보조 버튼 메뉴">
Clickable(
  onPressed: openFile,
  eventHandlers: {
    'contextmenu': [
      (event) {
        event.preventDefault();
        openFileMenu();
      },
    ],
  },
  child: Text('파일'),
)
</Code>

<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

모양을 직접 정한 콘텐츠에 인터랙션만 붙일 때 씁니다.

- 카드 · 타일 · 목록 행처럼 모양은 직접 정하고 클릭 · 포커스 · 키보드 · 비활성 처리가 필요할 때
- 새 컨트롤을 만들면서 그 처리를 얹을 때

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 컴포넌트 |
| --- | --- |
| 버튼의 모양까지 필요할 때 | [Button](/components/button) |
| 목적지로 이동하는 링크일 때 | [Link](/components/link) |
| 포인터를 올렸을 때의 효과만 필요할 때 | [Hover](/components/hover) |
| 포커스를 이미 관리하는 컨트롤에 링만 그릴 때 | [FocusOutline](/components/focus-outline) |

<a id="do"></a>

### 더 구체적인 역할을 만들 때

`semanticsButton`은 기본 `true`라 `Clickable`이 스스로를 버튼으로 알립니다. checkbox · switch · tab처럼 더 구체적인 역할을 가진 컴포넌트를 만들 때 이를 끄지 않으면 실제 역할과 다른 "버튼"으로 읽힐 수 있습니다. `false`로 끈 뒤 자기 역할과 상태를 직접 붙입니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
Semantics(
  checked: checked,
  child: Clickable(
    onPressed: toggle,
    semanticsButton: false, // 버튼 표시를 끄고 체크 상태를 바깥에서 알립니다
    child: checkVisual,
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
Clickable(
  onPressed: toggle,
  semanticsButton: false, // 버튼 역할을 끄고 아래에서 역할을 붙입니다
  attributes: {'role': 'checkbox', 'aria-checked': '$checked'},
  child: checkVisual,
)
```

  </TabItem>
</Tabs>

<a id="dont"></a>

### 아이콘만 담을 때

`Clickable`에는 자체 이름이 없고, `child`가 그린 글자가 접근 가능한 이름이 됩니다. 아이콘만 담으면 이름 없는 버튼으로 읽히므로 이름을 직접 붙입니다.

<Code language="dart" title="이렇게 하지 마세요">
// 이름 없는 버튼으로 읽힙니다
Clickable(
  onPressed: handleClose,
  child: Icon(LucideIcons.x),
)
</Code>

<Split>

<Code language="dart" title="이렇게 하세요 — Flutter">
MergeSemantics(
  child: Semantics(
    label: '닫기',
    child: Clickable(
      onPressed: handleClose,
      child: Icon(LucideIcons.x),
    ),
  ),
)
</Code>

<Code language="dart" title="이렇게 하세요 — Jaspr Web">
Clickable(
  onPressed: handleClose,
  attributes: {'aria-label': '닫기'},
  child: Icon(LucideIcons.x),
)
</Code>

</Split>

### 안에 다른 컨트롤을 넣지 않기

`child`에는 따로 누르지 않는 콘텐츠를 두세요. 안에 버튼 같은 컨트롤을 넣으면 두 플랫폼의 반응이 갈립니다. Flutter에서는 안쪽의 누를 수 있는 위젯이 탭을 가져가고, Web에서는 안쪽의 `click`이 위로 올라와 바깥 `onPressed`도 불립니다. 안쪽에서 이벤트를 멈추면 올라오지 않습니다.

## 배치

`Clickable`은 자기 여백을 두지 않고 `child`의 크기를 따릅니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 크기 | 감싸는 위젯이 크기를 더하지 않아 `child`의 크기가 그대로 쓰입니다 | `inline-flex`인 `<div>`가 `child`의 크기를 따르고 부모 폭을 넘지 않습니다 |
| 안의 글자 | 드래그로 선택되지 않습니다 | 드래그로 선택되지 않습니다 |
| 최소 터치 타깃 | 넓히지 않습니다 | 넓히지 않습니다 |

`marginAlignment`는 Flutter에서만 동작합니다. 콘텐츠를 `Align`으로 감싸는데, 이 `Align`은 누름 영역 안쪽에 놓입니다. 부모의 폭이나 높이에 한계가 있으면 `Align`은 그 방향을 끝까지 차지하고, 차지한 자리 전체가 누름 영역이 됩니다. 포커스 링도 그 둘레에 그려집니다. Web은 값을 받지만 쓰지 않으므로 바깥 요소의 CSS로 정렬합니다.

<Code language="dart" title="Flutter">
Clickable(
  onPressed: openAll,
  marginAlignment: Alignment.centerLeft,
  child: Text('전체 보기'),
)
</Code>

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

누름 피드백 · 비활성 흐림 · 포커스 링 · 전환 시간은 `clickableStyle`(`CoreClickableStyle`) 하나로 바꿉니다. 배경 · 테두리 · 여백 같은 모양은 `child`에서 정합니다. 커서는 이 스타일에 없습니다.

### 링 모서리를 child에 맞추기

기본 링 모서리는 `CoreRadius.radius4`입니다. `Card`처럼 모서리가 더 둥근 `child`라면 `borderRadius`를 같은 값으로 줍니다.

```dart
Clickable(
  onPressed: openSettings,
  clickableStyle: CoreClickableStyle(
    borderRadius: CoreBorderRadius.all(CoreRadius.radius16),
  ),
  child: Card(
    variant: CoreCardVariant.outlined,
    child: Text('설정 열기'),
  ),
)
```

### 줄이는 대신 내려앉기

`pressedScale: 1.0`은 축소를 끕니다. `pressedTranslate`를 주면 누르는 동안 그 거리만큼 이동합니다.

```dart
Clickable(
  onPressed: openSettings,
  clickableStyle: CoreClickableStyle(
    pressedScale: 1.0,
    pressedTranslate: CoreOffset(0, CoreSpace.space2),
  ),
  child: Card(child: Text('설정 열기')),
)
```

### 포커스 링 스타일

기본 링은 `focusRing` 색이고 `borderWidth`는 2, `align`(`child` 가장자리에서 링 바깥선까지)은 4라서 `child`와 링 사이가 2만큼 빕니다. 그 사이를 칠하는 `offsetColor`는 투명입니다. `focusOutlineStyle`(`CoreFocusOutlineStyle`)은 두 플랫폼이 읽는 필드가 다릅니다.

| 필드 | Flutter | Jaspr Web |
| --- | --- | --- |
| `borderColor` · `borderWidth` · `align` · `offsetColor` | 읽습니다 | 읽습니다 |
| `borderRadius` | 읽습니다. 없으면 `clickableStyle.borderRadius`를 씁니다 | 읽지 않습니다. 링은 `clickableStyle.borderRadius`가 정한 바깥 모서리를 따릅니다 |
| `duration` | 읽습니다. 없으면 150ms입니다 | 읽지 않습니다 |
| `ringOpacity` | 읽습니다 | 읽지 않습니다 |
| `circleBorderRadius` | 쓰이지 않습니다. `Clickable`의 링은 사각형 방식입니다 | 읽지 않습니다 |

모든 `Clickable`의 링 색 · 두께 · 거리를 바꿀 때는 `CoreComponentTheme.focusOutline`이 아니라 `CoreClickableTheme`의 `style.focusOutlineStyle`을 씁니다. `Clickable`이 이 값들을 자기 기본값으로 채워 링을 그리기 때문에 `focusOutline` 테마의 같은 값은 닿지 않습니다.

<a id="resolve-chain"></a>

### 값이 정해지는 순서

뒤로 갈수록 우선하고, 필드마다 따로 합쳐집니다. `focusOutlineStyle`은 그 안의 필드까지 하나씩 합쳐집니다.

```text
CoreClickableStyle의 default* 상수   // 디자인 시스템 기본값
  → CoreClickableTheme.style        // 앱 전체
  → clickableStyle                  // 하나만
```

```dart
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: CoreComponentTheme(
    clickable: CoreClickableTheme(
      style: CoreClickableStyle(pressedScale: 0.95),
    ),
  ),
)
```

이 테마는 `Clickable` 위에 만든 컴포넌트에도 닿습니다. 컴포넌트가 자기 `clickableStyle`로 정한 필드는 그 값이 이깁니다. 예를 들어 Flutter `Button`은 `pressedScale` · `pressDuration` · `disabledOpacity`를 스스로 정하므로 이 예의 값이 닿지 않습니다.

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

이미 만든 `Clickable` 인스턴스에 스타일을 덧붙일 때는 `withStyle` 체인을 씁니다. 생성자의 `clickableStyle`에 주는 것과 같게 동작하고, 구성해 둔 위젯 · 컴포넌트에 바로 이어 쓸 수 있습니다. 여러 번 이으면 겹치는 값은 뒤의 것이 이깁니다.

`.radius9999`처럼 Core 토큰 상수와 이름이 같은 getter도 있습니다. `withStyle`을 한 번 더 줄인 표기이고, 이름이 곧 값이라(`radius9999` == `CoreRadius.radius9999`) 어느 컴포넌트에서 써도 뜻이 같습니다. `radius0` · `radius2` · `radius4` · `radius6` · `radius8` · `radius10` · `radius12` · `radius14` · `radius16` · `radius20` · `radius24` · `radius28` · `radius32` · `radius36` · `radius40` · `radius48` · `radius56` · `radius64` · `radius9999`가 있고, 모두 `borderRadius` 하나를 바꿉니다.

<Preview component="clickable" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class ClickableChainExample extends StatelessWidget {
  const ClickableChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Clickable(
          onPressed: () {},
          child: Card(child: Text('클릭 가능한 영역').bodyMedium),
        )
        .withStyle(
          const CoreClickableStyle(
            disabledOpacity: CoreOpacity.opacity30,
            duration: Duration(milliseconds: CoreDuration.fast),
            pressDuration: Duration(milliseconds: CoreDuration.instant),
          ),
        )
        .radius16;
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class ClickableChainExample extends StatelessComponent {
  const ClickableChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return Clickable(
          onPressed: () {},
          child: Card(child: Text('클릭 가능한 영역').bodyMedium),
        )
        .withStyle(
          const CoreClickableStyle(
            disabledOpacity: CoreOpacity.opacity30,
            duration: Duration(milliseconds: CoreDuration.fast),
            pressDuration: Duration(milliseconds: CoreDuration.instant),
          ),
        )
        .radius16;
  }
}
```

  </TabItem>
</Tabs>
<!-- CHAIN_SNIPPET:END -->

<Note>

이 예제의 `duration` · `pressDuration`은 기본값과 같고, `disabledOpacity`는 비활성일 때만 쓰입니다. 예제에서 기본 모습과 달라지는 것은 `.radius16`이 바꾼 모서리이며, 포커스 링에서 확인할 수 있습니다.

</Note>

<a id="접근성-accessibility"></a>

## 접근성

`Clickable`은 스스로를 버튼으로 알립니다. 이 위에 만드는 컴포넌트가 각자 챙기지 않아도 되도록 역할과 활성 · 비활성 상태를 여기서 한 번 붙입니다.

### 역할

| 플랫폼 | 붙이는 것 |
| --- | --- |
| Flutter | `Semantics`의 `enabled`(`semanticsEnabled ?? enabled`) · `button`(`semanticsButton`) · `selected`(`semanticsSelected`) |
| Jaspr Web | 바깥 `<div>`에 `role="button"`. 활성이면 `tabindex="0"`, 비활성이면 `aria-disabled="true"`. `semanticsSelected`를 주면 `aria-selected` |

- `semanticsButton`은 기본 `true`입니다. 더 구체적인 역할을 가진 컴포넌트는 `false`를 준 뒤 자기 역할을 붙입니다. Web은 `role`만 빠지고 `tabindex`는 남습니다. 더 구체적인 컨트롤도 여전히 포커스 대상입니다.
- Web은 `attributes`를 마지막에 합칩니다. 감싸는 컴포넌트가 준 `role` · `tabindex` · `aria-selected` 같은 속성이 기본값을 덮습니다.
- Flutter는 `onPressed`가 불릴 때 `TapSemanticEvent`도 보냅니다. `enableFeedback: false`이거나 `onDoubleTap`으로 간 누름에서는 보내지 않습니다. 테마의 `tapSoundEnabled`를 꺼도 이 이벤트는 보냅니다.
- `semanticsEnabled`(Flutter 전용)는 보조 기술에 알리는 활성 상태만 따로 정합니다. 메뉴 행처럼 포커스는 받되 비활성으로 알려야 하면 `enabled`는 `true`로 두고, `onPressed`를 비우고, `semanticsEnabled: false`를 줍니다. Web은 `enabled`를 `true`로 두고 `onPressed`를 비운 채 `attributes`에 `aria-disabled`를 줍니다.

### 키보드

| 키 | 동작 |
| --- | --- |
| `Enter` | 활성화(`onPressed` 호출) |
| `Space` | 활성화(`onPressed` 호출) |

`Clickable`이 직접 연결하는 키는 이 둘입니다. `Escape` · 방향키 · `Home` · `End`에는 아무것도 연결하지 않습니다. Flutter에서는 앱의 단축키가 `ActivateIntent`로 보내는 다른 키도 같은 활성화를 부릅니다. `enabled: false`이면 키로 활성화되지 않습니다.

Web은 `keydown`이 자기 요소에서 났을 때만 활성화합니다. 안쪽의 포커스 가능한 컨트롤에서 난 키 입력이 위로 올라와 한 번 더 활성화되지 않게 하려는 것으로, 네이티브 `<button>`과 같은 방식입니다. 자기 요소에서 난 `Enter` · `Space`는 브라우저 기본 동작(페이지 스크롤 등)을 막습니다. 다만 안쪽이 네이티브 `<button>`(`Enter` · `Space`)이나 `<a>`(`Enter`)이면 키 입력이 `click`이 되어 올라오므로 바깥 `onPressed`도 불립니다.

### 스크린 리더

- 기본 설정에서는 접근성 트리에 버튼 역할과 활성 · 비활성 상태가 실립니다. 이름은 `child`가 그린 글자에서 옵니다.
- `semanticsSelected`는 선택 상태를 알립니다. `null`(기본값)은 `false`와 다릅니다. 선택이라는 개념이 없다는 뜻이라 아무것도 알리지 않습니다.
- 상위 컴포넌트가 역할을 바꾸는 방법은 두 플랫폼 모두 `semanticsButton: false`를 주고 자기 역할을 붙이는 것입니다. Web은 `attributes`의 `role`로 기본 역할을 덮을 수도 있습니다.

### 포커스 관리

두 플랫폼 모두 포커스를 받을 수 있고, 비활성이면 탭 순서에서 빠집니다. 포커스를 가두거나 되돌리는 처리는 어느 쪽에도 없습니다. 처음 포커스를 정하는 `autofocus` 파라미터도 없습니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 포커스 대상 | `FocusNode`를 직접 갖습니다. `focusNode`를 넘기면 그것을 씁니다 | `tabindex="0"`으로 브라우저 포커스를 씁니다 |
| 비활성 | `FocusableActionDetector(enabled:)`가 포커스를 받지 못하게 합니다. `MediaQuery`의 `navigationMode`가 `directional`이면 비활성이어도 포커스를 받을 수 있습니다 | `tabindex`를 붙이지 않습니다. `attributes`로 주면 그 값이 쓰입니다 |
| 누를 때 | 누르는 것만으로는 `Clickable`이 포커스를 옮기지 않습니다 | 포커스 이동은 브라우저를 따릅니다 |
| 링 | `FocusOutline`으로 그립니다. 키보드 · 마우스 입력 모드에서 포커스가 있을 때 보이고(`child` 안의 요소가 포커스를 가져도 보입니다), 터치 입력 모드에서는 보이지 않습니다 | CSS `:focus-visible`로 그립니다. `Clickable` 요소 자체에 `:focus-visible`이 맞을 때 보입니다 |
| 이벤트 | `onFocus`는 링과 같은 때를 따릅니다 | `focusin` 처리기는 `onFocus`를 넘겼을 때만 붙습니다. `focusout` 처리기는 키보드 누름 표시를 지우는 데도 쓰여 늘 붙습니다 |

`focusOutline`은 기본 `true`이고, `false`로 링을 끌 수 있습니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| 공통 | 자체 이름이 없습니다. 아이콘만 담은 `Clickable`은 이름 없는 버튼으로 읽힙니다. 이름은 앱이 붙입니다([아이콘만 담을 때](#아이콘만-담을-때)) |
| 공통 | `focusOutline: false`이면 `Clickable`의 링이 없어지고, Web은 평소 화면에서 브라우저 기본 외곽선도 보이지 않습니다. 끌 때는 포커스 표시를 따로 마련하세요 |
| 공통 | `Enter` · `Space`를 누르고 있으면 키 반복에 따라 `onPressed`가 여러 번 불릴 수 있습니다 |
| Flutter | `onDoubleTap`을 준 경우, 포인터로 누른 뒤 보조 기술로 활성화하면 간격과 상관없이 `onDoubleTap`이 불릴 수 있습니다 |
| 공통 | 비활성이어도 접근성 정보에서 빠지지 않고 비활성 상태로 표시됩니다. 기본 설정에서는 "비활성 버튼"입니다 |
| 공통 | 최소 터치 타깃을 넓히지 않습니다. 작은 `child`는 크기를 충분히 잡으세요 |
| Jaspr Web | `onPressed`가 상태를 바꿔 `Clickable`을 다시 그리면 `Enter` · `Space`의 누름 모습이 바로 지워져 보이지 않습니다. 플레이그라운드가 이 경우입니다 |
| Jaspr Web | `Space`를 `keydown`에서 활성화하고 키 반복을 가리지 않습니다. `keyup`에서 활성화하는 `<button>`과 달라, `Space`를 누르고 있으면 반복해서 불릴 수 있습니다 |
| Jaspr Web | `clickableStyle`이나 테마에서 `duration` · `pressDuration`, 또는 링의 `borderColor` · `borderWidth` · `align` · `offsetColor`를 기본값과 다르게 주면, 그 `Clickable`의 전환은 동작 줄이기를 켜도 적은 시간 그대로 움직입니다 |

#### 동작 줄이기

Flutter는 동작 줄이기를 켜면 500ms 이하인 누름 전환과 링 전환 시간을 0으로 줄입니다. Web은 시간과 링 값이 기본값일 때 전환 시간이 0이 됩니다. 값을 바꿨을 때의 차이는 위 표를 보세요.

전역으로 적용되는 축(동작 줄이기 · 고대비 · 색 강제 모드 · 최소 터치 타깃)은 [전역 접근성 축](/accessibility)에 있습니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

클래스 이름과 주요 파라미터 이름은 같습니다. 다음은 다르게 동작하거나 한쪽에만 있는 것입니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 감싸는 방식 | 제스처 · 포커스 · 접근성 정보를 붙이는 위젯으로 감쌉니다 | `<div>` 하나로 감쌉니다 |
| `child` 타입 | `Widget`(필수) | `Component?`(반드시 넘겨야 하지만 `null`도 받습니다) |
| 활성화 | `GestureDetector` · `ActivateIntent` | `click` · `dblclick` · `keydown` · `keyup` |
| 누름 표시 | 위젯 상태에 따른 `Transform` 애니메이션 | CSS `:active`, 키보드 누름은 DOM 클래스 표시 |
| 역할 · 선택 | `Semantics(button:, selected:)` | `role="button"` · `aria-selected` |
| 외부에서 포커스와 상태 다루기 | `FocusNode` · `WidgetStatesController` | DOM 포커스와 직접 넘긴 속성 |
| 커서 | `mouseCursor`. 기본은 활성 `click`, 비활성 `forbidden` | 활성 `pointer`, 비활성 `not-allowed`. `css`로 덮을 수 있습니다 |
| 세부 포인터 · 길게 누르기 콜백 | 부릅니다 | `onLongPress` 말고는 받기만 하고 부르지 않습니다 |
| 두 번 누르기 | `onPressed`가 있어야 합니다. 간격은 300ms 미만입니다 | `onPressed` 없이도 됩니다. 브라우저의 판정을 따릅니다 |
| 길게 누른 뒤 | `onLongPress`가 인정되면 `onPressed`는 불리지 않습니다 | 같은 영역에서 주 버튼을 놓으면 `onPressed`도 불립니다 |
| 비활성일 때 `onHover` | `true`를 알리지 않습니다 | 부릅니다 |
| 안쪽 컨트롤을 누를 때 | 안쪽의 누를 수 있는 위젯이 탭을 가져갑니다 | `click`이 올라와 바깥 `onPressed`도 불립니다 |
| `marginAlignment` | `Align`으로 감쌉니다 | 쓰지 않습니다 |
| `focusOutlineStyle` | `circleBorderRadius`를 뺀 필드를 읽습니다 | `borderColor` · `borderWidth` · `align` · `offsetColor`만 읽습니다 |
| `clickableStyle.duration` | `Clickable`의 누름 · 링 전환에는 쓰지 않습니다 | 시간 · 링 값 중 하나라도 기본값과 다를 때 링과 눌림 그림자의 전환 시간이 됩니다 |
| 한쪽에만 있는 파라미터 | [Flutter 전용](#flutter-전용) | [Web 전용](#web-전용) |

### Web에서 불리지 않는 이벤트 처리기

Jaspr Web의 `Clickable`은 생성자로 이벤트 처리기를 받지만, 자기가 쓰는 DOM 이벤트에는 자기 처리기를 대신 답니다. 아래는 넘겨도 불리지 않습니다.

| 넘긴 것 | 대신 쓸 것 |
| --- | --- |
| `onClick` | `onPressed` |
| `onMouseEnter` · `onMouseLeave` | `onHover` |
| `onKeyDown` · `onKeyUp` | 같은 일을 하는 파라미터가 없습니다. 위로 올라오는 키 이벤트를 바깥 요소에서 듣습니다 |
| `eventHandlers`의 `click` | `onPressed` |
| `eventHandlers`의 `mouseenter` · `mouseleave` | `onHover` |
| `eventHandlers`의 `mousedown` · `mouseup` | `eventHandlers`의 `pointerdown` · `pointerup` |
| `eventHandlers`의 `keydown` · `keyup` | 같은 일을 하는 파라미터가 없습니다. 위로 올라오는 키 이벤트를 바깥 요소에서 듣습니다 |
| `eventHandlers`의 `focusout` | `onFocus` |
| `eventHandlers`의 `focusin`(`onFocus`를 줄 때) · `dblclick`(`onDoubleTap`을 줄 때) | `onFocus` · `onDoubleTap` |
| `onInput` · `onChange` | `eventHandlers`의 `input` · `change` |

그 밖의 이벤트 이름은 `eventHandlers`에 준 그대로 붙습니다.

<a id="props"></a>
<a id="props-parameters"></a>

## API

`W`는 Flutter의 `Widget`, Web의 Jaspr `Component`입니다. 타입 칸에 두 타입을 나란히 적었으면 앞이 Flutter, 뒤가 Web입니다. `child`를 뺀 파라미터는 모두 선택입니다.

### 콘텐츠 · 상태

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `W` | 필수 | 누를 수 있게 만들 콘텐츠. Web의 타입은 `Component?`입니다 |
| `enabled` | `bool` | `true` | `false`면 활성화와 포커스 진입을 막고 비활성 모습을 씁니다 |
| `focusOutline` | `bool` | `true` | 포커스 링을 그립니다 |
| `enableFeedback` | `bool` | `true` | 누름 피드백(축소 · 이동 · 눌림 그림자)을 씁니다. Flutter는 탭 소리와 `TapSemanticEvent`도 함께 켜고 끕니다 |
| `marginAlignment` | `AlignmentGeometry?` / `CoreAlignment?` | `null` | Flutter는 콘텐츠를 `Align`으로 감쌉니다. Web은 받기만 합니다 |
| `clickableStyle` | `CoreClickableStyle?` | `null` | 누름 피드백 · 비활성 흐림 · 포커스 링 · 전환 시간 덮어쓰기. [`CoreClickableStyle` 필드](#coreclickablestyle-필드)를 보세요 |

### 탭 · 포인터 콜백

`onPressed`와 `onDoubleTap`을 뺀 콜백은 Web에서 부르지 않습니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `onPressed` | `void Function()?` | `null` | 기본 활성화. 클릭 · 탭 · `Enter` · `Space` |
| `onDoubleTap` | `void Function()?` | `null` | 두 번 누르기. Flutter는 `onPressed`도 있어야 합니다 |
| `onTapDown` | `GestureTapDownCallback?` / `CorePointerCallback?` | `null` | 주 버튼을 누름 |
| `onTapUp` | `GestureTapUpCallback?` / `CorePointerCallback?` | `null` | 주 버튼을 놓음 |
| `onTapCancel` | `VoidCallback?` | `null` | 탭 취소 |
| `onSecondaryTapDown` | `GestureTapDownCallback?` / `CorePointerCallback?` | `null` | 보조(오른쪽) 버튼을 누름 |
| `onSecondaryTapUp` | `GestureTapUpCallback?` / `CorePointerCallback?` | `null` | 보조 버튼을 놓음 |
| `onSecondaryTapCancel` | `VoidCallback?` | `null` | 보조 탭 취소 |
| `onTertiaryTapDown` | `GestureTapDownCallback?` / `CorePointerCallback?` | `null` | 세 번째(휠) 버튼을 누름 |
| `onTertiaryTapUp` | `GestureTapUpCallback?` / `CorePointerCallback?` | `null` | 세 번째 버튼을 놓음 |
| `onTertiaryTapCancel` | `VoidCallback?` | `null` | 세 번째 버튼 탭 취소 |

### 롱프레스 콜백

`onLongPress`를 뺀 콜백은 Web에서 부르지 않습니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `onLongPress` | `void Function()?` | `null` | 길게 누르기. 플랫폼 차이는 [길게 누르기](#길게-누르기)를 보세요 |
| `onLongPressStart` | `GestureLongPressStartCallback?` / `CorePointerCallback?` | `null` | 길게 누르기 시작 |
| `onLongPressMoveUpdate` | `GestureLongPressMoveUpdateCallback?` / `CoreDragCallback?` | `null` | 길게 누른 채 이동 |
| `onLongPressEnd` | `GestureLongPressEndCallback?` / `CorePointerCallback?` | `null` | 길게 누르기 끝 |
| `onLongPressUp` | `VoidCallback?` | `null` | 길게 누른 뒤 포인터를 놓음 |
| `onSecondaryLongPress` | `VoidCallback?` | `null` | 보조 버튼 길게 누르기 |
| `onTertiaryLongPress` | `VoidCallback?` | `null` | 세 번째 버튼 길게 누르기 |

### 상태 변화 콜백

불리는 때는 플랫폼마다 다릅니다. [플랫폼마다 불리는 콜백](#플랫폼마다-불리는-콜백)을 보세요.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `onHover` | `CoreValueChanged<bool>?` | `null` | 호버 상태 변화 |
| `onFocus` | `CoreValueChanged<bool>?` | `null` | 포커스 상태 변화 |

### 보조 기술에 알리는 값

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `semanticsButton` | `bool` | `true` | 보조 기술에 버튼으로 알릴지 정합니다. checkbox · switch · tab처럼 더 구체적인 역할을 가진 컴포넌트는 `false`를 줍니다. Flutter는 `button` 표시를, Web은 `role="button"`을 붙이지 않습니다. 포커스를 받는 것은 두 쪽 모두 그대로입니다 |
| `semanticsSelected` | `bool?` | `null` | 보조 기술에 알릴 선택 상태. 옵션 목록의 행처럼 선택된 항목이 있는 컴포넌트가 줍니다. Flutter는 `selected`, Web은 `aria-selected`이고, Web에서 `attributes`에 같은 속성을 주면 그 값이 이깁니다 |

### Flutter 전용

Web 생성자에는 아래 파라미터가 없습니다. Web의 포커스와 커서는 브라우저 기본 동작과 CSS가 맡고, `focusNode` · `mouseCursor`를 읽으면 늘 `null`입니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `focusNode` | `FocusNode?` | `null` | 외부 포커스 노드. `null`이면 안에서 만듭니다 |
| `mouseCursor` | `MouseCursor?` | `null` | 커서. `null`이면 활성은 `SystemMouseCursors.click`, 비활성은 `SystemMouseCursors.forbidden`입니다. 값을 주면 비활성일 때도 그 커서를 씁니다 |
| `statesController` | `WidgetStatesController?` | `null` | `disabled` · `hovered` · `pressed` · `focused` 상태를 밖에서 관찰합니다. `hovered`와 `focused`는 `onHover` · `onFocus`와 같은 때 바뀝니다 |
| `semanticsEnabled` | `bool?` | `null` | 보조 기술에 알릴 활성 상태. `null`이면 `enabled`를 따릅니다 |
| `engageOnHover` | `bool` | `false` | 켜면 누를 때뿐 아니라 호버 중에도 `pressedTranslate` · `pressedBoxShadow`를 적용합니다. `pressedScale`은 누를 때만 적용합니다. `enabled`와 `enableFeedback`이 켜져 있어야 합니다 |
| `onPressedChange` | `CoreValueChanged<bool>?` | `null` | 누름 상태의 시작(`true`)과 끝(`false`)을 알립니다. `enableFeedback: false`여도, 키보드 활성화에도 알립니다. 같은 값이 이어서 올 수 있습니다 |

### Web 전용

Web에만 있는 파라미터입니다. 속성과 스타일은 바깥 `<div>`에 적용합니다.

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `id` | `String?` | 바깥 요소의 HTML id |
| `classes` | `String?` | 덧붙일 CSS 클래스 |
| `css` | `Styles?` | 인라인 스타일. 같은 속성은 `Clickable`이 정한 값보다 우선합니다 |
| `attributes` | `Map<String, String>?` | HTML 속성. `Clickable`의 기본 속성보다 우선합니다 |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | DOM 이벤트 이름별 처리기. [불리지 않는 이름](#web에서-불리지-않는-이벤트-처리기)이 있습니다 |
| `onClick` | `UiMouseEventHandler?` | 받지만 부르지 않습니다. `onPressed`를 씁니다 |
| `onMouseEnter` | `UiMouseEventHandler?` | 받지만 부르지 않습니다. `onHover`를 씁니다 |
| `onMouseLeave` | `UiMouseEventHandler?` | 받지만 부르지 않습니다. `onHover`를 씁니다 |
| `onKeyDown` | `UiKeyboardEventHandler?` | 받지만 부르지 않습니다 |
| `onKeyUp` | `UiKeyboardEventHandler?` | 받지만 부르지 않습니다 |
| `onInput` | `UiInputEventHandler?` | 받지만 부르지 않습니다 |
| `onChange` | `UiInputEventHandler?` | 받지만 부르지 않습니다 |

### 메서드와 테마

두 플랫폼에 같은 이름이 있습니다.

- `withStyle(CoreClickableStyle patch)` — `patch`를 `clickableStyle`에 합친 사본을 돌려줍니다. 겹치는 필드는 `patch`가 이깁니다.
- `.radius0`부터 `.radius9999`까지의 getter — `borderRadius`를 같은 이름의 `CoreRadius` 값으로 바꾼 사본을 돌려줍니다.
- `copyWith(...)` — 넘긴 값만 바꾼 사본을 만듭니다. `null`을 넘기면 지금 값이 남습니다.
- 앱 전체 기본값은 `CoreComponentTheme.clickable`의 `CoreClickableTheme(style: ...)`로 둡니다.

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreClickableStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `borderRadius` | `CoreBorderRadius?` | Focus-ring corner radius override. |
| `focusOutlineStyle` | `CoreFocusOutlineStyle?` | Focus-outline style override — ring colour, width, offset and offset background. `null` (or any unset field) defers to [defaultFocusOutlineStyle]. |
| `pressedScale` | `double?` | Pressed-state scale override. `1.0` disables the feedback. |
| `pressedTranslate` | `CoreOffset?` | How far the control moves while pressed. |
| `pressedBoxShadow` | `List<CoreShadowLayer>?` | The shadow the control casts while pressed. |
| `disabledOpacity` | `double?` | Disabled-state opacity override. |
| `duration` | `Duration?` | Container transition duration override. |
| `pressDuration` | `Duration?` | Press-feedback transition duration override. |

<!-- STYLE_TABLE:END -->

<Note>

표의 설명에 더해 알아 둘 지금 동작입니다. 기본값은 `borderRadius` `radius4`, `pressedScale` 0.97, `pressedTranslate` 0, `disabledOpacity` 0.5, `duration` 150ms, `pressDuration` 100ms이고 `pressedBoxShadow`는 없습니다. `borderRadius`는 링뿐 아니라 눌림 그림자의 모서리도 정하며, Web에서는 바깥 `<div>`의 모서리 값입니다. `child`를 잘라 내지는 않습니다. `pressedScale: 1.0`은 축소만 끄고 이동과 그림자는 남깁니다. `pressedBoxShadow`는 바깥 영역에 그리므로 `child`가 이미 그리는 그림자를 없애지 않습니다. `duration`은 Flutter에서 `Clickable`의 누름 · 링 전환에 쓰이지 않습니다. Web은 시간 · 링 값이 모두 기본값이면 링도 `pressDuration`으로 전환하고, `duration` · `pressDuration`이나 링 값 중 하나라도 기본값과 다르면 링 색과 눌림 그림자의 전환에 `duration`을 씁니다. `focusOutlineStyle`에서 플랫폼마다 읽는 필드는 [포커스 링 스타일](#포커스-링-스타일)을 보세요.

</Note>

## 관련 컴포넌트

<Cards columns="3">
<Card demo="clickable/related-button" title="Button">

variant와 크기를 갖춘 버튼입니다.

</Card>
<Card demo="clickable/related-link" title="Link">

목적지로 이동하는 링크입니다.

</Card>
<Card demo="clickable/related-focus-outline" title="FocusOutline">

포커스 여부를 받아 링만 그립니다.

</Card>
</Cards>

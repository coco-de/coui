---
title: FocusOutline
description: focused 일 때 child 둘레에 포커스 링을 그리는 시각 전용 래퍼
category: infra
platforms: [flutter, web]
related: [clickable, outlined-container, subfocus]
tags: [infra, focus, ring, a11y]
template: v2
source: infra/focus_outline
---

# FocusOutline

<a id="live-preview"></a>

## 플레이그라운드

`shape`를 고르고 `focused`를 켜고 끄며 링을 확인하세요. `FocusOutline`은 포커스를 스스로 감지하지 않으므로, 여기서는 `focused` 컨트롤이 그 값을 대신 넘깁니다.

<Playground component="focus-outline" />

`FocusOutline`은 `focused`가 `true`일 때 `child` 둘레에 포커스 링을 그리는 시각 전용 래퍼입니다. 링만 그리며, 포커스를 추적해 `focused`를 넘기는 일은 이 래퍼를 쓰는 코드가 맡습니다. 여러 컴포넌트가 안에서 이 래퍼를 쓰는 바탕 부품이기도 합니다.

플레이그라운드의 `rectangle`은 `Card`를 감싸고 `Card`의 기본 모서리(16)와 같은 `borderRadius`를 줍니다. `circle`은 원형 `Avatar`를 감쌉니다. Web 코드에는 `classes: WebLayout.inlineFlex`가 한 줄 더 있습니다. Web의 래퍼는 block `<div>`라서 이 클래스가 없으면 블록 부모에서 부모 폭만큼 넓어집니다([배치](#배치)).

## 구조

링은 `child` 바깥에 그리는 선입니다. 기본값에서는 `child`와 링 사이에 빈 간격이 있습니다.

<Anatomy demo="focus-outline/anatomy">
<AnatomyItem part="container" side="left" name="FocusOutline">

`child`를 감싸는 바깥 부분이고, 링은 이 둘레에 그립니다. Web은 이 `<div>`의 CSS `outline`이 링이고, Flutter는 `child` 위에 겹친 장식 층의 선이 링입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=child]" side="right" name="child">

감싸는 대상입니다. 링을 켜고 꺼도 `child`의 크기와 위치는 바뀌지 않습니다.

</AnatomyItem>
</Anatomy>

링의 거리와 두께는 `focusOutlineStyle`의 두 값으로 정합니다.

| 치수 | 기본값 | 뜻 |
| --- | --- | --- |
| `align` | 4 | `child` 가장자리에서 링의 바깥 가장자리까지의 거리 |
| `borderWidth` | 2 | 링의 두께 |
| 간격(`align` − `borderWidth`) | 2 | `child`와 링 안쪽 가장자리 사이의 띠 |

치수는 논리 px이고, 전환 시간 `duration`은 `Duration` 값(기본 150ms)입니다. `borderWidth`가 `align`과 같으면 간격이 없어지고, 더 크면 링이 `child` 위로 겹칩니다.

## 형태

`shape`(`CoreFocusOutlineShape`)는 링이 어느 반경을 따를지 고릅니다. 두 값은 서로 다른 스타일 필드를 읽고, 상대의 필드는 읽지 않습니다.

<Preview demo="focus-outline/shapes" />

| `shape` | 읽는 필드 | 그 필드를 비웠을 때 |
| --- | --- | --- |
| `rectangle`(기본) | `focusOutlineStyle.borderRadius` | 모서리가 각진 링 |
| `circle` | `focusOutlineStyle.circleBorderRadius` | 반경 `CoreRadius.radius9999`. 정사각형 `child`에서는 원, 한쪽이 긴 `child`에서는 알약 모양 |

원형 콘텐츠에는 `shape: CoreFocusOutlineShape.circle`을 지정해, 링이 사각 모서리로 어색하게 그려지지 않게 합니다.

### child의 모서리 맞추기

링은 `child`의 모서리를 읽지 않습니다. `rectangle`에서 `borderRadius`를 비우면 둥근 `child`에도 각진 링이 그려집니다. `child`의 모서리 반경을 `borderRadius`에 그대로 적으면 링이 바깥에서 그 모서리를 따라갑니다.

<Preview demo="focus-outline/radius" />

```dart
FocusOutline(
  focused: _focused,
  focusOutlineStyle: const CoreFocusOutlineStyle(
    borderRadius: CoreBorderRadius.all(CoreRadius.radius16), // Card 의 기본 모서리
  ),
  // Web 에서는 classes: WebLayout.inlineFlex, 도 함께 줍니다.
  child: Card(child: Text('알림 설정')),
)
```

<a id="동작-스펙-behavior"></a>

## 상태

링의 상태는 `focused` 하나입니다. `focused`는 링이 보이는지만 정합니다. 이 값이 바뀌어도 포커스를 옮기거나 가두지 않고, `child`를 실행하지도 않습니다.

<Preview demo="focus-outline/states" />

| `focused` | 모습 |
| --- | --- |
| `false`(기본) | 링이 보이지 않습니다 |
| `true` | `child` 바깥에 링이 보입니다 |

켜고 끌 때는 불투명도만 바뀝니다. 링의 위치와 두께는 처음부터 마지막 자리에 있어, 커지면서 나타나지 않습니다. 전환은 `duration`(기본 150ms) 동안 `CoreEasing.move` 곡선을 따릅니다. Flutter는 `AnimatedOpacity`를, Web은 링 색의 알파에 건 CSS `transition`을 씁니다. 끈 상태에서도 래퍼 구조는 같으므로 `child`가 밀리지 않습니다.

### 포커스 상태 연결하기

`focused`는 `bool` 값일 뿐이라, 어떤 상태를 "포커스"로 볼지는 쓰는 자리가 정합니다. 예를 들어 입력 칸은 `FocusNode.hasFocus`를, 목록 항목은 선택한 인덱스를 기준으로 삼을 수 있습니다. 키보드 포커스 표시로 쓰려면 그 하이라이트 상태를 직접 전달해야 합니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
// State 의 build 안
FocusableActionDetector(
  onShowFocusHighlight: (value) => setState(() => _showRing = value),
  child: FocusOutline(
    focused: _showRing,
    focusOutlineStyle: const CoreFocusOutlineStyle(
      borderRadius: CoreBorderRadius.all(CoreRadius.radius16),
    ),
    child: Card(child: Text('알림 설정')),
  ),
)
```

`FocusableActionDetector`는 `Tab`으로 닿는 포커스 대상을 만들고, `onShowFocusHighlight`로 하이라이트를 보일 때를 알려 줍니다. 터치 방식으로 조작하는 동안에는 `true`가 되지 않습니다. 이 코드에는 누르는 동작이 없으므로, 눌러야 하는 영역은 [Clickable](/components/clickable)로 만듭니다.

  </TabItem>
  <TabItem label="Web" value="web">

```dart
// 브라우저에서 깨어나는 컴포넌트의 State.build 안.
// focusableChild 는 Tab 으로 닿고, 자기 포커스 표시는 그리지 않는 요소입니다.
FocusOutline(
  focused: _focused,
  eventHandlers: {
    'focusin': [(_) => setState(() => _focused = true)],
    'focusout': [(_) => setState(() => _focused = false)],
  },
  child: focusableChild,
)
```

자손의 `focusin` · `focusout`은 래퍼 `<div>`까지 올라옵니다. 이 코드는 포인터로 받은 포커스에도 링을 켭니다. 키보드 포커스에만 보이려면 `:focus-visible`에 해당하는 판단을 직접 해야 합니다. 이벤트 처리기는 브라우저에서 실행되는 컴포넌트에서만 동작합니다.

  </TabItem>
</Tabs>

<a id="사용법"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

이미 포커스를 관리하는 코드가 있고, 그 상태를 링으로 보여 주기만 하면 될 때 씁니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
FocusOutline(
  focused: _focused, // 직접 추적한 포커스 상태
  focusOutlineStyle: const CoreFocusOutlineStyle(
    borderRadius: CoreBorderRadius.all(CoreRadius.radius16),
  ),
  child: Card(child: Text('포커스된 요소').bodyMedium),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
FocusOutline(
  focused: _focused, // 직접 추적한 포커스 상태
  focusOutlineStyle: const CoreFocusOutlineStyle(
    borderRadius: CoreBorderRadius.all(CoreRadius.radius16),
  ),
  classes: WebLayout.inlineFlex,
  child: Card(child: Text('포커스된 요소').bodyMedium),
)
```

  </TabItem>
</Tabs>

`TextField` · `TextArea` · `RadioGroup` · `Slider`는 두 플랫폼 모두 안에서 `FocusOutline`으로 링을 그립니다. `Button`과 `Checkbox`는 Flutter에서만 이 래퍼를 쓰고, Web에서는 링을 따로 그립니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 컴포넌트 |
| --- | --- |
| 클릭 · 포커스 · 키보드 실행까지 필요한 영역을 직접 만들 때 | [Clickable](/components/clickable) |
| 버튼 모양까지 필요할 때 | [Button](/components/button) |
| 방향키로 항목 사이의 포커스를 옮기게 할 때 | [SubfocusScope](/components/subfocus) |
| 포커스와 상관없이 늘 보이는 테두리 상자가 필요할 때 | [OutlinedContainer](/components/outlined-container) |

<a id="do"></a>
<a id="dont"></a>

### 실제 포커스 상태 넘기기

`FocusOutline`은 자체 `FocusNode`를 갖지 않는 시각 층입니다. 링이 맞는 순간에 나타나려면 `child`를 실제로 포커스 가능하게 만드는 쪽의 포커스 상태를 그대로 넘겨야 합니다.

<Split>

<Code language="dart" title="이렇게 하세요 (Flutter)">
// Focus 가 알려 준 상태를 그대로 넘깁니다
Focus(
  onFocusChange: (value) => setState(() => _focused = value),
  child: FocusOutline(
    focused: _focused,
    shape: CoreFocusOutlineShape.circle,
    child: Avatar(initials: 'C'),
  ),
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// onTap 이 없는 Card 는 포커스를 받지 않아
// Tab 으로 닿을 수 없습니다
FocusOutline(
  focused: isActive,
  child: Card(child: Text('항목')),
)
</Code>

</Split>

링을 그리는 층은 포커스를 요청하지도, 포인터 입력을 받지도 않습니다. 감싸는 대상이 `Focus` · `FocusableActionDetector` · 네이티브 버튼 등으로 실제 포커스를 받을 수 있어야 링이 뜻을 가집니다. `focused` 값만 보고 `child`가 키보드 포커스를 받는다고 가정하지 마세요.

### 링은 하나만

`Button`이나 `TextField`처럼 자기 포커스 링을 그리는 컨트롤은 다시 감싸지 않습니다.

<Split>

<Code language="dart" title="이렇게 하세요">
// Button 은 자기 포커스 링을 그립니다
Button(
  onPressed: save,
  child: Text('저장'),
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 링이 두 겹이 될 수 있습니다
FocusOutline(
  focused: _focused,
  child: Button(
    onPressed: save,
    child: Text('저장'),
  ),
)
</Code>

</Split>

## 배치

### 링은 자리를 차지하지 않습니다

링은 `child` 상자 바깥에 그리며 레이아웃 공간을 잡지 않습니다. 켜고 꺼도 둘레의 배치가 밀리지 않는 대신, 다음을 챙겨야 합니다.

- 링은 `child` 바깥으로 `align`(기본 4)만큼 나갑니다. 가까운 콘텐츠와 겹칠 수 있습니다.
- 넘치는 부분을 잘라내는 부모(스크롤 영역 등)의 가장자리에 `child`가 붙으면 링이 잘릴 수 있습니다. 그런 자리에는 `align` 이상의 여백을 둡니다.

### 래퍼의 크기

| 플랫폼 | 래퍼의 크기 |
| --- | --- |
| Flutter | 부모의 제약을 `child`에 그대로 넘기고, `child`와 같은 크기가 됩니다. 부모가 `child`를 늘이면(`crossAxisAlignment: CrossAxisAlignment.stretch` 등) 링도 함께 늘어납니다 |
| Jaspr Web | block `<div>`입니다. 블록 부모에서는 부모 폭을 다 씁니다. `child`가 그보다 좁으면(`Card`의 기본 폭, `Avatar` 등) 링이 `child`에서 떨어져 보입니다 |

Web에서 링을 `child` 크기에 맞추려면 `classes: WebLayout.inlineFlex`를 줍니다. flex나 grid 부모가 자식을 늘이는 경우에는 이 클래스만으로 부족합니다. flex 부모에는 `items-start`나 `items-center`를 두고, grid 부모에는 `justify-items-start`도 함께 둡니다. 부모 폭을 채워야 하는 `child`라면 클래스 없이 둡니다.

<Code language="dart" title="Web: 세로 flex 부모 안에서 child 크기 따르기">
div(
  [
    FocusOutline(
      focused: _focused,
      shape: CoreFocusOutlineShape.circle,
      classes: WebLayout.inlineFlex,
      child: Avatar(initials: 'CO'),
    ),
  ],
  classes: 'flex flex-col items-start',
)
</Code>

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

링의 거리 · 두께 · 색 · 불투명도 · 반경 · 간격 밴드 · 전환 시간은 `focusOutlineStyle`(`CoreFocusOutlineStyle`) 하나로 바꿉니다. `child` · `focused` · `shape`는 위젯 파라미터라 스타일이나 테마로 바꿀 수 없습니다.

<Split>

<Code language="dart" title="링 하나만 바꾸기">
FocusOutline(
  focused: _focused,
  focusOutlineStyle: const CoreFocusOutlineStyle(
    borderColor: CoreColor.token(CoreColors.primary),
    borderWidth: CoreStrokeWidth.stroke3,
    align: CoreSpace.space6,
    borderRadius: CoreBorderRadius.all(CoreRadius.radius16),
  ),
  child: Card(child: Text('알림 설정')),
)
</Code>

<Code language="dart" title="앱 전체 기본값 바꾸기">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: CoreComponentTheme(
    focusOutline: CoreFocusOutlineTheme(
      style: CoreFocusOutlineStyle(
        borderColor: CoreColor.token(CoreColors.primary),
      ),
    ),
  ),
)
</Code>

</Split>

### 값이 정해지는 순서

뒤로 갈수록 우선하고, 필드마다 따로 합쳐집니다. 비운(`null`) 필드는 앞 단계의 값을 지우지 않습니다.

```text
CoreFocusOutlineStyle 의 기본값
  → CoreComponentTheme.focusOutline.style   // 앱 전체
  → focusOutlineStyle                       // 하나만
```

컴포넌트가 안에서 이 래퍼를 쓸 때는, 그 컴포넌트가 `focusOutlineStyle`로 넘기는 값이 테마보다 우선합니다. 이 테마는 모든 컴포넌트의 포커스 링을 한 번에 바꾸는 값이 아닙니다. 예를 들어 Web의 `Button`은 링을 따로 그리며 이 테마를 읽지 않습니다.

### 색과 불투명도

링 색은 기본이 `focusRing` 색 토큰(`CoreColors.focusRing`)이고 `borderColor`로 바꿉니다. `ringOpacity`(기본 1.0)는 기본색이든 직접 정한 색이든, 지금 쓰는 링 색의 불투명도에 곱합니다. 간격 밴드의 색에는 곱하지 않습니다.

### 간격 밴드

`offsetColor`는 `child`와 링 사이의 간격을 칠합니다. 기본은 투명이라 간격에 뒤 배경이 비칩니다. 스크롤되는 콘텐츠나 사진 위에 떠 있는 컨트롤, 반전 면(inverse surface) 위의 컨트롤처럼 뒤 색을 알 수 없을 때는 `CoreFocusRing.opaqueOffsetColor`(`surface` 색)를 줍니다. 밴드는 `child` 바깥에만 칠하므로, 반투명한 `child` 뒤로 비치지 않습니다. 테마가 켠 밴드를 한 곳에서만 끄려면 `offsetColor: CoreColor.transparent`를 줍니다.

```dart
FocusOutline(
  focused: _focused,
  shape: CoreFocusOutlineShape.circle,
  focusOutlineStyle: const CoreFocusOutlineStyle(
    offsetColor: CoreFocusRing.opaqueOffsetColor,
  ),
  // Web 에서는 classes: WebLayout.inlineFlex, 도 함께 줍니다.
  child: Avatar(initials: 'CO'),
)
```

### 서페이스 스타일

서페이스 스타일의 모서리 · 선 두께 규칙은 링에도 닿습니다. 선 두께의 하한이 있는 스타일(`neoBrutalism`은 4)에서는 기본 두께의 링도 4가 됩니다. 바깥 가장자리는 `align` 자리에 그대로라서, 기본값에서는 간격이 없어집니다. 원형 링의 반경은 두 플랫폼이 다르게 처리합니다([플랫폼 차이](#플랫폼-차이)).

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

이미 만든 `FocusOutline`에는 `withStyle`을 이어 써서 스타일을 덧붙일 수 있습니다. 생성자의 `focusOutlineStyle`과 같게 동작하고, 겹치는 필드는 뒤에 붙인 값이 이깁니다. `.radius4`처럼 Core 토큰 상수와 이름이 같은 getter도 있습니다. 이름이 곧 값이라(`.radius4`는 `CoreRadius.radius4`) 어느 컴포넌트에서 써도 뜻이 갈리지 않습니다. `borderColor(...)` · `borderWidth(...)` 메서드는 링의 색과 두께를 바꿉니다.

<Preview component="focus-outline" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class FocusOutlineChainExample extends StatelessWidget {
  const FocusOutlineChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return FocusOutline(
          focused: true,
          child: Card(child: Text('포커스된 요소').bodyMedium),
        )
        .withStyle(
          const CoreFocusOutlineStyle(
            borderColor: CoreColor.token(CoreColors.tertiary),
            borderWidth: CoreStrokeWidth.stroke3,
            duration: Duration(milliseconds: CoreDuration.fast),
          ),
        )
        .radius16;
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class FocusOutlineChainExample extends StatelessComponent {
  const FocusOutlineChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return FocusOutline(
          focused: true,
          child: Card(child: Text('포커스된 요소').bodyMedium),
        )
        .withStyle(
          const CoreFocusOutlineStyle(
            borderColor: CoreColor.token(CoreColors.tertiary),
            borderWidth: CoreStrokeWidth.stroke3,
            duration: Duration(milliseconds: CoreDuration.fast),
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

radius getter는 `borderRadius`를 바꾸므로 `rectangle`에만 보입니다. `circle`의 반경은 `withStyle`로 `circleBorderRadius`를 주어 바꿉니다. Flutter에서 `.radius0`은 각진 링이 아닙니다([플랫폼 차이](#플랫폼-차이)). Web에서 이 코드를 블록 부모에 두면 링이 부모 폭만큼 넓어지므로, [래퍼의 크기](#래퍼의-크기)를 함께 보세요.

</Note>

<a id="접근성-accessibility"></a>

## 접근성

`FocusOutline`은 시각 층만 더합니다. 접근성 트리에 전하는 의미는 `child`의 것입니다.

### 역할

| 플랫폼 | 역할 |
| --- | --- |
| Flutter | 없습니다. 링은 `Stacks` · `Position` · `IgnorePointer` · `AnimatedOpacity`로 겹친 장식 상자라 접근성 노드를 만들지 않습니다 |
| Jaspr Web | 없습니다. `role`도 `aria-*`도 붙이지 않는 `<div>` 하나입니다. `attributes`로 직접 준 속성만 붙습니다 |

### 키보드

없음. 처리하는 키가 없고, 두 플랫폼 모두 키 처리기를 등록하지 않습니다.

### 스크린 리더

아무것도 더하지 않습니다. `child`는 이 래퍼가 없을 때와 같게 읽히고, 화면에 보이는 링에 해당하는 보조 기술 신호는 두 플랫폼 모두 없습니다. 링으로 선택 같은 상태를 보여 준다면, 그 상태는 `child`의 접근성 정보로 따로 알리세요.

### 포커스 관리

이 래퍼는 포커스를 감지 · 요청 · 보유 · 가두지 않습니다. `focused`는 기본값이 `false`인, 직접 넘기는 `bool`이고, 링은 그 값에 따라 보이는 장식일 뿐입니다.

- Flutter: `FocusNode` · `Focus` · `FocusScope` · `FocusableActionDetector`를 만들지 않습니다. 링 층은 `IgnorePointer`로 감싸 포인터 입력을 가져가지 않습니다.
- Jaspr Web: `tabindex`를 붙이지 않고, 링에는 `:focus` · `:focus-visible` CSS 선택자가 없습니다. 브라우저의 네이티브 포커스를 받아도 링이 스스로 켜지지 않습니다.

`child`를 포커스 가능하게 만드는 일과, 포커스 상태를 추적해 `focused`를 갱신하는 일은 모두 이 래퍼를 쓰는 코드의 몫입니다([포커스 상태 연결하기](#포커스-상태-연결하기)).

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| 공통 | `focused: true`로 다시 그려야 링이 나타납니다. 네이티브 포커스를 스스로 따라가지 않습니다 |
| 공통 | 키보드 포커스와 포인터 포커스를 구분하지 못합니다. 그 판단은 넘기는 `bool` 안에만 있으므로, `:focus-visible` 같은 동작이 필요하면 직접 구현해야 합니다 |
| 공통 | 링은 레이아웃 공간을 잡지 않습니다. 인접 콘텐츠와 겹칠 수 있고, 넘치는 부분을 잘라내는 부모 안에서는 잘릴 수 있습니다 |
| Jaspr Web | 강제 색상 모드(`forced-colors: active`)에서, `CoUIWeb` 아래의 래퍼는 자신이 `:focus-visible`이 아니면 링을 그리지 않습니다. 이 모드에서는 `:focus-visible`인 요소에 2px outline이 그려집니다. 그래서 브라우저 포커스 없이 `focused`로만 표시한 상태는 링으로 보이지 않습니다. 간격 밴드는 그림자라 이 모드에서 그려지지 않습니다 |

#### 동작 줄이기

동작 줄이기를 켜면 500ms 이하의 `duration`은 0이 되어 링이 바로 켜지고 꺼집니다. 더 긴 값은 그대로 둡니다. Flutter는 `MediaQuery.disableAnimations`와 iOS의 동작 줄이기를, Web은 `prefers-reduced-motion`을 따릅니다.

전 컴포넌트에 공통인 축(동작 줄이기 · 고대비 · 색 강제 모드 등)은 [전역 접근성 축](/accessibility)에 있습니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

파라미터 이름과 스타일 기본값은 같고, 그리는 방식이 다릅니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| `child`의 타입 | `Widget`. `null`을 받지 않습니다 | `Component?`. 인자는 필수지만 `null`도 받습니다 |
| 바깥 링 | 포인터를 무시하는 `Stacks` 장식 층의 `Border` 선 | `child`를 감싼 `<div>`의 CSS `outline`. 간격은 `outline-offset`이고, 끈 상태는 같은 outline의 색을 투명하게 둡니다 |
| 간격 밴드 | `offsetColor`를 준 경우에만 `child` 바깥에 선 한 겹을 그립니다. `child` 뒤는 채우지 않습니다 | `offsetColor`가 투명이 아닐 때만 `box-shadow` 한 겹을 그립니다 |
| 전환 | `AnimatedOpacity` | CSS `transition` |
| 레이아웃 | 부모의 제약을 그대로 넘겨 `child` 크기를 유지하는 래퍼 | 정상 흐름의 block `<div>`([래퍼의 크기](#래퍼의-크기)) |
| 의미 · 포커스 | `child`의 의미와 포커스를 그대로 둡니다 | 자체 `role` · `tabindex` 없이 `child`의 의미를 그대로 둡니다 |
| 크기 배율 | `align` · `borderWidth` · 반경에 테마의 `scaling`을 곱합니다 | 곱하지 않습니다. `align` · `borderWidth`는 CSS px입니다 |
| `rectangle`에서 반경이 0인 모서리 | `borderRadius`를 주면 모서리마다 `align`을 더하므로, 0인 모서리도 둥글게 그립니다(`CoreBorderRadius.zero` · `.radius0` 포함). 각진 링은 `borderRadius`를 비워서 만듭니다 | 0을 그대로 래퍼의 `border-radius`에 씁니다 |
| 반경 상한이 있는 서페이스 스타일의 `circle`(`neoBrutalism` 6 · `claymorphism` 32) | `circleBorderRadius`에도 상한을 적용한 뒤 `align`을 더합니다. 반지름이 상한보다 큰 원형 `child`에서는 링이 둥근 사각형이 됩니다 | 기본 반경 9999를 그대로 두어 원 · 알약 모양을 유지합니다 |
| 선 두께 하한 | 어떤 `borderWidth`에도 적용합니다. 0은 그대로 0입니다 | `CoreStrokeWidth` 단계의 두께에 적용합니다. 0은 그대로 0입니다 |
| 서페이스 스타일의 모서리 규칙 | 어떤 반경 값에도 적용합니다 | `CoreRadius` 단계의 반경에 적용합니다 |
| 웹 전용 파라미터 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers` |

<a id="props"></a>
<a id="props-parameters"></a>

## API

두 플랫폼의 파라미터 이름은 같습니다. 위젯 타입은 Flutter에서는 `Widget`, Web에서는 Jaspr의 `Component`입니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `Widget` (Web: `Component?`) | 필수 | 링으로 감쌀 콘텐츠 |
| `focused` | `bool` | `false` | 링을 보일지 정합니다. 포커스 상태를 직접 추적해 넘깁니다 |
| `shape` | `CoreFocusOutlineShape` | `CoreFocusOutlineShape.rectangle` | `rectangle` 또는 `circle`. 링이 따르는 반경을 고릅니다 |
| `focusOutlineStyle` | `CoreFocusOutlineStyle?` | `null` | 링의 색 · 두께 · 거리 · 반경 · 간격 밴드 · 불투명도 · 전환 시간을 덮어씁니다 |

### 웹 전용 파라미터

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `id` | `String?` | 요소의 HTML id |
| `classes` | `String?` | 바깥 `<div>`에 더하는 CSS 클래스 |
| `css` | `Styles?` | 바깥 `<div>`에 더하는 인라인 스타일 |
| `attributes` | `Map<String, String>?` | 바깥 `<div>`에 붙이는 HTML 속성 |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | 바깥 `<div>`의 DOM 이벤트 처리기 |

### 체인과 사본

| 이름 | 설명 |
| --- | --- |
| `withStyle(CoreFocusOutlineStyle patch)` | `focusOutlineStyle`에 `patch`를 합친 사본을 돌려줍니다. 겹치는 필드는 `patch`가 이깁니다 |
| `borderColor(CoreColor value)` | `focusOutlineStyle`의 `borderColor`를 바꾼 사본 |
| `borderWidth(double value)` | `focusOutlineStyle`의 `borderWidth`를 바꾼 사본(논리 px) |
| `.radius0` … `.radius64` · `.radius9999` | `focusOutlineStyle`의 `borderRadius`를 같은 이름의 `CoreRadius` 값으로 바꾼 사본. `CoreRadius` 단계마다 하나씩 있습니다 |
| `copyWith({focused, shape, focusOutlineStyle, child, key})` | 바꾼 값으로 사본을 만듭니다. Web은 `id` · `classes` · `css` · `attributes` · `eventHandlers`도 받습니다. `classes`는 바꾸지 않고 기존 클래스에 더합니다 |

색 이름 getter(`.primary` 등)는 없습니다.

### 테마

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `CoreComponentTheme.focusOutline` | `CoreFocusOutlineTheme?` | `style: CoreFocusOutlineStyle?` 하나를 가집니다 |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreFocusOutlineStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `align` | `double?` | Distance from the child's edge to the ring's outer edge (logical px, pre-scaling). |
| `borderRadius` | `CoreBorderRadius?` | Border radius override (rectangle shape only). |
| `circleBorderRadius` | `CoreBorderRadius?` | Border radius override applied when the focus outline `shape` is circle. Defaults to [defaultCircleBorderRadius] (all-9999 token) so the ring follows a full pill; designers can override to tune the circular ring curvature. |
| `borderColor` | `CoreColor?` | Ring colour override. |
| `borderWidth` | `double?` | Ring width override (logical px, pre-scaling). |
| `offsetColor` | `CoreColor?` | Colour of the gap band between the child's edge and the ring's inner edge. `null` → [defaultOffsetColor] (transparent: the gap shows whatever is behind the child). |
| `duration` | `Duration?` | Animation duration for the focus ring fade transition. |
| `ringOpacity` | `double?` | Opacity multiplier for the focus ring. `null` uses [defaultRingOpacity]. `FocusOutline` applies it with `CoreColor.scaleAlpha` on top of whichever `borderColor` is in effect (the default or an override), so setting `ringOpacity` alone, without touching `borderColor`, dims the ring on both platforms. |

<!-- STYLE_TABLE:END -->

<Note>

`null`인 필드는 먼저 테마의 값을 쓰고, 테마에도 없으면 기본값을 씁니다. 표의 `pre-scaling`은 Flutter가 테마의 `scaling`을 곱하기 전 값이라는 뜻이며, Web은 곱하지 않습니다. `circleBorderRadius`는 기본값이 알약 모양을 만들지만, 반경 상한이 있는 서페이스 스타일에서는 Flutter가 이 값에도 상한을 적용합니다([플랫폼 차이](#플랫폼-차이)).

</Note>

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="3">
<Card title="Clickable" href="/components/clickable" more="Clickable 보기">

클릭 · 포커스 · 키보드 실행을 함께 맡는 래퍼입니다. 포커스 링도 기본으로 그립니다.

</Card>
<Card title="SubfocusScope" href="/components/subfocus" more="SubfocusScope 보기">

방향키로 항목 사이의 포커스를 옮깁니다. 항목의 링은 `FocusOutline`으로 그립니다.

</Card>
<Card title="OutlinedContainer" href="/components/outlined-container" more="OutlinedContainer 보기">

포커스와 상관없이 테두리 · 모서리 · 그림자를 입히는 상자입니다.

</Card>
</Cards>

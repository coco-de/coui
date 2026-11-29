---
title: ScrollViewInterceptor
description: 마우스 가운데 버튼을 누른 채 포인터를 움직여 스크롤하는 자동 스크롤을 덧붙이는 래퍼
category: infra
platforms: [flutter, web]
related: [scroll-area, scrollbar, scrollable-client]
tags: [infra, scroll, desktop, pointer]
template: v2
source: infra/scrollview
---

# ScrollViewInterceptor

<a id="live-preview"></a>

## 플레이그라운드

`enabled`와 `dragSpeed` · `maxScrollSpeed`를 바꿔 보고 코드를 복사하세요. 두 속도 값은 `scrollViewInterceptorStyle`에 담습니다. 감싸는 자리가 Flutter는 스크롤 영역의 바깥, Web은 안쪽이라 만들어지는 코드가 서로 다릅니다([배치](#배치)).

<Playground component="scrollview" />

<Note>

자동 스크롤은 마우스 가운데 버튼으로 시작합니다. 문서 사이트의 미리보기는 `CoUIWeb` · `CoUIApp` 안에서 실행되고, 둘 다 기본값으로 [앱 전체 자동 스크롤](#앱-전체-적용)을 켭니다. 그래서 사이트에서는 `enabled`를 꺼도 앱 전체의 것이 남고, 켜면 이 상자의 것과 함께 시작합니다. Flutter 칸은 두 이동량이 더해지고, Web 칸은 상자와 바깥 페이지가 함께 움직일 수 있습니다. 컨트롤로 고른 값은 상자 아래 글자와 코드에서 확인하세요.

</Note>

`ScrollViewInterceptor`는 가운데 버튼을 누른 채 포인터를 움직이면 스크롤하는 래퍼입니다. 처음 누른 위치와 지금 위치의 차이로 자동 스크롤 이동량을 계산합니다. 스크롤 영역을 만들지 않고, 일반 휠 · 트랙패드 스크롤을 대신하지도 않습니다. `enabled: false`면 이 제스처를 설치하지 않습니다.

## 앱 전체 적용

앱 루트의 `enableScrollInterception`이 `true`면 앱 전체를 `ScrollViewInterceptor` 하나로 감쌉니다. 기본값은 앱 루트마다 다릅니다.

| 앱 루트 | `enableScrollInterception` 기본값 |
| --- | --- |
| Flutter `CoUIApp(...)` | `true` |
| Flutter `CoUIApp.router(...)` | `false` |
| Flutter `CoUILayer(...)` | `false` |
| Jaspr Web `CoUIWeb(...)` | `true` |

켜져 있어도 두 플랫폼에서 움직이는 대상이 다릅니다. 이유는 [배치](#배치)에 있습니다.

| 플랫폼 | 앱 전체의 것이 움직이는 대상 |
| --- | --- |
| Flutter | 앱 안에서 처음 누른 위치 아래의 스크롤 뷰입니다. |
| Jaspr Web | 앱을 감싼 `<div>` 자신이나 그 바깥의 상자입니다. 앱 안의 `ScrollArea` 같은 스크롤 상자는 움직이지 않습니다. 페이지가 스크롤되는 구성이면 보통 페이지가 움직입니다. |

Flutter에서 앱 전체의 것이 켜져 있으면 스크롤 뷰를 따로 감쌀 필요가 없습니다. 다시 감싸면 [두 개가 함께 동작합니다](#겹쳐-감싸지-않기). 앱 전체에 두려면 `CoUIApp.router`와 `CoUILayer`에는 `enableScrollInterception: true`를 넘깁니다. 일부 영역에만 두려면 앱 전체의 것을 끄고 그 영역을 감쌉니다.

<Split>

<Code language="dart" title="Flutter — 앱 전체 끄기">
CoUIApp(
  theme: ThemeData.fromCore(CoreThemePresets.light),
  enableScrollInterception: false,
  home: home,
)
</Code>

<Code language="dart" title="Web — 앱 전체 끄기">
CoUIWeb(
  theme: ThemeData.fromCore(CoreThemePresets.light),
  enableScrollInterception: false,
  child: app,
)
</Code>

</Split>

Web에서 `false`로 두면 CoUI의 자동 스크롤을 설치하지 않고, 문서 전체에서 가운데 버튼 `mousedown`의 기본 동작도 막습니다. 브라우저 자체의 가운데 버튼 자동 스크롤을 막으려는 처리입니다.

<a id="동작-스펙-behavior"></a>

## 자동 스크롤 제스처

가운데 버튼을 누르면 그 위치를 시작 위치로 저장합니다. 누른 채 포인터를 아래나 오른쪽으로 옮기면 아래쪽이나 오른쪽 내용으로 스크롤하고, 반대로 옮기면 반대로 스크롤합니다. 가로와 세로는 따로 계산합니다. 버튼을 놓으면 반복 계산을 멈춥니다. 한 번 눌렀다 떼어 켜 두는 방식은 없습니다. 버튼을 놓는 위치에 따른 차이는 [포인터가 영역 밖으로 나갈 때](#포인터가-영역-밖으로-나갈-때)에 있습니다.

| 상태 | 언제 | 화면과 동작 |
| --- | --- | --- |
| 대기 | 가운데 버튼을 누르지 않았을 때 | `child`가 그대로 보입니다. |
| 자동 스크롤 중 | 가운데 버튼으로 시작한 뒤 | 커서가 전방향 스크롤 모양으로 바뀝니다(Flutter `SystemMouseCursors.allScroll`, Web `cursor-all-scroll` 클래스). 시작 위치를 알리는 표시는 그리지 않습니다. |
| `enabled: false` | 늘 | 이 제스처를 설치하지 않습니다. `child`의 기본 스크롤은 그대로입니다. |

### 이동량 계산

가로와 세로에 같은 식을 따로 적용합니다.

```text
거리   = 지금 포인터 위치 − 처음 누른 위치
이동량 = (거리 × dragSpeed)³ ÷ 계산 간격(밀리초)
이동량을 −maxScrollSpeed 에서 +maxScrollSpeed 사이로 제한
```

세제곱 곡선이라 조금 끌면 천천히, 멀리 끌면 빠르게 움직입니다. 지수 3은 `CoreScrollViewInterceptorStyle.cubicPower` 상수이고 스타일 필드가 아닙니다. 아래 표는 계산 간격이 16밀리초이고 `maxScrollSpeed`가 기본값 10일 때, 한 번 계산에서 정해지는 이동량(논리 px)입니다.

| 시작 위치에서 떨어진 거리 | `dragSpeed` 0.02(기본) | `dragSpeed` 0.05 |
| --- | --- | --- |
| 50 | 약 0.06 | 약 0.98 |
| 100 | 0.5 | 약 7.8 |
| 150 | 약 1.7 | 10(상한) |
| 200 | 4 | 10(상한) |
| 300 | 10(상한) | 10(상한) |

`maxScrollSpeed`는 초당 속도가 아니라 한 번 계산할 때의 상한입니다. 계산하는 때가 플랫폼마다 다릅니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 계산하는 때 | 화면 프레임마다(`Ticker`) | 16밀리초 타이머마다 |
| 계산 간격 | 앞 프레임에서 지난 시간(정수 밀리초) | 16으로 고정 |
| 기본값의 최대 속도 | 60Hz 화면에서 약 600px/s, 120Hz 화면에서 약 1200px/s | 타이머가 제때 실행되면 약 625px/s |
| 작은 이동량 | 소수 값을 그대로 보냅니다. | 스크롤 위치를 정수로 반올림해 적용합니다. |

Flutter는 화면 주사율에 따라 속도가 달라집니다. 상한에 닿지 않는 거리에서는 주사율이 두 배면 초당 이동이 약 네 배가 됩니다.

Web은 스크롤 위치가 정수일 때 한 번의 이동량이 0.5px보다 작으면 위치가 바뀌지 않습니다. `dragSpeed`가 기본값이면 시작 위치에서 약 100px 안쪽이, 0.05면 약 40px 안쪽이 여기에 해당합니다.

<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

마우스 가운데 버튼으로 하는 데스크톱 자동 스크롤을 덧붙이고 싶을 때 씁니다. 이미 있는 스크롤에 제스처를 더하는 역할이므로, 스크롤 영역은 따로 만듭니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 스크롤되는 영역 자체가 필요할 때 | [ScrollArea](/components/scroll-area) |
| 스크롤 위치를 받아 내용을 그리거나, 두 방향 스크롤 영역이 필요할 때 | [ScrollableClient](/components/scrollable-client) |
| 스크롤 영역에 스크롤바만 붙일 때 | [Scrollbar](/components/scrollbar) |

<a id="do"></a>

### 필요한 영역 하나만 감싸기

일부 영역에서만 쓰려면 [앱 전체의 것](#앱-전체-적용)을 끄고, 가속하려는 스크롤 영역 가까이에 하나만 둡니다. Flutter와 Web은 [감싸는 자리](#배치)가 다릅니다. 스크롤 영역이 겹쳐 있으면 어느 영역이 움직이는지 직접 확인하세요.

<a id="dont"></a>

### 유일한 스크롤 수단으로 두지 않기

가운데 버튼(Flutter `PointerEvent.buttons == 4`, Web `MouseEvent.button == 1`)으로만 시작합니다. 터치나 키보드만 쓰는 사용자, 가운데 버튼 입력이 없는 트랙패드만 쓰는 사용자는 이 방법을 쓸 수 없습니다. 감싼 스크롤 뷰의 기본 스크롤이 늘 동작해야 하고, 이 래퍼는 덧붙이는 가속 수단으로만 씁니다.

```dart
// 이렇게 하지 마세요. 꼭 봐야 하는 내용을 이 제스처로만 볼 수 있게 두지 않습니다.
ScrollViewInterceptor(
  child: criticalContent,
)
```

### 겹쳐 감싸지 않기

[앱 전체의 것](#앱-전체-적용)이 켜진 앱에서 다시 감싸면, 감싼 영역에서 누른 한 번에 두 개가 함께 시작합니다.

| 플랫폼 | 결과 |
| --- | --- |
| Flutter | 두 이동량이 더해져 더 빠르게 움직입니다. 안쪽에 정한 속도는 앱 전체의 것을 바꾸지 않고, 안쪽의 `enabled: false`로는 앱 전체의 것이 꺼지지 않습니다. |
| Jaspr Web | 각자 자기 `<div>`부터 상자를 찾습니다. 안쪽 상자와 바깥 페이지가 함께 움직일 수 있고, 두 쪽이 같은 상자를 찾으면 이동량이 더해집니다. 안쪽의 `enabled: false`로는 앱 전체의 것이 꺼지지 않습니다. |

<a id="사용법"></a>

## 배치

`child`에 감쌀 내용을 넣습니다. 움직일 상자를 찾는 방법이 달라, 스크롤 영역 하나를 가속할 때 감싸는 자리가 다릅니다. 아래 코드의 `content`는 스크롤되는 긴 내용입니다.

<Split>

<Code language="dart" title="Flutter — 스크롤 영역의 바깥">
ScrollViewInterceptor(
  child: ScrollArea(
    scrollAreaStyle: const CoreScrollAreaStyle(
      maxHeight: 240,
    ),
    child: content,
  ),
)
</Code>

<Code language="dart" title="Web — 스크롤 영역의 안쪽">
ScrollArea(
  scrollAreaStyle: const CoreScrollAreaStyle(
    maxHeight: 240,
  ),
  child: ScrollViewInterceptor(
    child: content,
  ),
)
</Code>

</Split>

Web에서 Flutter처럼 `ScrollArea`를 바깥에서 감싸면 그 `ScrollArea`는 움직이지 않습니다.

### 움직이는 대상

**Flutter**는 처음 누른 위치 아래에 있는 위젯에 스크롤 이벤트를 만들어 보냅니다.

- 포인터를 옮겨도 이벤트를 보내는 위치는 처음 누른 위치입니다.
- 대상은 `child` 안으로 한정되지 않습니다. 그 위치를 덮는 바깥 스크롤 뷰도 받습니다.
- 스크롤 뷰가 겹치면 한 번의 이동은 그 방향으로 더 움직일 수 있는 가장 안쪽 하나만 씁니다. 각 스크롤 뷰는 자기 축의 이동량만 씁니다. 계산할 때마다 누른 위치를 다시 확인하므로, 스크롤하는 동안 그 위치에 들어온 안쪽 스크롤 뷰가 이어받을 수 있습니다.
- 휠 이벤트를 듣는 다른 위젯도 그 위치에 있으면 이 이벤트를 받습니다.
- 누른 위치에서 `child`가 포인터를 받아야 시작합니다. 스크롤 뷰를 바깥에서 감싸면 뷰 안의 빈 자리를 눌러도 시작합니다.

**Jaspr Web**은 감싼 `<div>`의 스크롤 위치를 직접 옮기거나, 그 조상의 스크롤 위치를 옮깁니다.

- 감싼 `<div>` 자신부터 부모 방향으로 올라가며, 내용이 상자보다 큰 첫 요소를 고릅니다. `child` 안쪽은 찾지 않습니다.
- 고른 요소 하나만 움직입니다. 끝에 닿아도 더 바깥 상자로 넘기지 않고, 그 요소가 한 방향으로만 넘치면 다른 방향의 이동은 버립니다.
- 그 요소가 실제로 스크롤되는 상자인지는 확인하지 않습니다. 스크롤되지 않는 요소에서 내용이 삐져나와 거기서 멈추면 아무것도 움직이지 않을 수 있습니다.
- 감싼 `<div>`를 스크롤 상자로 만들 수도 있습니다. `css`나 `classes`로 높이와 `overflow`를 정합니다.

### 포인터가 영역 밖으로 나갈 때

| 동작 | Flutter | Jaspr Web |
| --- | --- | --- |
| 누른 채 감싼 영역 밖으로 나감 | 포인터 위치를 계속 받습니다. | 위치가 갱신되지 않아 마지막 이동량으로 계속 스크롤합니다. |
| 밖에서 버튼을 놓음 | 멈춥니다. | `pointerup`을 받지 못해 멈추지 않습니다. 영역 안에서 `pointerup`이나 `pointercancel`이 오면 멈춥니다. |

Web은 `pointermove` · `pointerup` · `pointercancel`을 감싼 `<div>`에서만 듣고 pointer capture를 쓰지 않습니다. 낮은 스크롤 상자 안에 두면 영역 안에서 끌 수 있는 거리가 짧습니다. [이동량 계산](#이동량-계산)의 반올림과 함께 보고 `dragSpeed`를 정하세요.

### 레이아웃과 상태

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 배치에 주는 영향 | `enabled: true`여도 부모의 크기 제약을 `child`에 그대로 넘깁니다. `false`면 `child`만 남습니다. | `enabled` 값과 상관없이 `child`를 담는 `<div>`가 하나 생깁니다. 부모의 flex · grid 배치는 이 `<div>`에 적용되고, `child`의 백분율 높이는 이 `<div>`가 기준입니다. |
| `enabled`를 실행 중에 바꿈 | 위젯 트리의 모양이 달라집니다. `GlobalKey`가 없는 `child`는 스크롤 위치 같은 상태를 새로 만듭니다. | 같은 `<div>` 태그를 쓰고 포인터 처리기를 붙이거나 뺍니다. |

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

조정하는 값은 `scrollViewInterceptorStyle`(`CoreScrollViewInterceptorStyle`)의 `dragSpeed`와 `maxScrollSpeed` 둘입니다. 겉모습을 바꾸는 필드는 없습니다. `enabled`와 `child`는 위젯 파라미터라 스타일이나 테마로 바꾸지 않습니다.

| 필드 | 기본값 | 뜻 |
| --- | --- | --- |
| `dragSpeed` | 0.02 | 거리에 곱하는 배율입니다. 곱한 뒤 세제곱하므로, 2.5배로 올리면 상한에 닿기 전의 이동량은 약 15.6배가 됩니다. |
| `maxScrollSpeed` | 10 | 한 번 계산에서 한 축이 움직이는 최대 거리(논리 px)입니다. |

<Split>

<Code language="dart" title="직접 감싼 하나만 바꾸기">
ScrollViewInterceptor(
  scrollViewInterceptorStyle:
      const CoreScrollViewInterceptorStyle(
    dragSpeed: 0.05,
    maxScrollSpeed: 24,
  ),
  child: content,
)
</Code>

<Code language="dart" title="앱 전체 기본값 바꾸기">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: const CoreComponentTheme(
    scrollViewInterceptor:
        CoreScrollViewInterceptorTheme(
      style: CoreScrollViewInterceptorStyle(
        dragSpeed: 0.03,
      ),
    ),
  ),
)
</Code>

</Split>

[앱 전체의 것](#앱-전체-적용)은 `scrollViewInterceptorStyle`을 받지 않고 앱 테마를 읽습니다. 앱 전체의 속도는 이 테마 값으로 바꿉니다.

### 값이 정해지는 순서

뒤로 갈수록 우선하고, 필드마다 따로 합칩니다. 두 값에는 테마의 크기 배율을 곱하지 않습니다.

```text
CoreScrollViewInterceptorStyle.defaultDragSpeed · defaultMaxScrollSpeed   // 0.02 · 10
  → CoreComponentTheme.scrollViewInterceptor.style                        // 테마
  → scrollViewInterceptorStyle                                            // 하나만
```

### 빠른 덮어쓰기

`withStyle`은 `scrollViewInterceptorStyle`에 값을 합친 사본을 돌려줍니다. 겹치는 필드는 뒤에 붙인 값이 이깁니다.

```dart
ScrollViewInterceptor(
  child: content,
).withStyle(
  const CoreScrollViewInterceptorStyle(
    dragSpeed: 0.05,
    maxScrollSpeed: 24,
  ),
)
```

<a id="접근성-accessibility"></a>

## 접근성

접근성 트리에 아무것도 더하지 않는 포인터 제스처 래퍼입니다. 보조 기술에는 감싼 콘텐츠의 정보만 전달됩니다.

### 역할

| 플랫폼 | 역할 |
| --- | --- |
| Flutter | 없습니다. `Stacks` 안에 `Listener`를 두고, 자동 스크롤 중에만 커서를 바꾸는 `MouseRegion`을 겹칩니다. `Semantics`는 만들지 않습니다. `enabled: false`면 `child`를 그대로 돌려줍니다. |
| Jaspr Web | 없습니다. `<div>`에 `role`이나 `aria-*`를 스스로 붙이지 않고, 직접 넘긴 `attributes`만 붙습니다. `enabled: false`일 때도 `<div>`입니다. |

### 키보드

없음. 처리하는 키가 없어, 자동 스크롤을 키보드로 시작하거나 조작할 수 없습니다. 제스처는 포인터 이벤트만 씁니다(Flutter `onPointerDown` · `onPointerMove` · `onPointerUp`, Web `pointerdown` · `pointermove` · `pointerup` · `pointercancel`). Web의 `onKeyDown` · `onKeyUp`은 직접 넘긴 처리기를 `<div>`에 붙일 뿐입니다. 키보드 스크롤은 감싼 콘텐츠를 따릅니다.

### 스크린 리더

없음. 자동 스크롤을 쓸 수 있다는 것, 시작했다는 것, 지금 스크롤 중이라는 것 가운데 어느 것도 알리지 않습니다.

### 포커스 관리

없음. 이 래퍼는 포커스를 받지 않고 옮기지도 않습니다. `FocusNode` · `Focus` · `tabindex`를 두지 않고 포커스 상태를 그리지 않습니다. 이 래퍼가 바꾸는 겉모습은 자동 스크롤 중의 커서뿐입니다.

### 알려진 제약

- **마우스 가운데 버튼 전용입니다.** Flutter는 `PointerEvent.buttons`가 4가 아니면, Web은 `MouseEvent.button`이 1이 아니면 시작하지 않습니다. 터치 · 키보드 · 트랙패드에 대응하는 경로가 없으므로, 가운데 버튼을 쓸 수 없는 사용자에게는 이 기능이 없는 것과 같습니다. 감싼 스크롤 뷰 자체의 스크롤은 그대로 동작하니 필수 동선에 두지 마세요.
- 화면이 스크롤돼도 이 래퍼는 포커스를 옮기지 않고, 움직였다는 안내도 만들지 않습니다.
- `enabled: false`인 래퍼는 두 플랫폼 모두 이 제스처를 처리하지 않습니다. 바깥의 [앱 전체의 것](#앱-전체-적용)에는 영향이 없습니다.
- 동작 줄이기 설정을 따로 읽지 않습니다. reduced motion 등 컴포넌트를 가로지르는 축은 [전역 접근성 축](/accessibility)에서 다룹니다.
- Flutter는 pointer cancel을 받지 않습니다. 누른 입력이 취소로 끝나면 자동 스크롤이 계속되고, 감싼 영역에서 누른 포인터를 다음에 놓으면 멈춥니다.
- Flutter의 속도는 [화면 주사율에 따라 달라집니다](#이동량-계산).
- Web은 시작할 때 `pointerdown`에 `preventDefault()`를 호출해, 브라우저의 가운데 버튼 기본 동작을 이 구현으로 대체합니다. 브라우저 자체의 자동 스크롤을 쓰던 사용자는 이 구현의 감도와 속도를 대신 받게 됩니다.
- Web은 [영역 밖에서 버튼을 놓으면 멈추지 않고](#포인터가-영역-밖으로-나갈-때), 작은 이동량은 [반올림으로 사라질 수 있습니다](#이동량-계산).
- Web의 앱 전체 자동 스크롤은 [앱 안의 스크롤 상자를 움직이지 않습니다](#앱-전체-적용).

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

생성자의 공통 파라미터와 이동량의 식은 같고, 스크롤을 만드는 방법과 대상이 다릅니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 가운데 버튼 판별 | `PointerEvent.buttons == 4`(가운데 버튼만 눌린 상태) | `MouseEvent.button == 1` |
| 자동 이동 | `Ticker`의 경과 시간으로 계산해, 누른 위치를 hit-test한 대상에 스크롤 이벤트를 보냅니다. | 16밀리초 `Timer`로 계산해, 감싼 `<div>`나 조상 DOM 요소의 스크롤 위치를 옮깁니다. |
| 감싸는 자리 | 스크롤 뷰의 바깥 | 스크롤 상자의 안쪽, 또는 감싼 `<div>`를 스크롤 상자로 |
| 속도 | 화면 주사율에 따라 다릅니다. | 16밀리초 간격으로 계산합니다. |
| 종료 이벤트 | pointer up | pointer up · cancel |
| 영역 밖에서 놓음 | 멈춥니다. | 멈추지 않습니다. |
| 비활성(`enabled: false`) | `child`를 직접 돌려줍니다. | 직접 넘긴 속성을 유지하는 `<div>`입니다. |
| 브라우저 기본 자동 스크롤 | 따로 처리하는 코드가 없습니다. | 가운데 버튼의 기본 동작을 `preventDefault()`로 대체합니다. |
| 앱 전체 기본값 | `CoUIApp`은 켬, `CoUIApp.router` · `CoUILayer`는 끔 | `CoUIWeb`은 켬 |
| 자동 스크롤 이벤트 구분 | `DesktopPointerScrollEvent` | 별도 이벤트를 만들지 않습니다. |
| `child` 타입 | `Widget` | `Component?` |
| 웹 전용 파라미터 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers`와 이벤트 콜백 |

<a id="props"></a>
<a id="props-parameters"></a>

## API

`W`는 Flutter의 `Widget`, Web의 `Component`를 뜻하는 위젯 슬롯의 타입입니다. 이 컴포넌트에는 자체 키보드 동작과 값 변경 콜백이 없습니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `W` | 필수 | 자동 스크롤 제스처를 덧붙일 콘텐츠입니다. Web은 타입이 `Component?`이지만 이 인자를 생략할 수는 없습니다. |
| `enabled` | `bool` | `true` | `false`면 가운데 버튼 입력을 가로채지 않습니다. Flutter는 `child`를 그대로 돌려주고, Web은 `child`를 `<div>`에 담습니다. |
| `scrollViewInterceptorStyle` | `CoreScrollViewInterceptorStyle?` | `null` | `dragSpeed` · `maxScrollSpeed`를 담는 값 묶음입니다. 비운 필드는 테마 값을, 그다음 기본값을 씁니다. |

### Web 전용 파라미터

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `id` | `String?` | `null` | 루트 `<div>`의 HTML id입니다. 한 페이지에서 겹치지 않게 정합니다. |
| `classes` | `String?` | `null` | 루트 `<div>`에 더할 CSS 클래스입니다. |
| `css` | `Styles?` | `null` | 루트 `<div>`의 인라인 스타일입니다. |
| `attributes` | `Map<String, String>?` | `null` | 루트 `<div>`의 HTML 속성입니다. |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | `null` | 루트 `<div>`의 DOM 이벤트 처리기입니다. `enabled: true`면 `pointerdown` · `pointermove` · `pointerup` · `pointercancel`에 넣은 처리기는 호출되지 않습니다. |

이벤트 콜백 `onClick` · `onMouseEnter` · `onMouseLeave` · `onKeyDown` · `onKeyUp`을 받아 루트 `<div>`에 연결합니다. `onInput` · `onChange`도 생성자가 받지만 지금 코드에서는 불리지 않습니다. 자동 스크롤의 값 변화를 알리는 콜백은 아닙니다.

### 그 밖의 멤버

- `withStyle(patch)`: `scrollViewInterceptorStyle`에 `patch`를 합친 사본을 돌려줍니다. 겹치는 필드는 `patch`가 이깁니다.
- `copyWith(...)`: 바꾼 값으로 사본을 만듭니다. `key` · `child` · `enabled` · `scrollViewInterceptorStyle`을 받고, Web은 웹 전용 파라미터와 이벤트 콜백도 받습니다.
- `DesktopPointerScrollEvent`(Flutter 전용): 자동 스크롤이 보내는 `PointerScrollEvent`의 하위 타입입니다. `Listener.onPointerSignal`에서 `event is DesktopPointerScrollEvent`로 실제 휠과 구분합니다. 위젯 좌표로 바꾸지 않고 보내므로 `localPosition`은 `position`과 같고, 둘 다 처음 누른 위치입니다.
- 테마 자리는 `CoreComponentTheme.scrollViewInterceptor`(`CoreScrollViewInterceptorTheme?`)이고, `style` 하나를 가집니다.

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreScrollViewInterceptorStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `dragSpeed` | `double?` | Multiplier applied to the pointer offset before the easing curve. |
| `maxScrollSpeed` | `double?` | Maximum absolute scroll velocity per frame (logical px). |

<!-- STYLE_TABLE:END -->

<Note>

표의 `per frame`은 이동량을 한 번 계산하는 단위입니다. Flutter는 화면 프레임마다, Web은 16밀리초 타이머마다 한 번 계산하고, 가로와 세로에 따로 상한을 적용합니다. `easing curve`는 지수가 3으로 고정된 세제곱 곡선입니다.

</Note>

## 관련 컴포넌트

<Cards columns="3">
<Card title="ScrollArea" href="/components/scroll-area" more="ScrollArea 보기">

콘텐츠를 스크롤 영역에 담고 CoUI 스크롤바를 함께 그립니다.

</Card>
<Card title="Scrollbar" href="/components/scrollbar" more="Scrollbar 보기">

스크롤 영역에 CoUI 스크롤바를 입히고, 언제 보일지 정합니다.

</Card>
<Card title="ScrollableClient" href="/components/scrollable-client" more="ScrollableClient 보기">

스크롤 위치를 받아 내용을 직접 그리고, 두 방향 스크롤을 다룹니다.

</Card>
</Cards>

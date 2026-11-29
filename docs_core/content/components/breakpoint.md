---
title: Breakpoint
description: 지금 화면 폭이 어느 구간인지 알려 주는 접근자입니다. 화면에 그리는 것은 없습니다.
category: layout
platforms: [flutter, web]
related: [media-query, responsive-container, stage-container]
tags: [responsive, breakpoint, viewport, tier]
template: v2
source: layout/breakpoint
---

# Breakpoint

<a id="live-preview"></a>
<a id="기본-사용법"></a>

## 플레이그라운드

화면 폭을 바꾸고 태블릿 경계를 낮춰, 판정이 어떻게 달라지는지 확인하세요. 접근자는 실제 화면의 폭을 읽기 때문에, 플레이그라운드는 접근자가 쓰는 판정 함수에 고른 폭을 넣어 결과를 보입니다.

<Playground component="breakpoint" />

<a id="사용-시기"></a>
<a id="사용-가이드라인-usage-guidelines"></a>
<a id="do"></a>
<a id="dont"></a>
<a id="동작-스펙-behavior"></a>

## 사용 가이드

화면 전체의 폭에 따라 배치를 나누거나, 값이 필요한 곳에서 직접 분기할 때 씁니다. `Breakpoint`는 위젯이나 컴포넌트를 그리지 않으므로 분기는 직접 작성합니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 화면이 아니라 놓인 자리의 폭에 따라 두 내용 중 하나를 보일 때 | [MediaQuery](/components/media-query) |
| 화면 구간마다 내용의 최대 폭을 다르게 정할 때 | [ResponsiveContainer](/components/responsive-container) |
| 놓인 자리의 폭을 재서 좌우 여백을 정할 때 | [StageContainer](/components/stage-container) |

### 필요한 만큼 자세한 값 고르기

화면을 세 구간으로 나누면 충분할 때는 `breakpointTier`를, 더 잘게 나눠야 할 때는 `coreBreakpoint`(6단계)나 `Breakpoint(context).width`를 씁니다. `desktop`은 1024 이상을 모두 담습니다.

<Split>

<Code language="dart" title="이렇게 하세요">
if (context.coreBreakpoint == CoreBreakpoint.xxl) {
  // 1536 이상
}
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// desktop은 1024부터라 1536 이상만 고를 수 없습니다.
if (context.isDesktop) {
  // ...
}
</Code>

</Split>

<a id="기본-tier-경계값"></a>
<a id="corebreakpoint-값-6단계-tailwind-표준"></a>

## 경계값

### 구간(tier)

| `CoreBreakpointTier` | 시작하는 `CoreBreakpoint` | 최소 폭 |
| --- | --- | --- |
| `mobile` | `xs` | 0 |
| `tablet` | `md` | 768 |
| `desktop` | `lg` | 1024 |

### 6단계

| `CoreBreakpoint` | 최소 폭 |
| --- | --- |
| `xs` | 0 |
| `sm` | 640 |
| `md` | 768 |
| `lg` | 1024 |
| `xl` | 1280 |
| `xxl` | 1536 |

폭이 최소 폭 이상인 값 가운데 가장 큰 것을 고릅니다. 단위는 Flutter는 논리 px, Jaspr Web은 CSS px입니다. 구간끼리는 `tier.isAtLeast(CoreBreakpointTier.tablet)`처럼 비교합니다.

<a id="resolvebreakpoint-boundaries-override"></a>

### 구간의 경계 바꾸기

`BuildContext`의 접근자는 위 기본 경계를 씁니다. 경계를 바꾸려면 폭을 읽어 판정 함수에 `boundaries`를 넘깁니다. 적지 않은 구간은 기본 경계를 씁니다. 이 방법은 두 플랫폼에서 같습니다.

앱 전체의 경계를 바꾸는 설정은 없습니다. 넘긴 `boundaries`는 그 호출 결과에만 적용되고, `context.isMobile` 같은 접근자와 화면 구간을 쓰는 다른 컴포넌트는 기본 경계를 그대로 씁니다. 경계는 `CoreBreakpoint` 값 가운데에서 고르며, `tablet`과 `desktop`이 시작하는 곳만 바뀝니다.

```dart
final tier = CoreBreakpoint.forWidth(Breakpoint(context).width).toTier(
  boundaries: {CoreBreakpointTier.tablet: CoreBreakpoint.sm},
);
```

Flutter에는 `resolveBreakpoint(context, boundaries: …)`도 있습니다. 돌려받은 값의 `width`, `breakpoint`(`CoreBreakpoint`), `tier`로 폭과 6단계 값, 구간을 한 번에 읽습니다. Jaspr Web 패키지는 이 함수를 내보내지 않습니다.

<a id="마이그레이션-가이드-responsive_framework-coui"></a>

### 다른 반응형 도구에서 옮기기

`responsive_framework`(1.5.1 기준)에서 옮길 때의 대응입니다. 그쪽의 구간은 앱에 등록한 값으로 정해집니다. CoUI의 기본 경계(768 · 1024)와 다르면 결과가 달라지는 폭이 생기니, 등록해 둔 값을 비교한 뒤 바꾸세요.

| 하려는 일 | `responsive_framework` | CoUI |
| --- | --- | --- |
| 모바일 · 태블릿 · 데스크톱인지 확인 | `ResponsiveBreakpoints.of(context).isMobile` · `isTablet` · `isDesktop` | `context.isMobile` · `context.isTablet` · `context.isDesktop` |
| 태블릿보다 넓은지 확인 | `ResponsiveBreakpoints.of(context).largerThan(TABLET)` | `context.isDesktop` |
| 지금 breakpoint의 이름 | `ResponsiveBreakpoints.of(context).breakpoint.name` | `context.coreBreakpoint.name`(`xs`~`xxl`). 세 구간의 이름은 `context.breakpointTier.name` |
| 지금 화면의 폭 | `ResponsiveBreakpoints.of(context).screenWidth` | `Breakpoint(context).width` |
| 다른 경계 쓰기 | `ResponsiveBreakpoints.builder(breakpoints: […])`로 앱에서 한 번 등록 | 필요한 곳에서 `CoreBreakpoint.forWidth(width).toTier(boundaries: …)` |

6단계 값을 읽는 CoUI의 접근자는 `context.coreBreakpoint`입니다. `Breakpoint`라는 클래스 이름은 두 패키지에 모두 있어, 한 파일에서 둘 다 가져온 채 `Breakpoint(context)`를 쓰면 이름이 충돌합니다. 파일 단위로 한 번에 옮기거나 한쪽 import에 접두사를 붙이세요.

<a id="접근성-accessibility"></a>

## 접근성

### 역할

`Breakpoint`는 화면에 그리는 것이 없어 역할도 이름도 만들지 않습니다.

### 키보드

처리하는 키가 없습니다.

### 스크린 리더

구간이 바뀌어도 따로 알리지 않습니다. 구간에 따라 화면을 바꿔 알려야 하면, 분기한 화면에서 직접 알리세요.

### 포커스 관리

포커스를 받거나 옮기지 않습니다. 구간에 따라 화면을 바꾸면 사라지는 컨트롤에 있던 포커스는 분기한 코드에서 챙기세요.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| Jaspr Web | 접근자는 읽는 순간의 창 폭을 돌려줄 뿐, 창 크기가 바뀌어도 다시 그리지 않습니다. 확대해 화면 구간이 바뀌는 경우도 같습니다. |
| Jaspr Web | 서버에서 그릴 때는 폭이 0이라 `xs` · `mobile`로 판정합니다. 브라우저에서 다시 그리기 전까지는 모바일 배치가 보이며, 서버에서만 그리는 컴포넌트는 모바일 배치로 남습니다. |

창 크기를 따라가려면 브라우저에서 실행되는 `StatefulComponent`(클라이언트 앱이나 `@client` 컴포넌트 안)에서 `listenForViewportResize`를 구독해 `setState`를 부릅니다.

```dart
// Jaspr Web
void Function()? _stopListening;

@override
void initState() {
  super.initState();
  if (kIsWeb) _stopListening = listenForViewportResize(() => setState(() {}));
}

@override
void dispose() {
  _stopListening?.call();
  super.dispose();
}
```

> 동작 줄이기 · 고대비 · 색 강제 모드 · 최소 터치 영역처럼 모든 컴포넌트에 걸리는 내용은 [접근성](/accessibility) 페이지가 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 읽는 폭 | `MediaQuery`의 화면 폭 | 브라우저 창의 폭 |
| 크기가 바뀔 때 | 값을 읽은 위젯을 다시 그립니다. | 다시 그리지 않습니다. |
| 서버에서 그릴 때 | 해당 없음 | 폭 0(`mobile`) |
| `resolveBreakpoint` | 내보냄 | 내보내지 않음 |

<a id="props"></a>
<a id="props-parameters"></a>
## API

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `context` | `BuildContext` | 필수(위치 인자) | Flutter는 이 `context`의 `MediaQuery`에서 화면 폭을 읽습니다. Jaspr Web은 `context`의 위치와 상관없이 브라우저 창의 폭을 읽습니다. |

### 그 밖의 멤버

- `Breakpoint(context).width`: 화면 폭(`double`).
- `Breakpoint(context).coreBreakpoint` · `context.coreBreakpoint`: 지금의 `CoreBreakpoint`.
- `Breakpoint(context).tier` · `context.breakpointTier`: 지금의 `CoreBreakpointTier`.
- `context.isMobile` · `context.isTablet` · `context.isDesktop`: 지금 구간이 그 값인지.
- `CoreBreakpoint.forWidth(width)`, `breakpoint.toTier(boundaries: …)`, `tier.isAtLeast(other)`: 폭만으로 판정할 때 쓰는 함수.

겉모습이 없어 스타일 필드도 없습니다.

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="breakpoint/related-media-query" title="MediaQuery">

놓인 자리의 폭에 따라 두 내용 중 하나를 보입니다.

</Card>
</Cards>

화면 구간마다 내용의 최대 폭을 다르게 하려면 [ResponsiveContainer](/components/responsive-container)를 보세요.

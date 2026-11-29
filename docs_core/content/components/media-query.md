---
title: MediaQuery
description: 놓인 자리의 폭이 정한 범위 안이면 child를, 밖이면 대체 콘텐츠를 보여 주는 MediaQueryVisibility입니다.
category: layout
platforms: [flutter, web]
related: [breakpoint, stage-container]
tags: [responsive, breakpoint, visibility]
template: v2
source: layout/media_query
---

# MediaQuery

<a id="live-preview"></a>
<a id="기본-사용법"></a>

## 플레이그라운드

`minWidth`와 부모 폭을 바꿔 보세요. 부모 폭은 미리보기에서만 바꾸므로 코드에는 나오지 않습니다.

<Playground component="media-query" />

<a id="사용-시기"></a>
<a id="사용-가이드라인-usage-guidelines"></a>
<a id="do"></a>
<a id="dont"></a>

## 사용 가이드

같은 자리에서 폭에 따라 두 내용 중 하나를 보여 줄 때 씁니다. 예를 들어 좁은 자리에서는 짧은 목록을, 넓은 자리에서는 표를 보입니다. 폭만 판정합니다. 높이나 화면 방향, 동작 줄이기 같은 사용자 설정에 따라서는 나누지 않습니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 화면 구간 값으로 직접 분기할 때 | [Breakpoint](/components/breakpoint) |
| 놓인 자리의 폭을 단계에 맞춰 좌우 여백을 정할 때 | [StageContainer](/components/stage-container) |

### 화면이 아니라 놓인 자리를 잽니다

판정 기준은 화면 폭이 아니라 `MediaQueryVisibility`가 놓인 자리의 폭입니다. 좁은 옆 막대 안에서는 화면이 넓어도 옆 막대의 폭으로 판정합니다. 다만 Flutter에서 `Row`에 `Expanded` 없이 놓거나 가로 스크롤 안에 놓으면 자리의 폭이 정해지지 않아 화면 폭으로 판정합니다. `Row`에서는 `Expanded`나 `SizedBox`로, 가로 스크롤 안에서는 `SizedBox`로 폭을 정하세요.

<Split>

<Code language="dart" title="이렇게 하세요">
// 자리의 폭이 600 이상이면 표를 보입니다.
MediaQueryVisibility(
  minWidth: 600,
  alternateChild: compactList,
  child: fullTable,
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 화면이 데스크톱인지 알고 싶을 때는 맞지 않습니다.
MediaQueryVisibility(
  minBreakpoint: CoreBreakpoint.lg,
  child: desktopToolbar,
)
</Code>

</Split>

화면 구간이 필요하면 `context.isDesktop`처럼 [Breakpoint](/components/breakpoint)를 쓰세요. Jaspr Web의 접근자는 창 크기가 바뀌어도 저절로 다시 그리지 않고 서버에서는 `mobile`로 판정하므로, [Breakpoint의 알려진 제약](/components/breakpoint#알려진-제약)을 함께 확인하세요.

<a id="동작-스펙-behavior"></a>

## 배치

### 범위

폭이 최소보다 좁거나 최대보다 넓으면 `alternateChild`를 보입니다. 최소와 최대 값 자체는 범위 안입니다. `alternateChild`가 없으면 그 자리를 비웁니다. 최소와 최대를 모두 비우고 테마에도 값이 없으면 늘 `child`를 보입니다.

<Preview demo="media-query/range" />

<a id="브레이크포인트-값"></a>

### 값을 정하는 방법

최소와 최대는 따로 정합니다. 각 끝에서 앞에 있는 값이 쓰입니다.

1. `minWidth` · `maxWidth`
2. `minBreakpoint` · `maxBreakpoint`
3. 테마의 `minWidth` · `maxWidth`
4. 테마의 `minBreakpoint` · `maxBreakpoint`

`CoreBreakpoint`를 쓰면 그 값의 최소 폭이 경계입니다. `maxBreakpoint: CoreBreakpoint.md`는 768까지이고, 태블릿 구간 전체를 뜻하지 않습니다. 값은 [Breakpoint의 6단계](/components/breakpoint#경계값)와 같습니다. 최소가 최대보다 크지 않게 정하세요.

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

겉모습은 `child`와 `alternateChild`가 정합니다. 테마의 `CoreMediaQueryVisibilityTheme`에는 `CoreMediaQueryVisibilityStyle`로 `minWidth` · `maxWidth` · `minBreakpoint` · `maxBreakpoint`의 기본값을 둘 수 있습니다.

<a id="접근성-accessibility"></a>

## 접근성

### 역할

역할이나 이름을 붙이지 않습니다. 보이는 쪽 내용의 의미가 그대로 전해집니다.

### 키보드

처리하는 키가 없습니다.

### 스크린 리더

보이는 쪽만 읽힙니다. Flutter는 보이는 쪽만 만들고, Jaspr Web은 두 쪽을 모두 만든 뒤 숨는 쪽에 `display: none`을 줍니다.

### 포커스 관리

포커스를 옮기지 않습니다. Jaspr Web에서 숨은 쪽은 포커스 순서에서도 빠집니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| Jaspr Web | 내용에 맞춰 폭을 정하는 부모(`display: inline-block` 등)는 이 컴포넌트의 내용을 폭 계산에 넣지 않아, 다른 내용이 없으면 폭이 0이 됩니다. 이때 최소 폭이 있으면 자리가 넓어도 `alternateChild`를 보이고(없으면 비움), 최대 폭만 있으면 `child`를 보입니다. 부모의 폭을 정해 주세요. |
| Jaspr Web | 숨은 쪽도 서버가 보내는 HTML에 그대로 담깁니다. 화면 배치를 나누는 데 쓰고, 보여서는 안 되는 내용을 가리는 데는 쓰지 마세요. |
| Jaspr Web | 경계 바로 근처의 소수점 폭에서는 Flutter와 다를 수 있습니다. 예를 들어 최소 768일 때 767.5에서는 `child`를 보입니다. |
| Jaspr Web | CSS로 `display`를 덮어쓰면 숨어야 할 쪽이 다시 보이고 읽힙니다. |
| Flutter | `IntrinsicHeight`처럼 내용 크기를 먼저 재는 부모 안에 놓으면 레이아웃 오류가 납니다. |

> 동작 줄이기 · 고대비 · 색 강제 모드 · 최소 터치 영역처럼 모든 컴포넌트에 걸리는 내용은 [접근성](/accessibility) 페이지가 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 폭을 재는 방법 | 부모가 준 최대 폭. 폭이 정해지지 않았으면 화면 폭 | 부모 폭을 채우는 상자의 CSS container query |
| 숨는 쪽 | 만들지 않음 | 만든 뒤 숨김. 두 쪽의 코드가 모두 실행됩니다. |
| 폭이 바뀔 때 | 다시 판정해 그림 | 브라우저가 CSS로 전환 |
| 보이는 쪽이 바뀐 뒤의 상태 | 두 위젯의 타입이나 key가 다르면 사라진 쪽의 상태(입력한 값 등)를 버립니다. 타입과 key가 같으면 상태가 다른 쪽으로 이어집니다. | 두 쪽이 남아 있어 각자의 상태를 유지합니다. |

<a id="props"></a>
<a id="props-parameters"></a>

## API

`W`는 Flutter에서는 `Widget`, Jaspr Web에서는 `Component`입니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `W` | 필수 | 범위 안에서 보일 내용 |
| `alternateChild` | `W?` | `null` | 범위 밖에서 보일 내용 |
| `minWidth` | `double?` | `null` | 최소 폭 |
| `maxWidth` | `double?` | `null` | 최대 폭 |
| `minBreakpoint` | `CoreBreakpoint?` | `null` | `minWidth`가 없을 때의 최소 경계 |
| `maxBreakpoint` | `CoreBreakpoint?` | `null` | `maxWidth`가 없을 때의 최대 경계 |

### 그 밖의 멤버

- 두 플랫폼 모두 생성자 외의 공개 메서드는 없습니다.

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="media-query/related-breakpoint" title="Breakpoint">

화면 폭의 구간을 값으로 읽습니다.

</Card>
</Cards>

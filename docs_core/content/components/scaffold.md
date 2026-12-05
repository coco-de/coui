---
title: Scaffold
description: 헤더 / 본문 / 푸터 섹션과 사이드바·플로팅 액션 버튼·로딩 인디케이터를 제공하는 통합 화면 레이아웃 컴포넌트
category: layout
platforms: [flutter, web]
related: [app-bar, navigation-bar, card, bottom-action-bar]
tags: [scaffold, app-bar, layout, screen]
template: v2
source: layout/scaffold
---

# Scaffold

<a id="live-preview"></a>

## 플레이그라운드

`Scaffold`는 화면의 기본 구조를 잡는 레이아웃 컴포넌트입니다. 위에서부터 쌓이는 헤더 섹션, 가운데 본문, 아래쪽의 푸터 섹션을 제공하고, 필요하면 사이드바 · 플로팅 액션 버튼(FAB) · 로딩 진행 막대를 함께 둡니다. 헤더에는 보통 `AppBar`를 넣어 leading · 가운데 · trailing 묶음을 구성합니다.

<Playground component="scaffold" />

`footers`를 켠 채 FAB을 두면 FAB이 푸터 위에 겹칩니다. FAB은 본문이 아니라 `Scaffold` 전체의 아래쪽을 기준으로 놓이기 때문입니다. 비켜 놓는 방법은 [배치](#플로팅-액션-버튼)를 보세요. 로딩에서 `0.6`은 `loadingProgress: 0.6`, `indeterminate`는 `loadingProgressIndeterminate: true`입니다. 헤더 아래 선을 `AppBar` 디바이더 하나로 두려고 `Scaffold`의 헤더 경계선은 투명하게 했습니다. 이유는 [사용 가이드](#헤더-아래-선은-하나만-둡니다)에 있습니다.

<Note>

미리보기의 바깥 선과 크기는 문서가 정한 상자입니다. `Scaffold`는 바깥 테두리를 그리지 않습니다.

</Note>

<a id="기본-사용법-basic-usage"></a>

<Tabs groupId="platform">
<TabItem label="Flutter" value="flutter">

```dart
Scaffold(
  scaffoldStyle: const CoreScaffoldStyle(
    headerBorderColor: CoreColor.transparent,
  ),
  headers: [
    AppBar(
      title: const Text('대시보드').titleMedium,
      trailing: const [Icon(LucideIcons.settings)],
    ),
  ],
  footers: [
    AppBar(
      title: const Text('준비됨').bodySmall.onSurfaceVariant,
      showDivider: false,
    ),
  ],
  child: const Center(child: Text('본문 영역')),
)
```

</TabItem>
<TabItem label="Web" value="web">

```dart
Scaffold(
  scaffoldStyle: const CoreScaffoldStyle(
    headerBorderColor: CoreColor.transparent,
  ),
  headers: [
    AppBar(
      title: const Text('대시보드').titleMedium,
      trailing: const [Icon(LucideIcons.settings)],
    ),
  ],
  footers: [
    AppBar(
      title: const Text('준비됨').bodySmall.onSurfaceVariant,
      showDivider: false,
    ),
  ],
  // flex-1 이 있어야 본문의 남은 높이를 채웁니다.
  child: div(
    [const Text('본문 영역')],
    classes: 'flex flex-1 items-center justify-center',
  ),
)
```

</TabItem>
</Tabs>

## 구조

`Scaffold`는 헤더 · 본문 · 푸터를 세로로 놓고, 사이드바는 본문 옆에, FAB과 로딩 막대는 그 위에 겹쳐 그립니다. 1번은 전체 틀이고 나머지 번호의 이름은 생성자 파라미터입니다.

<Anatomy demo="scaffold/anatomy">
<AnatomyItem part="container" name="Scaffold">

화면 골격 전체입니다. 바탕을 `backgroundColor`로 칠합니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=header]" side="right" name="headers">

본문 위에 놓는 섹션입니다. 목록의 항목을 위에서 아래로 한 구획에 쌓습니다. 보통 `AppBar`를 넣습니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=sidebar]" side="right" name="sidebar">

본문 옆의 자리입니다. 헤더와 푸터 사이에 놓입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=body]" side="right" name="child">

본문입니다. 고정 모드에서는 헤더 · 푸터 · 사이드바를 뺀 자리를 차지합니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=footer]" side="right" name="footers">

본문 아래에 놓는 섹션입니다. 그림은 `Divider`와 `AppBar` 두 항목을 쌓았습니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=fab]" side="left" name="FAB">

`floatingActionButton`에 넣은, 화면 위에 떠 있는 행동입니다. 그림은 푸터에 겹치지 않게 `fabPadding`의 아래 값을 키웠습니다.

</AnatomyItem>
<AnatomyItem select="[role=progressbar]" side="left" name="로딩 막대">

`loadingProgress`를 주면 맨 위에 겹쳐 그리는 진행 막대입니다. 레이아웃 공간을 차지하지 않습니다.

</AnatomyItem>
</Anatomy>

<a id="동작-스펙-behavior"></a>

## 상태

### 로딩 인디케이터

<Preview demo="scaffold/loading" />

`loadingProgress`나 `loadingProgressIndeterminate`를 정하면 `Scaffold` 맨 위에 [Progress](/components/progress) 막대가 겹쳐 놓입니다.

| 설정 | 결과 |
| --- | --- |
| `loadingProgress: null`, `loadingProgressIndeterminate: false` (기본) | 막대가 없습니다. |
| `loadingProgress: 0.6` | 60%까지 채운 막대를 그립니다. |
| `loadingProgressIndeterminate: true` | 무한 로딩 막대를 그립니다. `loadingProgress`에 값이 있어도 쓰지 않습니다. |

값의 범위는 `0.0`–`1.0`입니다. 범위를 벗어난 값은 Flutter에서 디버그 실행 때 assert 오류가 나고, Web은 막대 폭을 0–100%로 자릅니다.

`loadingProgress`는 화면 전체의 작업을 표시합니다. 콘텐츠가 들어올 자리의 로딩은 앱에서 [Skeleton](/components/skeleton)으로 구성합니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

헤더 · 본문 · 푸터 · 사이드바 · FAB을 함께 배치하는 화면의 틀에 씁니다.

- 헤더 / 본문 / 푸터로 이루어진 일관된 화면 골격이 필요할 때
- 본문 옆에 사이드바를 두는 데스크톱 레이아웃
- 본문 위에 떠 있는 FAB이나 맨 위의 로딩 인디케이터가 필요할 때

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 화면 일부의 콘텐츠 상자, 콘텐츠 묶음의 표면이 필요할 때 | [Card](/components/card) |
| 헤더가 아니라 주요 섹션을 오가는 내비게이션이 필요할 때 | [NavigationBar](/components/navigation-bar) |
| 본문 안에서 방향과 간격만 정할 때 | [Frame](/components/frame) |
| 여러 떠 있는 창의 상태를 관리할 때 | [Window](/components/window) |
| 콘텐츠가 들어올 자리의 로딩을 보일 때 | [Skeleton](/components/skeleton) |

<a id="do"></a>

### 헤더 아래 선은 하나만 둡니다

`Scaffold`의 헤더 경계선(`headerBorderColor` · `headerBorderWidth`)과 `AppBar`의 하단 디바이더는 둘 다 헤더 아래쪽의 선입니다. 둘을 함께 켰을 때의 모습은 플랫폼마다 다릅니다.

| 플랫폼 | `Scaffold` 경계선 | 둘 다 켰을 때 |
| --- | --- | --- |
| Flutter | 헤더 항목의 뒤에 칠합니다. | 배경이 불투명한 `AppBar`가 그 자리를 덮어 `AppBar` 디바이더만 보입니다. |
| Jaspr Web | 헤더 항목 아래에 따로 그립니다. | 선이 두 겹이 되고, 한쪽 색만 바꾸면 색이 다른 두 줄로 드러납니다. |

두 플랫폼에서 같게 보이려면 `AppBar` 디바이더를 남기고 `Scaffold` 경계선을 투명하게 둡니다. 기본 `AppBar` 디바이더는 글래스 재질을 쓰지 않을 때 그려집니다.

<Split>

<Code language="dart" title="이렇게 하세요">
// 선은 AppBar 디바이더 하나입니다.
Scaffold(
  scaffoldStyle: const CoreScaffoldStyle(
    headerBorderColor: CoreColor.transparent,
  ),
  headers: [AppBar(title: const Text('대시보드'))],
  child: content,
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// Flutter 에서는 불투명한 AppBar 가 Scaffold 경계선을 덮어
// 선이 하나도 보이지 않습니다.
Scaffold(
  headers: [
    AppBar(title: const Text('대시보드'), showDivider: false),
  ],
  child: content,
)
</Code>

</Split>

선을 `Scaffold` 쪽에서 정하려면 `showDivider: false`와 함께 `AppBar` 배경도 투명하게 둡니다(`AppBar(...).transparent`). 그러면 기본 서페이스 스타일에서는 Flutter에서도 헤더 구획의 경계선이 보입니다. 헤더 구획이 경계선을 그리지 않는 구성은 [헤더 구획을 칠하지 않는 경우](#헤더-구획을-칠하지-않는-경우)에 있습니다.

### 키보드 뒤로 이어져야 하는 화면에서만 인셋 회피를 끕니다

```dart
// Flutter 전용 파라미터입니다.
Scaffold(
  resizeToAvoidBottomInset: false,
  child: fullBleedMapView,
)
```

`resizeToAvoidBottomInset`의 기본값은 `true`라, 채팅 입력바나 폼처럼 아래에 붙인 콘텐츠는 설정 없이 소프트 키보드 위로 올라옵니다. 전면 미디어나 지도처럼 콘텐츠가 키보드 뒤까지 이어져야 하는 화면에서만 끕니다. Web에는 이 파라미터가 없습니다.

<a id="dont"></a>

### Flutter의 floating 헤더 아래에는 본문 여백을 둡니다

Flutter에서 `floatingHeader: true`인 헤더는 레이아웃 공간을 차지하지 않고 본문 위에 겹칩니다. `Scaffold`가 본문에 여백을 더하지 않으므로, 본문 쪽에서 헤더 높이만큼 비웁니다. `floatingFooter`도 본문 아래쪽을 같은 방식으로 가립니다. Web의 floating 헤더는 자기 자리를 차지하므로(`position: sticky`) 같은 여백을 더하면 빈틈이 생깁니다.

<Split>

<Code language="dart" title="이렇게 하세요 (Flutter)">
Scaffold(
  floatingHeader: true,
  headers: [AppBar(title: const Text('대시보드'))],
  child: ListView(
    // 위쪽 안전 영역과 헤더 높이(표준 AppBar)만큼 비웁니다.
    padding: EdgeInsets.only(
      top: MediaQuery.paddingOf(context).top + CoreSize.size64,
    ),
    children: items,
  ),
)
</Code>

<Code language="dart" title="이렇게 하지 마세요 (Flutter)">
// 겹친 헤더가 목록의 첫 부분을 가립니다.
Scaffold(
  floatingHeader: true,
  headers: [AppBar(title: const Text('대시보드'))],
  child: ListView(padding: EdgeInsets.zero, children: items),
)
</Code>

</Split>

`AppBar` 높이는 variant · 스타일 · 테마에 따라 달라지므로 쓰는 헤더에 맞춰 값을 정합니다.

## 배치

### 레이아웃

| 모드 | Flutter | Jaspr Web |
| --- | --- | --- |
| 고정 (기본) | 헤더와 푸터가 레이아웃 공간을 차지하고 본문은 남은 자리를 씁니다. | 같습니다. |
| floating (`floatingHeader` · `floatingFooter`) | 본문 위에 겹쳐 놓고 레이아웃 공간을 차지하지 않습니다. 헤더는 본문과 사이드바의 위쪽을 덮습니다. | `position: sticky`라 자기 자리를 차지합니다. 스크롤할 때 스크롤 상자의 위나 아래에 붙고 본문이 그 밑으로 지나갑니다. |

- `headers`와 `footers`는 각각 목록 순서대로 위에서 아래로 쌓입니다. floating 설정은 그 섹션 전체에 적용됩니다.
- **떠 있는 내비게이션 바**: `floatingFooter: true`이고 `footers`가 `NavigationBar` 하나뿐이면 푸터 구획은 자기 배경을 칠하지 않고 바만 그립니다. 바가 자기 면을 그리므로, 리퀴드 글래스의 캡슐 바는 띠 위가 아니라 본문 위에 뜹니다(Web은 본문이 바 밑으로 스크롤될 때). 이 경우 `footerBackgroundColor`는 쓰이지 않습니다.

### 사이드바

<Preview demo="scaffold/sidebar" />

`sidebar`를 정하면 본문과 가로로 나란히 놓습니다. 헤더와 푸터는 전체 폭을 쓰고, 사이드바는 그 사이에서 읽기 방향의 시작 쪽에 놓입니다.

- `Scaffold`는 사이드바의 폭을 정하지 않습니다. 사이드바에 넣는 위젯이 자기 폭을 가져야 합니다. Flutter의 `sidebar`는 폭 제한이 없는 자리에 놓이므로, 폭을 정하지 않은 세로 `ListView` 같은 위젯을 그대로 넣으면 레이아웃 오류가 납니다.
- 화면 폭에 따라 사이드바를 접거나 숨기지 않습니다. 필요하면 앱에서 `sidebar`에 넘기는 값을 바꿉니다.

### 플로팅 액션 버튼

`floatingActionButtonLocation`(`CoreScaffoldFabLocation`)이 가로 자리를 정합니다. 세 값 모두 아래쪽입니다.

| 값 | 가로 자리 |
| --- | --- |
| `endFloat` (기본) | 오른쪽 |
| `centerFloat` | 가운데 |
| `startFloat` | 왼쪽 |

- 왼쪽과 오른쪽은 화면의 실제 방향입니다. 오른쪽에서 왼쪽으로 쓰는 로케일에서도 바뀌지 않습니다.
- 둘레 여백은 `fabPadding`이고 기본값은 네 방향 모두 `CoreSpace.space16`입니다. Web은 아래 값과 놓인 쪽의 값만 쓰고, `centerFloat`에서는 아래 값만 씁니다.
- FAB은 `footers`까지 포함한 `Scaffold` 전체의 아래쪽을 기준으로 놓이므로 푸터에 겹칠 수 있습니다. `Scaffold`는 푸터 높이를 재지 않습니다. 겹치지 않게 하려면 `fabPadding`의 아래 값을 푸터 높이보다 크게 둡니다. 정한 `fabPadding`은 기본값 전체를 대신하므로 필요한 방향을 모두 적습니다.

```dart
Scaffold(
  scaffoldStyle: const CoreScaffoldStyle(
    // 아래 값은 푸터 높이에 여백을 더한 값입니다.
    fabPadding: CoreEdgeInsets.only(
      left: CoreSpace.space16,
      right: CoreSpace.space16,
      bottom: CoreSpace.space80,
    ),
  ),
  footers: [footerBar],
  floatingActionButton: Fab(
    trigger: const Icon(LucideIcons.plus),
    onPressed: handleCreate,
  ),
  child: content,
)
```

### 높이와 스크롤

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 높이 | 화면 전체 · `SizedBox` · `Expanded`처럼 높이가 정해진 부모가 필요합니다. 높이 제한이 없는 자리(세로 스크롤 안)에서는 레이아웃 오류가 납니다. | 폭은 부모를 채우고 높이는 부모 높이를 최솟값으로 씁니다(`min-height: 100%`). 화면을 채우려면 부모에 높이를 줍니다. |
| 본문 크기 | `child`가 남은 폭과 높이를 꼭 채웁니다. | `child`가 남은 높이를 채우려면 `flex: 1`(`flex-1` 클래스)을 줍니다. |
| 스크롤 | 본문은 스스로 스크롤하지 않습니다. `child` 안에 스크롤 위젯을 둡니다. | 내용이 길면 `Scaffold`가 늘어나고 바깥 상자나 페이지가 스크롤합니다. 고정 모드의 헤더와 푸터도 함께 움직입니다. |

### 안전 영역

- Flutter의 헤더 섹션은 floating 여부와 상관없이 위쪽 안전 영역(상태 표시줄 · 노치)만큼 내려 놓입니다. 헤더 구획을 칠할 때는 그 띠도 헤더 배경으로 칠합니다. 바깥의 `SafeArea`가 이미 처리한 값은 두 번 더하지 않습니다.
- 헤더 구획을 칠하지 않는 경우(`floatingHeader: true`에 `AppBar` 하나, 그리고 liquid glass의 clear 헤더)에는 왼쪽 · 오른쪽 안전 영역도 비웁니다.
- Flutter의 `Scaffold`는 푸터와 FAB의 아래, 본문과 로딩 막대의 위아래에 안전 영역을 더하지 않습니다. 화면 아래 행동 바에는 아래 안전 영역을 스스로 처리하는 [BottomActionBar](/components/bottom-action-bar)를 쓸 수 있습니다.
- 본문의 `MediaQuery`에는 위쪽 안전 영역 값이 그대로 남습니다. 헤더가 있는 화면의 본문에 `SafeArea`를 쓸 때는 `top: false`로 둡니다.
- Web의 `Scaffold`는 [AppBar 동작 옆 배치](#adaptive-appbar-actions)를 켠 경우 말고는 안전 영역을 읽지 않습니다.

### 키보드(IME) 인셋 회피 — `resizeToAvoidBottomInset` (Flutter 전용)

- `true`면 헤더 · 본문 · 푸터(floating 섹션 포함)와 로딩 막대 · FAB 전체의 아래에 `MediaQuery.viewInsets.bottom`만큼 여백을 둡니다. 채팅 입력바나 폼처럼 아래에 붙인 콘텐츠가 소프트 키보드와 IME 액세서리 줄(물리 키보드의 자동완성 도구 막대 등) 위로 올라옵니다.
- 사용한 인셋은 자식의 `MediaQuery`에서 지우므로, 안에 둔 다른 `Scaffold`가 한 번 더 적용하지 않습니다.
- 기본값은 `true`이고 Material `Scaffold.resizeToAvoidBottomInset`의 기본값과 같습니다.
- 콘텐츠가 키보드 뒤로 이어져야 하는 화면(전면 미디어 · 지도)에서는 `false`로 둡니다.
- 키보드가 뜨면 본문 높이가 줄어듭니다. 스크롤할 수 없는 고정 높이 본문은 `BOTTOM OVERFLOWED`를 낼 수 있으므로 본문을 스크롤할 수 있게 만듭니다.
- **Web에는 이 파라미터가 없습니다.** 모바일 웹의 키보드 동작은 브라우저가 정하고, `Scaffold` 하나에서 바꾸는 설정은 없습니다. 이를 지원하는 브라우저에서는 앱 진입 HTML의 viewport meta에 `interactive-widget=resizes-content`를 지정해 문서 단위로 조정합니다.

<a id="adaptive-appbar-actions"></a>

## AppBar 동작 옆 배치

화면 옆에 시스템 컨트롤이 차지하는 안전 영역이 있는 기기에서는, `Scaffold`가 `AppBar`의 동작을 그 자리에 세로로 놓을 수 있습니다. `adaptiveAppBarActions: true`로 켜고 `AppBar`를 `headers`에 직접 넣습니다. 본문의 옆 여백과 세로 줄의 자리는 `Scaffold`가 정하므로 앱에서 같은 자리를 한 번 더 비우지 않습니다. 기본값은 `false`라 켜지 않은 화면은 그대로입니다.

```dart
Scaffold(
  adaptiveAppBarActions: true,
  headers: [
    AppBar(
      title: const Text('받은 편지함'),
      leading: [backButton],
      trailing: [
        shareButton,
        BarAction(
          axisBehavior: CoreBarActionAxisBehavior.horizontalOnly,
          child: editButton,
        ),
      ],
    ),
  ],
  child: content,
)
```

동작이 옆으로 옮겨 가려면 다음이 모두 맞아야 합니다.

| 조건 | 내용 |
| --- | --- |
| 직접 넣은 `AppBar` | `headers` 목록의 항목 자체가 `AppBar`여야 하며 첫 번째 것만 씁니다. `Padding` 같은 위젯으로 감싸면 찾지 못합니다. |
| 옆 컨트롤 자리 | 위쪽 안전 영역이 0이고, 왼쪽과 오른쪽 가운데 한쪽만 0보다 커야 합니다. 그 폭이 세로 줄 폭(48에 Flutter는 테마의 크기 배율 `scaling`을, Web은 글자 배율 `textScaling`을 곱한 값)과 같은 쪽 `appBarRailPadding`(기본 24)의 합 이상이어야 합니다. 기본값에서는 72 이상입니다. 좌우가 대칭인 가로 화면이나 위쪽에 노치가 있는 화면은 가로 바를 그대로 씁니다. |
| 높이 | Flutter는 `Scaffold`에 주어진 높이, Web은 브라우저에서 보이는 영역의 높이를 봅니다. 이 높이가 `appBarRailPadding`의 위(기본 160)와 아래(기본 24), 아래 안전 영역, 세로 줄 폭을 더한 값 이상이어야 합니다. Flutter는 `resizeToAvoidBottomInset`이 `true`면 키보드 높이도 더합니다. 모자라면 동작은 가로 바에 남습니다. |

- `leading`과 `trailing`은 따로 묶습니다. 옮길 동작이 있는 목록마다 세로 [ToolbarGroup](/components/toolbar-group)이 하나씩 생깁니다. 세로 줄이 넘치면 그 안에서 스크롤합니다.
- 제목과 `BarAction(axisBehavior: CoreBarActionAxisBehavior.horizontalOnly)`로 표시한 동작(텍스트 버튼 등)은 가로 바에 남습니다. 표시하지 않은 동작은 옮겨 갑니다.
- 기능이 켜져 있으면 Flutter는 동작을 옮기지 않을 때도 첫 `AppBar`의 `actionsAxis`를 정합니다(옮기지 않으면 가로). Web은 옆 컨트롤 자리가 있을 때만 정하고, 없으면 넘긴 값을 그대로 둡니다.
- 세로 줄은 안전 영역이 있는 실제 방향에 놓이고, 오른쪽에서 왼쪽으로 쓰는 화면에서도 뒤집히지 않습니다.
- 안전 영역 값은 `appBarControlInsets`를 비우면 Flutter는 `NavigationPanePadding`이 `viewPadding`을 주면 그 값에서, 아니면 `MediaQuery.viewPadding`에서, Web은 브라우저의 CSS `safe-area-inset-*`에서 읽습니다. Web은 화면에 붙은 뒤와 창 크기가 바뀔 때 읽으므로, 값을 직접 주지 않은 서버 렌더 결과는 가로 바입니다. `appBarControlInsets`는 장치 미리보기나 서버 렌더처럼 값을 직접 정해야 할 때 씁니다.
- 캡슐 모양은 `AppBar`의 글래스 캡슐 스타일이 있으면 그 값을, 없으면 `CoreScaffoldStyle.appBarRailPopupStyle`을, 그것도 없으면 `CoreScaffoldStyle.defaultAppBarRailPopupStyle`을 씁니다.
- Flutter에서는 `NavigationPanePadding`(`viewPadding`을 준 것) 안의 `Scaffold`는 `adaptiveAppBarActions`를 비워 두면 켜집니다. `false`를 적으면 꺼집니다.
- Flutter에서는 이 기능이 켜져 있고 `AppBar`가 있으면, 옆 컨트롤 자리가 없어도 `MediaQuery.padding`의 좌우 값만큼 화면 전체가 안으로 들어옵니다. Web은 자리가 없으면 레이아웃을 바꾸지 않습니다.

글래스, 텍스트 동작, 미리보기 값(`appBarControlInsets`), 실제 가장자리에서의 간격(`appBarRailPadding`)은 [AppBar](/components/app-bar) 페이지도 함께 보세요.

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

`Scaffold`의 겉모습과 크기는 `scaffoldStyle`(`CoreScaffoldStyle`) 하나로 바꿉니다. 구획의 배경, 헤더 아래 경계선, FAB 둘레 여백, 옆 세로 줄이 여기에 속합니다. 푸터에는 경계선 필드가 없습니다. 선이 필요하면 `footers`의 첫 항목으로 [Divider](/components/divider)를 넣습니다.

| 필드 | 비웠을 때 |
| --- | --- |
| `headerBorderColor` | `CoreColors.outlineVariant` (없는 테마는 `outline`) |
| `headerBorderWidth` | `CoreStrokeWidth.stroke1` |
| `fabPadding` | `CoreEdgeInsets.all(CoreSpace.space16)` |
| `appBarRailPadding` | 왼쪽 24 · 위 160 · 오른쪽 24 · 아래 24 |
| `appBarRailPopupStyle` | `CoreScaffoldStyle.defaultAppBarRailPopupStyle` (안쪽 여백 가로 2 · 세로 4) |

배경 세 필드의 기본값은 API의 variant 표에 있습니다. 선을 없앨 때는 `headerBorderColor: CoreColor.transparent`를 씁니다.

<Split>

<Code language="dart" title="Scaffold 하나만 바꾸기">
Scaffold(
  scaffoldStyle: const CoreScaffoldStyle(
    backgroundColor: CoreColor.token(CoreColors.surfaceContainer),
    headerBorderColor: CoreColor.transparent,
  ),
  headers: [appBar],
  child: content,
)
</Code>

<Code language="dart" title="앱 전체 기본값 바꾸기">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: CoreComponentTheme(
    scaffold: CoreScaffoldTheme(
      style: CoreScaffoldStyle(
        fabPadding: CoreEdgeInsets.all(CoreSpace.space24),
      ),
    ),
  ),
)
</Code>

</Split>

### 값이 정해지는 순서

뒤로 갈수록 우선합니다.

```text
CoreScaffoldStyle 의 기본값 (variant 별 기본값 포함)
  → CoreComponentTheme.scaffold.style
  → CoreComponentTheme.scaffold.variantStyles[variant]
  → scaffoldStyle
```

### 헤더와 푸터의 배경

`AppBar`는 자기 배경을 칠합니다(기본 `surface`, `dense`는 `surfaceContainerLow`). 그래서 불투명한 `AppBar`가 놓인 곳에서는 `headerBackgroundColor`와 `footerBackgroundColor`가 가려집니다. 그 자리의 색은 `AppBar`의 배경을 바꾸거나 투명하게 해서 정합니다. Flutter에서 헤더 구획을 칠할 때 위쪽 안전 영역 띠에는 `headerBackgroundColor`가 보입니다.

### 헤더 구획을 칠하지 않는 경우

| 구성 | 결과 |
| --- | --- |
| Flutter에서 `floatingHeader: true`이고 `headers`가 `AppBar` 하나 | 헤더 구획의 배경 · 경계선 · 서페이스 재질을 그리지 않고 위쪽과 왼쪽 · 오른쪽 안전 영역을 비웁니다(구획을 칠하는 헤더는 위쪽만 비웁니다). `headerBackgroundColor` · `headerBorderColor` · `headerBorderWidth`가 쓰이지 않습니다. Web은 이 구성만으로는 구획을 지우지 않습니다. |
| 리퀴드 글래스에서 `floatingHeader: true`이고 `headerBackgroundColor`를 정하지 않음 | 두 플랫폼 모두 헤더 구획이 투명하고 경계선이 없습니다. |

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

이미 만든 `Scaffold`에 `withStyle`로 스타일을 덧붙일 수 있습니다. 생성자의 `scaffoldStyle`과 같게 동작하고, 겹치는 필드는 뒤에 붙인 값이 이깁니다. `.surfaceContainer`처럼 Core 색 토큰과 이름이 같은 getter는 `withStyle`을 짧게 적는 방법이라 `withStyle` 뒤에 이어 붙일 수 있습니다.

`Scaffold`의 getter는 모두 본문 바탕인 `backgroundColor`를 바꿉니다. `primary` · `secondary` · `tertiary` · `surface` · `surfaceContainer` · `error` · `success` · `warning` · `info` · `outline` · `transparent`가 있고, 다른 색은 `.backgroundColor(color)`로 넣습니다. `.outline`은 테두리를 그리지 않고 바탕을 `outline` 색으로 칠합니다. Flutter와 Web이 같습니다.

<Preview demo="scaffold/chain" />

그림은 아래 코드의 `Scaffold`를 높이를 정한 상자에 그린 것입니다. 코드의 2px 헤더 경계선은 Web에서만 보이고, Flutter에서는 불투명한 `AppBar`에 가려집니다. 이 코드는 `AppBar` 디바이더를 켠 채라 Web에서 선이 두 겹입니다. 실제 화면에서는 [선을 하나만](#헤더-아래-선은-하나만-둡니다) 둡니다.

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class ScaffoldChainExample extends StatelessWidget {
  const ScaffoldChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
          headers: [
            AppBar(
              title: const Text('대시보드').titleMedium,
              trailing: const [Icon(LucideIcons.settings)],
            ),
          ],
          footers: [
            AppBar(
              title: const Text('준비됨').bodySmall.onSurfaceVariant,
            ),
          ],
          child: const Center(child: Text('본문 영역')),
        )
        .withStyle(
          const CoreScaffoldStyle(
            headerBorderColor: CoreColor.token(CoreColors.outline),
            headerBorderWidth: CoreStrokeWidth.stroke2,
          ),
        )
        .surfaceContainer;
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class ScaffoldChainExample extends StatelessComponent {
  const ScaffoldChainExample({super.key});

  @override
  Component build(BuildContext context) {
    // Fixed-height frame (matches the Flutter preview canvas height)
    // so the scaffold's `min-h-full` has a definite parent to fill —
    // the Flutter twin fills its canvas constraints the same way.
    return div(
      [
        Scaffold(
              headers: [
                AppBar(
                  title: const Text('대시보드').titleMedium,
                  trailing: const [Icon(LucideIcons.settings)],
                ),
              ],
              footers: [
                AppBar(
                  title: const Text('준비됨').bodySmall.onSurfaceVariant,
                ),
              ],
              // `flex-1` fills the scaffold's body column (Flutter
              // `Center` fills the available body the same way).
              child: div(
                [const Text('본문 영역')],
                classes: 'flex items-center justify-center flex-1',
              ),
            )
            .withStyle(
              const CoreScaffoldStyle(
                headerBorderColor: CoreColor.token(CoreColors.outline),
                headerBorderWidth: CoreStrokeWidth.stroke2,
              ),
            )
            .surfaceContainer,
      ],
      classes: 'w-full',
      styles: Styles(raw: const {'height': '${400 / 16}rem'}),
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

`Scaffold`가 직접 접근성 정보를 붙이는 곳은 루트와 본문입니다. 나머지 자리의 역할은 그 안에 넣는 위젯이 정합니다.

| 부분 | Flutter | Jaspr Web |
| --- | --- | --- |
| 루트 | 이름이 있는 컨테이너 시맨틱 노드입니다. 역할은 없습니다. | `role="group"`과 `aria-label` |
| 본문 | `main` 역할(`SemanticsRole.main`)과 이름 | `role="main"`과 `aria-label` |
| `headers` · `footers` 구획과 `AppBar` 루트 | 역할이 없습니다. | 역할이 없습니다. |
| `sidebar` 자리 | `Scaffold`가 붙이는 역할이 없습니다. | `Scaffold`가 붙이는 역할이 없습니다. |
| 로딩 막대 | 진행 값을 백분율 문자열로 담은 `Semantics(value:)`입니다. 무한 모드의 값은 로딩 중이라는 문구입니다. | `role="progressbar"`와 `aria-valuemin` · `aria-valuemax` · `aria-valuenow`. 무한 모드에는 `aria-valuenow`가 없습니다. |
| 옆 세로 줄 (`adaptiveAppBarActions`) | 이름이 있는 그룹 | `role="group"`과 `aria-label` |

#### main 랜드마크의 자리

- `main` 랜드마크는 루트가 아니라 본문에 붙습니다. 스크린 리더 사용자가 헤더와 내비게이션을 건너뛰려고 이동하는 지점이기 때문입니다.
- `sidebar`가 있으면 사이드바를 포함한 줄이 아니라 안쪽의 본문 칸에 붙습니다.
- `Scaffold` 안에 `Scaffold`를 두면 바깥 것만 붙입니다. 바깥 틀이 본문 영역이 아니면 바깥에 `mainLandmark: false`를 주어 안쪽 `Scaffold`가 붙이게 합니다.
- 서로 감싸지 않고 나란히 놓인 `Scaffold`는 각각 붙입니다. 하나만 남기려면 나머지에 `mainLandmark: false`를 줍니다.

### 키보드

`Scaffold`가 처리하는 키는 없습니다. Flutter에는 단축키나 키 처리 코드가 없고 Web에는 `keydown` 처리가 없습니다. `Scaffold` 자신은 `Tab` 정지점이 아니며, `Tab`은 헤더 · 사이드바 · 본문 · 푸터 · FAB 안의 위젯이 만든 정지점을 오갑니다.

### 스크린 리더

- **루트 이름**은 로케일의 `scaffoldLabel`입니다(영어 `Scaffold`, 한국어 `스캐폴드`). 두 플랫폼이 같은 이름의 문구를 씁니다.
- **본문 이름**은 로케일의 `mainLabel`입니다(영어 `Main content`, 한국어 `본문`).
- **헤더 · 푸터 · 사이드바 · FAB의 이름**은 그 안의 위젯이 맡습니다. `Scaffold`는 이름을 더하지 않습니다. 아이콘만 있는 FAB에 이름을 붙이는 방법은 [Fab](/components/fab#이름-붙이기) 페이지에 있습니다.
- **옆 세로 줄의 그룹 이름**은 로케일의 내비게이션 문구(`navigationLabel`, 한국어 `탐색`)이고, 그룹이 둘이면 이름이 같습니다.
- **로딩 상태를 따로 알리지 않습니다.** `loadingProgress`가 바뀌어도 알림이 없습니다. Flutter의 막대에는 live region이 없고 Web의 막대에는 `aria-live`도 `role="status"`도 없습니다. 진행률은 사용자가 막대로 이동해야 읽힙니다.

### 포커스 관리

- **진입**: 오버레이가 아니므로 `Scaffold`가 포커스를 옮기지 않습니다.
- **이탈**: 해당 없습니다.
- **트랩**: 없습니다.
- **건너뛰기**: skip link가 없습니다. 랜드마크로 이동하는 스크린 리더 사용자는 본문의 `main`으로 헤더를 건너뛸 수 있지만, 키보드만 쓰는 사용자는 헤더의 정지점을 차례로 지나야 합니다.
- **Web의 순서**: FAB은 DOM에서 푸터 뒤에 있습니다. `adaptiveAppBarActions`의 옆 세로 줄은 `Scaffold` 내용 전체의 뒤에 있어, 화면에서는 옆 위쪽에 보이는 동작(뒤로 가기 등)에 `Tab`이 본문 · 푸터 · FAB 다음에 닿습니다.

### 알려진 제약

- **루트의 역할과 이름을 바꿀 수 없습니다.** Web은 `attributes`에 `role`이나 `aria-label`을 넘겨도 컴포넌트의 값이 남습니다. Flutter에는 이름을 받는 파라미터가 없습니다. 한 화면의 여러 `Scaffold`는 같은 이름으로 안내됩니다.
- **헤더와 푸터는 랜드마크가 아닙니다.** `Scaffold`는 `banner`나 `contentinfo` 역할을 붙이지 않습니다. Web은 `AppBar(attributes: {'role': 'banner'})`처럼 직접 붙일 수 있습니다. Flutter `AppBar`에는 `attributes`나 접근성 정보를 받는 파라미터가 없어 `Semantics`로 감싸야 합니다. 이때 `headers` 항목 자체를 감싸면 `Scaffold`가 `AppBar`로 알아보지 못해 `adaptiveAppBarActions`와 [floating `AppBar` 하나의 처리](#헤더-구획을-칠하지-않는-경우)가 적용되지 않습니다.
- **`sidebar` 자리에는 `navigation` 랜드마크가 붙지 않습니다.** 사이드바가 내비게이션이면 [Sidebar](/components/sidebar)에 `semanticLabel`을 주거나, `Frame(a11y: CoreFrameA11y(role: CoreSemanticRole.navigation, label: '주 메뉴'), child: sidebarContent)`처럼 안쪽 위젯에 붙입니다.
- **로딩의 시작과 끝이 읽히지 않고 막대에 이름이 없습니다.** `Scaffold`는 막대에 진행 값만 넘깁니다. 진행 상태를 알려야 하는 화면에서는 이 막대에만 의존하지 말고 변화를 알리는 표면([Toast](/components/toast), `semanticLabel`을 준 [Status](/components/status) 등)을 함께 씁니다.
- **floating 섹션은 트리 순서가 플랫폼마다 다릅니다.** Flutter는 floating 섹션을 세로 배치에서 빼내 본문 위에 겹치는 층(`Stacks`)으로 본문 뒤에 두고, Web은 DOM의 원래 자리에 둔 채 `position: sticky`만 적용합니다. 읽기 순서와 포커스 순서가 중요한 화면은 고정 모드(기본값)를 쓰고 두 플랫폼에서 확인합니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

클래스 이름은 두 플랫폼 모두 `Scaffold` · `AppBar`입니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 루트 | `ColoredBox`와 `Column`. floating 섹션 · 로딩 막대 · FAB은 `Stacks`로 겹칩니다. | `<div>`(세로 flex, `position: relative`) |
| 높이 | 높이가 정해진 부모가 필요합니다. | 부모 높이를 최솟값으로 쓰고 내용이 길면 늘어납니다. |
| floating 헤더 · 푸터 | `Stacks` + `Position` 겹침. 공간을 차지하지 않습니다. | `position: sticky`. 공간을 차지합니다. |
| floating 헤더가 `AppBar` 하나 | 헤더 구획을 칠하지 않습니다. | 헤더 구획의 배경과 경계선을 그립니다(리퀴드 글래스의 투명 처리는 제외). |
| 헤더 경계선 | 헤더 항목 뒤에 칠해 불투명한 `AppBar`가 가립니다. | 항목 아래에 따로 그립니다. |
| FAB 위치 | `Align` + `Padding` | `position: absolute`. 브라우저 화면이 아니라 `Scaffold` 상자의 아래쪽이라, 상자가 늘어나면 함께 내려갑니다. |
| FAB과 floating 푸터가 겹칠 때 | FAB이 위에 그려집니다. | 푸터가 FAB 위에 그려져 FAB을 가립니다. |
| 로딩 막대 | 위쪽에 겹치며 floating 헤더보다 위에 그립니다. 위쪽 안전 영역만큼 내리지 않습니다. | 상자 위쪽에 겹쳐, 상자가 스크롤되면 함께 올라갑니다. floating 헤더가 있으면 헤더 뒤에 그려져 가려집니다. |
| 위쪽 안전 영역 | 헤더 섹션이 비웁니다. | 비우지 않습니다. |
| 키보드(IME) 회피 | `resizeToAvoidBottomInset` (기본 `true`) | 파라미터가 없고 브라우저가 정합니다. |
| `adaptiveAppBarActions` | 타입이 `bool?`입니다. `NavigationPanePadding` 안에서는 비워 두면 켜집니다. | 타입이 `bool`입니다. 브라우저의 `safe-area-inset-*`를 읽습니다. |

Web에서 floating 모드를 쓰는 화면은 로딩 막대가 헤더에, FAB이 푸터에 가려지지 않는지 확인합니다. 로딩 막대가 보여야 하면 헤더를 고정 모드(기본값)로 둡니다. FAB은 `fabPadding`의 아래 값을 키워 푸터에서 비켜 놓습니다.

<a id="props-parameters"></a>

## API

`W`는 Flutter의 `Widget`, Web의 `Component`입니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `W` | 필수 | 본문 콘텐츠 |
| `headers` | `List<W>` | `[]` | 본문 위에 쌓는 헤더 섹션 |
| `footers` | `List<W>` | `[]` | 본문 아래에 쌓는 푸터 섹션 |
| `sidebar` | `W?` | `null` | 본문 옆의 사이드바 |
| `floatingActionButton` | `W?` | `null` | 화면 위에 떠 있는 행동 버튼 |
| `floatingActionButtonLocation` | `CoreScaffoldFabLocation` | `endFloat` | FAB의 가로 자리: `endFloat` · `centerFloat` · `startFloat` |
| `floatingHeader` | `bool` | `false` | 헤더를 floating 모드로 둡니다. 공간을 차지하는 방식은 [레이아웃](#레이아웃)을 보세요. |
| `floatingFooter` | `bool` | `false` | 푸터를 floating 모드로 둡니다. |
| `loadingProgress` | `double?` | `null` | 로딩 진행 값 (`0.0`–`1.0`) |
| `loadingProgressIndeterminate` | `bool` | `false` | 무한 로딩 모드 |
| `adaptiveAppBarActions` | Flutter `bool?` · Web `bool` | `false` (Flutter에서 비우면 [예외](#adaptive-appbar-actions)가 있습니다) | 첫 `AppBar`의 옮길 수 있는 동작을 옆 컨트롤 자리에 놓습니다. |
| `appBarControlInsets` | `CoreEdgeInsets?` | `null` | 옆 컨트롤 자리를 판단할 안전 영역 값. 비우면 플랫폼에서 읽습니다. |
| `mainLandmark` | `bool` | `true` | 가장 바깥 `Scaffold`의 본문에 `main` 랜드마크를 붙일 수 있게 합니다. |
| `resizeToAvoidBottomInset` | `bool` (Flutter 전용) | `true` | 온스크린 키보드(IME)가 뜨면 그 높이만큼 콘텐츠를 줄입니다. |
| `variant` | `CoreScaffoldVariant` | `standard` | 시각 변형. 값은 `standard` 하나입니다. |
| `scaffoldStyle` | `CoreScaffoldStyle?` | `null` | 겉모습 · 크기를 바꾸는 값 묶음 |

Web 생성자는 `id` · `classes` · `css` · `attributes` · `eventHandlers`도 받습니다. 두 플랫폼 모두 `copyWith`와 `withStyle(CoreScaffoldStyle patch)`로 값을 바꾼 사본을 만듭니다.

### AppBar

`headers` · `footers`에 넣는 `AppBar`는 자기 겉모습(`appBarStyle`)과 variant를 가진 별도 컴포넌트입니다. 파라미터 표와 스타일 필드는 **[AppBar](/components/app-bar)** 페이지를 보세요.

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreScaffoldStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `backgroundColor` | `CoreColor?` | Background colour of the scaffold body surface. |
| `headerBackgroundColor` | `CoreColor?` | Background colour of the header section. |
| `footerBackgroundColor` | `CoreColor?` | Background colour of the footer section. |
| `headerBorderColor` | `CoreColor?` | Colour of the header's bottom border. |
| `headerBorderWidth` | `double?` | Thickness of the header's bottom border (logical px). |
| `fabPadding` | `CoreEdgeInsets?` | Padding around a floating action button. |
| `appBarRailPadding` | `CoreEdgeInsets?` | Physical insets around the adaptive app-bar rail, including clearance below system status controls. Bottom is added to the system bottom inset. |
| `appBarRailPopupStyle` | `CorePopupStyle?` | Surface and appearance of action capsules in the adaptive vertical rail. A glass AppBar's authored capsule style takes precedence. |

### `CoreScaffoldStyle` 변형별 기본값 (`CoreScaffoldVariantStyle`)

| 필드 | `standard` |
|------|------|
| `backgroundColor` | surface |
| `headerBackgroundColor` | surface |
| `footerBackgroundColor` | surface |

<!-- STYLE_TABLE:END -->

<Note>

표의 필드 가운데 일부는 구성에 따라 보이지 않습니다. 헤더 배경과 경계선은 [헤더 구획을 칠하지 않는 경우](#헤더-구획을-칠하지-않는-경우)에 쓰이지 않고, Flutter에서는 불투명한 헤더 항목이 경계선을 가립니다. `footerBackgroundColor`는 floating 푸터가 `NavigationBar` 하나일 때 쓰이지 않습니다. `appBarRailPopupStyle`은 `AppBar`에 글래스 캡슐 스타일이 있으면 그 값에 밀립니다.

</Note>

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="scaffold/related-navigation-bar" title="NavigationBar">

주요 섹션을 오가는 내비게이션을 담습니다. [NavigationBar 문서](/components/navigation-bar)

</Card>
<Card demo="scaffold/related-card" title="Card">

화면 일부의 콘텐츠 상자입니다. [Card 문서](/components/card)

</Card>
<Card demo="scaffold/related-bottom-action-bar" title="BottomActionBar">

`footers`에 넘기는 화면 아래의 행동 바입니다. 주 행동 · 보조 행동과 아래 안전 영역을 맡습니다. [BottomActionBar 문서](/components/bottom-action-bar)

</Card>
</Cards>

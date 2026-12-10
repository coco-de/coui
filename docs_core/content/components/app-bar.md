---
title: AppBar
description: 화면 위(또는 아래)에 두는 막대입니다. 앞쪽 동작, 제목 또는 직접 만든 가운데 내용, 끝쪽 동작을 놓습니다.
category: layout
platforms: [flutter, web]
related: [scaffold, navigation-bar, toolbar-group]
tags: [app-bar, header, toolbar, layout]
template: v2
source: layout/app_bar
---

# AppBar

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

변형, 가운데 제목, 아래 선, 그림자를 바꿔 보세요. `prominent`는 뒤로 가기 없이 쓰는 모양이라 앞쪽 동작을 비우고 끝에 글자 동작을 둡니다.

<Playground component="app-bar" />

## 구조

부분 이름은 위젯 슬롯 이름과 같습니다. 모든 슬롯은 선택입니다.

<Anatomy demo="app-bar/anatomy">
<AnatomyItem part="container" name="Container">

바의 면. 기본(`standard`)은 높이 64, 좌우 여백 8입니다. 아래 선은 기본으로 꺼져 있고, 켜면 `outlineSubtle` 선 1을 긋습니다.

</AnatomyItem>
<AnatomyItem select="[data-coui-app-bar-leading]" side="top" name="leading">

앞쪽 동작 묶음. 보통 뒤로 가기나 메뉴 버튼 하나를 둡니다. 묶음 안의 간격은 `actionSpacing`(4)입니다. 묶음에 그냥 넣은 `Icon`은 바가 정한 크기 24로 그립니다(`iconStyle`). Button 안의 아이콘은 Button 의 크기를 따릅니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=title]" name="title">

제목. 변형이 정한 글자 스타일을 물려받습니다(`standard`는 `titleMedium` 18 · 600). `header`와 `subtitle`을 주면 제목 위아래에 쌓입니다.

</AnatomyItem>
<AnatomyItem select="[data-coui-app-bar-trailing]" side="right" name="trailing">

끝쪽 동작 묶음.

</AnatomyItem>
</Anatomy>

<a id="변형-variants"></a>

## Variant

`variant`는 바의 높이와 제목 모양을 정합니다. 기본은 `standard`입니다.

<a id="standard-기본"></a>

<VariantRow name="standard" component="app-bar" props="variant=standard;divider">

높이 64의 한 줄입니다. 제목은 `titleMedium`입니다.

</VariantRow>

<a id="compact"></a>

<VariantRow name="compact" component="app-bar" props="variant=compact;divider">

높이 56입니다. 제목은 `titleSmall`이고 좌우 여백이 16입니다. 모바일 화면이나 옆에서 여는 패널의 머리에 씁니다.

</VariantRow>

<a id="medium"></a>

<VariantRow name="medium" component="app-bar" props="variant=medium;divider">

높이 112의 두 줄입니다. 위 48 줄에 앞쪽 · 끝쪽 동작을 놓고, 그 아래에 `titleMedium`(18 · 600) 제목을 놓습니다. Web은 제목을 남은 자리의 아래에 붙이고, Flutter는 남은 자리의 세로 가운데에 놓습니다. 제목 여백은 좌우 16 · 아래 12입니다.

</VariantRow>

<a id="dense"></a>

<VariantRow name="dense" component="app-bar" props="variant=dense;divider">

높이 48입니다. 데스크톱의 창 제목 줄이나 도구 줄에 씁니다. 높이 32 버튼의 위아래에 8씩 두는 높이라, 버튼은 `sm`으로 넣습니다. 채움은 `surfaceContainerLow`, 좌우 여백 16, 묶음 사이 14, 동작 사이 8이고, 제목은 `labelLarge`를 굵게(14 · 600) 쓰며 제목 여백이 없습니다.

</VariantRow>

<a id="prominent"></a>

<VariantRow name="prominent" component="app-bar" props="variant=prominent;divider">

높이 56의 한 줄에 큰 제목(`headlineSmall` · 600)을 앞쪽에 둡니다. 굵기는 바의 다른 제목처럼 600 에서 멈춥니다. 제목 크기는 기본 설정에서 화면 폭 1024 이상이면 24, 768 이상이면 20, 그보다 좁으면 16입니다([화면 폭에 따른 단계](/guides/typography#화면-폭에-따른-단계)). 탭의 첫 화면처럼 뒤로 가기가 없는 화면에 씁니다. 좌우 여백 4에 제목 여백 16이 더해져 제목은 가장자리에서 20 안쪽에서 시작합니다. 끝에 `ghost` 글자 버튼을 두면 버튼의 안쪽 여백 16과 합쳐 글자도 20 안쪽에서 끝납니다. 스크롤하면 접히는 제목은 없습니다.

</VariantRow>

<a id="가운데-제목-좌우-행동의-폭이-다를-때"></a>

## 가운데 제목

`centerTitle: true`면 제목이 앞뒤 묶음 사이의 가운데가 아니라 바 전체의 가운데에 놓입니다. 두 묶음의 폭이 달라도 같습니다.

<Preview demo="app-bar/centered" />

```dart
AppBar(
  centerTitle: true,
  leading: [backButton],
  title: Text('주문 상세'),
  trailing: [shareButton, editButton],
)
```

- 양옆 자리를 둘 중 넓은 묶음의 폭으로 똑같이 잡습니다. 그래서 제목 글자가 쓸 수 있는 폭은 `바 안쪽 폭 − 2 × 넓은 묶음 폭 − 2 × spacing − titlePadding의 좌우 합`입니다.
- 그보다 긴 `title`은 가운데에서 한 줄 말줄임(…)이 됩니다. 묶음을 밀어내지 않습니다. `header` · `subtitle` · `child`에는 말줄임을 적용하지 않습니다.
- `trailingExpanded: true`면 가운데에 맞출 자리가 없어 제목은 앞 묶음 옆에 남고 글자만 가운데로 맞춥니다. Flutter에서는 이때 끝 묶음의 동작이 바 끝까지 가지 않습니다.
- `medium`에서는 큰 제목이 가로 가운데에 놓입니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>
<a id="do"></a>
<a id="dont"></a>

## 사용 가이드

화면 제목과 뒤로 가기 · 설정 같은 동작을 담는 머리에 씁니다. `Scaffold`의 `headers`나 `footers`에 넣어 화면의 위아래를 만듭니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 지금 있는 구역을 보여 주고 구역을 옮길 때 | [NavigationBar](/components/navigation-bar) |
| 파일 · 편집 · 보기 같은 펼침 메뉴 목록 | [Menubar](/components/menubar) |
| 본문 안의 페이지 제목과 그 페이지의 행동 | [PageHeader](/components/page-header) |
| 화면 아래에서 흐름을 끝내는 버튼 | [BottomActionBar](/components/bottom-action-bar) |

### 아이콘 동작은 `plain` 버튼으로

`plain` 버튼은 바탕 없이 누름 영역, 마우스 반응, 포커스 링을 함께 그립니다. `Icon`만 넣으면 누를 수도 포커스를 줄 수도 없습니다. 아이콘만 있는 버튼에는 [접근 가능한 이름](#알려진-제약)을 붙이세요.

<a id="글자-행동-아이콘-대신-글자로"></a>

### 글자 동작

<Preview demo="app-bar/text-actions" />

글자 동작은 `ghost` 버튼에 `Text`를 넣어 만듭니다. 따로 있는 속성은 없습니다. 버튼 크기를 적지 않으면 `md`입니다. 끝쪽의 보조 동작은 글자색을 한 단계 옅게 할 수 있습니다.

```dart
AppBar(
  leading: [
    Button(
      variant: CoreButtonVariant.ghost,
      onPressed: goBack,
      child: Text('뒤로'),
    ),
  ],
  trailing: [
    Button(
      variant: CoreButtonVariant.ghost,
      buttonStyle: CoreButtonStyle(
        foregroundColor: CoreColor.token(CoreColors.onSurfaceVariant),
      ),
      onPressed: showList,
      child: Text('목록으로'),
    ),
  ],
)
```

글자의 색, 굵기, 크기는 버튼이 상태에 맞춰 정하므로 `Text`에 따로 스타일을 붙이지 않습니다.

### 제목 위아래의 줄

<Preview demo="app-bar/title-column" />

가운데 자리는 `header`, `title`, `subtitle`을 위에서 아래로 쌓습니다. 검색 칸처럼 자유로운 내용은 `child`에 넣으면 이 세 줄을 통째로 대신합니다.

<Split>

<Code language="dart" title="이렇게 하세요">
// 자유 형식은 child 하나로
AppBar(
  leading: [backButton],
  child: searchField,
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// child와 title을 함께 주면 디버그 빌드에서 assert가 실패합니다.
AppBar(
  title: Text('대시보드'),
  child: searchField,
)
</Code>

</Split>

### 높이와 색은 `appBarStyle`로

바를 `SizedBox` 같은 상자로 감싸 높이를 덮으면 변형과 테마 값과 어긋납니다. 높이, 면 색, 간격은 `appBarStyle`이나 앱의 `CoreAppBarTheme`에서 바꾸세요.

<a id="동작-스펙-behavior"></a>
<a id="레이아웃"></a>
<a id="제목-정렬"></a>

## 배치

- **한 줄(`standard` · `compact` · `dense` · `prominent`)**: 앞 묶음, 가운데 자리, 끝 묶음을 `spacing` 간격으로 놓습니다. 가운데 자리가 남은 폭을 차지하고 `titlePadding`만큼 안으로 들어갑니다. `trailingExpanded: true`면 Web은 끝 묶음이 남은 폭을 모두 받아 동작을 끝에 맞춥니다. Flutter는 가운데 자리와 끝 묶음이 남은 폭을 반씩 나누므로, 제목은 그 절반까지만 씁니다.
- **두 줄(`medium`)**: 위 줄(`topRowHeight`, 48)에 앞 묶음과 끝 묶음을 양끝에 놓고, 그 아래에 가운데 자리를 둡니다(세로 위치는 [플랫폼 차이](#플랫폼-차이)). `trailingExpanded`는 영향이 없습니다.
- 바는 부모의 폭을 채우고, 높이는 변형이 정한 값으로 고정합니다.

<a id="디바이더-그림자"></a>

### 아래 선과 그림자

- `showDivider`(기본 `false`)를 켜면 아래에 `dividerColor` · `dividerWidth`(`outlineSubtle` · 1)의 선을 긋습니다. 바와 본문은 기본으로 선 없이 이어지고, 본문이 바 아래로 스크롤되어 둘을 가를 필요가 있는 화면에서 켭니다.
- `elevated: true`는 `elevatedShadow`(작은 그림자)를 둡니다.
- [유리 재질](#유리-재질)에서는 선과 그림자를 그리지 않습니다.

### 안전 영역

`AppBar`는 상태 표시줄 같은 위쪽 안전 영역만큼 스스로 내려오지 않습니다. Flutter의 `Scaffold`는 `headers` 칸에 위쪽 안전 영역을 적용합니다. Flutter에서 `Scaffold` 밖에 놓으면 `SafeArea`로 감싸세요. Web은 `Scaffold` 안에서도 위쪽 안전 영역을 적용하지 않습니다. 페이지의 viewport가 `viewport-fit=cover`면 CSS의 `env(safe-area-inset-top)`만큼 직접 비우세요.

<a id="조합-예제"></a>

### Scaffold의 머리로

`Scaffold`에도 헤더 아래 선(`headerBorderColor` · `headerBorderWidth`)이 있습니다. 두 플랫폼에서 결과가 다릅니다.

- Flutter는 이 선을 헤더 뒤에 그립니다. 바탕이 불투명한 `AppBar`가 헤더면 선이 가려지므로, `AppBar`의 선을 끄면 선이 보이지 않습니다.
- Web은 `AppBar`의 선 아래에 `Scaffold`의 선을 하나 더 그어 두 겹이 됩니다.

두 플랫폼에서 같게 하려면 선은 `AppBar`에서 정하고(`showDivider` · `dividerColor`), `Scaffold`의 선은 두께를 0, 색을 `CoreColor.transparent`로 둡니다. Flutter는 두께만 0으로 두면 아주 가는 선을 그립니다.

```dart
Scaffold(
  scaffoldStyle: CoreScaffoldStyle(
    headerBorderWidth: 0,
    headerBorderColor: CoreColor.transparent,
  ),
  headers: [
    AppBar(
      leading: [menuButton],
      title: Text('대시보드'),
      trailing: [settingsButton],
    ),
  ],
  child: body,
)
```

### 화면이 바뀔 때의 제목

Flutter에서는 화면을 넘길 때 `title`이 흐려지며 나타나고 사라집니다. 동작 줄이기를 켰거나, 테마의 `pageTransition` 스타일에서 `animateAppBarTitle`을 `false`로 두면 하지 않습니다.

## 옆 컨트롤 자리로 동작 나누기

화면 한쪽을 세로 컨트롤 자리로 비워 두는 기기에서는 바의 **아이콘 동작만** 그 자리로 옮기고, 글자 동작과 제목은 바에 남깁니다.

동작 목록은 한 번만 씁니다. 바에 남아야 하는 동작을 `BarAction(axisBehavior: horizontalOnly)`로 표시하고, 같은 목록을 `AppBar`와 세로 [ToolbarGroup](/components/toolbar-group)에 함께 넘깁니다. `actionsAxis`가 `vertical`인 바는 표시한 동작만 그리고, 세로 그룹은 나머지를 그립니다.

<Preview demo="app-bar/actions-axis" />

```dart
final leading = [backButton];
final trailing = [
  shareButton,
  // 글자 동작은 세로 줄로 옮기지 않습니다.
  BarAction(
    axisBehavior: CoreBarActionAxisBehavior.horizontalOnly,
    child: editButton,
  ),
];

AppBar(
  actionsAxis: CoreAxis.vertical,
  leading: leading,
  title: Text('제목'),
  trailing: trailing,
)

ToolbarGroup(
  ariaLabel: '페이지 동작',
  direction: CoreAxis.vertical,
  // 바와 같은 목록. 표시한 글자 동작은 세로 그룹이 빼고 그립니다.
  children: [...leading, ...trailing],
)
```

- `AppBar`는 세로 자리를 찾지 않고, 세로 그룹을 그리지도 않습니다. `actionsAxis`는 어느 동작을 바가 그릴지만 정합니다.
- 세로 그룹을 놓고 그 폭만큼 본문을 비우는 일은 앱의 화면 틀이 합니다. 직접 놓을 때는 글 방향과 관계없이 `left` · `right`로 자리를 맞추세요. `Scaffold`에 맡기려면 [폴더블의 세로 컨트롤 레일](#폴더블의-세로-컨트롤-레일)을 씁니다.
- `trailing`에 넣은 `ToolbarGroup`도 표시하지 않았으면 옮겨지고, 그 안에 표시한 동작은 바에 남습니다.
- 표시는 목록의 항목에 직접 붙입니다. 다른 위젯 안쪽의 `BarAction`은 읽지 않습니다.
- `BarAction`은 바와 세로 그룹 밖에서는 감싼 동작을 그대로 그립니다.

| `BarAction`의 속성 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `axisBehavior` | `CoreBarActionAxisBehavior` | 필수 | `automatic`은 바의 동작이 가는 곳으로 함께 갑니다(표시하지 않은 동작과 같습니다). `horizontalOnly`는 바의 줄에만 둡니다. |
| `child` | `W` | 필수 | 표시할 동작 |

## 폴더블의 세로 컨트롤 레일

`Scaffold(adaptiveAppBarActions: true, headers: [AppBar(…)])`는 `headers`의 첫 `AppBar`에서 동작을 꺼내, 시스템이 비워 둔 옆면에 세로로 놓습니다. 직접 자리를 만들 필요가 없습니다.

<Preview component="app-bar" example="foldable" />

<Preview component="app-bar" example="glass" />

기기 틀 안의 예시 두 개입니다. 첫 번째는 오른쪽에 안전 영역이 있어 레일이 생기고, 두 번째는 같은 화면에 안전 영역을 주지 않아 동작이 바에 남습니다(본문의 안내 문구는 두 예시가 같습니다). 미리보기라서 안전 영역 값은 `appBarControlInsets`로 직접 넘깁니다.

- **조건**: 위쪽 안전 영역이 없고, 왼쪽과 오른쪽 가운데 한쪽에만 안전 영역이 있으며, 그 폭이 레일 폭과 바깥 여백을 담을 만큼이어야 합니다. 화면이 넓거나 접힌다는 것만으로는 만들지 않습니다.
- **읽는 값**: Flutter는 `MediaQuery`의 `viewPadding`을, Web은 CSS의 안전 영역 값(`safe-area-inset`)을 읽습니다. Web은 페이지에 `viewport-fit=cover`가 있어야 값이 0보다 커집니다.
- **남는 것**: 제목과 `horizontalOnly`로 표시한 동작은 바에 남습니다.
- **자리**: 오른쪽에서 왼쪽으로 읽는 로케일에서도 안전 영역이 있는 쪽을 따릅니다. 기본은 위에서 160 내려온 곳에서 시작하고 화면 가장자리에서 24 띄웁니다(`CoreScaffoldStyle.appBarRailPadding`).
- **들어가지 않을 때**: 높이가 모자라 버튼 하나도 놓을 수 없으면 바의 가로 배치로 돌아갑니다.
- **값 직접 넘기기**: 앱에서는 `appBarControlInsets`를 비워 둡니다. 기기 미리보기나 서버에서 그릴 때만 직접 넘깁니다.
- **직접 항목이어야 함**: `AppBar`를 `Padding` 같은 위젯으로 감싸면 `Scaffold`가 찾지 못합니다.
- **Flutter의 `NavigationPanePadding`**: `adaptiveAppBarActions`를 적지 않은 `Scaffold`가 `viewPadding`을 담은 `NavigationPanePadding` 아래에 있으면, 켠 것처럼 동작합니다. `NavigationPane`만으로는 켜지지 않습니다.

`adaptiveAppBarActions`의 기본값은 `false`입니다. 가로 막대와 레일에 같은 유리 캡슐을 쓰려면 `AppBar`의 `appBarStyle`에 `surfaceStyle: CoreSurfaceStyleId.liquidGlass`를 줍니다.

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

겉모습은 `appBarStyle`(`CoreAppBarStyle`) 하나로 정합니다.

<a id="resolve-chain"></a>

### 값이 정해지는 순서

뒤로 갈수록 우선합니다.

```text
디자인 시스템 기본값(변형별 값 포함)
  → CoreAppBarTheme.style                    // 앱 전체
  → CoreAppBarTheme.variantStyles[variant]   // 변형마다
  → appBarStyle                              // 바 하나
```

`titleStyle`은 필드별로 합칩니다. 색만 준 `CoreTextStyle(color: …)`은 변형의 글자 역할과 굵기를 두고 색만 바꿉니다.

<a id="위젯-슬롯-직접-주입-aschild"></a>

### 슬롯에 넣은 위젯

`title`, `header`, `subtitle`, `child`, `leading`, `trailing`은 어떤 위젯이든 받습니다. 제목의 글자 역할을 바꾸려면 `title: Text('받은편지함').titleLarge`처럼 스타일을 붙인 위젯을 넣어도 됩니다. 위젯에 직접 정한 스타일이 바의 기본 제목 스타일보다 우선합니다.

<a id="프로젝트-테마"></a>

### 테마 적용

```dart
CoreComponentTheme(
  appBar: CoreAppBarTheme(
    style: CoreAppBarStyle(
      backgroundColor: CoreColor.token(CoreColors.surfaceContainer),
    ),
    variantStyles: {
      CoreAppBarVariant.medium: CoreAppBarStyle(
        titlePadding: CoreEdgeInsets.only(
          left: CoreSpace.space24,
          right: CoreSpace.space24,
          bottom: CoreSpace.space16,
        ),
      ),
    },
  ),
)
```

### 유리 재질

`appBarStyle`(또는 `CoreAppBarTheme`)의 `surfaceStyle`이 `liquidGlass`면 바가 다르게 그려집니다. `surfaceStyle`을 비워 두면 둘러싼 테마의 표면 스타일을 따르고, `defaultStyle`을 주면 유리 테마에서도 유리를 끕니다.

<Preview demo="app-bar/glass" />

- 앞뒤 묶음의 동작을 유리 캡슐에 담습니다. 목록에 넣은 `ToolbarGroup`은 따로 캡슐이 됩니다.
- 아래 선과 `elevated` 그림자를 그리지 않습니다.
- Web은 `backgroundColor`를 주지 않으면 바의 면이 투명하고, 주면 그 색으로 칠합니다. 본문을 스크롤하면 바 위쪽에서 `surface` 색이 서서히 나타나 24만큼 스크롤하면 가장 진해집니다. 투명도 줄이기나 고대비를 켜면 스크롤하기 전부터 바 전체를 불투명한 `surface` 색으로 덮어, `backgroundColor`를 줬어도 그 색은 보이지 않습니다.
- Flutter는 지금 `backgroundColor`를 주지 않으면 스크롤 가장자리의 색이 화면에 나타나지 않아 본문이 바 뒤로 그대로 비칩니다. 투명도 줄이기나 고대비에서도 같습니다. 불투명한 `backgroundColor`를 주면 그 색 대신 `surface` 색을 씁니다. 평소에는 `scrollController`의 스크롤을 따라 위에서 아래로 옅어지는 가장자리가 나타나고, 투명도 줄이기나 고대비에서는 처음부터 바 전체가 불투명한 `surface`가 됩니다.

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

| 체인 | 바꾸는 값 |
| --- | --- |
| `withStyle(CoreAppBarStyle(…))` | 넘긴 필드. 겹치면 뒤에 붙인 값이 이깁니다. |
| `.contentPadding(…)` · `.backgroundColor(…)` | `padding` · `backgroundColor` |
| `.primary` · `.secondary` · `.tertiary` · `.surface` · `.surfaceContainer` · `.error` · `.success` · `.warning` · `.info` · `.transparent` | `backgroundColor` |
| `.outline` | `backgroundColor`를 `outline` 색으로 |

<Preview component="app-bar" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class AppBarChainExample extends StatelessWidget {
  const AppBarChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
          leading: [
            Button(
              variant: CoreButtonVariant.plain,
              onPressed: () {},
              child: const Icon(LucideIcons.arrowLeft),
            ),
          ],
          title: const Text('대시보드'),
          trailing: [
            Button(
              variant: CoreButtonVariant.plain,
              onPressed: () {},
              child: const Icon(LucideIcons.settings),
            ),
          ],
        )
        .withStyle(
          const CoreAppBarStyle(
            dividerColor: CoreColor.token(CoreColors.outline),
            dividerWidth: CoreStrokeWidth.stroke2,
          ),
        )
        .surfaceContainer;
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class AppBarChainExample extends StatelessComponent {
  const AppBarChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return AppBar(
          leading: [
            Button(
              variant: CoreButtonVariant.plain,
              onPressed: () {},
              child: const Icon(LucideIcons.arrowLeft),
            ),
          ],
          title: const Text('대시보드'),
          trailing: [
            Button(
              variant: CoreButtonVariant.plain,
              onPressed: () {},
              child: const Icon(LucideIcons.settings),
            ),
          ],
        )
        .withStyle(
          const CoreAppBarStyle(
            dividerColor: CoreColor.token(CoreColors.outline),
            dividerWidth: CoreStrokeWidth.stroke2,
          ),
        )
        .surfaceContainer;
  }
}
```

  </TabItem>
</Tabs>
<!-- CHAIN_SNIPPET:END -->

<a id="접근성-accessibility"></a>

## 접근성

### 역할

바는 랜드마크 역할을 스스로 붙이지 않습니다. Web의 바깥 요소는 `<div>`입니다. 페이지의 머리라면 Web은 `attributes: {'role': 'banner'}`를 넘기고, Flutter는 필요한 의미를 `Semantics`로 감싸 붙입니다.

### 키보드

바 자체는 포커스를 받지 않습니다. `Tab`은 안의 버튼을 지나고, 포커스 링과 `Enter` · `Space` 동작은 각 버튼이 맡습니다.

### 스크린 리더

제목은 머리글이 아닙니다. 머리글로 읽혀야 하면 그 의미를 `title`에 직접 담으세요. 바가 따로 알리는 것은 없습니다.

### 포커스 관리

바는 포커스를 옮기거나 가두지 않습니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| 공통 | 아이콘만 넣은 버튼의 이름은 바가 만들지 않습니다. Web은 버튼의 `aria-label`로, Flutter는 버튼을 `Semantics(label: …)`로 감싸 붙입니다. |
| Flutter | 바의 높이는 시스템 글자 크기를 따라 커지지 않아, 글자를 크게 키우면 내용이 바의 높이를 넘을 수 있습니다. |
| Flutter | `backgroundColor`를 주지 않은 유리 바는 스크롤 가장자리와 불투명 대체 면이 보이지 않아([유리 재질](#유리-재질)), 본문이 제목 뒤로 지나갈 때 대비가 낮아집니다. 대비가 필요하면 유리를 끄세요. |
| 공통 | `leading` · `trailing`은 어떤 위젯이든 받아, 어느 것이 글자 동작인지 바는 알 수 없습니다. 세로 배치에서 바에 남길 동작은 `BarAction`으로 표시해야 합니다. 표시하지 않은 글자 버튼은 세로 줄로 옮겨집니다. |

> 동작 줄이기 · 고대비 · 색 강제 모드 · 최소 터치 영역처럼 모든 컴포넌트에 걸리는 내용은 [접근성](/accessibility) 페이지가 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 가운데 제목 | 처음부터 바의 가운데에 놓입니다. | 서버에서 그린 화면은 브라우저에서 동작이 켜지기 전까지, 자리에 다 들어가지 않는 긴 제목이 폭이 좁은 묶음 쪽으로 밀려 보일 수 있습니다. |
| `medium` 제목의 세로 위치 | 남은 자리의 가운데 | 남은 자리의 아래 |
| `trailingExpanded` | 가운데 자리와 끝 묶음이 남은 폭을 반씩 나눕니다. | 끝 묶음이 남은 폭을 모두 받습니다. |
| `header` · `subtitle`의 글자 | 제목 스타일을 받지 않고 둘러싼 글자 스타일을 씁니다. | 스타일을 붙이지 않으면 제목의 글자 스타일을 물려받습니다. 같게 보이려면 글자 스타일을 직접 붙이세요. |
| 유리 바의 면 | [유리 재질](#유리-재질) | [유리 재질](#유리-재질) |
| 유리 재질의 스크롤 반응 | `scrollController`를 넘겨야 합니다. | 스크롤을 스스로 따라갑니다. |
| 화면 전환 때의 제목 효과 | 있습니다. | 없습니다. |
| `scrollController` | 있습니다. | 없습니다. |
| 웹 전용 속성 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers` |

<a id="props-parameters"></a>

## API

`W`는 Flutter에서는 `Widget`, Jaspr Web에서는 `Component`입니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `title` | `W?` | `null` | 제목 |
| `header` | `W?` | `null` | 제목 위의 줄 |
| `subtitle` | `W?` | `null` | 제목 아래의 줄 |
| `child` | `W?` | `null` | 세 줄을 대신하는 가운데 내용. `title`과 함께 줄 수 없습니다. |
| `leading` | `List<W>` | `const []` | 앞쪽 동작 |
| `trailing` | `List<W>` | `const []` | 끝쪽 동작 |
| `variant` | `CoreAppBarVariant` | `standard` | `standard` · `compact` · `medium` · `dense` · `prominent` |
| `trailingExpanded` | `bool` | `false` | 한 줄 변형에서 끝 묶음이 남은 폭을 받습니다(플랫폼마다 나누는 방식이 다릅니다). |
| `centerTitle` | `bool` | `false` | 제목을 바 전체의 가운데에 |
| `showDivider` | `bool` | `false` | 아래 선 |
| `elevated` | `bool` | `false` | 그림자 |
| `actionsAxis` | `CoreAxis` | `horizontal` | `vertical`이면 `horizontalOnly`로 표시한 동작만 바에 그립니다. |
| `appBarStyle` | `CoreAppBarStyle?` | `null` | 겉모습 |
| `scrollController` | `ScrollController?` | `null` | Flutter 전용. 유리 재질의 스크롤 반응에 씁니다. |

### 그 밖의 멤버

- `withStyle(CoreAppBarStyle patch)` — `appBarStyle`에 `patch`를 합친 사본을 돌려줍니다.
- `contentPadding(…)` · `backgroundColor(…)`와 [빠른 덮어쓰기](#빠른-덮어쓰기)의 색 getter
- `copyWith(…)` — 바꾼 값으로 사본을 만듭니다.
- Web은 `id`(HTML id) · `classes` · `css` · `attributes` · `eventHandlers` 같은 HTML 속성도 받습니다.

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreAppBarStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `surfaceStyle` | `CoreSurfaceStyleId?` | Material of the bar (e.g. glass), set without changing its colours, text or sizes. `null` keeps the material of whatever surrounds the bar; `defaultStyle` turns glass off. |
| `backgroundColor` | `CoreColor?` | Bar surface colour override. `null` defers to the active variant's entry in [defaultsByVariant], then to [defaultBackgroundColor]. |
| `padding` | `CoreEdgeInsets?` | Horizontal bar inset override — the outer inset of the cluster row (the root for standard / compact / dense / prominent, the top row for medium). `null` defers to the active variant's entry in [defaultsByVariant], then to [defaultPadding]. |
| `spacing` | `double?` | Gap between the leading / title / actions clusters (logical px). Mirrors Flutter `Row.spacing` between the clusters. `null` defers to the active variant's entry in [defaultsByVariant], then to [defaultSpacing]. |
| `actionSpacing` | `double?` | Gap between adjacent widgets inside the leading or trailing action cluster (logical px). Mirrors Flutter `Row.spacing` applied to each cluster. `null` defers to the active variant's entry in [defaultsByVariant], then to [defaultActionSpacing]. |
| `height` | `double?` | Total bar height override (logical px). `null` defers to the active variant's entry in [defaultsByVariant]. |
| `topRowHeight` | `double?` | Height of the medium variant's top row (logical px). Consumed only by the medium render branch. `null` defers to [defaultTopRowHeight]. |
| `titleStyle` | `CoreTextStyle?` | Title typography override. Text colour is carried via `CoreTextStyle.color` inside this slot. `null` (or any unset field) defers to the active variant's entry in [defaultsByVariant]. |
| `titlePadding` | `CoreEdgeInsets?` | Inset of the title block. `null` defers to the active variant's entry in [defaultsByVariant]. |
| `iconStyle` | `CoreIconStyle?` | Size (and colour) of a bare `Icon` placed in the bar's `leading` and `trailing` items. A `Button`'s own icon keeps the button's size. `null` (or any unset field) defers to [defaultIconStyle]. |
| `dividerColor` | `CoreColor?` | Bottom hairline colour override. `null` defers to [defaultDividerColor]. |
| `dividerWidth` | `double?` | Bottom hairline thickness override (logical px). `null` defers to [defaultDividerWidth]. |
| `elevatedShadow` | `List<CoreShadowLayer>?` | Drop shadow shown while `elevated` is on. `null` defers to [defaultElevatedShadow]. |

### `CoreAppBarStyle` 변형별 기본값 (`CoreAppBarStyle`)

| 필드 | `standard` | `compact` | `medium` | `dense` | `prominent` |
|------|------|------|------|------|------|
| `height` | size64 | size56 | size112 | size48 | size56 |
| `titleStyle` | CoreTextStyle.token(CoreTextStyles.titleMedium, color: CoreCo… | CoreTextStyle.token(CoreTextStyles.titleSmall, color: CoreCol… | CoreTextStyle.token(CoreTextStyles.titleMedium, color: CoreCo… | CoreTextStyle.token(CoreTextStyles.labelLarge, color: CoreCol… | CoreTextStyle.token(CoreTextStyles.headlineSmall, color: Core… |
| `titlePadding` | CoreEdgeInsets.symmetric(horizontal: CoreSpace.space8) | CoreEdgeInsets.symmetric(horizontal: CoreSpace.space8) | CoreEdgeInsets.only(left: CoreSpace.space16, right: CoreSpace… | zero | CoreEdgeInsets.symmetric(horizontal: CoreSpace.space16) |
| `padding` | — | CoreEdgeInsets.symmetric(horizontal: CoreSpace.space16) | — | CoreEdgeInsets.symmetric(horizontal: CoreSpace.space16) | CoreEdgeInsets.symmetric(horizontal: CoreSpace.space4) |
| `backgroundColor` | — | — | — | surfaceContainerLow | — |
| `spacing` | — | — | — | space14 | — |
| `actionSpacing` | — | — | — | space8 | — |

<!-- STYLE_TABLE:END -->

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

화면 구조에서는 [Scaffold](/components/scaffold)의 `headers`와 `footers`에 넣습니다.

<Cards columns="3">
<Card demo="app-bar/related-navigation-bar" title="NavigationBar">

주요 구역 사이를 옮기는 막대입니다.

</Card>
<Card demo="app-bar/related-toolbar-group" title="ToolbarGroup">

동작을 한 묶음으로 놓습니다. 세로 컨트롤 자리에도 씁니다.

</Card>
<Card demo="app-bar/related-bottom-action-bar" title="BottomActionBar">

화면 아래에서 흐름을 끝내는 행동 영역입니다.

</Card>
</Cards>

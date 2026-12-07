---
title: Dock
description: 화면 아래의 내비게이션에 쓰는 아이콘과 라벨의 막대입니다. 선택한 항목 뒤에 표시를 두고, 다섯 가지 크기가 있습니다.
category: layout
platforms: [flutter, web]
related: [navigation-bar, tabs]
tags: [dock, navigation, bottom-bar]
template: v2
source: layout/dock
---

# Dock

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

크기를 바꾸고 라벨을 숨겨 보세요. 항목을 누르면 선택 표시가 옮겨 갑니다.

<Playground component="dock" />

## 구조

<Anatomy demo="dock/anatomy">
<AnatomyItem part="container" name="Container">

막대의 면. 네 변에 `outlineVariant` 테두리 1을 두르고, 그림자는 막대 바깥에만 그립니다. 항목은 정해진 간격으로 모여 가운데에 놓입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=active-icon]" side="left" name="indicator">

선택한 항목의 표시. 항목 칸 전체가 아니라 아이콘 뒤에 `surfaceContainerHigh` 판을 둡니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=icon]" side="right" name="icon">

항목의 아이콘. 선택한 항목은 `primary`, 나머지는 `onSurfaceVariant`입니다. 라벨은 아이콘 아래 4 떨어진 곳에 놓입니다.

</AnatomyItem>
</Anatomy>

<a id="사이즈-sizes"></a>

## 크기

<Preview demo="dock/sizes" />

| 크기 | 최소 높이 | 아이콘 | 여백(좌우 · 위아래) | 항목 폭 | 라벨 |
| --- | --- | --- | --- | --- | --- |
| `xs` | 48 | 20 | 8 · 6 | 아이콘 폭 | 그리지 않음 |
| `sm` | 56 | 22 | 8 · 6 | 아이콘 폭 | 그리지 않음 |
| `md`(기본) | 64 | 24 | 10 · 10 | 48 | 그림 |
| `lg` | 72 | 28 | 10 · 10 | 56 | 그림 |
| `xl` | 80 | 32 | 10 · 10 | 64 | 그림 |

| 크기 | 막대 모서리 | 항목 사이 | 선택 표시(모서리 · 아이콘보다 큰 만큼) |
| --- | --- | --- | --- |
| `xs` · `sm` | 10 | 6 | 8 · 사방 3 |
| `md` · `lg` · `xl` | 16 | 4 | 10 · 위아래 5(가로는 항목 폭) |

`xs`와 `sm`은 라벨을 그리지 않습니다. `md`부터는 항목마다 정해진 폭(48 · 56 · 64)을 쓰고, 긴 라벨은 그 폭에서 줄을 바꿉니다. 다만 Jaspr Web에서는 띄어 쓰지 않은 긴 영어 낱말이 끊기지 않고 칸 밖으로 넘치므로 라벨을 짧게 쓰세요.

<a id="막대-높이-bar-height"></a>

### 막대 높이

크기 표의 높이(`CoreDockStyle.height`)는 막대의 최소 높이입니다. 항목과 여백이 그 안에 들어가면 막대는 그 높이이고, 글자 크기를 키우거나 큰 아이콘 · 여백을 주어 더 필요하면 막대가 그만큼 높아집니다. 라벨은 잘리거나 말줄임이 되지 않습니다. 기본 `md`는 아이콘, 라벨, 여백, 테두리를 더하면 64보다 조금 커집니다.

선택 표시는 자리를 차지하지 않고 아이콘 둘레에 겹쳐 그립니다. 막대는 표시가 밖으로 나가지 않도록 위아래를 비워 두므로, 선택이 바뀌어도 높이는 그대로입니다.

## 상태

<Preview demo="dock/states" />

| 상태 | 모습 |
| --- | --- |
| 선택(`isActive: true`) | 아이콘 뒤에 표시를 두고, 아이콘은 `primary`, 라벨은 굵은 `onSurface`입니다. |
| 선택 안 됨 | 아이콘과 라벨이 `onSurfaceVariant`입니다. |
| 누를 수 없음(`onPressed: null`) | 모습은 그대로이고, 눌리지 않고 포커스를 받지 않습니다. |

항목을 눌러도 `isActive`는 저절로 바뀌지 않습니다. `onPressed`에서 선택을 바꾸고 새 목록을 넘기세요. 선택한 항목이 바뀌고 항목 수가 같으면 표시가 새 항목으로 늘어나듯 옮겨 갑니다. 동작 줄이기를 켜면 바로 옮겨집니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>
<a id="do"></a>
<a id="dont"></a>

## 사용 가이드

앱의 맨 위 화면 세 곳에서 다섯 곳 사이를 오가고, 지금 있는 곳을 보여 줄 때 씁니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 막대 · 옆줄 · 사이드바 모양의 내비게이션 | [NavigationBar](/components/navigation-bar) |
| 본문 안의 패널 하나를 바꿀 때 | [Tabs](/components/tabs) |
| 화면 아래에서 흐름을 끝내는 버튼 | [BottomActionBar](/components/bottom-action-bar) |

### 모든 항목에 이름과 동작을

<Split>

<Code language="dart" title="이렇게 하세요">
Dock(
  items: [
    CoreDockItemData(
      icon: Icon(LucideIcons.house),
      label: '홈',
      isActive: true,
      onPressed: goHome,
    ),
    CoreDockItemData(
      icon: Icon(LucideIcons.search),
      label: '검색',
      onPressed: goSearch,
    ),
  ],
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 라벨이 없으면 항목에 읽을 이름이 없습니다.
CoreDockItemData(
  icon: Icon(LucideIcons.settings),
  onPressed: openSettings,
)
</Code>

</Split>

아이콘만으로 뜻이 분명하지 않으면 라벨을 그리는 `md` 이상을 쓰세요. 항목이 많으면 개수와 위치를 알리지 않으므로 다섯 개를 넘기지 않는 편이 낫습니다.

<a id="동작-스펙-behavior"></a>

## 배치

`Dock`은 스스로 화면 아래에 붙지 않고, 안전 영역도 더하지 않습니다. 놓을 곳과 안전 영역은 감싸는 쪽에서 정합니다. `Scaffold`를 쓰면 `footers`에 넣습니다. `Scaffold`는 푸터에 아래 안전 영역을 더하지 않으므로, 홈 인디케이터를 피해야 하면 Flutter는 `SafeArea(top: false)`로 감싸고, Jaspr Web은 감싸는 요소에 `env(safe-area-inset-bottom)` 여백을 둡니다(페이지의 viewport에 `viewport-fit=cover`가 필요합니다).

막대 바깥의 여백은 `dockStyle.barMargin`(기본 0)으로 둡니다. Flutter에서는 막대가 그만큼 안으로 들어옵니다. Jaspr Web에서는 막대 폭이 부모의 100%인 채 여백이 더해져 좌우 여백만큼 넘치므로, 좌우로 띄우려면 감싸는 요소에 안쪽 여백을 두세요.

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

겉모습은 `dockStyle`(`CoreDockStyle`) 하나로 정합니다. 크기(`size`)는 생성자 값이라 테마로 바꿀 수 없습니다.

| 부분 | 필드 | 기본값 |
| --- | --- | --- |
| 막대 면 | `backgroundColor` | `surface` |
| 테두리 | `borderColor` · `borderWidth` | `outlineVariant` · 1 |
| 그림자 | `boxShadow` · `shadowBaseColor` | 중간 그림자 · `shadow` |
| 아이콘 색 | `activeColor` · `inactiveColor` | `primary` · `onSurfaceVariant` |
| 라벨 글자 | `activeLabelStyle` · `inactiveLabelStyle` | `labelXs`(11). 선택은 600 · `onSurface`, 나머지는 500 · `onSurfaceVariant` |
| 선택 표시 | `indicatorColor` · `indicatorRadius` · `indicatorPadding` | `surfaceContainerHigh` · 크기별 값 |

아이콘 색은 `activeColor` · `inactiveColor`로 정하세요. `iconStyle`의 색은 Flutter에서는 적용되지 않고, Jaspr Web에서는 선택 여부와 관계없이 아이콘 색을 덮어씁니다. 크기는 두 플랫폼 모두 적용됩니다.

`labelTextStyle`은 두 상태의 라벨에 함께 덮어씁니다. 테마의 표면 스타일이 반투명 재질이면 막대가 그 재질을 입습니다. 기본 스타일에서는 불투명합니다.

### 테마 적용

```dart
CoreComponentTheme(
  dock: CoreDockTheme(
    style: CoreDockStyle(
      backgroundColor: CoreColor.token(CoreColors.surfaceContainer),
    ),
  ),
)
```

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

| 체인 | 바꾸는 값 |
| --- | --- |
| `withStyle(CoreDockStyle(…))` | 넘긴 필드. 겹치면 뒤에 붙인 값이 이깁니다. |
| `.contentPadding(…)` · `.backgroundColor(…)` · `.borderColor(…)` · `.borderWidth(…)` | 같은 이름의 값(`contentPadding`은 `padding`) |
| `.primary` · `.secondary` · `.tertiary` · `.surface` · `.surfaceContainer` · `.error` · `.success` · `.warning` · `.info` · `.transparent` | `backgroundColor` |
| `.outline` | `backgroundColor`를 `outline` 색으로 |

<Preview component="dock" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class DockChainExample extends StatefulWidget {
  const DockChainExample({super.key});

  @override
  State<DockChainExample> createState() => _DockChainExampleState();
}

class _DockChainExampleState extends State<DockChainExample> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    CoreDockItemData<Widget> item(
      int idx,
      IconName icon,
      String label,
    ) {
      return CoreDockItemData<Widget>(
        icon: Icon(icon),
        label: label,
        isActive: _index == idx,
        onPressed: () => setState(() => _index = idx),
      );
    }

    return Dock(
          items: [
            item(0, LucideIcons.house, '홈'),
            item(1, LucideIcons.search, '검색'),
            item(2, LucideIcons.user, '프로필'),
          ],
        )
        .withStyle(
          const CoreDockStyle(
            padding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space24),
            barRadius: CoreBorderRadius.all(CoreRadius.radius24),
            barMargin: CoreEdgeInsets.all(CoreSpace.space8),
          ),
        )
        .surfaceContainer;
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class DockChainExample extends StatefulComponent {
  const DockChainExample({super.key});

  @override
  State<DockChainExample> createState() => _DockChainExampleState();
}

class _DockChainExampleState extends State<DockChainExample> {
  int _index = 0;

  @override
  Component build(BuildContext context) {
    CoreDockItemData<Component> item(int idx, IconName icon, String label) {
      return CoreDockItemData<Component>(
        icon: Icon(icon),
        label: label,
        isActive: _index == idx,
        onPressed: () => setState(() => _index = idx),
      );
    }

    return Dock(
          items: [
            item(0, LucideIcons.house, '홈'),
            item(1, LucideIcons.search, '검색'),
            item(2, LucideIcons.user, '프로필'),
          ],
        )
        .withStyle(
          const CoreDockStyle(
            padding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space24),
            barRadius: CoreBorderRadius.all(CoreRadius.radius24),
            barMargin: CoreEdgeInsets.all(CoreSpace.space8),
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

| 부분 | Flutter | Jaspr Web |
| --- | --- | --- |
| 막대 | 내비게이션 랜드마크 | `role="navigation"`인 `<div>` |
| 누를 수 있는 항목 | 버튼이고, 선택한 항목은 선택됨으로 알립니다. | `role="button"`이고, 선택한 항목에는 `aria-current="page"`가 붙습니다. |
| 누를 수 없는 항목 | 버튼 역할이 없습니다. 이런 항목이 하나뿐이면 이름과 선택 여부가 막대의 이름에 합쳐지고, 둘 이상이면 항목마다 따로 읽힙니다. | 역할이 없고, 선택 여부도 알리지 않습니다. |

랜드마크의 이름은 `semanticLabel`입니다. 주지 않으면 로케일의 기본 이름(영어 "Dock", 한국어 "독")을 씁니다.

### 키보드

| 키 | 동작 |
| --- | --- |
| `Tab` · `Shift+Tab` | 누를 수 있는 항목마다 한 번씩 멈춥니다. |
| `Enter` · `Space` | 포커스가 있는 항목의 `onPressed`를 부릅니다. |
| 화살표 | `Dock`은 따로 처리하지 않습니다. Flutter 네이티브 앱에서는 Flutter의 기본 단축키가 누른 방향으로 포커스를 옮깁니다. |

### 스크린 리더

랜드마크 이름, 항목 순서로 읽힙니다. 기본으로 항목 이름은 화면에 그린 라벨에서 옵니다.

### 포커스 관리

포커스는 누를 수 있는 항목마다 있고, 키보드로 옮기면 그 항목에 포커스 링이 보입니다. 막대는 포커스를 옮기거나 가두지 않습니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| 공통 | `xs` · `sm`과 `label`이 없는 항목은 라벨을 그리지 않아, 따로 붙이지 않으면 읽을 이름이 없습니다. 붙이려면 `icon`에서 Flutter는 `Icon`을 `Semantics(label: …)`로 감싸고, Jaspr Web은 `Icon`의 `attributes`에 `{'role': 'img', 'aria-label': …}`를 넘깁니다. |
| Flutter | 누를 수 있는 항목이 둘 이상이면 항목마다 이름과 동작이 없는 버튼 노드가 하나씩 더 생깁니다. 하나뿐이면 막대 자체가 버튼으로도 표시됩니다. |
| Flutter | 누를 수 없는 항목이 하나뿐이면 그 이름과 선택 여부가 막대의 이름에 합쳐집니다. |
| 공통 | 항목을 목록으로 묶지 않아 개수와 위치(예: 3개 중 2번째)를 알리지 않습니다. |
| Jaspr Web | 누를 수 없는 항목은 선택 여부를 알리지 않습니다. |
| Jaspr Web | 띄어 쓰지 않은 긴 영어 라벨은 항목 칸 밖으로 넘치고, `barMargin`의 좌우 여백만큼 막대가 부모 밖으로 넘칩니다. |

> 동작 줄이기 · 고대비 · 색 강제 모드 · 최소 터치 영역처럼 모든 컴포넌트에 걸리는 내용은 [접근성](/accessibility) 페이지가 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 항목 타입 | `CoreDockItemData<Widget>` | `CoreDockItemData<Component>` |
| 선택을 알리는 방법 | 선택됨(`selected`) | 누를 수 있는 항목의 `aria-current="page"` |
| `barMargin`의 좌우 | 막대가 안으로 들어옵니다. | 막대 폭은 그대로여서 부모 밖으로 넘칩니다. |
| `iconStyle`의 색 | 적용되지 않습니다. | 아이콘 색을 덮어씁니다. |
| 웹 전용 속성 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers` |

<a id="props-parameters"></a>

## API

`W`는 Flutter에서는 `Widget`, Jaspr Web에서는 `Component`입니다.

<a id="dock-생성자"></a>

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `items` | `List<CoreDockItemData<W>>` | 필수 | 항목. 넘긴 순서대로 놓습니다. |
| `size` | `CoreDockSize?` | `null` | `xs` · `sm` · `md` · `lg` · `xl`. 비우면 `md`입니다. |
| `semanticLabel` | `String?` | `null` | 내비게이션 랜드마크의 이름 |
| `dockStyle` | `CoreDockStyle?` | `null` | 겉모습 |

<a id="coredockitemdataw"></a>

### CoreDockItemData

- `icon` (`W`, 필수) — 아이콘
- `label` (`String?`, 기본 `null`) — 아이콘 아래 글자. `xs` · `sm`에서는 그리지 않습니다.
- `isActive` (`bool`, 기본 `false`) — 선택한 항목
- `onPressed` (`VoidCallback?`, 기본 `null`) — 누를 때 부릅니다. 비우면 누를 수 없습니다.

### 그 밖의 멤버

- `withStyle(CoreDockStyle patch)` — `dockStyle`에 `patch`를 합친 사본을 돌려줍니다.
- `copyWith(…)` — 바꾼 값으로 사본을 만듭니다.
- Web은 `id`(HTML id) · `classes` · `css` · `attributes` · `eventHandlers` 같은 HTML 속성도 받습니다.

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreDockStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `height` | `double?` | Minimum height of the dock bar, border included (logical px, pre-scaling). When null, falls back to [defaultsBySize] for the active [CoreDockSize]. |
| `padding` | `CoreEdgeInsets?` | Padding inside the bar's line. When null, falls back to the size's [defaultsBySize] entry. |
| `barRadius` | `CoreBorderRadius?` | The bar's own corners. When null, falls back to the size's [defaultsBySize] entry — 10 at `xs` and `sm`, 16 from `md` up. |
| `itemSpacing` | `double?` | Space between neighbouring apps (logical px, pre-scaling). When null, falls back to the size's [defaultsBySize] entry — 6 at `xs` and `sm`, 4 from `md` up. |
| `itemWidth` | `double?` | Fixed width of each app's cell (logical px, pre-scaling), or `null` for a cell as wide as its content. When null, falls back to the size's [defaultsBySize] entry — none at `xs` and `sm`, where the cell is its icon, and 48 · 56 · 64 from `md` up, where the cell carries a name. |
| `barMargin` | `CoreEdgeInsets?` | Space outside the bar. When null, falls back to [defaultBarMargin] — none, so the bar sits flush against the edge. |
| `backgroundColor` | `CoreColor?` | Dock bar background colour. |
| `borderColor` | `CoreColor?` | Colour of the line around the bar. |
| `borderWidth` | `double?` | Width of the line around the bar. When null, falls back to [defaultBorderWidth]. |
| `boxShadow` | `List<CoreShadowLayer>?` | The bar's shadow. When null, falls back to [defaultBoxShadow]; an empty list draws none. |
| `shadowBaseColor` | `CoreColor?` | Colour the [boxShadow] layers tint against. When null, falls back to [defaultShadowBaseColor]. |
| `activeColor` | `CoreColor?` | Colour of the active item's icon. The label's colour is in [activeLabelStyle]. |
| `inactiveColor` | `CoreColor?` | Colour of the inactive items' icons. The labels' colour is in [inactiveLabelStyle]. |
| `itemIconLabelGapStyle` | `CoreGapStyle?` | Gap slot between an item's icon and label. Forwarded straight to `Gap(gapStyle: …)` (Flutter) and to the label's `margin-top` (Web). Merges on top of [defaultItemIconLabelGapStyle]. |
| `labelTextStyle` | `CoreTextStyle?` | Item label text style override (applies to both active and inactive), laid over each state's own label style. `null` adds nothing — this field has no default of its own. |
| `activeLabelStyle` | `CoreTextStyle?` | Active-item label text style override. Merged on top of [defaultActiveLabelStyle]; [labelTextStyle] then layers on top of the result (applies to both states). |
| `inactiveLabelStyle` | `CoreTextStyle?` | Inactive-item label text style override. Merged on top of [defaultInactiveLabelStyle]; [labelTextStyle] then layers on top of the result (applies to both states). |
| `iconStyle` | `CoreIconStyle?` | Item icon style override (size + colour). |
| `clickableStyle` | `CoreClickableStyle?` | Style for the `Clickable` around each tappable dock item — press scale, focus ring, durations, disabled opacity. Laid over [defaultClickableStyle] and passed to the `Clickable` as is; it fills the remaining fields with its own defaults. |
| `indicatorColor` | `CoreColor?` | Fill of the plate drawn behind the active item's icon. When null, falls back to [defaultIndicatorColor]. `CoreColor.transparent` turns the plate off. |
| `indicatorRadius` | `CoreBorderRadius?` | Corners of the active plate. When null, falls back to the size's [defaultsBySize] entry — 8 at `xs` and `sm`, 10 from `md` up. |
| `indicatorPadding` | `CoreEdgeInsets?` | How far the active plate reaches past the icon row on each side. When null, falls back to the size's [defaultsBySize] entry. |
| `indicatorSpring` | `CoreMorphSpring?` | The tempo the plate travels between items at when the active item changes. When null, falls back to [defaultIndicatorSpring]. |

<!-- STYLE_TABLE:END -->

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="dock/related-navigation-bar" title="NavigationBar">

구역 사이를 옮기는 막대 · 옆줄 · 사이드바입니다.

</Card>
<Card demo="dock/related-bottom-action-bar" title="BottomActionBar">

화면 아래에서 흐름을 끝내는 행동 영역입니다.

</Card>
</Cards>

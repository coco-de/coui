---
title: OutlinedContainer
description: 테두리 · 모서리 · 여백 · 그림자 · 블러를 토큰으로 입혀 child 를 감싸는 박스 (다른 컴포넌트의 바탕 부품)
category: infra
platforms: [flutter, web]
related: [card, focus-outline, clickable]
tags: [infra, container, border, chrome]
template: v2
source: infra/outlined_container
---

# OutlinedContainer

<a id="live-preview"></a>
<a id="사용법"></a>

## 플레이그라운드

테두리 모양 · 두께, 모서리, 그림자, 채움을 바꿔 보고 코드를 복사하세요. 겉모습 값은 모두 `containerStyle` 하나에 담습니다.

<Playground component="outlined-container" />

`OutlinedContainer`는 `child`를 테두리 · 모서리 · 채움이 있는 상자로 감쌉니다. 안쪽 여백 · 그림자 · 배경 블러도 더할 수 있습니다. 다른 컴포넌트의 바탕이 되는 부품이라 선택 · 클릭 · 비활성 상태는 없습니다. 두 플랫폼은 같은 `CoreOutlinedContainerStyle` 필드와 기본값을 읽습니다.

안쪽 여백은 기본이 0입니다. 여백이 필요하면 `padding`을 정합니다.

```dart
OutlinedContainer(
  containerStyle: const CoreOutlinedContainerStyle(
    padding: CoreEdgeInsets.all(CoreSpace.space16),
  ),
  child: Text('테두리 컨테이너').bodyMedium,
)
```

CoUI의 여러 컴포넌트도 이 상자를 바탕으로 씁니다. 어떤 컴포넌트가 쓰는지는 플랫폼마다 다릅니다.

| 플랫폼 | 이 상자를 쓰는 컴포넌트(일부) | 자기 상자를 직접 그리는 컴포넌트(일부) |
| --- | --- | --- |
| Flutter | `Card` · `CardImage` · `Alert` · `Window` · `Stat` | `ChipInput` |
| Jaspr Web | `CardImage` · `Stat` · `DescriptionCard` · `CodeSnippet` | `Card` · `Alert` · `Window` · `ChipInput` |

## 구조

<Anatomy demo="outlined-container/anatomy">
<AnatomyItem part="container" name="Container">

채움 · 테두리 · 모서리 · 안쪽 여백 · 그림자를 맡는 상자입니다. 모두 `containerStyle`로 정합니다. 그림의 안쪽 여백은 24입니다.

</AnatomyItem>
<AnatomyItem part="label" side="top" name="child">

`child`에 넣은 콘텐츠입니다. 그림에서는 글 한 줄입니다.

</AnatomyItem>
</Anatomy>

상자는 `child`의 글자 모양이나 색을 정하지 않습니다. 채움을 진한 색으로 바꾸면 그 위의 글자 · 아이콘 색은 `child`에서 정합니다.

## 테두리

<Preview demo="outlined-container/borders" />

그림은 네 가지를 비교하기 쉽게 `borderWidth`를 2, `borderColor`를 `CoreColors.outline`으로 두었습니다. `none` 상자는 선이 없어 `primaryContainer`로 채웠습니다.

| `borderStyle` 값 | 그리는 선 |
| --- | --- |
| `solid` (기본) | 실선입니다. |
| `dashed` | 선 조각이 이어지는 점선입니다. 조각 길이는 `dashLength`(기본 3), 조각 사이는 `dashSpacing`(기본 2)입니다. |
| `dotted` | 지름이 `borderWidth`인 둥근 점입니다. 점 중심 사이는 두께의 두 배이고, `dashLength` · `dashSpacing`은 쓰지 않습니다. |
| `none` | 선을 그리지 않고 자리도 두지 않습니다. `borderWidth`나 `preserveTransparentBorder`를 적어도 같습니다. |

색이 완전히 투명한 테두리는 두께가 0이 되어 자리를 차지하지 않습니다. 상태에 따라 선을 나타내야 하고 그때 내용이 밀리면 안 된다면 `preserveTransparentBorder: true`로 두께만큼의 자리를 남깁니다.

```dart
OutlinedContainer(
  containerStyle: const CoreOutlinedContainerStyle(
    borderStyle: CoreOutlinedContainerBorderStyle.dashed,
    borderWidth: CoreStrokeWidth.stroke2,
    dashLength: 6,
    dashSpacing: 4,
    padding: CoreEdgeInsets.all(CoreSpace.space16),
  ),
  child: Text('점선 상자').bodyMedium,
)
```

`dashed` · `dotted` 선이 차지하는 자리와 모서리 모양은 플랫폼마다 다릅니다. [플랫폼 차이](#플랫폼-차이)를 보세요.

## 그림자

<Preview demo="outlined-container/elevations" />

| `elevation` 값 | 그림자 |
| --- | --- |
| `none` (기본) | 없습니다. |
| `soft` | `CoreShadow.sm` |
| `medium` | `CoreShadow.md` |
| `strong` | `CoreShadow.lg` |

- `boxShadow`로 그림자 층 목록을 직접 주면 `elevation` 대신 그 목록을 그립니다.
- 그림자 색의 바탕은 `shadowBaseColor`(기본 `CoreColors.shadow`)입니다. 다크 테마는 그림자를 더 진하게 그리고, `shadowStrengthens: false`면 층에 적은 진하기를 그대로 씁니다.
- 컨트롤에 그림자를 넣는 서페이스 스타일(neo-brutalism)에서는 `elevation`이 `none`인 상자에도 그 그림자가 붙습니다. 그림자를 확실히 없애려면 `boxShadow: const []`를 줍니다.

<a id="동작-스펙-behavior"></a>

## 겉모습 전환

`duration`을 0보다 크게 주면 겉모습이 바뀔 때 그 시간 동안 이어서 바뀝니다. 두 플랫폼 모두 `CoreEasing.move` 곡선을 씁니다. 기본값은 `Duration.zero`라 컴포넌트는 전환을 걸지 않습니다. 이때 Flutter는 바로 바뀝니다. Jaspr Web은 `CoUIWeb`의 테마 전환(`enableThemeAnimation`, 기본 켜짐)이 걸려 배경색 · 테두리 색 · 그림자가 150ms 동안 바뀝니다. `surfaceStyle`을 따로 고르지 않은 상자는 테두리 두께 · 모서리도 같습니다. 이 설정을 끄거나 동작 줄이기를 켜면 바로 바뀝니다.

```dart
OutlinedContainer(
  containerStyle: CoreOutlinedContainerStyle(
    borderColor: CoreColor.token(
      selected ? CoreColors.primary : CoreColors.outlineVariant,
    ),
    duration: const Duration(milliseconds: CoreDuration.normal),
    padding: const CoreEdgeInsets.all(CoreSpace.space16),
  ),
  child: child,
)
```

| 플랫폼 | 이어서 바뀌는 것 |
| --- | --- |
| Flutter | 배경색 · 그라디언트 · 실선 테두리 · 모서리 · 바깥 그림자(채움이 불투명할 때) · `width` · `height` · 안쪽 여백 |
| Jaspr Web | `background-color` · `border-color` · `border-width` · `border-radius` · `box-shadow` · `width` · `height` |

Flutter의 `dashed` · `dotted` 선은 바로 바뀝니다. Web의 점선 색은 위의 테마 전환을 따릅니다. Web은 안쪽 여백과 그라디언트가 바로 바뀝니다.

동작 줄이기가 켜져 있으면 500ms 이하의 전환은 없애고 바로 바꿉니다. 그보다 긴 시간은 그대로 둡니다.

<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

임의의 `child`에 테두리와 바탕만 얹어 직접 조합할 때 씁니다. 제목 · 본문 · 미디어 · 액션 슬롯을 가진 완성된 콘텐츠 카드가 필요하면 [Card](/components/card)를 고릅니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 제목 · 본문 · 미디어 · 액션 슬롯이 있는 카드 | [Card](/components/card) |
| 상자 전체를 눌러 동작시켜야 할 때 | [Clickable](/components/clickable) |
| 포커스를 받은 대상을 표시할 때 | [FocusOutline](/components/focus-outline) |
| 타이틀 바가 있는 창 틀 | [WindowPanel](/components/window-panel) |
| 흐름을 멈추고 확인을 받을 때 | [Dialog](/components/dialog) |

<a id="do"></a>

### 겉모습은 containerStyle 하나로

배경 · 테두리 · 모서리 · 안쪽 여백 · 그림자 · 블러는 모두 `containerStyle`로 바꿉니다. 바깥에 다른 `Container`나 `<div>`를 두고 같은 겉모습을 덧그리면 상자가 이중으로 그려집니다.

<Split>

<Code language="dart" title="이렇게 하세요">
OutlinedContainer(
  containerStyle: const CoreOutlinedContainerStyle(
    borderRadius: CoreBorderRadius.all(CoreRadius.radius12),
    padding: CoreEdgeInsets.all(CoreSpace.space16),
  ),
  child: Text('내용').bodyMedium,
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 여백을 주려고 상자를 한 겹 더 두면 테두리가 두 줄이 됩니다.
OutlinedContainer(
  containerStyle: const CoreOutlinedContainerStyle(
    padding: CoreEdgeInsets.all(CoreSpace.space16),
  ),
  child: OutlinedContainer(
    containerStyle: const CoreOutlinedContainerStyle(
      borderRadius: CoreBorderRadius.all(CoreRadius.radius12),
    ),
    child: Text('내용').bodyMedium,
  ),
)
</Code>

</Split>

<a id="dont"></a>

### 영역의 뜻은 직접 붙이기

`OutlinedContainer`는 겉모습만 그립니다. role도 이름도 포커스 대상도 만들지 않습니다.

```dart
// 이렇게 하지 마세요. 상자만으로는 대화상자나 영역으로 알려지지 않습니다.
OutlinedContainer(
  child: importantDialogContent,
)
```

영역의 이름이나 뜻이 필요하면 Flutter는 `Semantics`로 감싸고, Web은 `attributes`로 붙입니다. 대화상자는 [Dialog](/components/dialog)를 씁니다. 포커스 표시가 필요하면 [FocusOutline](/components/focus-outline)을 함께 씁니다.

<Split>

<Code language="dart" title="Flutter — 이름 붙이기">
Semantics(
  container: true,
  label: '주문 요약',
  child: OutlinedContainer(
    containerStyle: const CoreOutlinedContainerStyle(
      padding: CoreEdgeInsets.all(CoreSpace.space16),
    ),
    child: summary,
  ),
)
</Code>

<Code language="dart" title="Web — 이름 있는 영역 만들기">
OutlinedContainer(
  containerStyle: const CoreOutlinedContainerStyle(
    padding: CoreEdgeInsets.all(CoreSpace.space16),
  ),
  attributes: const {
    'role': 'region',
    'aria-label': '주문 요약',
  },
  child: summary,
)
</Code>

</Split>

## 배치

크기는 `containerStyle`의 `width` · `height`로 정합니다. 단위는 논리 px이고, 정하지 않으면 부모와 `child`를 따릅니다.

| 상황 | Flutter | Jaspr Web |
| --- | --- | --- |
| 크기를 정하지 않음 | 부모 제약 안에서 `child` 크기를 따릅니다. 부모가 크기를 강제하면 그 크기가 됩니다. | `display`를 따로 정하지 않은 `<div>`라 CSS 배치를 따릅니다. 블록 흐름에서는 부모 폭을 채우고, 가로 flex 부모 안에서는 늘어나게 정하지 않으면 내용 폭이 됩니다. |
| `width` · `height`를 정함 | 그 크기로 놓되 부모 제약을 넘지 않습니다. | CSS `width` · `height`를 `rem`으로 씁니다. |
| `child`가 없음 | 크기를 정하지 않은 축은 부모가 허락하는 만큼 늘어납니다. 길이 제한이 없는 축에서는 테두리와 여백만 남습니다. | 내용이 없는 `<div>`입니다. |

- `clipBehavior`의 기본값은 `antiAlias`입니다. `child`가 상자의 둥근 모서리 밖으로 나가지 않게 자릅니다. `none`이면 자르지 않습니다. Web은 `hardEdge` · `antiAlias` · `antiAliasWithSaveLayer`를 모두 `overflow: hidden`으로 그립니다.
- 시작 쪽과 끝 쪽 여백이 달라야 하면 `CoreEdgeInsets.directional(start: …, end: …)`를 씁니다. 두 플랫폼 모두 글 읽는 방향을 따릅니다.
- Web의 루트 `<div>`에는 `min-width: 0`이 붙어, flex 부모 안에서 내용 폭보다 좁게 줄어들 수 있습니다.

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

겉모습과 크기 값은 `containerStyle`(`CoreOutlinedContainerStyle`) 하나에 담습니다. 생성자의 `refraction`과 `role`은 [표면 재질](#표면-재질)과 [굴절](#굴절)에서 다룹니다.

### 기본값

| 필드 | 기본값 |
| --- | --- |
| `backgroundColor` | `CoreColors.surface` |
| `borderColor` | `CoreColors.outlineVariant` |
| `borderWidth` | 1 |
| `borderStyle` | `solid` |
| `borderRadius` | 16 (`CoreRadius.radius16`) |
| `padding` | 0 |
| `elevation` | `none` |
| `shadowBaseColor` | `CoreColors.shadow` |
| `shadowStrengthens` | `true` |
| `clipBehavior` | `antiAlias` |
| `duration` | `Duration.zero` |
| `dashLength` · `dashSpacing` | 3 · 2 |
| `preserveTransparentBorder` | `false` |
| `width` · `height` | 비움. 부모와 `child`를 따릅니다. |
| `backgroundGradient` · `boxShadow` | 비움. 각각 단색 `backgroundColor`와 `elevation`을 씁니다. |
| `surfaceStyle` · `surfaceOpacity` · `surfaceBlur` | 비움. 둘러싼 테마의 재질을 따릅니다. |

### 값이 정해지는 순서

뒤로 갈수록 우선하고, 필드마다 따로 합칩니다.

```text
CoreOutlinedContainerStyle.defaultXxx           // 디자인 시스템 기본값
  → CoreComponentTheme.outlinedContainer.style  // 앱 테마
  → containerStyle                              // 상자 하나
```

앱 테마의 값은 이 상자를 바탕으로 쓰는 컴포넌트에도 닿습니다. 그 컴포넌트가 따로 정하지 않은 필드에 적용됩니다. 어떤 컴포넌트가 쓰는지는 플랫폼마다 다릅니다([플레이그라운드](#플레이그라운드) 아래 표).

<Code language="dart" title="앱 전체 기본값 바꾸기">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: const CoreComponentTheme(
    outlinedContainer: CoreOutlinedContainerTheme(
      style: CoreOutlinedContainerStyle(
        borderRadius: CoreBorderRadius.all(CoreRadius.radius8),
      ),
    ),
  ),
)
</Code>

### 채움과 배경 블러

`surfaceOpacity`는 채움의 진하기를 줄이고, `surfaceBlur`는 상자 뒤에 보이는 화면을 흐리게 합니다. 블러는 뒤가 비쳐야 눈에 보이므로 `surfaceOpacity`를 1보다 작게 두거나 반투명한 색을 함께 씁니다.

두 값을 어떻게 적어도 유리 재질 자체는 없어지지 않습니다. 빛띠와 테두리 숨김은 남으므로, 유리 테마 안에서 불투명한 면이 필요하면 `surfaceStyle: CoreSurfaceStyleId.defaultStyle`을 씁니다([표면 재질](#표면-재질)).

```dart
OutlinedContainer(
  containerStyle: const CoreOutlinedContainerStyle(
    surfaceOpacity: 0.6,
    surfaceBlur: 8,
    padding: CoreEdgeInsets.all(CoreSpace.space16),
  ),
  child: Text('뒤가 비치는 상자').bodyMedium,
)
```

유리 재질 위에서 두 값이 적용되는 방식은 플랫폼마다 다릅니다([플랫폼 차이](#플랫폼-차이)).

### 빠른 덮어쓰기

이미 만든 `OutlinedContainer`에 값을 덧붙일 수 있습니다. 생성자의 `containerStyle`에 합치는 것과 같고, 겹치는 필드는 뒤에 붙인 값이 이깁니다.

<Preview demo="outlined-container/chain" />

<Split>

<Code language="dart" title="토큰 이름 getter">
OutlinedContainer(
  containerStyle: const CoreOutlinedContainerStyle(
    padding: CoreEdgeInsets.all(CoreSpace.space16),
  ),
  child: Text('테두리 컨테이너').bodyMedium.onPrimary,
).radius8.primary
</Code>

<Code language="dart" title="값을 받는 메서드">
OutlinedContainer(
  child: Text('직접 지정').bodyMedium,
)
    .contentPadding(
      const CoreEdgeInsets.symmetric(
        horizontal: CoreSpace.space24,
        vertical: CoreSpace.space8,
      ),
    )
    .borderColor(const CoreColor.token(CoreColors.tertiary))
    .borderWidth(CoreStrokeWidth.stroke2)
</Code>

</Split>

| 쓰는 법 | 바꾸는 값 |
| --- | --- |
| `withStyle(patch)` | `patch`에 적은 필드를 `containerStyle`에 합칩니다. |
| `contentPadding(value)` | `padding` |
| `borderColor(value)` | `borderColor` |
| `borderWidth(value)` | `borderWidth` |
| `backgroundColor(value)` | `backgroundColor` |
| `.radius0` · `.radius2` · `.radius4` · `.radius6` · `.radius8` · `.radius10` · `.radius12` · `.radius14` · `.radius16` · `.radius20` · `.radius24` · `.radius28` · `.radius32` · `.radius36` · `.radius40` · `.radius48` · `.radius56` · `.radius64` · `.radius9999` | `borderRadius`. 이름의 숫자가 `CoreRadius` 단계입니다. |
| `.primary` · `.secondary` · `.tertiary` · `.surface` · `.surfaceContainer` · `.error` · `.success` · `.warning` · `.info` · `.outline` · `.transparent` | `backgroundColor`. 이름과 같은 색입니다. |

색 이름 getter는 배경만 바꿉니다. `.outline`도 테두리를 바꾸는 것이 아니라 배경을 `CoreColors.outline`으로 칠합니다. 글자 색은 `child`에서 맞춥니다.

<a id="표면-재질-material-override"></a>

### 표면 재질

표면의 재질(반투명 채움 · 배경 블러 · 채도 · 배경 어둡힘 · 가장자리 빛띠 · 굴절, 그리고 앱이 켠 서리와 몸체 음영)은 평소 테마의 [서페이스 스타일](/guides/surface-styles)이 모든 표면에 한 번에 정합니다. `containerStyle.surfaceStyle`은 **이 상자 하나**의 재질만 바꿉니다.

| 값 | 결과 |
| --- | --- |
| `CoreSurfaceStyleId.defaultStyle` | 유리 테마 안의 불투명한 면입니다. 평소의 외곽선이 남습니다. |
| `CoreSurfaceStyleId.liquidGlass` | 불투명 테마 안의 유리 면입니다. |
| 그 밖의 스타일 | 지금은 따로 가진 재질이 없어 불투명한 면이 됩니다. 그 스타일의 색 · 모서리 · 선 두께 · 그림자 모양은 따라오지 않습니다. |
| `null` | 둘러싼 재질을 그대로 씁니다. |

팔레트 · 타이포 · 밀도와 모서리 · 선 두께 같은 모양은 둘러싼 테마 그대로입니다.

```dart
OutlinedContainer(
  containerStyle: const CoreOutlinedContainerStyle(
    surfaceStyle: CoreSurfaceStyleId.defaultStyle,
  ),
  child: Text('불투명한 면'),
)
```

- 유리 재질은 가장자리를 빛띠로 그려 평소 테두리 색을 숨깁니다. `borderColor`를 직접 적어도 같고, 두께만큼의 자리는 남습니다. 고대비 설정에서는 선이 다시 보입니다. Web의 `dashed` · `dotted` 선은 숨지 않습니다.
- 투명도 줄이기와 고대비 설정은 `surfaceStyle`로 고른 재질에도 적용됩니다. Web은 기기 설정을 읽습니다. Flutter의 투명도 줄이기는 앱이 `CoUIApp(reduceTransparency: true)`로 알려 줘야 합니다. `containerStyle`에 직접 적은 값이 어떻게 되는지는 [알려진 제약](#알려진-제약)을 보세요.
- `role`(`CoreSurfaceRole`)은 이 상자가 본문 흐름의 면(`content`, 기본)인지, 오버레이 · 내비게이션 · 툴바처럼 콘텐츠 위에 뜨는 면(`functional`)인지 알려 줍니다. 두 경우에 다른 재질을 두는 테마에서만 겉모습이 달라집니다. 지금 함께 제공되는 서페이스 스타일은 두 값에 같은 재질을 씁니다.
- Flutter의 [Card](/components/card)는 이 상자를 바탕으로 쓰며 자기 스타일의 `surfaceStyle`을 그대로 넘깁니다. Web의 `Card`는 이 상자를 쓰지 않고, 자기 루트에 같은 방식으로 재질을 고릅니다.

### 굴절

`refraction`은 이 상자 하나의 굴절 요청(`CoreSurfaceRefraction`)입니다. 필수 값은 휘는 띠의 폭인 `bezel` 하나이고, 짧은 변에 대한 비율로 0보다 크고 0.5 이하입니다. 띠가 빛을 휘는 법칙은 요청의 `model`(`snell` 기본 · `paraxial`)에 담습니다. `refraction`을 비우면 재질이 가진 굴절을 따르고, 직접 주면 그 값이 이깁니다.

```dart
OutlinedContainer(
  refraction: const CoreSurfaceRefraction(
    bezel: 0.2,
    model: CoreRefractionModel.paraxial,
  ),
  containerStyle: const CoreOutlinedContainerStyle(
    surfaceStyle: CoreSurfaceStyleId.liquidGlass,
    padding: CoreEdgeInsets.all(CoreSpace.space16),
  ),
  child: Text('유리 면').bodyMedium,
)
```

굴절은 요청이라서, 아래 조건이 맞지 않으면 표면은 휘지 않고 나머지 재질만 그립니다.

- 상자에 뒤를 흐리는 처리가 있어야 합니다. 재질에 블러가 있거나 `surfaceBlur`가 0보다 커야 합니다. 불투명한 기본 재질에 `refraction`만 주면 아무것도 휘지 않습니다.
- 실행 환경이 굴절을 그릴 수 있어야 합니다.
- Web의 굴절은 브라우저에서만 붙습니다. 서버가 그린 마크업에는 없습니다.

앱의 서페이스 스타일을 따르는 표면을 모두 같은 법칙으로 휘게 하려면 `surfaceTuning`의 `refractionModel`로 정합니다. 두 법칙은 [서페이스 스타일의 튜닝 표](/guides/surface-styles#튜닝)에 있습니다. `surfaceStyle`을 따로 고른 상자에 이 값이 닿는지는 [플랫폼 차이](#플랫폼-차이)를 보세요.

Flutter에서 `refraction`을 직접 준 상자의 굴절 요청은 [품질 적응](/guides/surface-styles#품질-적응) 단계를 따르지 않습니다. 스타일이 아니라 직접 정한 값이기 때문입니다. 다만 `solid` 단계에서는 재질의 블러가 빠지므로, 따로 흐림이 없는 상자는 휠 대상도 없어집니다. Flutter는 `surfaceBlur`까지 직접 준 상자라면 `solid`에서도 흐림을 그립니다. Web은 유리 재질이 적용된 상자라면 직접 준 `surfaceBlur`도 `solid`에서 꺼집니다.

<a id="접근성-accessibility"></a>

## 접근성

겉모습만 그리는 상자라 접근성 트리에 자기 의미를 더하지 않습니다. 보조 기술에는 `child`의 정보가 전달됩니다.

### 역할

자체 role이 없습니다.

| 플랫폼 | 내용 |
| --- | --- |
| Flutter | 상자를 감싸는 `Semantics`가 없습니다. 점선과 빛띠를 그리는 `CustomPaint`는 의미 노드를 만들지 않습니다. |
| Jaspr Web | 루트 `<div>`에 `role`이나 `aria-*`를 스스로 붙이지 않고, 직접 넘긴 `attributes`만 붙입니다. `dashed` · `dotted` 선을 그리는 `<svg>`에는 `aria-hidden="true"`를 붙입니다. |

landmark · region · group · `aria-label` 중 어느 것도 두 플랫폼에서 자동으로 생기지 않습니다. 보조 기술로는 이 상자의 경계를 알 수 없으므로, 이름이나 영역의 뜻이 필요하면 [직접 붙입니다](#영역의-뜻은-직접-붙이기). 생성자의 `role`(`CoreSurfaceRole`)은 재질을 고르는 값이며 접근성 role이 아닙니다.

### 키보드

없음. 처리하는 키가 없습니다. Web은 `eventHandlers`로 넘긴 처리기를 루트 `<div>`에 붙일 뿐, 스스로 설치하는 처리기가 없습니다.

### 스크린 리더

없음. 상자가 스스로 안내하는 것은 없고, `child`의 내용은 그대로 읽힙니다. 채움 · 그림자 · 테두리 모양은 읽히지 않습니다. 두 플랫폼 모두 `dashed` · `dotted` 선 장식은 접근성 트리에 들어가지 않고 `child`는 남습니다.

### 포커스 관리

없음. 상자는 포커스를 받지 않고 어느 플랫폼에서도 Tab 정지점이 되지 않습니다. Flutter에는 `FocusNode` · `Focus` · `autofocus`가 없고 Web에는 `tabindex`가 없습니다. 안에 둔 컨트롤의 포커스는 그 컨트롤을 따릅니다. 포커스 링도 그리지 않습니다. 스타일에 포커스 링 필드가 없으므로 [FocusOutline](/components/focus-outline)을 함께 씁니다.

### 알려진 제약

- **role · 이름 · 설명 · 포커스가 모두 없습니다.** 이 상자를 region · group · dialog로 알려야 한다면 직접 붙여야 합니다. 속성만 붙여서는 대화상자의 포커스 이동이나 닫기 동작이 생기지 않으므로, 대화상자는 [Dialog](/components/dialog)를 씁니다.
- **붙이는 방법이 플랫폼마다 다릅니다.** Web은 `attributes`로 `role` · `aria-*`를 더하고, Flutter는 `Semantics`로 감쌉니다.
- **테두리와 채움으로 나타낸 상태는 전해지지 않습니다.** 선택 · 오류 같은 상태를 테두리 색이나 모양만으로 알리지 말고, 글이나 안쪽 컨트롤의 상태로도 알립니다.
- **전환을 알리지 않습니다.** `aria-busy`나 live region 처리가 없고, Flutter의 겉모습 전환도 보조 기술에 아무것도 알리지 않습니다. 동작 줄이기에서의 전환 시간은 [겉모습 전환](#겉모습-전환)에, 컴포넌트를 가로지르는 기준은 [전역 접근성 축](/accessibility)에 있습니다.
- **직접 적은 투명도와 블러는 투명도 줄이기와 따로 움직입니다.** Flutter는 직접 적은 `surfaceOpacity` · `surfaceBlur`를 그대로 씁니다. Web에서도 직접 적은 `surfaceOpacity`가 남을 수 있고, `surfaceBlur`는 유리 재질이 적용된 상자에서는 꺼지고 불투명한 기본 재질에서는 남습니다. 투명도 줄이기를 지켜야 하는 상자는 두 값을 직접 적지 말고 재질에 맡깁니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

스타일 필드와 기본값은 같고, 그리는 방식과 재질을 합치는 방식이 다릅니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 그리는 방식 | `AnimatedContainer` 두 겹(바깥은 채움 · 테두리 · 크기, 안은 여백 · 자르기) | 루트 `<div>` 하나와 Tailwind 클래스 · 인라인 CSS |
| 크기를 정하지 않음 | 부모 제약 안에서 `child` 크기 | `<div>`의 CSS 배치. 블록 흐름에서는 부모 폭 |
| 겉모습 전환 | `AnimatedContainer`. 안쪽 여백과 그라디언트도 전환. `duration`이 0이면 바로 바뀜 | 루트의 CSS 전환. 안쪽 여백과 그라디언트는 바로 바뀜. `duration`이 0이어도 `CoUIWeb`의 테마 전환이 색 · 그림자에 걸림 |
| `dashed` · `dotted` 선 | `CustomPaint` 레이어 | `aria-hidden` SVG 레이어 |
| `dashed` · `dotted` 선의 자리 | 선 색이 보이면 `child`가 두께만큼 안으로 들어갑니다. | 기본값이면 자리를 두지 않아 `child`가 두께만큼 밀리지 않습니다. `preserveTransparentBorder: true`면 `child`가 두께만큼 밀리지만, 선은 남긴 자리의 안쪽에 그립니다. 상자 가장자리에서 두께만큼 들어와 보이고, 안쪽 여백이 두께보다 작으면 `child`와 겹칩니다. |
| 네 모서리 값이 서로 다른 `dashed` · `dotted` | 선이 네 모서리 값을 따릅니다. | 선은 `topLeft` 값 하나로 네 모서리를 그립니다. 상자의 모서리는 네 값을 따릅니다. |
| 유리 재질의 `dashed` · `dotted` | 테두리 색과 함께 숨습니다. | 선이 계속 보입니다. |
| 표면 흐림 | `SurfaceBlur`(`BackdropFilter`) 레이어 | 루트의 CSS `backdrop-filter` |
| 유리 재질에서 `surfaceOpacity` | 재질의 채움 진하기를 이 값으로 바꿉니다. | 기본 배경에서는 재질의 채움 진하기에 이 값을 곱합니다. |
| 유리 재질에서 `surfaceBlur` | 블러 반경만 바뀝니다. 0이면 뒤를 흐리는 처리 전체가 빠집니다. 굴절을 못 그려 `fallbackBlurAdd`가 더해지는 환경에서는 그만큼의 블러가 남습니다. | 0보다 크면 재질이 정한 `backdrop-filter` 목록(블러 · 채도 · 어둡힘 등) 대신 직접 적은 `blur()`가 쓰입니다. 0이면 아무것도 쓰지 않아 재질의 블러가 남습니다. |
| 유리 안에 둔 `surfaceStyle: liquidGlass` 상자 | 안쪽 상자는 배경 블러 없이 그립니다(`surfaceBlur`를 직접 주지 않으면 굴절도 없습니다). | 배경 블러가 남습니다. |
| 굴절을 못 그릴 때의 `fallbackBlurAdd` | 블러가 있으면 그 값만큼 더합니다. | 쓰지 않습니다. |
| 재질 오버라이드 | `surfaceStyle`의 재질을 상자가 직접 그립니다. | 루트가 문서 표지 대신 `coui-material-surface coui-material-<id>` 클래스를 달아 그 프리셋의 규칙만 받습니다. |
| `surfaceStyle`과 앱의 튜닝 | 튜닝하지 않은 프리셋 재질을 씁니다. `CoUIApp(surfaceTuning:)`은 닿지 않습니다. | `ThemeConfig(surfaceTunings:)`에 그 스타일로 적은 값이 적용됩니다. |
| 서브트리 단위 재질 | `SurfaceTheme` | 대응 없음. 상자마다 `surfaceStyle`을 정합니다. |
| 품질 적응 | 앱 루트의 `adaptiveQuality`가 정한 단계에 맞춰 재질이 줄어듭니다. 상자가 단계를 직접 읽지는 않습니다. | 문서 속성 `data-coui-quality`를 스타일시트(`solid`의 불투명 채움)와 굴절을 붙이는 런타임(`noRefraction`에서 재질의 굴절을 뗌)이 읽습니다. |
| 크기 단위 | 여백 · 모서리 · 테두리 두께 · 점선 길이에 테마의 크기 배율을 곱합니다. `width` · `height`에는 곱하지 않습니다. | `width` · `height`를 `rem`으로 써 브라우저의 루트 글자 크기를 따릅니다. |
| 접근성 정보 더하기 | `Semantics`로 감쌉니다. | 루트의 `attributes`로 전달합니다. |
| 웹 전용 파라미터 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers` |

<a id="props"></a>
<a id="props-parameters"></a>

## API

`W`는 Flutter의 `Widget`, Web의 `Component`를 뜻하는 위젯 슬롯의 타입입니다. 이 컴포넌트에는 값 변경 콜백이 없습니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `W?` | `null` | 상자 안에 놓는 콘텐츠입니다. |
| `containerStyle` | `CoreOutlinedContainerStyle?` | `null` | 배경 · 테두리 · 모서리 · 여백 · 그림자 · 블러 · 크기 · 전환 · 자르기를 한 곳에서 바꾸는 값 묶음입니다. |
| `refraction` | `CoreSurfaceRefraction?` | `null` | 표면 굴절 요청입니다. `model`에 띠가 빛을 휘는 법칙(`snell` 기본 · `paraxial`)을 담습니다. |
| `role` | `CoreSurfaceRole` | `CoreSurfaceRole.defaultRole` | 표면 재질을 고를 때 쓰는 역할입니다. 접근성 role이 아닙니다. 기본값은 `content`입니다. |

### Web 전용 파라미터

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `id` | `String?` | `null` | 루트 `<div>`의 HTML id입니다. |
| `classes` | `String?` | `null` | 루트 `<div>`에 더할 CSS 클래스입니다. |
| `css` | `Styles?` | `null` | 루트 `<div>`의 인라인 스타일입니다. |
| `attributes` | `Map<String, String>?` | `null` | 루트 `<div>`의 HTML 속성입니다. `role` · `aria-*`도 여기에 적습니다. |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | `null` | 루트 `<div>`의 DOM 이벤트 처리기입니다. |

### 그 밖의 멤버

- `withStyle(patch)`: `containerStyle`에 `patch`를 합친 사본을 돌려줍니다. `child`, `refraction`, `role`은 그대로입니다. 짧은 메서드와 getter는 [빠른 덮어쓰기](#빠른-덮어쓰기)에 있습니다.
- `copyWith(...)`(Web 전용): `child` · `containerStyle` · `refraction` · `role` · `key`와 웹 전용 파라미터를 바꾼 사본을 만듭니다. `classes`는 기존 값에 덧붙입니다.
- 테마 자리는 `CoreComponentTheme.outlinedContainer`(`CoreOutlinedContainerTheme?`)이고, `style` 하나를 가집니다.

### 값 목록

- `CoreOutlinedContainerBorderStyle`: `solid`(기본) · `dashed` · `dotted` · `none`
- `CoreOutlinedContainerElevation`: `none`(기본) · `soft` · `medium` · `strong`
- `CoreClipBehavior`: `none` · `hardEdge` · `antiAlias`(기본) · `antiAliasWithSaveLayer`
- `CoreSurfaceRole`: `content`(기본) · `functional`

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreOutlinedContainerStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `surfaceStyle` | `CoreSurfaceStyleId?` | Material override for this surface; null inherits the surrounding material. |
| `backgroundColor` | `CoreColor?` | Background fill colour override. |
| `backgroundGradient` | `CoreGradient?` | Background gradient fill override — painted instead of [backgroundColor] when set. The border and the shadow are unaffected; [surfaceOpacity] scales every stop's alpha. |
| `clearBackgroundGradient` | `bool` | Whether this style explicitly removes a gradient from a lower layer. A higher-priority gradient can still replace this fill. |
| `borderColor` | `CoreColor?` | Border colour override. |
| `borderRadius` | `CoreBorderRadius?` | Border radius override. |
| `borderWidth` | `double?` | Border width override (logical px, pre-scaling). |
| `preserveTransparentBorder` | `bool?` | Whether a fully transparent border still reserves its stated width. |
| `borderStyle` | `CoreOutlinedContainerBorderStyle?` | Border style override (solid / dashed / dotted / none). |
| `dashLength` | `double?` | Dash segment length when [borderStyle] is dashed (logical px). `null` → [defaultDashLength]. |
| `dashSpacing` | `double?` | Gap between dash segments (logical px). `null` → [defaultDashSpacing]. |
| `elevation` | `CoreOutlinedContainerElevation?` | Shadow elevation override. When [boxShadow] is also set, [boxShadow] wins. |
| `boxShadow` | `List<CoreShadowLayer>?` | Explicit shadow stack, overriding the [elevation]-derived one. |
| `shadowBaseColor` | `CoreColor?` | Shadow base colour override — the tint every layer of the shadow stack is drawn in, each layer's own opacity scaling its alpha. `null` defers to [defaultShadowBaseColor]. |
| `shadowStrengthens` | `bool?` | Whether a dark theme strengthens the stack this style states — the [boxShadow] or the [elevation] preset — by `CoreShadow.darkStrength` (capped at 1). `null` defers to [defaultShadowStrengthens]. |
| `padding` | `CoreEdgeInsets?` | Inner padding override. Falls back to [defaultPadding] when null. |
| `surfaceOpacity` | `double?` | Background opacity multiplier (0.0 – 1.0). Multiplied into the alpha channel of [backgroundColor]. |
| `surfaceBlur` | `double?` | Backdrop blur sigma (logical px). When > 0, applies a `BackdropFilter` (Flutter) / `backdrop-filter: blur` (Web). |
| `width` | `double?` | Explicit width override (logical px). |
| `height` | `double?` | Explicit height override (logical px). |
| `duration` | `Duration?` | How long changes to the container's look (color / radius / width / height) animate. `null` or [Duration.zero] means no animation. |
| `clipBehavior` | `CoreClipBehavior?` | Clip behaviour override. |

<!-- STYLE_TABLE:END -->

<Note>

`duration` 설명에는 색 · 모서리 · 너비 · 높이만 있지만 테두리와 그림자도 전환 대상이고, Flutter는 안쪽 여백도 전환합니다. 플랫폼별 범위는 [겉모습 전환](#겉모습-전환)에 있습니다. `surfaceOpacity` · `surfaceBlur`가 유리 재질과 합쳐지는 방식은 [플랫폼 차이](#플랫폼-차이)에 있습니다.

</Note>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="outlined-container/related-card" title="Card" href="/components/card" more="문서 보기">

`media` · `header` · `body` · `footer` 슬롯을 가진 콘텐츠 카드입니다.

</Card>
<Card demo="outlined-container/related-focus-outline" title="FocusOutline" href="/components/focus-outline" more="문서 보기">

`focused`가 `true`일 때 `child` 둘레에 포커스 링을 그립니다.

</Card>
</Cards>

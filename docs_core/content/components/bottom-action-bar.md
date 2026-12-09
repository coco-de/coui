---
title: BottomActionBar
description: 화면 아래에 두는 행동 영역입니다. 흐름을 끝내는 버튼 하나 또는 둘과 그 위의 짧은 안내를 놓습니다.
category: layout
platforms: [flutter, web]
related: [scaffold, button, dock, app-bar, page-header]
tags: [layout, action, bottom, footer]
template: v2
source: layout/bottom_action_bar
---

# BottomActionBar

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

배치, 안내, 보조 행동, 위쪽 선을 바꿔 보세요.

<Playground component="bottom-action-bar" />

<a id="구조-anatomy"></a>

## 구조

부분 이름은 위젯 슬롯 이름과 같고, Figma [`❖ BottomActionBar`](https://www.figma.com/design/9FgsLhiWz0aLsVqcoI6nYJ/CoUI---Cocode-Design-System-v1.0)와 맞춥니다. 위에서 아래로 위쪽 선, 안내, 행동 순서이고, 바의 면은 기기의 아래 안전 영역 밑까지 칠해집니다.

<Anatomy demo="bottom-action-bar/anatomy">
<AnatomyItem part="container" name="Container">

바의 면입니다. 위쪽 가장자리에 한 줄(`showDivider`)을 긋고, 좌우 20 · 위아래 12의 여백을 둡니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=description]" side="right" name="description">

행동 위의 짧은 안내. 기본 글자는 `bodySmall` · `onSurfaceVariant`이고 가운데 정렬입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=primary]" side="left" name="primaryAction">

흐름을 끝내는 `Button`. 세로 배치에서는 맨 위, 한 줄 배치에서는 맨 끝에 놓입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=secondary]" side="right" name="secondaryAction">

주 행동의 조용한 대안. `vertical`에서는 주 행동 아래, `horizontal` · `weighted` · `icon`에서는 맨 앞에 놓입니다. `summary` · `summaryCompact`에서는 그리지 않습니다.

</AnatomyItem>
</Anatomy>

### Figma 속성 대응

| Figma | 코드 | 비고 |
| --- | --- | --- |
| `Layout` | `layout` | 이름이 같은 여섯 값 |
| `Show secondary` | `secondaryAction != null` | |
| `Show description` | `description != null` | |
| `Show divider` | `showDivider` | |
| `Primary action` · `Secondary action` | `primaryAction` · `secondaryAction` | `Secondary action`의 기본값은 `horizontal` · `weighted`에 쓰는 `secondary` `xl` 버튼입니다. `vertical`의 `ghost` `lg`와 `icon`의 정사각 버튼은 인스턴스에서 바꿉니다. 코드에서는 버튼의 모양과 크기를 직접 정합니다. |
| `Description` | `description` | 코드는 글자 대신 위젯을 받습니다. |
| `Summary label` · `Summary value` | `summaryLabel` · `summaryValue` | `summary` · `summaryCompact`에서만 그립니다. |

<a id="변형-variants"></a>

## Variant

`layout`은 행동을 놓는 방식을 정합니다. 기본은 `vertical`입니다.

<a id="layout-vertical"></a>

<VariantRow wide name="vertical" component="bottom-action-bar" props="layout=vertical;description;secondary;divider">

한 열입니다. 주 행동이 위, 보조 행동이 아래이고, 둘 다 바의 폭을 채웁니다.

</VariantRow>

<a id="layout-horizontal"></a>

<VariantRow wide name="horizontal" component="bottom-action-bar" props="layout=horizontal;description;secondary;divider">

같은 폭의 칸 한 줄입니다. 보조 행동이 앞, 주 행동이 뒤입니다. 보조 행동이 없으면 주 행동이 줄을 채웁니다.

</VariantRow>

<VariantRow wide name="weighted" component="bottom-action-bar" props="layout=weighted;description;secondary;divider">

보조 행동은 제 폭을 쓰고, 주 행동이 남은 폭을 채웁니다. 짧은 보조 행동에 씁니다.

</VariantRow>

<VariantRow wide name="icon" component="bottom-action-bar" props="layout=icon;description;secondary;divider">

`weighted`와 놓는 방식이 같습니다. 아이콘만 있는 정사각 보조 버튼에 쓰는 이름입니다. 정사각 모양은 버튼의 `shape`로 직접 정합니다.

</VariantRow>

<VariantRow wide name="summary" component="bottom-action-bar" props="layout=summary;description;divider">

`summaryLabel`을 위, `summaryValue`를 아래에 쌓아 앞에 두고, 주 행동이 남은 폭을 채웁니다. 보조 행동은 그리지 않습니다.

</VariantRow>

<a id="layout-summarycompact"></a>

<VariantRow wide name="summaryCompact" component="bottom-action-bar" props="layout=summaryCompact;description;divider">

요약이 남은 폭을 받고, 주 행동은 제 글자 폭으로 끝에 놓입니다. 요약이 없어도 주 행동은 끝에 놓입니다. 보조 행동은 그리지 않습니다. 주 행동이 폭을 다 채우면 바 대부분이 버튼이 되는 경우에 씁니다.

</VariantRow>

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>
<a id="do"></a>
<a id="dont"></a>

## 사용 가이드

등록, 결제, 확인처럼 한 흐름을 끝내는 행동을 화면 아래에 둘 때 씁니다. 행동 위에 동의 문구나 수수료 안내 같은 짧은 한 줄을 함께 둘 수 있습니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 화면 사이를 오가는 아래 내비게이션 | [Dock](/components/dock) |
| 화면 위의 제목과 뒤로 가기 | [AppBar](/components/app-bar) |
| 본문 맨 위의 제목과 그 페이지의 행동 | [PageHeader](/components/page-header) |

### 두 행동의 무게를 다르게

주 행동은 기본 버튼의 큰 크기를, 보조 행동은 `ghost`나 `secondary`를 쓰면 어느 쪽이 흐름을 끝내는지 바로 보입니다.

### 안내는 한 줄로

<Split>

<Code language="dart" title="이렇게 하세요">
BottomActionBar(
  description: Text('계속하면 이용약관에 동의한 것으로 봐요'),
  primaryAction: Button(
    size: CoreComponentSize.xl,
    onPressed: register,
    child: Text('등록하기'),
  ),
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 안내가 길면 바가 높아져 본문이 쓸 높이가 줄어듭니다.
// 긴 설명은 본문에 둡니다.
BottomActionBar(
  description: Text('계속하면 이용약관과 개인정보 처리방침, 운영 정책에 …'),
  primaryAction: registerButton,
)
</Code>

</Split>

<a id="동작-스펙-behavior"></a>

## 배치

바는 부모의 폭을 채우고, 높이는 내용이 정합니다. 바 스스로 화면 아래에 붙지는 않으므로 화면 구조에서 아래에 놓습니다.

- 안내는 어느 배치에서나 행동 위에 놓입니다. 안내와 행동, 행동과 행동 사이는 `spacing`(8)입니다.
- 한 줄 배치에서 두 행동의 높이가 달라도 세로 가운데를 맞춥니다.
- 위쪽 선은 굵기만큼 높이를 차지합니다. `showDivider`를 끄면 바가 그만큼 낮아집니다.
- 버튼의 폭은 바가 놓는 칸이 정하므로 `Button`에 `expanded`를 줄 필요가 없습니다. 제 폭을 쓰는 자리(`weighted` · `icon`의 보조 행동, `summaryCompact`의 주 행동)에는 주지 마세요. Flutter에서는 레이아웃 오류가 납니다.

### 안전 영역

아래 여백에는 `padding`의 아래 값에 기기의 아래 안전 영역(홈 인디케이터 등)이 더해집니다. 면은 안전 영역 밑까지 칠해지고 행동은 그 위에 놓입니다. 위와 좌우의 안전 영역은 반영하지 않습니다. Web에서는 페이지의 viewport 설정에 `viewport-fit=cover`가 있어야 안전 영역 값이 0보다 커집니다. 이 문서의 미리보기에는 안전 영역이 없습니다.

<a id="scaffold-의-푸터로"></a>

### Scaffold의 푸터로

화면 구조 안에서는 `Scaffold`의 `footers`에 넣습니다. `Scaffold`는 두 플랫폼 모두 푸터에 아래 안전 영역을 따로 더하지 않으므로, 안전 영역은 바가 한 번만 더합니다.

Web의 `Scaffold`는 부모의 높이를 따릅니다. 바를 화면 아래에 두려면 `Scaffold`의 부모에 높이를 정하고, 긴 본문은 `ScrollArea`처럼 높이가 정해진 스크롤 영역에 둡니다. 높이를 정하지 않으면 바는 본문 바로 뒤에 놓입니다.

```dart
Scaffold(
  headers: [AppBar(title: Text('새 항목 등록'))],
  footers: [
    BottomActionBar(
      primaryAction: Button(
        size: CoreComponentSize.xl,
        onPressed: register,
        child: Text('등록하기'),
      ),
    ),
  ],
  child: body,
)
```

<a id="스타일-시스템-style-system"></a>
<a id="bottomactionbarstyle"></a>

## 테마와 스타일

겉모습은 `bottomActionBarStyle`(`CoreBottomActionBarStyle`) 하나로 정합니다. 배치(`layout`)와 위쪽 선(`showDivider`)은 생성자 값입니다.

| 부분 | 필드 | 기본값 |
| --- | --- | --- |
| 면 | `backgroundColor` | `surface` |
| 여백 | `padding` | 좌우 20 · 위아래 12(아래는 안전 영역을 더합니다) |
| 간격 | `spacing` | 8 |
| 위쪽 선 | `dividerColor` · `dividerWidth` | `outlineVariant` · 1 |
| 안내 | `descriptionTextStyle` · `descriptionTextAlign` | `bodySmall` · `onSurfaceVariant` · 가운데 |
| 요약 | `summaryLabelTextStyle` · `summaryValueTextStyle` | `bodySmall` · `onSurfaceVariant`, `titleMedium` · `onSurface` |

여백과 간격은 밀도(`CoreDensity`)를 따라 움직입니다.

<a id="resolve-chain"></a>

### 값이 정해지는 순서

```text
디자인 시스템 기본값
  → CoreBottomActionBarTheme.style     // 앱 전체
  → bottomActionBarStyle               // 바 하나
```

### 테마 적용

```dart
CoreComponentTheme(
  bottomActionBar: CoreBottomActionBarTheme(
    style: CoreBottomActionBarStyle(
      backgroundColor: CoreColor.token(CoreColors.surfaceContainer),
    ),
  ),
)
```

### 재질

테마의 표면 스타일에 반투명 재질이 있으면 바의 채움이 그 재질을 입습니다. 채움을 투명하게 둔 바에는 재질을 입히지 않고, 위쪽 선도 제 색으로 남습니다. 재질이 가장자리를 직접 그리는 스타일에서는 위쪽 선의 색만 투명해지고 자리는 남습니다.

`Scaffold`는 `footers`를 `footerBackgroundColor`(기본 `surface`)로 칠한 칸에 담습니다. 본문이 바 밑으로 지나가게 하려면 `floatingFooter: true`와 `scaffoldStyle: CoreScaffoldStyle(footerBackgroundColor: CoreColor.transparent)`를 함께 줍니다. Flutter는 바를 본문 위에 겹칩니다. Web은 푸터를 스크롤 때 아래에 붙여 두는(`sticky`) 방식이라, `Scaffold`를 감싼 부모나 페이지가 스크롤할 때만 본문이 바 밑을 지나갑니다. 본문 안의 `ScrollArea`가 스크롤하면 본문은 바 위에서 끝납니다. 바의 기본 채움 `surface`는 불투명하므로, 본문이 비쳐 보이는 것은 반투명 재질이 있는 테마를 쓰거나 바의 `backgroundColor`를 비치는 색으로 둘 때입니다. Flutter에서는 겹친 바가 본문 끝을 가리므로 본문 아래에 바 높이만큼 여백을 두세요.

<a id="빠른-오버라이드-chain"></a>
<a id="사용-예"></a>

### 빠른 덮어쓰기

| 체인 | 바꾸는 값 |
| --- | --- |
| `withStyle(CoreBottomActionBarStyle(…))` | 넘긴 필드. 겹치면 뒤에 붙인 값이 이깁니다. |
| `.contentPadding(…)` · `.backgroundColor(…)` | `padding` · `backgroundColor` |

<Preview component="bottom-action-bar" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class BottomActionBarChainExample extends StatelessWidget {
  const BottomActionBarChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return BottomActionBar(
      description: const Text('계속하면 이용약관에 동의한 것으로 봐요'),
      primaryAction: Button(
        variant: .primary,
        size: .xl,
        onPressed: () {},
        child: const Text('등록하기'),
      ),
    ).withStyle(
      const CoreBottomActionBarStyle(
        backgroundColor: CoreColor.token(CoreColors.surfaceContainer),
        descriptionTextAlign: .start,
        spacing: CoreSpace.space12,
      ),
    );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class BottomActionBarChainExample extends StatelessComponent {
  const BottomActionBarChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return BottomActionBar(
      description: const Text('계속하면 이용약관에 동의한 것으로 봐요'),
      primaryAction: Button(
        variant: .primary,
        size: .xl,
        onPressed: () {},
        child: const Text('등록하기'),
      ),
    ).withStyle(
      const CoreBottomActionBarStyle(
        backgroundColor: CoreColor.token(CoreColors.surfaceContainer),
        descriptionTextAlign: .start,
        spacing: CoreSpace.space12,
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

| 플랫폼 | 역할 |
| --- | --- |
| Flutter | 바를 의미 묶음 하나로 감쌉니다. `group` 같은 역할 이름은 따로 알리지 않습니다. |
| Jaspr Web | 바깥 `<div>`에 `role="group"`이 붙습니다. |

바는 페이지의 영역을 나누는 랜드마크가 아니라 행동을 묶는 자리입니다.

<a id="인터랙션"></a>

### 키보드

바 자체는 포커스를 받지 않습니다. `Tab`은 화면에 놓인 순서대로 행동을 지납니다. `vertical`은 주 행동, 보조 행동 순서이고, `horizontal` · `weighted` · `icon`은 보조 행동, 주 행동 순서입니다. `summary` · `summaryCompact`에서는 주 행동만 지납니다.

### 스크린 리더

안내, 행동 순서로 읽힙니다. 요약이 있는 배치에서는 안내, 요약, 주 행동 순서입니다. 따로 알리는 것은 없습니다. Flutter에서는 안내와 요약 글자가 따로 노드가 되지 않습니다([알려진 제약](#알려진-제약)).

### 포커스 관리

바는 포커스를 옮기거나 가두지 않습니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| Jaspr Web | 그룹에 이름이 없습니다. 이름이 필요하면 `attributes`의 `aria-label`로 붙입니다. |
| Flutter | 안내와 요약 글자는 바 묶음의 글자로 합쳐집니다. 행동이 하나뿐이면 안내, 요약, 버튼이 버튼 하나로 합쳐 읽힙니다. |
| Flutter | 바에 이름을 붙이려면 `Semantics(container: true, label: …)`로 감쌉니다. |
| 공통 | `icon` 배치의 아이콘 버튼에는 이름이 저절로 생기지 않습니다. Web은 버튼의 `aria-label`로, Flutter는 버튼을 `Semantics(label: …)`로 감싸 붙입니다. |

> 동작 줄이기 · 고대비 · 색 강제 모드 · 최소 터치 영역처럼 모든 컴포넌트에 걸리는 내용은 [접근성](/accessibility) 페이지가 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>
<a id="상태-전환"></a>
<a id="애니메이션"></a>

## 플랫폼 차이

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 안전 영역 | `SafeArea`가 아래 여백을 더합니다. | `env(safe-area-inset-bottom)`을 아래 여백에 더합니다. 페이지에 `viewport-fit=cover`가 필요합니다. |
| 접근성 역할 | 역할 이름 없는 의미 묶음 | `role="group"` |
| `Scaffold` 아래에 두기 | 본문이 남은 높이를 차지해 늘 아래에 놓입니다. | `Scaffold` 부모의 높이를 정해야 아래에 놓입니다. |
| 웹 전용 속성 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers` |

<a id="props-parameters"></a>

## API

`W`는 Flutter에서는 `Widget`, Jaspr Web에서는 `Component`입니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `primaryAction` | `W` | 필수 | 흐름을 끝내는 행동 |
| `secondaryAction` | `W?` | `null` | 보조 행동. `summary` · `summaryCompact`에서는 그리지 않습니다. |
| `description` | `W?` | `null` | 행동 위의 안내 |
| `summaryLabel` | `W?` | `null` | 요약의 이름. `summary` · `summaryCompact`에서만 그립니다. |
| `summaryValue` | `W?` | `null` | 요약의 값. `summary` · `summaryCompact`에서만 그립니다. |
| `layout` | `CoreBottomActionBarLayout` | `vertical` | `vertical` · `horizontal` · `weighted` · `icon` · `summary` · `summaryCompact` |
| `showDivider` | `bool` | `true` | 위쪽 선을 그립니다. |
| `bottomActionBarStyle` | `CoreBottomActionBarStyle?` | `null` | 겉모습 |

### 그 밖의 멤버

- `withStyle(CoreBottomActionBarStyle patch)` — `bottomActionBarStyle`에 `patch`를 합친 사본을 돌려줍니다.
- `contentPadding(CoreEdgeInsets value)` · `backgroundColor(CoreColor value)` — 그 값만 바꾼 사본을 돌려줍니다.
- `copyWith(…)` — 바꾼 값으로 사본을 만듭니다.
- Web은 `id`(HTML id) · `classes` · `css` · `attributes` · `eventHandlers` 같은 HTML 속성도 받습니다.

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreBottomActionBarStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `backgroundColor` | `CoreColor?` | Surface fill colour. `null` → [defaultBackgroundColor]. |
| `padding` | `CoreEdgeInsets?` | Inset around the actions (pre-scaling), before the bottom safe area is added to its bottom edge. `null` → [defaultPadding]. |
| `spacing` | `double?` | Space between the note and the actions, and between the actions (logical px, pre-scaling). `null` → [defaultSpacing]. |
| `dividerColor` | `CoreColor?` | Colour of the hairline above the bar. `null` → [defaultDividerColor]. |
| `dividerWidth` | `double?` | Thickness of the hairline above the bar (logical px, pre-scaling). `null` → [defaultDividerWidth]. |
| `descriptionTextStyle` | `CoreTextStyle?` | Text style the note slot inherits, merged on top of [defaultDescriptionTextStyle]. |
| `descriptionTextAlign` | `CoreTextAlign?` | Horizontal alignment of the note's text. `null` → [defaultDescriptionTextAlign]. |
| `summaryLabelTextStyle` | `CoreTextStyle?` | Text style the summary's caption inherits, merged on top of [defaultSummaryLabelTextStyle]. |
| `summaryValueTextStyle` | `CoreTextStyle?` | Text style the summary's figure inherits, merged on top of [defaultSummaryValueTextStyle]. |

<!-- STYLE_TABLE:END -->

<a id="관련-컴포넌트-related-components"></a>
<a id="조합-예제"></a>

## 관련 컴포넌트

<Cards columns="3">
<Card demo="bottom-action-bar/related-dock" title="Dock">

화면 아래의 내비게이션입니다.

</Card>
<Card demo="bottom-action-bar/related-button" title="Button">

바에 놓는 행동입니다.

</Card>
<Card demo="bottom-action-bar/related-page-header" title="PageHeader">

본문 맨 위의 제목과 행동입니다.

</Card>
</Cards>

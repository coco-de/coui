---
title: Basic
description: 앞 아이콘, 제목, 부제, 본문, 끝 영역을 정해진 자리에 놓는 한 줄짜리 레이아웃입니다.
category: layout
platforms: [flutter, web]
related: [card, listing, gap]
tags: [layout, slot, row, list-item]
template: v2
source: layout/basic
---

# Basic

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

슬롯을 켜고 끄고, 끝 영역을 바꿔 보세요. 미리보기는 줄이 부모의 폭을 채우도록 놓습니다.

<Playground component="basic" />

## 구조

부분 이름은 위젯 속성 이름과 같습니다. 끝 영역은 `trailingText`와 `trailing`이 놓이는 자리입니다.

<Anatomy demo="basic/anatomy">
<AnatomyItem part="container" name="Container">

한 줄 전체. 안쪽 여백의 기본값은 0입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=leading]" name="leading">

줄 앞의 아이콘이나 아바타. 줄의 세로 가운데에 놓습니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=title]" side="top" name="title">

제목. `labelXl`(15) 굵기 600, `onSurface`입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=subtitle]" side="right" name="subtitle">

부제. `bodySmall`(13), `onSurfaceSubtle`입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=content]" side="right" name="content">

본문. `bodySmall`(13), `onSurface`입니다.

</AnatomyItem>
<AnatomyItem select="div:has(> div > [data-docs-part=trailing-text])" side="right" name="trailing">

줄 끝. 값(`trailingText`) 뒤에 `trailing`을 놓고, `trailing`이 없으면 chevron을 그립니다.

</AnatomyItem>
</Anatomy>

## 형태

### 끝 영역

<Preview demo="basic/end" />

| 지정 | 줄 끝에 그리는 것 |
| --- | --- |
| 아무것도 지정하지 않음 | 오른쪽 chevron(`onSurfaceSubtle`) |
| `trailingText` | 값(`labelXl` 15 · 500, `onSurface`)과 chevron. 둘 사이는 4입니다. |
| `trailing` | 넣은 위젯 · 컴포넌트를 chevron 대신 그립니다. `trailingText`가 있으면 그 뒤에 놓습니다. |
| `showTrailingIcon: false` | chevron을 그리지 않습니다. `trailing`과 `trailingText`가 없으면 끝 영역이 없습니다. |

위 장면의 `button`처럼 `trailing`에 버튼을 넣을 수 있습니다. 부제는 `showSubtitle: false`로 값을 남긴 채 숨길 수 있습니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>
<a id="do"></a>
<a id="dont"></a>

## 사용 가이드

설정 줄, 계정 요약, 알림 한 건처럼 아이콘 · 제목 · 설명 · 끝 영역이 같은 모양으로 반복될 때 씁니다. 비운 슬롯은 그리지 않습니다. 다만 끝의 chevron은 `showTrailingIcon: false`를 주지 않으면 `trailing`을 비워도 그립니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 여러 줄을 하나의 목록으로 묶고, 남는 폭을 차지할 열을 고를 때 | [Listing](/components/listing) |
| 배경 · 테두리 · 그림자가 있는 면이 필요할 때 | [Card](/components/card) |
| 정해진 자리 없이 자유롭게 놓을 때 | Flutter는 `Row` · `Column`, Jaspr Web은 flex 컨테이너 |

### 누를 수 없는 줄에는 chevron을 끄기

기본 chevron은 "누르면 다음 화면으로 간다"는 표시처럼 보입니다. `Basic`에는 `onPressed`가 없으니, 누를 수 없는 줄이면 끄고, 누르게 하려면 줄 전체를 누를 수 있는 위젯 · 컴포넌트로 감싸세요.

<Split>

<Code language="dart" title="이렇게 하세요">
// 값만 보여 주는 줄
Basic(
  title: Text('앱 버전'),
  trailingText: Text('1.4.0'),
  showTrailingIcon: false,
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 눌러도 아무 일이 없는데 chevron이 보입니다.
Basic(
  title: Text('앱 버전'),
  trailingText: Text('1.4.0'),
)
</Code>

</Split>

### 제목은 머리글이 아닙니다

`title`은 제목처럼 보이는 글자 모양만 입힙니다. 제목 단위로 건너다닐 수 있어야 하면 머리글 의미를 직접 붙이세요. Flutter에서는 `title`에 넣는 위젯을 `Semantics(header: true, child: …)`로 감싸고, Jaspr Web에서는 `role="heading"`과 `aria-level`을 준 `div`를 `title`에 넣으세요. CoUI Web은 브라우저의 기본 스타일을 지우지 않아, `h2`–`h6` 요소를 넣으면 브라우저의 기본 제목 글자 모양이 적용됩니다.

<a id="동작-스펙-behavior"></a>

## 배치

### 폭

기본 설정의 `Basic`은 내용만큼의 폭을 차지하고, 부모가 폭을 늘려 줄 때만 넓어집니다. Flutter에서 `forceTextStyle: false`이면 `title` · `subtitle` · `content` 가운데 하나라도 있는 줄은 부모의 최대 폭을 채웁니다. 목록의 줄로 쓸 때는 Flutter는 `Column(crossAxisAlignment: CrossAxisAlignment.stretch)`나 `ListView`에, Jaspr Web은 `flex-direction: column` 컨테이너에 놓으세요. Jaspr Web의 일반 블록 컨테이너에서는 자리가 넓어도 내용만큼만 차지합니다. 안쪽 여백은 `contentPadding`으로 줍니다.

<Preview demo="basic/list" />

### 간격

간격 필드는 이름만으로 자리를 알기 어려우니 표에서 확인하세요.

| 사이 | 기본값 | 스타일 필드 |
| --- | --- | --- |
| `leading`과 본문, 본문과 끝 영역 | 12 | `titleContentGapStyle` |
| `title`과 `subtitle` | 2 | `titleSubtitleGapStyle` |
| `title` · `subtitle`과 `content` | 4 | `leadingTitleGapStyle` |
| `trailingText`와 그 뒤의 `trailing` · chevron | 4 | `trailingGapStyle` |

> Flutter에서는 `leading`과 `trailing`을 모두 비우면 본문과 끝 영역 사이의 12 간격이 생기지 않습니다. `Basic`이 내용만큼의 폭일 때는 글이 짧아도, 폭이 늘어났을 때는 글이 본문 폭을 다 채우면 chevron이나 `trailingText`에 붙어 보입니다.

### 정렬

정렬 값은 모두 `basicStyle`(`CoreBasicStyle`)에 담습니다. `leading`과 끝 영역은 줄의 세로 가운데에 놓고, `leadingAlignment` · `trailingAlignment`로 각 칸 안의 위치를 바꿉니다.

<Preview demo="basic/align" />

`title` · `subtitle` · `content`의 기본 정렬은 `topStart`입니다. Flutter에서는 늘 본문 칸의 왼쪽 위이고, Jaspr Web에서는 읽기를 시작하는 쪽 위입니다. 각각 `titleAlignment` · `subtitleAlignment` · `contentAlignment`로 바꿉니다.

`leading`이나 끝 영역이 본문보다 높으면 본문의 세로 위치가 플랫폼마다 다릅니다. 예를 들어 제목만 있는 줄의 `trailing`에 버튼을 넣으면, Flutter는 `mainAxisAlignment`(기본 `center`)에 따라 제목을 세로 가운데에 놓고 Jaspr Web은 위에 붙입니다. Flutter에서도 위에 붙이려면 `basicStyle: CoreBasicStyle(mainAxisAlignment: CoreBasicMainAxisAlignment.start)`를 지정하세요.

`title` · `subtitle` · `content`가 모두 없는 줄에서는 두 플랫폼 모두 `mainAxisAlignment`가 가로 위치를 정합니다. 기본값이 `center`라서, 폭을 늘린 줄에서는 `leading`과 끝 영역이 가운데에 모입니다.

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

겉모습은 `CoreBasicStyle` 하나로 바꿉니다. 값은 기본값, 테마(`CoreBasicTheme`), `basicStyle` 순으로 겹치고 뒤의 것이 앞의 것을 덮습니다.

```dart
final theme = ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: const CoreComponentTheme(
    basic: CoreBasicTheme(
      style: CoreBasicStyle(
        padding: CoreEdgeInsets.symmetric(vertical: CoreSpace.space12),
      ),
    ),
  ),
);
```

### 기본 글자 끄기

`forceTextStyle`(기본 `true`)은 네 글 슬롯(`title` · `subtitle` · `content` · `trailingText`)에 기본 글자 모양을 입힙니다. 글자 모양만 바꿀 때는 `true`를 둔 채 `basicStyle`의 `titleTextStyle` 같은 글자 스타일이나 슬롯에 넣는 글의 스타일로 정하세요. `false`는 기본 글자 모양을 아예 입히지 않아야 할 때 씁니다.

`false`일 때 `basicStyle`이나 테마에 적은 글자 스타일은 플랫폼마다 다르게 처리합니다. Flutter는 적용하지 않고, Jaspr Web은 적은 값을 적용합니다. Flutter에서는 [알려진 제약](#알려진-제약)의 크기 조건도 확인하세요.

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

`withStyle(…)`은 이미 만든 `Basic`에 스타일을 겹칩니다. `contentPadding(…)`은 `padding`만 바꾸는 짧은 이름입니다.

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class BasicChainExample extends StatelessWidget {
  const BasicChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Basic(
      leading: const Icon(LucideIcons.user),
      title: const Text('사용자 프로필'),
      subtitle: const Text('계정 설정을 관리해요'),
      content: const Text('alice@example.com 계정으로 로그인했어요'),
      trailing: const Icon(LucideIcons.chevronRight),
    ).withStyle(
      const CoreBasicStyle(
        padding: CoreEdgeInsets.all(CoreSpace.space16),
        leadingTitleGapStyle: CoreGapStyle(size: CoreSpace.space16),
        titleSubtitleGapStyle: CoreGapStyle(size: CoreSpace.space4),
        titleTextStyle: CoreTextStyle.token(
          CoreTextStyles.titleMedium,
          color: CoreColor.token(CoreColors.primary),
        ),
        subtitleTextStyle: CoreTextStyle.token(
          CoreTextStyles.bodySmall,
          color: CoreColor.token(CoreColors.onSurfaceVariant),
        ),
      ),
    );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class BasicChainExample extends StatelessComponent {
  const BasicChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return Basic(
      leading: const Icon(LucideIcons.user),
      title: Text('사용자 프로필'),
      subtitle: Text('계정 설정을 관리해요'),
      content: Text('alice@example.com 계정으로 로그인했어요'),
      trailing: const Icon(LucideIcons.chevronRight),
    ).withStyle(
      const CoreBasicStyle(
        padding: CoreEdgeInsets.all(CoreSpace.space16),
        leadingTitleGapStyle: CoreGapStyle(size: CoreSpace.space16),
        titleSubtitleGapStyle: CoreGapStyle(size: CoreSpace.space4),
        titleTextStyle: CoreTextStyle.token(
          CoreTextStyles.titleMedium,
          color: CoreColor.token(CoreColors.primary),
        ),
        subtitleTextStyle: CoreTextStyle.token(
          CoreTextStyles.bodySmall,
          color: CoreColor.token(CoreColors.onSurfaceVariant),
        ),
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

`Basic`은 역할이나 이름을 붙이지 않습니다. 기본 chevron도 이름이 없는 장식 아이콘입니다. 줄에 이름이 필요하면 Flutter에서는 `Semantics(container: true, label: …, child: …)`로 감싸고, Jaspr Web에서는 `attributes`로 `role`과 `aria-label`을 넘기세요.

### 키보드

처리하는 키가 없습니다. 끝 영역의 버튼처럼 슬롯에 넣은 컨트롤의 키 동작은 그대로입니다.

### 스크린 리더

글은 `leading`, `title`, `subtitle`, `content`, `trailingText`, `trailing` 순으로 놓입니다. `Basic`은 슬롯을 한 항목으로 묶지 않아, Flutter에서 읽히는 단위는 놓인 자리에 따라 달라집니다. 화면에 바로 놓으면 글마다 따로 나뉘고, `ListView`의 항목으로 놓으면 한 항목으로 합쳐질 수 있습니다. 버튼이 없는 줄을 늘 하나로 읽히게 하려면 `MergeSemantics`로 감싸세요.

### 포커스 관리

`Basic`은 포커스를 받지 않고, 슬롯 사이의 포커스 순서를 바꾸지 않습니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| Flutter | `forceTextStyle: false`인 `Basic`을 `Column`이나 `ListView`처럼 높이가 정해지지 않은 자리에 놓으면 `BoxConstraints forces an infinite height` 레이아웃 오류가 납니다. `IntrinsicHeight`로 감싸면 놓을 수 있습니다. |
| Flutter | `forceTextStyle: false`이고 `title` · `subtitle` · `content`가 있는 `Basic`을 `Row`의 자식이나 가로 스크롤처럼 폭이 정해지지 않은 자리에 놓아도 레이아웃 오류가 납니다. `Row` 아래에서는 `Expanded`나 `SizedBox`로, 가로 스크롤 안에서는 `SizedBox`로 폭을 정하세요. |
| Flutter | `forceTextStyle: true`는 내용 크기를 먼저 잽니다. `LayoutBuilder`를 쓰는 위젯을 슬롯에 넣으면, 부모가 폭과 높이를 모두 정확한 값으로 정해 주지 않는 한 레이아웃 오류가 납니다. `Center`처럼 최대 크기만 있는 자리도 해당합니다. |
| Flutter | `leading`과 `trailing`이 모두 비어 있으면 본문과 끝 영역 사이의 간격이 없습니다. |
| 공통 | `title`에는 머리글 의미가 없습니다. |

> 동작 줄이기 · 고대비 · 색 강제 모드 · 최소 터치 영역처럼 모든 컴포넌트에 걸리는 내용은 [접근성](/accessibility) 페이지가 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 본문보다 높은 `leading` · 끝 영역 옆의 본문 | `mainAxisAlignment`에 따라 놓습니다(기본 세로 가운데). | 위에 붙입니다. |
| `title` · `subtitle` · `content`가 있을 때의 `mainAxisAlignment` | 본문의 세로 위치를 정합니다. | 본문의 세로 위치는 바뀌지 않습니다. |
| `forceTextStyle: false`의 폭 | `title` · `subtitle` · `content` 가운데 하나라도 있으면 부모의 최대 폭 | 기본값일 때와 같음 |
| `leading` · `trailing`이 모두 빈 줄의 본문과 끝 영역 사이 | 간격 없음 | 12 |
| `forceTextStyle: false`에서 지정한 글자 스타일 | 적용하지 않음 | 적용 |
| `forceTextStyle: false`를 놓을 수 있는 자리 | 높이가 정해져야 하고, `title` · `subtitle` · `content` 가운데 하나라도 있으면 폭도 정해져야 함 | 제한 없음 |
| 오른쪽에서 왼쪽으로 읽을 때의 정렬 값 | `…Start`는 늘 왼쪽, `…End`는 늘 오른쪽 | 읽는 방향을 따름 |
| 웹 전용 속성 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers` |

<a id="props"></a>
<a id="props-parameters"></a>

## API

`W`는 Flutter에서는 `Widget`, Jaspr Web에서는 `Component`입니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `leading` | `W?` | `null` | 줄 앞의 아이콘 · 아바타 |
| `title` | `W?` | `null` | 제목 |
| `subtitle` | `W?` | `null` | 제목 아래의 부제 |
| `content` | `W?` | `null` | 본문 |
| `trailing` | `W?` | `null` | 줄 끝에 놓을 것. 넣으면 chevron 대신 그립니다. |
| `trailingText` | `W?` | `null` | 줄 끝의 값. `trailing`이나 chevron 앞에 놓습니다. |
| `showSubtitle` | `bool` | `true` | `false`면 부제를 그리지 않습니다. |
| `showTrailingIcon` | `bool` | `true` | `trailing`이 없을 때 chevron을 그립니다. |
| `forceTextStyle` | `bool` | `true` | 글 슬롯에 기본 글자 모양을 입힙니다. |
| `basicStyle` | `CoreBasicStyle?` | `null` | 정렬, 간격, 안쪽 여백, 글자, chevron 스타일 |

### 그 밖의 멤버

- `copyWith(…)`는 `null`을 넘긴 속성의 기존 값을 그대로 둡니다.
- `contentPadding(CoreEdgeInsets)`과 `withStyle(CoreBasicStyle)`은 스타일을 겹친 새 `Basic`을 만듭니다.
- Web은 `id`(HTML id) · `classes` · `css` · `attributes` · `eventHandlers` 같은 HTML 속성도 받습니다.

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreBasicStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `leadingAlignment` | `CoreBasicAlignment?` | Alignment of the leading slot inside its cell. |
| `trailingAlignment` | `CoreBasicAlignment?` | Alignment of the trailing slot inside its cell. |
| `titleAlignment` | `CoreBasicAlignment?` | Alignment of the title slot inside its cell. |
| `subtitleAlignment` | `CoreBasicAlignment?` | Alignment of the subtitle slot inside its cell. |
| `contentAlignment` | `CoreBasicAlignment?` | Alignment of the content slot inside its cell. |
| `titleContentGapStyle` | `CoreGapStyle?` | Horizontal gap between `leading`, the body and `trailing`, passed to the `Gap` widgets between them as is. `null` defers to [defaultTitleContentGapStyle]. |
| `leadingTitleGapStyle` | `CoreGapStyle?` | Vertical gap between the title and subtitle block and the `content` slot inside the body column, passed to the `Gap` there. `null` defers to [defaultLeadingTitleGapStyle]. |
| `titleSubtitleGapStyle` | `CoreGapStyle?` | Vertical gap between the `title` and `subtitle` rows inside the body column, passed to the `Gap` there. `null` defers to [defaultTitleSubtitleGapStyle]. |
| `mainAxisAlignment` | `CoreBasicMainAxisAlignment?` | Outer row main-axis alignment. |
| `padding` | `CoreEdgeInsets?` | Outer padding (pre-scaling). `null` defers to [defaultPadding]. |
| `titleTextStyle` | `CoreTextStyle?` | Title slot text style override (color + fontWeight + size + …). |
| `subtitleTextStyle` | `CoreTextStyle?` | Subtitle slot text style override. |
| `contentTextStyle` | `CoreTextStyle?` | Content slot text style override. |
| `trailingGapStyle` | `CoreGapStyle?` | Gap between the trailing value text and the trailing icon inside the trailing cell. `null` defers to [defaultTrailingGapStyle]. |
| `trailingTextStyle` | `CoreTextStyle?` | Trailing value text style override. `null` defers to [defaultTrailingTextStyle]. |
| `trailingIconStyle` | `CoreIconStyle?` | Style of the built-in trailing chevron; a caller-supplied `trailing` widget is not touched. `null` defers to [defaultTrailingIconStyle]. |

<!-- STYLE_TABLE:END -->

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="basic/related-listing" title="Listing">

여러 줄을 묶는 목록입니다.

</Card>
<Card demo="basic/related-card" title="Card">

배경과 테두리가 있는 면입니다.

</Card>
</Cards>

슬롯 안에서 간격을 더 넣을 때는 [Gap](/components/gap)을 씁니다.

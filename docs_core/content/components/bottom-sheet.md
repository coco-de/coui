---
title: BottomSheet
description: 화면 아래에 놓는 패널입니다. 손잡이, 제목, 내용, 하단 바를 한 면에 담습니다.
category: layout
platforms: [flutter, web]
related: [drawer, bottom-action-bar, option-list, dialog]
tags: [layout, sheet, panel, mobile]
template: v2
source: layout/bottom_sheet
---

# BottomSheet

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

설명, 닫기 버튼, 구분선, 하단 바를 켜고 끄고, **열어 보기**로 같은 속성의 시트를 올려 보세요.

<Playground component="bottom-sheet" />

<Note>

- `BottomSheet`는 스스로 열리거나 닫히지 않습니다. 무대의 시트는 페이지 안에 놓은 그림이고, 닫기 버튼과 하단 바 버튼을 눌러도 사라지지 않습니다.
- **열어 보기**로 올린 시트에는 하단 바를 끈 상태에서도 닫을 수 있도록 늘 닫기 버튼을 둡니다.
- Flutter 팬은 `openDrawer`로 올립니다. Jaspr Web 팬은 문서가 만든 어두운 막 위에 올리며, 막이나 닫기 버튼 · 하단 바 버튼을 누르면 닫힙니다. 이 웹 예제는 <kbd>Escape</kbd>로 닫히지 않습니다. 포커스를 시트 안으로 옮기지도 않아, 뒤 페이지가 `inert`가 되면서 열기 버튼의 포커스가 풀리고 닫아도 되돌아오지 않습니다.
- Flutter 팬에서 올린 시트는 그 팬 안을, Jaspr Web 팬에서 올린 시트는 페이지 전체를 덮습니다.

</Note>

<a id="구조-anatomy"></a>

## 구조

위에서부터 손잡이, 머리(제목 줄과 설명), 구분선, 내용, 하단 바 순서입니다. 넣지 않은 부분은 자리를 차지하지 않습니다. Figma 라이브러리의 [`BottomSheet`](https://www.figma.com/design/9FgsLhiWz0aLsVqcoI6nYJ/CoUI---Cocode-Design-System-v1.0) 페이지에 맞춥니다.

<Anatomy demo="bottom-sheet/anatomy">
<AnatomyItem part="container" name="Container">

위 두 모서리만 둥근(24) 면. 배경은 `surfaceBright`이고 테두리와 그림자는 없습니다.

</AnatomyItem>
<AnatomyItem select=".shrink-0" side="right" name="showHandle">

손잡이(36 × 4, `outline`). 끌 수 있다는 표시일 뿐, 시트는 끌기를 처리하지 않습니다. Flutter에서 `openDrawer`로 올리면 끌어 닫기는 `openDrawer`가 처리합니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=title]" side="left" name="title">

시트의 이름. `titleLarge` · `onSurface`입니다.

</AnatomyItem>
<AnatomyItem select="button[aria-label]" side="right" name="showCloseButton">

제목 줄 끝의 32 × 32 닫기 버튼. 누르면 `onClose`를 부릅니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=description]" side="right" name="description">

제목 아래의 설명. `bodyLarge` · `onSurfaceVariant`입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=content]" side="left" name="content">

본문. 높이를 넘으면 이 부분만 스크롤합니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=footer]" side="right" name="footer">

내용 아래에 고정되는 자리. 보통 `BottomActionBar`를 넣습니다.

</AnatomyItem>
</Anatomy>

<a id="상태-전환"></a>
<a id="인터랙션"></a>
<a id="애니메이션"></a>

## 상태

시트가 가진 상태는 내용의 스크롤뿐입니다. 하단 바가 있고 아래에 보이지 않은 내용이 남아 있으면, 하단 바 위에 선을 겹쳐 그립니다. 선은 높이를 차지하지 않아 나타나도 내용이 움직이지 않습니다.

| 상태 | 하단 바 위의 선 |
| --- | --- |
| 내용이 모두 보이거나 끝까지 스크롤함(남은 길이 1 이하) | 없음 |
| 아래에 내용이 더 있음 | `footerDividerColor` · `footerDividerWidth`(기본 `outlineVariant` · 1) |

시트가 직접 받는 입력은 내용 스크롤과 닫기 버튼뿐입니다. 여닫는 움직임도 없고, 올라오는 전환은 시트를 놓는 쪽이 정합니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>
<a id="do"></a>
<a id="dont"></a>

## 사용 가이드

휴대폰 화면 아래의 패널에 제목, 선택 목록, 확인 버튼을 담을 때 씁니다. 정렬이나 필터처럼 지금 화면 위에서 끝내는 짧은 작업에 맞습니다. 휴대폰의 하단 패널 모양에는 [Drawer](/components/drawer)를 아래에 붙이는 것보다 `BottomSheet`를 권장합니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 데스크톱의 옆 패널처럼 가장자리에서 밀려 나오는 패널일 때 | [Drawer](/components/drawer) |
| 화면 가운데에서 흐름을 멈추고 확인받을 때 | [Dialog](/components/dialog) |

### 하단 바는 `BottomActionBar`로

<Split>

<Code language="dart" title="이렇게 하세요">
BottomSheet(
  title: Text('필터'),
  content: filters,
  footer: BottomActionBar(primaryAction: applyButton),
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 내용 여백은 이미 있어(위아래 8, 좌우 20) 두 번 들어갑니다.
BottomSheet(
  title: Text('필터'),
  content: Frame(
    padding: CoreEdgeInsets.all(CoreSpace.space20),
    child: filters,
  ),
)
</Code>

</Split>

내용 여백을 바꾸려면 `contentPadding`을 씁니다.

<a id="동작-스펙-behavior"></a>

## 배치

- 시트는 받은 폭을 채웁니다. 높이는 내용이 정하되, 화면 높이 × `maxHeightFactor`(기본 0.9)를 넘지 않습니다.
- 넘치면 내용만 스크롤하고, 손잡이 · 머리 · 하단 바는 제자리에 남습니다.
- `footer`에 놓은 `BottomActionBar`는 하단 안전 영역을 스스로 처리하고, 바탕과 선은 시트에 맞춰 칠하지 않습니다.
- 시트는 `footer`에 여백이나 안전 영역을 주지 않습니다. `BottomActionBar`가 아닌 것을 넣으면 여백과 안전 영역은 그 안에서 챙기세요.

### 시트 올리기

Flutter는 `openDrawer`의 `builder`에서 `BottomSheet`를 돌려주면 어두운 막과 함께 아래에서 올라옵니다.

```dart
// Flutter
openDrawer<void>(
  context: context,
  side: CoreDrawerSide.bottom,
  fillSafeArea: true,
  builder: (sheetContext) => BottomSheet(
    title: Text('정렬'),
    showCloseButton: true,
    onClose: () => closeDrawer<void>(sheetContext),
    content: SafeArea(top: false, child: sortOptions),
  ),
);
```

`openDrawer`는 기본으로 패널을 안전 영역 안쪽에 놓습니다. 그러면 홈 인디케이터가 있는 기기에서 시트가 바닥에서 뜨고 그 아래에 막이 보입니다. `fillSafeArea: true`를 주면 시트의 면이 바닥까지 닿습니다. 이때 하단 안전 영역은 `footer`의 `BottomActionBar`가 처리합니다. 하단 바가 없으면 위 예제처럼 `content`를 `SafeArea`로 감싸세요.

기본값(`barrierDismissible: true` · `draggable: true`)에서는 막을 누르거나 시트를 아래로 끌어도 닫힙니다. 이때는 `onClose`를 부르지 않으니, 닫힌 뒤에 할 일은 `openDrawer`가 돌려주는 `Future`에서 처리하세요.

Jaspr Web의 `openDrawer`는 `Drawer`만 받습니다. 시트를 그대로 올리려면 오버레이 호스트에 직접 올립니다. `modal: true`는 뒤 페이지를 `inert`로 만듭니다. 막, 끌어 닫기, 대화상자 역할, <kbd>Escape</kbd>로 닫기, 포커스 이동은 직접 갖춰야 합니다.

```dart
// Jaspr Web
final controller = OverlayPortal.of(context).controller;
late final int token;
void close() => controller.unmount(token);

token = controller.mount(
  layer: CoreOverlayLayer.dialog,
  modal: true,
  panel: div(classes: 'fixed inset-0 z-50 flex flex-col justify-end', [
    scrim, // 누르면 close()를 부르는 어두운 막
    div(attributes: {'role': 'dialog', 'aria-label': '정렬'}, classes: 'relative', [
      BottomSheet(title: Text('정렬'), showCloseButton: true, onClose: close, content: sortOptions),
    ]),
  ]),
);
```

<a id="스타일-시스템-style-system"></a>
<a id="bottomsheetstyle"></a>

## 테마와 스타일

종류, 내용, 동작은 생성자 속성으로 정하고, 색 · 크기 · 간격은 `bottomSheetStyle`(`CoreBottomSheetStyle`) 하나로 바꿉니다.

| 부분 | 필드 | 기본값 |
| --- | --- | --- |
| 면 | `backgroundColor` · `borderRadius` | `surfaceBright` · 위 두 모서리 24 |
| 손잡이 | `handleWidth` · `handleHeight` · `handleColor` · `handleBorderRadius` · `handlePadding` | 36 × 4 · `outline` · 알약 모양 · 위 8 |
| 머리 | `headerPadding` · `headerSpacing` · `titleGapStyle` | 위 20 · 좌우 20 · 아래 8 / 제목과 닫기 12 / 제목과 설명 8 |
| 글자 | `titleTextStyle` · `descriptionTextStyle` | `titleLarge` + `onSurface` · `bodyLarge` + `onSurfaceVariant` |
| 내용 | `contentPadding` | 위아래 8 · 좌우 20 |
| 닫기 버튼 | `closeButtonStyle` | 32 × 32 · 여백 0 · 모서리 8 · `onSurfaceVariant` |
| 구분선 | `dividerStyle` | `Divider`의 기본값 |
| 높이 | `maxHeightFactor` | 0.9 |
| 하단 바 위 선 | `footerDividerColor` · `footerDividerWidth` | `outlineVariant` · 1 |
| 하단 바 | `footerBarStyle` | 바탕 투명 · 바의 선 두께 0 |

면에는 테마의 서페이스 스타일이 적용됩니다. 유리 같은 스타일에서는 면의 채움과 흐림, 안쪽 가장자리가 달라집니다.

`footerBarStyle`은 `footer`의 `BottomActionBar`에 테마처럼 적용됩니다. 앱의 `CoreBottomActionBarTheme`보다 앞서고, 바에 직접 준 `bottomActionBarStyle`보다는 뒤입니다. `footer`에 다른 위젯을 넣으면 시트는 그 모양을 바꾸지 않고, 위의 선만 그립니다.

<a id="resolve-chain"></a>

### 값이 정해지는 순서

```text
기본값
  → CoreBottomSheetTheme.style   // 테마
  → widget.bottomSheetStyle      // 인스턴스 (체인도 여기에 쌓입니다)
```

앱 전체의 값은 `CoreComponentTheme`의 `bottomSheet`에 둡니다.

```dart
CoreComponentTheme(
  bottomSheet: CoreBottomSheetTheme(
    style: CoreBottomSheetStyle(
      contentPadding: CoreEdgeInsets.symmetric(
        horizontal: CoreSpace.space16,
        vertical: CoreSpace.space8,
      ),
    ),
  ),
)
```

<a id="사용-예"></a>
<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

`withStyle(…)`과 `backgroundColor(…)`는 이미 만든 시트에 스타일을 겹칩니다.

```dart
BottomSheet(title: Text('정렬')).withStyle(
  CoreBottomSheetStyle(
    borderRadius: CoreBorderRadius.only(
      topLeft: CoreRadius.radius16,
      topRight: CoreRadius.radius16,
    ),
  ),
)
```

<a id="접근성-accessibility"></a>

## 접근성

### 역할

| 플랫폼 | 시트 |
| --- | --- |
| Flutter | 하나의 컨테이너로 묶습니다. 대화상자 역할은 없습니다. |
| Jaspr Web | 역할이 없습니다. |

시트는 면일 뿐 대화상자가 아닙니다. Flutter의 `openDrawer`로 올려도 대화상자 역할은 붙지 않습니다. Jaspr Web에서 화면을 가리는 오버레이로 직접 올리면, 올리는 쪽에서 대화상자 역할과 이름을 붙이세요.

### 키보드

| 키 | 동작 |
| --- | --- |
| <kbd>Tab</kbd> | 닫기 버튼, 내용, 하단 바의 컨트롤을 옮겨 갑니다. |
| <kbd>Enter</kbd> · <kbd>Space</kbd> | 포커스를 받은 컨트롤이 처리합니다. |

시트가 따로 처리하는 키는 없습니다.

### 스크린 리더

Jaspr Web은 아이콘뿐인 닫기 버튼에 로케일에 맞는 "닫기" 이름을 붙입니다. Flutter도 같은 "닫기" 이름을 쓰지만, 실제로 누르는 버튼에는 붙지 않습니다([알려진 제약](#알려진-제약)). Flutter는 시트에 이름을 따로 붙이지 않으며, 닫기 버튼이 없으면 화면 읽기 프로그램은 제목을 시트 안의 글로 읽습니다.

### 포커스 관리

시트는 포커스를 옮기거나 가두거나 되돌리지 않습니다. 올리는 방법이 정합니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| Flutter | `showCloseButton: true`이고 `onClose`가 있으면, 제목(설명이 있으면 설명까지)이 "닫기" 이름과 합쳐진 버튼 하나로 읽히지만 누를 수 없고, 실제로 누르는 버튼에는 이름이 없습니다. `onClose`가 없어 닫기 버튼이 비활성일 때도 그 버튼에는 이름이 없습니다. |

> 동작 줄이기 · 고대비 · 색 강제 모드 · 최소 터치 영역처럼 모든 컴포넌트에 걸리는 내용은 [접근성](/accessibility) 페이지가 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 최대 높이의 기준 | `MediaQuery`의 화면 높이. 알 수 없으면 제한 없음 | `dvh`(보이는 화면 높이) |
| 하단 바 위 선 | 스크롤과 크기 변화에 맞춰 그림 | 서버에서 그린 첫 화면에는 없고, 브라우저에서 잰 뒤에 나타남 |
| `openDrawer`로 올리기 | `BottomSheet`를 그대로 올림 | `Drawer`만 받음 |
| 막과 끌어 닫기 | `openDrawer`가 기본으로 제공 | 올리는 쪽에서 구현 |
| 웹 전용 속성 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers` |

<a id="props"></a>
<a id="props-parameters"></a>

## API

`W`는 Flutter에서는 `Widget`, Jaspr Web에서는 `Component`입니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `title` | `W` | 필수 | 시트의 이름 |
| `description` | `W?` | `null` | 제목 아래 설명 |
| `content` | `W?` | `null` | 본문 |
| `footer` | `W?` | `null` | 내용 아래에 고정되는 자리 |
| `showHandle` | `bool` | `true` | 손잡이 |
| `showCloseButton` | `bool` | `false` | 닫기 버튼 |
| `showDivider` | `bool` | `false` | 머리와 내용 사이의 선 |
| `onClose` | `void Function()?` | `null` | 닫기 버튼을 누를 때. 시트는 스스로 닫히지 않습니다. `showCloseButton: true`인데 `onClose`가 없으면 닫기 버튼은 비활성입니다. |
| `bottomSheetStyle` | `CoreBottomSheetStyle?` | `null` | 겉모습 값 묶음 |

### 그 밖의 멤버

- `copyWith(…)`는 `null`을 넘긴 속성의 기존 값을 그대로 둡니다.
- `withStyle(CoreBottomSheetStyle)` · `backgroundColor(CoreColor)`.
- Web은 `id`(HTML id) · `classes` · `css` · `attributes` · `eventHandlers` 같은 HTML 속성도 받습니다.

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreBottomSheetStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `backgroundColor` | `CoreColor?` | Surface fill colour. `null` → [defaultBackgroundColor]. |
| `borderRadius` | `CoreBorderRadius?` | Corners of the panel. `null` → [defaultBorderRadius]. |
| `handleWidth` | `double?` | Width of the handle bar (logical px, pre-scaling). `null` → [defaultHandleWidth]. |
| `handleHeight` | `double?` | Height of the handle bar (logical px, pre-scaling). `null` → [defaultHandleHeight]. |
| `handleColor` | `CoreColor?` | Colour of the handle bar. `null` → [defaultHandleColor]. |
| `handleBorderRadius` | `CoreBorderRadius?` | Corners of the handle bar. `null` → [defaultHandleBorderRadius]. |
| `handlePadding` | `CoreEdgeInsets?` | Inset around the handle bar — its top edge is the space above it. `null` → [defaultHandlePadding]. |
| `headerPadding` | `CoreEdgeInsets?` | Inset around the title row and the description. `null` → [defaultHeaderPadding]. |
| `headerSpacing` | `double?` | Space between the title and the close button (logical px, pre-scaling). `null` → [defaultHeaderSpacing]. |
| `titleGapStyle` | `CoreGapStyle?` | Gap between the title row and the description. `null` → [defaultTitleGapStyle]. |
| `titleTextStyle` | `CoreTextStyle?` | Text style the title slot's content inherits, laid over [defaultTitleTextStyle]. |
| `descriptionTextStyle` | `CoreTextStyle?` | Text style the description slot's content inherits, laid over [defaultDescriptionTextStyle]. |
| `contentPadding` | `CoreEdgeInsets?` | Inset around the content. `null` → [defaultContentPadding]. |
| `closeButtonStyle` | `CoreButtonStyle?` | Style for the close button, a `Button(variant:.plain, size:.sm, shape:.square)`. Laid over [defaultCloseButtonStyle] and passed to the `Button` as is. |
| `dividerStyle` | `CoreDividerStyle?` | Style for the `Divider` between the header and the content, passed to it as is. `null` leaves the divider to its own defaults. |
| `maxHeightFactor` | `double?` | Tallest the sheet grows, as a fraction of the viewport's height. Past it the content scrolls between the header and the footer. `null` → [defaultMaxHeightFactor]. |
| `footerDividerColor` | `CoreColor?` | Colour of the hairline the sheet draws above the footer while more content lies below. `null` → [defaultFooterDividerColor]. |
| `footerDividerWidth` | `double?` | Thickness of that hairline (logical px, pre-scaling). `null` → [defaultFooterDividerWidth]. |
| `footerBarStyle` | `CoreBottomActionBarStyle?` | Style for a `BottomActionBar` placed in the footer — set as that bar's theme style around the footer, so the bar's own per-instance style still wins. Laid over [defaultFooterBarStyle]. |

<!-- STYLE_TABLE:END -->

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="bottom-sheet/related-bottom-action-bar" title="BottomActionBar">

시트 맨 아래에 놓는 행동 막대입니다.

</Card>
<Card demo="bottom-sheet/related-option-list" title="OptionList">

시트 안의 선택 목록입니다.

</Card>
</Cards>

가장자리 패널은 [Drawer](/components/drawer), 가운데 확인 창은 [Dialog](/components/dialog)를 보세요.

---
title: Frame
description: 배치, 크기, 면, 테두리, 효과를 속성으로 정하는 범용 컨테이너입니다. Figma의 Frame에 대응합니다.
category: layout
platforms: [flutter, web]
related: [card, button, stack-layout, scaffold]
tags: [container, layout, primitive, figma]
template: v2
source: layout/frame
---

# Frame

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

방향, 테두리 모양, 그림자를 바꿔 보세요. 미리보기는 폭을 정한 부모 안에 놓습니다. 부모가 폭을 정하지 않는 자리에서는 [플랫폼마다 폭이 다릅니다](#플랫폼-차이).

<Playground component="frame" />

## 구조

`Frame`은 상자 하나입니다. 안쪽 여백, 자식 사이 간격, 테두리와 모서리를 속성으로 정합니다.

<Anatomy demo="frame/anatomy">
<AnatomyItem part="container" name="Container">

배경, 테두리, 모서리, 그림자를 그리는 상자. 안쪽 여백은 `padding`입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=child-0]" side="top" name="children">

`child` 하나 또는 `children` 여러 개. 둘은 함께 넣지 않습니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=child-2]" side="top" name="gap으로 띄운 자식">

`direction`이 있으면 자식 사이를 `gap`만큼 띄웁니다.

</AnatomyItem>
</Anatomy>

## 형태

### 면과 그림자

`backgroundColor` · `gradient` · `backgroundImage`가 면을 칠합니다. `elevation`은 `none` · `soft` · `medium` · `strong` 네 단계의 그림자입니다.

<Preview demo="frame/surface" />

### 테두리

테두리는 `borderColor`를 지정해야 그립니다. `borderWidth`와 `borderStyle`만 주면 아무것도 그리지 않습니다. `borderWidth`를 비우면 실선은 플랫폼의 가장 얇은 선입니다. Flutter의 `dotted`는 두께를 비우면 보이지 않으니 `borderWidth`를 지정하세요. Jaspr Web의 점선 · 점 테두리는 두께를 비우면 1입니다.

<Preview demo="frame/border-style" />

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>
<a id="do"></a>
<a id="dont"></a>
<a id="do-1"></a>
<a id="dont-1"></a>
<a id="do-2"></a>
<a id="동작-스펙-behavior"></a>

## 사용 가이드

Figma의 Frame 하나를 그대로 코드로 옮기거나, 배치와 면을 디자인 토큰으로 정한 상자가 필요할 때 씁니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 머리 · 본문 · 아래 자리가 있는 콘텐츠 면 | [Card](/components/card) |
| 눌러서 동작을 실행하는 것 | [Button](/components/button) · [Clickable](/components/clickable) |
| 자식을 겹쳐 놓거나 좌표로 놓을 때 | [StackLayout](/components/stack-layout) |
| 머리글 · 아래 막대 · 옆 막대가 있는 화면 | [Scaffold](/components/scaffold) |

### 누르는 동작은 버튼에 맡기기

`onTap`은 누를 때 실행되지만, `Frame`은 <kbd>Enter</kbd> · <kbd>Space</kbd>로 실행하는 키보드 처리를 더하지 않습니다. 키보드로 실행해야 하는 동작에는 `Button`을 쓰세요.

<Split>

<Code language="dart" title="이렇게 하세요">
Button(
  variant: CoreButtonVariant.outline,
  onPressed: openDetail,
  child: Text('자세히'),
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 키보드로는 실행할 수 없습니다.
Frame(
  onTap: openDetail,
  borderColor: CoreColor.token(CoreColors.outline),
  child: Text('자세히'),
)
</Code>

</Split>

### 줄어들 자식에는 `flex`

`row` · `column`(뒤집은 방향 포함)에서 `flex`가 없는 자식은 주축 방향으로 줄어들지 않습니다. 좁은 `row`에서 긴 글이 줄을 바꾸게 하려면 그 자식을 `Frame(flex: 1, child: …)`로 감쌉니다. `wrap`에서는 `flex` 없이도 긴 글이 한 줄의 폭 안에서 줄을 바꿉니다.

```dart
Frame(
  direction: CoreFrameDirection.row,
  gap: CoreSpace.space8,
  children: [
    Icon(LucideIcons.house),
    Frame(flex: 1, child: Text('길어질 수 있는 이름')),
  ],
)
```

### 그림자는 하나만 정하기

`boxShadow`를 주면 `elevation`은 쓰지 않습니다. 정해진 네 단계로 충분하면 `elevation`을, 직접 정한 그림자가 필요할 때만 `boxShadow`를 쓰세요.

## 배치

### 방향과 간격

`direction`은 `row` · `column` · `rowReverse` · `columnReverse` · `wrap`입니다. 비우면 flex 배치가 아니니, 자식이 여러 개면 `direction`을 지정하세요. `gap`과 `mainAxisAlignment` · `crossAxisAlignment`는 `direction`이 있을 때 적용됩니다. Flutter의 `wrap`은 `mainAxisAlignment`를 적용하지 않고, `crossAxisAlignment`의 `stretch` · `baseline`은 `start`처럼 놓습니다.

<Preview demo="frame/direction" />

`crossAxisAlignment`를 비우면 Flutter는 자식을 시작 쪽에 놓고, Jaspr Web은 교차축으로 늘립니다. 두 플랫폼에서 같게 보이려면 값을 지정하세요.

자식을 프레임 가운데에 놓으려면 `direction`을 `row`나 `column`으로 정하고 `mainAxisAlignment` · `crossAxisAlignment`를 `center`로 지정하세요. `direction` 없이 쓰는 `alignment`는 플랫폼마다 다르게 동작합니다([플랫폼 차이](#플랫폼-차이)).

### 크기

`width` · `height`처럼 숫자로 정하는 크기는 논리 px입니다. `width` · `height`는 고정 크기, `minWidth` · `maxWidth` · `minHeight` · `maxHeight`는 범위입니다. 같은 축에 고정 크기와 범위를 함께 주면 Flutter는 고정 크기를, Jaspr Web은 범위로 제한한 크기를 씁니다. Flutter에서는 부모가 크기를 강제하면 부모의 크기가 앞섭니다. `margin`은 테두리 바깥의 간격입니다.

`flex`는 이 프레임이 부모 flex에서 차지하는 비중입니다. Flutter에서는 `Row` · `Column`이나 `direction`이 `row` · `column` · `rowReverse` · `columnReverse`인 `Frame`의 직접 자식일 때만 쓸 수 있습니다. `direction`이 `wrap`인 `Frame`의 자식에 주면 Flutter에서 오류가 납니다. 남는 폭을 두 플랫폼에서 똑같이 채우려면 `fit: CoreFlexFit.tight`를 지정하세요.

<Preview demo="frame/flex" />

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

생성자의 겉모습 속성(`backgroundColor`, `borderColor`, `borderRadius`, `padding`, `elevation` 등)과 `frameStyle`, 테마의 `CoreFrameTheme`이 겹칩니다. 우선순위는 생성자 속성, `frameStyle`, 테마 순입니다. `clipBehavior`는 생성자 값이 기본값(`hardEdge`)이면 스타일과 테마의 값을 씁니다.

<a id="figma-매핑"></a>

### Figma 속성 대응

| Figma | Frame 속성 |
| --- | --- |
| Auto layout 방향 (Horizontal · Vertical · Wrap) | `direction` |
| Auto layout 간격 | `gap` |
| Auto layout 정렬 | `mainAxisAlignment` · `crossAxisAlignment` |
| 크기 (Fixed · Fill) | `width` · `height`. Fill은 부모의 주축 방향이면 `flex: 1` · `fit: CoreFlexFit.tight`, 교차축 방향이면 부모의 `crossAxisAlignment: CoreCrossAxisAlignment.stretch`. Flutter에서는 부모의 그 방향 크기가 정해져 있어야 하며 아니면 오류가 나고, `wrap` 부모의 `stretch`는 늘리지 않습니다. |
| Padding | `padding` |
| Fill: 단색 · 그라디언트 · 이미지 | `backgroundColor` · `gradient` · `backgroundImage` |
| Stroke: 색 · 두께 · 모양 · 모서리 | `borderColor` · `borderWidth` · `borderStyle` · `borderRadius` |
| Effects: 그림자 · 안쪽 그림자 | `boxShadow` 또는 `elevation` · `innerShadow` |
| Effects: Layer blur · Background blur | `layerBlur` · `backdropBlur` |
| 투명도 · 변형 · 내용 자르기 | `opacity` · `transform` · `clipBehavior` |

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

`withStyle(…)`은 `frameStyle`에 값을 겹칩니다. `radius16`처럼 모서리 반경을 정하는 getter와, `primary` · `surface`처럼 배경색을 정하는 getter가 있습니다. getter는 `frameStyle`을 바꾸므로, 생성자의 `backgroundColor`를 이미 준 프레임에서는 색 getter가 보이지 않습니다. `outline` getter도 테두리가 아니라 배경색을 정합니다.

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class FrameChainExample extends StatelessWidget {
  const FrameChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        Frame(
          direction: CoreFrameDirection.row,
          gap: CoreSpace.space12,
          crossAxisAlignment: CoreCrossAxisAlignment.center,
          padding: const CoreEdgeInsets.all(CoreSpace.space16),
          children: const [
            Icon(
              LucideIcons.frame,
              iconStyle: CoreIconStyle(size: CoreSpace.space24),
            ),
            Text('기본 프레임'),
          ],
        ).radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(borderColor·borderWidth)까지 한 번에.
        Frame(
          direction: CoreFrameDirection.row,
          gap: CoreSpace.space12,
          crossAxisAlignment: CoreCrossAxisAlignment.center,
          padding: const CoreEdgeInsets.all(CoreSpace.space16),
          children: const [
            Icon(
              LucideIcons.frame,
              iconStyle: CoreIconStyle(size: CoreSpace.space24),
            ),
            Text('직접 지정'),
          ],
        ).withStyle(
          const CoreFrameStyle(
            backgroundColor: CoreColor.token(CoreColors.surfaceContainer),
            borderColor: CoreColor.token(CoreColors.tertiary),
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            borderWidth: CoreStrokeWidth.stroke2,
          ),
        ),
      ],
    );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class FrameChainExample extends StatelessComponent {
  const FrameChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        Frame(
          direction: CoreFrameDirection.row,
          gap: CoreSpace.space12,
          crossAxisAlignment: CoreCrossAxisAlignment.center,
          padding: const CoreEdgeInsets.all(CoreSpace.space16),
          children: [
            Icon(
              LucideIcons.frame,
              iconStyle: CoreIconStyle(size: CoreSpace.space24),
            ),
            Text('기본 프레임'),
          ],
        ).radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(borderColor·borderWidth)까지 한 번에.
        Frame(
          direction: CoreFrameDirection.row,
          gap: CoreSpace.space12,
          crossAxisAlignment: CoreCrossAxisAlignment.center,
          padding: const CoreEdgeInsets.all(CoreSpace.space16),
          children: [
            Icon(
              LucideIcons.frame,
              iconStyle: CoreIconStyle(size: CoreSpace.space24),
            ),
            Text('직접 지정'),
          ],
        ).withStyle(
          const CoreFrameStyle(
            backgroundColor: CoreColor.token(CoreColors.surfaceContainer),
            borderColor: CoreColor.token(CoreColors.tertiary),
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            borderWidth: CoreStrokeWidth.stroke2,
          ),
        ),
      ],
      classes: 'flex flex-col items-start',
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

`a11y`와 `onTap`이 없으면 `Frame`은 역할을 따로 붙이지 않고 자식의 의미를 그대로 전합니다. Jaspr Web에서 `tag`를 `nav` · `main`처럼 의미가 있는 태그로 바꾸면 브라우저가 그 태그의 역할로 알립니다. Flutter는 `tag`로 역할을 만들지 않습니다.

| 설정 | Flutter | Jaspr Web |
| --- | --- | --- |
| `onTap`만 | 버튼으로 알립니다. | `Frame`은 역할을 붙이지 않습니다. |
| `a11y.role` | 전달할 수 있는 역할만 알립니다(아래 설명). | `role` 속성 |
| `a11y.label` | 이름 | `aria-label` |

Jaspr Web의 역할 없는 `div`에 붙인 이름은 보조 기술이 읽지 않을 수 있습니다. 이름은 역할과 함께 주세요. Flutter에서 `main` · `navigation` · `region` · `contentInfo` 역할은 이름이 있어야 붙습니다. `tab` · `menuItemCheckbox` · `menuItemRadio` · `progressBar`처럼 선택 · 체크 · 값 상태가 필요한 역할은 `Frame`이 그 상태를 넘기지 않아 Flutter에서 붙지 않습니다. `status` · `alert`는 Flutter에서 실시간 알림 영역(live region)이 됩니다.

Flutter의 나머지 역할 가운데 일부도 이름 그대로 전달되지 않습니다.

| `a11y.role` | Flutter에서 알리는 것 |
| --- | --- |
| `checkbox` · `toggleSwitch` · `textbox` · `application` · `listBox` · `option` · `tree` · `treeItem` · `toolbar` · `tooltip` · `comboBox` | 역할 없음 |
| `radio` | 하나만 고르는 묶음의 항목이라는 정보만, 선택 상태 없음 |
| `separator` · `scrollbar` | 슬라이더 |
| `banner` | 머리글 |
| `group` | 역할 없는 묶음 |
| `presentation` | 자식까지 보조 기술에서 숨김 |

읽혀야 하는 내용에는 `presentation`을 쓰지 마세요. 상태가 있거나 부모와 자식 구조가 필요한 역할(`menu` · `listItem` · `table` · `cell` 등)은 전용 컴포넌트를 쓰세요.

### 키보드

| 키 | Flutter | Jaspr Web |
| --- | --- | --- |
| <kbd>Tab</kbd> | `onFocus`를 준 경우에 멈춥니다. | `onTap`을 준 경우에 멈춥니다. |
| <kbd>Enter</kbd> · <kbd>Space</kbd> | `onTap`을 실행하지 않습니다. | 기본 `div`에서는 `onTap`을 실행하지 않습니다. |

### 스크린 리더

프레임에 따로 붙이는 이름은 `a11y.label`로 정합니다. 비우면 자식의 글이 읽힙니다. Flutter에서 `a11y` 없이 `onTap`만 준 프레임은 자식의 글이 버튼 이름이 될 수 있습니다.

### 포커스 관리

`Frame`은 포커스를 옮기거나 가두지 않고, 포커스 표시를 따로 그리지 않습니다. Flutter에서 `onFocus`로 멈추는 지점에는 보이는 표시가 없고, Jaspr Web은 브라우저의 기본 표시를 씁니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| 공통 | `Frame`은 `onTap`을 <kbd>Enter</kbd> · <kbd>Space</kbd>로 실행하는 키보드 처리를 더하지 않습니다. |
| 공통 | 최소 터치 영역을 넓히지 않습니다. 필요한 크기는 `minWidth` · `minHeight`로 정하거나 전용 컨트롤을 쓰세요. |
| Flutter | `direction` 없이 `alignment`를 주면 자식이 아니라 프레임 상자를 부모 안에서 옮기고, 크기를 정한 프레임의 자식은 상자 크기로 늘어납니다. |
| Flutter | 배경 · 그라디언트 · 이미지 · 테두리 · 모서리 · 그림자 가운데 하나도 없으면 `clipBehavior`와 `backdropBlur` · `innerShadow`가 적용되지 않습니다. |
| Flutter | `borderWidth`를 비운 `dotted` 테두리는 그려지지 않습니다. |
| Flutter | `backdropBlur`를 주면 `clipBehavior` 값과 관계없이 상자 모양으로 자르고, `elevation` · `boxShadow`의 바깥 그림자도 보이지 않습니다. |
| Jaspr Web | 점선 · 점 테두리는 왼쪽 위 모서리의 반경을 네 모서리에 씁니다. |

> 동작 줄이기 · 고대비 · 색 강제 모드 · 최소 터치 영역처럼 모든 컴포넌트에 걸리는 내용은 [접근성](/accessibility) 페이지가 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 폭을 정하지 않은 프레임(`direction`이 없거나 `row` · `column`)의 폭 | 내용만큼 | 블록 부모의 폭을 채움 |
| `direction` 없이 `children` 여러 개 | 시작 쪽에 맞춰 세로로 쌓음 | HTML의 기본 흐름. `Text` 같은 자식은 옆으로 이어집니다. |
| `child`와 `children`을 함께 넣음 | 디버그 빌드에서 assert 오류 | 오류 없이 `children`만 그림 |
| `wrap`의 `mainAxisAlignment` | 적용하지 않음 | 적용 |
| `row` · `column`의 `crossAxisAlignment: baseline` | 오류가 납니다. | `row`에서 글자의 기준선을 맞춤 |
| `crossAxisAlignment`를 비움 | 시작 쪽 | 교차축으로 늘림 |
| `direction` 없는 `alignment` | 프레임 상자를 부모 안에서 옮김 | 프레임 안에서 자식을 정렬 |
| `flex`와 기본 `fit`(`loose`) | 자식의 크기를 유지할 수 있음 | 남는 폭을 채움 |
| 장식이 없는 프레임의 `clipBehavior` | 자르지 않음. `row` · `column` 계열이 넘치면 디버그 빌드에 넘침 오류 표시 | `none`이 아니면 잘림 |
| `elevation`과 `innerShadow`를 함께 지정 | 둘 다 그림 | 안쪽 그림자만 그림. 둘 다 필요하면 바깥 그림자를 `boxShadow`로 지정합니다. |
| `transformAlignment`를 비운 `transform`의 기준점 | 왼쪽 위 | 가운데 |
| `onTap` · `onHover` · `cursor`가 반응하는 영역 | `margin` 영역도 포함 | `margin` 영역은 제외 |
| `cursor`를 비우고 `onTap`을 준 프레임의 커서 | 누를 수 있다는 커서 | `Frame`이 따로 지정하지 않음 |
| 장식이 없는 프레임의 `backdropBlur` · `innerShadow` | 적용하지 않음 | 적용 |
| `visible: false` | 크기가 0인 빈 위젯. 부모의 자식으로 남아 `gap`은 그대로 생깁니다. | `display: none`인 빈 요소. `gap`도 생기지 않습니다. |
| `transform` 타입 | `Matrix4` | CSS 문자열 |
| `tag` | 쓰지 않음 | 루트의 HTML 태그(기본 `div`) |
| `a11y.id` · `a11y.attributes` | 쓰지 않음 | 루트의 HTML id와 속성 |
| 웹 전용 속성 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers` |

<a id="props"></a>
<a id="props-parameters"></a>

## API

`W`는 Flutter에서는 `Widget`, Jaspr Web에서는 `Component`입니다. `child`와 `children`은 함께 넣지 마세요. Flutter는 디버그 빌드에서 assert 오류가 나고, Jaspr Web은 오류 없이 `children`만 그립니다.

<a id="레이어-1-시각-figma"></a>

### 생성자: 배치와 크기

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `direction` | `CoreFrameDirection?` | `null` | `row` · `column` · `rowReverse` · `columnReverse` · `wrap` |
| `gap` | `double?` | `null` | 자식 사이 간격 |
| `mainAxisAlignment` | `CoreMainAxisAlignment?` | `null` | 주축 정렬 |
| `crossAxisAlignment` | `CoreCrossAxisAlignment?` | `null` | 교차축 정렬. `start` · `end` · `center` · `stretch` · `baseline`. Flutter의 `row` · `column` 계열에서는 `baseline`을 쓰지 마세요. |
| `alignment` | `CoreAlignment?` | `null` | `direction`이 없을 때의 정렬 |
| `width` · `height` | `double?` | `null` | 고정 크기 |
| `minWidth` · `minHeight` · `maxWidth` · `maxHeight` | `double?` | `null` | 크기 범위 |
| `flex` | `int?` | `null` | 부모 flex에서의 비중 |
| `fit` | `CoreFlexFit?` | `null` | `tight` · `loose`. `flex`가 있고 비우면 `loose` |
| `padding` · `margin` | `CoreEdgeInsets?` | `null` | 안쪽 · 바깥 간격. `CoreEdgeInsets.directional`은 두 플랫폼 모두 오류가 나니 `all` · `symmetric` · `only` · `fromLTRB`를 쓰세요. |

### 생성자: 면과 효과

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `backgroundColor` | `CoreColor?` | `null` | 배경색. `gradient`가 있으면 그라디언트를 그립니다. |
| `gradient` | `CoreGradient?` | `null` | 선형 · 방사형 그라디언트 |
| `backgroundImage` | `CoreImageSource?` | `null` | 배경 이미지. 맞춤 값은 `CoreImageFit`의 `cover`(기본) · `contain` · `fill` · `none` · `scaleDown` |
| `borderColor` | `CoreColor?` | `null` | 테두리 색. 지정해야 테두리를 그립니다. |
| `borderWidth` | `double?` | `null` | 테두리 두께 |
| `borderStyle` | `CoreFrameBorderStyle?` | `null` | `solid`(기본) · `dashed` · `dotted` · `none` |
| `borderRadius` | `CoreBorderRadius?` | `null` | 모서리 반경 |
| `elevation` | `CoreFrameElevation?` | `null` | 그림자 단계(기본 `none`) |
| `boxShadow` · `innerShadow` | `List<CoreShadowLayer>?` | `null` | 바깥 · 안쪽 그림자. `boxShadow`는 `elevation`보다 앞섭니다. |
| `layerBlur` · `backdropBlur` | `double?` | `null` | 프레임 · 뒤 배경의 흐림 |
| `clipBehavior` | `CoreClipBehavior` | `hardEdge` | 넘치는 내용을 자르는 방식 |
| `opacity` | `double?` | `null` | 0–1 |
| `transform` · `transformAlignment` | `Matrix4?`(Flutter) · `String?`(Web) · `CoreAlignment?` | `null` | 변형과 기준점 |
| `visible` | `bool` | `true` | `false`면 내용을 그리지 않습니다. |
| `duration` | `Duration?` | `null` | 겉모습이 바뀔 때의 전환 시간(기본 0). 배경색 · 실선 테두리 · 모서리 · 바깥 그림자는 두 플랫폼에서 이어집니다. 그라디언트의 변화는 Flutter에서만, `opacity` · `transform` · `width` · `height`의 변화는 Jaspr Web에서만 이어집니다. |
| `frameStyle` | `CoreFrameStyle?` | `null` | 겉모습 값 묶음 |

<a id="레이어-2-동작"></a>

### 생성자: 동작

`onHover`와 `onFocus`는 `bool` 값을 받는 함수입니다.

- `onTap`: 누를 때 실행할 함수.
- `onHover`: 마우스가 들어오면 `true`, 나가면 `false`.
- `onFocus`: 포커스가 들어오면 `true`, 나가면 `false`. Jaspr Web에서는 프레임 안의 자식끼리 포커스가 옮겨 갈 때도 `false`와 `true`가 이어서 전달됩니다.
- `cursor`(`CoreCursor?`): 마우스 커서 모양. `basic` · `pointer` · `text` · `grab` · `grabbing` · `forbidden` · `resizeColumn` · `resizeRow`. 두 플랫폼에서 누를 수 있다는 커서를 보이려면 `CoreCursor.pointer`를 지정하세요.

<a id="레이어-3-html-seo-web-우선-flutter는-semantics-매핑"></a>
<a id="레이어-4-접근성-dom-메타데이터"></a>

### 생성자: 의미

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `a11y` | `CoreFrameA11y?` | `null` | `role` · `label` · `id`(HTML id) · `attributes` |
| `tag` | `String` | `'div'` | Jaspr Web의 HTML 태그 |

<a id="자식"></a>

### 생성자: 자식

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `W?` | `null` | 자식 하나 |
| `children` | `List<W>?` | `null` | 자식 여러 개 |

### 그 밖의 멤버

- `copyWith(…)`는 `null`을 넘긴 속성의 기존 값을 그대로 둡니다.
- `withStyle(CoreFrameStyle)`과 `radius0` · `radius2` · `radius4` · `radius6` · `radius8` · `radius10` · `radius12` · `radius14` · `radius16` · `radius20` · `radius24` · `radius28` · `radius32` · `radius36` · `radius40` · `radius48` · `radius56` · `radius64` · `radius9999` getter.
- 색 getter: `primary` · `secondary` · `tertiary` · `surface` · `surfaceContainer` · `error` · `success` · `warning` · `info` · `outline` · `transparent`.
- Web은 `id`(HTML id) · `classes` · `css` · `attributes` · `eventHandlers` 같은 HTML 속성도 받습니다.

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreFrameStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `backgroundColor` | `CoreColor?` | Background colour override. |
| `borderColor` | `CoreColor?` | Border colour override — and the opt-in gate for the border itself. |
| `borderWidth` | `double?` | Border width (logical px), used once [borderColor] turns the border on. `null` means the platform's own thinnest stroke — a hairline on Flutter, the `border` utility's width on the Web. |
| `dashLength` | `double?` | Dash segment length when `borderStyle` is dashed (logical px). `null` → [defaultDashLength]. |
| `dashSpacing` | `double?` | Gap between dash segments (logical px). `null` → [defaultDashSpacing]. |
| `borderStyle` | `CoreFrameBorderStyle?` | Border style — solid / dashed / dotted / none. |
| `borderRadius` | `CoreBorderRadius?` | Border radius. |
| `elevation` | `CoreFrameElevation?` | Shadow elevation preset. |
| `padding` | `CoreEdgeInsets?` | Inner padding. `null` adds no padding at all. |
| `clipBehavior` | `CoreClipBehavior?` | Clip behaviour. |
| `duration` | `Duration?` | Animation duration for changes to the frame's look — its fill, border, corners and shadow. |
| `shadowBaseColor` | `CoreColor?` | Shadow base tint override. `null` defers to [defaultShadowBaseColor]. |

<!-- STYLE_TABLE:END -->

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="frame/related-card" title="Card">

머리, 본문, 아래 자리가 있는 콘텐츠 면입니다.

</Card>
<Card demo="frame/related-button" title="Button">

눌러서 동작을 실행합니다.

</Card>
</Cards>

겹쳐 놓을 때는 [StackLayout](/components/stack-layout), 화면 전체의 뼈대는 [Scaffold](/components/scaffold)를 씁니다.

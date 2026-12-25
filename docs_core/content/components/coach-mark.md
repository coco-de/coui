---
title: CoachMark
description: 화면의 한 곳을 가리키며 설명하는 카드와, 그곳만 밝게 남기는 층
category: overlay
platforms: [flutter, web]
related: [popover, tooltip, dialog, step-item]
tags: [coach-mark, tutorial, onboarding, tour, spotlight]
template: v2
source: overlay/coach_mark
---

# CoachMark

<a id="live-preview"></a>

## 플레이그라운드

`CoachMark`는 화면의 한 곳을 화살표로 가리키며 설명하는 카드입니다. 제품 둘러보기나 첫 사용 안내의 한 걸음을 맡습니다. 속성을 바꿔 보며 카드를 확인하세요. 만들어진 코드는 두 플랫폼에서 그대로 쓸 수 있습니다.

<Playground component="coach-mark" />

카드는 스스로 자리를 잡거나 화면을 어둡게 하지 않습니다. 앱이 대상 옆에 놓고, 어두운 배경이 필요하면 `CoachMarkSpotlight`를 카드 아래에 깝니다.

## 구조

<Anatomy demo="coach-mark/anatomy">
<AnatomyItem part="container" name="Container">

카드의 판과 화살표입니다. 판은 `Popup`으로 그립니다. 바탕은 `surfaceBright`, 모서리는 14, 안쪽 여백은 위아래 18 · 좌우 20, 폭은 320입니다. 화살표는 밑변 20 · 높이 10의 삼각형이고 판과 같은 색입니다. 판 안의 칸은 8씩 떨어집니다.

</AnatomyItem>
</Anatomy>

판 안에는 위에서부터 다음이 놓입니다. `title`만 필수입니다.

| 칸 | 내용 | 글자 |
| --- | --- | --- |
| `stepLabel` | 몇 번째 걸음인지 알리는 짧은 글 | `labelMedium` · `primary` |
| `title` | 카드의 제목. 카드의 접근 가능한 이름이기도 합니다 | `titleMedium` · `onSurface` |
| `description` | 설명 | `bodyMedium` · `onSurfaceVariant` |
| `leadingAction` | 앞쪽의 조용한 행동(건너뛰기 · 이전) | 넘긴 위젯 그대로 |
| `trailingAction` | 뒤쪽의 주된 행동(다음 · 완료) | 넘긴 위젯 그대로 |

글은 자르지 않습니다. 길면 줄을 바꾸고 카드가 아래로 자랍니다. 두 행동이 한 줄에 들어가지 않으면 두 줄로 나뉩니다. 행동이 하나뿐이면 끝쪽에 놓입니다.

## 화살표

`arrowSide`는 화살표가 **카드의 어느 변에 붙는지**를 정합니다. 대상이 카드 위에 있으면 `top`입니다. 기본값 `none`은 화살표를 그리지 않습니다.

<Preview demo="coach-mark/sides" />

- `start` · `end`는 읽는 방향을 따릅니다. 오른쪽에서 왼쪽으로 쓰는 화면에서 `start`는 오른쪽 변입니다.
- `arrowOffset`은 그 변의 시작에서 화살표 가운데까지의 거리입니다. `top` · `bottom`은 읽는 방향의 시작에서, `start` · `end`는 위에서 잽니다. 주지 않으면 변의 가운데입니다.
- 화살표는 둥근 모서리 위로 나가지 않습니다. 벗어난 값은 변의 곧은 부분 끝에서 멈춥니다.
- `arrowOffset`은 화면에서 잰 길이라 테마의 배율을 곱하지 않습니다.
- 화살표가 붙은 변으로 위젯의 크기가 화살표 높이만큼 커집니다. 대상과의 거리는 카드의 변이 아니라 화살표 끝에서 잽니다.

## 접은 카드

`expanded: false`를 주면 카드가 한 줄로 줄어듭니다. 앞쪽에는 단계 글과 제목이, 끝쪽에는 `trailingAction`이 남습니다. 좁은 화면에서 사용자가 안내한 일을 시작한 뒤, 카드가 내용을 덜 가리게 할 때 씁니다.

<Preview demo="coach-mark/collapsed" />

- `description`과 `leadingAction`은 접은 동안 그리지 않고 스크린 리더도 읽지 않습니다. 값은 계속 넘겨 두면 됩니다. 다시 펼치면 돌아옵니다.
- 화살표와 카드 폭은 그대로입니다. 긴 제목은 자르지 않고 줄을 바꿉니다.
- `trailingAction`은 접고 펼쳐도 상태와 포커스를 잃지 않습니다. 접힐 때 사라지는 `leadingAction`에 포커스가 있었다면 앱이 옮겨 줍니다.
- 카드가 스스로 접히지는 않습니다. 언제 접을지는 앱이 정합니다.
- 접은 카드의 제목과 간격은 `collapsedTitleStyle` · `collapsedTextGapStyle` · `collapsedActionGapStyle`로 따로 바꿉니다. `titleStyle`은 펼친 카드에만 적용됩니다.

## 스포트라이트

`CoachMarkSpotlight`는 대상 자리만 남기고 나머지를 어둡게 합니다. 대상 둘레에는 `primary` 색 고리를 그립니다.

<Preview demo="coach-mark/spotlight" />

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
Stacks(
  children: [
    page,
    Position.fill(
      child: CoachMarkSpotlight(target: saveButtonRect),
    ),
    Position(
      left: saveButtonRect.left,
      top: saveButtonRect.bottom + CoreSpace.space8,
      child: coachMark,
    ),
  ],
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
div(
  [
    page,
    CoachMarkSpotlight(target: saveButtonRect),
    div([coachMark], classes: 'absolute', styles: cardPosition),
  ],
  classes: 'relative',
)
```

  </TabItem>
</Tabs>

- `target`은 층의 왼쪽 위에서 잰 사각형입니다. `null`이면 전체를 어둡게 하고 고리를 그리지 않습니다.
- 대상이 움직이거나 화면을 스크롤하면 다시 재서 넘깁니다. 층이 대상을 따라가지 않습니다.
- 어두운 곳을 누르면 뒤 화면에 닿지 않고 `onBarrierPressed`를 부릅니다.
- 대상은 그대로 누를 수 있습니다. 보여 주기만 하려면 `targetEnabled: false`를 줍니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

### 이럴 때 씁니다

- 처음 온 사람에게 화면의 중요한 곳을 차례로 알려 줄 때
- 새 기능이 어디에 생겼는지 한 번 짚어 줄 때

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 컴포넌트 |
| --- | --- |
| 버튼 이름이나 짧은 도움말 한 줄 | [Tooltip](/components/tooltip) |
| 눌러서 열고 안에서 조작하는 패널 | [Popover](/components/popover) |
| 답을 받아야 다음으로 넘어가는 확인 | [Dialog](/components/dialog) |
| 할 일을 목록으로 보여 줄 때 | [StepItem](/components/step-item) 의 카드형 |

<a id="do"></a>
<a id="dont"></a>

### 한 걸음에 하나씩

<Cards columns="2">
<Card demo="coach-mark/do-one-thing" tone="do" eyebrow="이렇게 하세요" height="260">

카드 하나는 한 곳만 설명합니다. 언제든 그만둘 수 있게 건너뛰기를 함께 둡니다.

</Card>
<Card demo="coach-mark/dont-many" tone="dont" eyebrow="이렇게 하지 마세요" height="260">

여러 곳의 사용법을 한 카드에 담지 않습니다. 화살표가 가리키는 곳과 글이 어긋납니다.

</Card>
</Cards>

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

카드는 `coachMarkStyle`(`CoreCoachMarkStyle`), 스포트라이트는 `spotlightStyle`(`CoreCoachMarkSpotlightStyle`)로 바꿉니다. 앱 전체 값은 `CoreCoachMarkTheme` 하나에 함께 둡니다.

```dart
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: CoreComponentTheme(
    coachMark: CoreCoachMarkTheme(
      style: CoreCoachMarkStyle(
        panelStyle: CorePopupStyle(
          minWidth: CoreLayout.layout280,
          maxWidth: CoreLayout.layout280,
        ),
      ),
      spotlightStyle: CoreCoachMarkSpotlightStyle(
        targetPadding: CoreSpace.space4,
      ),
    ),
  ),
)
```

### 값이 정해지는 순서

뒤에 있을수록 우선하고, 필드마다 따로 합쳐집니다.

```text
카드
  CorePopupTheme.style                 // 앱의 모든 Popup (판만)
    → CoreCoachMarkStyle.default*
    → CoreCoachMarkTheme.style
    → coachMarkStyle

스포트라이트
  CoreCoachMarkSpotlightStyle.default*
    → CoreCoachMarkTheme.spotlightStyle
    → spotlightStyle
```

카드의 폭은 최소와 최대가 모두 320입니다. 폭을 바꿀 때는 `panelStyle`의 `minWidth`와 `maxWidth`를 함께 적습니다. Flutter에서는 놓인 자리가 그보다 좁으면 자리에 맞춰 줄어들고, Web에서는 브라우저 화면보다 넓어지지 않습니다.

### 빠른 오버라이드 (Chain)

`withStyle`은 지금의 `coachMarkStyle` 위에 넘긴 값을 합친 새 `CoachMark`를 돌려줍니다. `contentPadding`은 판의 안쪽 여백만 바꾸는 짧은 형태입니다.

<Preview component="coach-mark" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class CoachMarkChainExample extends StatelessWidget {
  const CoachMarkChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const CoachMark(
          title: '템플릿 고르기',
          description: '비슷한 템플릿에서 시작하면 바꿀 곳만 고치면 됩니다.',
          arrowSide: CoreCoachMarkArrowSide.top,
          arrowOffset: 40,
        )
        .contentPadding(const CoreEdgeInsets.all(CoreSpace.space16))
        .withStyle(
          const CoreCoachMarkStyle(
            panelStyle: CorePopupStyle(
              minWidth: CoreLayout.layout280,
              maxWidth: CoreLayout.layout280,
            ),
            titleStyle: CoreTextStyle(color: CoreColor.primary),
          ),
        );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class CoachMarkChainExample extends StatelessComponent {
  const CoachMarkChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return const CoachMark(
          title: '템플릿 고르기',
          description: '비슷한 템플릿에서 시작하면 바꿀 곳만 고치면 됩니다.',
          arrowSide: CoreCoachMarkArrowSide.top,
          arrowOffset: 40,
        )
        .contentPadding(const CoreEdgeInsets.all(CoreSpace.space16))
        .withStyle(
          const CoreCoachMarkStyle(
            panelStyle: CorePopupStyle(
              minWidth: CoreLayout.layout280,
              maxWidth: CoreLayout.layout280,
            ),
            titleStyle: CoreTextStyle(color: CoreColor.primary),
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

| 노드 | Flutter | Jaspr Web |
| --- | --- | --- |
| 카드 | 대화상자(dialog) 역할, 이름은 `title` | `role="dialog"`, `aria-modal="false"`, `aria-label`은 `title` |
| 화살표 | 시맨틱 없음 | `aria-hidden="true"` |
| 스포트라이트 | 시맨틱 없음 | `aria-hidden="true"` |

카드는 화면을 가로막지 않는 대화상자입니다. 대상을 계속 쓸 수 있어야 하므로 포커스를 가두지 않습니다.

### 키보드

| 키 | 동작 |
| --- | --- |
| `Escape` | 포커스가 카드 안에 있으면 `onDismiss`를 부릅니다. `onDismiss`가 없으면 처리하지 않습니다 |
| `Tab` | 카드 안의 행동을 차례로 지나 카드 밖으로 나갑니다 |

### 스크린 리더

- Flutter에서 `onDismiss`를 주면 스크린 리더의 닫기 동작으로도 카드를 닫을 수 있습니다.
- 카드의 글을 먼저 읽고, 행동을 앞쪽부터 하나씩 읽습니다. 접은 카드는 단계 글 · 제목 · 뒤쪽 행동만 읽습니다.
- 카드가 나타나거나 접혔다고 스스로 알리지 않습니다. 카드로 포커스를 옮기면 이름과 내용을 읽습니다.

### 포커스 관리

카드는 포커스를 옮기지 않습니다. 둘러보기를 시작할 때 주된 행동으로 포커스를 옮기고, 끝나면 시작한 자리로 되돌리는 일은 앱이 합니다.

### 알려진 제약

- **스포트라이트가 뒤 화면을 막는 범위가 플랫폼마다 다릅니다.** Flutter는 대상을 쓸 수 없을 때(`targetEnabled: false` 또는 `target: null`) 뒤 화면을 스크린 리더에서도 숨깁니다. Web은 숨기지 않으므로 필요하면 페이지에 `inert`를 직접 줍니다.
- **키보드 포커스는 어두운 곳의 컨트롤에도 닿습니다.** 두 플랫폼 모두 포인터만 막습니다.
- **화살표에는 그림자가 없습니다.** 그림자는 판에만 있습니다.

> 전역 축(동작 줄이기 · 고대비 · 색 강제 모드 · 시맨틱 역할 · 최소 터치 타겟)은
> [접근성](/accessibility) 페이지가 한 곳에서 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| `target`의 타입 | `Rect` | `dart:math`의 `Rectangle<double>` |
| 스포트라이트의 크기 | 부모가 준 크기를 채웁니다. `Position.fill`에 둡니다 | 위치가 정해진 가장 가까운 조상을 채웁니다(`absolute inset-0`) |
| 크기의 배율 | 카드의 치수에 `theme.scaling`이 적용됩니다 | `rem` 단위라 브라우저의 루트 글자 크기를 따릅니다 |
| 닫기 | `Escape`와 스크린 리더의 닫기 동작 | `Escape` |
| HTML 속성 | 없음 | `id` · `classes` · `css` · `attributes` · `tag` |

<a id="props-parameters"></a>

## API

### `CoachMark` 속성

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `title` | `String` | 필수 | 카드의 제목이자 접근 가능한 이름 |
| `description` | `String?` | `null` | 제목 아래의 설명 |
| `stepLabel` | `String?` | `null` | 제목 위의 짧은 글(몇 번째 걸음인지) |
| `leadingAction` | `Widget?` · `Component?` | `null` | 앞쪽의 조용한 행동 |
| `trailingAction` | `Widget?` · `Component?` | `null` | 뒤쪽의 주된 행동 |
| `expanded` | `bool` | `true` | `false`면 단계 글 · 제목 · 뒤쪽 행동만 한 줄로 그립니다 |
| `arrowSide` | `CoreCoachMarkArrowSide` | `none` | 화살표가 붙는 변 |
| `arrowOffset` | `double?` | `null` | 변의 시작에서 화살표 가운데까지의 거리. `null`이면 가운데 |
| `onDismiss` | `VoidCallback?` | `null` | 사용자가 카드를 닫으려 할 때 |
| `coachMarkStyle` | `CoreCoachMarkStyle?` | `null` | 이 카드의 겉모습을 덮어쓰는 값 |

### `CoachMarkSpotlight` 속성

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `target` | `Rect?` · `Rectangle<double>?` | `null` | 밝게 남길 자리. `null`이면 전체를 어둡게 합니다 |
| `targetEnabled` | `bool` | `true` | 대상을 누를 수 있는지 |
| `onBarrierPressed` | `VoidCallback?` | `null` | 어두운 곳을 눌렀을 때 |
| `spotlightStyle` | `CoreCoachMarkSpotlightStyle?` | `null` | 이 층의 겉모습을 덮어쓰는 값 |

### 웹 전용

두 컴포넌트가 함께 받습니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `id` | `String?` | `null` | 루트 요소의 id |
| `classes` | `String?` | `null` | 루트에 더하는 클래스 |
| `css` | `Styles?` | `null` | 루트에 더하는 인라인 스타일 |
| `attributes` | `Map<String, String>?` | `null` | 루트의 HTML 속성 |
| `tag` | `String` | `'div'` | 루트 요소의 태그 |

### `CoreCoachMarkTheme` 필드

`CoreComponentTheme(coachMark: …)`에 넣습니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `style` | `CoreCoachMarkStyle?` | `null` | 모든 카드에 적용하는 값 |
| `spotlightStyle` | `CoreCoachMarkSpotlightStyle?` | `null` | 모든 스포트라이트에 적용하는 값 |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreCoachMarkStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `panelStyle` | `CorePopupStyle?` | The card itself — a composed `Popup`: fill, border, radius, padding, shadow, width band, and the gap between its lines (`spacing`). The arrow is painted in the same fill and border. Merged on top of [defaultPanelStyle]. |
| `stepLabelStyle` | `CoreTextStyle?` | Step-label typography and colour. Merged on top of [defaultStepLabelStyle]. |
| `titleStyle` | `CoreTextStyle?` | Title typography and colour. Merged on top of [defaultTitleStyle]. |
| `descriptionStyle` | `CoreTextStyle?` | Description typography and colour. Merged on top of [defaultDescriptionStyle]. |
| `actionsPadding` | `CoreEdgeInsets?` | Space around the actions row, on top of the card's own line gap. Falls back to [defaultActionsPadding]. |
| `actionsGapStyle` | `CoreGapStyle?` | Gap kept between the two actions, and between their lines once they wrap. Merged on top of [defaultActionsGapStyle]. |
| `collapsedTitleStyle` | `CoreTextStyle?` | Title typography and colour while the card is collapsed. Merged on top of [defaultCollapsedTitleStyle]; [titleStyle] does not reach it. |
| `collapsedTextGapStyle` | `CoreGapStyle?` | Gap between the step label and the title while the card is collapsed. Merged on top of [defaultCollapsedTextGapStyle]. |
| `collapsedActionGapStyle` | `CoreGapStyle?` | Gap between the texts and the action beside them while the card is collapsed. Merged on top of [defaultCollapsedActionGapStyle]. |
| `arrowWidth` | `double?` | Length of the arrow's base along the edge (logical px). Falls back to [defaultArrowWidth]. |
| `arrowDepth` | `double?` | How far the arrow reaches out of the edge (logical px). Falls back to [defaultArrowDepth]. |

<!-- STYLE_TABLE:END -->

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

- [Popover](/components/popover) — 눌러서 여는 패널
- [Tooltip](/components/tooltip) — 짧은 도움말
- [Dialog](/components/dialog) — 답을 받아야 하는 확인
- [StepItem](/components/step-item) — 할 일 목록의 한 줄

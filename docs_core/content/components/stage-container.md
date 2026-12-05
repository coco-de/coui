---
title: StageContainer
description: 부모 폭을 재서 중단점 단계에 맞는 좌우 여백을 계산하고, 그 값을 builder에 넘기는 반응형 컨테이너
category: layout
platforms: [flutter, web]
related: [responsive-container, responsive-grid, resizable]
tags: [responsive, breakpoint, container, layout]
template: v2
source: layout/stage_container
---

# StageContainer

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

부모 폭, 중단점 전략, 기본 여백의 좌우 값을 바꿔 보며 StageContainer의 여백을 확인하고, 만들어진 코드를 복사하세요.

<Playground component="stage-container" />

StageContainer는 부모의 폭을 재서, 폭을 중단점 단계에 맞추고 남는 폭을 좌우 여백으로 나눕니다. 스스로 그리는 겉모습은 없습니다. 미리보기의 테두리 친 바탕은 부모이고, 색을 칠한 상자는 `builder`가 만든 내용입니다. 상자의 글자는 `builder`가 받은 왼쪽 · 오른쪽 여백이고, 코드의 `PageContent`는 화면의 내용이 들어갈 자리입니다.

- 기본 단계는 576부터라 미리보기 칸보다 넓습니다. 그래서 `staged`는 단계 `[128, 176, 224]`를, `constant`는 간격 128(`minSize`도 128)을 씁니다.
- 미리보기 칸이 고른 폭보다 좁으면 부모는 칸 폭까지만 넓어지고, 여백도 그 폭으로 계산합니다. `나란히`로 볼 때는 두 칸의 폭에 따라 숫자가 서로 다를 수 있습니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
StageContainer(
  builder: (context, padding) {
    return Padding(
      padding: padding.toValue(),
      child: Text('중단점 단계에 맞춰 가운데에 놓인 콘텐츠'),
    );
  },
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
StageContainer(
  builder: (context, padding) {
    // 여백은 안쪽 div 에 이미 적용돼 있으므로 다시 적용하지 않습니다.
    return div([Text('웹 콘텐츠').bodyMedium.onSurface]);
  },
)
```

  </TabItem>
</Tabs>

두 플랫폼은 `builder` · `breakpoint` · `padding` · `stageContainerStyle`을 같은 이름으로 받고, `builder`의 `padding`도 똑같이 `CoreEdgeInsets`입니다. `builder`가 돌려주는 타입만 `Widget`과 `Component`로 갈립니다. Flutter에서는 받은 `padding`을 직접 적용합니다. Web은 StageContainer가 안쪽 `<div>`에 이미 적용합니다.

## 구조

<Anatomy demo="stage-container/anatomy">
<AnatomyItem part="container" name="부모">

StageContainer에 폭을 주는 자리입니다. Flutter는 부모가 허락하는 최대 폭을 읽고, Web은 StageContainer가 그리는 바깥 `<div>`의 폭을 잽니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=padding]" side="top" name="padding">

계산한 여백입니다. 기본 `padding`의 좌우 값에 남는 폭의 절반을 더합니다. 오른쪽에도 같은 방식으로 생깁니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=content]" side="top" name="builder">

`builder`가 돌려준 내용입니다.

</AnatomyItem>
</Anatomy>

부모 폭 256, 단계 `[128, 176, 224]`, 기본 여백 좌우 24 · 위아래 8일 때의 모습입니다. 256은 마지막 단계 224보다 넓으므로 좌우 여백은 각각 24 + 16 = 40이고, 내용 폭은 176입니다.

<Note>

웹 문서의 본문 미리보기는 서버에서 그린 정지 화면이라 StageContainer가 폭을 재지 않습니다. 그래서 위 그림과 [여백 계산](#여백-계산)의 Web 미리보기는 같은 계산식으로 그린 그림이며, 앱의 밀도와 `CoreStageContainerTheme`이 닿지 않습니다. 실제 컴포넌트는 플레이그라운드에서 확인하세요.

</Note>

<a id="동작-노트"></a>
<a id="동작-스펙-behavior"></a>

## 여백 계산

잰 폭을 중단점 전략의 `minSize` · `maxSize`와 비교해 좌우 여백을 정합니다. 계산한 값은 `builder`에 넘기고, Web은 안쪽 `<div>`에도 적용합니다. StageContainer에는 클릭이나 선택 같은 자체 상태가 없습니다.

<Preview demo="stage-container/regions" />

위 미리보기의 단계는 `[128, 176, 224]`, 기본 여백은 좌우 8 · 위아래 8입니다.

| 부모 폭 | 좌우 여백(한쪽) | 내용 폭 |
| --- | --- | --- |
| `minSize`보다 좁음 | 0. 기본 `padding`의 좌우 값도 쓰지 않습니다. | 부모 폭 전체 |
| `minSize` 이상 `maxSize` 이하 | 기본 좌우 값 + (부모 폭 − 단계) ÷ 2. 단계는 전략의 `getMinWidth(부모 폭)`입니다. | 단계 − 기본 좌우 합 |
| `maxSize`보다 넓음 | 기본 좌우 값 + (부모 폭 − `maxSize`) ÷ 2 | `maxSize` − 기본 좌우 합 |

- 위아래 여백은 어느 폭에서나 기본 `padding`의 값입니다.
- 계산한 좌우 여백이 음수면 0이 됩니다.
- 기본 `padding`의 좌우 값은 단계 안쪽에 놓입니다. 그래서 내용 폭은 단계보다 좌우 합만큼 좁습니다. 합이 단계 이상이면 내용 폭이 남지 않습니다([알려진 제약](#알려진-제약)).

### 기본값을 쓸 때

단계 `[576, 768, 992, 1200, 1400]`과 기본 여백(좌우 72, 위아래 0)을 쓰면 아래와 같습니다. 밀도가 `standard`이고 크기 배율이 1일 때의 값입니다.

| 부모 폭 | 맞추는 단계 | 좌우 여백(한쪽) | 내용 폭 |
| --- | --- | --- | --- |
| 576 미만 | 없음 | 0 | 부모 폭 |
| 576 이상 768 미만 | 576 | 72 + (폭 − 576) ÷ 2 | 432 |
| 768 이상 992 미만 | 768 | 72 + (폭 − 768) ÷ 2 | 624 |
| 992 이상 1200 미만 | 992 | 72 + (폭 − 992) ÷ 2 | 848 |
| 1200 이상 1400 미만 | 1200 | 72 + (폭 − 1200) ÷ 2 | 1056 |
| 1400 이상 | 1400 | 72 + (폭 − 1400) ÷ 2 | 1256 |

예를 들어 부모 폭이 1000이면 좌우 여백은 각각 76, 내용 폭은 848입니다. 576을 경계로 값이 크게 바뀝니다. 부모 폭이 575면 내용 폭도 575이고, 576이면 432입니다.

## 중단점 전략

`breakpoint`는 잰 폭을 어느 단계에 맞출지 정합니다. 킷에는 전략이 두 가지 있습니다.

| 만드는 법 | 맞추는 단계 | `minSize` · `maxSize` |
| --- | --- | --- |
| `CoreStagedStageBreakpoint.defaultBreakpoints()` | 기본값. Bootstrap의 컨테이너 단계 `[576, 768, 992, 1200, 1400]` | 576 · 1400 |
| `CoreStagedStageBreakpoint([...])` | 직접 적은 목록에서 부모 폭 이하인 가장 큰 값 | 목록의 첫 값 · 마지막 값 |
| `CoreConstantStageBreakpoint(간격)` | 부모 폭 이하인 간격의 가장 큰 배수 | 0 · `double.infinity`. `minSize:` · `maxSize:`로 바꿉니다. |

```dart
// 직접 정한 단계 — 목록을 받는 생성자에는 const 를 붙일 수 없습니다.
final stages = CoreStagedStageBreakpoint([640, 960, 1200]);

// 256 의 배수 — 256 보다 좁으면 좌우 여백 없이 전체 폭을 씁니다.
const grid = CoreConstantStageBreakpoint(CoreSpace.space256, minSize: CoreSpace.space256);
```

- 직접 적는 목록은 값이 둘 이상이어야 하고, 작은 값부터 적습니다. 개수는 `assert`로 확인하지만 순서는 확인하지 않습니다.
- `CoreStagedStageBreakpoint([...])`는 `const`로 부를 수 없습니다. 개수를 확인하는 `assert`가 목록의 `length`를 읽는데, Dart의 상수 표현식에서는 `length`를 문자열에서만 읽을 수 있어 분석 오류가 납니다. 이 값을 담는 style이나 테마에도 `const`를 붙이지 않습니다. 기본 단계는 `const CoreStagedStageBreakpoint.defaultBreakpoints()`로 쓸 수 있습니다.
- `CoreConstantStageBreakpoint`의 `minSize`를 비우면, 간격보다 좁은 부모에서 내용 폭이 0이 됩니다. `minSize`에 간격 이상의 값을 주면 그보다 좁은 부모에서는 좌우 여백이 0이 됩니다.
- 규칙을 직접 만들려면 `CoreStageBreakpoint`를 구현해 `minSize`, `maxSize`, `getMinWidth`, `getMaxWidth`를 정합니다. 여백 계산은 앞의 셋을 씁니다. `getMaxWidth`는 Flutter만 부릅니다. 잰 폭이 `minSize` 이상 `maxSize` 이하일 때 릴리스 빌드에서도 부르고, 받은 값은 `getMinWidth`의 결과가 그 값을 넘지 않는지 확인하는 `assert`에만 씁니다. 그래서 이 메서드도 오류 없이 값을 돌려줘야 합니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

- 랜딩 페이지, 문서, 블로그 글처럼 큰 화면에서도 본문을 고정 폭으로 가운데에 둘 때
- 단계마다 폭이 바뀌는 반응형 그리드의 바깥 틀이 필요할 때
- Flutter와 Web에 같은 여백 규칙을 적용할 때
- 계산한 여백 값을 자식을 구성하는 데 써야 할 때

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 계산한 여백 값은 필요 없고 최대 폭만 제한할 때. 화면 단계마다 최대 폭만 바꾸는 것도 `responsiveMaxWidth`로 됩니다. | [ResponsiveContainer](/components/responsive-container) |
| 폭에 따라 열 수를 바꿀 때 | [ResponsiveGrid](/components/responsive-grid) |
| 사용자가 끌어서 패널 크기를 나눌 때 | [Resizable](/components/resizable) |

<a id="do"></a>
<a id="dont"></a>

### 받은 여백 쓰기

<Cards columns="2">
<Card tone="do" eyebrow="이렇게 하세요">

`builder`가 받은 `padding`을 그대로 씁니다. 단계에 맞추고 남는 폭을 나누는 계산이 끝난 값입니다. 아래는 Flutter 코드입니다. Web은 안쪽 `<div>`에 이미 적용하므로 `builder`에서 같은 여백을 한 번 더 적용하지 않습니다.

```dart
StageContainer(
  builder: (context, padding) {
    return Padding(
      padding: padding.toValue(),
      child: PageContent(),
    );
  },
)
```

</Card>
<Card tone="dont" eyebrow="이렇게 하지 마세요">

`builder` 안에 폭을 다시 판정하는 코드를 더하지 않습니다. Web에서도 같습니다(아래는 Flutter 코드입니다). `padding`은 `breakpoint`의 단계(기본은 Bootstrap의 단계)에 맞춰 이미 계산한 값이라, 다른 기준을 얹으면 두 기준이 어긋나 내용 폭이 한 번 더 좁아지거나 넓어집니다.

```dart
StageContainer(
  builder: (context, padding) {
    final width = MediaQuery.sizeOf(context as BuildContext).width;
    final extra = width > 1200 ? CoreSpace.space32 : CoreSpace.space0;
    return Padding(
      padding: padding.toValue() + EdgeInsets.symmetric(horizontal: extra),
      child: PageContent(),
    );
  },
)
```

</Card>
</Cards>

## 배치

### 폭이 정해진 자리

StageContainer는 부모가 주는 폭으로 계산합니다.

- Flutter에서는 `Row`의 직계 자식이나 가로 스크롤 안처럼 최대 폭이 없는 자리에 그대로 두지 않습니다. 기본 전략은 좌우 여백이 무한대로 계산되어, 적용하면 레이아웃 오류가 납니다. `maxSize`를 정하지 않은 `CoreConstantStageBreakpoint`는 `UnsupportedError`를 던집니다. `Expanded`나 폭을 정한 부모로 감쌉니다.
- Flutter 구현은 `LayoutBuilder`를 쓰므로 `IntrinsicWidth` · `IntrinsicHeight`처럼 자식의 크기를 미리 묻는 위젯 안에는 둘 수 없습니다.
- Web은 바깥 `<div>`의 폭을 잽니다. 폭이 내용에 따라 정해지는 부모가 아니라, 폭이 정해진 부모에 둡니다.

```dart
// Flutter — Row 안에서는 Expanded 로 폭을 정합니다.
Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    SizedBox(width: CoreSpace.space200, child: sideMenu),
    Expanded(
      child: StageContainer(
        builder: (context, padding) => Padding(
          padding: padding.toValue(),
          child: content,
        ),
      ),
    ),
  ],
)
```

### 내용이 폭을 채우게 하기

Flutter의 StageContainer는 `builder`가 돌려준 위젯을 늘리지 않습니다. 부모가 폭을 강제하지 않는 자리(기본 정렬인 `Column` 등)에서는 내용이 자기 크기만큼만 차지하고, 부모의 정렬에 따라 놓입니다. 계산한 폭을 모두 쓰려면 내용을 `SizedBox(width: double.infinity, child: content)`로 감쌉니다. Web의 StageContainer는 두 `<div>`가 모두 부모 폭을 채웁니다(`w-full`).

### 높이

StageContainer에는 높이를 정하는 설정이 없습니다. 부모가 높이를 강제하지 않으면 내용의 높이를 따릅니다. 위아래 여백은 Flutter에서는 `padding`을 적용해야 생기고, Web에서는 안쪽 `<div>`에 이미 적용돼 있습니다.

<a id="theming"></a>
<a id="스타일-시스템-style-system"></a>
<a id="테마-커스터마이징-theme-customization"></a>

## 테마와 스타일

정할 값은 `breakpoint`와 `padding` 둘입니다. 두 값은 `CoreStageContainerStyle`에 담아 `stageContainerStyle`로 넘기거나, `CoreComponentTheme.stageContainer`로 앱 전체에 정합니다. `padding`은 두 플랫폼에서 같은 `CoreEdgeInsets` 타입으로 저장하므로 같은 값으로 비교됩니다.

### 값이 정해지는 순서

뒤로 갈수록 우선합니다. 필드마다 따로 정해지며, `padding`은 네 변이 한 번에 바뀝니다.

```text
CoreStageContainerStyle.defaultBreakpoint · defaultPadding   // 디자인 시스템 기본값
  → CoreComponentTheme.stageContainer.style                  // 앱 전체
  → stageContainerStyle                                      // StageContainer 하나
  → breakpoint · padding                                     // 생성자 파라미터
```

<Split>

<Code language="dart" title="StageContainer 하나만 바꾸기 (Flutter)">
StageContainer(
  stageContainerStyle: const CoreStageContainerStyle(
    breakpoint: CoreConstantStageBreakpoint(
      CoreSpace.space256,
      minSize: CoreSpace.space256,
    ),
    padding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space32),
  ),
  builder: (context, padding) {
    return Padding(
      padding: padding.toValue(),
      child: PageContent(),
    );
  },
)
</Code>

<Code language="dart" title="앱 전체 기본값 바꾸기">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: const CoreComponentTheme(
    stageContainer: CoreStageContainerTheme(
      style: CoreStageContainerStyle(
        breakpoint: CoreConstantStageBreakpoint(
          CoreSpace.space200,
          minSize: CoreSpace.space200,
        ),
        padding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space16),
      ),
    ),
  ),
)
</Code>

</Split>

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

이미 만든 StageContainer에 `withStyle`로 스타일을 덧붙일 수 있습니다. 생성자의 `stageContainerStyle`에 값을 넘긴 것과 같게 동작하고, 겹치는 필드는 `withStyle`에 넘긴 값이 이깁니다. 생성자에 `breakpoint`나 `padding`을 직접 넘겼다면 그 값이 우선하므로, `withStyle`의 같은 필드는 적용되지 않습니다. 아래 예제는 간격 256의 전략과 좌우 32 여백으로 바꿉니다.

<Preview component="stage-container" example="chain" />

<Note>

웹 문서의 이 미리보기는 서버에서 그린 정지 화면이라, 폭을 재기 전의 값인 `왼쪽: 32, 오른쪽: 32`를 보여 줍니다. 이 예제는 `minSize`를 정하지 않았으므로, 그대로 복사해 256보다 좁은 부모에 두면 폭을 잰 뒤 내용 폭이 0이 됩니다([알려진 제약](#알려진-제약)).

</Note>

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class StageContainerChainExample extends StatelessWidget {
  const StageContainerChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StageContainer(
      builder: (context, padding) {
        return Padding(
          padding: padding.toValue(),
          child: Container(
            height: CoreSpace.space80,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer.toValue(),
              borderRadius: BorderRadius.circular(CoreRadius.radius16),
              border: Border.all(color: theme.colorScheme.outline.toValue()),
            ),
            child: Text(
              '왼쪽: ${padding.left.toStringAsFixed(0)}, '
              '오른쪽: ${padding.right.toStringAsFixed(0)}',
              style: theme.typography.bodyMedium
                  .toValue(theme: theme)
                  .copyWith(
                    color: theme.colorScheme.onSurface.toValue(),
                  ),
            ),
          ),
        );
      },
    ).withStyle(
      const CoreStageContainerStyle(
        breakpoint: CoreConstantStageBreakpoint(CoreSpace.space256),
        padding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space32),
      ),
    );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class StageContainerChainExample extends StatelessComponent {
  const StageContainerChainExample({super.key});

  @override
  Component build(BuildContext context) {
    final cs = context.theme.colorScheme;
    final boxClasses =
        'h-${CoreSpace.scale.space80} '
        'flex items-center justify-center '
        'bg-${cs.surfaceContainer} border border-${cs.outline} '
        'rounded-${CoreRadius.scale.radius16} '
        'text-${CoreTextStyles.bodyMedium.name} text-${cs.onSurface}';
    return StageContainer(
      builder: (context, padding) {
        return div(
          [
            Text(
              '왼쪽: ${padding.left.toStringAsFixed(0)}, '
              '오른쪽: ${padding.right.toStringAsFixed(0)}',
            ),
          ],
          classes: boxClasses,
        );
      },
    ).withStyle(
      const CoreStageContainerStyle(
        breakpoint: CoreConstantStageBreakpoint(CoreSpace.space256),
        padding: CoreEdgeInsets.symmetric(horizontal: CoreSpace.space32),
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

StageContainer는 여백을 계산하는 레이아웃 컴포넌트입니다. 자기 표면을 그리지 않으며, 접근성 트리에 뜻을 더하지 않습니다. 보조 기술이 읽는 것은 `builder`가 돌려준 내용입니다.

### 역할

| 플랫폼 | 역할 |
| --- | --- |
| Flutter | 없습니다. `LayoutBuilder` 안에 `builder`의 결과를 그릴 뿐 `Semantics`를 더하지 않습니다. |
| Jaspr Web | 없습니다. `<div>` 두 개를 겹쳐 그립니다. 바깥은 폭을 재고, 안쪽은 여백을 적용합니다. 둘 다 `role` · `aria-*` · `tabindex`를 스스로 붙이지 않습니다. 직접 넘긴 `attributes`는 바깥 `<div>`에 붙습니다. |

StageContainer는 랜드마크가 아닙니다. `role="main"`이나 `region`, 제목, 레이블을 붙이지 않습니다. 본문 영역을 랜드마크로 알려야 하면 `builder`가 돌려주는 내용에 그 역할을 직접 붙입니다. Web은 `attributes`로 바깥 `<div>`에 붙일 수도 있습니다.

### 키보드

없음. 두 플랫폼 모두 스스로 처리하는 키가 없습니다. Web의 `onKeyDown` · `onKeyUp`은 직접 넘긴 핸들러를 바깥 `<div>`에 붙이는 자리입니다.

### 스크린 리더

StageContainer 때문에 더 읽히는 것은 없습니다. Flutter는 접근성 노드를 더하지 않고, Web이 더하는 두 `<div>`에는 이름과 역할이 없습니다. 폭이 바뀌어 여백을 다시 계산해도 따로 알리지 않습니다.

### 포커스 관리

없음. 포커스를 받지 않습니다. Flutter에는 `FocusNode`가, Web에는 `tabindex`가 없습니다. 포커스를 옮기거나 가두거나 되돌리지도 않습니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| 공통 | `minSize`를 비운 `CoreConstantStageBreakpoint`는 부모가 간격보다 좁으면 내용 폭이 0이 됩니다. 내용이 화면에서 제대로 보이지 않으므로 `minSize`에 간격 이상의 값을 줍니다. |
| 공통 | 맞춘 단계가 기본 `padding`의 좌우 합 이하여도 내용 폭이 0이 됩니다. 단계는 좌우 합보다 크게 정합니다. |
| 공통 | 잰 폭이 `minSize`보다 좁으면 좌우 여백이 0이라 내용이 부모의 가장자리에 닿습니다. 기본 단계에서는 576 미만이 모두 해당합니다. 좁은 화면에도 여백이 필요하면 내용 안에 두거나, 첫 단계가 더 작은 전략을 씁니다. |
| Jaspr Web | 폭을 재기 전에는 기본 `padding`이 그대로 `builder`와 안쪽 `<div>`에 갑니다. 부모가 `minSize`보다 좁아도 좌우가 0이 아닙니다. 서버에서 그린 화면도 같고, 브라우저에서 컴포넌트가 동작해 폭을 잰 뒤에야 계산한 값으로 바뀝니다. `builder`가 이 값에 따라 구성을 바꾼다면, 폭을 재기 전과 후에 화면이 달라지는 것을 고려합니다. |
| 공통 | 플랫폼의 구조가 다릅니다. Web은 감싸는 `<div>` 두 개를 더하고, Flutter는 `LayoutBuilder`로 그립니다. DOM 깊이에 기대는 CSS 선택자나 테스트 선택자는 이 차이를 감안합니다. |

모션 줄이기 · 고대비처럼 모든 컴포넌트에 공통인 항목은 [전역 접근성 축](/accessibility)에 있습니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

여백 계산식은 두 플랫폼이 같습니다. 폭을 재는 방법, 여백을 적용하는 쪽, 앱 테마가 값에 닿는 방식이 다릅니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 재는 폭 | `LayoutBuilder`가 받은 `constraints.maxWidth`. 부모가 허락하는 최대 폭입니다. | 바깥 `<div>`의 폭. 처음에 한 번 읽고, 그 뒤로는 `ResizeObserver`로 따라갑니다. |
| 첫 화면 | 배치하면서 폭을 읽으므로 처음부터 계산한 여백을 씁니다. | 폭을 재기 전에는 기본 `padding`을 씁니다. |
| 여백 적용 | `builder`에 값을 넘깁니다. 적용은 직접 합니다. | `builder`에 넘기고, 안쪽 `<div>`에도 적용합니다. |
| 감싸는 구조 | `LayoutBuilder` 안의 `builder` 결과 | 폭을 재는 `<div>`와 여백을 적용하는 `<div>` |
| 밀도와 크기 배율 | 기본 `padding`에 앱 밀도와 테마의 크기 배율을 적용해 계산하고, `builder`도 그 결과를 받습니다. 단계에는 적용하지 않습니다. | `builder`는 적은 값 그대로 계산한 여백을 받습니다. 크기 배율은 없고, 밀도는 화면의 CSS 변수에만 닿습니다. |
| 웹 전용 파라미터 | — | `id` · `classes` · `css` · `attributes` · `eventHandlers`와 DOM 이벤트 콜백 |

### Web에서 화면의 여백이 달라지는 경우

Web은 안쪽 `<div>`의 여백을 CSS 길이로 적습니다. 간격 단계와 같은 값은 `--coui-space-*` 변수로, 그 밖의 값은 `rem`으로 적습니다. 그래서 아래 경우에는 화면의 여백이 `builder`가 받은 값과 다르고, 내용 폭도 계산에서 벗어납니다.

- 앱 밀도가 `compact`나 `spacious`일 때, 어떤 변의 값이 간격 단계(예: 24, 88)와 같으면 밀도에 따라 그 변이 옮겨질 수 있습니다. 기본 여백뿐 아니라 폭에 따라 계산한 값도 같습니다. 4 이하는 움직이지 않습니다.
- 브라우저의 기본 글자 크기가 16px이 아닐 때, 여백은 `rem`을 따라 커지거나 작아지지만 폭은 CSS 픽셀로 잽니다.

<a id="props-parameters"></a>

## API

`W`는 `builder`가 돌려주는 타입으로, Flutter에서는 `Widget`, Web에서는 `Component`입니다. 두 플랫폼 모두 `builder`의 타입에 `StageContainerBuilder`라는 별칭이 있습니다. `CoreEdgeInsets`의 값은 논리 px입니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `builder` | `CoreStageContainerBuilder<W>` | 필수 | 계산한 여백을 받아 내용을 만듭니다. 모양은 `W Function(Object context, CoreEdgeInsets padding)`입니다. |
| `breakpoint` | `CoreStageBreakpoint?` | `null` | 중단점 전략. 비우면 `stageContainerStyle`, 테마, 기본값 `CoreStageBreakpoint.defaultBreakpoints` 순으로 찾습니다. |
| `padding` | `CoreEdgeInsets?` | `null` | 기본 여백. 비우면 `stageContainerStyle`, 테마, 기본값 `CoreStageContainerStyle.defaultPadding`(좌우 72, 위아래 0) 순으로 찾습니다. 좌우 값은 잰 폭이 `minSize` 이상일 때 남는 폭의 절반에 더합니다. |
| `stageContainerStyle` | `CoreStageContainerStyle?` | `null` | `breakpoint`와 `padding`을 담습니다. 생성자의 두 파라미터가 우선합니다. |
| `key` | `Key?` | `null` | 위젯(컴포넌트)의 키 |

<Note>

`padding`에 `CoreEdgeInsets.directional`로 만든 값은 쓸 수 없습니다. style이나 테마로 넘겨도 같으며, 두 플랫폼 모두 처음 그릴 때 `ArgumentError`를 던집니다.

</Note>

### builder 인자

- `context` — 선언한 타입은 `Object`이고, 실제로 넘어오는 값은 `BuildContext`입니다. `Theme.of(context)`처럼 `BuildContext`가 필요한 곳에는 `context as BuildContext`로 넘기거나, 바깥 `build`의 context를 씁니다.
- `padding` — 계산을 마친 네 변의 여백(`CoreEdgeInsets`)입니다. Flutter에서는 `padding.toValue()`로 `EdgeInsets`를 만듭니다. Flutter가 넘기는 값에는 밀도와 크기 배율이 이미 반영돼 있으므로 `toValue`에 `geometry`를 다시 넘기지 않습니다.

### Web 전용 파라미터

모두 바깥 `<div>`에 붙습니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `id` | `String?` | `null` | HTML id |
| `classes` | `String?` | `null` | `w-full` 뒤에 덧붙는 클래스 |
| `css` | `Styles?` | `null` | 인라인 스타일 |
| `attributes` | `Map<String, String>?` | `null` | HTML 속성 |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | `null` | 그 밖의 DOM 이벤트 |
| `onClick` · `onMouseEnter` · `onMouseLeave` | `UiMouseEventHandler?` | `null` | 마우스 이벤트 |
| `onKeyDown` · `onKeyUp` | `UiKeyboardEventHandler?` | `null` | 키보드 이벤트 |
| `onInput` · `onChange` | `UiInputEventHandler?` | `null` | 인자는 받지만 지금 코드에서는 불리지 않습니다. `input` · `change` 이벤트는 `eventHandlers`로 받습니다 |

### 그 밖의 멤버

| 이름 | 설명 |
| --- | --- |
| `withStyle(CoreStageContainerStyle patch)` | `stageContainerStyle`에 `patch`를 합친 사본을 돌려줍니다. 겹치는 필드는 `patch`가 이깁니다. |
| `copyWith(...)` | 넘긴 값만 바꾼 사본을 만듭니다. 넘기지 않거나 `null`을 넘긴 값은 그대로입니다. Web은 `id` · `classes` · `css` · `attributes`와 이벤트도 받습니다. |
| `breakpoint` · `padding` | 객체에서 읽으면 생성자에 넘긴 값, 없으면 디자인 시스템 기본값입니다. `stageContainerStyle`이나 테마의 값은 반영하지 않습니다. |

### 테마

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `CoreComponentTheme.stageContainer` | `CoreStageContainerTheme?` | `style: CoreStageContainerStyle?` 하나를 가집니다. |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreStageContainerStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `breakpoint` | `CoreStageBreakpoint?` | Breakpoint strategy override. |
| `padding` | `CoreEdgeInsets?` | Base padding. Left / right are the minimum horizontal insets — the breakpoint redistribution adds to them. |

<!-- STYLE_TABLE:END -->

<Note>

표의 `padding` 설명은 좌우 값을 최소 여백이라고 적지만, 잰 폭이 `breakpoint`의 `minSize`보다 좁으면 좌우 여백은 0이 됩니다.

</Note>

## 관련 컴포넌트

<Cards columns="3">
<Card title="ResponsiveContainer" href="/components/responsive-container" more="ResponsiveContainer 보기">

최대 폭을 제한하고 가운데에 놓습니다.

</Card>
<Card title="ResponsiveGrid" href="/components/responsive-grid" more="ResponsiveGrid 보기">

칸을 나눠 놓고, 폭에 따라 열 수를 줄일 수 있는 그리드입니다.

</Card>
<Card title="Resizable" href="/components/resizable" more="Resizable 보기">

사용자가 끌어서 패널의 크기를 나눕니다.

</Card>
</Cards>

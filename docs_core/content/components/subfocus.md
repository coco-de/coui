---
title: SubfocusScope
description: 자식 Subfocus 항목 간 방향키 포커스 이동을 관리하는 스코프 (인프라)
category: infra
platforms: [flutter, web]
related: [clickable, focus-outline]
tags: [infra, focus, keyboard, a11y, traversal]
template: v2
source: infra/subfocus
---

# SubfocusScope

<a id="live-preview"></a>

## 플레이그라운드

`orientation`을 바꾸고 **둘째 항목 enabled: false**를 켜 보세요. 항목을 하나 누른 다음 방향키를 누르면 포커스 링이 옮겨 갑니다. 항목을 누른 것만으로는 링이 나타나지 않습니다.

<Playground component="subfocus" />

`SubfocusScope`는 안에 놓은 `Subfocus` 항목 사이를 **방향키**로 옮겨 다니게 하는 인프라 컴포넌트입니다. `orientation`이 이동에 쓰는 방향키를 정하고, 각 `Subfocus`는 `child`를 이동 대상으로 감싸 키보드로 옮겨 왔을 때 둘레에 링을 그립니다. 선택 값이나 실행 콜백은 갖지 않으므로, 방향키로 옮겨 간 항목을 실행하는 일은 [따로 연결해야 합니다](#항목-실행은-따로-연결합니다).

<Note>

`SubfocusScope`는 항목을 배치하지 않습니다. 플레이그라운드는 `orientation`에 맞춰 항목을 세로 · 가로 · 2×2 격자로 놓고, 격자의 열이 맞도록 항목의 폭을 같게 정합니다. `Subfocus`는 비활성 항목의 겉모습을 바꾸지 않아, `enabled: false`를 준 둘째 항목은 글자를 `제외`로 바꿔 알아보게 했습니다. 처음 고르는 항목과 방향키를 가져가는 범위는 두 칸이 다릅니다([플랫폼 차이](#플랫폼-차이)).

</Note>

## 구조

<Anatomy demo="subfocus/anatomy">
<AnatomyItem part="container" name="Scope">

`SubfocusScope`입니다. 항목을 담고 방향키를 받는 바깥 영역입니다. 배경 · 테두리 · 간격을 그리지 않으며, 항목을 어떻게 놓을지는 `child`의 레이아웃이 정합니다.

</AnatomyItem>
<AnatomyItem select="[role=option]" side="left" name="Subfocus">

항목 하나입니다. `child`를 감싸고, 키보드로 옮겨 왔을 때 둘레에 포커스 링(`FocusOutline`)을 그립니다.

</AnatomyItem>
<AnatomyItem select="[role=option] > div > div" side="right" name="child">

항목의 내용입니다. 그림에서는 테두리 `Card`입니다.

</AnatomyItem>
</Anatomy>

<a id="동작-스펙-behavior"></a>

## 방향키 이동

`orientation`(`CoreSubfocusOrientation`)이 이동에 쓰는 방향키를 정합니다. 배치를 바꾸는 값이 아니므로, 항목을 놓는 방향은 `child`에서 맞춥니다.

| `orientation` | 이동에 쓰는 키 |
| --- | --- |
| `vertical` (기본값) | `↑` `↓` |
| `horizontal` | `←` `→` |
| `both` | `↑` `↓` `←` `→` |

### 다음 항목을 고르는 규칙

두 플랫폼이 같은 규칙을 씁니다.

- 각 항목의 **왼쪽 위 모서리** 위치를 비교합니다.
- **누른 방향의 축 하나만** 봅니다. `↑` `↓`는 세로 위치, `←` `→`는 가로 위치입니다. 다른 축으로 얼마나 떨어져 있는지는 보지 않습니다.
- 그 방향으로 현재 항목보다 더 나아간 활성 항목 가운데, 그 축의 차이가 가장 작은 항목으로 옮깁니다. `enabled: false`인 항목은 건너뜁니다.
- 차이가 같으면 Flutter는 스코프에 먼저 등록된 항목을, Web은 문서 순서가 앞선 항목을 고릅니다. Flutter에서 `enabled`를 껐다가 다시 켠 항목은 등록 순서가 맨 뒤가 됩니다.
- 그 방향에 후보가 없으면 그대로 멈춥니다. 끝에서 처음으로 돌아가지 않습니다.
- 키보드로 옮겨 간 항목은 화면 안으로 스크롤됩니다. Flutter는 `Scrollable.ensureVisible`을 부르고, Web은 브라우저가 초점을 옮길 때 하는 스크롤을 씁니다.

그래서 격자에서는 바로 옆이나 바로 아래가 아닌 항목으로 갈 수 있습니다. 아래 2×2 격자의 B에서 `↓`를 누르면 바로 아래의 D가 아니라 C로 갑니다. C와 D는 세로 차이가 같아, 먼저 놓인 C를 고릅니다. 같은 이유로 C에서 `→`를 누르면 D가 아니라 B로 갑니다.

<Preview demo="subfocus/grid-move" />

<Note>

두 격자는 이동 결과를 보이려고 `FocusOutline`으로 링을 그린 그림입니다. 직접 눌러 보려면 [플레이그라운드](#플레이그라운드)에서 `orientation`을 `both`로 바꾸세요.

</Note>

### 처음 고르는 항목

현재 항목이 없을 때 허용한 방향키를 누르면, 누른 방향과 상관없이 항목 하나를 먼저 고릅니다. 고르는 법이 플랫폼마다 다릅니다.

| 플랫폼 | 현재 항목 | 현재 항목이 없을 때 고르는 항목 |
| --- | --- | --- |
| Flutter | 스코프가 기억합니다. 항목을 누르거나 방향키로 옮기거나 `autofocus`로 정해집니다 | 지금까지 가장 여러 번 현재 항목이 된 활성 항목. 그런 항목이 없으면 화면의 왼쪽 위 원점에 가장 가까운 항목(오른쪽에서 왼쪽 배치는 [알려진 제약](#알려진-제약)) |
| Jaspr Web | DOM 초점을 가진 활성 항목 요소입니다 | 문서 순서의 첫 활성 항목 |

Web에서는 초점이 스코프 자체에 있거나 항목 안쪽의 다른 요소(`Button` 등)에 있어도 현재 항목이 없는 것으로 봅니다.

### autofocus를 켰을 때

`autofocus: true`는 두 플랫폼에서 하는 일이 다릅니다.

| 플랫폼 | 하는 일 | 세로 목록 A · B · C에서 처음 `↓`를 누르면 |
| --- | --- | --- |
| Flutter | 스코프가 초점을 요청하고, 가장 먼저 등록된 활성 항목을 현재 항목으로 정합니다. 이때 링은 나타나지 않습니다 | B로 옮기고 링을 켭니다 |
| Jaspr Web | 스코프의 바깥 요소에 HTML `autofocus` 속성을 붙입니다. 항목은 고르지 않습니다 | A로 옮깁니다 |

## 상태

| 상태 | 언제 | 보이는 것과 동작 |
| --- | --- | --- |
| 쉬는 항목 | 기본 | `child`만 보입니다 |
| 눌러서 고른 항목 | 활성 항목을 눌렀을 때 | 링은 나타나지 않습니다. 다음 방향키는 이 항목에서 시작합니다 |
| 키보드로 온 항목 | Flutter는 방향키로 옮겨 왔을 때(`autofocus`를 켠 예외는 [알려진 제약](#알려진-제약)). Web은 항목이 키보드 초점(`:focus-visible`)을 가질 때(`Tab`으로 온 경우 포함) | 항목 둘레에 포커스 링이 나타납니다. 링이 두르는 상자는 [플랫폼마다 다릅니다](#플랫폼-차이) |
| `enabled: false` | 항목을 비활성으로 줄 때 | `child`가 흐려지지 않고 그대로 보입니다. 방향키 이동에서 빠지고 링이 켜지지 않습니다 |

<Preview demo="subfocus/states" />

<Note>

가운데 링은 `FocusOutline`으로 그린 그림입니다. 링의 기본 모서리 반경은 `radius4`라 `Card`의 모서리보다 덜 둥급니다([테마와 스타일](#테마와-스타일)에서 맞춥니다).

</Note>

`enabled: false`는 방향키 이동에서 항목을 빼는 값입니다. `child`를 비활성으로 만들지 않으므로 안쪽의 `Button` 같은 컨트롤은 그대로 동작합니다. Web의 `Subfocus`에 준 `onClick`도 그대로 불립니다. 비활성 항목은 Flutter에서 마우스 커서가 기본 모양이 되고(활성 항목은 클릭 커서), Web에서는 `aria-disabled="true"`와 `tabindex="-1"`을 받습니다.

<a id="사용법"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

`SubfocusScope`는 카드 목록이나 직접 만든 항목 모음처럼, 임의의 항목들 사이에서 **놓인 위치를 따라 포커스를 옮기는 일**만 필요할 때 씁니다.

### 기본 사용

`SubfocusScope` 안에 `Subfocus`를 놓고 항목마다 다른 `focusId`를 줍니다.

<Tabs groupId="platform">
<TabItem label="Flutter" value="flutter">

```dart
SubfocusScope(
  child: Column(
    children: [
      Subfocus(focusId: 'a', child: Card(child: Text('항목 A').bodyMedium)),
      Subfocus(focusId: 'b', child: Card(child: Text('항목 B').bodyMedium)),
      Subfocus(focusId: 'c', child: Card(child: Text('항목 C').bodyMedium)),
    ],
  ),
)
```

</TabItem>
<TabItem label="Web" value="web">

```dart
SubfocusScope(
  child: div([
    Subfocus(focusId: 'a', child: Card(child: Text('항목 A').bodyMedium)),
    Subfocus(focusId: 'b', child: Card(child: Text('항목 B').bodyMedium)),
    Subfocus(focusId: 'c', child: Card(child: Text('항목 C').bodyMedium)),
  ]),
)
```

</TabItem>
</Tabs>

Web의 `Card`는 기본이 내용 폭이라, 이 코드처럼 놓으면 링이 카드보다 넓게 보일 수 있습니다([플랫폼 차이](#플랫폼-차이)).

### 다른 컴포넌트가 더 맞는 경우

`Subfocus`는 선택 상태나 연결된 패널을 만들지 않습니다.

| 이런 경우에는 | 대신 쓸 컴포넌트 |
| --- | --- |
| 하나의 값을 골라야 할 때 | [RadioGroup](/components/radio-group) |
| 패널 전환이 목적일 때 | [Tabs](/components/tabs) |
| 누르면 실행되는 영역을 직접 만들 때 | [Clickable](/components/clickable) |
| 이동 없이 포커스 링만 직접 켜고 끌 때 | [FocusOutline](/components/focus-outline) |

<a id="do"></a>

### 항목 실행은 따로 연결합니다

`SubfocusScope`와 `Subfocus`는 `Enter` · `Space`를 처리하지 않습니다. 방향키로 옮겨 가도 실제 초점은 `child`로 가지 않습니다. Web은 항목 요소로 초점이 가고, Flutter는 초점을 옮기지 않습니다(항목을 눌렀다면 초점은 스코프에 있습니다). 그래서 방향키로 옮겨 간 다음 `Enter`를 눌러도 **그 항목 안의 `Button`은 실행되지 않습니다.**

- **Web**: `Subfocus`의 `onClick`과 `onKeyDown`에서 직접 실행합니다. `child`에는 따로 초점을 받는 컨트롤을 넣지 않습니다.
- **Flutter**: `Subfocus`에는 링이 지금 어느 항목에 있는지 알려 주는 콜백이나 공개된 값이 없습니다. 키보드로 실행해야 하는 항목은 `SubfocusScope`에 의존하지 말고, 스스로 초점을 받아 `Enter` · `Space`로 실행되는 `Button` 같은 컨트롤로 놓으세요.

<Split>

<Code language="dart" title="이렇게 하세요 — Web">
// 항목이 클릭과 키를 직접 받습니다.
Subfocus(
  focusId: 'save',
  onClick: (_) => save(),
  onKeyDown: (event) {
    if (event.key == 'Enter' || event.key == ' ') {
      event.preventDefault();
      save();
    }
  },
  child: Card(child: Text('저장')),
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 방향키로 이 항목에 와서 Enter를 눌러도
// 안쪽 Button은 실행되지 않습니다.
Subfocus(
  focusId: 'save',
  child: Button(
    onPressed: save,
    child: Text('저장'),
  ),
)
</Code>

</Split>

항목 안에 `Button`을 두면 실행과 이동이 어긋납니다.

- Flutter에서 `Tab`으로 `Button`에 초점을 준 뒤 방향키를 누르면 링만 움직이고 초점은 그 `Button`에 남습니다. 이때 `Enter`는 링이 있는 항목이 아니라 **초점이 있는 `Button`**을 실행합니다.
- Web에서 안쪽 `Button`에 초점이 있을 때 허용한 방향키를 누르면, 다음 항목이 아니라 첫 활성 항목으로 초점이 옮겨 갑니다. `Button`은 항목과 별개로 `Tab`이 한 번 더 멈추는 자리가 됩니다.

<a id="dont"></a>

### 비활성은 직접 표시합니다

`enabled: false`가 두 플랫폼에서 똑같이 비활성으로 안내될 거라고 가정하지 마세요.

```dart
// Flutter에서는 이 항목이 비활성이라는 정보가 보조 기술에 전달되지 않습니다.
Subfocus(
  focusId: 'archived-item',
  enabled: false,
  child: Card(child: Text('보관됨').bodyMedium),
)
```

Web은 `aria-disabled="true"`를 붙이지만, Flutter의 `Subfocus`는 비활성 상태를 접근성 트리에 올리지 않습니다. 겉모습은 두 플랫폼 모두 바뀌지 않습니다. 비활성이라는 뜻을 전하려면 `child`에 표시와 설명을 직접 넣으세요.

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

`Subfocus`의 스타일 값은 링의 모서리 반경(`subfocusStyle.focusRingRadius`) 하나이고, 기본값은 `radius4`(4px)입니다. 링은 항목 바깥에 간격을 두고 그려지므로, 이 값에는 **`child`의 모서리 반경**을 줍니다. 링의 바깥 모서리는 `child`에서 떨어진 만큼 더 둥글게 그려집니다.

<Preview demo="subfocus/ring-radius" />

<Note>

두 링은 `FocusOutline`으로 그린 그림입니다.

</Note>

<Split>

<Code language="dart" title="항목 하나 바꾸기">
Subfocus(
  focusId: 'save',
  subfocusStyle: CoreSubfocusStyle(
    focusRingRadius: CoreBorderRadius.all(
      CoreRadius.radius16,
    ),
  ),
  child: Card(child: Text('저장')),
)
</Code>

<Code language="dart" title="Flutter — 앱 전체 기본값">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: CoreComponentTheme(
    subfocusScope: CoreSubfocusScopeTheme(
      style: CoreSubfocusStyle(
        focusRingRadius: CoreBorderRadius.all(
          CoreRadius.radius8,
        ),
      ),
    ),
  ),
)
</Code>

</Split>

테마(`CoreSubfocusScopeTheme`)로 준 반경은 Flutter의 링에 적용됩니다. **Web의 보이는 링에는 적용되지 않으므로**, Web에서 링 모서리를 바꾸려면 항목마다 `subfocusStyle`을 줍니다.

### 링의 색과 두께

링의 색과 두께는 `subfocusStyle`에 없습니다. 링을 그리는 `FocusOutline`의 테마(`CoreComponentTheme.focusOutline`의 `CoreFocusOutlineTheme`)에서 바꾸며, 이 테마는 `FocusOutline`을 쓰는 다른 컴포넌트의 링에도 닿습니다. 이 테마에 준 `borderRadius`는 `Subfocus`의 링에는 쓰이지 않습니다.

### 값이 정해지는 순서

뒤로 갈수록 우선합니다.

```text
Flutter — 링의 모서리 반경
  CoreSubfocusStyle.defaultFocusRingRadius (radius4)
    → CoreSubfocusScopeTheme.style   // 앱 전체
    → subfocusStyle                  // 항목 하나

Jaspr Web — 보이는 링의 모서리 반경
  CoreSubfocusStyle.defaultFocusRingRadius (radius4)
    → subfocusStyle                  // 항목 하나
```

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

이미 만든 `Subfocus` 인스턴스에 스타일을 빠르게 덧붙이고 싶다면 `withStyle` 체인을 쓸 수 있습니다. 생성자의 `subfocusStyle`에 주는 것과 같게 동작하지만, 이미 구성한 위젯 위에서 바로 이어 쓸 수 있습니다. 여러 번 이으면 겹치는 값은 뒤의 것이 이깁니다.

<Preview component="subfocus" example="chain" />

<Note>

항목 A의 링 모서리만 `radius16`으로 바꾼 예제입니다. 문서 사이트의 이 미리보기는 정지 화면이라 방향키에 반응하지 않고 링도 보이지 않습니다.

</Note>

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class SubfocusChainExample extends StatelessWidget {
  const SubfocusChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SubfocusScope(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          Subfocus(
            focusId: 'a',
            child: Card(child: Text('항목 A (↑↓ 키로 이동)').bodyMedium),
          ).withStyle(
            const CoreSubfocusStyle(
              focusRingRadius: CoreBorderRadius.all(CoreRadius.radius16),
            ),
          ),
          Subfocus(
            focusId: 'b',
            child: Card(child: Text('항목 B').bodyMedium),
          ),
          Subfocus(
            focusId: 'c',
            child: Card(child: Text('항목 C').bodyMedium),
          ),
        ],
      ),
    );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class SubfocusChainExample extends StatelessComponent {
  const SubfocusChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return SubfocusScope(
      child: div(
        classes: 'flex flex-col items-center gap-${CoreSpace.scale.space8}',
        [
          Subfocus(
            focusId: 'a',
            child: Card(child: Text('항목 A (↑↓ 키로 이동)').bodyMedium),
          ).withStyle(
            const CoreSubfocusStyle(
              focusRingRadius: CoreBorderRadius.all(CoreRadius.radius16),
            ),
          ),
          Subfocus(
            focusId: 'b',
            child: Card(child: Text('항목 B').bodyMedium),
          ),
          Subfocus(
            focusId: 'c',
            child: Card(child: Text('항목 C').bodyMedium),
          ),
        ],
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

두 플랫폼의 접근성은 **같지 않습니다.** Web은 방향키로 실제 DOM 초점을 옮기고 역할을 붙이지만, Flutter는 초점을 옮기지 않고 링만 옮깁니다.

### 역할

| 플랫폼 | `SubfocusScope` | `Subfocus` |
| --- | --- | --- |
| Jaspr Web | `role="group"` | `role="option"`. `enabled: false`면 `aria-disabled="true"`가 붙습니다 |
| Flutter | `Semantics(container: true)`로 묶음 경계만 만들고 역할과 이름은 없습니다. 안쪽의 `FocusableActionDetector` 때문에 초점을 받을 수 있는 노드로 알려집니다 | `Semantics` 위젯을 두지 않아 역할 · 선택 · 비활성 상태가 없습니다. 누름을 받는 `GestureDetector`가 접근성 트리에 탭 동작을 올립니다 |

즉 Web 항목만 역할을 가지며, Flutter 항목은 역할도 상태도 알리지 않습니다.

### 키보드

방향키 네 개만 처리합니다. 어느 키로 이동하는지는 `orientation`이 정합니다.

| 키 | 동작 |
| --- | --- |
| `↑` · `↓` | `vertical` · `both`에서 위 · 아래의 항목으로 이동 |
| `←` · `→` | `horizontal` · `both`에서 왼쪽 · 오른쪽의 항목으로 이동 |
| `Tab` · `Shift+Tab` | Web은 스코프와 각 활성 항목에 차례로 멈춥니다. Flutter는 항목이 아니라 스코프에 멈춥니다(항목 안의 초점 가능한 컨트롤은 따로 멈춥니다) |

이동할 항목은 두 플랫폼이 [같은 규칙](#다음-항목을-고르는-규칙)으로 고릅니다. `Enter` · `Space` · `Home` · `End` · 타입어헤드는 처리하지 않습니다. 항목을 실행하는 방법은 [항목 실행은 따로 연결합니다](#항목-실행은-따로-연결합니다)를 보세요.

#### 방향키를 가져가는 범위

| 플랫폼 | 범위 |
| --- | --- |
| Jaspr Web | 스코프 안에서 올라온 방향키 가운데 **허용한 축**만 처리합니다. 처리한 키에는 `preventDefault()`를 불러, 옮길 항목이 없어도 페이지가 스크롤되지 않습니다. 다른 축의 방향키는 그대로 두어 브라우저의 기본 동작이 일어납니다. `Alt` · `Ctrl` · `Meta` · `Shift`를 함께 눌렀는지는 가리지 않습니다 |
| Flutter | 초점이 스코프나 그 안에 있고 안쪽 위젯이 먼저 처리하지 않으면, 보조 키 없이 누른 **네 방향키를 모두** 가져갑니다. 허용하지 않은 축이거나 옮길 항목이 없어도 바깥의 단축키나 스크롤로 넘어가지 않습니다 |

### 스크린 리더

- **Web**: 스코프에는 그룹, 각 항목에는 옵션 역할이 있고, 비활성 항목은 `aria-disabled`로 비활성 상태까지 전달합니다. `aria-activedescendant` · `aria-selected` · 접근 가능한 이름은 붙이지 않아, 항목은 자식 콘텐츠로 읽힙니다. 방향키로 이동하면 DOM 초점이 그 항목으로 옮겨 갑니다.
- **Flutter**: 스코프는 역할도 레이블도 없는 묶음이고, 항목의 콘텐츠는 평범한 콘텐츠로 읽힙니다. 옵션 · 선택 · 비활성 상태를 알리지 않으므로 **비활성 항목이 비활성으로 안내되지 않습니다.** 비활성 항목에도 탭 동작은 남으며, 실행해도 현재 항목은 바뀌지 않습니다. 방향키로 링이 옮겨 가도 초점은 따라가지 않고, 링이 어느 항목에 있는지 알리는 정보는 없습니다.

#### 이름 붙이기

스코프와 항목에는 이름을 받는 전용 파라미터가 없습니다. 항목 모음이 무엇인지 알려야 하면 직접 이름을 붙입니다.

<Tabs groupId="platform">
<TabItem label="Flutter" value="flutter">

```dart
Semantics(
  container: true,
  label: '빠른 작업',
  child: SubfocusScope(child: actionList),
)
```

</TabItem>
<TabItem label="Web" value="web">

```dart
SubfocusScope(
  attributes: const {'aria-label': '빠른 작업'},
  child: actionList,
)
```

</TabItem>
</Tabs>

### 포커스 관리

두 플랫폼 모두 초점을 받지만 **방식이 다릅니다.**

- **Flutter**: 실제 프레임워크 초점은 스코프 하나가 받습니다. 스코프가 `FocusableActionDetector` 안의 `FocusNode`를 갖고(`autofocus` 지원), 항목은 `FocusNode`를 갖지 않습니다. 항목을 누르면 초점은 스코프로 갑니다.
- **Web**: 스코프가 `tabindex="0"`이고(`autofocus`를 켜면 같은 이름의 속성도 붙습니다), **각 항목도 따로** `tabindex`를 갖습니다. 활성 항목은 `"0"`, 비활성 항목은 `"-1"`입니다. 방향키 이동은 실제 DOM 초점을 항목으로 옮깁니다.

포커스 링은 두 플랫폼 모두 `FocusOutline`으로 그리며, **눌렀을 때는 일부러 띄우지 않습니다.** Flutter는 방향키로 옮길 때 링을 켜고 누르면 끕니다. Web은 항목 요소가 `:focus-visible`일 때 켜므로 `Tab`으로 항목에 와도 링이 보이고, 초점이 항목 요소를 벗어나면(안쪽의 컨트롤로 가는 경우 포함) 꺼집니다. Web은 항목 요소의 브라우저 기본 외곽선을 끄고 이 링으로 대신합니다. 스코프 요소의 기본 외곽선도 끄지만, 스코프에는 대신 그리는 링이 없습니다.

초점 트랩은 두 플랫폼 모두 없고, 스코프에 들어오기 전의 위치로 초점을 되돌리는 처리도 없습니다.

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| 공통 | 방향키로 옮겨 간 항목은 `Enter` · `Space`로 실행되지 않습니다. Web은 [`onKeyDown`으로 직접 연결](#항목-실행은-따로-연결합니다)할 수 있고, Flutter에는 현재 항목을 알려 주는 공개된 방법이 없습니다 |
| 공통 | 두 플랫폼의 지원 수준이 같지 않습니다. Flutter 항목은 실제 초점을 받지 않고 역할도 비활성 안내도 없어, 스크린 리더 사용자는 옵션 정보를 받지 못합니다 |
| 공통 | `Tab`으로 스코프에 초점이 와도 스코프 둘레에는 링이 없어 초점 위치가 보이지 않습니다. 예외로, Web은 `CoUIWeb` 안에서 색 강제 모드일 때 초점을 가진 요소에 외곽선을 그립니다 |
| 공통 | 다음 항목을 고를 때 한 축만 비교하므로, 격자에서는 [바로 옆이나 아래가 아닌 항목](#다음-항목을-고르는-규칙)으로 갈 수 있습니다 |
| 공통 | 끝에서 순환하지 않습니다. 요청한 방향에 후보가 없으면 그대로 멈춥니다 |
| 공통 | `Home` · `End` · 타입어헤드 · 초점 트랩 · 이전 위치로의 초점 복원은 제공하지 않습니다 |
| 공통 | 접근 가능한 이름을 받는 파라미터가 없습니다. [이름은 직접 붙입니다](#이름-붙이기) |
| 공통 | 스코프 안에 글자를 입력하는 필드를 두지 마세요. 스코프가 방향키를 가져가 커서를 옮기지 못합니다. Web은 허용한 축의 키가 해당하며 초점까지 항목으로 옮겨 갑니다. Flutter는 네 방향키가 해당합니다 |
| Jaspr Web | `role="option"`이 `role="group"` 바로 안에 있습니다. ARIA에서 `option`은 `listbox` 조상이 필요하므로, 리더가 "N개 중 M번째"나 선택 상태를 알리지 않을 수 있습니다. 컴포넌트는 `listbox` · `aria-selected` · `aria-activedescendant`를 붙이지 않습니다. `role`은 `attributes`로 바꿀 수 없으니, 리스트박스가 필요하면 바깥에 `role="listbox"` 요소와 이름을 직접 두고 선택 상태를 직접 관리해야 합니다 |
| Jaspr Web | 보조 키를 함께 누른 방향키도 허용한 축이면 기본 동작을 막습니다. 예를 들어 `horizontal` 스코프 안에 초점이 있으면 `Alt+←` 같은 브라우저 단축키가 막힐 수 있습니다 |
| Jaspr Web | `SubfocusScope`를 겹쳐 두지 마세요. 안쪽에서 처리한 방향키가 바깥 스코프까지 올라가, 두 스코프가 같은 축을 받으면 한 번 눌러 두 번 옮길 수 있습니다 |
| Flutter | 초점이 스코프 밖으로 나가도 링을 끄지 않아, 초점은 다른 곳에 있는데 링이 남아 있을 수 있습니다 |
| Flutter | `autofocus: true`인 스코프의 현재 항목이 `enabled: false`가 되면, 방향키를 누르지 않아도 다른 활성 항목을 골라 링을 켜도록 되어 있습니다 |
| Flutter | 처음 항목을 고를 때 위치를 화면 좌표로 재고, 기준점은 화면의 왼쪽 위 원점(오른쪽에서 왼쪽 배치는 원점에서 스코프 폭만큼 오른쪽)입니다. 그래서 오른쪽에서 왼쪽 배치에서 스코프가 화면 왼쪽 끝에서 떨어져 있으면, 시작 쪽인 오른쪽 항목이 아닌 항목을 먼저 고를 수 있습니다 |

포커스 링 자체의 대비 · 강제 색상 동작은 [전역 접근성 축](/accessibility)을 참고하세요.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 슬롯 `child`의 타입 | `Widget` | `Component?`(인자는 꼭 줘야 하고 `null`을 받습니다) |
| 실제 초점 | 스코프의 `FocusNode`가 초점을 갖고, 항목은 내부의 현재 항목 상태만 가집니다 | 항목 요소로 실제 DOM 초점을 옮깁니다 |
| `Tab`이 멈추는 자리 | 스코프 | 스코프와 각 활성 항목 |
| 처음 고르는 항목 | 가장 여러 번 현재 항목이 된 항목, 없으면 화면 원점에 가까운 항목 | 문서 순서의 첫 활성 항목 |
| `autofocus` | 스코프가 초점을 요청하고 첫 등록 항목을 현재 항목으로 정합니다(링 없음) | 스코프에 HTML `autofocus` 속성을 붙입니다 |
| 가져가는 방향키 | 네 방향키 모두 | 허용한 축만 |
| 보조 키와 함께 누른 방향키 | 처리하지 않습니다 | 보조 키가 없을 때처럼 처리합니다 |
| 링이 켜지는 때 | 방향키로 옮길 때(`autofocus` 예외는 [알려진 제약](#알려진-제약)) | 항목이 `:focus-visible`일 때(`Tab` 포함) |
| 링이 두르는 상자 | `child`의 크기 | 항목의 바깥 `<div>` 크기. 블록 · 세로 flex · 격자 부모에서는 이 상자가 늘어나 `child`보다 넓어질 수 있습니다. `child`가 항목을 채우게 하거나(`Card`는 `CoreCardStyle(sizing: CoreCardSizing.expand)`), `Subfocus`의 `css`로 폭을 `fit-content`로 줍니다 |
| 초점이 스코프를 벗어난 뒤의 링 | 남습니다 | 꺼집니다 |
| 이동한 항목 보이기 | `Scrollable.ensureVisible` | 브라우저의 초점 스크롤 |
| 접근성 정보 | 스코프 묶음 경계. 항목 자체의 역할 · 비활성 표시는 없습니다 | `group` 스코프, `option` 항목, `aria-disabled` |
| 마우스 커서 | 활성 항목은 클릭 커서, 비활성 항목은 기본 커서 | 항목의 커서를 바꾸지 않습니다 |
| 테마의 `focusRingRadius` | 링에 적용됩니다 | 보이는 링에는 적용되지 않습니다 |
| 추가 파라미터 | 없습니다 | [Web 전용 파라미터](#web-전용-파라미터) |

<a id="props"></a>
<a id="props-parameters"></a>

## API

아래 파라미터는 두 플랫폼에 모두 있습니다. 슬롯 타입은 Flutter에서 `Widget`, Web에서 `Component`입니다.

### `SubfocusScope`

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `Widget` · Web은 `Component?` | 필수 | 스코프의 내용. `Subfocus` 항목을 담습니다 |
| `autofocus` | `bool` | `false` | 스코프에 처음부터 초점을 줍니다. 항목을 고르는지는 [플랫폼마다 다릅니다](#autofocus를-켰을-때) |
| `orientation` | `CoreSubfocusOrientation` | `CoreSubfocusOrientation.defaultOrientation` (`vertical`) | 이동에 쓰는 방향키 |

### `Subfocus` (항목)

`SubfocusScope` 안에서 씁니다. 스코프 밖에 두면 방향키 이동이 없습니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `Widget` · Web은 `Component?` | 필수 | 이동 대상이 되는 항목의 내용 |
| `focusId` | `String` | 필수 | 스코프 안에서 항목을 가리키는 식별자. 항목마다 다르게 줍니다. 지금 두 플랫폼은 다음 항목을 고를 때 이 값을 비교하지 않습니다 |
| `enabled` | `bool` | `true` | 방향키 이동에 참여할지. `child`를 비활성으로 만들지는 않습니다 |
| `subfocusStyle` | `CoreSubfocusStyle?` | `null` | 이 항목의 링 모서리 반경 |

### copyWith와 withStyle

두 플랫폼의 `Subfocus`에는 `copyWith`와 `withStyle(CoreSubfocusStyle patch)`가 있습니다. `withStyle`은 `patch`에 값이 있는 필드만 지금의 `subfocusStyle` 위에 덮습니다. `SubfocusScope`에는 두 메서드가 없습니다.

### Web 전용 파라미터

`SubfocusScope`와 `Subfocus`가 함께 받으며, 각자의 바깥 요소에 적용합니다.

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `id` | `String?` | HTML `id`. 문서 안에서 고유해야 합니다 |
| `classes` | `String?` | 더할 CSS 클래스 |
| `css` | `Styles?` | 더할 인라인 스타일 |
| `attributes` | `Map<String, String>?` | 더할 HTML 속성. 컴포넌트가 정하는 `role` · `tabindex`(비활성 항목은 `aria-disabled`도)는 바꾸지 못합니다 |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | 이름으로 지정하는 DOM 이벤트 처리기 |
| `onClick` | `UiMouseEventHandler?` | `click` 처리기 |
| `onKeyDown` | `UiKeyboardEventHandler?` | `keydown` 처리기. `SubfocusScope`에서는 불리지 않습니다 |
| `onKeyUp` | `UiKeyboardEventHandler?` | `keyup` 처리기 |
| `onMouseEnter` | `UiMouseEventHandler?` | `mouseenter` 처리기 |
| `onMouseLeave` | `UiMouseEventHandler?` | `mouseleave` 처리기 |
| `onInput` | `UiInputEventHandler?` | 넘겨도 불리지 않습니다. `input` 이벤트는 `eventHandlers`로 받습니다 |
| `onChange` | `UiInputEventHandler?` | 넘겨도 불리지 않습니다. `change` 이벤트는 `eventHandlers`로 받습니다 |

컴포넌트가 직접 쓰는 이벤트는 넘긴 처리기가 불리지 않습니다. `SubfocusScope`는 `onKeyDown`과 `eventHandlers`의 `keydown`이, `Subfocus`는 `eventHandlers`의 `focus` · `blur`가 해당합니다.

### `CoreSubfocusOrientation`

값은 `vertical`(기본값, `defaultOrientation`) · `horizontal` · `both`입니다. 각 값이 쓰는 키는 [방향키 이동](#방향키-이동)에 있습니다.

### 테마

앱 전체 값은 `CoreComponentTheme.subfocusScope`에 `CoreSubfocusScopeTheme(style: CoreSubfocusStyle(...))`로 둡니다. 플랫폼별 적용 범위는 [테마와 스타일](#테마와-스타일)을 보세요.

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreSubfocusStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `focusRingRadius` | `CoreBorderRadius?` | Corner radius of the focus ring drawn around a focused item. |

<!-- STYLE_TABLE:END -->

<Note>

`subfocusStyle`에 준 값은 두 플랫폼의 링에 적용됩니다. 같은 필드를 테마(`CoreSubfocusScopeTheme.style`)에 주면 Flutter의 링에는 적용되지만 Web의 보이는 링에는 적용되지 않습니다. 이 값은 `child`의 모서리 반경에 맞추는 값이고, 링의 바깥 모서리는 `child`에서 떨어진 만큼 더 둥급니다.

</Note>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="subfocus/related-clickable" title="Clickable" href="/components/clickable" more="Clickable 보기">

누르기 · 초점 · `Enter` · `Space`를 받는 영역을 만듭니다.

</Card>
<Card demo="subfocus/related-focus-outline" title="FocusOutline" href="/components/focus-outline" more="FocusOutline 보기">

`Subfocus`가 링을 그릴 때 쓰는 포커스 링 래퍼입니다.

</Card>
</Cards>

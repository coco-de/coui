# API 어휘

[가이드 목차](README.md) · 관련: [공개 API 스냅샷](public-api.md) · [호환성과 업그레이드](upgrading.md) · [검증과 문제 해결](verification.md)

**새 공개 파라미터의 이름은 이 문서의 규칙을 따릅니다.** 여러 컴포넌트에 같은
개념이 있을 때 그 이름을 하나로 적어 둔 문서이고,
[`tool/api_vocabulary.dart`](../../tool/api_vocabulary.dart)가 새 파라미터를
이 규칙과 견줍니다.

컴포넌트마다 같은 개념을 다르게 불러 왔습니다. 열린 상태는 Dialog에서 `open`,
Collapsible에서 `expanded`이고, 현재 값은 Toggle에서 `value`, Checkbox에서
`checked`입니다. 이름 하나하나는 그럴 만하지만, 모아 놓으면 다음 파라미터의
이름을 짐작해야 합니다.

이 문서는 기존 이름을 바꾸지 않습니다. 킷이 이미 가장 많이 쓰는 이름을 규칙으로
적고, 새 파라미터가 그 규칙에서 벗어나지 않게 합니다.

## 규칙

컴포넌트 넷 중 셋 이상(75%)이 두 플랫폼 모두에서 같은 이름을 쓰는 개념만
규칙으로 정했습니다. 수는 [아래 표](#근거)에 있습니다.

| 개념 | 뜻 | 이름 | 쓰지 않는 이름 |
|---|---|---|---|
| `enabled` | 입력에 반응하는지 | `enabled` (`bool`) | `disabled`, `isEnabled`, `isDisabled` |
| `value` | 지금의 값 | `value` | `checked`, `isChecked`, `toggled`, `currentValue`, `selectedValue` |
| `initial-value` | 컴포넌트가 상태를 직접 가질 때 처음 값 | `initialValue` | `defaultValue`, `initValue` |
| `selected` | 묶음 안의 한 항목이 선택된 항목인지 | `selected` (`bool`) | `isSelected`, `active`, `isActive` |
| `change` | 새 값을 알리는 콜백 | `onChanged`, 이름 있는 속성은 `on<Property>Changed` | `onChange`, `on<Property>Change`, `onValueChanged`, `bool`을 넘기는 `onToggle` · `onToggled` |

콜백의 모양은 다음과 같습니다. 이름과 달리 모양은 검사가 막지 않으므로
리뷰에서 봅니다. 지금 어떻게 쓰이는지는 [아래 두 번째 표](#근거)에 있습니다.

- 새 값을 알리는 콜백은 **인자 하나, 새 값**을 받고 아무것도 돌려주지 않습니다
  (`ValueChanged<T>` 또는 `void Function(T)`). 컴포넌트의 값이면 `onChanged`,
  이름 있는 속성이면 그 이름을 넣습니다: `open`은 `onOpenChanged(bool)`,
  `expanded`는 `onExpandedChanged(bool)`, `index`는 `onIndexChanged(int)`.
- 값이 원래 한 쌍이면 인자가 둘일 수 있습니다. `onPositionChanged(double x, double y)`가
  그렇습니다. 새 콜백은 가능하면 값 하나로 묶습니다.
- 새 값(`bool`)을 넘기는 `onToggle`은 쓰지 않습니다. 지금 이 이름을 쓰는
  `Disclosure`와 `Swap`이 그렇고, `on<Property>Changed`와 하는 일이 같습니다.
  값 없이 뒤집어 달라고만 알리는 `VoidCallback onToggle`은 `onPressed`처럼 동작을
  요청하는 콜백이라 이 개념이 아닙니다.
- 콜백은 nullable입니다. 넘기지 않으면 컴포넌트는 그 변화를 알리지 않습니다.

`value`와 `onChanged`는 짝입니다. 값을 바깥에서 쥐는 컴포넌트는 `value`와
`onChanged`를, 스스로 쥐는 컴포넌트는 `initialValue`와 `onChanged`를 받습니다.

Web의 `UiComponent`가 받는 `onChange`, `onClick`, `onInput`은 이 규칙의 대상이
아닙니다. DOM 이벤트를 그대로 받는 핸들러(`UiInputEventHandler` 등)이고, 그
이벤트의 이름을 씁니다.

## 열린 질문

다음 개념은 두 플랫폼 모두에서 75%에 닿는 이름이 없습니다. 규칙을 정하지 않고
질문으로 남깁니다. 새 파라미터는 **이미 쓰이는 이름 가운데 하나**를 고르고, 새 이름을
더하지 않습니다. 이 부분은 검사가 막지 않으므로 리뷰에서 봅니다.

| 개념 | 뜻 | 지금 쓰이는 이름 | 정하려면 |
|---|---|---|---|
| `open-state` | 열리는 부분이 열려 있는지 | `open`, `expanded` | 둘을 한 개념으로 볼지, 위에 뜨는 것은 `open`이고 제자리에서 펼쳐지는 것은 `expanded`로 나눌지 |
| `close-request` | 닫아 달라고 알리는 콜백 | `onClose`, `onDismiss`, `onClosed` | 닫기 버튼과 바깥 탭·Esc를 같은 콜백으로 알릴지 |
| `selected-index` | 지금 항목이 몇 번째인지 | `index`, `selectedIndex`, `activeIndex`, `currentIndex`, `currentStep`, `page`, `currentPage` | 값이 위치뿐인 컴포넌트를 `value`처럼 `index`로 부를지 |
| `select-callback` | 사람이 고른 항목을 알리는 콜백 | `onSelected`, `onSelect`, `on<Item>Select`, `on<Item>Selected` | `onChanged`와 겹치는 것을 하나로 합칠지 |
| `multiple-selection` | 여러 개를 고를 수 있는지 | `selectionMode`, `multiple`, `allowMultiple` | `bool`로 둘지 열거형으로 둘지 |
| `empty-selection` | 아무것도 고르지 않아도 되는지 | `allowUnselect`, `allowDeselect` | 두 이름 중 하나 |

표의 수는 이름과 타입만 보고 센 것이라 다른 뜻이 섞여 있습니다.
`Button.expanded`는 너비를 채운다는 뜻이고, `CoUISemantics.expanded`는 Flutter의
`Semantics`를 따른 이름입니다. `ToastEntryLayout.index`는 쌓인 순서이고
`Stat.value`는 보여 줄 글자입니다. 규칙을 정할 때는 이런 것을 가려냅니다.

## 근거

아래 표는 도구가 센 것입니다. 손으로 고치지 않습니다. 컴포넌트를 바꾼 뒤에는
`dart run tool/api_vocabulary.dart --update`가 다시 씁니다.

<!-- api-vocabulary:counts:start -->
| Concept | Spelling | Flutter | Web | Rule |
|---|---|---:|---:|---|
| enabled | `enabled` | 63 | 57 | follows |
| enabled | `disabled` | 1 | 1 | deviates |
| value | `value` | 27 | 23 | follows |
| value | `checked` | 3 | 2 | deviates |
| value | `selectedValue` | 1 | 1 | deviates |
| value | `toggled` | 1 | 0 | deviates |
| initial-value | `initialValue` | 14 | 9 | follows |
| selected | `selected` | 8 | 7 | follows |
| change | `onChanged` | 36 | 32 | follows |
| change | `on<Property>Changed` | 22 | 20 | follows |
| change | `onToggle` | 2 | 2 | deviates |
| change | `on<Property>Change` | 2 | 0 | deviates |
| change | `onValueChanged` | 1 | 1 | deviates |
| open-state | `expanded` | 6 | 4 | open |
| open-state | `open` | 5 | 5 | open |
| close-request | `onClose` | 6 | 5 | open |
| close-request | `onDismiss` | 4 | 4 | open |
| close-request | `onClosed` | 1 | 0 | open |
| selected-index | `index` | 4 | 3 | open |
| selected-index | `selectedIndex` | 3 | 3 | open |
| selected-index | `activeIndex` | 2 | 2 | open |
| selected-index | `currentStep` | 2 | 2 | open |
| selected-index | `currentIndex` | 1 | 1 | open |
| selected-index | `page` | 1 | 1 | open |
| selected-index | `currentPage` | 1 | 0 | open |
| select-callback | `onSelected` | 2 | 2 | open |
| select-callback | `on<Item>Select` | 1 | 1 | open |
| select-callback | `on<Item>Selected` | 1 | 1 | open |
| select-callback | `onSelect` | 1 | 1 | open |
| multiple-selection | `selectionMode` | 2 | 2 | open |
| multiple-selection | `allowMultiple` | 1 | 1 | open |
| multiple-selection | `multiple` | 1 | 1 | open |
| empty-selection | `allowDeselect` | 1 | 1 | open |
| empty-selection | `allowUnselect` | 1 | 1 | open |

| A `change` callback is written with | Flutter | Web |
|---|---:|---:|
| one argument | 62 | 55 |
| another number of arguments | 4 | 2 |
| not read from the type | 1 | 1 |
| nullable | 64 | 56 |
| required | 3 | 2 |
<!-- api-vocabulary:counts:end -->

세는 방법은 다음과 같습니다.

- 대상은 `coui_flutter`와 `coui_web`가 내보내는 컴포넌트 클래스의 공개
  생성자입니다. 내보내는 이름은 [공개 API 스냅샷](public-api.md)에 있는 이름입니다.
  컴포넌트는 상위 클래스를 패키지 안에서 따라간 끝이 프레임워크의 위젯 클래스인
  클래스입니다. 이름이 `Widget`이나 `Component`로 끝나거나 도구의 `kWidgetBases`에
  있으면 위젯입니다.
- 수는 **그 이름의 파라미터를 받는 컴포넌트의 수**입니다. 한 컴포넌트가 생성자
  여러 개에서 같은 이름을 받아도 한 번만 셉니다.
- 파라미터의 이름은 호출하는 쪽이 쓰는 이름입니다. `{this._open}`은 `open`으로
  읽습니다.
- `super.`로 넘겨받는 파라미터도 그 컴포넌트의 파라미터입니다. 타입은 그것을
  선언한 클래스에서 가져옵니다. 패키지 밖의 클래스로 넘어가면 타입 없이 이름만으로
  읽습니다.
- mixin 적용(`class A = B with M;`)과 클래스의 별칭(`typedef A = B;`)은 `B`의
  생성자를 그대로 가집니다.
- `@Deprecated`가 붙은 클래스 · 생성자 · 파라미터, `_`로 시작하거나
  `@visibleForTesting`이 붙은 생성자, `key`는 세지 않습니다.
- `on<Property>Changed`처럼 꺾쇠가 든 줄은 그 모양의 이름을 모은 것입니다
  (`onOpenChanged`, `onIndexChanged` 등).
- 두 번째 표는 `change` 개념의 콜백이 어떤 타입으로 적혔는지를 셉니다. 여기서는
  컴포넌트가 받는 콜백 하나하나를 세므로, 콜백이 둘인 컴포넌트는 두 번 들어갑니다.
  `not read from the type`은 도구가 모르는 typedef로 적혀 인자 수를 읽지 못한
  것입니다.

## 지금의 편차

규칙에서 벗어난 공개 파라미터는 다음이 전부입니다.
[`tool/test/api_vocabulary/baseline.txt`](../../tool/test/api_vocabulary/baseline.txt)가
같은 목록을 `패키지::컴포넌트::이름`으로 가지고 있습니다.

| 파라미터 | 플랫폼 | 개념 | 규칙의 이름 |
|---|---|---|---|
| `Label.disabled` | Flutter, Web | `enabled` | `enabled` |
| `Checkbox.checked` | Flutter, Web | `value` | `value` |
| `Swap.checked` | Flutter, Web | `value` | `value` |
| `ItemPicker.selectedValue` | Flutter, Web | `value` | `value` |
| `CoUISemantics.checked` | Flutter | `value` | `value` |
| `CoUISemantics.toggled` | Flutter | `value` | `value` |
| `Disclosure.onToggle` | Flutter, Web | `change` | `onOpenChanged` |
| `Swap.onToggle` | Flutter, Web | `change` | `onChanged` |
| `Filter.onValueChanged` | Flutter, Web | `change` | `onChanged` |
| `Clickable.onPressedChange` | Flutter | `change` | `onPressedChanged` |
| `WidgetTreeChangeDetector.onWidgetTreeChange` | Flutter | `change` | `onWidgetTreeChanged` |

`CoUISemantics`의 두 이름은 Flutter의 `Semantics`가 쓰는 이름을 그대로 받은
것입니다.

이 목록은 줄어들기만 합니다. 도구는 기준선에 줄을 더하지 않고, 파일이 없어도 새로
만들지 않습니다. 줄이 늘어난 기준선은 리뷰에서 막습니다. 기준선의 한 줄은 컴포넌트
하나의 이름 하나입니다. 그 컴포넌트를 상속하거나 감싸는 새 컴포넌트가 같은 이름을
받으면 새 편차입니다.

이름을 바꾸는 일은 편차마다 따로 정하고,
[공개 API의 deprecation](upgrading.md#deprecation) 절차를 따릅니다. 옛 이름에
`@Deprecated`를 붙이면 그 파라미터는 목록에서 빠집니다.

## 검사 실행

저장소 루트에서 실행합니다.

```bash
dart run tool/api_vocabulary.dart --ci
```

예상 결과는 `✅`로 시작하는 한 줄입니다. 컴포넌트, 어휘에 드는 파라미터, 편차의
수를 적고 `all in the baseline.`으로 끝납니다. 종료 코드는 0입니다.

| 명령 | 하는 일 |
|---|---|
| `dart run tool/api_vocabulary.dart` | 컴포넌트마다 어휘에 드는 파라미터와 규칙을 따르는지를 적고, 검사 결과를 냅니다 |
| `dart run tool/api_vocabulary.dart --ci` | 검사 결과만 냅니다 |
| `dart run tool/api_vocabulary.dart --update` | 기준선에서 더는 편차가 아닌 줄을 지우고, 이 문서의 표를 다시 씁니다. 기준선에 줄을 더하지 않습니다 |
| `dart run tool/api_vocabulary.dart --table` | 위 표만 냅니다 |

종료 코드는 0 문제 없음, 1 새 편차 · 낡은 기준선 · 낡은 표 · 분류하지 못한 상위
클래스, 2 입력을 읽을 수 없음, 64 잘못 부름입니다.

## 검사가 실패하면

| 메시지 | 뜻 | 할 일 |
|---|---|---|
| `❌ coui_flutter::Demo::disabled: … Name it …` | 규칙에서 벗어난 새 공개 파라미터입니다 | 메시지가 적은 이름으로 고칩니다. 아직 릴리스되지 않은 이름이라 호환성 문제가 없습니다 |
| `… in the baseline, and no longer a deviation.` | 기준선의 파라미터가 이름이 바뀌었거나 없어졌습니다 | `dart run tool/api_vocabulary.dart --update` |
| `… the counts differ from the inventory.` | 컴포넌트가 바뀌어 이 문서의 표가 낡았습니다 | `dart run tool/api_vocabulary.dart --update` 후 표를 함께 커밋합니다 |
| `… extends Flex: is the last class a widget?` | 내보내는 클래스의 상위 클래스가 패키지 밖의 클래스인데, 도구가 그것이 위젯인지 모릅니다 | 그 이름을 `tool/api_vocabulary.dart`의 `kWidgetBases`(위젯)나 `kOtherBases`(위젯 아님)에 더합니다 |
| `… does not parse` | 패키지의 Dart 파일을 읽지 못했습니다 | 그 파일의 문법 오류를 고칩니다 |
| `… the file is missing. Restore it from git.` | 기준선이나 이 문서가 없습니다 | `git`으로 되돌립니다. 도구는 둘 다 새로 만들지 않습니다 |
| `… the public API snapshot is missing` | 스냅샷 파일이 없습니다 | `dart run tool/public_api.dart --update` |

`--update`가 지운 줄이 실제로는 아직 편차라면(스냅샷이 잠시 낡았을 때처럼) 기준선
파일을 `git`으로 되돌립니다. 도구로는 줄을 되살릴 수 없습니다.

새 파라미터가 규칙의 개념이 아닌데 이름이 겹쳐서 걸렸다면, 기준선에 줄을
더하지 않습니다. `tool/api_vocabulary.dart`의 `kVocabularyConcepts`에서 그 개념이
어떤 이름과 타입을 보는지를 고치고, 이유를 PR에 적습니다.

테스트 `tool/test/api_vocabulary_test.dart`는 한 가지를 더 봅니다. 규칙으로 정한
개념은 두 플랫폼 모두에서 75% 이상이 따르고, 열린 질문은 그렇지 않아야 합니다.
콜백의 모양(인자 하나, nullable)도 75% 이상이어야 합니다.
킷이 달라져서 이 테스트가 실패하면 이 문서를 다시 읽을 때입니다. 열린 질문이
한쪽으로 모였으면 규칙으로 옮기고, 규칙이 흩어졌으면 이유를 찾습니다.

## 동작 방식과 한계

- 읽는 것은 구문뿐입니다. 타입을 풀지 않으므로, 타입은 생성자나 필드에 적힌
  글자 그대로입니다. 타입이 적히지 않은 파라미터는 이름만으로 읽습니다.
- 각 패키지는 `pubspec.yaml`의 SDK 하한에 해당하는 언어 버전으로 읽습니다.
- 개념마다 **이름의 목록**을 봅니다. 목록에 없는 새 이름(`onFlip` 같은)은 어느
  개념에도 들지 않아 검사에 걸리지 않습니다. 그런 이름은 리뷰에서 봅니다.
- 컴포넌트가 아닌 클래스(Style, Theme, 데이터 클래스)는 보지 않습니다.
- 같은 이름의 클래스를 두 파일이 선언하면(stub과 구현처럼) 둘의 파라미터를 모두
  읽습니다. 어느 쪽을 내보내는지는 구문만으로 알 수 없습니다.
- 패키지 밖 타입의 별칭(`typedef A = Text;`)은 컴포넌트로 읽지 않습니다.
- 클래스 머리에 적는 생성자(primary constructor)는 읽지만, 본문에서 상위 클래스의
  이름 있는 생성자를 부르는 것은 읽지 않습니다. 이때 `super.` 파라미터의 타입은
  이름 없는 생성자에서 찾습니다.
- 두 플랫폼의 이름이 서로 같은지는 이 검사의 일이 아닙니다. 그것은 계약
  (`CoreXxxContract`)과 `tool/api_sync_check.dart`가 봅니다. 이 검사는 컴포넌트
  사이의 일관성을 봅니다.
- 이 검사는 이름을 바꾸지도, 더하지도, 지우지도 않습니다.
  [공개 API 스냅샷](public-api.md)은 이 문서와 무관하게 그대로입니다.
- CI에서는 `Package checks` 워크플로의 `parity` 잡이 `tool/test`를 실행하고, 그
  안의 `api_vocabulary_test.dart`가 이 저장소에 대해 검사를 돌립니다. 워크플로는
  패키지, `tool/test`, 도구, 이 문서 가운데 하나가 바뀌면 실행됩니다.

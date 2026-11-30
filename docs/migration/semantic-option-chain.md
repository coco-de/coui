# 의미 체인 getter 업그레이드 — 색 지정 호출이 variant 선택으로 바뀝니다

[업그레이드 가이드](../contributing/upgrading.md) · 원인 변경: [#58](https://github.com/coco-de/coui/pull/58) (`79bf0df`)

**이 변경은 기존 코드가 컴파일된 채로 화면만 달라질 수 있습니다.** 오류도 경고도 나지 않으므로,
CoUI를 올린 뒤 아래 표의 컴포넌트와 getter를 쓰는 호출을 직접 검색해서 확인하세요.

## 무엇이 바뀌었나

예전에는 `.primary`, `.outline` 같은 getter가 **색만 지정**했습니다.
이제 같은 이름의 getter가 컴포넌트의 **variant, tone, chip color를 선택**합니다.
색만 지정하려면 `.backgroundColor(...)`를 씁니다. 선형 `Progress`는 진행 막대의 채움색이므로
`.fillColor(...)`를 씁니다.

Flutter와 Web(`coui_web`) 모두 같습니다.

## 1. 소비 앱에서 확인할 컴포넌트와 getter

| 컴포넌트 | 의미가 바뀐 getter | 업데이트 후 동작 |
|---|---|---|
| `Button` | `.primary`, `.secondary`, `.outline` | 같은 이름의 버튼 variant 선택 |
| `Alert`, `Banner` | 각각 `.info`, `.success`, `.warning` | 같은 이름의 variant 선택 |
| `Badge` | `.primary`, `.info`, `.success`, `.warning`, `.outline` | 앞의 네 개는 tone 선택. `.outline`은 `variant: .outlined` 선택 |
| `Chip` | `.primary`, `.outline` | `.primary`는 `chipColor: .primary`, `.outline`은 `variant: .outlined` 선택 |
| `Progress` | `.primary`, `.success`, `.warning` | 선형 진행 표시기의 tone 선택 |
| `TextField`, `TextArea` | 각각 `.error` | `variant: .error` 선택. 검증 오류나 오류 메시지는 별도로 전달 |
| `Card`, `DescriptionCard`, `Fieldset`, `Stat` | 각각 `.outline` | `variant: .outlined` 선택 |

컴포넌트 타입과 getter 이름을 **함께** 확인하세요. 예를 들어 `Button.primary`는 점검 대상이지만
`Text.primary`는 이번 변경 범위 밖입니다.

## 2. 기존 화면을 유지하는 방법

위 표의 getter로 색만 지정하려던 호출은 같은 토큰을 `.backgroundColor(...)`에 넣으면 됩니다.
선형 `Progress`의 세 getter는 진행 막대의 채움색을 지정했으므로 `.fillColor(...)`로 옮깁니다.

| 이전 코드 | 기존 색 지정 동작을 보존하는 코드 |
|---|---|
| `Button(variant: .outline, child: Text('저장')).primary` | `Button(variant: .outline, child: Text('저장')).backgroundColor(.primary)` |
| `Card().outline` | `Card().backgroundColor(.outline)` |
| `Badge(child: Text('완료')).success` | `Badge(child: Text('완료')).backgroundColor(.success)` |
| `TextField().error` | `TextField().backgroundColor(.error)` |
| `Progress().warning` | `Progress().fillColor(.warning)` |

### 가장 놓치기 쉬운 경우: variant를 이미 정한 버튼

```dart
Button(variant: .outline, child: Text('저장')).primary
```

- **예전:** 생성자의 `.outline`이 버튼 모양을 정하고, 마지막 `.primary`는 배경색만 덮었습니다.
- **이후:** 같은 코드를 실행하면 마지막 `.primary`가 버튼 variant 자체를 `primary`로 바꿉니다.

색만 바꾸려던 의도였다면 `.backgroundColor(.primary)`로 옮깁니다.

### 바꾸지 않아도 되는 경우

의도가 "성공 톤으로 보이게 하기"였다면 기존 호출을 그대로 둡니다. 예를 들어 `Badge(...).success`로
성공 tone을 표현하던 곳은 이제 그 의도대로 동작합니다. 위 표의 "이전 코드" 열은
**색만 지정하려던 호출**에 대한 것입니다.

## 확인 방법

1. 소비 앱에서 표의 getter가 붙은 호출을 검색합니다(예: `.primary`, `.outline`, `.success`, `.error`).
   컴포넌트 타입을 함께 확인합니다.
2. 색만 지정하려던 호출을 위 표대로 옮깁니다.
3. 해당 화면을 라이트와 다크에서 확인합니다.

동작은 회귀 테스트가 고정합니다.
[Flutter](https://github.com/coco-de/coui/blob/79bf0df/packages/coui_flutter/test/components/semantic_option_chain_test.dart) ·
[Web](https://github.com/coco-de/coui/blob/79bf0df/packages/coui_web/test/components/semantic_option_chain_test.dart)

# RichEditor 툴바 — 줄을 바꾸지 않고 가로로 스크롤합니다

[업그레이드 가이드](../contributing/upgrading.md) · 적용 시작: `coui_core` 0.194 · `coui_flutter` 0.198 · `coui_web` 0.194

**이 변경은 기존 코드가 컴파일된 채로 화면이 달라질 수 있습니다.** 오류가 나지 않으므로,
CoUI를 올린 뒤 RichEditor 툴바가 좁게 놓이는 화면을 직접 확인하세요.

## 무엇이 바뀌었나

예전에는 툴바의 버튼이 폭에 다 들어가지 않으면 **다음 줄로 넘어갔습니다.** 이제 툴바는 늘
**한 줄**이고, 넘치는 버튼은 **가로로 스크롤**해서 씁니다.

| 대상 | Flutter | Web |
|---|---|---|
| 편집 상자 위의 툴바 (`RichEditor`) | 바뀜 | 바뀜 |
| 따로 놓는 툴바 (`RichEditorToolbar`) | 바뀜 | 없음 (Flutter 전용) |
| 선택한 글 위에 뜨는 툴바 | 그대로 | 그대로 |

- 툴바 끝의 컨트롤(`RichEditor.toolbarTrailing`, `RichEditorToolbar.trailing`)은 버튼과 함께
  스크롤되지 않고 늘 줄 끝에 보입니다. 앞 간격까지 합쳐 **툴바 폭의 절반**까지만 씁니다.
  더 넓은 컨트롤에는 그만큼의 폭만 주어지므로, 예를 들어 긴 체크박스 라벨은 줄을 바꿉니다.
- 스크롤바는 그리지 않습니다. 터치는 밀어서, 마우스는 가로 휠이나 `Shift`+휠로 옮깁니다.
  `Tab`으로 버튼을 옮겨 다니면 그 버튼이 보이도록 스크롤합니다.
- 여러 줄 배치로 되돌리는 옵션은 없습니다.

## 확인할 곳

- 폭이 좁아지면 툴바가 높아진다고 보고 잡은 레이아웃 — 이제 툴바 높이는 늘 한 줄입니다.
- 툴바가 두 줄 이상이던 폭의 화면 비교 이미지(골든 테스트, 시각 회귀 기준선)
- 툴바 끝에 긴 라벨이나 넓은 위젯을 둔 화면
- 좁은 폭에서 툴바 버튼을 누르는 Flutter 위젯 테스트 — 스크롤 밖의 버튼은
  `tester.ensureVisible(...)`로 보이게 한 뒤 누릅니다.

## 더 이상 아무것도 바꾸지 않는 값

줄이 하나라서 줄 사이 간격을 쓸 곳이 없습니다. 아래 값은 deprecated 상태이며, 지정해도 화면이
달라지지 않습니다. 이후 버전에서 지울 수 있으므로 코드에서 빼세요.

| 값 | deprecated 시작 |
|---|---|
| `CoreRichEditorStyle.toolbarRowSpacing` | `coui_core` 0.194 |
| `CoreRichEditorStyle.defaultToolbarRowSpacing` | `coui_core` 0.194 |
| `ResolvedRichEditor.toolbarRowSpacing` (`coui_flutter`) | `coui_flutter` 0.198 |

대신 넣을 값은 없습니다. 인자만 지웁니다.

```dart
// 이전
const CoreRichEditorStyle(toolbarItemSpacing: 4, toolbarRowSpacing: 8)

// 이후
const CoreRichEditorStyle(toolbarItemSpacing: 4)
```

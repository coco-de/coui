# Changelog

## [6.5.0](https://github.com/coco-de/coui/compare/coui_mcp-v6.4.0...coui_mcp-v6.5.0) (2026-12-27)


### 기능

* **layout:** ✨ StepItem 끝에 단추를 두고 긴 제목을 줄바꿈할 수 있게 한다 ([#431](https://github.com/coco-de/coui/issues/431)) ([a9fb6b7](https://github.com/coco-de/coui/commit/a9fb6b7dc1e4d8c2a3f38e5defb10d2d5b513cc0)), closes [#430](https://github.com/coco-de/coui/issues/430)

## [6.4.0](https://github.com/coco-de/coui/compare/coui_mcp-v6.3.1...coui_mcp-v6.4.0) (2026-12-25)


### 기능

* **navigation-bar:** 개수 배지 예시를 primary 톤으로 바꾼다 ([#382](https://github.com/coco-de/coui/issues/382)) ([80a7355](https://github.com/coco-de/coui/commit/80a7355740e2625aedb1cb1a36ce7f057d9716fb))
* **overlay:** ✨ CoachMark 를 더하고 StepItem 에 카드형 · 번호 · 설명을 둔다 ([#428](https://github.com/coco-de/coui/issues/428)) ([47587e9](https://github.com/coco-de/coui/commit/47587e9a964612300cad32e4f15fdbb98fa71c19)), closes [#427](https://github.com/coco-de/coui/issues/427)

## [6.3.1](https://github.com/coco-de/coui/compare/coui_mcp-v6.3.0...coui_mcp-v6.3.1) (2026-12-14)


### 버그 수정

* **deps:** 🐛 Flutter 3.50.3 · Dart 3.14.3 기준으로 의존성을 최신 버전으로 올린다 ([d08c4fc](https://github.com/coco-de/coui/commit/d08c4fce9e4ab4a5b91f1970b17f264618ea6996))

## [6.3.0](https://github.com/coco-de/coui/compare/coui_mcp-v6.2.0...coui_mcp-v6.3.0) (2026-12-12)


### 기능

* **color-picker:** ✨ 스펙트럼 상자와 hex 입력을 그 자리에 그리는 spectrum 표시 방식 ([#309](https://github.com/coco-de/coui/issues/309)) ([a49ddd6](https://github.com/coco-de/coui/commit/a49ddd660ec1bcbb474bbe09b7ec0b8db66587d0)), closes [#304](https://github.com/coco-de/coui/issues/304)

## [6.2.0](https://github.com/coco-de/coui/compare/coui_mcp-v6.1.0...coui_mcp-v6.2.0) (2026-12-12)


### 기능

* **sortable:** ✨ 정렬하지 않는 끝 칸(trailing)과 격자 줄 사이 간격을 둔다 ([#308](https://github.com/coco-de/coui/issues/308)) ([c90a28c](https://github.com/coco-de/coui/commit/c90a28c9d02f02eedc7f65eab03aec716899906f)), closes [#305](https://github.com/coco-de/coui/issues/305)

## [6.1.0](https://github.com/coco-de/coui/compare/coui_mcp-v6.0.0...coui_mcp-v6.1.0) (2026-12-12)


### 기능

* **sortable:** ✨ 길게 눌러 집기 · 손잡이 없는 행의 키보드 · 열 격자 ([#299](https://github.com/coco-de/coui/issues/299)) ([004d057](https://github.com/coco-de/coui/commit/004d0572bf17fe7257301440e85dc1e5aaef7f6b)), closes [#282](https://github.com/coco-de/coui/issues/282)

## [6.0.0](https://github.com/coco-de/coui/compare/coui_mcp-v5.0.0...coui_mcp-v6.0.0) (2026-12-08)


### ⚠ BREAKING CHANGES

* **mcp:** `generate_screen`, `generate_form`, `customize_style`, `validate_component`, `analyze_accessibility` and `suggest_improvements` are removed. Nothing in the documentation is a source for what they answered. `generate_component` no longer takes `properties` and `generate_pattern` no longer takes `customization`: a reply names an argument it did not apply under `ignored`. The patterns are the eight of `list_patterns`; the old names such as `login` are answered with an error that lists them. A `target` that names no platform is an error and is no longer read as Flutter.

### 버그 수정

* **mcp:** answer the code tools with the examples of the documentation ([#228](https://github.com/coco-de/coui/issues/228)) ([34c8fe0](https://github.com/coco-de/coui/commit/34c8fe079247aa88a6e598600f6fc0e4e4110a50))

## [5.0.0](https://github.com/coco-de/coui/compare/coui_mcp-v4.0.2...coui_mcp-v5.0.0) (2026-12-07)


### ⚠ BREAKING CHANGES

* **mcp:** the documents at coui://docs/llm-guide, coui://docs/quick-reference and coui://docs/common-patterns are replaced. They are in English, cover Flutter and Jaspr in one file, and the patterns show one component at a time, not finished screens. The guide is an index with one line for each component, not an API reference, and its resource is named CoUI Guide for Coding Agents.
* **mcp:** category URIs use catalog group IDs. Read exampleCount from the platform entry and regenerate custom component data in the platform-specific example layout.

### 버그 수정

* **mcp:** derive the bundled component data from the documentation catalog ([#162](https://github.com/coco-de/coui/issues/162)) ([2b12015](https://github.com/coco-de/coui/commit/2b12015a667ce32cfb58b4bb4dc0c6c4f982b0e2))
* **mcp:** generate the guides the server hands out from the documentation ([#180](https://github.com/coco-de/coui/issues/180)) ([471acd5](https://github.com/coco-de/coui/commit/471acd5164ea2612595bc1adf0ca03227adac52d))


### 문서

* update package guides and showcase Miracle Alarm ([#181](https://github.com/coco-de/coui/issues/181)) ([0ae1f6d](https://github.com/coco-de/coui/commit/0ae1f6d6fa1db3e19b904a397232d38ea8ab4731))

## [4.0.2](https://github.com/coco-de/coui/compare/coui_mcp-v4.0.1...coui_mcp-v4.0.2) (2026-11-30)


### 버그 수정

* **deps:** align Flutter and Web with released Core ([84b866d](https://github.com/coco-de/coui/commit/84b866d65d7980cc3fb1d408cefb81e4694ca1e0))

## [4.0.1](https://github.com/coco-de/coui/compare/coui_mcp-v4.0.0...coui_mcp-v4.0.1) (2026-10-23)


### 문서

* **flutter,docs,mcp:** 📝 InputOtp — 없어진 otpToString 안내를 String.fromCharCodes 로, coui_mcp 예제를 현재 API 로 ([#5673](https://github.com/coco-de/coui/issues/5673)) ([8e7f5f1](https://github.com/coco-de/coui/commit/8e7f5f1eb23e5f001c323066bc7f0b87212d681f))

## [4.0.0](https://github.com/coco-de/coui/compare/coui_mcp-v3.1.0...coui_mcp-v4.0.0) (2026-10-16)


### ⚠ BREAKING CHANGES

* **core,flutter,web,figma:** `CoreButtonVariant.link` · `CoreButtonStyle.hoverTextDecoration` · `Text.thenButton` 을 지웠다 — 링크는 `Link` / `Link.inlineSpan` / `plain`, `thenButton` 은 `Text.thenLink` 로 옮기고, secondary · destructive · 비활성 글자색과 라이트 `error-pressed` 값이 바뀌었으며 DatePicker · TimePicker 오류 트리거는 destructive 대신 `errorTriggerStyle`(테두리 · 포커스 링 `error`)로 그린다.
* **core,flutter,web,figma:** `KeyboardShortcut`(Flutter·Web), `CoreKeyboardShortcutContract`·`CoreKeyboardShortcutStyle`·`CoreKeyboardShortcutTheme`, `CoreComponentTheme.keyboardShortcut`, Flutter `KeyboardShortcutDisplayMapper`·`KeyboardShortcutDisplayHandle`·`KeyboardShortcutDisplayBuilder`, `CoreKbdStyle.separatorTextStyle` 이 예고 없이 제거됐다 — `KeyboardShortcut(keys: k)` → `Kbd(keys: k)`, `spacing: s` → `kbdStyle: CoreKbdStyle(keySeparatorSpacing: s)`, `fromActivator(activator: a)` → `Kbd(keys: kbdKeysFromActivator(a))`(수정키 순서 Ctrl → Alt → ⌘ → Shift 가 Ctrl → Alt → Shift → ⌘ 로 바뀐다); 그대로 치환하면 "+" 가 사라지고 키캡 간격 기본값이 space2 에서 space4 로 바뀌며, `CoreKbdContract` 에 `label` 이 추가되고 Kbd 하나는 접근 이름 하나로 읽힌다.
* **core,figma:** Skeleton 기본값 렌더가 바뀐다 - 맥동 시작 50% -> 70%, rectangular 반경 4 -> 8, text 줄 16 / 간격 8 -> 12 / 12 (세트 높이 64 -> 60). 옛 모양을 지키려면 CoreSkeletonStyle(fromOpacity: CoreOpacity.opacity50, lineHeight: CoreSize.size16, lineSpacing: CoreSpace.space8, borderRadius: CoreBorderRadius.all(CoreRadius.radius4)) 로 덮는다. lineHeight 만 덮던 호출자는 간격이 8 -> 12 라 줄 사이가 4px 넓어진다.

### 기능

* **core,figma:** Skeleton 리디자인 — 맥동 시작 70%, 사각형 반경 8, 텍스트 줄 12 / 간격 12 ([#5408](https://github.com/coco-de/coui/issues/5408)) ([c7fe05d](https://github.com/coco-de/coui/commit/c7fe05da77c0280980bf61185126261f2d06a1d1))
* **core,flutter,web,figma:** Button 리디자인 — secondary 는 container 로, destructive 는 채움으로, link 는 걷어내고 피커 오류는 트리거 스타일로 옮긴다 ([#5486](https://github.com/coco-de/coui/issues/5486)) ([3a1ca62](https://github.com/coco-de/coui/commit/3a1ca6279c01fb04231674cecbe2cee446c85d20))
* **core,flutter,web,figma:** Kbd 키캡을 나란히 놓고 한 이름으로 읽으며 KeyboardShortcut 을 지운다 ([#5473](https://github.com/coco-de/coui/issues/5473)) ([9eab38a](https://github.com/coco-de/coui/commit/9eab38afc10159d4422cbc29e9f068484bdc0951))

## [3.1.0](https://github.com/coco-de/coui/compare/coui_mcp-v3.0.0...coui_mcp-v3.1.0) (2026-09-23)


### 기능

* **lints:** k 접두 · handle 어간 · child 마지막을 CI 가 막는다 ([#5021](https://github.com/coco-de/coui/issues/5021)) ([b786ce1](https://github.com/coco-de/coui/commit/b786ce1795ecc9061dabd4cd156f198af3b117d0))

## [3.0.0](https://github.com/coco-de/coui/compare/coui_mcp-v2.0.1...coui_mcp-v3.0.0) (2026-08-31)


### ⚠ BREAKING CHANGES

* **deps:** #4439 — Flutter 3.47.0 · jaspr 0.23.4 로 툴체인 상향 ([#4440](https://github.com/coco-de/coui/issues/4440))

### 기타

* **deps:** [#4439](https://github.com/coco-de/coui/issues/4439) — Flutter 3.47.0 · jaspr 0.23.4 로 툴체인 상향 ([#4440](https://github.com/coco-de/coui/issues/4440)) ([a033bed](https://github.com/coco-de/coui/commit/a033beda885234867322886211f342e03e93ea41))

## [2.0.1](https://github.com/coco-de/coui/compare/coui_mcp-v2.0.0...coui_mcp-v2.0.1) (2026-08-12)


### 버그 수정

* **coui_mcp:** pub workspace 미등록으로 인한 MCP 서버 부팅 실패 및 리소스 URI 파싱 버그 수정 ([#3782](https://github.com/coco-de/coui/issues/3782)) ([1a241e8](https://github.com/coco-de/coui/commit/1a241e8287a443dd1a31015a0679a57afc510c92))
* **parity:** 문서↔코드 · Flutter↔Web 드리프트 실측 수정 + 게이트 4종 ([#3440](https://github.com/coco-de/coui/issues/3440)) ([3953ef5](https://github.com/coco-de/coui/commit/3953ef58f8d3e60ae07a33db9fe2295077ab3992))

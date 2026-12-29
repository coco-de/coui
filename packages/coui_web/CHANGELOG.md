Earlier releases are available in the [changelog archive](https://github.com/coco-de/coui/blob/main/docs/changelog/coui_web.md).

## Unreleased

- Leave composing key events to the IME in `Command` so confirming a candidate does not run the highlighted command (#12).
- Ignore NumberTicker's queued initial animation after disposal while preserving its active interpolation and public API (#6553).
- Keep disabled ColorPicker panels visible while blocking keyboard and pointer edits, preserving external color/history updates and ignoring late eyedropper results after disable or disposal (#6548).
- Hide ColorPicker's eyedropper on unsupported hosts after client initialization, preserving initial SSR and supported-host output (#6543).
- Let both non-flip Swap faces reserve their natural size and share the clickable region, with parent constraints and caller CSS priority preserved (#6487).
- feat: opt-in adaptive AppBar action rails through Scaffold, shared glass capsules, physical safe-area detection and mixed text/icon groups.

## Unreleased

- The floating liquid-glass `NavigationBar` (bar and rail) grows by 3 % while its lens is held or still travelling, through the CSS `scale` and `transform-origin` of the bar, about the same point and on the same spring as Flutter. The runtime measures the bar as it is drawn and places the lens and reads the finger in the bar as it is laid out, so the lens stays on its destination while the bar is grown. Reduced motion keeps the bar at rest.
- `CoUIWeb` states a page transition in the document head: a page opened by a link rises into place while it fades in, and a step back plays the page left sinking and fading over the page returned to — the motion and timing Flutter uses, from `CorePageTransitionStyle`. It reaches server-rendered and pre-built pages navigated as documents; a reduced-motion request, or both durations at zero, turns it off. While it plays Chrome sends clicks to the document, so the page takes clicks again when it ends. Adds `resolvePageTransitionRules` / `ResolvedPageTransitionRules`.
- Add `FoldScope.of(context)`: `CoUIWeb` reads the browser's viewport segments and its posture media query (Chromium) and publishes them through the shared `CoreFoldLayout` rule, so a page reads the same segments, kind and posture as Flutter. A browser reports segments only while the fold splits the page, so a seamless screen lying flat reads as no fold; Safari and Firefox report none.
- On a screen a fold splits, the `Dialog` panel opens in one segment — the one at the top of the reading start, where Flutter's dialog route opens it — centred on it and sized by it through `env(viewport-segment-*)`.
- The `Dialog` panel's width, its 640 cap and its height cap now take in its padding and border (`box-sizing: border-box`), as Flutter's do: it was 48 px wider than its Flutter twin on a wide page and ran past a narrow one.
- Add `IndexedSwitcher`: every child stays in the document in one grid cell, hidden slots are `inert` and `visibility: hidden`, and the switch is a CSS fade through on the `--coui-duration-*` variables, so a reduced-motion request makes it instant.
- Draw a FadeScroll at its start before its measurer runs: the leading edge no longer fades on first paint, matching Flutter's settled viewport, while the trailing fade stays (#6131).
- Centre the Accordion chevron on its trigger row and turn it about its own centre, as Flutter does; the icon sat on the label's text line and rotated about that line, 1.5px off in both states (#6131).
- State `--coui-stroke-width-1_5` as 1px below a 2x screen and 1.5px from 2x up, in the same media rule as the hairline, so every browser and every non-border use of the step agree with Flutter's frame (#6131).
- Draw every text line box on a whole pixel, the box Flutter's text engine lays each line out in, so text stacks to the same height on both platforms; role classes and inline line heights round, and the multiplier still reaches text that changes only its size (#6131).
- Reserve the caret room Flutter's selectable text keeps after its glyphs on SelectableText and CodeSnippet, so both are as wide as their Flutter twins (#6131).
- Let the FileInput drop zone fill its clickable host when a caller supplies a width, while preserving intrinsic sizing without a width (#6131).
- Keep dashed and dotted SVG corners on the existing radius token path so Frame, Button, OutlinedContainer, FileInput, and ColorPicker follow the active surface geometry (#6131).
- Preserve explicit updates, repeated settlements, and reuse of the public DrawerScrubController across Drawer mounts while ignoring late input from cancelled Swiper gestures.
- Match Loading.bar's full-cycle easing and sine motion to Flutter, and keep Swiper pointer tracking alive through the modal inert backdrop with complete gesture cleanup (#6294, #6296).
- Paint the Tabs underline inside its existing height, keep responsive columns content-sized unless stretched, and preserve selected ToggleGroup label weight when disabled (#6288, #6290, #6292).
- Draw the Loading spinner's existing Core arc from noon with round caps, matching Flutter without changing its public API (#6293).
- Add optional `NumberInput.errorText`, expose TextField error state on the actual input with `aria-invalid`, and localize Calendar navigation names.
- Preserve TextField placeholder typography independently of its value, including body hints over code values (#6275).
- Keep Toast content beside its icon, let Accordion follow parent width constraints, and restore the icon-only navigation rail's Core minimum width (#6274, #6276, #6277).

## [0.208.0](https://github.com/coco-de/coui/compare/coui_web-v0.207.0...coui_web-v0.208.0) (2026-12-29)


### 기능

* **chip:** 라벨 뒤에 흐린 숫자를 두는 count 를 더한다 ([#436](https://github.com/coco-de/coui/issues/436)) ([c39fe86](https://github.com/coco-de/coui/commit/c39fe867ddd465cc69f0c8ef89bb110d7680593f))
* **tabs:** 탭 라벨 뒤에 숫자만 두는 count 를 더한다 ([#435](https://github.com/coco-de/coui/issues/435)) ([34cba9c](https://github.com/coco-de/coui/commit/34cba9cc2e54c26b9f47f869d63106761a0c307b))

## [0.207.0](https://github.com/coco-de/coui/compare/coui_web-v0.206.0...coui_web-v0.207.0) (2026-12-27)


### 기능

* **layout:** ✨ StepItem 끝에 단추를 두고 긴 제목을 줄바꿈할 수 있게 한다 ([#431](https://github.com/coco-de/coui/issues/431)) ([a9fb6b7](https://github.com/coco-de/coui/commit/a9fb6b7dc1e4d8c2a3f38e5defb10d2d5b513cc0)), closes [#430](https://github.com/coco-de/coui/issues/430)

## [0.206.0](https://github.com/coco-de/coui/compare/coui_web-v0.205.0...coui_web-v0.206.0) (2026-12-25)


### 기능

* **chip:** 라벨을 크기별 Label 역할(Medium)로 되돌린다 ([#384](https://github.com/coco-de/coui/issues/384)) ([f8af2dc](https://github.com/coco-de/coui/commit/f8af2dcec55537e53105fea0c4218111bdd1c676))
* **core:** FormField 를 lg 로 고르면 도움말 · 오류 · 글자 수도 14 로 그린다 ([#416](https://github.com/coco-de/coui/issues/416)) ([f599e04](https://github.com/coco-de/coui/commit/f599e049ed484c7e94feb19226a6e20ae09be649))
* **core:** 칩의 뒤 여백이 끝에 놓인 것을 따르고 지우기를 키운다 ([#424](https://github.com/coco-de/coui/issues/424)) ([27ba5c8](https://github.com/coco-de/coui/commit/27ba5c88686063f7506403b8add942299d3ded87))
* **navigation-bar:** 하단 탭바에 낮은 높이 단계 sm 을 더한다 ([#385](https://github.com/coco-de/coui/issues/385)) ([2f39ebc](https://github.com/coco-de/coui/commit/2f39ebc6121695b4f3cca69ddafeea3f9729148c))
* **overlay:** ✨ CoachMark 를 더하고 StepItem 에 카드형 · 번호 · 설명을 둔다 ([#428](https://github.com/coco-de/coui/issues/428)) ([47587e9](https://github.com/coco-de/coui/commit/47587e9a964612300cad32e4f15fdbb98fa71c19)), closes [#427](https://github.com/coco-de/coui/issues/427)


### 버그 수정

* **core:** NavigationBar sm 바의 위 여백을 10, 아래 여백을 4로 늘린다 ([#391](https://github.com/coco-de/coui/issues/391)) ([4f9896e](https://github.com/coco-de/coui/commit/4f9896ed322a9e49e894475ad73ddb5205e19818))
* **core:** NavigationBar sm 하단 바의 라벨을 12로 키운다 ([#421](https://github.com/coco-de/coui/issues/421)) ([fa210e5](https://github.com/coco-de/coui/commit/fa210e58856335982fa4075b89a06f584b0bb0c0))
* **core:** NavigationBar 하단 바 항목의 최대 폭을 128로 늘린다 ([#418](https://github.com/coco-de/coui/issues/418)) ([b353d90](https://github.com/coco-de/coui/commit/b353d905ec75d003c42022c99bb765723ffe49f4))
* **form:** 체크박스와 라디오를 라벨 첫 줄에 맞춘다 ([#426](https://github.com/coco-de/coui/issues/426)) ([f2efa02](https://github.com/coco-de/coui/commit/f2efa02b081152e6d11b0e5766af684a26affc99))

## [0.205.0](https://github.com/coco-de/coui/compare/coui_web-v0.204.0...coui_web-v0.205.0) (2026-12-16)


### ⚠ BREAKING CHANGES

* **core:** `ResolvedColorScheme` 생성자에 `infoContainerSubtle` · `infoContainerOutline` 등 8개 슬롯이 필수로 들어가고, `CouiStatusRamp` 생성자에 `s50` · `s150` · `s850` 이 필수로 들어간다(직접 만드는 코드는 `CouiStatusRamp.derive` 로 바꾸면 세 단계를 규칙대로 채운다). 두 슬롯을 적지 않은 `CoreColorScheme` 은 바탕이 자기 `{tone}Container`, 테두리가 `outlineVariant` 로 떨어진다. Alert 톤 variant 와 `weak` Banner 의 바탕 · 아이콘 색이 바뀌고 테두리가 생기므로, 같은 모습을 유지하려면 `alertStyle` · `bannerStyle` 로 예전 값을 적는다.

### 기능

* **button:** outline · ghost 의 아이콘이 쉴 때 글자보다 한 톤 연하다 ([#373](https://github.com/coco-de/coui/issues/373)) ([053a2cd](https://github.com/coco-de/coui/commit/053a2cd7c929a49f74a0b61128c1692658639f39))
* **core:** 상태 알림을 연한 바탕 · 테두리 · 아이콘 색으로 나눈다 ([#372](https://github.com/coco-de/coui/issues/372)) ([c0f3149](https://github.com/coco-de/coui/commit/c0f3149285ec034528247944fa868919048d0423))
* **stat:** 값과 변동을 고정폭 숫자로 그린다 ([#371](https://github.com/coco-de/coui/issues/371)) ([9a060ac](https://github.com/coco-de/coui/commit/9a060acec6a8d452bed1062e9055872ed4aa4bea))

## [0.204.0](https://github.com/coco-de/coui/compare/coui_web-v0.203.0...coui_web-v0.204.0) (2026-12-16)


### ⚠ BREAKING CHANGES

* **core:** `ResolvedColorScheme` 생성자에 `warningSolid` · `onWarningSolid` 가 필수로 들어간다. 직접 만드는 코드는 두 값을 함께 넘긴다(옛 모습은 `warningSolid: warning, onWarningSolid: onWarning`). `copyWith(warning: …)` 로 경고 색만 바꾸던 앱은 진한 배지 · 배너 · 말풍선이 더는 따라오지 않으므로 `warningSolid` 도 함께 바꾼다. `warningSolid` 를 적지 않은 `CoreColorScheme` 은 자기 `warning` · `onWarning` 을 쓴다.
* **toast:** Toast 의 action 이 plain 이 아닌 Button 이면 더는 inverseOnSurface 글자색을 덮어쓰지 않고 페이지와 반대 밝기로 그린다. 이 버튼에 inverseOnSurface 같은 색을 직접 준 앱은 그 색을 뺀다. 액션의 누르는 영역도 기본 44 로 넓어지며, 이전처럼 그린 크기만 누르게 하려면 actionTouchTargetSize 에 0 을 준다.

### 기능

* **core:** 진한 경고 바탕에 전용 색 warningSolid 를 쓴다 ([#342](https://github.com/coco-de/coui/issues/342)) ([c00fbb0](https://github.com/coco-de/coui/commit/c00fbb0857280873f868f728f0a0036a9efec933))
* **empty-state:** 아이콘 자리에 일러스트를 넣는 슬롯을 더한다 ([#339](https://github.com/coco-de/coui/issues/339)) ([48c2d91](https://github.com/coco-de/coui/commit/48c2d9193a5cfa59f786c55ce96eecc0ffe52fe3))
* **toast:** 액션을 페이지와 반대 밝기로 그리고 높이를 액션 유무와 같게 한다 ([#334](https://github.com/coco-de/coui/issues/334)) ([14ed8a7](https://github.com/coco-de/coui/commit/14ed8a71ddfec8f3380d0f075260f29b88834665))

## [0.203.0](https://github.com/coco-de/coui/compare/coui_web-v0.202.0...coui_web-v0.203.0) (2026-12-14)


### ⚠ BREAKING CHANGES

* **web:** coui_web 은 jaspr ^0.24.0-beta.3 (Dart 3.13 이상)이 필요합니다. Jaspr 0.23 을 쓰는 프로젝트는 coui_web 0.202 에 머뭅니다.

### 기능

* **web:** 💥 coui_web 이 jaspr ^0.24.0-beta.3 을 요구한다 ([332d34d](https://github.com/coco-de/coui/commit/332d34d542bcfbf30a7602a2ee4ecddbfa916c48))


### 버그 수정

* **deps:** 🐛 Flutter 3.50.3 · Dart 3.14.3 기준으로 의존성을 최신 버전으로 올린다 ([d08c4fc](https://github.com/coco-de/coui/commit/d08c4fce9e4ab4a5b91f1970b17f264618ea6996))

## [0.202.0](https://github.com/coco-de/coui/compare/coui_web-v0.201.0...coui_web-v0.202.0) (2026-12-12)


### 기능

* **color-picker:** ✨ 스펙트럼 상자와 hex 입력을 그 자리에 그리는 spectrum 표시 방식 ([#309](https://github.com/coco-de/coui/issues/309)) ([a49ddd6](https://github.com/coco-de/coui/commit/a49ddd660ec1bcbb474bbe09b7ec0b8db66587d0)), closes [#304](https://github.com/coco-de/coui/issues/304)


### 버그 수정

* **sortable:** 🐛 최소 터치 타깃보다 작은 행도 둘레에서 포인터를 받는다 ([#316](https://github.com/coco-de/coui/issues/316)) ([e95a8b2](https://github.com/coco-de/coui/commit/e95a8b2d05cf76df6040d080d02314dad4320b3e)), closes [#315](https://github.com/coco-de/coui/issues/315)

## [0.201.0](https://github.com/coco-de/coui/compare/coui_web-v0.200.0...coui_web-v0.201.0) (2026-12-12)


### 기능

* **context-menu:** ✨ 메뉴를 들린 자식 옆에 붙여 여는 자리를 고른다 ([#310](https://github.com/coco-de/coui/issues/310)) ([ec4e074](https://github.com/coco-de/coui/commit/ec4e074b2c776fb4c3a5d0732ef96067a3a4f722)), closes [#306](https://github.com/coco-de/coui/issues/306)
* **sortable:** ✨ 정렬하지 않는 끝 칸(trailing)과 격자 줄 사이 간격을 둔다 ([#308](https://github.com/coco-de/coui/issues/308)) ([c90a28c](https://github.com/coco-de/coui/commit/c90a28c9d02f02eedc7f65eab03aec716899906f)), closes [#305](https://github.com/coco-de/coui/issues/305)

## [0.200.0](https://github.com/coco-de/coui/compare/coui_web-v0.199.0...coui_web-v0.200.0) (2026-12-12)


### 기능

* **sortable:** ✨ 길게 눌러 집기 · 손잡이 없는 행의 키보드 · 열 격자 ([#299](https://github.com/coco-de/coui/issues/299)) ([004d057](https://github.com/coco-de/coui/commit/004d0572bf17fe7257301440e85dc1e5aaef7f6b)), closes [#282](https://github.com/coco-de/coui/issues/282)
* **toast:** ✨ 글 앞 표시를 스타일에서 아이콘 · 점 · 없음 가운데 고른다 ([#303](https://github.com/coco-de/coui/issues/303)) ([dd32ec9](https://github.com/coco-de/coui/commit/dd32ec9ac407d6efebd10aef95249b785c30613d)), closes [#301](https://github.com/coco-de/coui/issues/301)


### 버그 수정

* **deps:** 🐛 coui_web · coui_flutter 가 릴리스된 coui_core 0.198 을 쓰게 한다 ([#297](https://github.com/coco-de/coui/issues/297)) ([29204c7](https://github.com/coco-de/coui/commit/29204c7bcec6c0be80b00c5ad2cb070e080689c2))
* **menu-item:** 🐛 critical 줄의 앞 아이콘은 적은 leadingIconStyle 색 대신 톤의 전경색으로 그린다 ([#300](https://github.com/coco-de/coui/issues/300)) ([abe4c08](https://github.com/coco-de/coui/commit/abe4c089c32c9b8a17944c620c7d6822def2df19)), closes [#293](https://github.com/coco-de/coui/issues/293)

## [0.199.0](https://github.com/coco-de/coui/compare/coui_web-v0.198.0...coui_web-v0.199.0) (2026-12-12)


### ⚠ BREAKING CHANGES

* **app-bar:** AppBar 의 showDivider 기본값이 true 에서 false 로 바뀌어, 인자 없이 쓴 바는 아래 선을 그리지 않는다. 선이 필요한 화면은 showDivider: true 를 넘긴다. 선 색도 outlineVariant 에서 outlineSubtle 로 옅어진다.

### 기능

* **app-bar:** 아래 선을 기본으로 끄고 제목 · 아이콘 크기를 타이드온스킨 기준으로 바꾼다 ([#262](https://github.com/coco-de/coui/issues/262)) ([a71f272](https://github.com/coco-de/coui/commit/a71f2723e0dc92d8bc5bd7ff9279cc81f1128d61))
* **badge:** label 여백 · 글자를 한 단 키우고 outlined 선을 톤의 40% 로 옅게 한다 ([#260](https://github.com/coco-de/coui/issues/260)) ([853ac7f](https://github.com/coco-de/coui/commit/853ac7fb578d6d7eaa6fd3720acdd1e63bcab164))
* **chip:** 높이 · 여백 · 글자를 타이드온스킨 기준으로 바꾸고 low 선택을 흰 바탕의 진한 선으로 그린다 ([#261](https://github.com/coco-de/coui/issues/261)) ([694dc61](https://github.com/coco-de/coui/commit/694dc6106483dcd7aab113e4fbf3744a4d0a735e))
* **menu-item:** ✨ leadingIconStyle 의 색을 앞 아이콘에 반영한다 ([#285](https://github.com/coco-de/coui/issues/285)) ([ec9368d](https://github.com/coco-de/coui/commit/ec9368d2632c18c554e3d55f74a68febd5e51f6b)), closes [#280](https://github.com/coco-de/coui/issues/280)
* **menu-item:** ✨ 표시를 줄 끝에 두는 markPlacement 와 선택된 라벨의 selectedLabelStyle 을 더한다 ([#286](https://github.com/coco-de/coui/issues/286)) ([283a07c](https://github.com/coco-de/coui/commit/283a07ccc75ef12260a1f729474e65cde75da7e7)), closes [#281](https://github.com/coco-de/coui/issues/281)
* **menu:** ✨ 헤딩의 위 여백을 따로 정하는 labelTopInset 을 더한다 ([#283](https://github.com/coco-de/coui/issues/283)) ([0acd5ae](https://github.com/coco-de/coui/commit/0acd5aecdbe14660b53f944e5abcd533f4495d17)), closes [#279](https://github.com/coco-de/coui/issues/279)
* **popover:** ✨ 패널을 트리거의 가장자리를 따라 옮기는 alignOffset 을 더한다 ([#278](https://github.com/coco-de/coui/issues/278)) ([a6f0429](https://github.com/coco-de/coui/commit/a6f0429d0f0de8efa853aa25cd12ac62e81ca4d8)), closes [#277](https://github.com/coco-de/coui/issues/277)
* **toast:** ✨ 토스트 행동의 누르는 영역을 넓히는 actionTouchTargetSize 를 더한다 ([#274](https://github.com/coco-de/coui/issues/274)) ([a6287ff](https://github.com/coco-de/coui/commit/a6287ff3a45f9b9ae600bc2bb6fd7d4e5435b3a2)), closes [#273](https://github.com/coco-de/coui/issues/273)


### 버그 수정

* **tabs:** 🐛 expand 로 나눈 탭에서 긴 라벨을 한 줄 말줄임표로 줄인다 ([#288](https://github.com/coco-de/coui/issues/288)) ([4fbda70](https://github.com/coco-de/coui/commit/4fbda701ecfc440618c84c8a1f3191850238cbb7)), closes [#287](https://github.com/coco-de/coui/issues/287)

## [0.198.0](https://github.com/coco-de/coui/compare/coui_web-v0.197.1...coui_web-v0.198.0) (2026-12-08)


### 기능

* **parity:** collect Web frame context companions ([895d794](https://github.com/coco-de/coui/commit/895d794221231af29240a91e40c84a516954e824))


### 버그 수정

* **color-picker:** Web 의 선택된 최근 색 칩을 테두리 색으로 표시한다 ([#197](https://github.com/coco-de/coui/issues/197)) ([db3e632](https://github.com/coco-de/coui/commit/db3e632360f65d1c02d9d30cb7853297d061ac13))
* **color-picker:** Web 의 최근 색 칩에서 호버 링을 뺀다 ([#199](https://github.com/coco-de/coui/issues/199)) ([16475dc](https://github.com/coco-de/coui/commit/16475dc791882a4e8a91f2597d31d17f6176e735))
* **core,flutter,web,figma:** FormattedInput 비활성 앞뒤 아이콘 색을 고친다 ([#205](https://github.com/coco-de/coui/issues/205)) ([ab2fb65](https://github.com/coco-de/coui/commit/ab2fb655d656b010d989c669a53db111174ddbfa)), closes [#196](https://github.com/coco-de/coui/issues/196)
* **core,flutter,web,figma:** ObjectInput 칸 폭과 비활성 슬롯 색을 고친다 ([#195](https://github.com/coco-de/coui/issues/195)) ([190967d](https://github.com/coco-de/coui/commit/190967d1952c2582ab1ea9ac33061dbd0a9d03b7))
* **description-card:** 행 앞뒤 아이콘을 크기 단계로 그린다 ([#214](https://github.com/coco-de/coui/issues/214)) ([564e6ee](https://github.com/coco-de/coui/commit/564e6ee8cb337b7966f0911dd62d6472a1192812))
* **docs:** ⌘K 검색에서 키보드 선택 항목 표시 ([#221](https://github.com/coco-de/coui/issues/221)) ([6604bc0](https://github.com/coco-de/coui/commit/6604bc056fa70fb7bdd7b77458497727a7eb1d62))
* **item-picker:** 격자는 고른 칸을 채우고, Flutter 격자 칸을 내용 높이로 바꾼다 ([#201](https://github.com/coco-de/coui/issues/201)) ([fc98e8e](https://github.com/coco-de/coui/commit/fc98e8e0c98fbed793f8eae1a4597ab599ece1e3)), closes [#200](https://github.com/coco-de/coui/issues/200)
* **parity:** correct managed control syntax and format renderer ([484ddc1](https://github.com/coco-de/coui/commit/484ddc1a3e25ba7d8b333186fd76395cf8c97f92))
* **parity:** retain Component in the narrowed fixture import ([b593d5e](https://github.com/coco-de/coui/commit/b593d5e2d6c3f5bfc6229f75c5cb8b139233ebda))
* **rich-editor:** 비활성 편집기의 인용문 · 링크 · 구분선을 비활성 색으로 그린다 ([#193](https://github.com/coco-de/coui/issues/193)) ([fb296bf](https://github.com/coco-de/coui/commit/fb296bf985411de18729311eaf7c980bf8043f70)), closes [#191](https://github.com/coco-de/coui/issues/191)
* **text-field:** 비활성 입력의 앞뒤 칸 아이콘과 글자를 흐리게 한다 ([#194](https://github.com/coco-de/coui/issues/194)) ([d3f8f7c](https://github.com/coco-de/coui/commit/d3f8f7c3b05f4a85bfd8bd6f8123a275944f98a4))
* **toggle-group:** 아이콘 칸의 양쪽 여백을 라벨 칸과 같게 한다 ([#188](https://github.com/coco-de/coui/issues/188)) ([7a90ca0](https://github.com/coco-de/coui/commit/7a90ca097e012bce333e2e8cbf753218293d2c1e))
* **web:** commit Button material effects through its renderer ([9ebda0c](https://github.com/coco-de/coui/commit/9ebda0ccd4b29bfc3ae266d06545d4cc97aab5fc))
* **web:** follow owner declaration conventions without changing tokens ([24ceceb](https://github.com/coco-de/coui/commit/24ceceb977cefdb264fa20ab9ffe8b685e33130a))
* **web:** follow renderer and browser control conventions ([4b23f37](https://github.com/coco-de/coui/commit/4b23f3729c902eef59b7d3be45594243630ff98b))
* **web:** follow surface owner state conventions ([322f08c](https://github.com/coco-de/coui/commit/322f08ccdf1434036c9daa8134f5007d671ed25b))
* **web:** preserve custom Button tag content models ([b6588c4](https://github.com/coco-de/coui/commit/b6588c4be1583f282dbc60e9808e5115f3803d7d))
* **web:** recognize authored surface boundaries in SSR markup ([1bb604a](https://github.com/coco-de/coui/commit/1bb604af1f64d1d9d61c0a1aae01cbae4996cee7))
* **web:** render managed surface effects through normal component state ([addcbfe](https://github.com/coco-de/coui/commit/addcbfe99d62a275242e40132163b29af87d906f))


### 리팩터링

* **web:** acknowledge surface commits as one operation ([f4187d0](https://github.com/coco-de/coui/commit/f4187d0154b1a17b8f34d75339eb9936ae6adb3a))
* **web:** bind deferred surface lookup outside constructor scope ([3419a32](https://github.com/coco-de/coui/commit/3419a32ee958615c45eedb8f693cecbbb5746451))
* **web:** declare Button surface ownership in its renderer ([93732e7](https://github.com/coco-de/coui/commit/93732e70a3dd22d22d4008f75a346341f61bcdaf))
* **web:** isolate surface owner state for direct unit checks ([ff2ac07](https://github.com/coco-de/coui/commit/ff2ac075f81977f54cb3cb5d398b9639e0ddc5c8))
* **web:** preserve caller attributes with normal surface boundaries ([3f44a05](https://github.com/coco-de/coui/commit/3f44a052c9f68f11ab8b99bfb7e1b01c3448f472))
* **web:** share the synchronous surface effect driver ([d60f020](https://github.com/coco-de/coui/commit/d60f020193f320e2dd648657e9ee0addf4643473))

## [0.197.1](https://github.com/coco-de/coui/compare/coui_web-v0.197.0...coui_web-v0.197.1) (2026-12-07)


### 버그 수정

* **docs:** point Miracle Alarm to the US App Store ([#184](https://github.com/coco-de/coui/issues/184)) ([69eec90](https://github.com/coco-de/coui/commit/69eec9000fb2acaf3c3ff46d1bff6ddad8efde9f))

## [0.197.0](https://github.com/coco-de/coui/compare/coui_web-v0.196.0...coui_web-v0.197.0) (2026-12-07)


### ⚠ BREAKING CHANGES

* **mcp:** the documents at coui://docs/llm-guide, coui://docs/quick-reference and coui://docs/common-patterns are replaced. They are in English, cover Flutter and Jaspr in one file, and the patterns show one component at a time, not finished screens. The guide is an index with one line for each component, not an API reference, and its resource is named CoUI Guide for Coding Agents.

### 기능

* **table:** ✨ 데이터 테이블과 페이지 탐색을 지원한다 ([7ace19a](https://github.com/coco-de/coui/commit/7ace19a32b61a0edfd132dbe62975068acd6d964))


### 버그 수정

* **components:** make MultipleChoice one tab stop with the arrow keys of a radio group ([#178](https://github.com/coco-de/coui/issues/178)) ([ea4a624](https://github.com/coco-de/coui/commit/ea4a6248ff220c4f2ef5fe18970b5ca8617e2dd0)), closes [#168](https://github.com/coco-de/coui/issues/168)
* **mcp:** generate the guides the server hands out from the documentation ([#180](https://github.com/coco-de/coui/issues/180)) ([471acd5](https://github.com/coco-de/coui/commit/471acd5164ea2612595bc1adf0ca03227adac52d))


### 문서

* update package guides and showcase Miracle Alarm ([#181](https://github.com/coco-de/coui/issues/181)) ([0ae1f6d](https://github.com/coco-de/coui/commit/0ae1f6d6fa1db3e19b904a397232d38ea8ab4731))

## [0.196.0](https://github.com/coco-de/coui/compare/coui_web-v0.195.0...coui_web-v0.196.0) (2026-12-04)


### 기능

* **mockup:** add progressive blur to the moving foldable pane ([aa14ba3](https://github.com/coco-de/coui/commit/aa14ba3e15efe00ea143c1735a53855ebad0c40b))
* **mockup:** blur the left half of the glass during hinge motion ([1d147ca](https://github.com/coco-de/coui/commit/1d147cab69e5621f04bd04a132d0bfdb8e65d814))
* **mockup:** grade fold blur from the hinge to the moving edge ([b0e91f0](https://github.com/coco-de/coui/commit/b0e91f0bf84a7cd8749b7292d64a9deaaf777a5a))

## [0.195.0](https://github.com/coco-de/coui/compare/coui_web-v0.194.0...coui_web-v0.195.0) (2026-12-02)


### 기능

* **mockup:** 기기 측정 가이드와 iPhone Duo 접힘 프레임 개선 ([#118](https://github.com/coco-de/coui/issues/118)) ([d7b84aa](https://github.com/coco-de/coui/commit/d7b84aae908cc0a7db9f0c2410d827ed9141382a))


### 버그 수정

* **mockup:** preserve foldable hardware and lighting across hinge angles ([#117](https://github.com/coco-de/coui/issues/117)) ([14affda](https://github.com/coco-de/coui/commit/14affda0f79cf400a1c2d6fed84f41a2ca8a715e))
* **mockup:** 유리 단면과 카메라 돌출부를 3D로 투영 ([#115](https://github.com/coco-de/coui/issues/115)) ([a564bf4](https://github.com/coco-de/coui/commit/a564bf405fcd62f5b768d1aeffd4ead86fdd1fef))

## [0.194.0](https://github.com/coco-de/coui/compare/coui_web-v0.193.2...coui_web-v0.194.0) (2026-12-01)


### 기능

* **mockup:** 기기 프로필과 화면 가림 검사를 추가한다 ([#106](https://github.com/coco-de/coui/issues/106)) ([cb7437f](https://github.com/coco-de/coui/commit/cb7437f481d5e1964f2f1f4c0314c773b75ca94a))
* **rich-editor:** 툴바를 한 줄로 두고 넘치면 가로로 스크롤한다 ([#111](https://github.com/coco-de/coui/issues/111)) ([39347d8](https://github.com/coco-de/coui/commit/39347d80e31094ef0999f6cf56837a38b7f35bc2))


### 버그 수정

* **mockup:** Flip을 접는 도중의 시점과 커버 전환 개선 ([#110](https://github.com/coco-de/coui/issues/110)) ([11eae68](https://github.com/coco-de/coui/commit/11eae686a640a1c24304920664c9ac3924e79afa))
* **mockup:** 닫힌 폴더블의 뒤판을 커버 윤곽에 맞춤 ([#108](https://github.com/coco-de/coui/issues/108)) ([89b04a6](https://github.com/coco-de/coui/commit/89b04a6becca74533183c50a6f8612c81c9dfe60))
* **mockup:** 세로·가로 회전에서 폴더블 입체 프레임과 후면 카메라 렌더링 ([#113](https://github.com/coco-de/coui/issues/113)) ([139d039](https://github.com/coco-de/coui/commit/139d039519b29921d86d75c5a94321c4ccdba31d))

## [0.193.2](https://github.com/coco-de/coui/compare/coui_web-v0.193.1...coui_web-v0.193.2) (2026-11-30)


### 버그 수정

* **deps:** align Flutter and Web with released Core ([84b866d](https://github.com/coco-de/coui/commit/84b866d65d7980cc3fb1d408cefb81e4694ca1e0))
* **menu-item:** 선택한 행은 채움 없이 체크 표시로만 구별한다 ([#102](https://github.com/coco-de/coui/issues/102)) ([9257482](https://github.com/coco-de/coui/commit/9257482a0c0329fadf0e227c0e14514bf9fad4e6))
* **menu:** radio 항목의 기본 선택 표시를 체크로 바꾼다 ([#103](https://github.com/coco-de/coui/issues/103)) ([2f6ee51](https://github.com/coco-de/coui/commit/2f6ee518999681738357512638c60cfc28acd4e9))

## [0.193.1](https://github.com/coco-de/coui/compare/coui_web-v0.193.0...coui_web-v0.193.1) (2026-11-30)


### 버그 수정

* **deps:** coui_flutter · coui_web 의 coui_core 제약을 0.193 으로 올린다 ([#99](https://github.com/coco-de/coui/issues/99)) ([4817144](https://github.com/coco-de/coui/commit/4817144f292d0d95e8e5ef78ced3f126b7791ce7))

## [0.193.0](https://github.com/coco-de/coui/compare/coui_web-v0.192.1...coui_web-v0.193.0) (2026-11-30)


### ⚠ BREAKING CHANGES

* **components:** Existing paint getters on 12 components (Button, Alert, Banner, Badge, Chip, Progress, TextField, TextArea, Card, DescriptionCard, Fieldset, Stat) now select their variant, tone or chip color, so code that still compiles can render differently. Use backgroundColor or the linear progress fillColor method to keep the old paint. Affected getters and before/after examples: https://github.com/coco-de/coui/blob/main/docs/migration/semantic-option-chain.md

### 기능

* **components:** add content padding, border and foreground chains ([#64](https://github.com/coco-de/coui/issues/64)) ([b8e13b8](https://github.com/coco-de/coui/commit/b8e13b825dd57963c79dab1ed85f45b4c292c4ae))
* **components:** extend typed style chains to 63 more components ([#65](https://github.com/coco-de/coui/issues/65)) ([499a39a](https://github.com/coco-de/coui/commit/499a39abb57aa6b368f24bf28e938f5a154483aa))
* **components:** 의미 체인과 색상 토큰을 지원하고 Flutter 3.50.1로 검증 ([#58](https://github.com/coco-de/coui/issues/58)) ([79bf0df](https://github.com/coco-de/coui/commit/79bf0df9e856de5511b1f6d3fd4a27ba8e692cd8))
* **fab:** size the action menu with the FAB ([#29](https://github.com/coco-de/coui/issues/29)) ([64a7f56](https://github.com/coco-de/coui/commit/64a7f563b9dc6ab0af49d8bcaf21d46788417dbb))


### 버그 수정

* **card:** respect directional content padding ([b80d620](https://github.com/coco-de/coui/commit/b80d62029884de46efa18a62dc05636b22255c35))
* **card:** respect directional content padding ([c6f5fb5](https://github.com/coco-de/coui/commit/c6f5fb5f9b61557ddb84b282127bba43ad4113ad))
* honor disabled form scope in input actions ([#32](https://github.com/coco-de/coui/issues/32)) ([4056c63](https://github.com/coco-de/coui/commit/4056c6383d3e3a4da786ff843c91241e68987c34))
* **mockup-code:** prevent inherited frame padding ([1c98679](https://github.com/coco-de/coui/commit/1c986799d693c207d3bd71b8621ed3afa6f0ef65))
* **mockup-code:** prevent inherited frame padding ([bf8ef20](https://github.com/coco-de/coui/commit/bf8ef203d3b19571df4d7f923d46d90f6277af92))
* **parity:** bind Tree, MediaQuery and SwipeActions sources ([266993a](https://github.com/coco-de/coui/commit/266993ab4f735c7257822acc7dd53640ad9d8399))


### 문서

* rewrite CoUI readmes around the design site ([#30](https://github.com/coco-de/coui/issues/30)) ([07ed754](https://github.com/coco-de/coui/commit/07ed7548318358cd4357605436e1f5815b1ed07b))

## [0.192.1](https://github.com/coco-de/coui/compare/coui_web-v0.192.0...coui_web-v0.192.1) (2026-11-26)


### 버그 수정

* **release:** keep pub.dev changelogs within size limit ([#1](https://github.com/coco-de/coui/issues/1)) ([8d9d917](https://github.com/coco-de/coui/commit/8d9d9178270bd15f704aa0205bd11f56bcfdff79))

## [0.192.0](https://github.com/coco-de/coui/compare/coui_web-v0.191.0...coui_web-v0.192.0) (2026-11-24)


### ⚠ BREAKING CHANGES

* **core,flutter,web,figma:** `Fieldset` 의 기본 모양이 채운 패널(`filled`)로 바뀌고(모서리 24→16, 테두리 `outline`→`outline-subtle`, 필드 사이 24→16, 범례 가로 여백 8→0), `CoreFieldsetContract` 에 `description` · `variant` getter 가 더해져 계약을 직접 구현하는 코드는 둘을 구현해야 한다.

### 기능

* **core,figma:** Window 스냅 바 · 칸 · 미리보기를 리디자인 사본대로 ([#6646](https://github.com/coco-de/coui/issues/6646)) ([1d82058](https://github.com/coco-de/coui/commit/1d820587ce435f38bb5c7556c8c712a75a13bdce))
* **core,flutter,web,figma:** Fieldset 변형(filled · outlined · plain) · 설명 줄 · 필드 간격 16 · 모서리 16 ([#6668](https://github.com/coco-de/coui/issues/6668)) ([4f26cfb](https://github.com/coco-de/coui/commit/4f26cfb5111e80812e9d891ad8b4d87429dc1ef5))
* **core,flutter,web,figma:** WindowPanel 기본 모양을 리디자인 사본에 맞춘다 ([#6641](https://github.com/coco-de/coui/issues/6641)) ([8d08756](https://github.com/coco-de/coui/commit/8d08756e8e4fd18788a9f7a429450c801d2d1e8d))
* **dialog:** 패널 폭 560 · 280 과 barrier 딤 opacity/scrim 연결 ([#6664](https://github.com/coco-de/coui/issues/6664)) ([f542b35](https://github.com/coco-de/coui/commit/f542b358b694cea2e62430e77e00bfb2e340b0b8))


### 버그 수정

* **core,figma:** WindowPanel 닫기 × 의 평소 색을 리디자인 사본대로 surface-variant 로 ([#6663](https://github.com/coco-de/coui/issues/6663)) ([3c91379](https://github.com/coco-de/coui/commit/3c9137952b5a7d8f041908b048a97b0edb726c7f))
* **web:** 입력 포커스 색을 실제 프레임 테두리에 적용 ([#6648](https://github.com/coco-de/coui/issues/6648)) ([3eda7b0](https://github.com/coco-de/coui/commit/3eda7b0ba17123841c30f858778f4257d93831cb))
* **web:** emit selection and footer focus through paint protocols ([#6629](https://github.com/coco-de/coui/issues/6629)) ([#6638](https://github.com/coco-de/coui/issues/6638)) ([00440fc](https://github.com/coco-de/coui/commit/00440fcd74fb7d7b629ba443b1eb5199ebd77835))
* **web:** TextArea raw 테두리와 disabled 프레임 색상 반영 ([#6670](https://github.com/coco-de/coui/issues/6670)) ([21d59bc](https://github.com/coco-de/coui/commit/21d59bce0014804aac3bb7bf0c7f9f6d06100df1))

## [0.191.0](https://github.com/coco-de/coui/compare/coui_web-v0.190.1...coui_web-v0.191.0) (2026-11-23)


### ⚠ BREAKING CHANGES

* **core,flutter,web,figma:** Stepper 의 현재 단계 원이 indicatorActiveColor 가 아니라 indicatorCurrentColor · indicatorCurrentBorderColor 를 읽고 (기본 surface 채움 + primary 테두리, 번호는 onSurface), connectorMargin · connectorMarginVertical 기본값이 8 · 4 에서 0 으로 바뀐다 — 가로 연결선은 이제 원 양옆의 반쪽 선이라 connectorMargin 은 원과 반쪽 선 사이 여백을 뜻한다. 기존에 indicatorActiveColor 로 현재 단계 채움을 바꿨다면 indicatorCurrentColor 로 옮긴다.
* **core,figma:** Checkbox 의 미선택 박스 테두리와 RadioGroup 의 쉬는 고리가 모든 크기(카드 변형 포함, 비활성 포함)에서 1px 로 그려진다(이전 1.5, RadioGroup xl · xl2 는 2) — 이전 굵기가 필요하면 CoreCheckboxStyle(boxBorderWidth: CoreStrokeWidth.stroke1_5) · CoreRadioGroupStyle(indicatorBorderWidth: …) 로 적는다.
* **phone-input:** initialCountry 와 initialValue 를 적지 않은 PhoneInput 은 대한민국(+82)으로 시작하고, onChanged · 폼 값의 국가 번호도 +82 로 보고된다(예: 5551234567 → +825551234567). 미국을 기본으로 쓰던 앱은 initialCountry: CoreCountry.unitedStates 를 넘긴다.

### 기능

* **app-bar:** adapt glass actions to a foldable right control rail ([#6483](https://github.com/coco-de/coui/issues/6483)) ([5761caa](https://github.com/coco-de/coui/commit/5761caaf6b17bb2801b87e25928c2a87d156ec3f))
* **banner:** 좁으면 버튼 줄을 다음 줄로 내리고 제목을 Medium 으로 둔다 ([#6484](https://github.com/coco-de/coui/issues/6484)) ([cade0e4](https://github.com/coco-de/coui/commit/cade0e4f0561033cb5d54f2c7f6aeb489d9756f4))
* **calendar:** 오늘을 시계에서 읽고 파리티 캡처는 고정한 날짜로 찍는다 ([#6539](https://github.com/coco-de/coui/issues/6539)) ([8f7c5d7](https://github.com/coco-de/coui/commit/8f7c5d755d3a7ec1ac1d424b99ead1e45141a7e8))
* **card-image:** 카드를 테두리 있는 상자로 감싸고 이미지 틀을 각지게 한다 (6503) ([f24d9d7](https://github.com/coco-de/coui/commit/f24d9d7845d3d376880bb5a0207ce8d7a35e1611))
* **chip-group:** 머리를 제목 · 안내 두 줄로 두고 캔버스의 흐림이 칩을 가리지 않게 한다 (6489) ([c136e5b](https://github.com/coco-de/coui/commit/c136e5b8cf2db4ef901e2d8e47a58151ac4ac96e))
* **color-picker:** 트리거를 필드로 그리고 인라인 표시를 더한다 (6508) ([449912d](https://github.com/coco-de/coui/commit/449912dd659547a86343cfa4a162bb432e2fe3d0))
* **command:** 행 여백 · 아이콘 색을 다시 정하고 대화상자 검색 줄에 Esc 키캡을 둔다 (6501) ([a4952fa](https://github.com/coco-de/coui/commit/a4952fa68b64f73b88b59c2268715a309ace4c80))
* **core,figma:** Checkbox · RadioGroup 미선택 테두리를 모든 크기에서 1 로 ([#6551](https://github.com/coco-de/coui/issues/6551)) ([a4416e4](https://github.com/coco-de/coui/commit/a4416e4db9fc0f0748851abd7eed9efaaf4f3e62))
* **core,figma:** StarRating · Star 켜진 별을 primary, 빈 별을 outline-variant 로 ([#6569](https://github.com/coco-de/coui/issues/6569)) ([b1bafe7](https://github.com/coco-de/coui/commit/b1bafe7f7834ea8919ed7229663dcf39ce3fd389))
* **core,flutter,web,figma:** BottomActionBar 에 summaryCompact 배치를 더한다 ([#6589](https://github.com/coco-de/coui/issues/6589)) ([bebf375](https://github.com/coco-de/coui/commit/bebf375ad038e674a58f1f3ffeb753157cfb3664))
* **core,flutter,web,figma:** Link 에 leading · trailing 아이콘 슬롯을 더한다 ([#6595](https://github.com/coco-de/coui/issues/6595)) ([3c9a052](https://github.com/coco-de/coui/commit/3c9a05271657b9e29d68d604582a462b5d8cb537))
* **core,flutter,web,figma:** Menubar 바 · 트리거를 리디자인에 맞춘다 ([#6570](https://github.com/coco-de/coui/issues/6570)) ([b7567dd](https://github.com/coco-de/coui/commit/b7567dd036adba08e4b7675fd451dabb825270a4))
* **core,flutter,web,figma:** PageHeader 의 행동을 제목 줄로 옮긴다 ([#6597](https://github.com/coco-de/coui/issues/6597)) ([8c6c3a8](https://github.com/coco-de/coui/commit/8c6c3a8e183fd8cb55299fa69f94b56ddf1e4cc5))
* **core,flutter,web,figma:** Stepper 현재 단계를 surface 원 + primary 테두리로, 가로는 같은 폭 칸과 반쪽 연결선으로 ([#6571](https://github.com/coco-de/coui/issues/6571)) ([2e32f8c](https://github.com/coco-de/coui/commit/2e32f8cc6203c89d27b2f2994fa454aef8101c77))
* **core,flutter,web:** 서랍 · 토스트 · 팝오버가 접힘선을 넘지 않는다 ([#6605](https://github.com/coco-de/coui/issues/6605)) ([30e1f6f](https://github.com/coco-de/coui/commit/30e1f6f33621e86159f219ba29ee46e2c203c360)), closes [#6602](https://github.com/coco-de/coui/issues/6602)
* **core,flutter,web:** Join 기본 반경 10 · 입력 + 버튼 예제 · 이음매 1px ([#6586](https://github.com/coco-de/coui/issues/6586)) ([89e3e0f](https://github.com/coco-de/coui/commit/89e3e0facc88d2cc9d21e0fa1f5da7efe2bebdba))
* **description-card:** 크기마다 여백 · 모서리 · 행 간격을 두고 enabled 를 더한다 (6500) ([55baaf1](https://github.com/coco-de/coui/commit/55baaf1a12359b51753e0c7bda7aed83e4a9c16d))
* **dock:** 막대를 둥근 판으로 그리고 앱 칸을 가운데로 모은다 (6506) ([3dc4b90](https://github.com/coco-de/coui/commit/3dc4b90a7c350c1b1d83bc175801cb7d75697b80))
* **empty-state:** compact 를 패널 안의 빈 자리답게 조인다 ([#6480](https://github.com/coco-de/coui/issues/6480)) ([704346f](https://github.com/coco-de/coui/commit/704346fc79b45345a7cbb5323a4442893d333931))
* **input-otp:** 칸에 커서를 두고 빈 칸과 채운 칸을 바탕 · 테두리로 가른다 (6495) ([9f66a2b](https://github.com/coco-de/coui/commit/9f66a2bb95eb551ca39ab195fcb881f8f1936175))
* **mockup:** 접힘 각도를 조절하는 MockupFoldable 을 추가한다 ([#6510](https://github.com/coco-de/coui/issues/6510)) ([666ac00](https://github.com/coco-de/coui/commit/666ac00da3eccbb1a32131578428ff9ed7dbc949))
* **option-item:** 선택 항목을 테두리 있는 카드로 그린다 ([#6485](https://github.com/coco-de/coui/issues/6485)) ([93285d6](https://github.com/coco-de/coui/commit/93285d656d3a85f060810e9031a9785974950240))
* **phone-input:** 기본 국가를 대한민국(+82)으로 바꾼다 ([#6494](https://github.com/coco-de/coui/issues/6494)) ([70e3ccd](https://github.com/coco-de/coui/commit/70e3ccd81ea323cb484b5e2dd922e8cd1421a3b9))
* **tracker:** 정상 구간은 옅게, 구간 사이는 4 로 띄운다 ([#6477](https://github.com/coco-de/coui/issues/6477)) ([57ca4d9](https://github.com/coco-de/coui/commit/57ca4d98a842627b6953c1bcc995d03938d55530))


### 버그 수정

* **color-picker:** respect disabled input on both renderers ([#6550](https://github.com/coco-de/coui/issues/6550)) ([7f18d40](https://github.com/coco-de/coui/commit/7f18d4060eae7783742a91df782565242bc17ac1))
* **core,web,figma,docs:** main 의 CI 가드와 테스트를 다시 초록으로 맞춘다 ([#6509](https://github.com/coco-de/coui/issues/6509)) ([882f71c](https://github.com/coco-de/coui/commit/882f71c53aaaf18aa00dd3a4c551b4888e337776))
* **flutter,web:** guard deferred work after component disposal ([#6584](https://github.com/coco-de/coui/issues/6584)) ([ec6fd6a](https://github.com/coco-de/coui/commit/ec6fd6ae7f2c590fdd49b2c6793ab3f8d5b5a155))
* **navigation-bar:** follow only visible outer content scrolling ([#6478](https://github.com/coco-de/coui/issues/6478)) ([5efd1ca](https://github.com/coco-de/coui/commit/5efd1cafb94979c96af9896aee8de4ffaa7413b5))
* **parity:** Web 캡처를 안정화하고 누락된 baseline을 채운다 ([#6542](https://github.com/coco-de/coui/issues/6542)) ([6882d1d](https://github.com/coco-de/coui/commit/6882d1d41c872b6285b5f12d169b5c3d9b21f59a))
* **scaffold:** align adaptive app-bar rails with iPhone Duo ([#6599](https://github.com/coco-de/coui/issues/6599)) ([35786c4](https://github.com/coco-de/coui/commit/35786c4fedce22e45ea6d14f6b85ae1d03999ebb))
* **web:** hide unsupported ColorPicker eyedropper ([#6546](https://github.com/coco-de/coui/issues/6546)) ([57e30c2](https://github.com/coco-de/coui/commit/57e30c22ac7a02a0914eeb2f9c942cb85d44471a))
* **web:** honor zero-duration NumberTicker transitions and preserve idle builders ([#6565](https://github.com/coco-de/coui/issues/6565)) ([b2a4cee](https://github.com/coco-de/coui/commit/b2a4cee517e9e5f7b8644ed0874f97399e0c7be0))
* **web:** ignore NumberTicker startup after disposal ([#6554](https://github.com/coco-de/coui/issues/6554)) ([f065aa9](https://github.com/coco-de/coui/commit/f065aa96ae52d7c54862c611adb77095694a1f32))
* **web:** preserve authored Tag label colors ([#6621](https://github.com/coco-de/coui/issues/6621)) ([49622bb](https://github.com/coco-de/coui/commit/49622bb8e9dd45f4597bb949c0e2c72b085c7738))
* **web:** preserve both non-flip Swap faces in natural layout ([#6499](https://github.com/coco-de/coui/issues/6499)) ([1a856ad](https://github.com/coco-de/coui/commit/1a856ad934b7023a5cfdf42ac86d03068a4fd74f))
* **web:** preserve control opacity scopes and close colors ([#6617](https://github.com/coco-de/coui/issues/6617)) ([54417c1](https://github.com/coco-de/coui/commit/54417c107f87b6444291c9f71eff5b90540c706f))
* **web:** preserve explicit DisclosureBadge label colors ([#6616](https://github.com/coco-de/coui/issues/6616)) ([9372b03](https://github.com/coco-de/coui/commit/9372b033a53f6a5079c5a05e88bfbb26e615c8f1))
* **web:** preserve fractional OverflowMarquee fade lengths ([#6604](https://github.com/coco-de/coui/issues/6604)) ([566b1c5](https://github.com/coco-de/coui/commit/566b1c55ae2a0ff6dfd5b73d787ef0fc5e2b475f))
* **web:** preserve nested feedback text colors ([#6615](https://github.com/coco-de/coui/issues/6615)) ([dabd23f](https://github.com/coco-de/coui/commit/dabd23f1cb5318aea869e8afc497bede48217438))
* **web:** retain raw selection and Command panel colors ([#6609](https://github.com/coco-de/coui/issues/6609)) ([84df6e1](https://github.com/coco-de/coui/commit/84df6e1479b5824fdb94968165d91fec39359a9f))


### 문서

* 문서 시안 반영 뒤 남은 죽은 코드와 사실 오류를 정리한다 ([#6598](https://github.com/coco-de/coui/issues/6598)) ([b57e9d5](https://github.com/coco-de/coui/commit/b57e9d5830cafdb0e6259a73b71a3541146db473))

## [0.190.1](https://github.com/coco-de/coui/compare/coui_web-v0.190.0...coui_web-v0.190.1) (2026-11-19)


### 버그 수정

* **icon:** [#6438](https://github.com/coco-de/coui/issues/6438) preserve the declared square viewport ([#6441](https://github.com/coco-de/coui/issues/6441)) ([6ec4d20](https://github.com/coco-de/coui/commit/6ec4d2078eb9dd3844febec56b41493be54fae91))
* **web:** [#6439](https://github.com/coco-de/coui/issues/6439) forward raw Loading indicator colors ([#6442](https://github.com/coco-de/coui/issues/6442)) ([bad8ebd](https://github.com/coco-de/coui/commit/bad8ebdc8d2c512d216f00c98cb2064f97d51333))
* **web:** compose token Tabs state washes over the selected fill ([#6450](https://github.com/coco-de/coui/issues/6450)) ([ad1ba78](https://github.com/coco-de/coui/commit/ad1ba78e9dc2f7c33b8f5dd41c511cac4b312d38))
* **web:** FormLabel·ValidatorHint 간격을 RTL에서도 유지한다 ([#6423](https://github.com/coco-de/coui/issues/6423)) ([314bd93](https://github.com/coco-de/coui/commit/314bd9321cb56ee7e5dbea741741ef8cbbf74df9))
* **web:** Frame의 기존 image·gradient·color 합성을 복구한다 ([#6433](https://github.com/coco-de/coui/issues/6433)) ([e8f89cd](https://github.com/coco-de/coui/commit/e8f89cd1a1696039feef7a53088d468b8713a5e5))
* **web:** Frame의 clip 우선순위와 소수 정렬 좌표를 보존한다 ([#6430](https://github.com/coco-de/coui/issues/6430)) ([e8ef253](https://github.com/coco-de/coui/commit/e8ef25314a456f9192f9ae9833d0ebc625f89d41))
* **web:** honor raw Tabs state layers with existing motion timing ([#6446](https://github.com/coco-de/coui/issues/6446)) ([64dd884](https://github.com/coco-de/coui/commit/64dd884831f12ee4d39aef9be3263481e94b168e))
* **web:** isolate automatic roving focus owners per Element ([#6445](https://github.com/coco-de/coui/issues/6445)) ([b5a18a2](https://github.com/coco-de/coui/commit/b5a18a24b38481f853cc4770137fa60dfbbd7a5d))
* **web:** isolate DotIndicator state values on rendered dots ([#6449](https://github.com/coco-de/coui/issues/6449)) ([c6690e1](https://github.com/coco-de/coui/commit/c6690e18cd13484a7b33a61806cf7b7938e6bee3))
* **web:** isolate Join child rules and verify real scope remounts ([#6455](https://github.com/coco-de/coui/issues/6455)) ([b6b181a](https://github.com/coco-de/coui/commit/b6b181aafb4375ee2c636b350ae31f36f4a7b3f4))
* **web:** preserve Toggle and Chip backgrounds during state washes ([#6457](https://github.com/coco-de/coui/issues/6457)) ([fab3c99](https://github.com/coco-de/coui/commit/fab3c999e282e63d629cecc2f1adee0a72b70e85))
* **web:** register existing Core opacity utility scale ([#6444](https://github.com/coco-de/coui/issues/6444)) ([0a23b3c](https://github.com/coco-de/coui/commit/0a23b3cc9832beef730c01330b6fee2c832ecef6))

## [0.190.0](https://github.com/coco-de/coui/compare/coui_web-v0.189.0...coui_web-v0.190.0) (2026-11-18)


### 기능

* **navigation-bar:** 하단 바 항목은 96 까지만 늘어나고 남는 폭은 가운데로 모은다 ([#6410](https://github.com/coco-de/coui/issues/6410)) ([e2d2dbf](https://github.com/coco-de/coui/commit/e2d2dbf21ab7e6ae3c05389f11b271dc7ef39889))


### 버그 수정

* **web:** 14종 컴포넌트 스타일을 실제 Element에 귀속한다 ([#6419](https://github.com/coco-de/coui/issues/6419)) ([9364fcb](https://github.com/coco-de/coui/commit/9364fcbe8d1c8c3569bb5ba3e4710a7989cb053e))
* **web:** isolate stateful scopes across ten components ([#6413](https://github.com/coco-de/coui/issues/6413)) ([6d81740](https://github.com/coco-de/coui/commit/6d81740ae3272e60baf1d23c909b8b83e9d8db36))
* **web:** keep compact caption spacing in its fold ([#6414](https://github.com/coco-de/coui/issues/6414)) ([ce6a391](https://github.com/coco-de/coui/commit/ce6a391641bf56337df702035327f5c5fb2cba0a))
* **web:** separate FadeScroll server and client owners ([#6411](https://github.com/coco-de/coui/issues/6411)) ([7fc04b0](https://github.com/coco-de/coui/commit/7fc04b0843bfa893e0ab4cc9b9cd980f826f929e))

## [0.189.0](https://github.com/coco-de/coui/compare/coui_web-v0.188.0...coui_web-v0.189.0) (2026-11-18)


### 기능

* **core,flutter,web:** 본문을 스크롤하면 떠 있는 내비게이션 바가 줄어든다 ([#6400](https://github.com/coco-de/coui/issues/6400)) ([5889bb7](https://github.com/coco-de/coui/commit/5889bb76383b8cee2c0a1c23a6b046d5a4e60747))
* **navigation-bar:** 하단 바(Indicator=color)는 면 없이 색과 굵기로만 선택을 표시한다 ([#6397](https://github.com/coco-de/coui/issues/6397)) ([329f9ea](https://github.com/coco-de/coui/commit/329f9ea83de4c17be99b9b24e9fbfa4d817ba538))


### 버그 수정

* **web:** bind FadeScroll masks to actual overflow and owner state ([#6401](https://github.com/coco-de/coui/issues/6401)) ([9b7d301](https://github.com/coco-de/coui/commit/9b7d30150315df33c88c27197f9c4d8c35b85737))
* **web:** honor existing duration and disabled-color styles ([#6391](https://github.com/coco-de/coui/issues/6391)) ([0b4c49d](https://github.com/coco-de/coui/commit/0b4c49d10969a9daa6028753222c2678e8f6beca))
* **web:** preserve host head assets across CoUI roots ([#6396](https://github.com/coco-de/coui/issues/6396)) ([ce2cda1](https://github.com/coco-de/coui/commit/ce2cda121c98494c10f2f983b15f53772dd168b7))

## [0.188.0](https://github.com/coco-de/coui/compare/coui_web-v0.187.0...coui_web-v0.188.0) (2026-11-18)


### 기능

* **navigation-bar:** 구분선을 연하게, 선택 표시를 항목 전체 네모로 ([#6384](https://github.com/coco-de/coui/issues/6384)) ([2bca2b7](https://github.com/coco-de/coui/commit/2bca2b7a45b43cbed74cbad88d38d1c62951dcfb))

## [0.187.0](https://github.com/coco-de/coui/compare/coui_web-v0.186.0...coui_web-v0.187.0) (2026-11-18)


### 기능

* **core,flutter,web:** 접히는 화면을 두 플랫폼에서 읽고 flip · fold 를 구분한다 ([#6381](https://github.com/coco-de/coui/issues/6381)) ([220c153](https://github.com/coco-de/coui/commit/220c15370a66c44f53d6747d04c1df018074192c))
* **flutter,web:** 리퀴드 글래스 바가 렌즈를 든 동안 캡슐째 부풀고, 유리 대화상자 그림자를 박스 밖에 칠한다 ([#6378](https://github.com/coco-de/coui/issues/6378)) ([6a755a0](https://github.com/coco-de/coui/commit/6a755a02b1ccf104847c7d9371e0524b5f867802))
* **flutter,web:** 새 화면이 열리고 닫힐 때 화면 전환 모션을 넣는다 ([#6373](https://github.com/coco-de/coui/issues/6373)) ([245f3c5](https://github.com/coco-de/coui/commit/245f3c5e8b385387f9b59ae6cffa6dcc625c0508))


### 버그 수정

* **web:** 유리 패널이 열리고 닫히는 동안에도 뒤를 흐리게 유지한다 ([#6382](https://github.com/coco-de/coui/issues/6382)) ([2b1a43f](https://github.com/coco-de/coui/commit/2b1a43f3e0331244ac7bd126b4e6974a2c8b6b79))

## [0.186.0](https://github.com/coco-de/coui/compare/coui_web-v0.185.0...coui_web-v0.186.0) (2026-11-17)


### 기능

* **flutter,web:** 바의 동작을 옆 자리로 나누는 actionsAxis · BarAction 을 추가하고 세로 그룹 아이콘과 레일 툴팁을 맞춘다 ([#6368](https://github.com/coco-de/coui/issues/6368)) ([7d491be](https://github.com/coco-de/coui/commit/7d491be2901b493884259c0601c82f3bfbe03504))
* **flutter,web:** go_router 셸 브랜치 전환에 모션을 주는 IndexedSwitcher 를 더한다 ([#6369](https://github.com/coco-de/coui/issues/6369)) ([da560c1](https://github.com/coco-de/coui/commit/da560c1d9e4a1b02c4c7e61401e063dfa69ba7c9))


### 버그 수정

* **web:** DescriptionCard의 구분선 간격과 행 상태를 보존한다 ([#6361](https://github.com/coco-de/coui/issues/6361)) ([d551700](https://github.com/coco-de/coui/commit/d5517009091e44620e02d3dd32483ca1b559e479))

## [0.185.0](https://github.com/coco-de/coui/compare/coui_web-v0.184.1...coui_web-v0.185.0) (2026-11-17)


### ⚠ BREAKING CHANGES

* **flutter,web:** 리퀴드 글래스 아래의 `NavigationBar(mode: rail)` 이 화면 가장자리에 붙은 판이 아니라 둘레 여백 8 의 떠 있는 캡슐로 그려지고, 라벨을 숨기며(`labelMode` 기본값 `none`), 아이콘 뒤 알약 대신 렌즈로 선택을 표시한다(`indicator` 기본값 `color`). 라벨과 알약은 `labelMode: .all` · `indicator: .fill` 을 직접 주면 돌아온다. 붙은 판 모양으로 되돌리는 값은 없고, 그 바에만 `navigationBarStyle.surfaceStyle: .defaultStyle` 을 주면 유리 재질 없이 붙은 레일로 그려진다.

### 기능

* **flutter,web:** 리퀴드 글래스 레일을 세로 탭 바 캡슐로 그리고 ToolbarGroup 에 세로 방향을 추가한다 ([#6359](https://github.com/coco-de/coui/issues/6359)) ([ef3c25d](https://github.com/coco-de/coui/commit/ef3c25d58d321353df73c3fa8a59040402bb7e6b))


### 버그 수정

* DescriptionCard의 기존 제목 스타일 설정을 양 플랫폼에 반영한다 ([#6356](https://github.com/coco-de/coui/issues/6356)) ([6b18d85](https://github.com/coco-de/coui/commit/6b18d85de9f445ddd1fefe50804dc7be7af00b07))

## [0.184.1](https://github.com/coco-de/coui/compare/coui_web-v0.184.0...coui_web-v0.184.1) (2026-11-17)


### 버그 수정

* 1배 화면에서 1.5px 선(꺼진 체크박스 · 라디오 틀)을 두 플랫폼 모두 1px 로 그린다 ([#6351](https://github.com/coco-de/coui/issues/6351)) ([db1917e](https://github.com/coco-de/coui/commit/db1917e88cda4bb8b7d19407441b04e597711bc6))
* **web:** 가로 스크롤 목록의 첫 화면에서 앞쪽을 흐리지 않는다 ([#6349](https://github.com/coco-de/coui/issues/6349)) ([8dace57](https://github.com/coco-de/coui/commit/8dace578bbce57171dad98a5937803c29b66a403))
* **web:** 아코디언 꺾쇠를 제 자리에서 가운데에 놓고 제 중심으로 돌린다 ([#6350](https://github.com/coco-de/coui/issues/6350)) ([799cad4](https://github.com/coco-de/coui/commit/799cad4a59201f9e4933aa35011d87c4e9932ef4))

## [0.184.0](https://github.com/coco-de/coui/compare/coui_web-v0.183.3...coui_web-v0.184.0) (2026-11-17)


### ⚠ BREAKING CHANGES

* **glass:** liquid_glass_widgets 1.17.4 반영 — SwitchField 는 콜백이 없으면 비활성 · Flutter 3.50.0 · Jaspr 0.24 베타 선 상향 ([#6339](https://github.com/coco-de/coui/issues/6339))

### 버그 수정

* 파리티 공통 계약 복구와 Loading 주기 갱신 ([#6343](https://github.com/coco-de/coui/issues/6343)) ([6db2278](https://github.com/coco-de/coui/commit/6db2278fdd5a8178502207a7bb8b7cd03f29bc7f))
* **glass:** liquid_glass_widgets 1.17.4 반영 — SwitchField 는 콜백이 없으면 비활성 · Flutter 3.50.0 · Jaspr 0.24 베타 선 상향 ([#6339](https://github.com/coco-de/coui/issues/6339)) ([127e88d](https://github.com/coco-de/coui/commit/127e88df1ae78776ac4f4b60d3cf3ecbf820f93f))

## [0.183.3](https://github.com/coco-de/coui/compare/coui_web-v0.183.2...coui_web-v0.183.3) (2026-11-17)


### 버그 수정

* **web:** 글줄 상자를 Flutter 처럼 정수 픽셀로 그린다 ([#6336](https://github.com/coco-de/coui/issues/6336)) ([7819bc1](https://github.com/coco-de/coui/commit/7819bc1209f4c0e0c6614b782cffc9cec355a29b))
* **web:** preserve Kbd interior minimum outside its border ([#6333](https://github.com/coco-de/coui/issues/6333)) ([887f2a3](https://github.com/coco-de/coui/commit/887f2a364a0ff2d63514da8c6f3403b0276f57fa))
* **web:** propagate FileInput host width to its drop zone ([#6330](https://github.com/coco-de/coui/issues/6330)) ([c2ad35f](https://github.com/coco-de/coui/commit/c2ad35fc14730184ce65c2335c3b619f5e8170f2))

## [0.183.2](https://github.com/coco-de/coui/compare/coui_web-v0.183.1...coui_web-v0.183.2) (2026-11-16)


### 버그 수정

* **frame,parity:** 점선 테두리와 텍스트 측정 정합성 수정 ([#6318](https://github.com/coco-de/coui/issues/6318)) ([57bd843](https://github.com/coco-de/coui/commit/57bd843314a31e6b254ee44cbf120a51822e2079))

## [0.183.1](https://github.com/coco-de/coui/compare/coui_web-v0.183.0...coui_web-v0.183.1) (2026-11-16)


### 버그 수정

* **core:** 한 플랫폼만 읽던 Style 값을 두 플랫폼이 같이 읽는다 ([#6325](https://github.com/coco-de/coui/issues/6325)) ([1765df9](https://github.com/coco-de/coui/commit/1765df948ccc01e12f75020911bdd856fa176655)), closes [#6323](https://github.com/coco-de/coui/issues/6323)

## [0.183.0](https://github.com/coco-de/coui/compare/coui_web-v0.182.0...coui_web-v0.183.0) (2026-11-16)


### 기능

* **core,flutter,web:** Web CodeSnippet 이 JSON · YAML · SQL 을 Flutter 와 같은 문법으로 칠한다 ([#6309](https://github.com/coco-de/coui/issues/6309)) ([9c6a167](https://github.com/coco-de/coui/commit/9c6a16709231cdc2da494b67728c27315f712f5f))


### 버그 수정

* **parity:** 캡처 조건과 Web 렌더·애니메이션·스와이프 결함 수정 ([#6297](https://github.com/coco-de/coui/issues/6297)) ([0459dd7](https://github.com/coco-de/coui/commit/0459dd702f2a66aa2c68b2046ab2c5c97f9e65dc))
* **web:** CodeSnippet 이 싣지 않은 문법의 mode 를 Dart 문법으로 칠하지 않는다 ([#6303](https://github.com/coco-de/coui/issues/6303)) ([e5a4219](https://github.com/coco-de/coui/commit/e5a4219c82629cce76ff115531d0129b62b1c3ea))

## [0.182.0](https://github.com/coco-de/coui/compare/coui_web-v0.181.0...coui_web-v0.182.0) (2026-11-13)


### 기능

* **core:** Tabs underline 바탕선을 outlineSubtle 로 ([#6299](https://github.com/coco-de/coui/issues/6299)) ([6df0835](https://github.com/coco-de/coui/commit/6df08354e07007935b8a115a0669069fa608eb06))
* **core:** Toggle 꺼짐 핸들을 흰색으로, 핸들에 연한 기본 그림자 ([#6286](https://github.com/coco-de/coui/issues/6286)) ([15b87c1](https://github.com/coco-de/coui/commit/15b87c1f47b78148bd3dc52e73e645aa82d4615b))
* **core:** Toggle 비활성 꺼짐 핸들도 흰색으로 ([#6295](https://github.com/coco-de/coui/issues/6295)) ([1e129bb](https://github.com/coco-de/coui/commit/1e129bb552514954cc1b34af2f164655d3fcd2ed))
* **flutter,web:** AppBar 가운데 제목을 양옆 같은 폭 사이 바 가운데에 둔다 ([#6301](https://github.com/coco-de/coui/issues/6301)) ([e3ab376](https://github.com/coco-de/coui/commit/e3ab376d333ad5c8364e7021e9daad6d41c61a23))


### 버그 수정

* **flutter,web:** 남은 파리티 결함과 캡처 입력 차이를 바로잡는다 ([#6284](https://github.com/coco-de/coui/issues/6284)) ([b5ed390](https://github.com/coco-de/coui/commit/b5ed3907f36b7c0ad7d2ecfac2ad0b72040d75df)), closes [#6274](https://github.com/coco-de/coui/issues/6274) [#6275](https://github.com/coco-de/coui/issues/6275) [#6276](https://github.com/coco-de/coui/issues/6276) [#6277](https://github.com/coco-de/coui/issues/6277) [#6278](https://github.com/coco-de/coui/issues/6278) [#6280](https://github.com/coco-de/coui/issues/6280) [#6281](https://github.com/coco-de/coui/issues/6281) [#6282](https://github.com/coco-de/coui/issues/6282)
* **flutter,web:** defer scrollbar layout reports and repair Web geometry guards ([#6270](https://github.com/coco-de/coui/issues/6270)) ([b4f24d2](https://github.com/coco-de/coui/commit/b4f24d2fde9a1519cd927da9954e6f30470ad5b0)), closes [#6268](https://github.com/coco-de/coui/issues/6268)
* **time-picker:** 세그먼트 숫자를 headlineMedium 으로 줄이고 텍스트 스타일을 붙인다 ([#6262](https://github.com/coco-de/coui/issues/6262)) ([a0752eb](https://github.com/coco-de/coui/commit/a0752eb3d972b20616b4c3ccc4f9029b42cac57a))
* **web:** Dock 막대가 리셋 없는 페이지에서도 Core 최소 높이를 지키고, 낡은 파리티 프로브 단언 넷을 맞춘다 ([#6265](https://github.com/coco-de/coui/issues/6265)) ([8ebb4d4](https://github.com/coco-de/coui/commit/8ebb4d41cafa26884643af1d1c3e4b1cdd605e36)), closes [#6247](https://github.com/coco-de/coui/issues/6247)

## [0.181.0](https://github.com/coco-de/coui/compare/coui_web-v0.180.1...coui_web-v0.181.0) (2026-11-12)


### 기능

* **banner:** 상태 면 위 버튼의 상태 레이어를 버튼 모양으로 넓힌다 ([#6235](https://github.com/coco-de/coui/issues/6235)) ([daec939](https://github.com/coco-de/coui/commit/daec93939427286adfbf30493efdfab5289a50ef))


### 버그 수정

* **banner,toast:** 닫기 x 글리프를 md 정사각 버튼의 18 로 맞춘다 ([#6257](https://github.com/coco-de/coui/issues/6257)) ([faba2a7](https://github.com/coco-de/coui/commit/faba2a732bdf2904ed38cfd2d43b4ad45f024450))
* **banner,toast:** 액션 여백 plain 전용 · Toast 닫기 40 원 · 정사각 닫기 글리프 ✓→✕ ([#6246](https://github.com/coco-de/coui/issues/6246)) ([69ad40d](https://github.com/coco-de/coui/commit/69ad40dc48d4928c48d888a081c4f6df8e64c626))
* **core,flutter,web,figma:** SidebarItem 비활성 행의 trailing 글리프가 비활성 색을 따른다 (Part of [#6008](https://github.com/coco-de/coui/issues/6008)) ([#6230](https://github.com/coco-de/coui/issues/6230)) ([ffc44c7](https://github.com/coco-de/coui/commit/ffc44c77953fb2585fb269d56b130643362fef02))
* **toast:** 닫기 버튼을 토스트 높이의 가운데에 놓는다 ([#6249](https://github.com/coco-de/coui/issues/6249)) ([49079fb](https://github.com/coco-de/coui/commit/49079fbd9958a9d2d973918d343ffef67f49093d))
* **web:** 잘림 호스트의 투명 테두리를 패딩으로 접어 liquidGlass 띠가 모든 엔진에서 바깥 가장자리에 닿게 한다 ([#6217](https://github.com/coco-de/coui/issues/6217)) ([#6221](https://github.com/coco-de/coui/issues/6221)) ([a1b3a26](https://github.com/coco-de/coui/commit/a1b3a266268bf8b782846e997a874662ae3ea43e))

## [0.180.1](https://github.com/coco-de/coui/compare/coui_web-v0.180.0...coui_web-v0.180.1) (2026-11-11)


### 버그 수정

* **tabs:** center underline labels in the full tab height ([#6228](https://github.com/coco-de/coui/issues/6228)) ([dd2eef8](https://github.com/coco-de/coui/commit/dd2eef822f8ce934562416541adc019d063aa1a6))

## [0.180.0](https://github.com/coco-de/coui/compare/coui_web-v0.179.0...coui_web-v0.180.0) (2026-11-11)


### ⚠ BREAKING CHANGES

* **rich-editor:** `CoreRichEditorContract` 에 추상 getter `showSelectionToolbar` 가, `CoUILocalizations`/`CouiLocalizations` 에 `richEditorSelectionToolbar` 가 늘어 이들을 직접 구현한 클래스는 멤버를 추가해야 하고, 기본값이 켬이라 `RichEditor` 는 글자를 선택하면 서식 툴바를 띄운다 — 예전 동작은 `showSelectionToolbar: false`.

### 기능

* **button:** 상태 면 위 plain 버튼에 상태 레이어를 실어 hover 를 보인다 ([#6222](https://github.com/coco-de/coui/issues/6222)) ([d494fb6](https://github.com/coco-de/coui/commit/d494fb65cc1cda5dca284d08060c0c6b8d57e5c1))
* **core,flutter,web,docs:** Filter 폭 채우기(fillWidth) — 트랙이 부모 폭을 채우고 칸이 그 폭을 똑같이 나눈다 ([#6156](https://github.com/coco-de/coui/issues/6156)) ([824a4ae](https://github.com/coco-de/coui/commit/824a4ae887b566db501f808ad67227ae1661a7ce)), closes [#6155](https://github.com/coco-de/coui/issues/6155)
* **core,flutter,web,figma:** 도크 위쪽 구분선 굵기를 Style 필드 borderWidth 로 올리고 Web 이 그 폭을 띠에 알린다 ([#6165](https://github.com/coco-de/coui/issues/6165)) ([#6206](https://github.com/coco-de/coui/issues/6206)) ([706bee3](https://github.com/coco-de/coui/commit/706bee382380b776fef4ec46ec1aa8f8119e3c68))
* **core,flutter,web,figma:** RichEditor 목록 들여쓰기를 Style 필드 listIndent 로 올린다 ([#6169](https://github.com/coco-de/coui/issues/6169)) ([5c62444](https://github.com/coco-de/coui/commit/5c6244414d2be6d9fda7997ea79f1522f711b188)), closes [#6164](https://github.com/coco-de/coui/issues/6164)
* **core,flutter,web,figma:** TimePicker 편집 칸에 안쪽 테두리를 두고 FileInput 끌어다 놓기 테두리를 실선으로 그린다 ([#6208](https://github.com/coco-de/coui/issues/6208)) ([68db01a](https://github.com/coco-de/coui/commit/68db01aabfa662d4fa1f99e43f8f180b1f114b5b))
* **core:** CoUI 기본 팔레트를 무채색 neutral 로 — primary 프리미티브 제거 ([#6143](https://github.com/coco-de/coui/issues/6143)) ([b982b93](https://github.com/coco-de/coui/commit/b982b932a6c4a9975c66ec993ecd7879df205e30))
* **figma:** 캔버스 예시 글자를 디자이너 확정 대조표대로 한국어로 ([#6120](https://github.com/coco-de/coui/issues/6120)) ([8bbf118](https://github.com/coco-de/coui/commit/8bbf1184e6ee8531aa6306e64da723b896608d29))
* **i10n:** 한국어 컴포넌트 문구를 해요체로 맞춘다 ([#6117](https://github.com/coco-de/coui/issues/6117)) ([9a5ea11](https://github.com/coco-de/coui/commit/9a5ea11f7ac657f641e7e9fb64f40aa99cbd4ebc))
* **rich-editor:** 선택 영역 위에 뜨는 서식 툴바 RichEditorSelectionToolbar · showSelectionToolbar (리디자인 PR B) ([#6110](https://github.com/coco-de/coui/issues/6110)) ([7948887](https://github.com/coco-de/coui/commit/79488874f433ccfa4e301faa101ce9421ab1d8cf))


### 버그 수정

* **core,figma:** 아이콘에 쓰인 테두리 토큰 둘을 콘텐츠 토큰으로 바로잡는다 (Part of [#6008](https://github.com/coco-de/coui/issues/6008)) ([#6192](https://github.com/coco-de/coui/issues/6192)) ([9b8a134](https://github.com/coco-de/coui/commit/9b8a134ee5e5d3aa80aa687861dafa292b7eca1c))
* **core,flutter,web,figma,docs:** main 의 깨진 CI 가드와 테스트를 모두 초록으로 되돌린다 ([#6147](https://github.com/coco-de/coui/issues/6147)) ([cdc824e](https://github.com/coco-de/coui/commit/cdc824ec78a88f33c4820fc39f01a284139895f8))
* **core,flutter,web:** 눌림 가능한 CardImage 의 안쪽 여백·화살표를 Web 과 같게 맞춘다 ([#6129](https://github.com/coco-de/coui/issues/6129)) ([#6146](https://github.com/coco-de/coui/issues/6146)) ([00fd2d5](https://github.com/coco-de/coui/commit/00fd2d56450007f885a2b16b8b7e6ebbdb24d55f))
* **core,flutter,web:** ChipInput 입력 필드가 Web 처럼 자기 줄의 남는 폭을 채운다 ([#6136](https://github.com/coco-de/coui/issues/6136)) ([7250c70](https://github.com/coco-de/coui/commit/7250c707eeaa4b7bb2894e322f8766e6399910ce))
* **core,flutter,web:** TextField · TextArea 의 바깥 포커스 링이 마우스로 누른 포커스에는 뜨지 않게 한다 ([#6119](https://github.com/coco-de/coui/issues/6119)) ([ca82ec0](https://github.com/coco-de/coui/commit/ca82ec029e6f0af83f0061cb00ffcf23b1de592b)), closes [#6116](https://github.com/coco-de/coui/issues/6116)
* **core:** ChipInput 에 포커스해도 안쪽 입력 칸 둘레에 상자가 그려지지 않는다 ([#6138](https://github.com/coco-de/coui/issues/6138)) ([#6139](https://github.com/coco-de/coui/issues/6139)) ([511a65c](https://github.com/coco-de/coui/commit/511a65c336ab07b418ecb495f2f0e04baaa69e52))
* **figma:** 예시 글자 다듬기 — Rich Editor · 입력 세 종 · Avatar 이니셜 · Chat · Banner ([#6140](https://github.com/coco-de/coui/issues/6140)) ([94a1f78](https://github.com/coco-de/coui/commit/94a1f78135f8918bd88fd6cbc84488e4a6d9eabf))
* **flutter,web,docs:** RichEditor 의 빈 편집기 안내가 한 줄 말줄임 대신 여러 줄로 감긴다 ([#6159](https://github.com/coco-de/coui/issues/6159)) ([#6160](https://github.com/coco-de/coui/issues/6160)) ([b39352d](https://github.com/coco-de/coui/commit/b39352d7d6b97f34adc7ffbce7949f7a7f081c0f))
* **flutter,web:** 프레임 있는 필드는 박스 전체가 탭을 받고 눌림 워시가 박스 전체에 칠해진다 ([#6122](https://github.com/coco-de/coui/issues/6122)) ([#6132](https://github.com/coco-de/coui/issues/6132)) ([2e8afe3](https://github.com/coco-de/coui/commit/2e8afe38976afc3e22b3dff7cc722ea8ebfc9c3c))
* **flutter,web:** RichEditor 의 본문 높이와 목록 간격·들여쓰기를 두 플랫폼이 같게 그린다 ([#6128](https://github.com/coco-de/coui/issues/6128)) ([#6151](https://github.com/coco-de/coui/issues/6151)) ([94b9392](https://github.com/coco-de/coui/commit/94b939290944cf1a871637e4be9b8e004f563141))
* **web:** 내비게이션 바에 넣었던 효과 없는 위쪽 변 폭 넘김을 걷어낸다 ([#6165](https://github.com/coco-de/coui/issues/6165)) ([#6216](https://github.com/coco-de/coui/issues/6216)) ([42cb8b2](https://github.com/coco-de/coui/commit/42cb8b2e99229ff5b720b314f05ee55abc9e49da))
* **web:** 드래그 패널의 스크롤을 안쪽 요소로 옮겨 liquidGlass 띠가 바깥 가장자리까지 닿게 한다 ([#6165](https://github.com/coco-de/coui/issues/6165)) ([#6215](https://github.com/coco-de/coui/issues/6215)) ([fbd2aa7](https://github.com/coco-de/coui/commit/fbd2aa7ff167ce68480a053fba9a1d469efa0855))
* **web:** 배너 · 스캐폴드 헤더 · 탭 패널이 자기 선 폭을 알려 liquidGlass 띠가 바깥 가장자리까지 닿게 한다 ([#6165](https://github.com/coco-de/coui/issues/6165)) ([#6209](https://github.com/coco-de/coui/issues/6209)) ([7d4c224](https://github.com/coco-de/coui/commit/7d4c2247e8c7dd37ca26a56eb054f9716d72d819))
* **web:** 블록 안 인라인 자식의 줄 상자 strut 로 FormField · Popover · MultiAnswerCard 가 Flutter 보다 커지지 않게 한다 ([#6170](https://github.com/coco-de/coui/issues/6170)) ([#6174](https://github.com/coco-de/coui/issues/6174)) ([2aecca1](https://github.com/coco-de/coui/commit/2aecca12292bf6a205304983548a982ee84de5ee))
* **web:** 숫자 입력의 네이티브 스핀 버튼을 없애 값 글자가 가운데에 앉게 한다 ([#6167](https://github.com/coco-de/coui/issues/6167)) ([#6189](https://github.com/coco-de/coui/issues/6189)) ([3c52a9e](https://github.com/coco-de/coui/commit/3c52a9e14533c6a66b88e2587ede72a66d651279))
* **web:** 입력 필드의 상자를 항상 래퍼로 두고 liquidGlass 가장자리 띠가 테두리 상자까지 닿게 한다 ([#6125](https://github.com/coco-de/coui/issues/6125)) ([#6168](https://github.com/coco-de/coui/issues/6168)) ([3d5ec4e](https://github.com/coco-de/coui/commit/3d5ec4e0737e7a0f39d9e67297b655e6a2ff17f7))
* **web:** 자기 내용을 자르는 표면이 잘린다고 알려 liquidGlass 띠가 바깥 가장자리까지 닿게 한다 ([#6165](https://github.com/coco-de/coui/issues/6165)) ([#6212](https://github.com/coco-de/coui/issues/6212)) ([78ac140](https://github.com/coco-de/coui/commit/78ac140022d139b47ab97276ff1859c970c99a56))
* **web:** 점선 Frame 이 테두리 두께를 레이아웃에 잡아 Flutter 와 같은 크기가 되게 한다 ([#6171](https://github.com/coco-de/coui/issues/6171)) ([#6181](https://github.com/coco-de/coui/issues/6181)) ([14bff2f](https://github.com/coco-de/coui/commit/14bff2f68d8f94c91c02bd3a2220b7c2f5326952))
* **web:** 테두리를 가진 표면이 자기 선 폭을 알려 liquidGlass 가장자리 띠가 바깥 가장자리까지 닿게 한다 ([#6165](https://github.com/coco-de/coui/issues/6165)) ([#6198](https://github.com/coco-de/coui/issues/6198)) ([fd4bb55](https://github.com/coco-de/coui/commit/fd4bb55caa6ee313dfe232d065f4b4df52e20454))
* **web:** 폭 띠를 진술한 팝업 패널은 내용 폭에 맞춰 띠 안에서 정해진다 ([#6126](https://github.com/coco-de/coui/issues/6126)) ([#6142](https://github.com/coco-de/coui/issues/6142)) ([0f4a102](https://github.com/coco-de/coui/commit/0f4a102154f9c9cbab312070d4186735c0c82890))
* **web:** 한 변에만 테두리가 있는 막대가 그 변의 선 폭을 알려 liquidGlass 띠가 위쪽 가장자리까지 닿게 한다 ([#6165](https://github.com/coco-de/coui/issues/6165)) ([#6204](https://github.com/coco-de/coui/issues/6204)) ([ab6a96d](https://github.com/coco-de/coui/commit/ab6a96d10b1357c88a445a32be339f980e2aa408))
* **web:** Card 의 단일 자식 래퍼를 flex 열로 두어 인라인 글자의 strut 로 카드가 커지지 않게 한다 ([#6177](https://github.com/coco-de/coui/issues/6177)) ([#6182](https://github.com/coco-de/coui/issues/6182)) ([d828478](https://github.com/coco-de/coui/commit/d828478ba59cc1a637e8b4f26310192263100189))
* **web:** Chip 재질 가장자리 띠 폭이 CoreChipStyle.defaultBorderWidth 를 거친다 ([#6196](https://github.com/coco-de/coui/issues/6196)) ([#6197](https://github.com/coco-de/coui/issues/6197)) ([094d057](https://github.com/coco-de/coui/commit/094d057a65c0547755ee9b18907be089164f0936))
* **web:** DragItem 은 높이를 채우는 투명 래퍼로, 대기 중 DragOverlay 는 0×0 상자로 둔다 ([#6173](https://github.com/coco-de/coui/issues/6173)) ([#6179](https://github.com/coco-de/coui/issues/6179)) ([2d980fd](https://github.com/coco-de/coui/commit/2d980fde97643c06adc38238e2a3f0b5b3d27865))
* **web:** Popup · Menubar 막대의 테두리가 패딩 안쪽에 겹치게 해 Flutter 와 같은 크기를 잡는다 ([#6191](https://github.com/coco-de/coui/issues/6191)) ([#6194](https://github.com/coco-de/coui/issues/6194)) ([934e7bd](https://github.com/coco-de/coui/commit/934e7bd905f6dae7445ee6a5375de664d90c37ea))
* **web:** TextArea 의 상자를 항상 래퍼로 두고 liquidGlass 가장자리 띠가 닿게 한다 ([#6166](https://github.com/coco-de/coui/issues/6166)) ([#6195](https://github.com/coco-de/coui/issues/6195)) ([bb386bd](https://github.com/coco-de/coui/commit/bb386bdc6fcbfcff20cc2ed5671a858392c8e69e))

## [0.179.0](https://github.com/coco-de/coui/compare/coui_web-v0.178.0...coui_web-v0.179.0) (2026-11-09)


### ⚠ BREAKING CHANGES

* **rich-editor:** `CoreRichEditorFormat` 에 `blockType` 값이 늘고 기본 툴바의 첫 그룹이 제목 버튼 셋에서 블록 형식 버튼 하나가 된다 — 이 enum 을 빠짐없이 `switch` 하는 코드는 `blockType` 경우를 더해야 컴파일되고, 제목을 버튼으로 두려면 `toolbar:` 에 `heading1` · `heading2` · `heading3` 를 직접 넣는다. 이미지 버튼 글리프는 `image-plus` 에서 `image` 로 바뀐다.
* **forms:** External implementations of CoreNumberInputContract must provide errorText; custom locale interface implementations must provide calendarPreviousPeriod and calendarNextPeriod. Existing widget constructor calls remain supported.

### 기능

* add optional Tree root visibility and row spacing ([#6109](https://github.com/coco-de/coui/issues/6109)) ([d317c64](https://github.com/coco-de/coui/commit/d317c64b011e347c68b168257dced2ff6bc50d28))
* **forms:** 폼 저작 제약과 오류 상태 개선 ([#6100](https://github.com/coco-de/coui/issues/6100)) ([3b810ad](https://github.com/coco-de/coui/commit/3b810ad2f7ee66e637e80a64706d99c6b65538f1))
* **rich-editor:** 툴바 블록 형식 드롭다운 · 왼쪽 여백 12 · 캔버스 빌더 (리디자인 PR A) ([#6105](https://github.com/coco-de/coui/issues/6105)) ([64a6206](https://github.com/coco-de/coui/commit/64a620641c497ad478922281dc4f21ac50cb575c))


### 버그 수정

* **carousel-banner:** 아이콘 24·Web 이미지 채움과 원래 글리프 캡처 ([#6094](https://github.com/coco-de/coui/issues/6094)) ([171d23b](https://github.com/coco-de/coui/commit/171d23be1cb22c75e56fcc03dfd5b93b87c89f95))
* **command:** honor confirmed fullscreen and Leading defaults ([#6098](https://github.com/coco-de/coui/issues/6098)) ([a59cc7d](https://github.com/coco-de/coui/commit/a59cc7d6ed56aa06a4fa6001d032240107f16501))
* **navigation-bar:** 하단 바 구분선을 위 패딩에 겹쳐 높이 80 으로 ([#6103](https://github.com/coco-de/coui/issues/6103)) ([fc4564e](https://github.com/coco-de/coui/commit/fc4564e08838cc06bebac0c2f2a68d5013b448ee))
* **text-field:** plain 비활성에서 면·테두리를 그리지 않는다 ([#6099](https://github.com/coco-de/coui/issues/6099)) ([f417621](https://github.com/coco-de/coui/commit/f417621db5dd2dab4772f7e56ae19eb71d52263c))
* **text:** apply confirmed inline padding and primary cursor ([#6097](https://github.com/coco-de/coui/issues/6097)) ([b632308](https://github.com/coco-de/coui/commit/b632308e17d8dadb8235a59ba13de92f8feee4b6))
* **web:** normalize unbundled Lucide icon strokes ([#6095](https://github.com/coco-de/coui/issues/6095)) ([d85e192](https://github.com/coco-de/coui/commit/d85e192a018b7d893dcf158909787295b215e957))

## 0.161.0 (Unreleased)

- Normalize unbundled Lucide strokes with the shared Core rule in SVG, mask and background modes; `iconScript()` also loads the same-origin companion asset, with `normalizerSrc` for mirrors.

- Match native glass AppBar action capsules, centered titles, toolbar control sizes and soft scroll edges. Rebuild structural chrome when the document material changes, retain independent refraction at rest, and respect contrast/transparency preferences.
- Share refraction maps with Flutter Web and compensate neutral-map sampling offsets, including during navigation lens activation.
- Keep hidden Liquid Glass surfaces idle until measurable and preserve newly authored blur when shown.

- Preserve shared surface refraction and rims after framework style rewrites, retaining newly authored blur values.

- Match Flutter navigation drag/lens motion, controlled selection, RTL, reduced motion and local material changes.
- Keep toggle lenses on the thumb compositor timeline and honor Core track dimensions; preserve popover morphs during positioning and local panel overrides.
- Align transparent AppBar material, tab touch gestures and slider drag preview/cleanup with Flutter.
- Add material overrides for popup/menubar surfaces, grouped toolbar capsules, and explicit standard menu action icons.
- Clarify Liquid Glass selection with a visible capsule and palette accent, preserving authored colours.
- Add component material overrides for AppBar and NavigationBar.
- Apply local materials independently of the document preset, including dark mode, accessibility and refraction runtime updates.

## [0.178.0](https://github.com/coco-de/coui/compare/coui_web-v0.177.0...coui_web-v0.178.0) (2026-11-06)


### ⚠ BREAKING CHANGES

* **core,flutter,web,figma:** CoreHoverCardStyle 의 backgroundColor · borderColor · borderRadius · padding · panelMaxWidth 필드가 사라지고 합성한 Popup 의 CorePopupStyle 을 담는 panelStyle 슬롯 하나로 모였다(maxWidth 는 panelStyle.maxWidth).
* **core,flutter,web,figma:** `ResolvedNavigationMenu`(Flutter)의 생성자가 `contentTriggerButtonStyle` · `openTriggerButtonStyle` 를, Web `ResolvedNavigationMenuTrigger` 의 생성자가 `buttonStyle` 을 필수로 요구한다(리졸버만 만드는 객체). 렌더 변화: 기본 트리거 안쪽 여백이 16/8 에서 12/8(chevron 있는 트리거는 시작 12 · 끝 8)로, 열림 · 호버 배경이 surface-container-highest 에서 surface-container 로, 바 안 트리거 간격이 4 에서 2 로, chevron 이 on-surface 에서 on-surface-variant 로, 드롭다운 판 모서리가 16 에서 12 로 바뀐다.
* **core,flutter,web,figma:** `ResolvedTooltip.border`(Flutter) 가 없어지고, 박스형 서페이스 스타일(예: neoBrutalism)에서 Tooltip 판이 스타일이 주던 컨트롤 테두리를 더 이상 받지 않는다. 기본 라벨 굵기가 SemiBold 에서 역할의 Medium 으로 바뀐다.
* **core,flutter,web,figma:** `CoreCommandStyle` 의 활성 행 막대 필드 `itemActiveIndicatorColor` · `itemActiveIndicatorWidth` · `itemActiveIndicatorInset` · `itemActiveIndicatorRadius` 와 그 `default*` 4개를 deprecation 없이 제거했다(활성 행은 `itemHighlightColor` 채움만으로 표시하며 Flutter `ResolvedCommand.itemActiveIndicator*` · Web `ResolvedCommand.itemIndicator` 도 함께 없어진다). 이 필드를 `commandStyle` 에 넘기던 코드는 컴파일되지 않으며, 행 모서리 기본값은 6 에서 8, 두 줄 행의 제목은 title 역할(SemiBold)에서 본문 역할(Regular), 설명은 13 Medium 에서 12 Regular(sm · md)로 바뀌어 렌더가 달라진다.
* **core,flutter,web,figma:** `Stepper` 의 `enabled` 가 새로 생겨 `null` 이면 `onStepChanged != null` 을 따르므로, 콜백 없이 쓰던 `Stepper` 는 이제 비활성 색으로 그려진다(활성 색은 `enabled: true`). `CoreStepperContract.enabled` 추가와 `resolveStepper(enabled:)` required, 기본 색 · 역할 · 간격(`connectorMargin` 4 → 8) 변경, Figma 변형 축 `Disabled=…` → `Enabled=…`(값 반전).
* **core,flutter,web,figma:** `CoreThemeControllerStyle` 의 선택 배지 필드 `badgeSize` · `badgeBackgroundColor` · `badgeIconStyle` · `disabledBadgeBackgroundColor` 를 @Deprecated 없이 제거한다 — 선택은 `selectedBorderColor` 고리와 접근성 속성(Flutter `Semantics.selected` · Web `aria-pressed`)이 알리므로 네 필드를 쓰던 코드는 지우면 되고, 기본값도 바뀐다(버튼 원형 32 · 40 · 48, 팔레트 24 · 32 · 40, 바탕 없음, 쉬는 테두리 0, 선택 고리 onSurface, 라벨 labelSmall · labelMedium · labelLarge).
* **core,flutter,web,figma:** end 정렬(자기 alignment 또는 Chat(alignment: end) 안)의 ChatBubble 은 variant · tail 을 적지 않으면 primary 말풍선에 꼬리가 end 쪽으로 그려지고(이전: neutral · 꼬리 없음), ChatBubble 의 variant · alignment · tail 필드와 CoreChatBubbleContract 의 같은 getter 타입이 nullable 로 바뀐다 — 예전 모양은 variant: CoreChatBubbleVariant.neutral, tail: false 를 직접 적는다.
* **timeline:** `CoreTimelineStyle.connectorOvershoot` 가 `connectorSpacing` 으로 개명되고 의미가 뒤집혔다 — 예전에는 연결선이 행 간격을 넘어 뻗는 길이(클수록 길어짐)였고 선은 점 바로 아래에서 시작했지만, 이제는 연결선 양끝이 점과 떨어지는 간격(클수록 짧아짐)이다. 예전 값 N 과 같은 끝 위치는 `connectorSpacing = dotTopMargin - N` 이고 시작은 항상 점 아래 `connectorSpacing` 에서 시작하므로 예전 모양을 그대로 재현하는 값은 없다. `ResolvedTimeline.connectorEndIndent` 는 제거되고 `connectorSpacing` · `connectorReach` 가 생겼다(Flutter 공개 심볼). `@Deprecated` 없이 바로 개명했다.

### 기능

* **core,flutter,web,figma:** 묶음 토글 크기 — md 40 · sm 32, Filter size ([#6022](https://github.com/coco-de/coui/issues/6022)) ([18a2071](https://github.com/coco-de/coui/commit/18a2071e78aa87a47f3f05c7a190657a4922d846))
* **core,flutter,web,figma:** Breadcrumb — 항목 글자 Regular · 안쪽 여백 2/4 · 간격 4 · 구분자 subtle · 포커스 링 10 · 비활성 색 (Part of [#5965](https://github.com/coco-de/coui/issues/5965)) ([#6054](https://github.com/coco-de/coui/issues/6054)) ([2b0060f](https://github.com/coco-de/coui/commit/2b0060fd953c5c6edf2a2dc1fd74bfa1f390370e))
* **core,flutter,web,figma:** Chat — 오른쪽(end) 정렬 말풍선은 primary · 꼬리 end 가 기본 (Part of [#5986](https://github.com/coco-de/coui/issues/5986)) ([#6047](https://github.com/coco-de/coui/issues/6047)) ([eac91e1](https://github.com/coco-de/coui/commit/eac91e1760585a6b079eb0126ef7c00efa64239a))
* **core,flutter,web,figma:** NumberTicker 값 글자를 Title/Large 로, 캔버스 라벨은 Body/XS (Part of [#5983](https://github.com/coco-de/coui/issues/5983)) ([#6033](https://github.com/coco-de/coui/issues/6033)) ([a8f27fa](https://github.com/coco-de/coui/commit/a8f27fa9d260c24c1626742a1a27495fdeff04c5))
* **core,flutter,web,figma:** Pagination — 칸 36 · 간격 4 · 숫자 Regular · 선택 SemiBold · 화살표 16 · 포커스 링 12 · 비활성 색 (Part of [#5965](https://github.com/coco-de/coui/issues/5965)) ([#6056](https://github.com/coco-de/coui/issues/6056)) ([d9c9513](https://github.com/coco-de/coui/commit/d9c951334cbd634008bb1f79b2d97028e1a91bb1))
* **figma:** Countdown 캔버스 — 네 칸 같은 폭(최소 size/56) · 좌우 여백 space/8 · 단위 글자 Body/XS (Part of [#5983](https://github.com/coco-de/coui/issues/5983)) ([#6030](https://github.com/coco-de/coui/issues/6030)) ([123be85](https://github.com/coco-de/coui/commit/123be8553306d9f8f4df85efcfb7dd62eac1426c))
* **selectable-text:** 선택 영역 채움을 primary-container 로 칠하고 알파 곱을 없앤다 (Part of [#5982](https://github.com/coco-de/coui/issues/5982)) ([#6035](https://github.com/coco-de/coui/issues/6035)) ([1655c7d](https://github.com/coco-de/coui/commit/1655c7dbeda671b0af6dc0b70c49dd147db00563))
* **text-block:** 인용 선 · 여백과 인용 · 코드 글자 역할 기본값을 바꾼다 (Part of [#5982](https://github.com/coco-de/coui/issues/5982)) ([#6034](https://github.com/coco-de/coui/issues/6034)) ([c00f4ce](https://github.com/coco-de/coui/commit/c00f4ce18d78d8d056e80c73f2ae903a6719b505))
* **timeline:** 점 10 · 연결선 outline-variant · 제목 Label/Large · 연결선 간격 connectorSpacing ([#6036](https://github.com/coco-de/coui/issues/6036)) ([b767c74](https://github.com/coco-de/coui/commit/b767c741deb422535b1303b65608ea72cfcd1833))


### 버그 수정

* **core,flutter,web,figma:** 달력 날짜 글자 굵기 · 월 제목 역할 · 범위 점 색을 디자이너 결정대로 바꾼다 ([#6042](https://github.com/coco-de/coui/issues/6042)) ([5a71106](https://github.com/coco-de/coui/commit/5a711064095bd04fa6554934a798ecd85aaf2345))
* **core,flutter,web,figma:** 달력 범위 안쪽 날짜 글자색을 onPrimaryContainer 로 바꾼다 ([#6031](https://github.com/coco-de/coui/issues/6031)) ([6beaf53](https://github.com/coco-de/coui/commit/6beaf5346774672dc3c909c4ad42bb77354f4551))
* **core,flutter,web,figma:** 묶음 토글 트랙 surface-container · Filter sm 초기화 26 정사각 ([#6076](https://github.com/coco-de/coui/issues/6076)) ([f4d17ee](https://github.com/coco-de/coui/commit/f4d17eeeae9363e3c711e170d5c49adffca0261f))
* **core,flutter,web,figma:** Carousel — 이전 · 다음 버튼은 불투명한 raised 면 · 인디케이터는 primary / outline · 배너 변형은 버튼을 끝에 모은다 (Part of [#5985](https://github.com/coco-de/coui/issues/5985)) ([#6051](https://github.com/coco-de/coui/issues/6051)) ([a582d37](https://github.com/coco-de/coui/commit/a582d37c24db3752665dce0b41f4fedc1bee84b4))
* **core,flutter,web,figma:** CarouselBanner — 띠 모서리 12 · 썸네일의 아이콘은 행의 크기와 색으로 가운데에 그린다 (Part of [#5985](https://github.com/coco-de/coui/issues/5985)) ([#6050](https://github.com/coco-de/coui/issues/6050)) ([42cf42c](https://github.com/coco-de/coui/commit/42cf42c55e93ea360a2b0dbd8566777dd596bb9b))
* **core,flutter,web,figma:** Chat — 머리글 · 바닥글 글자를 사본의 Label/Small · Body/XS 로 (Part of [#5986](https://github.com/coco-de/coui/issues/5986)) ([#6084](https://github.com/coco-de/coui/issues/6084)) ([8e79692](https://github.com/coco-de/coui/commit/8e796925fe36fd9d5506e0ca4258ae49870ae9d5))
* **core,flutter,web,figma:** Chip 닫기 아이콘 12 · 14 · 16, 닫기 버튼 16 · 18 · 20, 내용은 가운데로 놓는다 ([#6074](https://github.com/coco-de/coui/issues/6074)) ([b84019b](https://github.com/coco-de/coui/commit/b84019bec7a1bc800be0678b48eee827124ed3f8))
* **core,flutter,web,figma:** Command — 필터 칩 선택은 primary-container · 그룹 제목 12 Medium (Part of [#5968](https://github.com/coco-de/coui/issues/5968)) ([#6059](https://github.com/coco-de/coui/issues/6059)) ([951a5a2](https://github.com/coco-de/coui/commit/951a5a26fafcb3044b04906633b5ddf79c69aa71))
* **core,flutter,web,figma:** CommandItem — 행 모서리 8 · 두 줄 행 제목·설명 Regular · 활성 막대 제거 (Part of [#5968](https://github.com/coco-de/coui/issues/5968)) ([#6058](https://github.com/coco-de/coui/issues/6058)) ([8e569c1](https://github.com/coco-de/coui/commit/8e569c1472f58eb7dd9254cdad6c9f0db21021d5))
* **core,flutter,web,figma:** HoverCard — 트리거와 카드 사이 4 · 모서리 12 · 바탕 surface-bright (Part of [#5967](https://github.com/coco-de/coui/issues/5967)) ([#6063](https://github.com/coco-de/coui/issues/6063)) ([4a2d8af](https://github.com/coco-de/coui/commit/4a2d8af36b90f35937f86d63f6bebefa53a29454))
* **core,flutter,web,figma:** HoverCard — 판을 Card 가 아니라 Popup 으로 합성한다 (Part of [#5967](https://github.com/coco-de/coui/issues/5967)) ([#6079](https://github.com/coco-de/coui/issues/6079)) ([9e4f9dc](https://github.com/coco-de/coui/commit/9e4f9dcb18c6aa4ea937687c904a1ebb61158758))
* **core,flutter,web,figma:** ItemPicker 구역 라벨을 Label/Small · on-surface-subtle 로 바꾼다 ([#6029](https://github.com/coco-de/coui/issues/6029)) ([98a5c72](https://github.com/coco-de/coui/commit/98a5c72812ab75005c1cebdb082e5bb34088cea5))
* **core,flutter,web,figma:** main CI 가드를 끝까지 돌게 한다 — 코드 쪽 부채 정리와 남은 부채의 ratchet ([#6073](https://github.com/coco-de/coui/issues/6073)) ([eda625c](https://github.com/coco-de/coui/commit/eda625c5a380b29603a1f62bb6eb80772eab39d3))
* **core,flutter,web,figma:** Menu — 그룹 제목 12 Medium · 제목 아래 4 · 구분선 위아래 4 (Part of [#5967](https://github.com/coco-de/coui/issues/5967)) ([#6064](https://github.com/coco-de/coui/issues/6064)) ([7ad1d8d](https://github.com/coco-de/coui/commit/7ad1d8de580d0007280ec7a33d40732de0f4deda))
* **core,flutter,web,figma:** MenuItem 위험 항목의 활성 상태는 바탕만 채우고 글자색은 그대로 둔다 ([#6045](https://github.com/coco-de/coui/issues/6045)) ([b23bd96](https://github.com/coco-de/coui/commit/b23bd9652904265b686b5e61955de9d0d56b78ce))
* **core,flutter,web,figma:** NavigationMenu — 트리거 안쪽 여백 12/8 · 열린 항목 surface-container · chevron on-surface-variant · 판 모서리 12 (Part of [#5967](https://github.com/coco-de/coui/issues/5967)) ([#6061](https://github.com/coco-de/coui/issues/6061)) ([1af9187](https://github.com/coco-de/coui/commit/1af91877c4777e41db296f93db1ba194efec6442))
* **core,flutter,web,figma:** Popover — 트리거와 판 사이 간격 8 → 4 (Part of [#5967](https://github.com/coco-de/coui/issues/5967)) ([#6062](https://github.com/coco-de/coui/issues/6062)) ([65b8f41](https://github.com/coco-de/coui/commit/65b8f41fae67a489a279379639f0c7f41c438f24))
* **core,flutter,web,figma:** Stepper — 완료·현재 원은 primary, 다음 단계는 테두리 원, 비활성은 disabled 색 (Part of [#5966](https://github.com/coco-de/coui/issues/5966)) ([#6057](https://github.com/coco-de/coui/issues/6057)) ([9706951](https://github.com/coco-de/coui/commit/97069516a9baf516e8dfd74108cbab19445456e1))
* **core,flutter,web,figma:** Steps — 다음 단계는 테두리 원 · 지난 구간 연결선은 primary · 번호와 제목 SemiBold (Part of [#5966](https://github.com/coco-de/coui/issues/5966)) ([#6053](https://github.com/coco-de/coui/issues/6053)) ([2b6e5da](https://github.com/coco-de/coui/commit/2b6e5dad6c2b56d8b7868d20df886f7de187e2d5))
* **core,flutter,web,figma:** ThemeController — 칸 사이 12 · 칸 최소 폭 48 · 예시 테마마다 다른 팔레트 색 (Part of [#5987](https://github.com/coco-de/coui/issues/5987)) ([#6049](https://github.com/coco-de/coui/issues/6049)) ([5240a9f](https://github.com/coco-de/coui/commit/5240a9f4287fa7ae78f73c2fe5e876b47d17a935))
* **core,flutter,web,figma:** ThemeSwatch — 바탕 없는 원형 고리와 반원 팔레트, 선택은 배지 대신 고리로 (Part of [#5987](https://github.com/coco-de/coui/issues/5987)) ([#6048](https://github.com/coco-de/coui/issues/6048)) ([2533d6e](https://github.com/coco-de/coui/commit/2533d6e40fd8d36046c1d96115bd736e6a49f622))
* **core,flutter,web,figma:** Tooltip — 글자 12 Medium · 판 테두리 없음 (Part of [#5967](https://github.com/coco-de/coui/issues/5967)) ([#6060](https://github.com/coco-de/coui/issues/6060)) ([65dc2b6](https://github.com/coco-de/coui/commit/65dc2b60911a2878b0b9dbe430b245768a9a312f))
* **core,flutter,web:** main 에서 깨진 가드 3개와 테스트 5개 파일을 고친다 ([#6052](https://github.com/coco-de/coui/issues/6052)) ([1dd36c7](https://github.com/coco-de/coui/commit/1dd36c7b33aabb6a736a8c41481c3456a0d45581))
* **core,web:** Command 행 8 에 맞춰 반경 규칙 테스트와 룰 문장을 현재 값에 맞춘다 (Part of [#5968](https://github.com/coco-de/coui/issues/5968)) ([#6078](https://github.com/coco-de/coui/issues/6078)) ([c162580](https://github.com/coco-de/coui/commit/c1625807a760b31fc6d0115c21c1702418e06c9b))
* **menu:** 리디자인 사본의 호스트 행 모서리 8 반영 ([#6089](https://github.com/coco-de/coui/issues/6089)) ([5a88dc0](https://github.com/coco-de/coui/commit/5a88dc00fd7b8aaa4af29f062b25ecd3016e124e))
* **stepper:** 세로 제목 중심 정렬과 33/11 연결선 반영 ([#6090](https://github.com/coco-de/coui/issues/6090)) ([9e81a19](https://github.com/coco-de/coui/commit/9e81a193adc3ab8b78a2f140af924b9c175bb7dc))
* **tracker:** 막대 모서리 기본값을 radius/4 에서 2 로 ([#6032](https://github.com/coco-de/coui/issues/6032)) ([1b61e3d](https://github.com/coco-de/coui/commit/1b61e3d83bde0047a304ca120f77df4cf3dfe82e))

## [0.177.0](https://github.com/coco-de/coui/compare/coui_web-v0.176.0...coui_web-v0.177.0) (2026-11-04)


### ⚠ BREAKING CHANGES

* **core,flutter,web,figma:** TextField 계열 값 · 자리표시자 글자의 줄 높이가 140% 에서 역할 값(Body/Medium · Body/Large 150%)으로 바뀌고, 한 줄 입력 상자는 모든 크기에서 크기 단 높이에 글줄을 세로 가운데로 둔다 — TextField · Select 의 sm 은 33.6 에서 32 로, TextField xs 는 29.6 에서 24 로 낮아지고(md 40 · lg 48 · xl 56 · xl2 64 는 그대로), 여러 줄 TextField 는 줄마다 1.4 높아지며, NumberInput 값 글자가 Label/Large(Medium)에서 Body/Medium(Regular)으로 바뀌고, Flutter 의 가운데 정렬 TextField 값이 0.5px 오른쪽으로 옮겨진다. 이전 렌더가 필요하면 `textFieldStyle: CoreTextFieldStyle(padding: <크기 행 패딩>, baseTextStyle: CoreTextStyle.token(CoreTextStyles.bodyMedium).copyWith(lineHeight: CoreLineHeight.h140))` 를 넘긴다(NumberInput 값은 `fieldStyle: CoreTextFieldStyle(valueStyle: CoreTextStyle.token(CoreTextStyles.labelLarge))`).

### 버그 수정

* **core,flutter,web,figma:** 선택된 비활성 목적지가 선택 표시를 흐리게 남기고, Web 포커스 8% 레이어가 실제로 칠해진다 ([#6003](https://github.com/coco-de/coui/issues/6003)) ([899539d](https://github.com/coco-de/coui/commit/899539d77f1e67b19ba7c5dea83cdcef9459b6bc))
* **core,flutter,web,figma:** 한 줄 입력 상자를 크기 단 높이에 두고 값 글자는 역할 줄 높이로 세로 가운데에 그린다 ([#6009](https://github.com/coco-de/coui/issues/6009)) ([6991716](https://github.com/coco-de/coui/commit/6991716b7b9bc0a732def8e712b3442751876491))
* **core,flutter,web:** Dark 상태 아이콘 500 · SidebarItem 선택 배경 surfaceContainer · Stat filled surfaceContainerLow ([#6015](https://github.com/coco-de/coui/issues/6015)) ([ef150af](https://github.com/coco-de/coui/commit/ef150afa8f3f319157e30fbc06146f319dba4688))
* **i10n,flutter,web,figma:** 커맨드 푸터의 ↑ ↓ 한 쌍 라벨을 양방향 '이동'(commandMove)으로 바꾼다 ([#6014](https://github.com/coco-de/coui/issues/6014)) ([f397cca](https://github.com/coco-de/coui/commit/f397cca066ffb22a3c17048f83cb5c860aa731cc))

## [0.176.0](https://github.com/coco-de/coui/compare/coui_web-v0.175.1...coui_web-v0.176.0) (2026-11-04)


### ⚠ BREAKING CHANGES

* **core,flutter,web,figma:** labelMode 를 주지 않은 NavigationBar · NavigationBarItem(mode: bar)이 아이콘만 그리던 것에서 모든 목적지에 라벨을 그리도록 바뀐다(바 높이 80 은 그대로, 이전 모습은 labelMode: CoreNavigationLabelMode.none 으로 되돌리며 이때 목적지는 64×40 · 바 56 · 터치 영역 48 이다). indicator fill 의 쌓인 목적지는 surfaceContainerHigh 타일 대신 primaryContainer 알약으로 선택을 그리고 selectedBackgroundColor 를 읽지 않으며(알약 색은 selectedIconAnchorColor), 선택된 목적지도 hover · focus · pressed 상태 레이어를 받는다.

### 기능

* **core:** ✨ RichEditor 리디자인 — 툴바를 입력 칸 테두리 안으로 · 구분선 · trailing 슬롯 ([#5989](https://github.com/coco-de/coui/issues/5989)) ([2b0cee1](https://github.com/coco-de/coui/commit/2b0cee1a56e6f631bc097e64ae497d9214e3414f))


### 버그 수정

* **core,flutter,web,figma:** DatePicker 설명 문구는 활성에서 on-surface-subtle, 비활성에서 disabled-content 로 칠한다 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5977](https://github.com/coco-de/coui/issues/5977)) ([6a6ab63](https://github.com/coco-de/coui/commit/6a6ab6305fd9ba06198494c8aaa372f513a09c8d))
* **core,flutter,web,figma:** FileInput 설명 문구 Regular · 제목 on-surface · 설명 on-surface-subtle ([#5996](https://github.com/coco-de/coui/issues/5996)) ([871e6dd](https://github.com/coco-de/coui/commit/871e6dd3a13cd83cc3c8d999d93c763367ef93af))
* **core,flutter,web,figma:** NavigationBar 포커스 링을 타일과 동심으로 맞추고 캔버스 예시를 결정대로 그린다 (Part of [#5740](https://github.com/coco-de/coui/issues/5740)) ([#5999](https://github.com/coco-de/coui/issues/5999)) ([fd848b5](https://github.com/coco-de/coui/commit/fd848b523460d5f394684143b0a92df88afcd220))
* **core,flutter,web,figma:** NavigationBar 하단 바 기본 라벨 · 세 라벨 배치의 primaryContainer 선택 · 선택 위 상태 레이어 ([#6002](https://github.com/coco-de/coui/issues/6002)) ([183029c](https://github.com/coco-de/coui/commit/183029c8004dfd1f18ef7ec1de38856a261652f2))
* **core,flutter,web,figma:** TimePicker 예시 · 구분자, FileInput 문구, ColorPicker 예시 값 ([#5993](https://github.com/coco-de/coui/issues/5993)) ([0c7b23e](https://github.com/coco-de/coui/commit/0c7b23ef8db0448cf31aac6053d13c84a722c395))
* **core:** Stat sm 값 글자의 굵기 덧씌움을 지워 titleLarge 역할 그대로 그린다 ([#5978](https://github.com/coco-de/coui/issues/5978)) ([67776d9](https://github.com/coco-de/coui/commit/67776d95cc12b7224d920af6ebf507d92fbf07fd))

## [0.175.1](https://github.com/coco-de/coui/compare/coui_web-v0.175.0...coui_web-v0.175.1) (2026-11-02)


### 버그 수정

* **core,flutter,web,figma:** 캔버스 확인 뒤 입력 계열 여백 · 비활성 색을 맞춘다 (Part of [#5831](https://github.com/coco-de/coui/issues/5831)) ([#5953](https://github.com/coco-de/coui/issues/5953)) ([2dd894e](https://github.com/coco-de/coui/commit/2dd894efe4b5a197cd164ee83b8674e7f5865dfc))
* **core,flutter,web,figma:** BottomSheet 의 액션 영역은 바탕 없이 아래에 고정되고, 위 구분선은 내용이 이어질 때만 보인다 (Part of [#5833](https://github.com/coco-de/coui/issues/5833)) ([#5955](https://github.com/coco-de/coui/issues/5955)) ([c89d47f](https://github.com/coco-de/coui/commit/c89d47fbe917e555cbaa8a3e93e01da6ea3cf926))
* **core,flutter,web,figma:** RadialProgress xl 글자 · Loading dots 물결 · Status busy 막대 끝 (Part of [#5879](https://github.com/coco-de/coui/issues/5879)) ([#5956](https://github.com/coco-de/coui/issues/5956)) ([de63db8](https://github.com/coco-de/coui/commit/de63db8738565badcb12839c452f2260f034caae))

## [0.175.0](https://github.com/coco-de/coui/compare/coui_web-v0.174.0...coui_web-v0.175.0) (2026-11-01)


### ⚠ BREAKING CHANGES

* **core,flutter,web,docs:** CoreRichEditorFormat.shortcut 이 nullable 이 되고 enum 에 heading1–3 · image 가 추가되어, shortcut 을 null 확인 없이 읽는 코드와 이 enum 을 exhaustive switch 하는 코드는 새 값을 처리해야 한다.

### 기능

* **core,flutter,web,docs:** RichEditor — H1–H3 제목과 서버 연동 이미지 업로드 · 삭제 ([#5943](https://github.com/coco-de/coui/issues/5943)) ([538bba5](https://github.com/coco-de/coui/commit/538bba5c3409be160cb489120e08cf0a2d39188d))
* **core,flutter,web,figma,docs:** TimePicker · ToggleGroup — 칸 hover 를 상태 레이어로 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5938](https://github.com/coco-de/coui/issues/5938)) ([274b0d4](https://github.com/coco-de/coui/commit/274b0d442d66574f251affba56f7e60fa93951aa))
* **core,flutter,web,figma,docs:** TimePicker AM/PM 을 세로 ToggleGroup 으로 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5939](https://github.com/coco-de/coui/issues/5939)) ([ad25b8e](https://github.com/coco-de/coui/commit/ad25b8e2181c7b557b2e76dbff380e9f53fccfcb))
* **core,flutter,web,figma,docs:** ToggleGroup — 세로 방향(direction) 추가 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5932](https://github.com/coco-de/coui/issues/5932)) ([14af131](https://github.com/coco-de/coui/commit/14af1311a25a2dfc62a67aeff77f8e175c4ba922))


### 버그 수정

* **core,flutter,web,figma:** DatePicker 설명 문구를 12(bodyXs)로 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5929](https://github.com/coco-de/coui/issues/5929)) ([774ac57](https://github.com/coco-de/coui/commit/774ac57c4bcb40cc1d3a16118787ddaa4fbe43bb))
* **core,flutter,web,figma:** Fab 액션 항목 행 모서리를 8 로 되돌림 (Part of [#5883](https://github.com/coco-de/coui/issues/5883)) ([#5931](https://github.com/coco-de/coui/issues/5931)) ([b894798](https://github.com/coco-de/coui/commit/b894798622e2b2b3010ef540633b8e0258c53573))
* **core,flutter,web,figma:** MultipleChoice 미선택 칩 neutral·low · Slider 부모 폭 고정 (Part of [#5880](https://github.com/coco-de/coui/issues/5880)) ([#5937](https://github.com/coco-de/coui/issues/5937)) ([f367d82](https://github.com/coco-de/coui/commit/f367d82e45fa8cb8d4a208937ca4e428640c6f88))
* **core,flutter,web,figma:** StarRating 표시만 반 단계 · MultipleChoice 선택 칩 Emphasis low (Part of [#5880](https://github.com/coco-de/coui/issues/5880)) ([#5930](https://github.com/coco-de/coui/issues/5930)) ([7fb21ab](https://github.com/coco-de/coui/commit/7fb21abd82bb0873b5c2b902099357637fde74d5))

## [0.174.0](https://github.com/coco-de/coui/compare/coui_web-v0.173.0...coui_web-v0.174.0) (2026-11-01)


### ⚠ BREAKING CHANGES

* **core,flutter,web,figma,docs:** Basic 의 showTrailingIcon 기본값이 false 에서 true 로 바뀌어 trailing 이 없는 Basic 은 이제 chevron-right 를 그리고, Stat 의 기본 variant 도 filled 에서 outlined 로 바뀌어 variant 를 적지 않은 Stat 은 outline-variant 선으로 그려진다. 옛 모습은 Basic(showTrailingIcon: false) 와 Stat(variant: CoreStatVariant.filled) 로 되돌린다.
* **core,flutter,web,figma,docs:** EmptyState 의 기본 variant 가 compact 에서 normal 로 바뀌어 variant 를 적지 않은 EmptyState 의 패딩 · 최소 높이 · 글자 크기가 달라지고, 모든 변형의 아이콘 크기와 neutral 아이콘 색(on-surface-subtle → on-surface-variant)이 바뀌며 아이콘이 원형 상자에 담긴다. 이전 모양이 필요하면 variant: CoreEmptyStateVariant.compact 를 명시한다.

### 기능

* **core,flutter,web,docs:** RichEditor — 서식 툴바가 붙은 WYSIWYG Markdown 글·댓글 작성기 ([#5871](https://github.com/coco-de/coui/issues/5871)) ([edba9b7](https://github.com/coco-de/coui/commit/edba9b7a0142660b8d036d90e4723b171f7e9f24))
* **core,flutter,web,figma,docs:** ✨ 표시 카드 정리 — DescriptionCard · Basic · Stat 리디자인 ([#5832](https://github.com/coco-de/coui/issues/5832)) ([#5837](https://github.com/coco-de/coui/issues/5837)) ([cc7b345](https://github.com/coco-de/coui/commit/cc7b34515122a97b3d5b27b8559345719f9a2454))
* **core,flutter,web,figma,docs:** ✨ EmptyState — success 톤 · large 변형 · 원형 아이콘 상자, 기본 변형은 normal ([#5836](https://github.com/coco-de/coui/issues/5836)) ([ad3b421](https://github.com/coco-de/coui/commit/ad3b421db2ff1aef5c30e9aa8fd9aa2a8d62701d))
* **core,flutter,web,figma,docs:** 입력 계열 확장 리디자인 — ItemPicker · MultiAnswerCard · FormattedInput · ObjectInput · PhoneInput · ChipInput · Sortable ([#5831](https://github.com/coco-de/coui/issues/5831)) ([#5838](https://github.com/coco-de/coui/issues/5838)) ([2f54389](https://github.com/coco-de/coui/commit/2f543893970aef030e2f00503229007e4df6b671))
* **core,flutter,web,figma,docs:** Autocomplete 일치 구간 강조와 Popup 테두리 outline-variant (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5905](https://github.com/coco-de/coui/issues/5905)) ([0e43b4c](https://github.com/coco-de/coui/commit/0e43b4c9b56462ce707c53c0c3e1142d9360d397))
* **core,flutter,web,figma,docs:** ColorPicker 리디자인 — 모드 탭을 ToggleGroup 으로, 핸들 · 빈 스와치 · 한 줄 최근 색 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5906](https://github.com/coco-de/coui/issues/5906)) ([7225a1c](https://github.com/coco-de/coui/commit/7225a1c9fc3db9274495e7192e11bc1f2fa93a00))
* **core,flutter,web,figma,docs:** DatePicker · DateRangePicker — 트리거를 읽기 전용 TextField 로 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5927](https://github.com/coco-de/coui/issues/5927)) ([ccddaf3](https://github.com/coco-de/coui/commit/ccddaf3c1b858efce5ff77e2c81548ece4ab5b41))
* **core,flutter,web,figma,docs:** FileInput 구조 — 원형 아이콘 상자, 제목·안내문 묶음, 여백 32/24 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5910](https://github.com/coco-de/coui/issues/5910)) ([06e729b](https://github.com/coco-de/coui/commit/06e729b2abb02da7fbbadc895f50663cf8783732))
* **core,flutter,web,figma,docs:** FileInput 점선 6/4 · outline-variant 와 DatePicker 트리거 포커스 primary (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5904](https://github.com/coco-de/coui/issues/5904)) ([7ee6a5b](https://github.com/coco-de/coui/commit/7ee6a5bd1d4a63ab3a40a99bf55168ff34962b9f))
* **core,flutter,web,figma,docs:** Filter 가 ToggleGroup 을 합성한다 — 구분선 · 비활성 · 안쪽 여백 3 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5907](https://github.com/coco-de/coui/issues/5907)) ([5c6e0d3](https://github.com/coco-de/coui/commit/5c6e0d30ede619acc68ce8a695ce64a6b71790ba))
* **core,flutter,web,figma,docs:** MultipleChoice 가 Chip 을 합성한다 — 옵션 32 높이 · 8 간격 (Part of [#5880](https://github.com/coco-de/coui/issues/5880)) ([#5902](https://github.com/coco-de/coui/issues/5902)) ([a1659ea](https://github.com/coco-de/coui/commit/a1659ea9b91068661cfc1d53a0b94353dc2c8367))
* **core,flutter,web,figma,docs:** Popup 테두리 AppBar 유리 예외 · NavigationMenu 테두리 · Autocomplete 강조 행 · Filter 구분선 간격 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5909](https://github.com/coco-de/coui/issues/5909)) ([8ffddc5](https://github.com/coco-de/coui/commit/8ffddc57e59328e056428db4c95fc84c59edca9b))
* **core,flutter,web,figma,docs:** TimePicker — 트리거는 부모 폭 채움, 시·분 칸 64×56 · 편집 칸은 primary-container 면 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5911](https://github.com/coco-de/coui/issues/5911)) ([fc7114c](https://github.com/coco-de/coui/commit/fc7114c838beeb2a3b760558dcf14f530910021c))
* **core,flutter,web,figma,docs:** TimePicker — 트리거를 읽기 전용 TextField 로, AM/PM 을 ToggleGroup 으로 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5908](https://github.com/coco-de/coui/issues/5908)) ([079675d](https://github.com/coco-de/coui/commit/079675d0408bcff97622cc8808d1b6c2aabf78e2))
* **core,flutter,web,figma,docs:** ToggleGroup — 묶음 토글을 공용 컴포넌트로 더한다 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5903](https://github.com/coco-de/coui/issues/5903)) ([1c058d0](https://github.com/coco-de/coui/commit/1c058d0b768dcc7b4d59cf6127f46e74ce25deba))
* **core,flutter,web,figma,docs:** ToggleGroup 크기 단계 md/sm — 판 안 토글은 sm (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5913](https://github.com/coco-de/coui/issues/5913)) ([e7e3d50](https://github.com/coco-de/coui/commit/e7e3d50f3435e3fd8570cfbba806c071c707e89b))
* **core,flutter,web,figma,docs:** ToggleGroup 폭 채움 옵션과 ColorPicker 핸들 · 막대 테두리 확정 반영 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5912](https://github.com/coco-de/coui/issues/5912)) ([51220b6](https://github.com/coco-de/coui/commit/51220b6f3a38106cbe55442d9b00ab04f369646d))
* **core,flutter,web,figma:** Slider 슬롯 · 손잡이 그림자 · 손잡이 포커스 링과 StarRating 별 · 크기 · 값 표시를 사본에 맞춘다 (Part of [#5880](https://github.com/coco-de/coui/issues/5880)) ([#5901](https://github.com/coco-de/coui/issues/5901)) ([5702584](https://github.com/coco-de/coui/commit/57025842f1a297c489cb9c506610764f31581958))
* **core:** BottomActionBar 에 weighted · icon · summary 배치를 더한다 ([#5870](https://github.com/coco-de/coui/issues/5870)) ([5822157](https://github.com/coco-de/coui/commit/5822157ea6c7a67dd356c5dc5ce77b26536928bb))
* **core:** BottomSheet 를 더한다 (Part of [#5833](https://github.com/coco-de/coui/issues/5833)) ([#5874](https://github.com/coco-de/coui/issues/5874)) ([53f8ef9](https://github.com/coco-de/coui/commit/53f8ef9a69ae513995c48da0e4eec74b2134cbf6))
* **core:** Calendar · Autocomplete · FileInput 모양을 사본에 맞춘다 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5894](https://github.com/coco-de/coui/issues/5894)) ([b055710](https://github.com/coco-de/coui/commit/b0557101486846b615450df34c6a395681657815))
* **core:** Drawer 뒤 화면이 기본으로 물러나지 않는다 (Part of [#5833](https://github.com/coco-de/coui/issues/5833)) ([#5892](https://github.com/coco-de/coui/issues/5892)) ([fb07816](https://github.com/coco-de/coui/commit/fb07816590a4a22ca6fafa188f33afcdb7da013f))
* **core:** Drawer 옆 패널을 400 폭 · 안쪽 한 변 경계로 바꾸고 하단 영역을 더한다 (Part of [#5833](https://github.com/coco-de/coui/issues/5833)) ([#5875](https://github.com/coco-de/coui/issues/5875)) ([fd62739](https://github.com/coco-de/coui/commit/fd6273984bbb21200462f542328841e10351d76c))
* **core:** Fab 메뉴 패널 여백을 목록 여백 6 으로 맞춘다 (Part of [#5883](https://github.com/coco-de/coui/issues/5883)) ([#5899](https://github.com/coco-de/coui/issues/5899)) ([00bc31b](https://github.com/coco-de/coui/commit/00bc31be81e9bb745fc04fe62e7d1a13807549da))
* **core:** Filter 를 묶음 토글 기준으로 맞추고 초기화 버튼을 맨 뒤로 옮긴다 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5891](https://github.com/coco-de/coui/issues/5891)) ([f7df1af](https://github.com/coco-de/coui/commit/f7df1afa9be82381e3216a5b8dc8d5f4d0881038))
* **core:** Indicator 가 배지 둘레(surface 2px)를 그린다 (Part of [#5879](https://github.com/coco-de/coui/issues/5879)) ([#5888](https://github.com/coco-de/coui/issues/5888)) ([0c509a6](https://github.com/coco-de/coui/commit/0c509a6692c849d50d780f030c2ab54664faa38c))
* **core:** ItemPicker 비활성 행 글자와 체크가 비활성 전경색을 쓴다 ([#5865](https://github.com/coco-de/coui/issues/5865)) ([35ada10](https://github.com/coco-de/coui/commit/35ada108419023ecbe4cd0e2b7f5cd9f8727a1dc))
* **core:** Loading dots · bar · pulse 모양을 사본대로 맞춘다 (Part of [#5879](https://github.com/coco-de/coui/issues/5879)) ([#5893](https://github.com/coco-de/coui/issues/5893)) ([be78898](https://github.com/coco-de/coui/commit/be7889818dad8f7b041d8a4f6476f160cac67a42))
* **core:** OptionItem · OptionList 를 더한다 (Part of [#5833](https://github.com/coco-de/coui/issues/5833)) ([#5872](https://github.com/coco-de/coui/issues/5872)) ([176fa23](https://github.com/coco-de/coui/commit/176fa2360861b54164228d59ee4b660a5e66e6dc))
* **core:** PhoneInput 번호 칸 여백을 읽기 방향 14 / 12 로 둔다 ([#5864](https://github.com/coco-de/coui/issues/5864)) ([08d7416](https://github.com/coco-de/coui/commit/08d7416e76d30ac3c85be9b8d02aa63fba189cac))
* **core:** Progress 라벨 굵기와 칸 간격을 사본에 맞춘다 (Part of [#5879](https://github.com/coco-de/coui/issues/5879)) ([#5886](https://github.com/coco-de/coui/issues/5886)) ([6b0e49a](https://github.com/coco-de/coui/commit/6b0e49ab4ef5ae504acba83259c2145aaa01e732))
* **core:** RadialProgress 에 Size · Tone, Loading 에 Tone 을 더하고 Progress 불확정 폭을 맞춘다 (Part of [#5879](https://github.com/coco-de/coui/issues/5879)) ([#5890](https://github.com/coco-de/coui/issues/5890)) ([8bda125](https://github.com/coco-de/coui/commit/8bda12584fdb713e7589201aa46629d71e2b17e7))
* **core:** Resizable 상태별 선과 포커스 링, Popup 여백 프리셋을 더한다 (Part of [#5883](https://github.com/coco-de/coui/issues/5883)) ([#5887](https://github.com/coco-de/coui/issues/5887)) ([d91afff](https://github.com/coco-de/coui/commit/d91afff5ab6e4c282b21593cfcea611cb47480ff))
* **core:** Slider · Range 사본 값을 맞춘다 (Part of [#5880](https://github.com/coco-de/coui/issues/5880)) ([#5898](https://github.com/coco-de/coui/issues/5898)) ([0482e75](https://github.com/coco-de/coui/commit/0482e7596906eab93bd9b96a05a72aa51425b18a))
* **core:** Sortable 비활성 전경색 ([#5866](https://github.com/coco-de/coui/issues/5866)) ([56eea2f](https://github.com/coco-de/coui/commit/56eea2f585df38d4a96d3de3021c982e67a606db))
* **core:** Status 막대 길이 · 라벨 색 · offline 링 색을 디자이너 확인 값으로 맞춘다 (Part of [#5879](https://github.com/coco-de/coui/issues/5879)) ([#5900](https://github.com/coco-de/coui/issues/5900)) ([73b2fda](https://github.com/coco-de/coui/commit/73b2fdacccf93ccbbc5838000d82eb3fbc2ffc1d))
* **core:** Status 접속 상태와 ValidationBadge 크기를 사본에 맞추고 Indicator 둘레 반경을 Core 로 올린다 (Part of [#5879](https://github.com/coco-de/coui/issues/5879)) ([#5896](https://github.com/coco-de/coui/issues/5896)) ([f21ba09](https://github.com/coco-de/coui/commit/f21ba091c9c0564dbb364da8d2049c7689affa3a))
* **core:** TabPane 앞 · 뒤 슬롯 아이콘을 16 으로 맞춘다 (Part of [#5882](https://github.com/coco-de/coui/issues/5882)) ([#5895](https://github.com/coco-de/coui/issues/5895)) ([3cb74c6](https://github.com/coco-de/coui/commit/3cb74c640bc8e95ec3b143f96f43375993005685))
* **core:** TabPane boxed 를 밑줄 탭 + 카드로 바꾸고 editorStrip 값을 맞춘다 (Part of [#5882](https://github.com/coco-de/coui/issues/5882)) ([#5889](https://github.com/coco-de/coui/issues/5889)) ([85d0678](https://github.com/coco-de/coui/commit/85d0678a9cdcf2eb523625472c3f12f8c542d698))


### 버그 수정

* **core,flutter,web,docs:** Dock 막대는 내용이 크면 자란다 — height 는 최소 높이다 ([#5858](https://github.com/coco-de/coui/issues/5858)) ([99a567a](https://github.com/coco-de/coui/commit/99a567a8a1f0cc345a94e187b944055395e6c9b8))
* **core,flutter,web,figma:** 비활성 Filter 의 구분선을 disabled-outline 으로 그린다 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5919](https://github.com/coco-de/coui/issues/5919)) ([c833dc2](https://github.com/coco-de/coui/commit/c833dc2ebda98bb7492d6d7d7c5e686866a3dd2c))
* **core,flutter,web,figma:** 비활성 TimePicker · DatePicker 의 아이콘이 필드의 비활성 색을 따른다 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5916](https://github.com/coco-de/coui/issues/5916)) ([68d664b](https://github.com/coco-de/coui/commit/68d664ba6f4680b6b540bcc78959bd8d69162358))
* **core,flutter,web,figma:** DatePicker 오류 문구를 12 크기로 그리고 비활성이면 disabled-content 로 그린다 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5925](https://github.com/coco-de/coui/issues/5925)) ([0000878](https://github.com/coco-de/coui/commit/0000878ad8fdf5a534e4bd72db918070f78a4d76))
* **core,flutter,web,figma:** FileInput 높이 224(파일 행 기본 숨김)와 비활성 면 · 테두리 · 내용 disabled 토큰 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5921](https://github.com/coco-de/coui/issues/5921)) ([a90d8ef](https://github.com/coco-de/coui/commit/a90d8efe9f350a8dc0b6fa236f4658d3b17739f0))
* **core,flutter,web,figma:** FileInput 드래그 중 업로드 아이콘이 primary 로 칠해진다 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5924](https://github.com/coco-de/coui/issues/5924)) ([b74b4ca](https://github.com/coco-de/coui/commit/b74b4ca9ca5822fe71a4d86d9623f29d79de4301))
* **core,flutter,web,figma:** TimePicker 활성 시계 아이콘이 on-surface-variant 를 그린다 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5920](https://github.com/coco-de/coui/issues/5920)) ([46368b1](https://github.com/coco-de/coui/commit/46368b1e8a1d3b164fdac4701945898bf96f4ba8))
* **core,web,docs:** Safari 에서 서리·음영이 유리의 흐림을 지우지 않게 한다 — WebKit 은 첫 페인트부터, 그 밖은 런타임이 알린 뒤 두 항을 뺀다 ([#5855](https://github.com/coco-de/coui/issues/5855)) ([ceb99ce](https://github.com/coco-de/coui/commit/ceb99cef23ebb8125bbe870de6a3d37867f4effd))
* **core:** DatePicker 활성 달력 아이콘이 on-surface-variant 를 그린다 (Part of [#5881](https://github.com/coco-de/coui/issues/5881)) ([#5922](https://github.com/coco-de/coui/issues/5922)) ([7cd5739](https://github.com/coco-de/coui/commit/7cd57391372244af06f2b42714db73db69f39037))
* **core:** PhoneInput 번호 칸 여백을 읽기 방향 12 / 14 로 바로잡는다 ([#5869](https://github.com/coco-de/coui/issues/5869)) ([7d3ae10](https://github.com/coco-de/coui/commit/7d3ae10e6267c93f1543df1f35869132a57ce758))
* **guard:** recognize nested item picker icon override ([#5843](https://github.com/coco-de/coui/issues/5843)) ([8026ccb](https://github.com/coco-de/coui/commit/8026ccb81ea0d370b223da3639e3eeee6e3e4979))
* preserve text selection alpha and hide OTP buffer selection ([#5840](https://github.com/coco-de/coui/issues/5840)) ([a044ade](https://github.com/coco-de/coui/commit/a044ade1753683d8acad6e46a85b014150fe3e32))
* **web,docs:** 중첩된 SwipeActions 행의 액션은 바깥 행의 호출자 핸들러에 닿지 않는다 ([#5846](https://github.com/coco-de/coui/issues/5846)) ([228b251](https://github.com/coco-de/coui/commit/228b251c4194525b339518ff89fa56d42b874eed))
* **web:** preserve FormattedInput placeholder color overrides ([#5848](https://github.com/coco-de/coui/issues/5848)) ([ac95d88](https://github.com/coco-de/coui/commit/ac95d886abdaa1dd5261c7d1566a8ba8b0828170))


### 리팩터링

* **core,flutter,web,figma,docs:** ContextMenu 들어 올림의 시각 값을 CoreContextMenuStyle 필드로 옮긴다 ([#5860](https://github.com/coco-de/coui/issues/5860)) ([7bc0a70](https://github.com/coco-de/coui/commit/7bc0a703bf255fdcda13d50ecdb0f18085a99270))

## [0.173.0](https://github.com/coco-de/coui/compare/coui_web-v0.172.0...coui_web-v0.173.0) (2026-10-29)


### 기능

* **core,flutter,web,docs:** ✨ iOS 27 유리 재질 — 서리 · 몸체 음영 튜닝 필드와 수치 프리셋 ios27 ([#5823](https://github.com/coco-de/coui/issues/5823)) ([aba0ab7](https://github.com/coco-de/coui/commit/aba0ab7078ae8cba3a7268d10433e8eb4ba8ab06))
* **core,flutter,web,figma,docs:** ✨ ContextMenu liftChild — 길게 누르면 child 를 들어 올리고 닫으면 원본으로 접는다 (옵트인) ([#5826](https://github.com/coco-de/coui/issues/5826)) ([46dae48](https://github.com/coco-de/coui/commit/46dae4871535b04028b4d29ed80098111db9e806))
* **core,flutter,web,figma:** ✨ Drawer — 열린 방향으로 더 끌면 고무줄처럼 늘어난다 (rubberBand, 기본은 꺼짐) ([#5821](https://github.com/coco-de/coui/issues/5821)) ([e8cda89](https://github.com/coco-de/coui/commit/e8cda89bb31312c935c3dc4ab8692087a6454a83))
* **core,flutter,web,tool,docs:** ✨ 적응형 품질 — 프레임이 디스플레이 속도를 못 지킬 때 유리를 매끄러움과 맞바꾼다 (adaptiveQuality, 기본은 꺼짐) ([#5824](https://github.com/coco-de/coui/issues/5824)) ([33d685b](https://github.com/coco-de/coui/commit/33d685b6568ebb9a54b856e5e4faae9b526dbefc))


### 버그 수정

* **core,flutter,web:** InputOtp 칸 테두리를 TextField 와 같은 단계로 (outlineVariant · hover outline) ([#5818](https://github.com/coco-de/coui/issues/5818)) ([0e36b4e](https://github.com/coco-de/coui/commit/0e36b4e8423e9f26a99a8a567f506ff0c38db3bb))
* **core,flutter,web:** Safari · Firefox 에는 굴절 참조를 붙이지 않는다 — 층이 다시 만들어지면 참조가 든 목록은 그려지지 않는다 ([#5819](https://github.com/coco-de/coui/issues/5819)) ([9f43945](https://github.com/coco-de/coui/commit/9f43945f1c9b7afe49f8219b1d339389dae7308f))
* **web,flutter,docs:** 밝기 범위 안에서 연 Web 패널도 그 범위의 밝기로 그린다 ([#5830](https://github.com/coco-de/coui/issues/5830)) ([dca3131](https://github.com/coco-de/coui/commit/dca31312011cde38cce56b414b4225edf0d7979e)), closes [#5828](https://github.com/coco-de/coui/issues/5828)

## [0.172.0](https://github.com/coco-de/coui/compare/coui_web-v0.171.0...coui_web-v0.172.0) (2026-10-28)

### 기능

* **swipe-actions:** add accessible swipeable list actions ([#5809](https://github.com/coco-de/coui/pull/5809)) ([7646e9b](https://github.com/coco-de/coui/commit/7646e9bdbd3e665f0f51cc225d1a817c607adb35))

### 버그 수정

* **select:** honor closeOnScroll for trigger ancestors and the viewport ([#5812](https://github.com/coco-de/coui/pull/5812)) ([f8f0aff](https://github.com/coco-de/coui/commit/f8f0affe988f4c79d2788b6424d25666155e04fc))
* **select:** allow content-width option panels ([#5810](https://github.com/coco-de/coui/issues/5810)) ([9aa27f7](https://github.com/coco-de/coui/commit/9aa27f7afd83147370037180294151f527e4ff04))

## [0.171.0](https://github.com/coco-de/coui/compare/coui_web-v0.170.0...coui_web-v0.171.0) (2026-10-28)


### 기능

* **outlined-container:** optionally preserve transparent border space ([ef67795](https://github.com/coco-de/coui/commit/ef677954fed71b9ae7705042db034a62a609acd6))

## [0.170.0](https://github.com/coco-de/coui/compare/coui_web-v0.169.0...coui_web-v0.170.0) (2026-10-28)


### 기능

* **core,flutter,web,figma,docs:** ✨ ContextMenu 에 글라이드로 고르기 · 미리보기 · 선택 햅틱을 더한다 ([#5803](https://github.com/coco-de/coui/issues/5803)) ([2acc41d](https://github.com/coco-de/coui/commit/2acc41dc3ff4e870e5a1027200d6f729bc3c1f0e))


### 버그 수정

* **web:** honor reduced motion for custom durations ([#5799](https://github.com/coco-de/coui/issues/5799)) ([b45737c](https://github.com/coco-de/coui/commit/b45737c4c400c3959c86efde5cfa6cb09e337422))

## [0.169.0](https://github.com/coco-de/coui/compare/coui_web-v0.168.0...coui_web-v0.169.0) (2026-10-28)


### 기능

* **core,flutter,web,docs:** ✨ 서페이스 튜닝에 모드별 채도·빛의 방향과 굴절 법칙을 더한다 ([#5795](https://github.com/coco-de/coui/issues/5795)) ([90cb7fe](https://github.com/coco-de/coui/commit/90cb7fea249c725cae607c611d0c4addf8eb904e))
* **glass:** ✨ liquid_glass_widgets 1.15 변경 반영 ([#5784](https://github.com/coco-de/coui/issues/5784)) ([8932fbf](https://github.com/coco-de/coui/commit/8932fbf69a166505b2ed13777935e666a976e3a0))
* **overlay:** ✨ 모달 메뉴 · 팝오버의 스크린 리더용 닫기 동작 ([#5789](https://github.com/coco-de/coui/issues/5789)) ([7f53395](https://github.com/coco-de/coui/commit/7f53395df9c704e31c93b2733db99294d9a70f71))


### 버그 수정

* **core,flutter,web,docs:** ✨ 여백이 다른 라벨 Divider 의 라벨을 Web 에서도 상자 정중앙에 둔다 ([#5794](https://github.com/coco-de/coui/issues/5794)) ([fb0a322](https://github.com/coco-de/coui/commit/fb0a32227a9f038c2bc2755c9ed0d4a01e8d062c))

## [0.168.0](https://github.com/coco-de/coui/compare/coui_web-v0.167.0...coui_web-v0.168.0) (2026-10-28)


### 기능

* **core,flutter,web,figma,docs:** TextArea 설명과 글자 수 사이 12, InputOtp lg 칸 테두리 1 ([#5781](https://github.com/coco-de/coui/issues/5781)) ([f589a89](https://github.com/coco-de/coui/commit/f589a89f8997dc0c0de3e83e439ff2b4979aea9c))


### 버그 수정

* **web,docs:** 글자 단계를 고정한 범위 안에서 연 Web 패널도 그 단계로 그린다 ([#5782](https://github.com/coco-de/coui/issues/5782)) ([156a1a3](https://github.com/coco-de/coui/commit/156a1a31560fe56356f4f89d8aab56ab7184b8ab))

## [0.167.0](https://github.com/coco-de/coui/compare/coui_web-v0.166.0...coui_web-v0.167.0) (2026-10-28)


### ⚠ BREAKING CHANGES

* **core,flutter,web,figma,docs:** display · headline 여섯 역할이 뷰포트 폭에 따라 작아진다 — 768 미만(mobile)은 36 · 32 · 28 · 24 · 20 · 16, 1024 미만(tablet)은 44 · 40 · 36 · 28 · 24 · 20 이고 1024 이상은 지금과 같다(52 · 48 · 44 · 32 · 28 · 24), mobile 의 headlineSmall 자간은 −1% 다. 모든 CoUIApp · CoUILayer · CoUIWeb 앱에 기본으로 적용되어 Text 체인 · TextBlock h1–h3 · PageHeader 제목 · Countdown · Stat 값 · AppBar prominent 제목도 함께 작아지고, Avatar 이니셜 · 배지와 TimePicker 세그먼트 행은 데스크톱 크기로 고정된다. 이전 크기를 유지하려면 CoUIApp(typographyTier: CoreBreakpointTier.desktop) · CoUILayer(typographyTier: CoreBreakpointTier.desktop) · CoUIWeb(typographyTier: CoreBreakpointTier.desktop) 로 고정한다. 함께 바뀌는 것: CoreTypography 의 == 가 22 역할의 값 비교가 되고, CoUIThemeController.setCustomTheme 이 타이포 변수를 더는 쓰지 않으며, Web Avatar 의 내용 · 배지와 TimePicker 세그먼트 행이 상자 없는 [data-coui-typography-tier] 래퍼 안에 놓여 직계 자식 선택자(>)가 닿지 않는다.

### 기능

* **core,flutter,web,figma,docs:** ✨ display · headline 을 뷰포트 단계(mobile · tablet · desktop)로 줄인다 ([#5774](https://github.com/coco-de/coui/issues/5774)) ([884c4cf](https://github.com/coco-de/coui/commit/884c4cf58d88114df651048927fb39ca04314900)), closes [#5568](https://github.com/coco-de/coui/issues/5568)


### 버그 수정

* **core,flutter,web,figma,docs:** 입력의 포커스 · 오류 테두리를 1 로, InputOtp lg 숫자를 SemiBold 로 ([#5780](https://github.com/coco-de/coui/issues/5780)) ([f60fa0f](https://github.com/coco-de/coui/commit/f60fa0f91a62702d79c6325b5c1c98552fb2abfe))
* **core,flutter,web,figma:** 비활성 Select 의 글자와 화살표를 필드의 비활성 색으로 그린다 ([#5777](https://github.com/coco-de/coui/issues/5777)) ([fe2aff4](https://github.com/coco-de/coui/commit/fe2aff4cd2888940f9cf5d394dd66fc97bd9c741))

## [0.166.0](https://github.com/coco-de/coui/compare/coui_web-v0.165.0...coui_web-v0.166.0) (2026-10-28)


### 기능

* **core,flutter,web,figma,docs:** 제목 역할 굵기를 700 에서 600 으로 낮춘다 ([6046f2a](https://github.com/coco-de/coui/commit/6046f2aee8cd76810a512159983a9bc93548044c))
* **core,flutter,web:** NumberInput 신설 ([#5762](https://github.com/coco-de/coui/issues/5762) 일부) ([260750d](https://github.com/coco-de/coui/commit/260750d0986b4e87cdbb4288bdee96913ebd9221))
* **figma,docs:** PanelHeader 기본 행동을 plain 버튼과 뒤 화살표로 맞춘다 ([#5768](https://github.com/coco-de/coui/issues/5768)) ([9066d8c](https://github.com/coco-de/coui/commit/9066d8ca60c13e9202f77eb5bb7123fe2f3d0b58))


### 리팩터링

* **core,flutter,web,docs:** NumberInput 크기를 자기 단계 enum 으로 두고 버튼 단계를 그 안에서 정한다 ([895240b](https://github.com/coco-de/coui/commit/895240b54838c72d466da152c2dd9765c7918f59))

## [0.165.0](https://github.com/coco-de/coui/compare/coui_web-v0.164.0...coui_web-v0.165.0) (2026-10-28)


### ⚠ BREAKING CHANGES

* **core,flutter,web,figma,docs:** ResolvedColorScheme 생성자가 errorIcon · successIcon · warningIcon · infoIcon 을 required 로 받고 CoreColorScheme 이 같은 필드를 가진다 — resolved() 로 만드는 경로는 그대로이고, ResolvedColorScheme 을 직접 만들거나 CoreSchemeSource 를 구현하는 앱은 칸을 더해야 한다. CoUI 상태 원시값이 바뀌어 상태 색을 쓰는 모든 렌더가 달라진다.
* **core,flutter,web,figma,docs:** `CoreButtonVariant` 에 `tonal` 멤버가 추가되어, 앱에서 이 enum 을 기본 분기 없이 exhaustive `switch` 하던 코드는 컴파일되지 않는다 — `tonal` 분기를 추가해야 한다. `outline` 버튼의 테두리 색이 `outline` 에서 더 옅은 `outlineVariant` 로 바뀌어 outline 버튼을 쓰는 화면의 골든/스냅숏이 움직인다.

### 기능

* **core,flutter,web,figma,docs:** ✨ Button tonal 변형 추가 · outline 테두리를 outlineVariant 로 ([#5704](https://github.com/coco-de/coui/issues/5704)) ([4c94c21](https://github.com/coco-de/coui/commit/4c94c21c23572a2616f0f08fa405c9031421fc82))
* **core,flutter,web,figma,docs:** ✨ Fab 메뉴를 MenuItem lg 행과 Fab 자신의 패널로 바꾼다 ([#5713](https://github.com/coco-de/coui/issues/5713)) ([e8a6b3b](https://github.com/coco-de/coui/commit/e8a6b3bf728c3ffa6ea07de402b3dc0ac1c7a288))
* **core,flutter,web,figma,docs:** ✨ Sidebar 신설 — 사이드바와 부품 6개 ([#5738](https://github.com/coco-de/coui/issues/5738)) ([#5750](https://github.com/coco-de/coui/issues/5750)) ([c121408](https://github.com/coco-de/coui/commit/c121408fd75cf1321fc01fce7694280eae616fcc))
* **core,flutter,web,figma,docs:** ✨ Tag — 분류색으로 구분만 하는 표시 전용 태그 (새 컴포넌트) ([#5706](https://github.com/coco-de/coui/issues/5706)) ([fba5789](https://github.com/coco-de/coui/commit/fba57897ebcc5267c1a0560541e30cf9932c0da9))
* **core,flutter,web,figma,docs:** ✨ 상태 색 램프를 새 값으로 바꾸고 상태 표시 슬롯 넷을 더한다 ([#5726](https://github.com/coco-de/coui/issues/5726)) ([3d092c0](https://github.com/coco-de/coui/commit/3d092c0603a73627c41fd2e83cc4c16a9ef0fb6d))
* **core,flutter,web,figma,docs:** NavigationBar 선택 표시 축을 더하고 미선택 목적지를 연하게 그린다 ([#5744](https://github.com/coco-de/coui/issues/5744)) ([deb49b5](https://github.com/coco-de/coui/commit/deb49b5fe068a2d3a0518361629e778fae0c0b87))
* **core,flutter,web,figma,docs:** 입력 필드 경계를 한 톤 낮추고 filled 변형을 더한다 ([#5757](https://github.com/coco-de/coui/issues/5757)) ([0b0199e](https://github.com/coco-de/coui/commit/0b0199eaa4688109370780588654ef381b328ce8))
* **core,flutter,web,figma,docs:** 컨트롤 라벨 굵기 · destructive 평소 옅은 error-container ([#5719](https://github.com/coco-de/coui/issues/5719)) ([bac19fb](https://github.com/coco-de/coui/commit/bac19fb66f46310516fd0e719484f62222088c97))
* **dot-indicator:** allow an elongated active marker ([#5737](https://github.com/coco-de/coui/issues/5737)) ([8ba1d24](https://github.com/coco-de/coui/commit/8ba1d248ef933be77feb1462011fd7a8efcc1198))
* **phone-input:** ✨ 전화번호 입력 필드 스타일 슬롯 추가 ([#5729](https://github.com/coco-de/coui/issues/5729)) ([b99be7b](https://github.com/coco-de/coui/commit/b99be7b2b33bdc8df27c973fcb4decb1b731864c))
* **radio-group:** ✨ 기본 높이를 보존하는 선택 패딩 슬롯 ([#5734](https://github.com/coco-de/coui/issues/5734)) ([76afcb8](https://github.com/coco-de/coui/commit/76afcb83cc6ab847ae02061df299317cfa588158))
* **select:** ✨ 비대화형 트리거 suffix 슬롯 지원 ([#5717](https://github.com/coco-de/coui/issues/5717)) ([277fe35](https://github.com/coco-de/coui/commit/277fe351598014abd8aa678ea31361e6407fee40))
* **tabs:** preserve long labels with opt-in horizontal scrolling ([4905b3d](https://github.com/coco-de/coui/commit/4905b3d1c393792bbf6fb358bcdcd2c496b29d95))
* **tabs:** support scrollable long labels ([8c12495](https://github.com/coco-de/coui/commit/8c124952603382172045d3188b0277ca79deb423))
* **text-field:** support optional caret height ([#5742](https://github.com/coco-de/coui/issues/5742)) ([6450212](https://github.com/coco-de/coui/commit/6450212cf24e96fa1c1dfa88b308a0eeed24a89f))
* **toggle:** ✨ 기본 외형을 보존하는 손잡이 그림자 슬롯 ([#5730](https://github.com/coco-de/coui/issues/5730)) ([7c46236](https://github.com/coco-de/coui/commit/7c462368dc6aa02230480472a919e917e4a34bfb))


### 버그 수정

* **badge:** wrap long labels within available width on Flutter and Web ([#5724](https://github.com/coco-de/coui/issues/5724)) ([7ae06d2](https://github.com/coco-de/coui/commit/7ae06d2899ce068d494c433333a36b78ab8075a2))
* **badge:** 긴 레이블이 부모 너비 안에서 줄바꿈되도록 수정 ([#5732](https://github.com/coco-de/coui/issues/5732)) ([a53b6eb](https://github.com/coco-de/coui/commit/a53b6ebc92fc69378ab41daefd3f426d293ed20b))
* **banner:** omit zero-width bottom rule on Flutter ([#5746](https://github.com/coco-de/coui/issues/5746)) ([0e3a01f](https://github.com/coco-de/coui/commit/0e3a01fd548f0df93c52b6e7f6693f0c2a508e9a))
* **dot-indicator:** expose one accessible control per item ([#5743](https://github.com/coco-de/coui/issues/5743)) ([f7f5cc3](https://github.com/coco-de/coui/commit/f7f5cc35556ab59a488b59c2c25ca58995121c90))
* **flutter:** 캐러셀 순환 인덱스와 활성 표시 계산 수정 ([#5714](https://github.com/coco-de/coui/issues/5714)) ([64ecb8d](https://github.com/coco-de/coui/commit/64ecb8dde69f0bcc970e4d93a6e500ec44ac472c))
* **focus-outline:** 0폭 포커스 링의 잔여 테두리 제거 ([#5728](https://github.com/coco-de/coui/issues/5728)) ([30c8075](https://github.com/coco-de/coui/commit/30c8075547939b96f6daf23117994bca307da940))
* **input-otp:** announce validation errors independently of code ([#5733](https://github.com/coco-de/coui/issues/5733)) ([1d02378](https://github.com/coco-de/coui/commit/1d0237815bc311bda951d1ac861ab1b9dbb9bb46))
* **outlined-container:** 🐛 0폭 테두리의 Flutter hairline 제거 ([a3e03ed](https://github.com/coco-de/coui/commit/a3e03ede073af406a99ccd72e1768002f58f4700))
* **outlined-container:** 🐛 Flutter의 0폭 테두리 hairline 제거 ([1e9e42c](https://github.com/coco-de/coui/commit/1e9e42c748584f2221d0534cd75df99752a71abb))
* **outlined-container:** 🐛 Web RGB 채널과 투명도 구분 ([#5721](https://github.com/coco-de/coui/issues/5721)) ([05003b8](https://github.com/coco-de/coui/commit/05003b86413c5ebc580e76ca188dc566a29127c9))
* **text-field:** 🐛 재구성 시 입력값과 커서 유지 ([5489742](https://github.com/coco-de/coui/commit/5489742a9f3b0bbf3f718d9d7ee5d2dc11d18740))
* **text-field:** 🐛 재구성 시 입력값과 커서 유지 ([491f3a7](https://github.com/coco-de/coui/commit/491f3a7684b361e14d223effb6eff06a7f2e7018))
* **web:** restore keyboard focus rings after pointer interaction ([#5761](https://github.com/coco-de/coui/issues/5761)) ([e624604](https://github.com/coco-de/coui/commit/e624604c826da2ce6a337b5930dcf0aa342de2ad))

## [0.164.0](https://github.com/coco-de/coui/compare/coui_web-v0.163.0...coui_web-v0.164.0) (2026-10-23)


### ⚠ BREAKING CHANGES

* **core,flutter,web,figma,docs:** CoreToastStyle.defaultMessageStyle 이 static const → static final(굵기 덧씌움 때문) — const 문맥에서 쓰던 코드는 컴파일되지 않는다. 기본 Toast 모습이 어두운 말풍선으로 바뀐다(Dark 에서는 밝은 말풍선).
* **core:** CoreTextStyle.merge 가 다른 역할을 나중에 얹으면 앞 역할 위의 크기 · 줄 높이 덧씌움을 더 이상 물려주지 않는다 — Flutter FormattedInput 36 → 39px, ObjectInput 양쪽(줄 18.2 → 21) · 웹 ChipInput 입력 줄이 역할이 정한 줄 상자로 돌아가며 굵기 · 서체 · 자간 · 색은 그대로 합쳐진다.

### 기능

* **core,flutter,web,figma,docs:** ✨ Dialog actionsLayout — 행동 버튼이 행의 폭을 채우는 stretch ([#5629](https://github.com/coco-de/coui/issues/5629)) ([#5674](https://github.com/coco-de/coui/issues/5674)) ([c025e7e](https://github.com/coco-de/coui/commit/c025e7e8eb60243ec8796466bd315c5e42cc5bdd))
* **core,flutter,web,figma,docs:** ✨ InputOtp lg 를 채운 칸으로 — surfaceContainer 면 · 입력 칸 primary 1.5, Show separator ([#5695](https://github.com/coco-de/coui/issues/5695)) ([5d8fd43](https://github.com/coco-de/coui/commit/5d8fd43a4066be2cc0afd3e21ef57ab9874306d4))
* **core,flutter,web,figma,docs:** ✨ Toast 기본을 디자이너 손편집의 어두운 말풍선으로 — inverse 쌍 · 모서리 16 · shadow-sm ([#5693](https://github.com/coco-de/coui/issues/5693)) ([cda01ea](https://github.com/coco-de/coui/commit/cda01ea7181a95e8421e8c922d81c956c3c6aa46))
* **core,flutter,web,figma:** ✨ Alert 제목을 톤의 색으로 — info · success · warning · destructive 는 on{Tone}Container ([#5683](https://github.com/coco-de/coui/issues/5683)) ([a548873](https://github.com/coco-de/coui/commit/a548873772c24c5413604ee9bff183867eeb9727))
* **core,flutter,web:** ✨ RadioGroup card 타일을 손편집 시안대로 — surface / primaryContainer 면, 선택 테두리 2, xl 타이틀 타일 ([#5694](https://github.com/coco-de/coui/issues/5694)) ([fcfbd29](https://github.com/coco-de/coui/commit/fcfbd297b9d4d46635643704b6dd48847f9e5493))
* **core,flutter,web:** ✨ 하단 바가 surface 면 · 12/8 패딩 · 기기 아래 안전 영역을 스스로 받는다 ([#5696](https://github.com/coco-de/coui/issues/5696)) ([717b997](https://github.com/coco-de/coui/commit/717b997f49bfca16e779575ce0158278178904e5))


### 버그 수정

* **core,flutter,web,docs:** 🐛 Scrollbar 가 내용 폭을 차지하지 않는다 — Web 은 오버레이 thumb, Flutter 는 스크롤러가 폭을 채운다 ([#5685](https://github.com/coco-de/coui/issues/5685)) ([#5697](https://github.com/coco-de/coui/issues/5697)) ([4898a60](https://github.com/coco-de/coui/commit/4898a60ba392936f44f3202595ddc829cd8756e3))
* **core,web:** 🐛 PhoneInput · ChipInput 안쪽 입력의 caret 이 잘리지 않게 모서리를 각지게 진술한다 ([#5676](https://github.com/coco-de/coui/issues/5676)) ([#5678](https://github.com/coco-de/coui/issues/5678)) ([2d8a3ee](https://github.com/coco-de/coui/commit/2d8a3eecb74e80a0a279016f8fd7fce426caa688))
* **core:** 🐛 나중에 진술한 다른 역할이 앞 역할의 크기·줄 상자를 이긴다 — FormattedInput 이 Flutter 에서 21px 줄을 잃던 것 ([#5677](https://github.com/coco-de/coui/issues/5677)) ([#5681](https://github.com/coco-de/coui/issues/5681)) ([f3e180b](https://github.com/coco-de/coui/commit/f3e180bbac32e49fcfb01a3368ea68a87f7d776b))
* **web:** 🐛 Carousel 이전/다음 버튼이 Flutter 처럼 페이드로 드러난다 — 페이드를 감싸는 앵커로 옮기고 banner 호버 영역을 루트로 ([#5686](https://github.com/coco-de/coui/issues/5686)) ([#5691](https://github.com/coco-de/coui/issues/5691)) ([e8c4937](https://github.com/coco-de/coui/commit/e8c493759f47f0d4cf156e06f7a91b2cb58a16e0))
* **web:** 🐛 CarouselBanner 썸네일의 placeholder 아이콘이 박스를 채운다 — 좌상단에 24px 로 붙던 것 ([#5699](https://github.com/coco-de/coui/issues/5699)) ([3cd8853](https://github.com/coco-de/coui/commit/3cd885389392e7474270d8ff65bf2022b4ff2534))
* **web:** 🐛 ChipGroup scroll 레이아웃이 Web 에서 스크롤된다 — 루트가 부모 폭에 클램프되고 스크롤 행이 칩 폭을 갖는다 ([#5687](https://github.com/coco-de/coui/issues/5687)) ([#5692](https://github.com/coco-de/coui/issues/5692)) ([73a062f](https://github.com/coco-de/coui/commit/73a062f0bdd3812bb04436d15dcea09538397aac))

## [0.163.0](https://github.com/coco-de/coui/compare/coui_web-v0.162.0...coui_web-v0.163.0) (2026-10-23)


### ⚠ BREAKING CHANGES

* **web:** 웹 FormattedInput 의 기본 폭이 내용 폭(≈178px)에서 부모 폭으로 바뀐다. 좁게 쓰던 웹 소비자는 감싼 요소(또는 css)로 폭을 줘야 하고, 루트에 classes: 'w-64' 를 얹는 방식은 w-full 과 겹쳐 이기지 못할 수 있다. Flutter 는 변화 없음.
* **core,flutter,web:** Select 트리거 기본 폭이 내용 폭(intrinsic)에서 부모 폭 채움(expand)으로 바뀐다 — Flutter 에서 loose 한 부모(Center · Column · Wrap)는 hug 대신 가용 폭을 채우고, 웹은 입력창 기본 폭(≈200) 대신 부모 폭을 채운다. 가로가 무한한 부모(Row)에서는 이전처럼 내용 폭이다. hug 로 되돌리려면 `popoverStyle: CorePopoverStyle(triggerSizing: .intrinsic)` 을 준다.

### 기능

* **core,flutter,web,figma,docs:** ✨ Chip shape — 양 끝이 반원인 pill 모양 선택지 ([#5664](https://github.com/coco-de/coui/issues/5664)) ([dc464a1](https://github.com/coco-de/coui/commit/dc464a1539cb94a31338e5e94f649ee4392400d2))
* **core,flutter,web,figma,docs:** ✨ InputOtp size — 큰 칸 lg ([#5631](https://github.com/coco-de/coui/issues/5631)) ([#5665](https://github.com/coco-de/coui/issues/5665)) ([b2416a8](https://github.com/coco-de/coui/commit/b2416a8ab70f0223b33a78af79be55644a318f5e)), closes [#5663](https://github.com/coco-de/coui/issues/5663)
* **core,flutter,web,figma,docs:** Toast 아이콘을 끌 수 있게 — showIcon (기본 켜짐) ([#5628](https://github.com/coco-de/coui/issues/5628)) ([#5636](https://github.com/coco-de/coui/issues/5636)) ([affc0ad](https://github.com/coco-de/coui/commit/affc0ad389fb166b48351dfb0ebdd0cdf6b5865f))
* **core,flutter,web,figma:** ✨ AppBar prominent — 한 줄에 큰 제목 ([#5632](https://github.com/coco-de/coui/issues/5632)) ([#5655](https://github.com/coco-de/coui/issues/5655)) ([71fb07c](https://github.com/coco-de/coui/commit/71fb07c267f43c8941fff74ccca13b1ce9c86635))
* **core,flutter,web,figma:** ✨ BottomActionBar — 화면 아래 고정 행동 영역 (새 컴포넌트) ([#5654](https://github.com/coco-de/coui/issues/5654)) ([10fd256](https://github.com/coco-de/coui/commit/10fd256158a56110b1fa34ab52017574cdd9ff8b)), closes [#5633](https://github.com/coco-de/coui/issues/5633)
* **core,flutter,web,figma:** ChatBubble 꼬리 쪽 모서리 — tailEdge · tailCornerRadius ([#5599](https://github.com/coco-de/coui/issues/5599)) ([c30d65e](https://github.com/coco-de/coui/commit/c30d65ecd4e23b43587ae1726410a46e74ef9afd))
* **core,flutter,web,figma:** CodeSnippet 줄 톤 — lineTones (성공 · 경고 · 오류 줄 띠) ([#5591](https://github.com/coco-de/coui/issues/5591)) ([81f9c04](https://github.com/coco-de/coui/commit/81f9c0462b3af9001333ae4499df19a28cd163c2))
* **core,flutter,web,figma:** Drawer 하단 시트 — 손잡이 · 설명 · 닫기 버튼 끄기 ([#5589](https://github.com/coco-de/coui/issues/5589)) ([d05b923](https://github.com/coco-de/coui/commit/d05b923f7f553c3abd8e27df60a680eba5bd9461))
* **core,flutter,web,figma:** NavigationBar 선택 점 — selectionMark · Figma 글자 탭 자세 ([#5590](https://github.com/coco-de/coui/issues/5590)) ([ff96d8a](https://github.com/coco-de/coui/commit/ff96d8a4406c05e56ff47748918c895766a83c85))
* **core,flutter,web,figma:** NavigationBarItem — 바 밖에서 쓰는 사이드바 한 줄 ([#5596](https://github.com/coco-de/coui/issues/5596)) ([2a35b6a](https://github.com/coco-de/coui/commit/2a35b6a444921d69a100889935eec12267c21231))
* **core,flutter,web,figma:** PageHeader · PanelHeader — 좁으면 행동이 글 아래로 ([#5592](https://github.com/coco-de/coui/issues/5592)) ([dc9970e](https://github.com/coco-de/coui/commit/dc9970ef72a366579d0042a3b108257908fa42f8))
* **core,flutter,web,figma:** Tabs 닫기 × — CoreTabItem.onClose 를 Tabs 도 그린다 ([#5604](https://github.com/coco-de/coui/issues/5604)) ([05c8139](https://github.com/coco-de/coui/commit/05c81395b501d388fc880bdfbc386bdb9dfa5738))
* **core,flutter,web,figma:** 화면 충실도 — 비교 시트 잔여 공백과 플랫폼 결함 (Epic [#5551](https://github.com/coco-de/coui/issues/5551)) ([e3e56a9](https://github.com/coco-de/coui/commit/e3e56a94ae7f8805e3c0bf0af83429d34b54921e))
* **core,flutter,web:** MockupDevice 화면 밝기 — screenBrightness · BrightnessScope ([#5601](https://github.com/coco-de/coui/issues/5601)) ([2261b00](https://github.com/coco-de/coui/commit/2261b00b84f851dcd347552ed3fb48cf7980f53d))


### 버그 수정

* **core,flutter,web:** 🐛 Select 트리거가 부모 폭을 채운다 — 필드 트리거 popover 의 expand 를 Select 에도 ([#5649](https://github.com/coco-de/coui/issues/5649)) ([#5651](https://github.com/coco-de/coui/issues/5651)) ([39498bc](https://github.com/coco-de/coui/commit/39498bc4832427c1bf23df6c5a1eb4dc1b77127c))
* **core,flutter,web:** AppBar centerTitle 을 재질과 무관하게 바 전체 기준으로 — 밀림 · 말줄임 ([#5615](https://github.com/coco-de/coui/issues/5615)) ([b1d73fd](https://github.com/coco-de/coui/commit/b1d73fdbead2a40a38caae8a4f71744cb31b8bbe))
* **core,flutter,web:** Tree 노드 빌더 넷을 계약에 — CoreTreeContract&lt;W&gt; ([#5610](https://github.com/coco-de/coui/issues/5610)) ([2b21b91](https://github.com/coco-de/coui/commit/2b21b91580a7ffb207e5d705b0cf576c87060569))
* **flutter,web:** 🐛 ThemeController — Flutter 팔레트가 높이 0 으로 접히던 것과 Web 선택 배지가 테두리 안쪽에 붙던 것을 고친다 ([#5644](https://github.com/coco-de/coui/issues/5644)) ([#5648](https://github.com/coco-de/coui/issues/5648)) ([53d31c7](https://github.com/coco-de/coui/commit/53d31c75a0e4de4e66e69a6d0cf2662355fdbaea))
* **web:** 🐛 FormattedInput 이 부모 폭을 채운다 — 웹 루트의 inline-flex 를 flex w-full 로 ([#5666](https://github.com/coco-de/coui/issues/5666)) ([#5668](https://github.com/coco-de/coui/issues/5668)) ([b30e5f0](https://github.com/coco-de/coui/commit/b30e5f04de6d646fee74b7768322bb7319b588d4))
* **web:** 🐛 overlay 패널을 top layer 로 올려 호스트 조상의 transform 에 좌표가 틀어지지 않게 한다 ([#5621](https://github.com/coco-de/coui/issues/5621)) ([#5625](https://github.com/coco-de/coui/issues/5625)) ([3b73122](https://github.com/coco-de/coui/commit/3b731227093539cd4c545e472becc41a12da816f))
* **web:** 🐛 TextField plain 이 쉬는 상태에 1px 테두리를 그리지 않게 한다 ([#5641](https://github.com/coco-de/coui/issues/5641)) ([#5645](https://github.com/coco-de/coui/issues/5645)) ([855e9d4](https://github.com/coco-de/coui/commit/855e9d48b0caca95e4ec5fae4ac0304fcef7140e))

## [0.162.0](https://github.com/coco-de/coui/compare/coui_web-v0.161.1...coui_web-v0.162.0) (2026-10-21)


### ⚠ BREAKING CHANGES

* CoUI v2 — 모든 브랜드 · 앱의 기본 렌더가 바뀌고(Dark CTA 흰색, 글자 역할 · Geist Mono, 한 겹 그림자, 부품 기본값), Badge 는 tone × variant × form 으로, 여러 계약 · Resolved 타입에 필수 칸이 늘었다. 옛 코드 → 새 코드 표는 [#5587](https://github.com/coco-de/coui/pull/5587) 본문에 있다.

### 기능

* CoUI v2 — Draft.v2 를 새 기본 모습으로 ([#5587](https://github.com/coco-de/coui/issues/5587)) ([196b4a0](https://github.com/coco-de/coui/commit/196b4a04c163818021d2dff37ca100fdab5d5cb2))


### 버그 수정

* **core,flutter,web,figma:** MockupDevice 그림자를 v1 두 겹으로 되돌린다 ([#5585](https://github.com/coco-de/coui/issues/5585)) ([b75ca8d](https://github.com/coco-de/coui/commit/b75ca8d2990c4588b5fa6f83a33d1e118183d5d1))

### CoUI v2 — 승격 머지 커밋(#5587) 아래 들어간 하위 PR

* **P1 색:** v2 색 자리 — 새 슬롯 6개(`onSurfaceSubtle` · `surfaceRaised` · `syntax*` 4)와 공용 구문 그룹, 기존 팔레트 · 매핑은 그대로 ([#5493](https://github.com/coco-de/coui/pull/5493))
* **P1 색:** CoUI Dark · HCDark 의 주 액션을 neutral 로 — Dark CTA · 선택 컨트롤 · 포커스 링이 흰색 ([#5500](https://github.com/coco-de/coui/pull/5500))
* **P2 글자:** 글자 역할 22 · Geist Mono · 21px ([#5494](https://github.com/coco-de/coui/pull/5494))
* **P2 글자:** DescriptionCard md · lg 제목을 라벨 한 단 위로, FormattedInput · ObjectInput 값 글자를 `codeMd` 로 ([#5501](https://github.com/coco-de/coui/pull/5501))
* **P2 글자:** Text 체인의 역할 순서 · 코드 줄 배율 · 서체 스택 (#5495 · #5496 · #5497) ([#5514](https://github.com/coco-de/coui/pull/5514))
* **P3 기하:** modal 반경 20 · stroke 1.5 · space 18 · 한 겹 검정 그림자와 Dark 세기 · scrim 0.6 ([#5487](https://github.com/coco-de/coui/pull/5487))
* **P4 기본값:** 입력 — Button 아이콘 · 간격 · 라벨 600, 입력 활성 경계 1.5, Radio 켜진 고리, Toggle 폭, Kbd 면, Chip 6/8/10 ([#5521](https://github.com/coco-de/coui/pull/5521))
* **P4 기본값:** 표시 — Avatar · Progress sm, 중립 트랙, Alert 가운데 정렬, Toast 올린 면, Tooltip 꼬리 0, EmptyState compact, Stat 패딩 ([#5516](https://github.com/coco-de/coui/pull/5516))
* **P4 기본값:** navshell — 판 안 행 6 · MenuItem 36 · Tabs 굵기 · Dialog 640 · Card filled · 판 surfaceBright ([#5517](https://github.com/coco-de/coui/pull/5517))
* **P4 기본값:** 제품 — ChatBubble 판 · TabPane 에디터 스트립 · Tree 코드 서체 · CodeSnippet · CodeDiff · MockupCode ([#5518](https://github.com/coco-de/coui/pull/5518))
* **P5 구조:** Badge 축 재설계 — tone × variant(filled · tonal · outlined) × form, 기본 neutral · tonal · label · md ([#5522](https://github.com/coco-de/coui/pull/5522))
* **P5 구조:** 입력 — TextArea footer · RadioGroup card 타일 · Radio description · Chip prefixLabel ([#5535](https://github.com/coco-de/coui/pull/5535))
* **P5 구조:** 표시 — Steps list · 공개 StepItem, Alert inline · leading, Progress tone · 라벨 칸, Stat filled 기본 · 단위 · 설명, Avatar shape ([#5532](https://github.com/coco-de/coui/pull/5532))
* **P5 구조:** navshell — NavigationBar 모드 칸 · item.badge · footer, CommandSearch(새), AppBar dense, Tabs pill 트랙 ([#5534](https://github.com/coco-de/coui/pull/5534))
* **P5 구조:** 제품 — ChatBubble plain · 꼬리 기본 꺼짐, TabPane 표시줄 · 닫기 24, Tree 줄 28, MockupDevice flat, MockupCode tone ([#5533](https://github.com/coco-de/coui/pull/5533))
* **P6 Figma:** TreeItem · TabPaneTab 세트, DefinitionList rich 값, Checkbox Show label, NavigationBarItem 상태 축 ([#5550](https://github.com/coco-de/coui/pull/5550))
* **고침:** CodeSnippet 단색 면 복사 버튼 포커스 링 ([#5523](https://github.com/coco-de/coui/pull/5523))
* **고침:** Dark 떠 있는 판의 선 `outlineSubtle` 을 neutral/800 으로 ([#5529](https://github.com/coco-de/coui/pull/5529))
* **고침:** v2 의 `@Deprecated` 시작 버전을 0.162 로 ([#5543](https://github.com/coco-de/coui/pull/5543))
* **P7 기준선:** v2 전체 파리티 baseline 재촬영 — 2,966항목 · 11,008파일 ([#5548](https://github.com/coco-de/coui/pull/5548))

옛 코드 → 새 코드 표와 되돌리는 한 줄은 [#5587](https://github.com/coco-de/coui/pull/5587) 본문에 있다. MockupDevice 그림자는 v1 그대로다([#5585](https://github.com/coco-de/coui/pull/5585)).

## [0.161.1](https://github.com/coco-de/coui/compare/coui_web-v0.161.0...coui_web-v0.161.1) (2026-10-21)


### 버그 수정

* **flutter,web,core:** Liquid Glass AppBar의 네이티브 표면 구성 개선 ([#5545](https://github.com/coco-de/coui/issues/5545)) ([de5e46f](https://github.com/coco-de/coui/commit/de5e46f0f21a00e4fc6173661bf5ac71a6b880b1))

## [0.161.0](https://github.com/coco-de/coui/compare/coui_web-v0.160.0...coui_web-v0.161.0) (2026-10-19)


### 기능

* Liquid Glass 내비게이션 제스처와 컴포넌트 재질 오버라이드 ([#5502](https://github.com/coco-de/coui/issues/5502)) ([24a90a2](https://github.com/coco-de/coui/commit/24a90a2f735728f13dee17676df24a5594e7e08a))


### 버그 수정

* align Web and Flutter Liquid Glass interactions ([#5506](https://github.com/coco-de/coui/issues/5506)) ([05d7eba](https://github.com/coco-de/coui/commit/05d7ebacd7b3938fc68fd5c308f76037c99fbb78))
* keep hidden glass surfaces idle until measurable ([#5510](https://github.com/coco-de/coui/issues/5510)) ([7fadf98](https://github.com/coco-de/coui/commit/7fadf98715514bf32cfa777308dcd34f0675b442))

## 0.127.15 (2026-06-16)

### Refactored
- #2585 — DaisyUI color 레이어 전면 제거 (color_style.dart 삭제 + chain naming M3화) (#2601)

---

## Unreleased

- feat(tree): mirror node drag/drop intent, target feedback and keyboard input (#5090).
- feat(tree): mirror the opt-in lazy loading, stable node ids, slots and windowed rendering (#5081).

## [0.160.0](https://github.com/coco-de/coui/compare/coui_web-v0.159.0...coui_web-v0.160.0) (2026-10-16)


### ⚠ BREAKING CHANGES

* **core,flutter,web,figma:** `CoreButtonVariant.link` · `CoreButtonStyle.hoverTextDecoration` · `Text.thenButton` 을 지웠다 — 링크는 `Link` / `Link.inlineSpan` / `plain`, `thenButton` 은 `Text.thenLink` 로 옮기고, secondary · destructive · 비활성 글자색과 라이트 `error-pressed` 값이 바뀌었으며 DatePicker · TimePicker 오류 트리거는 destructive 대신 `errorTriggerStyle`(테두리 · 포커스 링 `error`)로 그린다.
* **core,web,figma:** ResolvedColorScheme 생성자가 분류색 45슬롯(categoryRed … categoryGrayOutline)을 required 로 받는다 — resolved() 로 만드는 경로는 그대로다.
* **core,flutter,web:** 꺼진 custom Chip 은 seedColor 를 칠하지 않고 neutral 과 같은 무채(라벨 on-surface · on-surface-variant, 테두리 outline-variant)로 그려진다. seedColor 는 켜진 칩에만 닿는다.
* **core,flutter,web,figma:** Progress 의 팔레트 getter(.primary · .secondary · .tertiary · .surface · .surfaceContainer · .error · .success · .warning · .info · .outline)가 트랙(backgroundColor) 대신 채움(color)을 칠한다 — 트랙 색이 필요하면 withStyle(CoreProgressStyle(backgroundColor: …)) 을 쓴다(.transparent 는 지금처럼 트랙을 비운다). Web Progress · RadialProgress 의 트랙이 원시 채움색에서 기본 primary 대신 그 색을 옅게 따라간다. CoreToggleVariantStyle 생성자가 필수 인자 disabledInactiveThumb 를 받고, 비활성 꺼진 Toggle 손잡이가 surface 에서 disabledContent 로 바뀐다. Flutter Dialog 본문 기본 색이 onSurface 에서 onSurfaceVariant 로 바뀌고(Web 과 같아짐), 색을 말하지 않는 leading · trailing 슬롯이 Material 바깥 기본값 대신 패널 전경(onSurface)을 받는다 — 본문을 되돌리려면 CoreDialogStyle(contentStyle: CoreTextStyle(color: CoreColor.token(CoreColors.onSurface))).
* **core,flutter,web,figma:** `KeyboardShortcut`(Flutter·Web), `CoreKeyboardShortcutContract`·`CoreKeyboardShortcutStyle`·`CoreKeyboardShortcutTheme`, `CoreComponentTheme.keyboardShortcut`, Flutter `KeyboardShortcutDisplayMapper`·`KeyboardShortcutDisplayHandle`·`KeyboardShortcutDisplayBuilder`, `CoreKbdStyle.separatorTextStyle` 이 예고 없이 제거됐다 — `KeyboardShortcut(keys: k)` → `Kbd(keys: k)`, `spacing: s` → `kbdStyle: CoreKbdStyle(keySeparatorSpacing: s)`, `fromActivator(activator: a)` → `Kbd(keys: kbdKeysFromActivator(a))`(수정키 순서 Ctrl → Alt → ⌘ → Shift 가 Ctrl → Alt → Shift → ⌘ 로 바뀐다); 그대로 치환하면 "+" 가 사라지고 키캡 간격 기본값이 space2 에서 space4 로 바뀌며, `CoreKbdContract` 에 `label` 이 추가되고 Kbd 하나는 접근 이름 하나로 읽힌다.
* **core,flutter,web,figma:** CoreChipColor 에서 secondary · tertiary 가 없어지고(neutral · primary · custom 만 남는다 — 분류 표시 색은 Badge), CoreChipStyle.defaultsByVariant 가 defaultsByColor 로 바뀌고, CoreChipTheme.variantStyles 의 키가 CoreChipColor 에서 CoreChipVariant 로 바뀌어 색 키는 colorStyles 로 옮겨야 하고, resolveChip · resolveChipRules 가 variant 를 필수로 받고, Chip 의 꺼진 high 는 어느 색이든 무채(라벨 onSurface · 테두리 outlineVariant)가 되고, Figma Chip 의 색 축 이름이 Variant 에서 Color 로 바뀌고 secondary · tertiary 변형이 은퇴한다.
* **core,flutter,web,figma:** `CoreLinkStyle.underlineOffset` · `defaultColor` · `defaultUnderlineColor` 와 `Link.inlineSpan(underline:)` 를 제거하고 `Link.underline` 기본값을 true 에서 false 로 바꿨다 — 단독 링크의 상시 밑줄이 사라지므로 밑줄이 필요한 곳은 `underline: true` 를, 색은 `variant`(standard · muted)를 쓴다
* **core,flutter,web,figma:** Chip 의 꺼진 low 는 어느 Variant 든 무채(라벨 onSurfaceVariant · 테두리 outlineVariant)가 되고, neutral 꺼진 high 의 테두리는 outlineVariant, neutral 켜진 high 의 채움은 inverseSurface(라벨 inverseOnSurface)로 바뀌며, Chip · ChipInput 의 라벨 굵기가 500 에서 400 으로 바뀌고, CoreChipStyle.defaultLabelStyle 과 defaultsBySize 가 const 에서 final 이 되어 const 문맥에서는 쓸 수 없다.
* **core:** CoUI 팔레트의 neutral 원시값 15개(`CouiColorPresets.palette.neutral`)가 채도 50% 값으로 바뀌어, neutral 을 쓰는 표면 · 글자 · 테두리가 두 모드 모두 덜 푸르게 렌더된다(흰 바탕 대비는 단계마다 0.12 이내로 같다). 이전 색이 필요하면 자체 `PrimitiveColors` 팔레트를 `CoreSemanticMappingSet.standard.bind` 로 묶은 `CoreSchemeSource` 를 넘긴다.
* **core,flutter,web,figma:** 포커스 링 간격 띠의 기본값이 surface 에서 투명으로 바뀌어 대부분의 컨트롤에서 링과 컨트롤 사이가 비어 보이고(바탕을 모르는 컴포넌트만 CoreFocusRing.opaqueOffsetColor 로 띠를 칠한다), Web 의 focusRingScopedRule 은 box-shadow 대신 outline 선언을 내며 important 파라미터는 무시된다(@Deprecated), focusRingIsClassSafe 는 이제 outline 이 클래스로 표현되고 띠가 칠해지지 않을 때만 true 이다.
* **core,flutter,web,figma:** 12개 컨트롤(TextField · TextArea · TimePicker · PhoneInput · InputOTP · ChipInput · ObjectInput · ItemPicker · FileInput · Checkbox · RadioGroup · MultipleChoice)의 enabled 테두리 기본값이 outline-variant 에서 outline 으로 바뀌어 렌더가 달라지고, 글자 입력 9곳의 hover 테두리는 on-surface 가 되며(TextField · TextArea 는 outline 에서 바뀌고, 나머지 7곳은 hover 테두리가 새로 생긴다), TextField 를 합성하는 Select · Autocomplete · ColorPicker 와 Fieldset 의 테두리도 함께 움직이고, Web FileInput 의 hover 는 primary 글자색 · 배경 대신 테두리 단계가 되며, CoreChipInputStyle · CoreObjectInputStyle · CoreItemPickerStyle · CorePhoneInputStyle · CoreInputOtpStyle · CoreFileInputStyle 에 hoverBorderColor 가 CoreTimePickerStyle 에 segmentHoverBorderColor 가 더해지고 Web resolveChipInputRules 는 enabled 를 required 로 받는다.
* **core,flutter,web:** Scrollbar 의 기본 모양이 바뀐다 — thumb 이 outline 불투명에서 on-surface 50% 알파로, 두께 7 에서 6 으로, 반경 4 에서 알약으로 바뀌고 가장자리에서 2 떨어진다. Web 은 스크롤바가 차지하는 폭이 7 에서 10 으로 늘어 내용 폭이 3 줄어든다. thin 의 두께는 3.5 에서 3 이 된다. CoreScrollbarStyle 에 thumbInset · hoverThumbColor · hoverThickness 가 추가될 뿐 제거 · 개명된 공개 표면은 없다.
* **core,figma:** Skeleton 기본값 렌더가 바뀐다 - 맥동 시작 50% -> 70%, rectangular 반경 4 -> 8, text 줄 16 / 간격 8 -> 12 / 12 (세트 높이 64 -> 60). 옛 모양을 지키려면 CoreSkeletonStyle(fromOpacity: CoreOpacity.opacity50, lineHeight: CoreSize.size16, lineSpacing: CoreSpace.space8, borderRadius: CoreBorderRadius.all(CoreRadius.radius4)) 로 덮는다. lineHeight 만 덮던 호출자는 간격이 8 -> 12 라 줄 사이가 4px 넓어진다.
* **core,flutter,web,figma:** 모든 Lucide 아이콘의 획이 크기 ÷ 12 에서 max(1.25, 크기 ÷ 16)(토큰 px)으로 바뀌어 렌더가 달라지고, CoreCheckboxStyle.defaultMarkThickness 가 1.5 에서 1.25 로 내려가며(일부 선택 가로줄 두께), Flutter resolveIcon 은 icon · data 인자를 받고 ResolvedIcon 은 svgString 을 요구하며 ResolvedCheckbox 는 checkmarkSize 를 없애고 disabledCheckmarkIconStyle 을 더한다.

### 기능

* **core,figma:** Skeleton 리디자인 — 맥동 시작 70%, 사각형 반경 8, 텍스트 줄 12 / 간격 12 ([#5408](https://github.com/coco-de/coui/issues/5408)) ([c7fe05d](https://github.com/coco-de/coui/commit/c7fe05da77c0280980bf61185126261f2d06a1d1))
* **core,flutter,web,figma:** Button 리디자인 — secondary 는 container 로, destructive 는 채움으로, link 는 걷어내고 피커 오류는 트리거 스타일로 옮긴다 ([#5486](https://github.com/coco-de/coui/issues/5486)) ([3a1ca62](https://github.com/coco-de/coui/commit/3a1ca6279c01fb04231674cecbe2cee446c85d20))
* **core,flutter,web,figma:** Chip 꺼진 low 를 무채로, neutral 선택을 반전 채움으로, 라벨을 400 으로 한다 ([#5450](https://github.com/coco-de/coui/issues/5450)) ([570d47d](https://github.com/coco-de/coui/commit/570d47d24304202fd8a89ea986412d71ab6c58ba))
* **core,flutter,web,figma:** Chip 색 축을 neutral · primary 둘로 줄이고 꺼진 모양 축 variant(outlined · filled)를 더한다 ([#5458](https://github.com/coco-de/coui/issues/5458)) ([b76d0f2](https://github.com/coco-de/coui/commit/b76d0f2eb675bc847c9705b517a25f2dc2eca59e))
* **core,flutter,web,figma:** Kbd 키캡 리디자인 — surface 채움 · outline-subtle 헤어라인 · 키마다 shadow/xs ([#5407](https://github.com/coco-de/coui/issues/5407)) ([d93a927](https://github.com/coco-de/coui/commit/d93a927fba86f85a9c910fbc9ec21acbe64de86c))
* **core,flutter,web,figma:** Kbd 키캡을 나란히 놓고 한 이름으로 읽으며 KeyboardShortcut 을 지운다 ([#5473](https://github.com/coco-de/coui/issues/5473)) ([9eab38a](https://github.com/coco-de/coui/commit/9eab38afc10159d4422cbc29e9f068484bdc0951))
* **core,flutter,web,figma:** Label 비활성 글자 · 필수 표시 · 아이콘을 disabled-content 한 색으로 칠한다 ([#5403](https://github.com/coco-de/coui/issues/5403)) ([fe9619a](https://github.com/coco-de/coui/commit/fe9619ac837457119835e14b6e4f1d42985508e1))
* **core,flutter,web,figma:** Link 리디자인 — 시맨틱 색 link, Variant × Underline, 상호작용 밑줄 ([#5451](https://github.com/coco-de/coui/issues/5451)) ([35c7cb2](https://github.com/coco-de/coui/commit/35c7cb21265162179e4e5a4b86e642ae08f6bad8))
* **core,flutter,web,figma:** Lucide 아이콘 획을 크기가 정하는 규칙 하나로 — 체크박스 가로줄은 규칙 하한에 맞춘다 ([#5399](https://github.com/coco-de/coui/issues/5399)) ([f2ff87e](https://github.com/coco-de/coui/commit/f2ff87e98a54e36d8c309ba95dd17c561715ef86))
* **core,flutter,web,figma:** 컨트롤 경계를 outline 으로, 글자 입력 hover 를 on-surface 로 — 아홉 컨트롤에 hover 테두리 단계를 둔다 ([#5416](https://github.com/coco-de/coui/issues/5416)) ([483e573](https://github.com/coco-de/coui/commit/483e573c899fe4435715967815fa4b758325b1e7))
* **core,flutter,web,figma:** 포커스 링 간격 띠를 기본 투명으로 하고 바탕을 모르는 곳만 surface 로 칠한다 ([#5425](https://github.com/coco-de/coui/issues/5425)) ([c2f7d9c](https://github.com/coco-de/coui/commit/c2f7d9c34514c3904416c3d39c2ae4cf66352ef7))
* **core,flutter,web:** Scrollbar 리디자인 — 알약 thumb · 가장자리 여백 · hover 두께 ([#5409](https://github.com/coco-de/coui/issues/5409)) ([cc770c3](https://github.com/coco-de/coui/commit/cc770c396f8efb668f039b31629c3898fe229b1a))
* **core,flutter,web:** 밀도 축 — 간격 · 컨트롤 행 높이 · 행의 모서리를 사다리 위에서 한 칸 옮긴다 ([#5426](https://github.com/coco-de/coui/issues/5426)) ([f83b8bc](https://github.com/coco-de/coui/commit/f83b8bcab954add88c97cf5cb19515ddbec2e772))
* **core,flutter,web:** 밀도 축 후속 — 사다리에 앉은 필드 셋 · resolver 로 올린 간격 · 양쪽에 닿는 여백 ([#5436](https://github.com/coco-de/coui/issues/5436)) ([642e9db](https://github.com/coco-de/coui/commit/642e9db2a082b6b026c85a64691ea6d0a815540a))
* **core,flutter,web:** 타입 스케일의 역할에 서체를 적어 제목에 표시용 서체를 쓸 수 있게 한다 ([#5410](https://github.com/coco-de/coui/issues/5410)) ([81351d9](https://github.com/coco-de/coui/commit/81351d9ee56a6e8340eba515f60a72bf3aee8739))
* **core,flutter,web:** 한국어 어절 단위 줄바꿈 — Text 체인의 keepAll ([#5457](https://github.com/coco-de/coui/issues/5457)) ([6c03a48](https://github.com/coco-de/coui/commit/6c03a48807249e3589c560aa02e03d0bcb58be02))
* **core,web,figma:** 브랜드 밖 분류색(category) — 시맨틱 45슬롯과 원시값 117개를 더한다 ([#5474](https://github.com/coco-de/coui/issues/5474)) ([d635e4a](https://github.com/coco-de/coui/commit/d635e4a17eebfbcae6ad874693b515cf56b89f5e))


### 버그 수정

* **core,flutter,web,figma:** 두 플랫폼 결함 넷 — Dialog 글자색 출처 · Progress 색 체인 · TabPane tabPadding · 비활성 Toggle 꺼진 손잡이 ([#5476](https://github.com/coco-de/coui/issues/5476)) ([85df32c](https://github.com/coco-de/coui/commit/85df32c36bd7ba98cfdec3893a5f88930893d66e))
* **core,flutter,web:** 꺼진 custom Chip 을 neutral 과 같은 무채로 그린다 ([#5477](https://github.com/coco-de/coui/issues/5477)) ([464517d](https://github.com/coco-de/coui/commit/464517d2309245d94fdb9f82387616c105036eab))
* **core:** neutral 원시값 채도를 50% 로 낮춘다 ([#5447](https://github.com/coco-de/coui/issues/5447)) ([86355b8](https://github.com/coco-de/coui/commit/86355b88427b965c67366afcca57e35f0b0ddf3b))
* **flutter,web,figma:** [#5429](https://github.com/coco-de/coui/issues/5429) — 서페이스 재질을 두 플랫폼이 같은 자리에 그린다 ([#5435](https://github.com/coco-de/coui/issues/5435)) ([79e24e4](https://github.com/coco-de/coui/commit/79e24e401d141219226d3a98e2efb02681b1b56a))
* **flutter,web,figma:** 서페이스 재질 파리티 후속 — 배지 재질 · 토큰 알파 × 몫 · 림은 진술한 스택에만 ([#5461](https://github.com/coco-de/coui/issues/5461)) ([92ee096](https://github.com/coco-de/coui/commit/92ee09639dfed6fbd439ecb51c0b471bbd6ea4f4))
* **web:** [#5448](https://github.com/coco-de/coui/issues/5448) — NavigationBar 바 모드 아이템 칩이 칸 폭을 채워 가운데에 놓인다 ([#5449](https://github.com/coco-de/coui/issues/5449)) ([9c8d84f](https://github.com/coco-de/coui/commit/9c8d84fe9ba6af366a9f2d40eb1580840209c9c9))

## [0.159.0](https://github.com/coco-de/coui/compare/coui_web-v0.158.1...coui_web-v0.159.0) (2026-10-12)


### ⚠ BREAKING CHANGES

* **core,flutter,web:** CoUI `:root` 의 프리미티브 CSS 변수 64개(`--coui-neutral-pure-white` … `--coui-error-darkest`)가 `--coui-<family>-<step>` 67개로 바뀌고 CoUI 기본 테마 색이 바뀐다(브랜드 PrimitiveColors 출력은 그대로). `CoreSurfaceToken.opacity` 의 타입이 `double` 에서 `CoreSurfaceOpacity` 로 바뀐다(`opacityIn(theme)` 또는 `.light` · `.dark` 로 읽는다). `ResolvedColorScheme` 생성자가 `outlineSubtle` 을 required 로 받는다. display · title 역할 굵기가 700 이 되고 Card 머리글 · Footer 섹션 제목 · EmptyState 제목이 역할 굵기를 따른다(Steps · Stepper 는 지금 단계만 700). 컨트롤 반경이 크기마다 달라진다(xs 6 · sm 8 · md 10 · lg 12 · xl 14 · xl2 16, 크기 없이 합성된 버튼 · 입력은 md 10). `CategoryBreakdown` 기본 범주 색에서 `tertiary` 가 빠진다(7 → 6색). `CoreMockupDeviceStyle` 의 하드웨어 색 기본값 12개가 Semantic 고정 슬롯에서 디자이너 사본 hex 로 바뀌어, 기기 몸체가 브랜드 테마에서도 브랜드 primary 를 따르지 않는다.
* **core,flutter,web:** Flutter · Web `TripleDots`, `CoreTripleDotsContract` · `CoreTripleDotsStyle` · `CoreTripleDotsTheme`, `CoreComponentTheme.tripleDots` 를 제거했다. 대체는 `Icon(LucideIcons.ellipsis)` (세로는 `LucideIcons.ellipsisVertical`)이고, count · dotSize · spacing 은 대응이 없으며 색은 `iconStyle` 로, 접근 가능한 이름은 호출하는 쪽이 붙인다.

### 기능

* **core,flutter,web:** CoUI 컬러 개편 — 고정 hex 숫자 단계 팔레트 · primary 잉크 · tertiary = primary ([#5339](https://github.com/coco-de/coui/issues/5339)) ([1c3de79](https://github.com/coco-de/coui/commit/1c3de79bea3e4d87a00cc0e591f8f10833c79bc6))
* **core,flutter,web:** TripleDots 를 제거한다 — 대체는 Icon(LucideIcons.ellipsis) ([#5390](https://github.com/coco-de/coui/issues/5390)) ([6990968](https://github.com/coco-de/coui/commit/6990968a9f29c218d070357637d9960d04c8a47c))

## [0.158.1](https://github.com/coco-de/coui/compare/coui_web-v0.158.0...coui_web-v0.158.1) (2026-10-11)


### 버그 수정

* **flutter,web:** Pagination 행이 가용 폭을 넘으면 단계적으로 줄인다 ([#5365](https://github.com/coco-de/coui/issues/5365)) ([e4b4ddd](https://github.com/coco-de/coui/commit/e4b4ddd3d2472e5666bee14e33621ee178514ac9))

## [0.158.0](https://github.com/coco-de/coui/compare/coui_web-v0.157.0...coui_web-v0.158.0) (2026-10-10)


### ⚠ BREAKING CHANGES

* **core:** MockupBrowser의 기본 렌더가 툴바 오버레이와 캡슐 구조로 바뀌고, 기본 chromeWidth가 6에서 0으로, radius가 16에서 14로, 주소 텍스트가 labelMedium에서 labelSmall로 바뀌며 신호등이 시맨틱 상태색을 따릅니다. 기존 속성 이름과 동작은 유지합니다.
* **mockup:** CoreMockupDeviceLayout.compute callers must provide systemBarReferenceScale and landscapeSystemBarReferenceScale. MockupDevice system chrome now retains its authored dimensions when width changes; explicit reference-scale style overrides control its size.

### 기능

* **core,flutter,web:** 라벨 SwitchField·Checkbox 행에 테마로 켜는 최소 높이 슬롯 ([#5357](https://github.com/coco-de/coui/issues/5357)) ([fabc35b](https://github.com/coco-de/coui/commit/fabc35bc2a2ff2027487ffcdc6ac15d5a3d815bf))
* **core,flutter,web:** 추이 차트 TrendChart — 시계열 선 · 막대 + 기간 칩 + 요약 슬롯 ([#5360](https://github.com/coco-de/coui/issues/5360)) ([aad6259](https://github.com/coco-de/coui/commit/aad6259d50eb674dace93c380de1cbe3f11f3d9e))
* **core,flutter,web:** 카테고리 분포 CategoryBreakdown — 가로 막대 · 도넛 + 범례 · 접근성 ([#5362](https://github.com/coco-de/coui/issues/5362)) ([d77192c](https://github.com/coco-de/coui/commit/d77192ccf0954efe8b3f79a2f7eac3abb187a2b7))
* **core:** MockupBrowser 툴바·캡슐 리디자인 ([#5343](https://github.com/coco-de/coui/issues/5343)) ([33b5c33](https://github.com/coco-de/coui/commit/33b5c3365d58299aa2b4889ad8a58571ff0f442f))
* **flutter,web:** 컴포넌트 chrome 11개 언어 — slang 단일 원본 + slang_gpt ([#5354](https://github.com/coco-de/coui/issues/5354)) ([5797ca7](https://github.com/coco-de/coui/commit/5797ca72adeff2f96dd68a0e75f723225002d0dc))


### 버그 수정

* **flutter,web:** Pagination 라벨 모드 이전/다음 버튼 폭을 콘텐츠로 정한다 ([#5363](https://github.com/coco-de/coui/issues/5363)) ([1545281](https://github.com/coco-de/coui/commit/1545281332b13d394fe17a828dc1433f78fbca52))
* **flutter,web:** 가로 Stepper 단계 열이 행 폭을 넘지 않게 한다 ([#5356](https://github.com/coco-de/coui/issues/5356)) ([0284f1f](https://github.com/coco-de/coui/commit/0284f1f46f1e363d90a208c126702cf7c3030357))
* **flutter:** 컴포넌트 기본 아이콘을 패키지에 번들해 네트워크 없이 그린다 ([#5358](https://github.com/coco-de/coui/issues/5358)) ([e67dbf5](https://github.com/coco-de/coui/commit/e67dbf5afe27c9a29b95f75eb02a91860d868530))
* **mockup:** preserve system chrome geometry when resizing ([#5345](https://github.com/coco-de/coui/issues/5345)) ([e53e4cc](https://github.com/coco-de/coui/commit/e53e4cc4f00c454e574e21f6d8fdef9a7de7ca33)), closes [#5344](https://github.com/coco-de/coui/issues/5344)

## [0.157.0](https://github.com/coco-de/coui/compare/coui_web-v0.156.0...coui_web-v0.157.0) (2026-10-08)


### ⚠ BREAKING CHANGES

* **core,flutter,web:** MockupDevice 의 gestureBarHeight · gestureBarOffset 단위가 px 에서 iOS pt × 화면 배율로 바뀌고 gestureBarWidthRatio 는 deprecated 이며, CoreMockupDeviceLayout.compute · safeAreaInsets 의 시그니처와 ResolvedMockupDevice 필드가 바뀌고, mockupDeviceStyle.containerStyle.backgroundColor 로는 몸체 색을 더 이상 바꿀 수 없으며 (railColor · frameColor 를 쓴다), 하드웨어 기본 색이 hex 에서 Semantic 고정 슬롯으로 바뀌어 기본 모노크롬에서는 몸체 중간이 더 어둡고(#7d7f82 → #4d4e51) 렌즈 코어의 파란 링이 회색조가 되며 브랜드 램프를 읽는 매핑에서는 기기가 브랜드 색을 띤다

### 기능

* **core,flutter,web:** MockupDevice 리디자인 — 기기 모양 · 상태 표시줄 · 홈 인디케이터를 디자이너 사본대로 그린다 ([#5333](https://github.com/coco-de/coui/issues/5333)) ([f7a292c](https://github.com/coco-de/coui/commit/f7a292cd81984043d93eede87029f310c5e09db2))

## [0.156.0](https://github.com/coco-de/coui/compare/coui_web-v0.155.1...coui_web-v0.156.0) (2026-10-07)


### ⚠ BREAKING CHANGES

* **flutter:** iOS · Android 에서 CoUIApp 의 기본 배율이 1.25 에서 1 로 바뀌고 AdaptiveScaling.mobile 이 1 이 되어 scaling: .mobile 을 명시한 앱도 1.25 를 잃는다 — 이전 크기를 유지하려면 CoUIApp(scaling: const AdaptiveScaling(1.25)) 를 넘긴다.
* **core,flutter,web:** `CoreSkeletonStyle.duration` 은 이제 두 플랫폼 모두 맥동 왕복 한 번(쉼 → 정점 → 쉼)의 길이이고 기본값은 2000ms 다 — Flutter 에서 `duration` 을 직접 넘기던 호출자는 같은 값으로 두 배 빠르게 맥동하므로 지금 속도를 지키려면 값을 두 배로 넘긴다(Web 은 뜻이 같다).
* **core,flutter,web:** Skeleton(Flutter · Web)의 기본 생성자 · Skeleton.circle · Skeleton.text · copyWith 에서 enabled 파라미터가, CoreSkeletonContract 에서 enabled getter 가 제거됐다 — `Skeleton(enabled: isLoading)` 은 `if (isLoading) Skeleton(...)` 로 옮긴다. enabled: false 가 남기던 자리가 없어지므로 형제를 세어 간격을 주는 레이아웃(Flutter Column(spacing:), Web space-y-*)에서는 간격이 한 칸 줄어든다. asSkeleton(enabled:) 는 그대로다.

### 기능

* **core,flutter,web:** LoadingRegion — 로딩 알림을 영역 단위 한 번으로 ([#5309](https://github.com/coco-de/coui/issues/5309)) ([ad8aebc](https://github.com/coco-de/coui/commit/ad8aebc1464fb7ee42019e4a42fdfad626658615)), closes [#5281](https://github.com/coco-de/coui/issues/5281)
* **core,flutter,web:** Skeleton 의 enabled 를 제거한다 — 그릴지는 호출하는 쪽 조건이 정한다 ([#5275](https://github.com/coco-de/coui/issues/5275)) ([751cb4f](https://github.com/coco-de/coui/commit/751cb4f0c8d13db35e26278c907613c2edf41278))
* **core,flutter,web:** Tree 노드별 맥락 메뉴 — 행 우클릭에 ContextMenu 항목 (nodeContextMenu) ([#5273](https://github.com/coco-de/coui/issues/5273)) ([766ee95](https://github.com/coco-de/coui/commit/766ee9559bdd365e98a43a8a36e64a00adb68584))
* **core,flutter,web:** 동작 줄이기에서 Skeleton 맥동을 쉼 끝에 멈춘다 ([#5307](https://github.com/coco-de/coui/issues/5307)) ([d21f267](https://github.com/coco-de/coui/commit/d21f2673d6de056c2390f8d3858d0e4fb9a0e4f8)), closes [#5280](https://github.com/coco-de/coui/issues/5280)
* **core:** a11y/pointer-target-min 24 를 내보내고, 장치가 지키는 24 를 그 값 하나로 읽는다 ([#5292](https://github.com/coco-de/coui/issues/5292)) ([21ba169](https://github.com/coco-de/coui/commit/21ba1698ad8f0d5d3d9d1f96683a17bac0b74e1e)), closes [#5223](https://github.com/coco-de/coui/issues/5223)
* **flutter:** asSkeleton · SkeletonTheme 폐기 예고 — 대체는 Skeleton + LoadingRegion ([#5310](https://github.com/coco-de/coui/issues/5310)) ([9c318b6](https://github.com/coco-de/coui/commit/9c318b6fc99cb8a8822748d01b83840c9f493f3d))
* **flutter:** 휴대폰 기본 배율을 1.25 에서 1 로 — AdaptiveScaling.mobile 을 1 로 ([#5316](https://github.com/coco-de/coui/issues/5316)) ([98f161e](https://github.com/coco-de/coui/commit/98f161e839f193962b3625aae0962c1acbebd00e)), closes [#5311](https://github.com/coco-de/coui/issues/5311)
* **toggle:** 스위치에 전환 중에만 뜨는 유리 렌즈를 단다 ([#5196](https://github.com/coco-de/coui/issues/5196)) ([ae43134](https://github.com/coco-de/coui/commit/ae431340e562c006093995d370ce962ab513dc75))


### 버그 수정

* **core,flutter,web,figma:** TextField 상자가 control-size 를 최소 높이로 읽는다 — md 이상이 Button · 캔버스와 같은 높이 ([#5284](https://github.com/coco-de/coui/issues/5284)) ([f77427d](https://github.com/coco-de/coui/commit/f77427def287a6c065de9c7a3ac6efa44e7e427d)), closes [#5222](https://github.com/coco-de/coui/issues/5222)
* **core,flutter,web:** Skeleton 맥동 duration 을 왕복 한 번으로 — 두 플랫폼 같은 속도 · 같은 곡선 ([#5289](https://github.com/coco-de/coui/issues/5289)) ([151c820](https://github.com/coco-de/coui/commit/151c820de9ca75f8ebfca7bc0beaa2f3306ab667)), closes [#5279](https://github.com/coco-de/coui/issues/5279)
* **figma:** 캔버스가 코드와 같은 모양을 그리게 맞춘다 — 기본값 · Tabs 탭 3 · 아이콘 크기 ([#5308](https://github.com/coco-de/coui/issues/5308)) ([70766d5](https://github.com/coco-de/coui/commit/70766d55f98c68c819c3b8b847cdd9a6a37e33c3))

## [0.155.1](https://github.com/coco-de/coui/compare/coui_web-v0.155.0...coui_web-v0.155.1) (2026-10-03)


### 버그 수정

* **flutter:** scrollbar semantics의 본문 클릭 차단 수리 ([#5266](https://github.com/coco-de/coui/issues/5266)) ([e266186](https://github.com/coco-de/coui/commit/e26618638c8d84e26c79b02d1ba040a3638e37fe))

## [0.155.0](https://github.com/coco-de/coui/compare/coui_web-v0.154.0...coui_web-v0.155.0) (2026-10-03)


### 기능

* **core,flutter,web:** Tree 이름 바꾸기를 밖에서 시작하는 컨트롤러 (CoreTreeController) ([#5253](https://github.com/coco-de/coui/issues/5253)) ([b258990](https://github.com/coco-de/coui/commit/b25899019c56c038e6658380039b67597a658f4e))

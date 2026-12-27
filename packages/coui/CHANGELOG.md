# Changelog

## [0.8.0](https://github.com/coco-de/coui/compare/coui-v0.7.0...coui-v0.8.0) (2026-12-27)


### 기능

* **layout:** ✨ StepItem 끝에 단추를 두고 긴 제목을 줄바꿈할 수 있게 한다 ([#431](https://github.com/coco-de/coui/issues/431)) ([a9fb6b7](https://github.com/coco-de/coui/commit/a9fb6b7dc1e4d8c2a3f38e5defb10d2d5b513cc0)), closes [#430](https://github.com/coco-de/coui/issues/430)

## [0.7.0](https://github.com/coco-de/coui/compare/coui-v0.6.0...coui-v0.7.0) (2026-12-25)


### 기능

* **navigation-bar:** 개수 배지 예시를 primary 톤으로 바꾼다 ([#382](https://github.com/coco-de/coui/issues/382)) ([80a7355](https://github.com/coco-de/coui/commit/80a7355740e2625aedb1cb1a36ce7f057d9716fb))
* **overlay:** ✨ CoachMark 를 더하고 StepItem 에 카드형 · 번호 · 설명을 둔다 ([#428](https://github.com/coco-de/coui/issues/428)) ([47587e9](https://github.com/coco-de/coui/commit/47587e9a964612300cad32e4f15fdbb98fa71c19)), closes [#427](https://github.com/coco-de/coui/issues/427)

## [0.6.0](https://github.com/coco-de/coui/compare/coui-v0.5.0...coui-v0.6.0) (2026-12-12)


### 기능

* **color-picker:** ✨ 스펙트럼 상자와 hex 입력을 그 자리에 그리는 spectrum 표시 방식 ([#309](https://github.com/coco-de/coui/issues/309)) ([a49ddd6](https://github.com/coco-de/coui/commit/a49ddd660ec1bcbb474bbe09b7ec0b8db66587d0)), closes [#304](https://github.com/coco-de/coui/issues/304)

## [0.5.0](https://github.com/coco-de/coui/compare/coui-v0.4.0...coui-v0.5.0) (2026-12-12)


### 기능

* **sortable:** ✨ 정렬하지 않는 끝 칸(trailing)과 격자 줄 사이 간격을 둔다 ([#308](https://github.com/coco-de/coui/issues/308)) ([c90a28c](https://github.com/coco-de/coui/commit/c90a28c9d02f02eedc7f65eab03aec716899906f)), closes [#305](https://github.com/coco-de/coui/issues/305)

## [0.4.0](https://github.com/coco-de/coui/compare/coui-v0.3.0...coui-v0.4.0) (2026-12-12)


### 기능

* **sortable:** ✨ 길게 눌러 집기 · 손잡이 없는 행의 키보드 · 열 격자 ([#299](https://github.com/coco-de/coui/issues/299)) ([004d057](https://github.com/coco-de/coui/commit/004d0572bf17fe7257301440e85dc1e5aaef7f6b)), closes [#282](https://github.com/coco-de/coui/issues/282)

## [0.3.0](https://github.com/coco-de/coui/compare/coui-v0.2.1...coui-v0.3.0) (2026-12-07)


### ⚠ BREAKING CHANGES

* **skills:** the 26 hand-written skills (coui-button, coui-theme and the rest) are removed. The generated skills coui-flutter and coui-web replace them.

### 기능

* **skills:** generate agent skills from the documentation catalog ([#161](https://github.com/coco-de/coui/issues/161)) ([b91822b](https://github.com/coco-de/coui/commit/b91822bc64b59a469295c7e7c6bcbe57219af57a))


### 문서

* update package guides and showcase Miracle Alarm ([#181](https://github.com/coco-de/coui/issues/181)) ([0ae1f6d](https://github.com/coco-de/coui/commit/0ae1f6d6fa1db3e19b904a397232d38ea8ab4731))

## [0.2.1](https://github.com/coco-de/coui/compare/coui-v0.2.0...coui-v0.2.1) (2026-11-30)


### 버그 수정

* **deps:** align Flutter and Web with released Core ([84b866d](https://github.com/coco-de/coui/commit/84b866d65d7980cc3fb1d408cefb81e4694ca1e0))

## [0.2.0](https://github.com/coco-de/coui/compare/coui-v0.1.1...coui-v0.2.0) (2026-10-07)


### ⚠ BREAKING CHANGES

* **flutter:** iOS · Android 에서 CoUIApp 의 기본 배율이 1.25 에서 1 로 바뀌고 AdaptiveScaling.mobile 이 1 이 되어 scaling: .mobile 을 명시한 앱도 1.25 를 잃는다 — 이전 크기를 유지하려면 CoUIApp(scaling: const AdaptiveScaling(1.25)) 를 넘긴다.

### 기능

* **flutter:** 휴대폰 기본 배율을 1.25 에서 1 로 — AdaptiveScaling.mobile 을 1 로 ([#5316](https://github.com/coco-de/coui/issues/5316)) ([98f161e](https://github.com/coco-de/coui/commit/98f161e839f193962b3625aae0962c1acbebd00e)), closes [#5311](https://github.com/coco-de/coui/issues/5311)

## [0.1.1](https://github.com/coco-de/coui/compare/coui-v0.1.0...coui-v0.1.1) (2026-10-01)


### 버그 수정

* **web:** CoUIWeb·CoUIThemeController 소스 doc 정정 + CSS 없는 테마 이름 30개 deprecate ([#5133](https://github.com/coco-de/coui/issues/5133)) ([ec9c4e0](https://github.com/coco-de/coui/commit/ec9c4e0b574e647d995d42a213f84b4d24bcfa2b))

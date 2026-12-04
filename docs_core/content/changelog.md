---
title: Changelog
description: CoUI의 버전별 변경 사항입니다. Flutter · Web · Core 패키지는 버전을 따로 매겨 배포됩니다.
design: true
---

# Changelog

<ReleaseTimeline />

## 패키지별 CHANGELOG

타임라인은 최근 릴리스만 보여 줍니다. 전체 이력: [coui_flutter](https://github.com/coco-de/coui/blob/main/packages/coui_flutter/CHANGELOG.md) · [coui_web](https://github.com/coco-de/coui/blob/main/packages/coui_web/CHANGELOG.md) · [coui_core](https://github.com/coco-de/coui/blob/main/packages/coui_core/CHANGELOG.md).

## 현재 버전과 Git 태그

패키지별 현재 버전과 해당 소스의 Git 태그입니다. 게시 이력은 pub.dev에서 확인할 수 있습니다.

### coui_flutter

[pub.dev에서 coui_flutter 보기](https://pub.dev/packages/coui_flutter/versions)

<CurrentVersion package="coui_flutter" />

<CurrentVersion package="coui_flutter" tag="true" />

### coui_web

[pub.dev에서 coui_web 보기](https://pub.dev/packages/coui_web/versions)

<CurrentVersion package="coui_web" />

<CurrentVersion package="coui_web" tag="true" />

### coui_core

[pub.dev에서 coui_core 보기](https://pub.dev/packages/coui_core/versions)

<CurrentVersion package="coui_core" />

<CurrentVersion package="coui_core" tag="true" />

## 특정 버전에 고정하기

`pubspec.yaml`의 `dependencies`에 사용할 패키지의 정확한 버전을 적습니다. 다음은 Flutter 예시입니다.

```yaml
dependencies:
  coui_flutter: 0.200.0
```

Jaspr 프로젝트에서는 `coui_web: 0.196.0`처럼 Web 패키지 버전을 적습니다. Pub이 플랫폼 패키지의 제약에 맞는 `coui_core`를 함께 설치합니다. 앱에서 같은 패키지 조합을 재현하려면 `pubspec.lock`을 커밋하세요.

다른 버전을 설치할 때는 위 pub.dev 링크에서 게시된 버전을 고릅니다. CoUI `0.x`에서는 마이너 릴리스에도 호환성이 깨지는 변경을 포함할 수 있으므로 업그레이드 전에 CHANGELOG의 `BREAKING CHANGES` 절을 확인하세요.

## 과거 릴리스 문서 (버전 스위처)

문서 사이트 헤더의 **버전** 메뉴는 일부 과거 릴리스 때 빌드해 둔 문서 스냅샷을 엽니다. 스냅샷이 없으면 메뉴도 없습니다.

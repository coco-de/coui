---
title: Mockup
description: 앱 화면을 기기·폴더블·데스크톱 창·브라우저 프레임에 넣어 표시합니다. 기기 프로필을 선택하면 안전 영역과 가려지는 곳을 확인할 수 있습니다.
category: display
platforms: [flutter, web]
related: [mockup-browser, mockup-code, mockup-device, mockup-foldable, card, code-snippet]
tags: [mockup, device-frame, browser, presentation]
template: v2
source: display/mockup
---

# Mockup

<a id="live-preview"></a>
<a id="web-mockup-phone"></a>

## 플레이그라운드

프레임과 색을 고르면 미리보기와 Dart 코드가 함께 바뀝니다. 모든 프레임에 같은 주문 화면이 표시됩니다. 데스크톱 창에는 창 컨트롤이, 브라우저에는 주소창과 탐색 버튼이 함께 나타납니다. 기기와 폴더블은 위쪽에서 모델과 표시 옵션을 선택하고 아래쪽 버튼으로 미리보기를 확대·축소하거나 좌우로 회전하세요. 회전 버튼을 누르면 프레임과 앱 화면이 함께 90° 돌아갑니다. 모션 감소 설정에서는 즉시 전환합니다. 폴더블은 자세 버튼과 각도 슬라이더로 커버와 내부 화면을 오갈 수 있습니다.

<Playground component="mockup" />

기본 폰인 iPhone 18 Pro Max는 440 × 956 pt 화면에서 안전 영역인 440 × 860 pt에 앱을 먼저 배치합니다. 그런 다음 프레임을 포함한 전체 너비를 220으로 축소합니다. 펼친 iPhone Duo도 951 × 669 pt 화면을 기준으로 배치한 뒤 너비 300으로 축소합니다.

아래쪽 확대·축소는 목업의 표시 배율을 조절합니다. iPhone 18 Pro Max의 **디스플레이 확대**는 기기의 논리 해상도와 안전 여백을 바꿉니다. [iPhone 18 Pro Max 측정표](https://safearea.info/iphone-18-pro-max)

코드의 `checkoutScreen`에는 자신의 앱 화면을 넣으세요. Flutter는 `Widget`, Jaspr Web은 `Component`를 받습니다.

기기를 선택하면 **측정 자료 ↗**에서 해당 모델의 공개 측정표를 열 수 있습니다. **Safe Area**, **Insets**, **Display Cutout**, **Corner Radius**를 각각 켜면 현재 화면의 도면과 수치가 표시됩니다. Android 수치는 dp, iOS 수치는 pt입니다. **상세보기**에는 현재 조건의 기록과 출처가 표시됩니다.

### 화면 가림 검사

<LivePreview component="mockup" variants="inspector" />

기기와 회전을 선택한 뒤 아래쪽 구매 버튼을 확인하세요. **전체 화면**에서는 버튼이 선택한 윈도의 하단까지 내려갑니다. **안전 영역 맞춤**은 같은 윈도의 네 변에 확인된 여백을 한 번 적용합니다. **Safe Area**를 켜면 콘텐츠를 놓을 수 있는 영역과 크기가 초록색으로 표시됩니다. **Insets**를 켜면 상하좌우 여백을 주황색으로 확인할 수 있습니다. 컷아웃·예약 영역을 켜면 측정된 위치를 보라색으로 확인할 수 있습니다. 카메라, 시스템 바, 힌지도 각각 켜고 끌 수 있습니다. Flip7의 카메라 장식은 내부 화면에 원형 홀 하나, 커버에 렌즈 두 개로 표시됩니다. 보라색 검사 사각형은 Android가 보고한 컷아웃 경계입니다. **상세보기**를 누르면 ‘측정 조건과 영역’ 대화상자에서 현재 방향의 측정값과 출처를 확인할 수 있습니다. 값은 미리보기 크기와 관계없이 원래 pt 또는 dp 단위로 표시됩니다.

**부분 열림**을 선택하고 기기를 좌우로 회전해 보세요. 양쪽 화면과 둥근 금속 테두리가 힌지를 따라 함께 돌아갑니다. iPhone Duo와 Galaxy Z Fold7은 비스듬한 각도에서 뒤판의 카메라 돌출부와 측면 버튼도 보입니다. Flip7 커버를 기울이면 유리의 단면과 렌즈를 둘러싼 금속 링의 옆면이 보입니다. 유리 두께와 카메라 돌출 높이는 CoUI 외형 모델의 추정값입니다. 안전 영역 수치는 선택한 측정 기록에서 읽습니다. 커버와 내부 화면은 각자의 측정 조건을 사용합니다. 자세 버튼에서 닫힘·부분 열림·펼침을 선택하면 사용 가능한 기준 기록의 측정 환경까지 함께 선택합니다. 버튼을 누르면 현재 각도에서 선택한 자세까지 움직입니다. 모션 감소 설정에서는 즉시 전환합니다. 슬라이더를 드래그하면 선택한 OS와 빌드에서 손잡이의 각도를 그대로 따라갑니다. 검사 패널은 현재 각도의 기록이 없으면 **이 조건은 미측정**으로 표시합니다. 같은 화면·방향·측정 환경에 안전 영역 기록이 있으면 앱 배치와 영역 채우기에 그 기록을 적용하고 기준 각도를 표시합니다. 손잡이를 놓은 뒤에도 같은 배치가 유지됩니다. iPhone Duo 비교 자료는 [Safe Area의 iPhone Duo 페이지](https://safearea.info/iphone-duo)에서 확인할 수 있습니다.

프레임을 **foldable**로 고르면 iPhone Duo와 Galaxy Z Fold7을 선택할 수 있습니다. **flip**에서는 Galaxy Z Flip7과 Galaxy Z Flip8을 선택할 수 있습니다. 세로로 들었을 때 Fold7은 좌우로, Flip7은 위아래로 접힙니다. Flip7 미리보기는 두 내부 화면을 함께 보여 주다가 18° 이하에서 커버로 전환합니다. 18°는 미리보기의 연출 기준입니다. 두 모델 모두 커버와 내부 화면의 세로 모드에서 제스처·3버튼 내비게이션을 비교할 수 있습니다. 상세보기에는 화면별 해상도와 밀도, 시스템 바와 컷아웃 여백이 표시됩니다. 삼성 공개 기록은 화면을 식별하고 힌지 센서 각도는 제공하지 않아, 닫힘과 펼침에서 해당 화면의 참고값을 표시하고 중간 각도는 미측정으로 표시합니다. [Galaxy Z Fold7 측정표](https://windowinsets.info/galaxy-z-fold7) · [Galaxy Z Flip7 측정표](https://windowinsets.info/galaxy-z-flip7)

iPhone Duo의 **펼침 · 180°**에서 내부 카메라와 가로 툴바를 켜거나, **Split View**를 켜고 왼쪽·오른쪽 윈도를 선택하세요. 검사표는 전체 디스플레이와 선택한 앱 윈도의 원점·크기·모서리를 따로 표시합니다. Galaxy S24 세로에서는 제스처에서 3버튼으로 바꾸면 하단 안전 여백이 15 dp에서 48 dp로 바뀝니다.

## 구조

브라우저 목업은 창과 툴바로 웹 페이지를 감쌉니다. 기기와 폴더블에서는 바깥 레일 안의 화면이 콘텐츠를 자르고, 카메라·시스템 바·검사 레이어가 그 위에 그려집니다.

<Anatomy demo="mockup/browser-anatomy">
<AnatomyItem select=".relative.h-full" side="left" name="창">

프레임의 크기와 모서리가 콘텐츠의 표시 범위를 정합니다.

</AnatomyItem>
<AnatomyItem select=".relative.h-full > div:first-child + div" side="top" name="툴바">

주소와 창 컨트롤이 놓입니다. 브라우저의 `frameColor`가 이 면을 채웁니다.

</AnatomyItem>
<AnatomyItem select=".relative.h-full > div:first-child" side="right" name="콘텐츠">

`child`에 넣은 웹 페이지가 표시됩니다. 콘텐츠 안쪽 여백은 브라우저가 정합니다.

</AnatomyItem>
</Anatomy>

<a id="기본-사용법-basic-usage"></a>

### 기본 사용법

`checkoutScreen`에 Flutter의 `Widget` 또는 Web의 `Component`를 넣어 네 모드를 같은 타입으로 조합할 수 있습니다.

```dart
final List<Mockup> previews = [
  Mockup.device(child: checkoutScreen),
  Mockup.foldable(foldAngle: 144, child: checkoutScreen),
  Mockup.desktop(child: checkoutScreen),
  Mockup.browser(addressBar: 'shop.example', child: checkoutScreen),
];
```

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
// 브라우저 목업
Mockup.browser(
  addressBar: 'https://coui.cocode.im',
  child: Image.asset('assets/screenshots/dashboard.png'),
)

// 기기 목업 — 기본은 폰
Mockup.device(
  child: Image.asset('assets/screenshots/app_home.png'),
)

// 기기 목업 — 태블릿
Mockup.device(
  device: .tablet,
  child: Image.asset('assets/screenshots/app_home_tablet.png'),
)

// 앱 창 목업 — 주소창 없이 창 컨트롤만
Mockup.desktop(
  child: Text('앱 내용'),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
// 브라우저 목업
Mockup.browser(
  addressBar: 'https://coui.cocode.im',
  child: img(src: 'screenshot.png', alt: 'CoUI 디자인 시스템'),
)

// 기기 목업 — 기본은 폰
Mockup.device(
  child: img(src: 'app-screenshot.png', alt: '앱 화면'),
)

// 기기 목업 — 태블릿
Mockup.device(
  device: .tablet,
  child: img(src: 'tablet-screenshot.png', alt: '태블릿 앱 화면'),
)

// 앱 창 목업 — 주소창 없이 창 컨트롤만
Mockup.desktop(
  child: Text('앱 내용'),
)
```

  </TabItem>
</Tabs>

<a id="변형-variants"></a>

## 프레임 고르기

### Browser

<Preview component="mockup" props="mode=browser" />

창 컨트롤 · 이전/다음 · 주소창 · 액션이 있는 웹 페이지 프레임입니다.

```dart
Mockup.browser(
  addressBar: 'https://example.com/dashboard',
  child: DashboardScreenshot(),
)
```

### Phone · Tablet

<Preview demo="mockup/tablet" />

이 예제는 폰과 태블릿에 같은 주문 화면을 넣습니다. `useDeviceResolution: true`로 콘텐츠를 각 기기의 기본 논리 화면에 먼저 배치한 뒤 두 기기를 같은 배율로 줄입니다. 좁은 문서에서는 두 기기를 함께 축소해 상대 크기를 유지합니다.

프로필을 생략하면 `Mockup.device`의 `device`로 폰과 태블릿을 선택합니다. 레일·이너 베젤·화면·카메라·하드웨어 버튼·상태 표시줄·홈 제스처 바를 갖춘 기기 프레임이며, 폰과 태블릿은 같은 규칙에서 비율·radius·베젤 두께·카메라 위치·버튼 배치·안테나 띠·시스템 바 구성만 다릅니다. 폰은 화면을 파낸 카메라 알약과 안테나 띠 여섯 개를 갖고, 태블릿은 화면 위 베젤 띠 안의 작은 카메라를 갖고 안테나 띠가 없습니다.

```dart
Mockup.device(
  useDeviceResolution: true,
  child: MobileAppPreview(),
)

Mockup.device(
  useDeviceResolution: true,
  device: .tablet,
  child: TabletAppPreview(),
)
```

### Portrait · Landscape

<Preview demo="mockup/landscape" />

가로 예제에서는 앱이 가로 화면의 논리 너비에서 레이아웃을 계산합니다. 프레임을 줄이면 행, 글자, 하단 버튼이 같은 비율로 줄어듭니다. 프로필이 없을 때는 `orientation`으로 방향을 고릅니다. 프로필이 있으면 선택한 측정 조건의 회전을 따릅니다.

돌린 몸체는 **버튼을 데리고 갑니다**. 세워 든 자세가 정본이고 가로는 그것을 시계방향으로 90° 돌린 것이라, 버튼이 앉는 변은 저작하지 않고 파생됩니다 — 태블릿은 volume 이 왼쪽 → 위로, power 가 위 → 오른쪽으로 갑니다. 폰은 volume 왼쪽 → 위, power 오른쪽 → 아래. 안테나 띠도 같은 끝·같은 거리를 지킨 채 변만 시계방향으로 한 칸 옮겨 갑니다.

변을 따라 **얼마나 들어간 자리**인지와 버튼이 **얼마나 긴지**는 파생하지 않고 `landscape*` 필드(`landscapePowerButtonLength` · `landscapePowerButtonOffset` 등)가 저작합니다 — 캔버스가 그 위치를 회전이 아니라 눈으로 잡기 때문입니다.

돌린 자세는 하드웨어 말고도 달라집니다.

| | 폰 | 태블릿 |
|---|----|--------|
| 카메라 | 화면의 **왼쪽 가장자리**에 선 세로 알약, 렌즈는 위쪽 끝 | 위쪽 베젤 띠 가운데 (그대로) |
| 상태 표시줄 | 없음 (`showStatusBar` 무시) | 있음 — 높이는 세로와 같다 |
| 안전 여백 | 왼쪽에 카메라 몫, 위쪽은 `0` | 위쪽에 상태 표시줄 몫 (세로와 같다) |
| 홈 제스처 바 | 막대 폭 `209`, 영역 높이 `21` | 막대 폭 `314`, 영역 높이 `20` (세로와 같다) |

화면 비율(`screenAspectWidth` / `screenAspectHeight`)은 **긴 변 먼저** 읽는 비례일 뿐이고 방향을 말하지 않습니다. 어느 쪽이 길어지는지는 `orientation` 하나가 정합니다.

```dart
Mockup.device(
  useDeviceResolution: true,
  orientation: .landscape,
  child: PhoneLandscapePreview(),
)

Mockup.device(
  useDeviceResolution: true,
  device: .tablet,
  orientation: .landscape,
  child: TabletAppPreview(),
)
```

<a id="app"></a>

### Desktop

<Preview component="mockup" props="mode=desktop" />

데스크톱 앱을 담는 창입니다. 제목 표시줄에 닫기·최소화·최대화 컨트롤이 나타납니다.

```dart
Mockup.desktop(
  child: AppContent(),
)
```

창 컨트롤까지 없애려면 `showControls: false` 를 함께 넘깁니다.

### Foldable

커버와 내부 화면 사이에서 같은 자식의 상태를 이어갑니다. 플레이그라운드의 **flip**도 같은 생성자를 사용합니다. `MockupProfiles.galaxyZFlip7`은 가로 힌지, `MockupProfiles.galaxyZFold7`은 세로 힌지 프로필입니다. 접는 동안의 동작과 측정값은 [화면 가림 검사](#화면-가림-검사)에서 확인하세요.

```dart
final model = MockupProfiles.galaxyZFlip7;
Mockup.foldable(
  profile: MockupProfileSelection(model: model, condition: model.defaultCondition),
  foldAngle: 180,
  contentFit: .safeArea,
  child: checkoutScreen,
)
```

<a id="동작-스펙-behavior"></a>

## 상태

### 인터랙션

- 브라우저의 주소, 기기의 시스템 장식은 미리보기입니다. 프레임 안에 넣은 버튼과 입력 필드는 활성 화면에서 동작합니다.
- 검사 패널은 예제가 소유합니다. 문서 작성자는 목업만 배치할 수 있습니다.
- 기기 목업의 상태 표시줄은 한 순간을 찍은 화면이라 시계가 흐르지 않고 로케일도 따르지 않습니다 (`9:41` · `오전` · `4월 1일 수요일` · `100%`)

### 상태 전환

- Device는 선택한 기기와 회전의 윈도를 표시합니다. Foldable은 접힘 각도에 따라 커버와 안쪽 화면 사이에서 자식 상태를 이어갑니다. 화면과 일치하는 기록이 있으면 측정값도 함께 전환됩니다.

### 애니메이션

- 폴더블의 각도가 바뀌면 두 면이 새 자세로 이동합니다. 슬라이더 예제는 움직임의 길이를 0으로 두어 드래그를 바로 반영합니다. 동작 줄이기 설정에서도 목표 자세로 바로 이동합니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

랜딩 페이지에는 앱의 스크린샷을, 디자인 리뷰에는 버튼과 입력 필드가 있는 화면을 넣으세요. 한 화면에서 직접 시험할 동작만 남기면 기기 사이의 차이를 확인하기 쉽습니다.

<a id="do"></a>
<a id="dont"></a>

<Cards columns="2">
<Card component="mockup" props="mode=device" tone="do" eyebrow="이렇게 하세요">

화면 아래에 구매 버튼을 두면 제스처 바를 피하는지 확인할 수 있습니다. 문서에서 모양만 보여 줄 때는 스크린샷도 사용할 수 있습니다.

</Card>
<Card component="mockup" props="mode=browser" tone="do" eyebrow="웹 페이지">

웹 페이지를 소개할 때는 브라우저 프레임에 주소를 표시하세요. 데스크톱 앱 창에는 `addressBar: null`을 전달해 주소를 숨길 수 있습니다.

</Card>
</Cards>

## 배치

기기 안에 실제 웹 페이지를 넣을 때는 브라우저 목업을 자식으로 배치합니다. 바깥 기기가 시스템 여백을 한 번 적용하고, 안쪽 브라우저가 툴바와 페이지 안쪽 여백을 담당합니다.

<Preview demo="mockup/browser-in-device" />

```dart
Mockup.device(
  profile: selection,
  contentFit: MockupContentFit.safeArea,
  child: Mockup.browser(
    addressBar: 'docs.example.com',
    child: webPage,
  ),
)
```

### 카메라·상태 표시줄·홈 제스처 바 표시

프로필을 생략한 기기 목업에서는 `showCamera`, `showStatusBar`, `showGestureBar`로 각각 켜고 끕니다.
`realistic` 마감은 세 장식을 표시하고 `flat`은 숨깁니다.
`showCamera: false`는 컷아웃·렌즈·코어 전체를 숨기고, `showStatusBar: false`는
화면 위쪽의 시계·신호·Wi-Fi·배터리 줄을, `showGestureBar: false`는 아래쪽의
홈 제스처 바를 숨깁니다. 세 옵션은 서로 독립이고, 각각 **장식과 그 장식이 확보하던
안전 여백**을 함께 제어합니다. 본체와 화면 크기는 유지됩니다.
`copyWith`나 스타일 체인을 사용해도 설정한 표시 여부가 유지됩니다.

```dart
Mockup.device(
  showCamera: false,
  showStatusBar: false,
  showGestureBar: false,
  child: Text('앱 화면'),
)
```

가로로 돌린 폰(`phone` + `orientation: .landscape`)은 상태 표시줄을 그리지 않습니다 —
실제 기기가 그 자세에서 숨기기 때문에 `showStatusBar` 를 켜도 달라지는 것이 없습니다.
태블릿은 두 방향 모두 상태 표시줄을 그립니다.

Figma에서는 `❖ MockupDevice` 인스턴스의 **Show camera**, **Show status bar**,
**Show gesture bar** BOOLEAN 프로퍼티로 조절합니다. **Show status bar** 는 상태
표시줄이 있는 변형(phone 세로 · tablet 두 방향)에만 연결되고, phone 가로 변형에는
상태 표시줄 자체가 없습니다. 화면에 담을 앱 화면은 `child` 와 같은 자리인
**Child** 교체(INSTANCE_SWAP) 프로퍼티로 넣습니다.

### 상태 표시줄과 홈 제스처 바

두 요소의 길이는 **iOS point** 로 저작하고, Figma의 기준 크기에서 정한 배율로 그립니다.
본체 너비를 바꿔도 높이·세로 위치·글자·아이콘·홈 바 크기는 유지되고 배치 영역만 늘어납니다.

- 배율은 `systemBarReferenceScale` / `landscapeSystemBarReferenceScale` 입니다.
  폰 세로는 `144 / 402`, 가로는 `312 / 874`, 태블릿은 두 방향 모두 `144 / 402` 입니다.
- 폰 상태 표시줄의 좌우 날개는 폭과 가장자리 여백을 유지하며 화면 양쪽 가장자리에 고정됩니다.
  날개 안의 콘텐츠는 가운데 정렬합니다. 태블릿의 두 그룹도 양쪽 가장자리에 붙습니다.
- `statusBar*` · `gestureBar*` 길이와 타이포그래피 역할의 글자 크기는 이 고정 배율로
  iOS point에서 논리 px로 변환합니다. 하드웨어 길이도 너비에 따라 확대하지 않습니다.
- 앱 테마의 배율은 별도로 적용됩니다. 여기서 유지하는 것은 목업의 `width` 변경 시 동작입니다.

상태 표시줄은 불투명하게 그립니다. 바탕은 화면의 `backgroundColor` 이고, 자식 위에 놓이며
카메라 **뒤**에 놓입니다 — 폰의 카메라 알약이 상태 표시줄 안에 앉습니다. 구성은 기기마다 다릅니다.

| | 왼쪽 | 오른쪽 |
|---|------|--------|
| `phone` | 시계 `9:41` | 신호 · Wi-Fi · 배터리 (바깥 윤곽 · 레벨 · 꼭지) |
| `tablet` | 시계 `9:41` `오전` · 날짜 `4월 1일 수요일` | Wi-Fi · `100%` · 배터리 |

표시되는 시각·날짜·배터리 문구는 캡처한 한 순간의 화면이라 로케일을 따르지 않고 호출자가
바꾸는 입력도 아닙니다. 신호·Wi-Fi·배터리 글리프는 벡터 경로(`CoreVectorGlyph`)이며
양 플랫폼이 같은 경로 데이터를 그립니다.

홈 제스처 바는 `on-surface` 색의 **불투명** 막대입니다. 막대만 그리고 영역의 바탕은
그리지 않습니다 (화면이 이미 같은 색입니다). 막대는 가로 가운데에서 화면 아래 가장자리로부터
`gestureBarOffset` 만큼 떨어져 놓이고, 모서리는 높이의 절반보다 조금 작은 반경입니다 (알약이 아닙니다).

### 카메라 · 안테나 띠

카메라는 기기에 따라 서로 다른 공간에 앉습니다 (`cameraPlacement`).

| | 폰 | 태블릿 |
|---|----|--------|
| 위치 | 화면을 파낸 알약 — `screen` | 화면 위 베젤 띠 안의 작은 원 — `bezel` |
| 크기 | 알약 `45 × 13`, 화면 위에서 `4` | 원 `4 × 4`, 베젤 띠 위에서 `2`, 가로 가운데 |
| 렌즈 | 알약 오른쪽 끝에 렌즈 링 `6.5` + 코어 `3.9` | 링 없음 — 원 자체가 렌즈, 안에 코어 `2.4` |
| 가로 | 세운 자세를 **반시계로 돌려** 화면 **왼쪽 가장자리**에 세로 알약(`13 × 45`)으로 서고 렌즈가 위쪽 끝으로 간다 | 방향과 무관하게 위쪽 베젤 띠 가운데 |

코어에는 방사형 그라디언트(`coreGradient`)와 왼쪽 위의 작은 하이라이트가 있습니다.
하이라이트는 코어 지름의 비율로 저작하고 카메라를 돌려도 같이 돌지 않습니다.
`cutoutColor` 를 말하면 코어도 그 단색이 됩니다 — 말하지 않으면 그라디언트입니다.

안테나 띠는 **폰에만** 있습니다. 길이 `1.9`, 두께는 레일 폭(`railWidth`)과 같아서 베젤
바깥의 몸체 고리를 정확히 가로지르고, 한 변에 하나 또는 두 개씩 모두 여섯 개입니다. 가로로
돌리면 같은 띠들이 같은 끝·같은 거리를 지킨 채 변만 시계 방향으로 한 칸 옮겨 갑니다
(회전한 좌표가 아닙니다). 태블릿은 `antennaBandLength: 0` 이라 띠가 없습니다.

### 자식 콘텐츠의 SafeArea

프로필을 생략한 기기 목업은 자식을 카메라·상태 표시줄·홈 제스처 바를 피하는 안전 영역 안에 배치합니다.
네 변의 여백은 각각 **자기 장식이 보일 때만** 확보됩니다.

| 변 | 여백 |
|----|------|
| 위 | 상태 표시줄이 보이면 그 높이, 카메라가 **화면의 위쪽 가장자리를 파고** 있으면 카메라 아래쪽 끝 + 같은 간격 — 둘 중 큰 쪽 |
| 왼쪽 | 카메라가 **화면의 왼쪽 가장자리에** 서 있을 때(가로로 돌린 폰)만 카메라의 안쪽 끝 + 같은 간격 |
| 아래 | 홈 제스처 바가 보이면 영역 높이(`gestureBarAreaHeight`)와 막대가 차지하는 높이 중 큰 쪽 |
| 오른쪽 | 항상 `0` |

태블릿의 카메라는 화면 밖 베젤에 있어 위 여백에 기여하지 않고, 태블릿의 위 여백은 상태
표시줄 높이입니다. 각 표시 옵션은 자기 여백만 풀어 줍니다 — 상태 표시줄을 끄면 폰은
카메라가 요구하는 여백으로, 태블릿은 `0` 으로 줄어듭니다. 여백은 하드웨어처럼 기기에
고정된 **물리** 방향(왼쪽 · 오른쪽)이며 텍스트 방향을 따라 뒤집히지 않습니다. 상태 표시줄의
두 그룹도 같아서, 문서가 RTL 이어도 항목 순서와 간격이 왼쪽에서 오른쪽으로 그대로 놓입니다.
`mockupDeviceStyle`로 하드웨어 크기·위치를 바꾸거나 테마 배율을 바꾸면
안전 영역도 함께 계산됩니다. 렌즈나 코어를 키워 카메라가 더 깊이 들어오면 그만큼
여백도 커집니다.

Flutter에서는 목업 화면 기준 `MediaQuery`와 `SafeArea`를 사용합니다.
호스트 기기의 노치·키보드 여백은 섞이지 않고, 자식이 다시 `SafeArea`를
사용해도 여백이 중복되지 않습니다. Web은 동일한 계산의 콘텐츠 패딩을,
Figma는 표시 옵션에 연결된 Auto Layout 여백을 사용합니다.

### SafeArea와 자식 배경색 맞추기

`mockupDeviceStyle.backgroundColor`는 **자식 뒤의 화면 전체** — SafeArea 여백과 그 위에
놓이는 상태 표시줄의 바탕까지 — 를 칠합니다. 기본값은 테마의 `surface`이며, 자식에 별도
배경이 있다면 같은 색을 지정하면 됩니다. 자식의 불투명한 배경색을 자동으로 추론하지는 않습니다.

```dart
// Flutter와 Web에 동일한 API를 사용합니다.
Mockup.device(
  mockupDeviceStyle: const CoreMockupDeviceStyle(
    backgroundColor: CoreColor(0xFFFFE0B2),
  ),
  child: Text('앱 화면'),
)
```

자식을 투명하게 두면 위 배경을 그대로 공유합니다. 반투명 색도 MockupDevice에
한 번만 칠해야 콘텐츠 부분이 이중 합성되어 SafeArea보다 진해지지 않습니다.
Widgetbook의 `backgroundColor` 색상 컨트롤에서 바로 확인할 수 있습니다.
Figma에서도 `screen`의 Fill이 콘텐츠와 투명한 SafeArea 여백 뒤까지 이어집니다.

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

데스크톱 창과 브라우저는 `mockupBrowserStyle`을 공유합니다. 창과 기기는 먼저 `CoreMockupTheme.style`을 읽고 컴포넌트별 테마와 인스턴스 스타일을 적용합니다. 폴더블은 `CoreMockupFoldableTheme.style`을 읽습니다.

`frameColor`는 데스크톱의 제목 표시줄과 브라우저의 툴바 바탕, 기기의 외곽 레일, 폴더블 레일과 측면에 적용됩니다. 중첩된 인스턴스마다 색을 지정할 수 있습니다. 테마를 따라가는 토큰이나 고정 ARGB를 전달하고, 기본 마감으로 돌아갈 때는 값을 생략하거나 `null`을 전달하세요.

### 빠른 오버라이드 (Chain)

이미 만든 목업 인스턴스에 스타일을 빠르게 덧붙이고 싶다면 `withStyle` 체인을 쓸 수 있습니다. 생성자의 style 슬롯 인자와 동일하게 동작하지만, 이미 구성된 위젯 위에서 바로 이어 쓸 수 있습니다. `.radius8`/`.primary`처럼 Core 토큰 상수 이름과 똑같은 이름의 getter도 있습니다 — `withStyle`을 한 번 더 줄인 sugar로, 이름이 곧 값이라(radius8 == `CoreRadius.radius8`, primary == `CoreColors.primary`) 어느 컴포넌트에서 써도 뜻이 갈리지 않습니다. `MockupBrowser`와 `MockupDevice`에는 같은 `.radiusN` / `.colorName` 체인을 갖습니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
MockupBrowser(
  addressBar: 'https://coui.dev',
  child: Text('페이지 콘텐츠').bodyMedium.onSurface,
).radius8.primary
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
MockupBrowser(
  addressBar: 'https://coui.dev',
  child: Text('페이지 콘텐츠').bodyMedium.onSurface,
).radius8.primary
```

  </TabItem>
</Tabs>

<a id="접근성-accessibility"></a>

## 접근성

### 역할

프레임과 검사 레이어는 화면에 덧그리는 장식입니다. 안에 넣은 콘텐츠와 검사표의 수치, 단위, 출처는 텍스트로 읽을 수 있습니다.

- Flutter에서는 프레임 자체를 설명할 때 호출하는 쪽에서 `Semantics(label: ...)`로 감쌀 수 있습니다.
- Web에서는 `Mockup.browser(attributes: {'aria-label': 'CoUI 문서 창'})`처럼 프레임의 이름을 지정할 수 있습니다.
- 순수 장식 요소는 어느 쪽에서도 읽히지 않습니다 — `MockupBrowser` 창 버튼의 점 세 개는 Web 에서 빈 `<div>`, Flutter 에서 텍스트 없는 `_ControlDot` 이고, `MockupDevice` 의 카메라 컷아웃 · 상태 표시줄 · 홈 제스처 바도 같습니다 (글자가 있는 상태 표시줄은 Web 에서 `aria-hidden="true"` 를 붙이고 Flutter 에서는 시맨틱 트리에서 뺍니다).

### 키보드

| 키 | 동작 |
|----|------|
| 없음 | 목업 프레임이 처리하는 키가 없습니다 |

검사 패널에서는 Tab으로 컨트롤 사이를 이동하고 선택 목록, 체크박스, 각도 슬라이더를 키보드로 조절합니다. 폴더블의 커버와 펼친 내부 화면에서는 자식의 키보드 동작을 사용할 수 있습니다. 접히는 내부 화면의 사본은 입력과 포커스에서 제외합니다.

### 스크린 리더

브라우저의 주소는 양 플랫폼에서 일반 텍스트로 읽힙니다. 검사표는 선택한 기기와 자세, 측정 단위와 출처, 미측정 상태를 텍스트로 제공합니다.

### 포커스 관리

검사 레이어는 입력을 통과시킵니다. 폴더블의 커버와 펼친 내부 화면에서는 활성 화면 안의 자식이 포커스를 받습니다.

### 알려진 제약

기기 안의 콘텐츠가 직접 조회하는 시스템 API와 Web의 전역 viewport는 호스트 환경을 따릅니다. 안전 영역 맞춤은 목업의 child 슬롯에 적용됩니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

| 항목 | Flutter | Web |
|------|---------|-----|
| 공개 타입과 child | `Mockup`, `Widget` | `Mockup`, Jaspr `Component` |
| 기기 프레임 | `Stacks` 안에 버튼 `Position` + 합성한 `OutlinedContainer` 본체 → 베젤 → `ClipRRect` 화면, 카메라·상태 표시줄·제스처 바는 화면 위 `Position` | 같은 트리를 `<div>` 로 — 버튼·카메라·상태 표시줄·제스처 바는 미리 계산한 inline 절대 배치 |
| 림 하이라이트·글로 | `CustomPaint` 로 박스 안쪽에 stroke (글로는 그라디언트 셰이더 + `ImageFiltered` 블러) | 안쪽 링 `<div>`, 글로는 그라디언트를 링 마스크로 잘라 블러·불투명도 래퍼에 담는다 |
| 상태 표시줄 글리프 | `CoreVectorGlyph` 경로를 `CustomPaint` 로 채운다 | 글리프마다 인라인 `<svg>` 의 `<path>` (`fill-rule` 포함) |
| 상태 표시줄 글자 | 역할을 푼 `TextStyle` 의 글자 크기를 화면 배율로 줄이고 호스트 글자 배율은 받지 않는다 | 역할 클래스에 배율을 곱한 인라인 `font-size` |
| 상태 표시줄 접근성 | `ExcludeSemantics` 로 시맨틱 트리에서 뺀다 | `aria-hidden="true"` |
| 프로필 없는 기기의 안전 여백 | 목업 화면 기준 `MediaQuery` 와 `SafeArea` 로 네 변을 준다 | 콘텐츠 래퍼의 네 변 `padding` |
| 프로필 윈도와 안전 영역 | Core의 좌표를 같은 배율로 표시 | 같은 Core 좌표를 CSS로 표시 |
| 브라우저 주소창 | `Expanded` › `Container` (pill decoration) + `Text` | flex `1` `<div>` (pill) + `Text` |
| `MockupBrowser` 창 몸체 | `OutlinedContainer` (`containerStyle` 로 fill · 테두리 · radius · 그림자) | `OutlinedContainer` (`box-shadow` 포함) |
| `MockupBrowser` 콘텐츠 카드 | `Stack` › `Container` (clip) › `Padding(contentInset)` | `relative` body › `overflow: hidden` 콘텐츠 › 패딩 `<div>` |
| `MockupBrowser` 앱 창 (`addressBar: null`) | 주소창 · chevron · 액션 위젯이 트리에 없음 | 해당 `<div>` 가 DOM 에 없음 |

그림자는 `MockupBrowser` 의 창 몸체와 `MockupDevice` 의 본체가 갖습니다 — 둘 다
`OutlinedContainer` 를 합성하므로 그 primitive 가 기본 `CoreShadow.xl` 을 그립니다.
`MockupDevice` 는 그 그림자의 색을 모드와 무관한 검정으로 정해 두는데, Web 에서는 이 고정색
그림자가 서피스 스타일이 휘는 `--shadow-*` 변수를 거치지 않아 스타일의 그림자 모양은
Flutter 에서만 따라옵니다.

<a id="props-parameters"></a>

## API

`W` 는 Flutter의 Widget / Web의 Jaspr Component입니다. 각 목업은 조립용 콘텐츠 슬롯과 자신만의 스타일 슬롯을 제공합니다.

`Mockup.device`, `Mockup.foldable`, `Mockup.desktop`, `Mockup.browser`는 모두 `Mockup`을 반환합니다. 기존 `Mockup.browser(addressBar: null)` 호출도 데스크톱 창을 표시합니다.

| 인자 | 사용 가능한 모드 | 기본값 | 용도 |
|---|---|---|---|
| `frameColor` | 전체 | `null` | 해당 프레임 면의 색. 생략하면 기존 스타일과 마감 적용 |
| `useDeviceResolution` | Device | `false` | 일반 폰·태블릿의 기준 논리 너비로 앱을 배치한 뒤 프레임 크기에 맞춰 축소 |
| `profile` | Device, Foldable | `null` | 기기와 측정 조건 선택 |
| `contentFit` | Device, Foldable | `.fullScreen` | 프로필 윈도 전체 또는 `.safeArea`에 콘텐츠 배치 |
| `measurements` | Device, Foldable | `{}` | 선택한 안전 영역·인셋·컷아웃·모서리 반경의 치수 표시 |
| `showSafeArea`, `showCutouts`, `showHinge`, `showSystemBars` | Device, Foldable | `false` | 측정한 영역을 각각 표시 |
| `foldAngle` | Foldable | `180` | 접힘 각도와 활성 화면 선택 |

### MockupBrowser

| 속성 | 타입 | 기본값 | 설명 |
|------|------|--------|------|
| `showControls` | `bool` | `true` | 툴바 왼쪽에 창 컨트롤 세 점을 그립니다. `false` 면 그 자리만큼 주소창이 넓어집니다 |
| `addressBar` | `String?` | `'example.com'` | 주소창에 표시할 텍스트. `null` 이면 주소창 · 이전/다음 · 액션 아이콘을 트리에서 빼고 창 컨트롤만 남깁니다 (데스크톱 앱 창) |
| `child` | `W?` | `null` | 콘텐츠 카드 안에 들어갈 내용 |
| `mockupBrowserStyle` | `CoreMockupBrowserStyle?` | `null` | 창 몸체 · 툴바 · 콘텐츠 카드의 겉모습 · 색 · 모서리 반경을 바꾸는 값 묶음 |

### MockupDevice

아래 표의 장식에 따른 여백 규칙은 프로필을 생략한 기기에 적용됩니다. 프로필을 지정하면 캡처값과 `contentFit`이 자식의 위치를 결정합니다.

| 속성 | 타입 | 기본값 | 설명 |
|------|------|--------|------|
| `child` | `W` | 필수 | 목업 카메라·상태 표시줄·홈 제스처 바를 피하는 안전 영역 안에 배치할 화면 내용 |
| `device` | `CoreMockupDevice` | `CoreMockupDevice.phone` | 그릴 기기 — `phone` · `tablet` |
| `useDeviceResolution` | `bool` | `false` | 프로필 없이도 기기·회전의 기본 논리 화면에서 콘텐츠를 배치한 뒤 표시 너비에 맞춰 축소합니다. 프로필을 지정하면 해당 측정 윈도가 우선합니다. |
| `orientation` | `CoreMockupOrientation` | `CoreMockupOrientation.portrait` | 기기를 든 방향 — `portrait` · `landscape` |
| `finish` | `CoreMockupDeviceFinish` | `CoreMockupDeviceFinish.realistic` | 마감 — `realistic`(기기 그림) · `flat`(장식 없는 미리보기 틀). 자세한 내용은 [MockupDevice](/components/mockup-device) |
| `width` | `double?` | `null → 마감별(realistic 320 · flat 256)` | 기기 본체 폭 (logical px / Web px). 높이는 화면 비율과 베젤에서 파생된다 |
| `showCamera` | `bool?` | `null → 마감을 따름` | 카메라 컷아웃·렌즈·코어 전체의 표시 여부. realistic 은 켜고 flat 은 끈다. 끄면 카메라가 확보하던 안전 여백도 해제한다 |
| `showStatusBar` | `bool?` | `null → 마감을 따름` | 화면 위쪽 상태 표시줄(시계·신호·Wi-Fi·배터리)의 표시 여부. realistic 은 켜고 flat 은 끈다. 끄면 상단 안전 여백도 해제한다. 가로로 돌린 폰은 상태 표시줄이 없어 이 값을 무시한다 |
| `showGestureBar` | `bool?` | `null → 마감을 따름` | 홈 제스처 바의 표시 여부. realistic 은 켜고 flat 은 끈다. 끄면 하단 안전 여백도 해제한다 |
| `mockupDeviceStyle` | `CoreMockupDeviceStyle?` | `null` | 레일·베젤·화면·카메라·버튼·안테나 띠·상태 표시줄·제스처 바의 겉모습을 바꾸는 값 묶음 |

`mockupDeviceStyle`은 기기 스타일을 바꾸고, 명시한 `frameColor`는 본체 레일을 단색으로 칠합니다. 옛 이름으로 호출하던 코드는 아래 [마이그레이션](#마이그레이션-migration) 을 보세요.

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreMockupStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `backgroundColor` | `CoreColor?` | Fill for the area behind the content. Browser windows and independent `MockupCode` listings default to `surfaceContainerLow`. Device screens default to `surface`. |
| `borderColor` | `CoreColor?` | Color of the browser outline or the device rim. The browser defaults to `outlineVariant`. The device uses a hardware rim color that stays the same in light and dark themes. |
| `frameColor` | `CoreColor?` | Fill of the device's outer rail. A supplied color replaces the default rail gradient with a solid fill. |
| `borderRadius` | `CoreBorderRadius?` | Radius of the outer corners. Defaults are `radius14` for a browser, `radius24` for a phone, `radius16` for a tablet and `radius8` for an independent `MockupCode` listing. |

<!-- STYLE_TABLE:END -->

### CoreMockupBrowserStyle

콘텐츠(`surface`)는 창 전체를 채우고, 툴바가 그 위에 절대 위치로 겹칩니다. 툴바는 `surfaceContainerLow` 88% 채움과 배경 블러 20, `surfaceContainer` 아래 구분선을 사용합니다. 탐색과 공유·새 탭 그룹은 높이 28의 캡슐이고 주소창에는 자물쇠와 새로고침 아이콘이 있습니다. 창 맨 위 레이어가 `outlineVariant` 1px 테두리와 흰색 35% 안쪽 하이라이트를 그립니다. `child`가 없으면 툴바 높이만 남습니다. 예제와 Figma 프리뷰 크기는 380×200이며 컴포넌트는 부모 크기를 따릅니다.

| 슬롯 | 타입 | 기본값 | 비고 |
|------|------|--------|------|
| `backgroundColor` | `CoreColor?` | `surfaceContainerLow` | 창 몸체 채움. |
| `borderColor` | `CoreColor?` | `outlineVariant` | 창 몸체 테두리 colour. |
| `borderWidth` | `double?` | `CoreStrokeWidth.stroke1` | 창 몸체 테두리 두께 (logical px). |
| `borderRadius` | `CoreBorderRadius?` | `radius14` | 창 몸체 모서리. |
| `boxShadow` | `List<CoreShadowLayer>?` | 2단 그림자 (14/28/−5, 6/10/−3; 8%/5%) | 창 몸체 그림자. 빈 리스트면 그림자 없음. |
| `chromeWidth` | `double?` | `CoreSpace.space0` | 몸체 바깥 가장자리에서 콘텐츠 카드까지의 좌 · 우 · 하 두께 (logical px). 테두리는 이 안쪽에 그려집니다. |
| `contentBackgroundColor` | `CoreColor?` | `surface` | 콘텐츠 카드 채움. |
| `contentBorderRadius` | `CoreBorderRadius?` | 파생 | 콘텐츠 카드 모서리. 비워 두면 `borderRadius − chromeWidth` (모서리별, 0 하한) 로 몸체와 동심을 유지합니다. |
| `toolbarHeight` | `double?` | `CoreSpace.space44` | 몸체 바깥 가장자리에서 잰 툴바 높이 (logical px). |
| `toolbarPadding` | `CoreEdgeInsets?` | 좌우 `space12` | 툴바 내부 패딩. 좌 · 상 · 우 변은 몸체 바깥 가장자리에서 잽니다. |
| `toolbarSpacing` | `double?` | `CoreSpace.space8` | 툴바 그룹(컨트롤 · 이전/다음 · 주소창 · 액션) 사이 간격. |
| `controlSize` | `double?` | `CoreSize.size8` | 창 컨트롤 점 지름. |
| `controlSpacing` | `double?` | `CoreSpace.space6` | 창 컨트롤 점 사이 간격. |
| `controlBorderRadius` | `CoreBorderRadius?` | `radius9999` | 창 컨트롤 점 모서리. |
| `controlCloseColor` / `controlMinimizeColor` / `controlMaximizeColor` | `CoreColor?` | `error` / `warning` / `success` | 창 컨트롤 색. 활성 테마를 따릅니다. |
| `navSpacing` | `double?` | `CoreSpace.space8` | 이전 · 다음 chevron 사이 간격. |
| `navIconStyle` | `CoreIconStyle?` | 12 · `onSurfaceVariant` | 이전 chevron 아이콘. |
| `navDisabledIconStyle` | `CoreIconStyle?` | 12 · `disabledContent` | 다음 chevron 아이콘 (비활성 표현). |
| `actionIconStyle` | `CoreIconStyle?` | 12 · `onSurfaceVariant` | 공유 · 새 탭 아이콘. |
| `addressBarHeight` | `double?` | `CoreSpace.space28` | 주소창 높이 (logical px). |
| `addressBarPadding` | `CoreEdgeInsets?` | 좌우 `space8` | 주소창 내부 패딩. |
| `addressBarBorderRadius` | `CoreBorderRadius?` | `radius9999` | 주소창 모서리. |
| `addressBarBackgroundColor` | `CoreColor?` | `surfaceContainer` 70% | 주소창 채움. |
| `addressBarTextStyle` | `CoreTextStyle?` | `labelSmall` · `onSurfaceVariant` | 주소창 텍스트 타이포그래피 (색 포함). |
| `addressBarTextAlign` | `CoreTextAlign?` | `center` | 주소창 텍스트 정렬. |
| `toolbarBackgroundColor` | `CoreColor?` | `surfaceContainerLow` 88% | 오버레이 채움. |
| `toolbarBorderColor` / `toolbarBorderWidth` | `CoreColor?` / `double?` | `surfaceContainer` / `stroke1` | 툴바 아래 구분선. |
| `toolbarBlur` | `double?` | 20 | 배경 블러. |
| `capsuleBackgroundColor` | `CoreColor?` | `surfaceContainer` 70% | 탐색 · 액션 캡슐 채움. |
| `capsuleBorderRadius` / `capsulePadding` / `capsuleHeight` | radius / insets / double | `radius9999` / 좌우 `space8` / `space28` | 탐색 · 액션 캡슐 기하. |
| `actionSpacing` | `double?` | `space8` | 공유 · 새 탭 간격. |
| `addressBarSpacing` / `domainSpacing` | `double?` | `space6` / 3 | 주소창 슬롯 · 자물쇠와 도메인 간격. |
| `addressIconStyle` | `CoreIconStyle?` | 10 · `onSurfaceVariant` | 자물쇠 · 새로고침. |
| `contentTextStyle` | `CoreTextStyle?` | `bodySmall` · `onSurfaceVariant` | 자식의 기본 타이포그래피. |
| `highlightColor` / `highlightWidth` | `CoreColor?` / `double?` | 흰색 35% / `stroke1` | 안쪽 위 하이라이트. |

### CoreMockupDeviceStyle

기기 목업은 숫자 묶음이 아니라 규칙 하나로 그려진다 — 베젤은 사방 균일한 inset(`railWidth + bezelWidth`)이고, 베젤·화면 radius 는 본체 radius 에서 파생되어 동심을 이루며, 버튼이 어느 변에 붙는지는 `orientation` 에서 파생된다(세운 자세를 시계방향 90° 회전). 그래서 `bezelRadius`·`screenRadius` 같은 필드는 없다. 카메라 컷아웃 색도 필드가 아니다 — 렌즈 링을 품은 컷아웃은 화면에 뚫린 구멍이라 `cutoutColor` 를, 링이 없는 컷아웃은 그 자체가 렌즈라 `lensColor` 를 받는다.

색과 길이에는 두 종류가 있다.

- **하드웨어** — 레일·림·베젤·버튼·카메라·안테나 띠. 색은 **디자이너 사본의 값을 그대로 적은 리터럴**이라 밝기·고대비 모드와도, 앱의 팔레트와도 무관하고(실제 기기는 다크 모드에서 색이 바뀌지 않고, 앱의 브랜드 색으로 칠해져 있지도 않다) 길이는 논리 px 입니다. 몸체 채움 · 림 · 베젤 · 버튼 밑바탕 · 렌즈 · 코어 · 안테나 띠가 여기에 속합니다. 버튼 광택 · 림 글로 · 베젤 안쪽 그림자 · 버튼 두께 음영 · 몸체 드롭 섀도는 흰색이나 검정을 알파로 겹친 광학 효과이고, 역시 리터럴입니다. 몸체 아래 그림자는 어느 모드에서나 검정입니다.
- **운영체제 화면** — 화면 채움·상태 표시줄·홈 제스처 바. 색은 활성 테마(`surface` · `on-surface`)를 따르고 `statusBar*` · `gestureBar*` 길이는 iOS point이며 기기·방향별 고정 배율로 그립니다.

하드웨어 색은 시맨틱 슬롯을 읽지 않습니다. 그래서 모드를 바꾸면 화면 · 상태 표시줄 · 홈 제스처 바만 바뀌고 기기는 그대로이며, 브랜드 팔레트를 쓰는 앱에서도 기기 색은 같습니다. 기기 색을 바꾸려면 아래 슬롯에 색을 직접 넘깁니다.

몸체 채움은 그라디언트가 기본입니다. `railColor` (목업 공유 `frameColor` 포함)를 말하면 몸체가 그 단색이 되고, `railGradient` 를 말하면 `railColor` 보다 우선합니다. 코어 채움도 같은 규칙입니다 — `cutoutColor` 를 말하면 단색, `coreGradient` 를 말하면 그라디언트입니다.

#### 몸체 · 림

| 슬롯 | 타입 | 기본값 | 비고 |
|------|------|--------|------|
| `backgroundColor` | `CoreColor?` | `surface` | 자식과 SafeArea 여백 뒤, 상태 표시줄 바탕까지의 화면 채움. 테마를 따른다. |
| `railGradient` | `CoreGradient?` | 위→아래 `#C3C4C6` · `#7D7F82` · `#7D7F82` · `#AEAFB2` (0 · 0.1 · 0.9 · 1) | 몸체 채움. 가로·세로 모두 위→아래. `railColor` 보다 우선한다. |
| `railColor` | `CoreColor?` | `#7D7F82` | 몸체를 단색으로 만든다. 말했을 때만 그려진다. 기본값은 그라디언트의 가운데 색이다. |
| `borderRadius` | `CoreBorderRadius?` | 기기별 | 본체 radius. 베젤은 `− railWidth`, 화면은 `− inset` 으로 파생. |
| `railWidth` | `double?` | `3` | 몸체 가장자리에서 베젤까지의 고리 두께. 림과 안테나 띠가 이 안에 놓인다. |
| `borderColor` | `CoreColor?` | `#646568` | 림 stroke — 몸체 안쪽 가장자리. |
| `borderWidth` | `double?` | `CoreStrokeWidth.stroke1` | 림 stroke 두께. |
| `rimHighlightColor` | `CoreColor?` | `#FFFFFF` | 림 바로 안쪽의 밝은 헤어라인. |
| `rimHighlightWidth` | `double?` | `0.5` | 박스 안쪽으로 그린다. |
| `rimHighlightInset` | `double?` | `0.4` | 몸체의 위·아래 가장자리에서만 들여 쓴다 (왼쪽·오른쪽은 그대로). 모서리 radius 는 몸체의 것을 줄이지 않는다. |
| `rimGlowGradient` | `CoreGradient?` | 위→아래 `#FFFFFF` → 투명 (0 → 0.51) | 림 글로 stroke. 방향은 가로·세로 모두 위→아래. 흰색이 투명으로 사라지는 광학 효과라 모드와 무관하다. |
| `rimGlowOpacity` | `double?` | `CoreOpacity.opacity50` | stroke 전체에 거는 불투명도 (stop 마다 곱하지 않는다). |
| `rimGlowWidth` | `double?` | `0.6` | 박스 안쪽으로 그린다. |
| `rimGlowTopInset` | `double?` | `0.8` | 몸체의 위 가장자리에서만 들여 쓴다. |
| `rimGlowBottomInset` | `double?` | `0.4` | 몸체의 아래 가장자리에서만 들여 쓴다. 림 하이라이트와 같은 값이라 두 stroke 가 같이 끝난다. |
| `rimGlowBlur` | `double?` | `0.8` | 글로 stroke 에만 거는 레이어 블러 반경. |

#### 베젤 · 화면

| 슬롯 | 타입 | 기본값 | 비고 |
|------|------|--------|------|
| `bezelWidth` | `double?` | 기기별 | 베젤 두께. 화면 inset 은 `railWidth + bezelWidth`. |
| `bezelColor` | `CoreColor?` | `#000000` | 베젤 채움. |
| `bezelBorderColor` | `CoreColor?` | `#27282B` | 베젤 박스 **바깥**(레일 위)에 그리는 윤곽선. |
| `bezelBorderWidth` | `double?` | `0.5` | 그림의 선이라 서피스 스타일의 stroke 바닥값이 올리지 않는다 (림 stroke · 배터리 윤곽선도 같다). |
| `bezelInnerShadowColor` | `CoreColor?` | `#FFFFFF` 16% (`0x29FFFFFF`) | 베젤 안쪽 그림자. 유리에 흰색을 알파로 겹친 광학 효과라 모드와 무관하다. 알파를 색에 담는다. 오프셋은 `(0, 0)`. |
| `bezelInnerShadowBlur` | `double?` | `0.5` | |
| `bezelInnerShadowSpread` | `double?` | `0.3` | |
| `screenAspectWidth` / `screenAspectHeight` | `double?` | 기기별 | 화면 비율의 두 항. **방향은 말하지 않는다** — 긴 변 먼저 읽는 비례이고, 어느 쪽이 길어지는지는 `orientation` 이 정한다. |
| `containerStyle` | `CoreOutlinedContainerStyle?` | 그림자 `CoreShadow.xl`, 그림자 색 `#000000` | 합성한 `OutlinedContainer` 본체에 넘기는 안쪽 부품의 스타일. 몸체 채움은 `railGradient` · `railColor` 가 정한다. 그림자 색(`shadowBaseColor`)은 검정 리터럴이라 Dark 에서도 흰 빛무리가 생기지 않는다. |

#### 카메라

| 슬롯 | 타입 | 기본값 | 비고 |
|------|------|--------|------|
| `cameraPlacement` | `CoreMockupCameraPlacement?` | 기기별 | `screen` 은 화면을 파낸 알약, `bezel` 은 화면 위 베젤 띠 안. 카메라 부품이 놓이는 공간을 정한다. |
| `cameraWidth` / `cameraHeight` | `double?` | 기기별 | 세워 든 알약의 긴 변 · 짧은 변. |
| `cameraOffset` | `double?` | 기기별 | 카메라가 앉은 공간(화면 또는 베젤 박스)의 위 가장자리에서의 거리. 돌린 폰은 화면의 **왼쪽** 가장자리에서 잰다. |
| `lensSize` / `lensOffset` | `double?` | 기기별 | 렌즈 링 지름 · 알약 끝에서의 거리 (세운 자세는 오른쪽 끝, 돌린 폰은 위쪽 끝). `lensSize: 0` 이면 링 없음. |
| `cameraCoreSize` | `double?` | 기기별 | 렌즈 코어 지름. |
| `lensColor` | `CoreColor?` | `#000000` | 렌즈 링, 또는 링이 없을 때 컷아웃 자체. |
| `cutoutColor` | `CoreColor?` | `#000000` | 렌즈 링을 품은 컷아웃. 말하면 코어도 이 단색이 된다. |
| `coreGradient` | `CoreGradient?` | 방사형 `#000000` · `#0A3348` · `#0C3B52` · `#105171` · `#0C3B52` · `#000000` (0.2 · 0.35 · 0.5 · 0.62 · 0.8 · 1) | 코어 채움 — 코어 박스의 중심에서 가장자리까지. 가운데가 검정, 그 둘레가 파란 유리 광택, 가장자리가 다시 검정이다. |
| `lensHighlightColor` | `CoreColor?` | `#FFFFFF` | 코어 위의 반짝임. |
| `lensHighlightSizeRatio` | `double?` | `4/15` | 코어 지름 대비 하이라이트 지름. |
| `lensHighlightOffsetXRatio` / `lensHighlightOffsetYRatio` | `double?` | `2/15` · `1/15` | 코어의 왼쪽·위쪽에서 하이라이트까지의 거리, 코어 지름 대비. 자세와 무관하게 왼쪽 위에 놓인다. |

#### 하드웨어 버튼

| 슬롯 | 타입 | 기본값 | 비고 |
|------|------|--------|------|
| `buttonColor` | `CoreColor?` | `#AEAFB2` | 버튼 밑바탕 단색 — 그 위에 광택 두 겹이 올라간다. 몸체를 따라가지 않는 자기 색이다. |
| `buttonLengthGradient` | `CoreGradient?` | 8 stop, 위→아래로 저작 — 양 끝 가까이에 밝은 띠와 어두운 띠 (흰색 · 검정 알파 리터럴) | 길이 방향 광택. 세로 버튼은 위→아래, 가로 버튼은 왼쪽→오른쪽으로 돌려 쓰므로 `begin` · `end` 는 읽지 않는다. |
| `buttonDepthColor` | `CoreColor?` | `#000000` 35% | 두께 방향 음영 — 몸체에 가까운 쪽이 이 색이고 먼 쪽은 투명. |
| `buttonThickness` / `buttonProtrusion` | `double?` | `CoreStrokeWidth.stroke2` · `1.5` | 버튼 두께 · 본체 밖으로 돌출하는 거리. 나머지(`0.5`)는 몸체 뒤로 들어간다. |
| `powerButtonLength` / `powerButtonOffset` | `double?` | 기기별 | 세워 든 자세의 전원 버튼 길이 · 위치(변 길이 대비 비율). |
| `volumeButtonLength` / `volumeButtonOffset` | `double?` | 기기별 | 세워 든 자세의 볼륨 버튼 길이 · 위치(비율). |
| `volumeButtonSpacing` | `double?` | 기기별 | 두 볼륨 버튼 사이 간격. `0` 이면 버튼 하나. |
| `landscapePowerButtonLength` / `landscapePowerButtonOffset` | `double?` | 기기별 | `orientation: .landscape` 일 때의 전원 버튼 길이 · 위치(비율). |
| `landscapeVolumeButtonLength` / `landscapeVolumeButtonOffset` | `double?` | 기기별 | 같은 자세의 볼륨 버튼. |

버튼이 **어느 변**에 붙는지는 파생되고(세운 자세를 시계방향으로 한 변씩 돌린다), 그 변을 따라 **얼마나 들어가는지**와 **얼마나 긴지**만 `landscape*` 필드에서 적는다 — 캔버스가 그 자리를 회전이 아니라 눈으로 잡기 때문이다. 태블릿의 가로 버튼은 세로 버튼과 길이도 다르다.

#### 안테나 띠

| 슬롯 | 타입 | 기본값 | 비고 |
|------|------|--------|------|
| `antennaBandLength` | `double?` | 기기별 | 띠 길이. `0` 이면 띠 없음. 두께는 `railWidth`. |
| `antennaGradient` | `CoreGradient?` | 위→아래 `#FCFCFD` → `#E4E5E7` | 띠 하나하나의 위→아래 (눕힌 띠도 자기 기준). |
| `antennaOpacity` | `double?` | `0.7` | 띠 하나에 거는 불투명도. |
| `antennaSideNearOffset` / `antennaSideFarOffset` | `double?` | `35.782` · `35.745` | 세운 자세에서 양쪽 변 띠 두 쌍이 위쪽 끝 · 아래쪽 끝에서 떨어진 거리. 캔버스가 위아래 대칭이 아니라 서로 다른 값이다. |
| `antennaTopOffset` / `antennaBottomOffset` | `double?` | `35.659` · `31.549` | 윗변 띠(오른쪽 끝에서) · 아랫변 띠(왼쪽 끝에서)의 거리. |

#### 상태 표시줄

길이는 모두 iOS point 입니다. 높이·위치·간격은 기기마다 다르고, 시각·날짜·배터리 문구와 글리프 모양은 필드가 아니라 고정 상수입니다.

| 슬롯 | 타입 | 기본값 | 비고 |
|------|------|--------|------|
| `systemBarReferenceWidth` / `landscapeSystemBarReferenceWidth` | `double?` | 기기별 | 상태 표시줄·홈 제스처 바를 저작한 폭 (세운 자세 · 돌린 자세). 기준 iOS 폭. 0 이하이면 시스템 바 배율이 0이 된다. |
| `systemBarReferenceScale` / `landscapeSystemBarReferenceScale` | `double?` | 기기별 | iOS point를 논리 px로 변환하는 고정 배율. 본체 너비와 독립적이다. |
| `statusBarHeight` / `landscapeStatusBarHeight` | `double?` | 기기별 | 상태 표시줄 높이. `0` 이면 그리지 않는다 (폰 가로). |
| `statusBarInset` | `double?` | 기기별 | 화면 옆 가장자리에서 첫·마지막 그룹까지. |
| `statusBarContentCenter` | `double?` | 기기별 | 막대 위쪽에서, 모든 글자와 글리프가 가운데 놓이는 선까지의 거리. |
| `statusBarWingWidth` | `double?` | 기기별 | `0` 보다 크면 각 그룹이 고정 폭의 박스 안에 가운데 정렬된다(폰). 박스는 화면 가장자리에 고정된다. `0` 이면 두 그룹이 양쪽 가장자리에 붙는다(태블릿). |
| `statusBarTrailingInset` | `double?` | 기기별 | 오른쪽 날개가 바깥쪽에 더 비워 두는 거리. 날개가 있을 때만 의미가 있다. |
| `statusBarTrailingSpacing` | `double?` | 기기별 | 오른쪽 그룹 항목 사이 간격. |
| `statusBarClockSpacing` | `double?` | `CoreSpace.space2` | 시계와 AM/PM 사이 (태블릿). |
| `statusBarLeadingSpacing` | `double?` | `CoreSpace.space8` | 시계 묶음과 날짜 사이 (태블릿). |
| `statusBarTextStyle` | `CoreTextStyle?` | 기기별 — 폰 `titleSmall`, 태블릿 `labelLarge` + `on-surface` | 시계·날짜·배터리 문구. 역할과 색으로 저작하고, 글자 크기가 기기·방향별 고정 배율로 줄어든다. |
| `statusBarIconColor` | `CoreColor?` | `on-surface` | 신호·Wi-Fi 글리프, 폰 배터리의 레벨, 태블릿 배터리. |
| `statusBarBatteryBorderColor` | `CoreColor?` | `on-surface` 35% | 폰 배터리의 바깥 윤곽. |
| `statusBarBatteryCapColor` | `CoreColor?` | `on-surface` 40% | 폰 배터리의 꼭지. |

#### 홈 제스처 바

길이는 모두 iOS point 입니다.

| 슬롯 | 타입 | 기본값 | 비고 |
|------|------|--------|------|
| `gestureBarColor` | `CoreColor?` | `on-surface` | 막대 색. 불투명. |
| `gestureBarWidth` / `landscapeGestureBarWidth` | `double?` | 기기별 | 막대 폭 (세운 자세 · 돌린 자세). |
| `gestureBarHeight` | `double?` | `5` | 막대 두께. |
| `gestureBarOffset` | `double?` | `CoreSpace.space8` | 화면 아래 가장자리에서 막대 아랫변까지. |
| `gestureBarRadius` | `double?` | `CoreRadius.radius2` | 막대 모서리. 높이의 절반보다 조금 작아서 끝이 둥글 뿐 알약은 아니다. |
| `gestureBarAreaHeight` / `landscapeGestureBarAreaHeight` | `double?` | 기기별 | 보이는 막대가 아래 안전 여백으로 확보하는 영역 높이. |
| `gestureBarWidthRatio` | `double?` | 없음 | **Deprecated (since 0.154)** — 막대를 화면 폭의 비율로 고정한다. 말하면 `gestureBarWidth` 보다 우선한다. `gestureBarWidth` · `landscapeGestureBarWidth` 로 옮긴다. |

#### 기기별 기본값 (`defaultsByDevice`)

| 필드 | `phone` | `tablet` |
|------|---------|----------|
| `screenAspectWidth` : `screenAspectHeight` | `9 : 19.5` | `299 : 433` (캔버스 화면 박스 `299 × 433` 의 비례) |
| `borderRadius` | `CoreRadius.radius24` | `CoreRadius.radius16` |
| 레일 + 베젤 | `3 + 5` — 화면이 몸체 가장자리에서 `8` | `3 + 8` — `11` |
| `cameraPlacement` | `screen` | `bezel` |
| 카메라 | 알약 `45 × 13` (`cutoutColor`), 위에서 `4`, 렌즈 링 `6.5` (끝에서 `3.25`), 코어 `3.9` | 원 `4 × 4` (`lensColor`), 베젤 띠 위에서 `2`, 링 없음, 코어 `2.4` |
| 전원 버튼 | 우측, 위에서 `0.30`, 길이 `40` | 위, 오른쪽 끝에서 `0.1167`, 길이 `45.433` |
| 볼륨 버튼 | 좌측, 위에서 `0.20`, 길이 `26` × 2 (간격 `8`) | 좌측, 위에서 `0.1838`, 길이 `33.317` × 1 |
| 전원 버튼 (가로) | 아래, 오른쪽 끝에서 `0.30`, 길이 `40` | 우측, 위에서 `0.1550`, 길이 `49.522` |
| 볼륨 버튼 (가로) | 위, 왼쪽에서 `0.20`, 길이 `26` | 위, 왼쪽에서 `0.6205`, 길이 `36.316` |
| `antennaBandLength` | `1.9` (여섯 개) | `0` (없음) |
| 기준 폭 (세로 · 가로) | `402` · `874` | 약 `834.7` · 약 `1208.8` |
| 고정 배율 (세로 · 가로) | `144 / 402` · `312 / 874` | `144 / 402` · `144 / 402` |
| 상태 표시줄 높이 (세로 · 가로) | `59` · 없음 | `32` · `32` |
| `statusBarInset` / `statusBarWingWidth` | `24` / `101` | `16` / `0` |
| `statusBarContentCenter` | `32.5` | `16` |
| `statusBarTrailingInset` / `statusBarTrailingSpacing` | `2` / `6` | `0` / `4` |
| `statusBarTextStyle` | `titleSmall` | `labelLarge` |
| 홈 제스처 바 폭 (세로 · 가로) | `144` · `209` | `314` · `314` |
| 홈 제스처 바 영역 높이 (세로 · 가로) | `34` · `21` | `20` · `20` |

<a id="resolve-chain"></a>

### 값이 정해지는 순서

```text
Core{Variant}Style.defaultX                                  // 디자인 시스템 기본값
  → CoreMockupTheme.style                                    // 목업 공유 겉모습
  → CoreMockup{Variant}Theme.style                           // 프로젝트 공통
  → widget.mockup{Variant}Style                              // 인스턴스별
  → frameColor                                               // 명시한 프레임 면
```

`MockupDevice` 는 `CoreMockupDeviceStyle.defaultsByDevice[device]` 가 기본값 층에, `CoreMockupDeviceStyle.defaultsByFinish[finish]` 가 그 위에 flat 마감의 값을 덮고, `CoreMockupDeviceTheme.finishStyles[finish]` 가 `deviceStyles[device]` 뒤 위젯 앞에서 마감별 프로젝트 override 를 받으며, `CoreMockupDeviceTheme.deviceStyles[device]` 가 `CoreMockupDeviceTheme.style` 과 위젯 사이에 끼어 기기별 프로젝트 override 를 받는다.

<a id="마이그레이션-migration"></a>

## 마이그레이션

### 통합 API로 이전

Flutter와 Jaspr Web에서 생성 결과의 타입은 모두 `Mockup`입니다. 기존 클래스와 스타일 체인을 사용하는 문서도 계속 사용할 수 있습니다.

| 기존 호출 | 새 호출 |
|---|---|
| `MockupBrowser(...)` | `Mockup.browser(...)` |
| `MockupBrowser(addressBar: null, ...)` | `Mockup.desktop(...)` |
| `MockupDevice(...)` | `Mockup.device(...)` |
| `MockupFoldable(...)` | `Mockup.foldable(...)` |

`profile`을 지정하면 선택한 측정 조건의 회전이 `orientation`에 우선합니다. `contentFit: MockupContentFit.safeArea`가 적용되는 범위는 child 슬롯까지입니다. 시스템 API나 웹 페이지의 전역 viewport는 호스트 환경을 따릅니다. 프로필이 없는 기존 목업의 시스템 장식과 여백은 [배치](#배치)에서 확인할 수 있습니다.

### 상태 표시줄 · 홈 제스처 바 · 하드웨어 기본값

**제스처 바 길이의 단위가 바뀌었다.** `gestureBarHeight` · `gestureBarOffset` 은 이제 논리 px 가 아니라
**iOS point** 이고, 기기·방향별 고정 배율로 그립니다. 폰 세로의 배율은 `144 / 402` 입니다.
px로 저작했던 값은 같은 숫자로 그려지지 않습니다. 예를 들어 `gestureBarHeight: 4`는
폰 세로에서 약 `1.43px`로 그려집니다. 값을 point로 다시 정합니다.

```dart
// before — 제스처 바를 화면 폭 비율과 px 로 저작했다
MockupDevice(
  mockupDeviceStyle: CoreMockupDeviceStyle(
    gestureBarWidthRatio: 0.5,
    gestureBarHeight: 6,
  ),
  child: screenshot,
)

// after — point 로 저작하면 화면 폭에 맞춰 함께 줄어든다
MockupDevice(
  mockupDeviceStyle: CoreMockupDeviceStyle(
    gestureBarWidth: 200,
    gestureBarHeight: 8,
  ),
  child: screenshot,
)
```

`gestureBarWidthRatio` 는 deprecated (since 0.154) 이다. 말하면 계속 막대를 그 화면 폭 비율에 고정하고
`gestureBarWidth` 보다 우선하므로 동작은 유지되지만, 막대를 비율이 아니라 point 길이로 저작한다.
`CoreMockupDeviceStyle.defaultBezelWidth` · `defaultCameraCoreSize` · `defaultGestureBarWidthRatio` 도
deprecated (since 0.154) 이다 — 베젤 두께·코어 지름·막대 폭은 기기마다 다른 값이라
`CoreMockupDeviceStyle.defaultsByDevice[device]` 에서 읽는다.

**기본 모양이 바뀌었다.** 값을 말하지 않은 호출부도 그림이 달라진다.

- 상태 표시줄이 기본으로 그려지고 위 안전 여백을 확보한다. 그 여백이 필요 없으면 `showStatusBar: false` (폰은 카메라 몫의 여백만 남는다).
- 홈 제스처 바가 `on-surface` **불투명**이다 (옛 20%).
- 몸체가 단색이 아니라 그라디언트이고 림 하이라이트·글로, 베젤 윤곽·안쪽 그림자, 폰의 안테나 띠가 생겼다. 레일 색(`railColor` · 공유 `frameColor`)을 말했다면 몸체는 계속 그 단색이다.
- `buttonColor` 가 레일 색과 같은 값이 아니다 — 광택 두 겹 아래의 밑바탕 단색이다.
- 레일 `3` · 베젤 폰 `5` / 태블릿 `8` · 카메라 폰 `45 × 13` 알약 · 버튼 두께 `2` · 돌출 `1.5` 로 하드웨어 기본값이 달라졌다.
- 태블릿은 비율이 `299 : 433`, radius 가 `radius16` 이고 카메라가 화면 안이 아니라 위쪽 베젤 띠에 있다. 같은 `width` 에서 옛 `3:4` 보다 길다.
- 가로로 돌린 폰의 카메라가 화면 위 가운데가 아니라 왼쪽 가장자리로 간다.

### 가로는 비율이 아니라 `orientation` 이 말한다

옛 `MockupDevice` 는 가로를 별도 축으로 두지 않고 `screenAspectWidth` 가
`screenAspectHeight` 보다 크면 가로로 읽었다. 이제 **`orientation` 이 그 하나의
출처**이고, 비율은 방향을 말하지 않는 비례 — 긴 변 먼저 읽는다 — 로만 남는다.

```dart
// before — 비율을 뒤집어 가로를 만들었다
MockupDevice(
  device: .tablet,
  mockupDeviceStyle: CoreMockupDeviceStyle(
    screenAspectWidth: 4,
    screenAspectHeight: 3,
  ),
  child: screenshot,
)

// after
MockupDevice(
  device: .tablet,
  orientation: .landscape,
  child: screenshot,
)
```

옛 방식으로 가로 비율을 저작해 두었다면 그 기기는 이제 **세로로 그려진다** —
비율이 긴 변 먼저 읽는 세로 비례로 정규화되고 `orientation` 이 기본값 `portrait` 이기 때문이다.
`orientation: .landscape` 를 주고 비율 override 는 지우면 된다.

폰도 이제 가로를 갖는다. 돌린 몸체는 버튼을 데려가므로 폰 가로는 volume 이 위,
power 가 아래다 — 옛 코드가 그리던(좌우 변에 그대로 두는) 모습과 다르다.

### MockupPhone → MockupDevice

`MockupPhone` 은 `MockupDevice` 로 이름이 바뀌었다. `device` 의 기본값이 `phone` 이라 새 이름으로 바꾸기만 하면 그대로 폰을 그린다. 옛 이름(`MockupPhone` 타입 별칭, 파라미터 `mockupPhoneStyle`)은 어느 플랫폼에도 없다 — 아래처럼 고쳐야 컴파일된다.

```dart
// before — 옛 이름은 이제 없어 주석으로 둔다
// MockupPhone(
//   mockupPhoneStyle: CoreMockupDeviceStyle(borderColor: CoreColor.token(CoreColors.outline)),
//   child: screenshot,
// )

// after
MockupDevice(
  mockupDeviceStyle: CoreMockupDeviceStyle(borderColor: CoreColor.token(CoreColors.outline)),
  child: screenshot,
)
```

**기계적 치환만으로는 끝나지 않는 부분** — 그림이 달라진다:

- 기본 화면 비율이 `9:16` 에서 `9:19.5` 로 바뀌어 같은 `width` 에서 기기가 더 길다.
- 화면에 여백이 없다 — 옛 `innerPadding` 이 사라져 `child` 가 화면을 가장자리까지 채운다.
- 카메라가 흐름에서 빠져 화면 위에 겹친다. 상단 베젤이 두꺼웠던 비대칭이 없어진다.
- 레일·림·베젤·버튼이 밝기·고대비 모드와 무관한 고정 색이 되고 본체에 어느 모드에서나 검정인 그림자(`CoreShadow.xl`)가 생긴다.

**사라진 필드와 대체:**

| 옛 필드 | 대체 |
|---------|------|
| `frameColor` | `railColor` |
| `outerPadding` | `railWidth` + `bezelWidth` (사방 균일) |
| `innerPadding` | 없음 — 화면은 캔버스 |
| `screenBorderRadius` | 없음 — `borderRadius − (railWidth + bezelWidth)` 로 파생 |
| `cameraBorderRadius` | 없음 — 카메라 짧은 변의 절반으로 파생 |
| `cameraSize` | `cameraWidth` / `cameraHeight` |
| `cameraPadding` | `cameraOffset` (화면 위 가장자리에서의 거리) |
| `cameraColor` | 없음 — 렌즈 링을 품은 컷아웃은 `cutoutColor`, 링이 없는 컷아웃(그 자체가 렌즈)은 `lensColor` |

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<a id="code"></a>
<a id="mockupcode"></a>
<a id="coremockupcodestyle"></a>

코드 행의 접두사와 색을 지정하는 독립 컴포넌트는 [MockupCode](/components/mockup-code)에서 확인할 수 있습니다.

- **[MockupFoldable](/components/mockup-foldable)**: 가운데가 접히는 기기 프레임이 필요할 때 사용
- **[Card](/components/card)**: 단순한 콘텐츠 컨테이너가 필요할 때 사용
- **[CodeSnippet](/components/code-snippet)**: 코드 하이라이팅이 필요한 코드 블록에 사용

### 조합 예제

```dart
// 랜딩 페이지 히어로 섹션
Row(
  children: [
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CoUI로 아름다운 UI 만들기').headlineLarge.onSurface,
          const Gap.space16(),
          Text('Flutter와 Web을 동시에 지원하는 디자인 시스템').bodyMedium.onSurfaceVariant,
          const Gap.space24(),
          Button(
            onPressed: handleGetStarted,
            child: const Text('시작하기'),
          ),
        ],
      ),
    ),
    const Gap.space32(),
    Expanded(
      child: MockupBrowser(
        addressBar: 'https://coui.cocode.im',
        child: Image.asset('assets/screenshots/landing.png'),
      ),
    ),
  ],
)
```

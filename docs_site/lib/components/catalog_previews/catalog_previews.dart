/// 컴포넌트 전체 보기 카드의 **디자인 미리보기** — Figma `CoUI website` 의
/// "Components - 전체 보기" 프레임이 카드마다 구성한 연출을 그대로 옮긴다.
///
/// 카드의 미리보기는 먼저 이 맵에서 찾는다. 없는 카드는 컴포넌트 문서의 기본
/// 미리보기(`kWebPreviewRegistry`)를 쓴다. 섹션마다 파일 하나(`control.dart` …)가
/// 자기 맵을 내고 아래에서 합친다.
///
/// ## 무대(stage)가 주는 것
///
/// 무대는 250 × 160 이고 안쪽 여백 20 이다(`docs-designed-pages.css` 의
/// `.catalog-stage`). 넘치는 것은 잘리고, 카드 데이터의 `stage` 종류가 정렬을 정한다.
///
/// - `fit`: 가운데에 놓는다(무대보다 크면 위에서부터 보인다).
/// - `bleed`: 위 · 왼쪽에 붙이고 오른쪽 · 아래 여백이 없다 — 큰 컴포넌트가 잘려 나간다.
/// - `edge`: 아래에 붙이고 여백이 없다.
///
/// 카탈로그 데이터의 `scale`(디자인의 "축소 N%")이 1 이 아니면 빌더가 돌려준
/// **루트 요소**에 `zoom` 이 걸린다 — 빌더는 축소를 직접 하지 않고, 루트 하나를
/// 돌려준다(여러 요소가 필요하면 `div` 로 묶는다). 예외는 디자인이 비율 표시 없이
/// 인스턴스 자체(또는 그 일부)를 줄여 그린 자리다 — 카탈로그 값은 디자인의 표시만
/// 담으므로, 그 자리는 빌더 안에서 `zoom` 으로 맞춘다. 디자인보다 여백을 더 두기로 한
/// 자리(FileInput)도 같은 방법으로 맞춘다.
///
/// ## 규칙
///
/// - 컴포넌트는 `coui_web` 의 것을 쓴다. 상자 · 색 · 글자를 손으로 다시 그리지 않는다.
///   디자인이 "연출"(컴포넌트가 아닌 막대 · 선 · 배경)로 그린 것만 `div` 와 토큰
///   (`var(--coui-…)`)으로 그린다.
/// - 글자는 디자인의 문구 그대로 쓴다(한국어).
/// - 미리보기는 정적이다 — 핸들러를 달지 않는다. 무대가 `inert` 이다.
/// - 마크업은 필요한 만큼만 낸다(무대 밖으로 잘려 안 보이는 행은 싣지 않는다) —
///   갤러리 전체의 gzip 무게 게이트(`component_grid_render_test.dart`)가 있다.
library;

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'control.dart';
import 'display.dart';
import 'display_more.dart';
import 'form.dart';
import 'form_choice.dart';
import 'icon_text.dart';
import 'layout.dart';
import 'menu_overlay.dart';
import 'navigation.dart';

/// 무대 안쪽 폭보다 넓은 구성을 좌우로 똑같이 넘치게 가운데에 둔다. 무대의
/// `safe center` 는 넘치는 것을 시작 쪽에 붙이고, 음수 여백은 `zoom` 에 따라
/// 길이가 달라져서, 폭을 꽉 채운 상자 안에서 가운데에 놓는다. [child] 는
/// 줄어들지 않아야 한다(`flex: none`).
Component catalogWide(Component child) => div(
  styles: const Styles(raw: {'display': 'flex', 'justify-content': 'center', 'width': '100%', 'flex': 'none'}),
  [child],
);

/// 카드 슬러그 → 디자인 미리보기 빌더.
typedef CatalogPreview = Component Function(BuildContext context);

/// 모든 섹션의 디자인 미리보기.
final Map<String, CatalogPreview> kCatalogPreviews = {
  ...kControlCatalogPreviews,
  ...kFormCatalogPreviews,
  ...kFormChoiceCatalogPreviews,
  ...kDisplayCatalogPreviews,
  ...kDisplayMoreCatalogPreviews,
  ...kLayoutCatalogPreviews,
  ...kNavigationCatalogPreviews,
  ...kMenuOverlayCatalogPreviews,
  ...kIconTextCatalogPreviews,
};

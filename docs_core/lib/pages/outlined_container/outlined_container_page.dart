/// OutlinedContainer 페이지 — 플레이그라운드와 장면이 함께 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `outlined_container_web.dart` · `outlined_container_flutter.dart` 가
/// 그린다. 이 폴더는 `tool/gen_page_registry.dart` 가 찾아 레지스트리에
/// 싣는다.
///
/// 속성은 `containerStyle` 의 필드 이름을 그대로 쓴다 — `borderStyle` ·
/// `borderWidth` · `borderRadius`(`CoreRadius` 단계의 숫자) · `elevation` ·
/// `backgroundColor`(`primaryContainer` 만 읽는다). 두 플랫폼이 같은 상자를
/// 그리도록 속성 해석과 스타일 조립은 이 파일의 [outlinedContainerPreviewStyle]
/// 한 곳에 둔다. variant · 크기 축은 없다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/outlined-container.md`.
const String slug = 'outlined-container';

/// 플레이그라운드와 장면의 상자 안 글자.
const String kOutlinedContainerLabel = '테두리 컨테이너';

/// `outlined-container/chain` 장면의 둘째 상자 글자.
const String kOutlinedContainerCustomLabel = '직접 지정';

/// `outlined-container/related-card` 장면의 카드 머리글.
const String kOutlinedContainerCardHeader = '주문 요약';

/// `outlined-container/related-card` 장면의 카드 본문.
const String kOutlinedContainerCardBody = '슬롯에 내용을 넣습니다.';

/// `outlined-container/related-card` 장면의 카드 폭(logical px).
const double kOutlinedContainerCardWidth = 220;

/// `outlined-container/related-focus-outline` 장면의 상자 안 글자.
const String kOutlinedContainerFocusLabel = '포커스 링';

/// 장면 상자의 안쪽 여백.
const CoreEdgeInsets kOutlinedContainerScenePadding = CoreEdgeInsets.all(CoreSpace.space16);

/// `borderWidth` 속성이 읽는 값.
const Map<String, double> _kPreviewBorderWidths = {
  '1': CoreStrokeWidth.stroke1,
  '2': CoreStrokeWidth.stroke2,
  '4': CoreStrokeWidth.stroke4,
};

/// `borderRadius` 속성이 읽는 값.
const Map<String, double> _kPreviewRadii = {
  '0': CoreRadius.radius0,
  '8': CoreRadius.radius8,
  '16': CoreRadius.radius16,
  '24': CoreRadius.radius24,
};

/// 속성의 `borderStyle` → 테두리 모양. 없거나 모르는 값은 기본값.
CoreOutlinedContainerBorderStyle _previewBorderStyle(Map<String, String> props) =>
    CoreOutlinedContainerBorderStyle.values.asNameMap()[props['borderStyle']] ??
    CoreOutlinedContainerStyle.defaultBorderStyle;

/// 속성의 `borderWidth` → 테두리 두께. 없거나 모르는 값은 기본값.
double _previewBorderWidth(Map<String, String> props) =>
    _kPreviewBorderWidths[props['borderWidth']] ?? CoreOutlinedContainerStyle.defaultBorderWidth;

/// 속성의 `borderRadius` → 모서리 반경. 없거나 모르는 값은 16(기본값).
double _previewRadius(Map<String, String> props) => _kPreviewRadii[props['borderRadius']] ?? CoreRadius.radius16;

/// 속성의 `elevation` → 그림자 단계. 없거나 모르는 값은 기본값.
CoreOutlinedContainerElevation _previewElevation(Map<String, String> props) =>
    CoreOutlinedContainerElevation.values.asNameMap()[props['elevation']] ??
    CoreOutlinedContainerStyle.defaultElevation;

/// 속성의 `backgroundColor` 가 `primaryContainer` 인가. 채우면 상자 안 글자도
/// `onPrimaryContainer` 로 바꾼다 — 상자는 `child` 의 글자 색을 정하지 않는다.
bool outlinedContainerPreviewFilled(Map<String, String> props) => props['backgroundColor'] == 'primaryContainer';

/// 속성 → 플레이그라운드 상자의 `containerStyle`.
CoreOutlinedContainerStyle outlinedContainerPreviewStyle(Map<String, String> props) => CoreOutlinedContainerStyle(
  borderStyle: _previewBorderStyle(props),
  borderWidth: _previewBorderWidth(props),
  borderRadius: CoreBorderRadius.all(_previewRadius(props)),
  elevation: _previewElevation(props),
  backgroundColor: outlinedContainerPreviewFilled(props) ? const CoreColor.token(CoreColors.primaryContainer) : null,
  padding: kOutlinedContainerScenePadding,
);

/// `outlined-container/borders` 장면의 상자 스타일. 네 선을 비교하기 쉽게
/// 두께와 색을 키운다. `none` 은 선이 없어 채움을 둔다.
CoreOutlinedContainerStyle outlinedContainerBorderSceneStyle(CoreOutlinedContainerBorderStyle borderStyle) =>
    CoreOutlinedContainerStyle(
      borderStyle: borderStyle,
      borderColor: const CoreColor.token(CoreColors.outline),
      borderWidth: CoreStrokeWidth.stroke2,
      backgroundColor: borderStyle == CoreOutlinedContainerBorderStyle.none
          ? const CoreColor.token(CoreColors.primaryContainer)
          : null,
      padding: kOutlinedContainerScenePadding,
    );

/// `outlined-container/elevations` 장면의 상자 스타일.
CoreOutlinedContainerStyle outlinedContainerElevationSceneStyle(CoreOutlinedContainerElevation elevation) =>
    CoreOutlinedContainerStyle(elevation: elevation, padding: kOutlinedContainerScenePadding);

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'borderStyle': 'solid', 'borderWidth': '1', 'borderRadius': '16', 'elevation': 'none'},
  label: kOutlinedContainerLabel,
  controls: [
    DocsPlaygroundChoice(
      label: 'borderStyle',
      prop: 'borderStyle',
      options: ['solid', 'dashed', 'dotted', 'none'],
      segmented: true,
    ),
    DocsPlaygroundChoice(label: 'borderWidth', prop: 'borderWidth', options: ['1', '2', '4'], segmented: true),
    DocsPlaygroundChoice(label: 'borderRadius', prop: 'borderRadius', options: ['0', '8', '16', '24'], segmented: true),
    DocsPlaygroundChoice(label: 'elevation', prop: 'elevation', options: ['none', 'soft', 'medium', 'strong']),
    DocsPlaygroundFlag(label: 'primaryContainer 채움', on: {'backgroundColor': 'primaryContainer'}),
  ],
  code: _outlinedContainerCode,
);

/// 크기 표. 크기 축이 없는 컴포넌트는 `null`.
///
/// OutlinedContainer 에는 크기 행(`defaultsBySize`)이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

/// 플레이그라운드 코드 — 두 플랫폼이 같다. 기본값과 같은 필드는 적지 않는다.
String _outlinedContainerCode(Map<String, String> props, String? label) {
  final borderStyle = _previewBorderStyle(props);
  final borderWidth = _previewBorderWidth(props);
  final radius = _previewRadius(props);
  final elevation = _previewElevation(props);
  final filled = outlinedContainerPreviewFilled(props);
  final styleLines = [
    if (borderStyle != CoreOutlinedContainerStyle.defaultBorderStyle)
      'borderStyle: CoreOutlinedContainerBorderStyle.${borderStyle.name},',
    if (borderWidth != CoreOutlinedContainerStyle.defaultBorderWidth)
      'borderWidth: CoreStrokeWidth.stroke${borderWidth.toInt()},',
    if (radius != CoreRadius.radius16) 'borderRadius: CoreBorderRadius.all(CoreRadius.radius${radius.toInt()}),',
    if (elevation != CoreOutlinedContainerStyle.defaultElevation)
      'elevation: CoreOutlinedContainerElevation.${elevation.name},',
    if (filled) 'backgroundColor: CoreColor.token(CoreColors.primaryContainer),',
    'padding: CoreEdgeInsets.all(CoreSpace.space16),',
  ];
  final textColor = filled ? '.onPrimaryContainer' : '';

  return [
    'OutlinedContainer(',
    '  containerStyle: const CoreOutlinedContainerStyle(',
    for (final line in styleLines) '    $line',
    '  ),',
    "  child: Text('${label ?? kOutlinedContainerLabel}').bodyMedium$textColor,",
    ')',
  ].join('\n');
}

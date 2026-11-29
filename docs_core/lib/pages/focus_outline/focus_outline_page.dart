/// FocusOutline 페이지 — 플레이그라운드와 장면이 같이 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `focus_outline_web.dart` · `focus_outline_flutter.dart` 가 그린다. 이
/// 폴더는 `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// FocusOutline 은 링만 그리므로 플레이그라운드는 작다. 속성은 둘이다 —
/// `shape`(`rectangle` · `circle`)와 `focused`(링을 켜고 끈다). 감싸는 대상은
/// 모양을 따라간다. `rectangle` 은 카드를 감싸고 링에 카드의 기본 모서리(16)와
/// 같은 반경을 주며, `circle` 은 원형 아바타를 감싼다. 글자 · 반경 · 속성 해석을
/// 이 파일 한 곳에 두어 두 플랫폼의 미리보기와 코드가 같은 값을 쓴다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/focus-outline.md`.
const String slug = 'focus-outline';

/// `rectangle` 이 감싸는 카드의 글자.
const String focusOutlineCardLabel = '알림 설정';

/// `circle` 이 감싸는 아바타의 글자.
const String focusOutlineInitials = 'CO';

/// 카드의 기본 모서리와 같은 반경을 링에 준다.
const CoreFocusOutlineStyle focusOutlineCardRingStyle = CoreFocusOutlineStyle(
  borderRadius: CoreBorderRadius.all(CoreRadius.radius16),
);

/// `focus-outline/radius` 장면에서 `borderRadius` 를 주지 않은 칸의 이름.
const String focusOutlineSquareCaption = 'borderRadius 없음';

/// `focus-outline/radius` 장면에서 카드의 모서리를 맞춘 칸의 이름.
const String focusOutlineMatchedCaption = 'borderRadius 16';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'shape': 'rectangle', 'focused': 'true'},
  controls: [
    DocsPlaygroundChoice(label: 'shape', prop: 'shape', options: ['rectangle', 'circle'], segmented: true),
    DocsPlaygroundFlag(label: 'focused', on: {'focused': 'true'}),
  ],
  code: _focusOutlineCode,
  webCode: _focusOutlineWebCode,
);

/// 크기 표. FocusOutline 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

/// 속성의 `shape` — 없거나 모르는 값은 위젯의 기본값(`rectangle`).
CoreFocusOutlineShape focusOutlinePreviewShape(Map<String, String> props) =>
    previewEnum(CoreFocusOutlineShape.values, props['shape'], CoreFocusOutlineShape.rectangle);

/// 속성의 `focused` — 없으면 위젯의 기본값(`false`).
bool focusOutlinePreviewFocused(Map<String, String> props) => previewFlag(props, 'focused');

String _focusOutlineCode(Map<String, String> props, String? label) => _focusOutlineSnippet(props, web: false);

String _focusOutlineWebCode(Map<String, String> props, String? label) => _focusOutlineSnippet(props, web: true);

/// 두 플랫폼의 코드. Web 은 래퍼가 child 크기를 따르게 하는 `classes` 한 줄이 더 있다.
String _focusOutlineSnippet(Map<String, String> props, {required bool web}) {
  final circle = focusOutlinePreviewShape(props) == CoreFocusOutlineShape.circle;
  final lines = [
    'focused: ${focusOutlinePreviewFocused(props)},',
    if (circle)
      'shape: CoreFocusOutlineShape.circle,'
    else ...const [
      'focusOutlineStyle: CoreFocusOutlineStyle(',
      '  borderRadius: CoreBorderRadius.all(CoreRadius.radius16),',
      '),',
    ],
    if (web) 'classes: WebLayout.inlineFlex,',
    if (circle)
      "child: Avatar(initials: '$focusOutlineInitials', size: CoreComponentSize.lg),"
    else ...const [
      'child: Card(',
      '  variant: CoreCardVariant.outlined,',
      "  child: Text('$focusOutlineCardLabel'),",
      '),',
    ],
  ];
  return 'FocusOutline(\n${lines.map((line) => '  $line').join('\n')}\n)';
}

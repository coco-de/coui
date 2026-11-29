/// Clickable 페이지 — 플레이그라운드와 장면이 함께 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `clickable_web.dart` · `clickable_flutter.dart` 가 그린다. 이 폴더는
/// `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// Clickable 은 스스로 배경이나 테두리를 그리지 않는다. 그래서 미리보기는
/// 테두리 `Card` 하나를 감싸고, 카드의 글자가 `onPressed` 가 불린 횟수를
/// 보인다. 속성은 셋이다 — `pressedScale`(누름 배율), `enabled`,
/// `focusOutline`. 누름 배율은 누를 때, 포커스 링은 키보드로 포커스를 옮겼을
/// 때 보인다. variant · 크기 축은 없다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/clickable.md`.
const String slug = 'clickable';

/// 플레이그라운드 카드의 글자 — 뒤에 누른 횟수가 붙는다.
const String kClickableCountLabel = '누른 횟수';

/// 구조 · 상태 장면의 카드 글자.
const String kClickableDemoLabel = '설정 열기';

/// `clickable/states` 장면의 기본 칸 설명.
const String kClickableRestCaption = '기본';

/// `clickable/states` 장면의 비활성 칸 설명.
const String kClickableDisabledCaption = 'enabled: false';

/// `clickable/states` 장면의 포커스 링 칸 설명 — `FocusOutline` 으로 그린 그림이다.
const String kClickableFocusCaption = '포커스 링 (그림)';

/// `clickable/related-button` 장면의 글자.
const String kClickableRelatedButtonLabel = '저장하기';

/// `clickable/related-link` 장면의 목적지.
const String kClickableRelatedLinkHref = '/components/link';

/// `clickable/related-link` 장면의 글자.
const String kClickableRelatedLinkLabel = 'Link 문서 보기';

/// `clickable/related-focus-outline` 장면의 글자.
const String kClickableRelatedRingLabel = '링만 그리기';

/// 링의 모서리를 `Card` 의 모서리에 맞춘 스타일 — 장면이 함께 쓴다.
const CoreClickableStyle kClickableCardStyle = CoreClickableStyle(
  borderRadius: CoreCardStyle.defaultBorderRadius,
);

/// 그려 둔 포커스 링의 스타일 — [kClickableCardStyle] 과 같은 모서리다.
const CoreFocusOutlineStyle kClickableRingFigureStyle = CoreFocusOutlineStyle(
  borderRadius: CoreCardStyle.defaultBorderRadius,
);

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'pressedScale': '0.97'},
  label: kClickableCountLabel,
  controls: [
    DocsPlaygroundChoice(
      label: 'pressedScale',
      prop: 'pressedScale',
      options: ['1.0', '0.97', '0.9'],
      segmented: true,
    ),
    DocsPlaygroundFlag(label: '비활성', on: {'enabled': 'false'}),
    DocsPlaygroundFlag(label: '포커스 링 끄기', on: {'focusOutline': 'false'}),
  ],
  code: _clickableCode,
);

/// 크기 표. Clickable 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

/// 속성의 `pressedScale` → 누름 배율. 없거나 모르는 값은 기본 배율.
double clickablePreviewPressedScale(Map<String, String> props) => switch (props['pressedScale']) {
  '1.0' => 1.0,
  '0.9' => 0.9,
  _ => CoreClickableStyle.defaultPressedScale,
};

/// 속성의 `enabled` — 없으면 켠다.
bool clickablePreviewEnabled(Map<String, String> props) => previewFlag(props, 'enabled', fallback: true);

/// 속성의 `focusOutline` — 없으면 켠다.
bool clickablePreviewFocusOutline(Map<String, String> props) => previewFlag(props, 'focusOutline', fallback: true);

/// 속성 → 미리보기의 `clickableStyle`. 기본 배율은 따로 적지 않는다.
CoreClickableStyle clickablePreviewStyle(Map<String, String> props) {
  final scale = clickablePreviewPressedScale(props);
  return kClickableCardStyle.copyWith(
    pressedScale: scale == CoreClickableStyle.defaultPressedScale ? null : scale,
  );
}

/// 플레이그라운드 카드의 글자 — [label] 뒤에 [count] 를 붙인다.
String clickableCountText(String label, int count) => '$label: $count';

String _clickableCode(Map<String, String> props, String? label) {
  final scale = clickablePreviewPressedScale(props);
  final lines = [
    'onPressed: increment,',
    if (!clickablePreviewEnabled(props)) 'enabled: false,',
    if (!clickablePreviewFocusOutline(props)) 'focusOutline: false,',
    'clickableStyle: CoreClickableStyle(',
    '  borderRadius: CoreBorderRadius.all(CoreRadius.radius16),',
    // 배율은 고른 글자를 그대로 적는다 — 웹으로 컴파일하면 `1.0` 이 `1` 로 찍힌다.
    if (scale != CoreClickableStyle.defaultPressedScale) '  pressedScale: ${props['pressedScale']},',
    '),',
    'child: Card(',
    '  variant: CoreCardVariant.outlined,',
    "  child: Text('${label ?? kClickableCountLabel}: \$count'),",
    '),',
  ];
  return 'Clickable(\n${lines.map((line) => '  $line').join('\n')}\n)';
}

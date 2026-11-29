/// PanelHeader 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `panel_header_web.dart` · `panel_header_flutter.dart` 가 그린다.
///
/// `narrow` 는 부모의 폭만 줄이는 미리보기 속성이라 코드에는 나오지 않는다.
library;

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/panel-header.md`.
const String slug = 'panel-header';

/// 미리보기의 제목.
const String panelHeaderDemoTitle = '최근 파일';

/// 미리보기의 행동 글자.
const String panelHeaderDemoAction = '모두 보기';

/// 미리보기의 머리글 단계. 문서 페이지의 제목 구조에 끼어들지 않게 3단계로 그린다.
const int panelHeaderDemoHeadingLevel = 3;

/// 장면의 폭(logical px).
const double panelHeaderDemoWidth = 360;

/// 행동이 제목 아래로 내려가는 폭(logical px).
const double panelHeaderNarrowWidth = 200;

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'action': 'true'},
  controls: [
    DocsPlaygroundFlag(label: '행동 (action)', on: {'action': 'true'}),
    DocsPlaygroundFlag(label: '좁은 부모 폭', on: {'narrow': 'true'}),
  ],
  code: _panelHeaderCode,
);

/// 크기 표. PanelHeader 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _panelHeaderCode(Map<String, String> props, String? label) => [
  'PanelHeader(',
  "  title: Text('${label ?? panelHeaderDemoTitle}'),",
  if (previewFlag(props, 'action')) ...[
    '  action: Button(',
    '    variant: CoreButtonVariant.plain,',
    '    size: CoreComponentSize.sm,',
    '    onPressed: showAll,',
    '    trailing: Icon(',
    '      LucideIcons.chevronRight,',
    '      iconStyle: CoreIconStyle(size: CoreIconSize.size14),',
    '    ),',
    "    child: Text('$panelHeaderDemoAction'),",
    '  ),',
  ],
  ')',
].join('\n');

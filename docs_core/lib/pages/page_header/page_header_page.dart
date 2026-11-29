/// PageHeader 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `page_header_web.dart` · `page_header_flutter.dart` 가 그린다.
///
/// `narrow` 는 부모의 폭만 줄이는 미리보기 속성이라 코드에는 나오지 않는다.
library;

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/page-header.md`.
const String slug = 'page-header';

/// 미리보기의 보조 설명.
const String pageHeaderDemoEyebrow = '워크스페이스';

/// 미리보기의 제목.
const String pageHeaderDemoTitle = '설정';

/// 미리보기의 설명.
const String pageHeaderDemoDescription = '멤버, 결제, 연동을 관리해요.';

/// 보조 행동의 글자.
const String pageHeaderDemoSecondary = '취소';

/// 주 행동의 글자.
const String pageHeaderDemoPrimary = '저장';

/// 행동끼리 줄을 바꾸는 장면의 주 행동 글자.
const String pageHeaderDemoLongPrimary = '변경 사항 저장';

/// 미리보기의 머리글 단계. 문서 페이지의 제목 구조에 끼어들지 않게 3단계로 그린다.
const int pageHeaderDemoHeadingLevel = 3;

/// 장면의 폭(logical px).
const double pageHeaderDemoWidth = 360;

/// 행동이 제목 아래로 내려가는 폭(logical px).
const double pageHeaderNarrowWidth = 240;

/// 행동끼리 줄을 바꾸는 폭(logical px).
const double pageHeaderNarrowestWidth = 150;

/// 행동 수.
enum PageHeaderDemoActions { none, one, two }

/// 속성에서 행동 수를 읽는다.
PageHeaderDemoActions pageHeaderDemoActions(Map<String, String> props) =>
    previewEnum(PageHeaderDemoActions.values, props['actions'], PageHeaderDemoActions.two);

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'eyebrow': 'true', 'description': 'true', 'actions': 'two'},
  controls: [
    DocsPlaygroundFlag(label: '보조 설명 (eyebrow)', on: {'eyebrow': 'true'}),
    DocsPlaygroundFlag(label: '설명 (description)', on: {'description': 'true'}),
    DocsPlaygroundChoice(label: '행동 수 (actions)', prop: 'actions', options: ['none', 'one', 'two'], segmented: true),
    DocsPlaygroundFlag(label: '좁은 부모 폭', on: {'narrow': 'true'}),
  ],
  code: _pageHeaderCode,
);

/// 크기 표. PageHeader 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _pageHeaderCode(Map<String, String> props, String? label) {
  final actions = pageHeaderDemoActions(props);
  return [
    'PageHeader(',
    if (previewFlag(props, 'eyebrow')) "  eyebrow: Text('$pageHeaderDemoEyebrow'),",
    "  title: Text('${label ?? pageHeaderDemoTitle}'),",
    if (previewFlag(props, 'description')) "  description: Text('$pageHeaderDemoDescription'),",
    if (actions != PageHeaderDemoActions.none) ...[
      '  actions: [',
      if (actions == PageHeaderDemoActions.two) ...[
        '    Button(',
        '      variant: CoreButtonVariant.secondary,',
        '      onPressed: cancel,',
        "      child: Text('$pageHeaderDemoSecondary'),",
        '    ),',
      ],
      "    Button(onPressed: save, child: Text('$pageHeaderDemoPrimary')),",
      '  ],',
    ],
    ')',
  ].join('\n');
}

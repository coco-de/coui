/// Basic 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `basic_web.dart` · `basic_flutter.dart` 가 그린다.
library;

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/basic.md`.
const String slug = 'basic';

/// 미리보기의 제목.
const String basicDemoTitle = '사용자 프로필';

/// 미리보기의 부제.
const String basicDemoSubtitle = '계정 설정을 관리해요';

/// 미리보기의 본문.
const String basicDemoContent = 'alice@example.com 계정으로 로그인했어요';

/// 끝 영역에 보이는 값.
const String basicDemoValue = '3개';

/// 끝 영역에 넣는 버튼 글자.
const String basicDemoAction = '편집';

/// 장면의 폭(logical px).
const double basicDemoWidth = 360;

/// 세로 위치를 견주는 장면에서 앞 슬롯에 놓는 면의 한 변(logical px).
const double basicDemoLeadingSide = 40;

/// 끝 영역의 모양.
enum BasicDemoEnd {
  /// 기본 chevron.
  chevron,

  /// 값과 기본 chevron.
  value,

  /// 직접 넣은 버튼.
  button,

  /// 비움.
  none,
}

/// 속성에서 끝 영역을 읽는다.
BasicDemoEnd basicDemoEnd(Map<String, String> props) =>
    previewEnum(BasicDemoEnd.values, props['end'], BasicDemoEnd.chevron);

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'end': 'chevron', 'leading': 'true', 'subtitle': 'true'},
  controls: [
    DocsPlaygroundChoice(label: '끝 영역', prop: 'end', options: ['chevron', 'value', 'button', 'none'], segmented: true),
    DocsPlaygroundFlag(label: 'leading', on: {'leading': 'true'}),
    DocsPlaygroundFlag(label: 'subtitle', on: {'subtitle': 'true'}),
    DocsPlaygroundFlag(label: 'content', on: {'content': 'true'}),
  ],
  code: _basicCode,
);

/// 크기 표. Basic 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _basicCode(Map<String, String> props, String? label) {
  final end = basicDemoEnd(props);

  return [
    'Basic(',
    if (previewFlag(props, 'leading')) '  leading: Icon(LucideIcons.user),',
    "  title: Text('${label ?? basicDemoTitle}'),",
    if (previewFlag(props, 'subtitle')) "  subtitle: Text('$basicDemoSubtitle'),",
    if (previewFlag(props, 'content')) "  content: Text('$basicDemoContent'),",
    if (end == BasicDemoEnd.value) "  trailingText: Text('$basicDemoValue'),",
    if (end == BasicDemoEnd.button) ...[
      '  trailing: Button(',
      '    variant: CoreButtonVariant.secondary,',
      '    size: CoreComponentSize.sm,',
      '    onPressed: edit,',
      "    child: Text('$basicDemoAction'),",
      '  ),',
    ],
    if (end == BasicDemoEnd.none) '  showTrailingIcon: false,',
    ')',
  ].join('\n');
}

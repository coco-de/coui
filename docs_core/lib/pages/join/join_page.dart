/// Join 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `join_web.dart` · `join_flutter.dart` 가 그린다.
library;

import 'package:coui_core/coui_core.dart' show CoreRadius;

import '../../shared/playground_spec.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/join.md`.
const String slug = 'join';

/// 미리보기의 버튼 글자.
const List<String> joinDemoLabels = ['이전', '오늘', '다음'];

/// 코드에 적는 버튼의 동작 이름.
const List<String> _joinDemoActions = ['previous', 'today', 'next'];

/// 입력과 버튼을 붙인 장면에서 입력의 폭(logical px).
const double joinDemoFieldWidth = 200;

/// 입력과 버튼을 붙인 장면의 안내 글.
const String joinDemoPlaceholder = '이메일 주소';

/// 속성에서 방향을 읽는다.
bool joinDemoVertical(Map<String, String> props) => props['direction'] == 'vertical';

/// 속성에서 바깥 모서리 반경을 읽는다. 모르는 값이면 기본값이다.
double joinDemoRadius(Map<String, String> props) => switch (props['radius']) {
  '0' => CoreRadius.radius0,
  '9999' => CoreRadius.radius9999,
  _ => CoreRadius.radius10,
};

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'direction': 'horizontal', 'radius': '10'},
  controls: [
    DocsPlaygroundChoice(label: '방향', prop: 'direction', options: ['horizontal', 'vertical'], segmented: true),
    DocsPlaygroundChoice(label: '모서리 반경', prop: 'radius', options: ['0', '10', '9999'], segmented: true),
  ],
  code: _joinCode,
);

/// 크기 표. Join 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _joinCode(Map<String, String> props, String? label) {
  final radius = joinDemoRadius(props);
  final chain = radius == CoreRadius.radius10 ? '' : '.radius${radius.toInt()}';

  return [
    'Join(',
    if (joinDemoVertical(props)) '  vertical: true,',
    '  children: [',
    for (final (index, text) in joinDemoLabels.indexed) ...[
      '    Button(',
      '      variant: CoreButtonVariant.outline,',
      '      onPressed: ${_joinDemoActions[index]},',
      "      child: Text('$text'),",
      '    ),',
    ],
    '  ],',
    ')$chain',
  ].join('\n');
}

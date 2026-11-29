/// OverflowMarquee 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `overflow_marquee_web.dart` · `overflow_marquee_flutter.dart` 가 그린다.
library;

import 'package:coui_core/coui_core.dart' show CoreAxis;

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/overflow-marquee.md`.
const String slug = 'overflow-marquee';

/// 폭을 넘는 긴 글.
const String overflowMarqueeDemoText = '상자 폭을 넘는 긴 제목은 옆으로 흘러가며 끝까지 보여요.';

/// 폭 안에 들어오는 짧은 글.
const String overflowMarqueeDemoShort = '짧은 제목';

/// 위아래로 흐르는 장면의 줄.
const List<String> overflowMarqueeDemoLines = [
  '새 버전이 나왔어요.',
  '점검은 새벽 두 시에 합니다.',
  '알림 설정이 바뀌었어요.',
  '이번 주 보고서가 준비됐어요.',
  '저장 공간이 거의 찼어요.',
];

/// 장면의 폭(logical px).
const double overflowMarqueeDemoWidth = 240;

/// 위아래로 흐르는 장면의 높이(logical px).
const double overflowMarqueeDemoHeight = 64;

/// 속성에서 방향을 읽는다.
CoreAxis overflowMarqueeDemoDirection(Map<String, String> props) =>
    previewEnum(CoreAxis.values, props['direction'], CoreAxis.horizontal);

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'direction': 'horizontal'},
  controls: [
    DocsPlaygroundChoice(label: 'direction', prop: 'direction', options: ['horizontal', 'vertical'], segmented: true),
    DocsPlaygroundFlag(label: '포인터를 올리면 멈추기 (pauseOnHover)', on: {'pauseOnHover': 'true'}),
  ],
  code: _overflowMarqueeCode,
);

/// 크기 표. OverflowMarquee 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _overflowMarqueeCode(Map<String, String> props, String? label) {
  final vertical = overflowMarqueeDemoDirection(props) == CoreAxis.vertical;

  return [
    'OverflowMarquee(',
    if (vertical) '  direction: CoreAxis.vertical,',
    if (previewFlag(props, 'pauseOnHover')) '  pauseOnHover: true,',
    if (vertical) ...[
      "  // Jaspr Web에서는 이 줄도 넣습니다: css: Styles(raw: {'height': '100%'}),",
      '  child: noticeLines, // 직접 만든 여러 줄 내용. 부모 높이보다 길어야 움직입니다.',
    ] else
      "  child: Text('${label ?? overflowMarqueeDemoText}'),",
    ')',
  ].join('\n');
}

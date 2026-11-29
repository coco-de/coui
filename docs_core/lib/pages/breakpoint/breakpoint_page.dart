/// Breakpoint 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `breakpoint_web.dart` · `breakpoint_flutter.dart` 가 그린다.
///
/// 접근자는 실제 화면 폭을 읽으므로, 플레이그라운드는 같은 판정 함수
/// (`CoreBreakpoint.forWidth` · `toTier`)에 고른 폭을 넣어 결과를 보인다.
library;

import 'package:coui_core/coui_core.dart'
    show CoreBreakpoint, CoreBreakpointContract, CoreBreakpointTier, CoreBreakpointToTier;

import '../../shared/playground_spec.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/breakpoint.md`.
const String slug = 'breakpoint';

/// 장면의 폭(logical px).
const double breakpointDemoWidth = 320;

/// 태블릿 경계를 `sm` 으로 낮춘 경계.
const Map<CoreBreakpointTier, CoreBreakpoint> breakpointDemoSmTablet = {CoreBreakpointTier.tablet: CoreBreakpoint.sm};

/// 속성에서 화면 폭을 읽는다.
double breakpointDemoScreen(Map<String, String> props) => double.tryParse(props['width'] ?? '') ?? 700;

/// 속성에서 태블릿 경계를 낮췄는지 읽는다.
bool breakpointDemoLowersTablet(Map<String, String> props) => props['tablet'] == 'sm';

/// 고른 폭과 경계의 판정.
({CoreBreakpoint breakpoint, CoreBreakpointTier tier}) breakpointDemoResult(Map<String, String> props) {
  final breakpoint = CoreBreakpoint.forWidth(breakpointDemoScreen(props));
  final tier = breakpoint.toTier(
    boundaries: breakpointDemoLowersTablet(props) ? breakpointDemoSmTablet : CoreBreakpointContract.defaultBoundaries,
  );

  return (breakpoint: breakpoint, tier: tier);
}

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'width': '700', 'tablet': 'md'},
  controls: [
    DocsPlaygroundChoice(label: '화면 폭', prop: 'width', options: ['375', '700', '900', '1280'], segmented: true),
    DocsPlaygroundChoice(label: '태블릿 경계', prop: 'tablet', options: ['md', 'sm'], segmented: true),
  ],
  code: _breakpointCode,
);

/// 크기 표. Breakpoint 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _breakpointCode(Map<String, String> props, String? label) {
  final width = breakpointDemoScreen(props).toInt();
  final result = breakpointDemoResult(props);

  return [
    '// 앱에서는 context 로 지금 화면의 값을 읽습니다.',
    'final current = context.breakpointTier;',
    '',
    '// 폭 $width 의 판정',
    'final breakpoint = CoreBreakpoint.forWidth($width); // ${result.breakpoint.name}',
    if (breakpointDemoLowersTablet(props)) ...[
      'final tier = breakpoint.toTier(',
      '  boundaries: {CoreBreakpointTier.tablet: CoreBreakpoint.sm},',
      '); // ${result.tier.name}',
    ] else
      'final tier = breakpoint.toTier(); // ${result.tier.name}',
  ].join('\n');
}

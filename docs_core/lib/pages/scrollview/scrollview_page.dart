/// ScrollViewInterceptor 페이지 — 플레이그라운드와 미리보기가 같이 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `scrollview_web.dart` · `scrollview_flutter.dart` 가 그린다. 이
/// 폴더는 `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// ScrollViewInterceptor 는 그리는 모양이 없어, 미리보기는 스크롤 상자 아래에
/// 지금 속성을 글자로 적는다. 속성은 셋이다 — `enabled` 와
/// `scrollViewInterceptorStyle` 의 두 필드(`dragSpeed` · `maxScrollSpeed`).
///
/// 감싸는 자리가 두 플랫폼에서 달라(Flutter 는 `ScrollArea` 바깥, Web 은
/// 안쪽) `webCode` 를 따로 둔다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/scrollview.md`.
const String slug = 'scrollview';

/// 목록의 줄 수.
const int demoRowCount = 20;

/// 스크롤 상자의 폭(logical px).
const double demoViewportWidth = 240;

/// 스크롤 상자의 `maxHeight`. 아래 두 줄의 글자까지 Flutter 무대에 들어간다.
const double demoViewportHeight = CoreSpace.space128;

/// 고를 수 있는 `dragSpeed`. 첫 값이 기본값이다.
const List<double> demoDragSpeeds = [CoreScrollViewInterceptorStyle.defaultDragSpeed, 0.05];

/// 고를 수 있는 `maxScrollSpeed`. 첫 값이 기본값이다.
const List<double> demoMaxScrollSpeeds = [CoreScrollViewInterceptorStyle.defaultMaxScrollSpeed, 24];

/// 목록의 [index] 번째 글자.
String demoRowLabel(int index) => '스크롤 항목 $index';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'dragSpeed': '0.02', 'maxScrollSpeed': '10'},
  controls: [
    DocsPlaygroundChoice(label: 'dragSpeed', prop: 'dragSpeed', options: ['0.02', '0.05'], segmented: true),
    DocsPlaygroundChoice(label: 'maxScrollSpeed', prop: 'maxScrollSpeed', options: ['10', '24'], segmented: true),
    DocsPlaygroundFlag(label: 'enabled 끄기', on: {'enabled': 'false'}),
  ],
  code: _flutterCode,
  webCode: _webCode,
);

/// 크기 표. ScrollViewInterceptor 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

/// 속성의 `enabled` — 없으면 위젯의 기본값(`true`).
bool demoEnabledOf(Map<String, String> props) => previewFlag(props, 'enabled', fallback: true);

/// 속성의 `dragSpeed` — 고를 수 있는 값이 아니면 기본값.
double demoDragSpeedOf(Map<String, String> props) => _choiceOf(props['dragSpeed'], demoDragSpeeds);

/// 속성의 `maxScrollSpeed` — 고를 수 있는 값이 아니면 기본값.
double demoMaxScrollSpeedOf(Map<String, String> props) => _choiceOf(props['maxScrollSpeed'], demoMaxScrollSpeeds);

/// 미리보기가 넘기는 스타일 — 기본값과 다른 필드만 담고, 둘 다 기본값이면 `null`.
CoreScrollViewInterceptorStyle? demoStyleOf(Map<String, String> props) {
  final dragSpeed = demoDragSpeedOf(props);
  final maxScrollSpeed = demoMaxScrollSpeedOf(props);
  final changesDrag = dragSpeed != CoreScrollViewInterceptorStyle.defaultDragSpeed;
  final changesMax = maxScrollSpeed != CoreScrollViewInterceptorStyle.defaultMaxScrollSpeed;
  if (!changesDrag && !changesMax) return null;
  return CoreScrollViewInterceptorStyle(
    dragSpeed: changesDrag ? dragSpeed : null,
    maxScrollSpeed: changesMax ? maxScrollSpeed : null,
  );
}

/// 상자 아래 첫 줄.
String demoEnabledCaption(Map<String, String> props) => 'enabled: ${demoEnabledOf(props)}';

/// 상자 아래 둘째 줄.
String demoTuningCaption(Map<String, String> props) =>
    'dragSpeed ${_number(demoDragSpeedOf(props))} · maxScrollSpeed ${_number(demoMaxScrollSpeedOf(props))}';

double _choiceOf(String? raw, List<double> choices) {
  final value = double.tryParse(raw ?? '');
  return value != null && choices.contains(value) ? value : choices.first;
}

/// 서버와 브라우저에서 같게 적는 수 — 정수 값에는 소수점을 붙이지 않는다.
String _number(double value) => value == value.truncateToDouble() ? '${value.toInt()}' : '$value';

// ─── 플레이그라운드 코드 ─────────────────────────────────────

const String _codeComment = '// 앱 전체의 자동 스크롤을 끈 앱에서 이 영역에만 덧붙입니다.';

/// 기본값과 다른 `ScrollViewInterceptor` 파라미터 줄 — 두 플랫폼이 같은 이름을 쓴다.
List<String> _interceptorLines(Map<String, String> props) {
  final style = demoStyleOf(props);
  return [
    if (!demoEnabledOf(props)) 'enabled: false,',
    if (style != null) ...[
      'scrollViewInterceptorStyle: const CoreScrollViewInterceptorStyle(',
      if (style.dragSpeed case final value?) '  dragSpeed: ${_number(value)},',
      if (style.maxScrollSpeed case final value?) '  maxScrollSpeed: ${_number(value)},',
      '),',
    ],
  ];
}

String _flutterCode(Map<String, String> props, String? label) {
  return [
    _codeComment,
    'SizedBox(',
    '  width: ${demoViewportWidth.toInt()},',
    '  child: ScrollViewInterceptor(',
    for (final line in _interceptorLines(props)) '    $line',
    '    child: ScrollArea(',
    '      scrollAreaStyle: const CoreScrollAreaStyle(maxHeight: ${demoViewportHeight.toInt()}),',
    '      child: Padding(',
    '        padding: const EdgeInsets.all(CoreSpace.space12),',
    '        child: Column(',
    '          crossAxisAlignment: CrossAxisAlignment.start,',
    '          spacing: CoreSpace.space8,',
    '          children: [',
    '            for (var i = 1; i <= $demoRowCount; i += 1)',
    r"              Text('스크롤 항목 $i').bodyMedium,",
    '          ],',
    '        ),',
    '      ),',
    '    ),',
    '  ),',
    ')',
  ].join('\n');
}

String _webCode(Map<String, String> props, String? label) {
  return [
    _codeComment,
    'div(',
    '  styles: Styles(',
    "    raw: {'width': '${demoViewportWidth.toInt()}px', 'max-width': '100%'},",
    '  ),',
    '  [',
    '    ScrollArea(',
    '      scrollAreaStyle: const CoreScrollAreaStyle(maxHeight: ${demoViewportHeight.toInt()}),',
    '      // Web은 스크롤 상자 안에 둡니다.',
    '      child: ScrollViewInterceptor(',
    for (final line in _interceptorLines(props)) '        $line',
    '        child: div(',
    "          styles: Styles(raw: {'padding': spaceCss(CoreSpace.space12)}),",
    r"          classes: 'flex flex-col gap-${CoreSpace.scale.space8}',",
    '          [',
    '            for (var i = 1; i <= $demoRowCount; i += 1)',
    r"              Text('스크롤 항목 $i').bodyMedium,",
    '          ],',
    '        ),',
    '      ),',
    '    ),',
    '  ],',
    ')',
  ].join('\n');
}

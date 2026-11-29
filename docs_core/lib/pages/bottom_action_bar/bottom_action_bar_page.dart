/// BottomActionBar 페이지 — 플레이그라운드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `bottom_action_bar_web.dart` · `bottom_action_bar_flutter.dart` 가 그린다.
library;

import 'package:coui_core/coui_core.dart' show CoreBottomActionBarLayout;

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/bottom-action-bar.md`.
const String slug = 'bottom-action-bar';

/// 미리보기의 안내.
const String bottomActionBarDemoNote = '계속하면 이용약관에 동의한 것으로 봐요';

/// 흐름을 끝내는 행동.
const String bottomActionBarDemoPrimary = '등록하기';

/// 보조 행동.
const String bottomActionBarDemoSecondary = '나중에';

/// 요약 배치의 주 행동.
const String bottomActionBarDemoPay = '결제하기';

/// 요약의 이름.
const String bottomActionBarDemoSummaryLabel = '총 금액';

/// 요약의 값.
const String bottomActionBarDemoSummaryValue = '64,000원';

/// 아이콘 보조 행동의 이름.
const String bottomActionBarDemoIconName = '찜하기';

/// 장면의 폭(logical px).
const double bottomActionBarDemoWidth = 360;

/// 속성에서 배치를 읽는다.
CoreBottomActionBarLayout bottomActionBarDemoLayout(Map<String, String> props) =>
    previewEnum(CoreBottomActionBarLayout.values, props['layout'], CoreBottomActionBarLayout.defaultLayout);

/// 요약을 그리는 배치인가. 이 배치들은 보조 행동을 그리지 않는다.
bool bottomActionBarHasSummary(CoreBottomActionBarLayout layout) =>
    layout == CoreBottomActionBarLayout.summary || layout == CoreBottomActionBarLayout.summaryCompact;

/// 플레이그라운드.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'layout': 'vertical', 'description': 'true', 'secondary': 'true', 'divider': 'true'},
  controls: [
    DocsPlaygroundChoice(
      label: '배치 (layout)',
      prop: 'layout',
      options: ['vertical', 'horizontal', 'weighted', 'icon', 'summary', 'summaryCompact'],
    ),
    DocsPlaygroundFlag(label: '안내 (description)', on: {'description': 'true'}),
    DocsPlaygroundFlag(label: '보조 행동 (secondaryAction)', on: {'secondary': 'true'}),
    DocsPlaygroundFlag(label: '위쪽 선 (showDivider)', on: {'divider': 'true'}),
  ],
  code: _bottomActionBarCode,
);

/// 크기 표. BottomActionBar 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _bottomActionBarCode(Map<String, String> props, String? label) {
  final layout = bottomActionBarDemoLayout(props);
  final summary = bottomActionBarHasSummary(layout);
  final primarySize = layout == CoreBottomActionBarLayout.summaryCompact ? 'lg' : 'xl';
  final primaryLabel = label ?? (summary ? bottomActionBarDemoPay : bottomActionBarDemoPrimary);
  return [
    'BottomActionBar(',
    if (layout != CoreBottomActionBarLayout.defaultLayout) '  layout: CoreBottomActionBarLayout.${layout.name},',
    if (!previewFlag(props, 'divider')) '  showDivider: false,',
    if (previewFlag(props, 'description')) "  description: Text('$bottomActionBarDemoNote'),",
    if (summary) ...[
      "  summaryLabel: Text('$bottomActionBarDemoSummaryLabel'),",
      "  summaryValue: Text('$bottomActionBarDemoSummaryValue'),",
    ],
    '  primaryAction: Button(',
    '    size: CoreComponentSize.$primarySize,',
    '    onPressed: submit,',
    "    child: Text('$primaryLabel'),",
    '  ),',
    if (!summary && previewFlag(props, 'secondary')) ..._secondaryCode(layout),
    ')',
  ].join('\n');
}

List<String> _secondaryCode(CoreBottomActionBarLayout layout) => switch (layout) {
  CoreBottomActionBarLayout.icon => [
    '  // 아이콘만 있는 버튼에는 이름을 붙여야 합니다.',
    "  // Flutter: Semantics(label: '$bottomActionBarDemoIconName', child: Button(...))",
    "  // Web: Button(attributes: {'aria-label': '$bottomActionBarDemoIconName'}, ...)",
    '  secondaryAction: Button(',
    '    variant: CoreButtonVariant.secondary,',
    '    shape: CoreButtonShape.square,',
    '    size: CoreComponentSize.xl,',
    '    onPressed: like,',
    '    child: Icon(LucideIcons.heart),',
    '  ),',
  ],
  _ => [
    '  secondaryAction: Button(',
    '    variant: CoreButtonVariant.${_secondaryVariant(layout)},',
    '    size: CoreComponentSize.${layout == CoreBottomActionBarLayout.vertical ? 'lg' : 'xl'},',
    '    onPressed: later,',
    "    child: Text('$bottomActionBarDemoSecondary'),",
    '  ),',
  ],
};

String _secondaryVariant(CoreBottomActionBarLayout layout) =>
    layout == CoreBottomActionBarLayout.vertical ? 'ghost' : 'secondary';

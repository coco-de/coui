/// SwipeActions 페이지 — 플레이그라운드와 미리보기가 같이 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `swipe_actions_web.dart` · `swipe_actions_flutter.dart` 가 그린다. 이
/// 폴더는 `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// 플레이그라운드는 두 행을 보인다. 속성은 생성자의 이름을 그대로 쓴다 —
/// `showLabels` · `allowsFullSwipe` · `enabled`. `leadingActions` 를 켜면 시작
/// 쪽 액션을 더하고, `scope` 는 위젯의 속성이 아니라 두 행을 `SwipeActionScope`
/// 로 감싸는 미리보기의 손잡이다.
///
/// 닫힌 행은 속성이 달라도 같은 모습이라, 행의 안내 글과 아래 한 줄이 지금
/// 설정을 말한다. 두 줄의 글자는 이 파일 한 곳에서 정한다.
///
/// 두 행을 쌓는 부모가 Flutter 는 `Column`, Web 은 flex `div` 라 `webCode` 를
/// 따로 둔다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/swipe-actions.md`.
const String slug = 'swipe-actions';

/// 미리보기의 액션 하나 — 두 플랫폼이 같은 값으로 `CoreSwipeAction` 을 만든다.
/// `iconCode` · `handler` 는 코드 상자에 적는 아이콘 이름과 함수 이름이다.
typedef DemoSwipeAction = ({
  String label,
  IconName icon,
  CoreSwipeActionVariant variant,
  String iconCode,
  String handler,
});

/// 고정.
const DemoSwipeAction demoPin = (
  label: '고정',
  icon: LucideIcons.pin,
  variant: CoreSwipeActionVariant.defaultVariant,
  iconCode: 'pin',
  handler: 'pinMail',
);

/// 읽음 — 구조 그림에만 쓴다.
const DemoSwipeAction demoRead = (
  label: '읽음',
  icon: LucideIcons.mailOpen,
  variant: CoreSwipeActionVariant.defaultVariant,
  iconCode: 'mailOpen',
  handler: 'readMail',
);

/// 보관.
const DemoSwipeAction demoArchive = (
  label: '보관',
  icon: LucideIcons.archive,
  variant: CoreSwipeActionVariant.defaultVariant,
  iconCode: 'archive',
  handler: 'archiveMail',
);

/// 삭제.
const DemoSwipeAction demoDelete = (
  label: '삭제',
  icon: LucideIcons.trash2,
  variant: CoreSwipeActionVariant.destructive,
  iconCode: 'trash2',
  handler: 'deleteMail',
);

/// 시작 쪽 액션 — 첫 항목이 가장 바깥이다.
const List<DemoSwipeAction> demoLeading = [demoPin];

/// 끝 쪽 액션 — 첫 항목이 가장 바깥이다.
const List<DemoSwipeAction> demoTrailing = [demoArchive, demoDelete];

/// 구조 그림의 시작 쪽 액션.
const List<DemoSwipeAction> demoAnatomyLeading = [demoPin, demoRead];

/// 첫 행의 제목.
const String demoFirstTitle = '주간 보고서';

/// 둘째 행의 제목.
const String demoSecondTitle = '디자인 리뷰 초대';

/// 그림 속 행의 부제 — 끝 쪽이 열려 앞부분이 가려져도 글자가 남는 길이다.
const String demoPictureSubtitle = '이번 주 진행 상황을 정리했어요';

/// 구조 그림 속 행의 부제 — 시작 쪽이 열려 행이 밀려도 끝까지 보이는 길이다.
/// 긴 부제가 밀려 잘리면 그림이 잘못 그려진 것으로 읽힌다.
const String demoAnatomySubtitle = '진행 상황 정리';

/// 미리보기 행의 폭(logical px).
const double demoRowWidth = CoreLayout.layout320;

/// 행 본문의 안쪽 여백 — 행을 발판의 칸(버튼 + 라벨)보다 높게 만든다.
const double demoRowPadding = CoreSpace.space16;

/// 열린 행 그림의 높이(logical px).
const double demoPictureHeight = CoreSpace.space80;

/// 구조 그림의 높이(logical px) — 번호가 겹치지 않게 행보다 높게 둔다.
const double demoAnatomyHeight = CoreSpace.space112;

/// 속성의 `leadingActions` — 켜면 시작 쪽 액션을 더한다.
bool demoShowsLeading(Map<String, String> props) => previewFlag(props, 'leadingActions');

/// 속성의 `showLabels` — 없으면 계약의 기본값.
bool demoShowLabels(Map<String, String> props) =>
    previewFlag(props, 'showLabels', fallback: CoreSwipeActionsContract.defaultShowLabels);

/// 속성의 `allowsFullSwipe` — 없으면 계약의 기본값.
bool demoAllowsFullSwipe(Map<String, String> props) =>
    previewFlag(props, 'allowsFullSwipe', fallback: CoreSwipeActionsContract.defaultAllowsFullSwipe);

/// 속성의 `enabled` — `false` 일 때만 끈다.
bool demoEnabled(Map<String, String> props) => previewFlag(props, 'enabled', fallback: true);

/// 속성의 `scope` — 켜면 두 행을 `SwipeActionScope` 로 감싼다.
bool demoScoped(Map<String, String> props) => previewFlag(props, 'scope');

/// 첫 행의 안내 — 어느 쪽으로 밀 수 있는지.
String demoDirectionHint(Map<String, String> props) {
  if (!demoEnabled(props)) return '밀 수 없는 행';
  return demoShowsLeading(props) ? '양쪽으로 밀어 보세요' : '왼쪽으로 밀어 보세요';
}

/// 둘째 행의 안내 — 다른 행과 함께 열리는지.
String demoScopeHint(Map<String, String> props) {
  if (!demoEnabled(props)) return '밀 수 없는 행';
  return demoScoped(props) ? '다른 행을 밀면 닫혀요' : '다른 행과 따로 열려요';
}

/// 두 행 아래의 한 줄 — 길게 밀 때의 동작과 라벨 표시.
String demoCaption(Map<String, String> props) {
  if (!demoEnabled(props)) return '비활성 — 밀리지 않아요';
  final pull = demoAllowsFullSwipe(props) ? '길게 밀면 첫 액션이 실행돼요' : '길게 밀어도 열리기만 해요';
  return demoShowLabels(props) ? pull : '$pull · 아이콘만';
}

/// 액션을 실행한 뒤의 한 줄.
String demoRanCaption(String title, String action) => '$title — $action 실행';

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'scope': 'true'},
  controls: [
    DocsPlaygroundFlag(label: 'leadingActions', on: {'leadingActions': 'true'}),
    DocsPlaygroundFlag(label: '라벨 숨기기', on: {'showLabels': 'false'}),
    DocsPlaygroundFlag(label: '전체 스와이프 끄기', on: {'allowsFullSwipe': 'false'}),
    DocsPlaygroundFlag(label: '비활성', on: {'enabled': 'false'}),
    DocsPlaygroundFlag(label: 'SwipeActionScope', on: {'scope': 'true'}),
  ],
  code: _flutterCode,
  webCode: _webCode,
);

/// 크기 표. SwipeActions 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _flutterCode(Map<String, String> props, String? label) => _scoped(props, [
  'Column(',
  '  mainAxisSize: MainAxisSize.min,',
  '  crossAxisAlignment: CrossAxisAlignment.stretch,',
  '  children: [',
  '    for (final mail in mails)',
  for (final line in _rowLines(props)) '      $line',
  '  ],',
  ')',
]);

String _webCode(Map<String, String> props, String? label) => _scoped(props, [
  'div(',
  "  classes: 'flex flex-col',",
  '  [',
  '    for (final mail in mails)',
  for (final line in _rowLines(props)) '      $line',
  '  ],',
  ')',
]);

/// 목록 코드 [list] 를, `scope` 가 켜져 있으면 `SwipeActionScope` 로 감싼다.
String _scoped(Map<String, String> props, List<String> list) {
  if (!demoScoped(props)) return list.join('\n');
  return [
    'SwipeActionScope(',
    '  child: ${list.first}',
    for (final line in list.sublist(1, list.length - 1)) '  $line',
    '  ${list.last},',
    ')',
  ].join('\n');
}

/// 두 플랫폼이 같이 쓰는 한 행의 코드.
List<String> _rowLines(Map<String, String> props) => [
  'SwipeActions(',
  if (demoShowsLeading(props)) ...[
    '  leadingActions: [',
    for (final action in demoLeading) ..._actionLines(action),
    '  ],',
  ],
  '  trailingActions: [',
  for (final action in demoTrailing) ..._actionLines(action),
  '  ],',
  if (!demoAllowsFullSwipe(props)) '  allowsFullSwipe: false,',
  if (!demoShowLabels(props)) '  showLabels: false,',
  if (!demoEnabled(props)) '  enabled: false,',
  '  child: Basic(',
  '    leading: const Icon(LucideIcons.mail),',
  '    title: Text(mail.title),',
  '    subtitle: Text(mail.preview),',
  '    showTrailingIcon: false,',
  '    basicStyle: const CoreBasicStyle(',
  '      padding: CoreEdgeInsets.all(CoreSpace.space${demoRowPadding.toInt()}),',
  '    ),',
  '  ),',
  '),',
];

List<String> _actionLines(DemoSwipeAction action) => [
  '    CoreSwipeAction(',
  "      label: '${action.label}',",
  '      icon: const Icon(LucideIcons.${action.iconCode}),',
  if (action.variant != CoreSwipeActionVariant.defaultSwipeActionVariant)
    '      variant: CoreSwipeActionVariant.${action.variant.name},',
  '      onPressed: () => ${action.handler}(mail),',
  '    ),',
];

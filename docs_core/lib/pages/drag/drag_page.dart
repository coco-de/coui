/// Drag 페이지 — 플레이그라운드와 미리보기가 같이 쓰는 값. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `drag_web.dart` · `drag_flutter.dart` 가 그린다. 이 폴더는
/// `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// `layout` 과 `follow` 는 미리보기의 구성을 고르는 속성이다. `handle` 은
/// `DragHandle` 을 두고, `delay` 는 `activationConstraint` 를, `enabled` 는
/// `DragItem.enabled` 를 바꾼다. 해석 · 글자 · 카드 스타일 · 보드 계산을 이
/// 파일 한 곳에 두어 두 플랫폼의 미리보기와 코드가 같은 값을 쓴다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/drag.md`.
const String slug = 'drag';

/// 속성 `layout` 의 값 — 미리보기의 구성.
enum DragPreviewLayout {
  /// 항목 하나와 영역 하나.
  zone,

  /// 컬럼 둘 사이에서 카드를 옮기는 보드.
  board,

  /// 내용을 잘라 내는 상자 안의 항목.
  clip,
}

/// 속성 `follow` 의 값 — 끌리는 모습.
enum DragPreviewFollow {
  /// 아무것도 옮기지 않는다.
  none,

  /// `transformOf` 로 항목 자체를 옮긴다.
  transform,

  /// `DragOverlay` 로 사본을 띄운다.
  overlay,
}

/// 항목 하나짜리 구성의 끌 수 있는 항목.
const CoreDragId kDragCardId = CoreDragId('card');

/// 항목 하나짜리 구성의 영역.
const CoreDragId kDragZoneId = CoreDragId('zone');

/// 보드의 첫 컬럼.
const CoreDragId kDragTodoId = CoreDragId('todo');

/// 보드의 둘째 컬럼.
const CoreDragId kDragDoingId = CoreDragId('doing');

/// 영역의 처음 글자.
const String kDragZoneTitle = '여기에 놓으세요';

/// 영역 위에 놓은 뒤의 글자.
const String kDragZoneDroppedTitle = '놓았어요';

/// 항목의 글자.
const String kDragCardTitle = '끌어 보세요';

/// `delay` 를 켠 항목의 글자.
const String kDragCardDelayTitle = '길게 눌러 끌기';

/// 비활성 항목의 글자.
const String kDragCardDisabledTitle = '비활성 항목';

/// 자르는 상자 안 항목의 글자.
const String kDragCardClipTitle = '상자 밖으로 끌기';

/// 항목 하나짜리 구성에서 `DragItem` 의 `label`.
const String kDragItemLabel = '예제 항목';

/// `DragItem` 의 `hint`.
const String kDragItemHint = 'Space 로 집고 화살표 키로 옮겨요. Space 로 놓고 Esc 로 취소해요.';

/// 구조 그림의 항목 글자.
const String kDragAnatomyCardTitle = '명세 작성';

/// 구조 그림에 그려 둔 사본의 글자.
const String kDragAnatomyCopyTitle = 'DragOverlay 사본 그림';

/// 상태 그림의 이름 — 기본 영역.
const String kDragStateIdleCaption = '영역 · 기본';

/// 상태 그림의 이름 — 끌기가 위에 있는 영역.
const String kDragStateOverCaption = '영역 · 끌기가 위에 있음 (isOver)';

/// 상태 그림의 이름 — 비활성 항목.
const String kDragStateDisabledCaption = '항목 · 비활성 (enabled: false)';

/// 사본 그림의 이름 — 자르는 상자.
const String kDragClipCaption = '내용을 잘라 내는 상자';

/// 사본 그림의 이름 — 상자 밖의 사본.
const String kDragCopyCaption = 'DragOverlay 사본은 상자 밖에도 보입니다';

/// 항목 하나짜리 구성 · 상태 · 구조 그림의 폭(logical px).
const double kDragStageWidth = 240;

/// 보드의 폭(logical px).
const double kDragBoardWidth = 288;

/// `drag/board` 장면의 속성.
const Map<String, String> kDragBoardSceneProps = {'layout': 'board', 'follow': 'overlay'};

/// `delay` 를 켠 항목의 시작 조건.
const CoreDragActivationConstraint kDragDelayConstraint = CoreDragActivationConstraint(
  delay: Duration(milliseconds: 200),
);

/// 항목 카드. 컴포넌트는 겉모습을 그리지 않으므로 예제의 카드가 정한다.
const CoreCardStyle kDragItemCardStyle = CoreCardStyle(
  padding: CoreEdgeInsets.all(CoreSpace.space8),
  sizing: CoreCardSizing.expand,
);

/// 비활성 항목 카드.
const CoreCardStyle kDragItemDisabledCardStyle = CoreCardStyle(
  padding: CoreEdgeInsets.all(CoreSpace.space8),
  sizing: CoreCardSizing.expand,
  backgroundColor: CoreColor.token(CoreColors.surfaceContainer),
);

/// 영역 카드.
const CoreCardStyle kDragZoneCardStyle = CoreCardStyle(
  padding: CoreEdgeInsets.all(CoreSpace.space16),
  sizing: CoreCardSizing.expand,
  backgroundColor: CoreColor.token(CoreColors.surfaceContainerLow),
);

/// 끌기가 위에 있는 영역 카드.
const CoreCardStyle kDragZoneOverCardStyle = CoreCardStyle(
  padding: CoreEdgeInsets.all(CoreSpace.space16),
  sizing: CoreCardSizing.expand,
  backgroundColor: CoreColor.token(CoreColors.primaryContainer),
);

/// 보드의 컬럼 카드.
const CoreCardStyle kDragColumnCardStyle = CoreCardStyle(
  padding: CoreEdgeInsets.all(CoreSpace.space8),
  sizing: CoreCardSizing.expand,
  backgroundColor: CoreColor.token(CoreColors.surfaceContainerLow),
);

/// 끌기가 위에 있는 컬럼 카드.
const CoreCardStyle kDragColumnOverCardStyle = CoreCardStyle(
  padding: CoreEdgeInsets.all(CoreSpace.space8),
  sizing: CoreCardSizing.expand,
  backgroundColor: CoreColor.token(CoreColors.primaryContainer),
);

/// 자르는 상자의 둘레 카드.
const CoreCardStyle kDragClipCardStyle = CoreCardStyle(
  padding: CoreEdgeInsets.all(CoreSpace.space8),
  sizing: CoreCardSizing.expand,
);

/// 사본 카드.
const CoreCardStyle kDragCopyCardStyle = CoreCardStyle(
  padding: CoreEdgeInsets.all(CoreSpace.space8),
  sizing: CoreCardSizing.expand,
  backgroundColor: CoreColor.token(CoreColors.primaryContainer),
);

/// 속성의 `layout` — 없거나 모르는 값은 `zone`.
DragPreviewLayout dragPreviewLayoutOf(Map<String, String> props) =>
    previewEnum(DragPreviewLayout.values, props['layout'], DragPreviewLayout.zone);

/// 속성의 `follow` — 없거나 모르는 값은 `transform`.
DragPreviewFollow dragPreviewFollowOf(Map<String, String> props) =>
    previewEnum(DragPreviewFollow.values, props['follow'], DragPreviewFollow.transform);

/// 속성의 `handle` — `DragHandle` 을 두는가.
bool dragPreviewHandleOf(Map<String, String> props) => previewFlag(props, 'handle');

/// 속성의 `delay` — 길게 눌러 집는가.
bool dragPreviewDelayOf(Map<String, String> props) => previewFlag(props, 'delay');

/// 속성의 `enabled` — 항목을 집을 수 있는가.
bool dragPreviewEnabledOf(Map<String, String> props) => previewFlag(props, 'enabled', fallback: true);

/// 속성에 맞는 시작 조건.
CoreDragActivationConstraint dragPreviewConstraintOf(Map<String, String> props) =>
    dragPreviewDelayOf(props) ? kDragDelayConstraint : CoreDragItemContract.defaultActivationConstraint;

/// 항목 하나짜리 구성의 항목 글자.
String dragPreviewCardTitle(Map<String, String> props) {
  if (!dragPreviewEnabledOf(props)) return kDragCardDisabledTitle;
  if (dragPreviewDelayOf(props)) return kDragCardDelayTitle;
  return dragPreviewLayoutOf(props) == DragPreviewLayout.clip ? kDragCardClipTitle : kDragCardTitle;
}

/// 미리보기 아래의 안내 한 줄.
String dragPreviewHint(Map<String, String> props) {
  if (!dragPreviewEnabledOf(props)) return '비활성 항목은 집을 수 없어요';
  final grab = dragPreviewDelayOf(props) ? '길게 눌러 집으면' : '끌면';
  final follow = switch (dragPreviewFollowOf(props)) {
    DragPreviewFollow.none => '항목은 제자리에 있어요',
    DragPreviewFollow.transform => '항목이 따라 움직여요',
    DragPreviewFollow.overlay => '사본이 따라 움직여요',
  };
  return '$grab $follow';
}

/// 보드의 처음 상태 — 컬럼 id → 카드 id.
///
/// `CoreDragId` 는 `==` 를 다시 정의해 상수 맵의 키가 될 수 없어 함수로 둔다.
Map<CoreDragId, List<CoreDragId>> dragPreviewBoard() => {
  kDragTodoId: const [CoreDragId('명세 작성'), CoreDragId('코드 리뷰')],
  kDragDoingId: const [CoreDragId('버그 수정')],
};

/// 컬럼의 제목.
String dragColumnTitle(CoreDragId column) => column == kDragTodoId ? '할 일' : '진행 중';

/// 보드 카드의 `label`.
String dragBoardCardLabel(CoreDragId card) => '${card.value} 카드';

/// [event] 로 놓은 결과를 반영한 새 보드. 바뀌는 것이 없으면 [board] 그대로.
Map<CoreDragId, List<CoreDragId>> dragBoardAfterDrop(
  Map<CoreDragId, List<CoreDragId>> board,
  CoreDragEndEvent event,
  CoreDragRegistry registry,
) {
  final result = CoreSortableAcross.resolve(
    activeId: event.session.activeId,
    containers: board,
    itemRects: registry.itemRects,
    containerRects: registry.dropZoneRects,
    pointer: event.session.pointer,
    transform: event.session.transform,
  );
  if (!result.moves) return board;

  final next = {
    for (final entry in board.entries) entry.key: [...entry.value],
  };
  next[result.fromContainer]!.removeAt(result.fromIndex);
  next[result.toContainer]!.insert(result.toIndex, event.session.activeId);
  return next;
}

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'layout': 'zone', 'follow': 'transform'},
  controls: [
    DocsPlaygroundChoice(label: '구성', prop: 'layout', options: ['zone', 'board', 'clip'], segmented: true),
    DocsPlaygroundChoice(label: '끌리는 모습', prop: 'follow', options: ['none', 'transform', 'overlay']),
    DocsPlaygroundFlag(label: 'DragHandle', on: {'handle': 'true'}),
    DocsPlaygroundFlag(label: '길게 눌러 집기', on: {'delay': 'true'}),
    DocsPlaygroundFlag(label: '비활성', on: {'enabled': 'false'}),
  ],
  code: _dragCode,
  webCode: _dragWebCode,
);

/// 크기 표. Drag 에는 크기 축이 없다.
DocsSizeSpec Function()? get sizeSpec => null;

String _dragCode(Map<String, String> props, String? label) => switch (dragPreviewLayoutOf(props)) {
  DragPreviewLayout.zone => _flutterZoneCode(props),
  DragPreviewLayout.board => _flutterBoardCode(props),
  DragPreviewLayout.clip => _flutterClipCode(props),
};

String _dragWebCode(Map<String, String> props, String? label) => switch (dragPreviewLayoutOf(props)) {
  DragPreviewLayout.zone => _webZoneCode(props),
  DragPreviewLayout.board => _webBoardCode(props),
  DragPreviewLayout.clip => _webClipCode(props),
};

/// 줄마다 [depth] 단계(한 단계는 두 칸)를 들여 쓴다.
List<String> _indent(List<String> lines, [int depth = 1]) => [for (final line in lines) '${'  ' * depth}$line'];

/// 첫 줄 앞에 인자 이름을 붙인다.
List<String> _argument(String name, List<String> lines) => ['$name: ${lines.first}', ...lines.skip(1)];

/// 항목의 겉모습 — Flutter. [title] 은 `Text` 에 넘기는 식이다.
List<String> _flutterFace(Map<String, String> props, String title) => [
  'Card(',
  '  variant: CoreCardVariant.outlined,',
  if (dragPreviewHandleOf(props)) ...[
    '  child: Row(',
    '    mainAxisSize: MainAxisSize.min,',
    '    spacing: CoreSpace.space8,',
    '    children: [',
    '      DragHandle(child: Icon(LucideIcons.gripVertical)),',
    '      Text($title),',
    '    ],',
    '  ),',
  ] else
    '  child: Text($title),',
  '),',
];

/// 항목의 겉모습 — Web. 잡는 면에는 터치 스크롤과 글자 선택을 끄는 값을 둔다.
List<String> _webFace(Map<String, String> props, String title) {
  final enabled = dragPreviewEnabledOf(props);
  const grabStyle = "styles: Styles(raw: {'touch-action': 'none', 'user-select': 'none'}),";
  if (dragPreviewHandleOf(props)) {
    return [
      'Card(',
      '  variant: CoreCardVariant.outlined,',
      '  child: div(',
      '    [',
      '      DragHandle(',
      '        child: span(',
      '          [Icon(LucideIcons.gripVertical)],',
      if (enabled) '          $grabStyle',
      '        ),',
      '      ),',
      '      Text($title),',
      '    ],',
      r"    classes: 'flex items-center gap-${CoreSpace.scale.space8}',",
      '  ),',
      '),',
    ];
  }
  final card = ['Card(', '  variant: CoreCardVariant.outlined,', '  child: Text($title),', '),'];
  if (!enabled) return card;
  return ['div(', '  [', ..._indent(card, 2), '  ],', '  $grabStyle', '),'];
}

/// `transformOf` 를 읽어 [child] 를 옮기는 줄 — Flutter.
List<String> _flutterFollowing(String id, List<String> child) => [
  'Builder(',
  '  builder: (context) {',
  '    final offset = DragScope.maybeOf(context)?.transformOf($id) ?? CoreDragOffset.zero;',
  '    return Transform.translate(',
  '      offset: Offset(offset.x, offset.y),',
  ..._indent(_argument('child', child), 3),
  '    );',
  '  },',
  '),',
];

/// `transformOf` 를 읽어 [child] 를 옮기는 줄 — Web.
List<String> _webFollowing(String id, List<String> child) => [
  'Builder(',
  '  builder: (context) {',
  '    final offset = DragScope.maybeOf(context)?.transformOf($id) ?? CoreDragOffset.zero;',
  '    return div(',
  '      [',
  ..._indent(child, 4),
  '      ],',
  r"      styles: Styles(raw: {'transform': 'translate(${offset.x}px, ${offset.y}px)'}),",
  '    );',
  '  },',
  '),',
];

List<String> _flutterVisual(Map<String, String> props, String id, String title) {
  final face = _flutterFace(props, title);
  return dragPreviewFollowOf(props) == DragPreviewFollow.transform ? _flutterFollowing(id, face) : face;
}

List<String> _webVisual(Map<String, String> props, String id, String title) {
  final face = _webFace(props, title);
  return dragPreviewFollowOf(props) == DragPreviewFollow.transform ? _webFollowing(id, face) : face;
}

/// `DragItem` 의 줄 — 두 플랫폼의 파라미터가 같고 [child] 만 다르다.
List<String> _itemLines(
  Map<String, String> props, {
  required String id,
  required String itemLabel,
  required List<String> child,
  String? keyExpression,
  bool reportsDrop = true,
}) => [
  'DragItem(',
  if (keyExpression != null) '  key: $keyExpression,',
  '  id: $id,',
  if (!dragPreviewEnabledOf(props)) '  enabled: false,',
  if (dragPreviewDelayOf(props)) ...[
    '  activationConstraint: const CoreDragActivationConstraint(',
    '    delay: Duration(milliseconds: 200),',
    '  ),',
  ],
  '  label: $itemLabel,',
  "  hint: '$kDragItemHint',",
  if (reportsDrop) '  onDragEnd: handleDragEnd,',
  ..._indent(_argument('child', child)),
  '),',
];

/// 원본 자리의 폭을 가진 사본 — Flutter.
List<String> _flutterOverlay(String title) => [
  'DragOverlay(',
  '  builder: (context, session) => SizedBox(',
  '    width: controller.registry.itemRects[session.activeId]?.width,',
  '    child: Card(child: Text($title)),',
  '  ),',
  '),',
];

/// 원본 자리의 폭을 가진 사본 — Web.
List<String> _webOverlay(String title) => [
  'DragOverlay(',
  '  builder: (context, session) {',
  '    final width = controller.registry.itemRects[session.activeId]?.width;',
  '    return div(',
  '      [Card(child: Text($title))],',
  r"      styles: Styles(raw: {if (width != null) 'width': '${width}px'}),",
  '    );',
  '  },',
  '),',
];

/// `follow=overlay` 의 코드가 쓰는 `controller` 의 설명 줄.
const String _overlayControllerNote = '// controller: State 에 한 번 만든 DragScopeController 입니다. 다 쓰면 dispose() 합니다.';

/// 코드가 옮기지 않은 미리보기의 겉모습을 알리는 설명 줄.
const String _cardStyleNote = '// 미리보기 카드의 색 · 안쪽 여백 · 폭은 이 코드에서 뺐습니다.';

/// `layout=clip` 의 설명 줄.
const String _clipBoxNote = '// 미리보기는 잘라 내는 상자를 테두리 카드 안에 그리고, 항목을 가운데에 본래 높이로 놓습니다.';

const List<String> _zoneCodeHeader = [
  "const zoneId = CoreDragId('zone');",
  "const cardId = CoreDragId('card');",
  '',
  '// buildZone: details.isOver 로 겉모습을 바꾸는 앱의 함수입니다.',
  '// handleDragEnd: event.overId == zoneId 인지로 dropped 를 바꿉니다.',
];

const List<String> _zoneCodeDrop = [
  'DropZone(',
  '  id: zoneId,',
  '  builder: buildZone,',
  "  child: Text(dropped ? '$kDragZoneDroppedTitle' : '$kDragZoneTitle'),",
  '),',
];

String _flutterZoneCode(Map<String, String> props) {
  final overlay = dragPreviewFollowOf(props) == DragPreviewFollow.overlay;
  final title = "'${dragPreviewCardTitle(props)}'";
  final item = _itemLines(
    props,
    id: 'cardId',
    itemLabel: "'$kDragItemLabel'",
    child: _flutterVisual(props, 'cardId', title),
  );
  return [
    ..._zoneCodeHeader,
    if (overlay) _overlayControllerNote,
    _cardStyleNote,
    'DragScope(',
    if (overlay) '  controller: controller,',
    '  child: Column(',
    '    mainAxisSize: MainAxisSize.min,',
    '    crossAxisAlignment: CrossAxisAlignment.stretch,',
    '    children: [',
    ..._indent([..._zoneCodeDrop, 'const Gap.space16(),', ...item, if (overlay) ..._flutterOverlay(title)], 3),
    '    ],',
    '  ),',
    ')',
  ].join('\n');
}

String _webZoneCode(Map<String, String> props) {
  final overlay = dragPreviewFollowOf(props) == DragPreviewFollow.overlay;
  final title = "'${dragPreviewCardTitle(props)}'";
  final item = _itemLines(
    props,
    id: 'cardId',
    itemLabel: "'$kDragItemLabel'",
    child: _webVisual(props, 'cardId', title),
  );
  return [
    ..._zoneCodeHeader,
    if (overlay) _overlayControllerNote,
    _cardStyleNote,
    'DragScope(',
    if (overlay) '  controller: controller,',
    '  child: div([',
    '    div(',
    '      [',
    ..._indent([..._zoneCodeDrop, ...item], 4),
    '      ],',
    r"      classes: 'flex flex-col gap-${CoreSpace.scale.space16}',",
    '    ),',
    if (overlay) ..._indent(_webOverlay(title), 2),
    '  ]),',
    ')',
  ].join('\n');
}

const List<String> _boardCodeHeader = [
  '// controller: 아래 "보드" 절처럼 State 에 한 번 만들어 둡니다.',
  '// board: 컬럼 id 별 카드 id 목록입니다.',
  '// buildColumn: details.isOver 로 컬럼의 겉모습을 바꾸는 앱의 함수입니다.',
  '// handleDragEnd: "보드" 절의 계산으로 board 를 바꿉니다.',
  '// columnTitle: 컬럼의 제목을 돌려주는 앱의 함수입니다.',
  _cardStyleNote,
];

List<String> _boardItemLines(Map<String, String> props, List<String> visual) => _itemLines(
  props,
  id: 'card',
  keyExpression: 'ValueKey(card)',
  itemLabel: r"'${card.value} 카드'",
  child: visual,
);

String _flutterBoardCode(Map<String, String> props) {
  final item = _boardItemLines(props, _flutterVisual(props, 'card', 'card.value'));
  return [
    ..._boardCodeHeader,
    'DragScope(',
    '  controller: controller,',
    '  child: Column(',
    '    mainAxisSize: MainAxisSize.min,',
    '    children: [',
    '      Row(',
    '        crossAxisAlignment: CrossAxisAlignment.start,',
    '        spacing: CoreSpace.space8,',
    '        children: [',
    '          for (final column in board.keys)',
    '            Expanded(',
    '              child: DropZone(',
    '                id: column,',
    '                builder: buildColumn,',
    '                child: Column(',
    '                  mainAxisSize: MainAxisSize.min,',
    '                  crossAxisAlignment: CrossAxisAlignment.stretch,',
    '                  spacing: CoreSpace.space8,',
    '                  children: [',
    '                    Text(columnTitle(column)),',
    '                    for (final card in board[column]!)',
    ..._indent(item, 11),
    '                  ],',
    '                ),',
    '              ),',
    '            ),',
    '        ],',
    '      ),',
    if (dragPreviewFollowOf(props) == DragPreviewFollow.overlay)
      ..._indent(_flutterOverlay('session.activeId.value'), 3),
    '    ],',
    '  ),',
    ')',
  ].join('\n');
}

String _webBoardCode(Map<String, String> props) {
  final item = _boardItemLines(props, _webVisual(props, 'card', 'card.value'));
  return [
    ..._boardCodeHeader,
    'DragScope(',
    '  controller: controller,',
    '  child: div([',
    '    div(',
    '      [',
    '        for (final column in board.keys)',
    '          div(',
    '            [',
    '              DropZone(',
    '                id: column,',
    '                builder: buildColumn,',
    '                child: div(',
    '                  [',
    '                    Text(columnTitle(column)),',
    '                    for (final card in board[column]!)',
    ..._indent(item, 11),
    '                  ],',
    r"                  classes: 'flex w-full flex-col gap-${CoreSpace.scale.space8}',",
    '                ),',
    '              ),',
    '            ],',
    "            classes: 'flex-1',",
    '          ),',
    '      ],',
    r"      classes: 'flex items-start gap-${CoreSpace.scale.space8}',",
    '    ),',
    if (dragPreviewFollowOf(props) == DragPreviewFollow.overlay) ..._indent(_webOverlay('session.activeId.value'), 2),
    '  ]),',
    ')',
  ].join('\n');
}

String _flutterClipCode(Map<String, String> props) {
  final overlay = dragPreviewFollowOf(props) == DragPreviewFollow.overlay;
  final title = "'${dragPreviewCardTitle(props)}'";
  final item = _itemLines(
    props,
    id: 'cardId',
    itemLabel: "'$kDragItemLabel'",
    reportsDrop: false,
    child: _flutterVisual(props, 'cardId', title),
  );
  return [
    "const cardId = CoreDragId('card');",
    '',
    if (overlay) _overlayControllerNote,
    _cardStyleNote,
    _clipBoxNote,
    'DragScope(',
    if (overlay) '  controller: controller,',
    '  child: Column(',
    '    mainAxisSize: MainAxisSize.min,',
    '    crossAxisAlignment: CrossAxisAlignment.stretch,',
    '    children: [',
    '      ClipRect(',
    '        child: SizedBox(',
    '          height: CoreSize.size64,',
    ..._indent(_argument('child', item), 5),
    '        ),',
    '      ),',
    if (overlay) ..._indent(_flutterOverlay(title), 3),
    '    ],',
    '  ),',
    ')',
  ].join('\n');
}

String _webClipCode(Map<String, String> props) {
  final overlay = dragPreviewFollowOf(props) == DragPreviewFollow.overlay;
  final title = "'${dragPreviewCardTitle(props)}'";
  final item = _itemLines(
    props,
    id: 'cardId',
    itemLabel: "'$kDragItemLabel'",
    reportsDrop: false,
    child: _webVisual(props, 'cardId', title),
  );
  return [
    "const cardId = CoreDragId('card');",
    '',
    if (overlay) _overlayControllerNote,
    _cardStyleNote,
    _clipBoxNote,
    'DragScope(',
    if (overlay) '  controller: controller,',
    '  child: div([',
    '    div(',
    '      [',
    ..._indent(item, 4),
    '      ],',
    "      styles: Styles(raw: {'overflow': 'hidden', 'height': pinnedLengthCss(CoreSize.size64)}),",
    '    ),',
    if (overlay) ..._indent(_webOverlay(title), 2),
    '  ]),',
    ')',
  ].join('\n');
}

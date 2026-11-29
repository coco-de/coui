/// Drag 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="drag/...">` 와 구조 그림이 읽는다. 같은 이름의 Flutter
/// 파일(`drag_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// 다섯 컴포넌트는 겉모습을 그리지 않으므로 상태에 따른 색은 이 파일의
/// 카드가 정한다. 서버에서만 그리는 장면은 끌 수 없고, 브라우저에서
/// 깨어나는 플레이그라운드에서 끌 수 있다. 웹의 `DragItem` · `DragHandle` 은
/// 터치 스크롤과 글자 선택을 끄지 않으므로 잡는 면에 그 값을 직접 둔다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'drag_page.dart' as page;

/// 속성 → Component.
///
/// 구성(`layout`)이 바뀌면 끌기 상태와 보드를 새로 만든다.
WebPropPreviewBuilder? get propPreview =>
    (props, _) => _DragPreview(key: ValueKey(page.dragPreviewLayoutOf(props)), props: props);

/// 장면 이름(`drag/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'drag/anatomy': _anatomy,
  'drag/overlay': _overlayFigure,
  'drag/states': _states,
  'drag/board': () => const _DragPreview(props: page.kDragBoardSceneProps, showHint: false),
};

/// 잡는 면에 두는 값 — 터치 스크롤과 글자 선택을 끈다.
const Map<String, String> _kGrabRules = {'touch-action': 'none', 'user-select': 'none'};

/// 구조 그림 — 영역 · 손잡이를 둔 항목 · 자리를 설명하려고 그린 사본.
Component _anatomy() => DragScope(
  child: _stack(width: page.kDragStageWidth, [
    DropZone(
      id: page.kDragZoneId,
      builder: _buildZone,
      child: Text(page.kDragZoneTitle).bodyMedium.onSurfaceVariant,
    ),
    DragItem(
      id: page.kDragCardId,
      label: page.kDragItemLabel,
      child: _itemFace(page.kDragAnatomyCardTitle, enabled: true, handle: true, handlePart: 'handle'),
    ),
    _inset(_copyCard(page.kDragAnatomyCopyTitle), part: 'overlay-copy'),
  ]),
);

/// 사본의 자리를 설명하는 정지 그림.
Component _overlayFigure() => _stack(width: page.kDragStageWidth, gap: CoreSpace.space8, [
  Text(page.kDragClipCaption).labelSmall.onSurfaceVariant,
  _clipBox(_itemFace(page.kDragCardClipTitle, enabled: true, handle: false)),
  Text(page.kDragCopyCaption).labelSmall.onSurfaceVariant,
  _inset(_copyCard(page.kDragCardClipTitle)),
]);

/// 상태 그림 — 예제가 정한 겉모습 셋.
Component _states() => _stack(width: page.kDragStageWidth, [
  _captioned(
    page.kDragStateIdleCaption,
    _zoneCard(isOver: false, child: Text(page.kDragZoneTitle).bodyMedium.onSurfaceVariant),
  ),
  _captioned(
    page.kDragStateOverCaption,
    _zoneCard(isOver: true, child: Text(page.kDragZoneTitle).bodyMedium.onPrimaryContainer),
  ),
  _captioned(
    page.kDragStateDisabledCaption,
    _itemFace(page.kDragCardDisabledTitle, enabled: false, handle: false),
  ),
]);

/// 위에 이름을 단 장면 조각.
Component _captioned(String caption, Component child) =>
    _stack(gap: CoreSpace.space8, [Text(caption).labelSmall.onSurfaceVariant, child]);

/// 세로로 쌓는 상자. [width] 는 logical px, [fill] 은 부모 폭을 채운다.
Component _stack(
  List<Component> children, {
  double gap = CoreSpace.space16,
  double? width,
  bool fill = false,
  String align = 'stretch',
}) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'align-items': align,
      'gap': pinnedLengthCss(gap),
      if (width != null) 'width': pinnedLengthCss(width),
      if (fill) 'width': '100%',
      'max-width': '100%',
    },
  ),
  children,
);

/// 시작 쪽을 비워 둔 줄. [part] 는 구조 그림이 찾는 표지.
Component _inset(Component child, {String? part}) => div(
  attributes: {'data-docs-part': ?part},
  styles: Styles(raw: {'margin-inline-start': pinnedLengthCss(CoreSpace.space48)}),
  [child],
);

/// `DropZone.builder` — 끌기가 위에 있는지로 카드를 바꾼다.
Component _buildZone(BuildContext context, CoreDropZoneDetails details, Component child) =>
    _zoneCard(isOver: details.isOver, child: child);

Component _zoneCard({required bool isOver, required Component child}) => Card(
  variant: CoreCardVariant.outlined,
  cardStyle: isOver ? page.kDragZoneOverCardStyle : page.kDragZoneCardStyle,
  child: child,
);

/// 항목의 겉모습. [handle] 이 켜지면 손잡이만 잡는 면이 된다.
Component _itemFace(String title, {required bool enabled, required bool handle, String? handlePart}) {
  final text = enabled ? Text(title).bodyMedium.onSurface : Text(title).bodyMedium.onSurfaceVariant;
  return Card(
    variant: CoreCardVariant.outlined,
    cardStyle: enabled ? page.kDragItemCardStyle : page.kDragItemDisabledCardStyle,
    child: handle
        ? div(
            styles: Styles(
              raw: {'display': 'flex', 'align-items': 'center', 'gap': pinnedLengthCss(CoreSpace.space8)},
            ),
            [
              DragHandle(
                child: _grip(active: enabled, part: handlePart),
              ),
              text,
            ],
          )
        : text,
  );
}

/// 손잡이 아이콘 — 잡는 면이 아이콘보다 조금 넓게 여백을 둔다.
Component _grip({required bool active, String? part}) => span(
  attributes: {'data-docs-part': ?part},
  styles: Styles(
    raw: {
      'display': 'inline-flex',
      'padding': pinnedLengthCss(CoreSpace.space4),
      if (active) ..._kGrabRules,
    },
  ),
  [Icon(LucideIcons.gripVertical)],
);

/// 손잡이가 없는 항목의 잡는 면.
Component _grabSurface(Component child) => div(styles: Styles(raw: {'display': 'grid', ..._kGrabRules}), [child]);

Component _copyCard(String title) => Card(
  cardStyle: page.kDragCopyCardStyle,
  child: Text(title).bodyMedium.onPrimaryContainer,
);

/// 내용을 잘라 내는 상자.
Component _clipBox(Component child) => Card(
  variant: CoreCardVariant.outlined,
  cardStyle: page.kDragClipCardStyle,
  child: div(
    styles: Styles(
      raw: {
        'display': 'flex',
        'flex-direction': 'column',
        'justify-content': 'center',
        'overflow': 'hidden',
        'width': '100%',
        'height': pinnedLengthCss(CoreSize.size64),
      },
    ),
    [
      div([child]),
    ],
  ),
);

/// `transformOf` 를 읽어 [child] 를 포인터를 따라 옮긴다.
Component _following(CoreDragId id, Component child) => Builder(
  builder: (context) {
    final offset = DragScope.maybeOf(context)?.transformOf(id) ?? CoreDragOffset.zero;
    return div(
      styles: Styles(
        raw: {
          'display': 'grid',
          if (offset.isActive) 'transform': 'translate(${offset.x}px, ${offset.y}px)',
        },
      ),
      [child],
    );
  },
);

/// 속성으로 그리는 미리보기 — 놓은 결과와 보드의 순서를 기억한다.
class _DragPreview extends StatefulComponent {
  const _DragPreview({required this.props, this.showHint = true, super.key});

  final Map<String, String> props;

  /// 아래의 안내 한 줄을 그리는가. 정지 화면인 장면에서는 끈다.
  final bool showHint;

  @override
  State<_DragPreview> createState() => _DragPreviewState();
}

class _DragPreviewState extends State<_DragPreview> {
  /// 보드의 계산과 사본의 폭이 측정값을 읽으므로 컨트롤러를 직접 갖는다.
  final DragScopeController _controller = DragScopeController();

  Map<CoreDragId, List<CoreDragId>> _board = page.dragPreviewBoard();
  bool _dropped = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleZoneDrop(CoreDragEndEvent event) => setState(() => _dropped = event.overId == page.kDragZoneId);

  void _handleBoardDrop(CoreDragEndEvent event) =>
      setState(() => _board = page.dragBoardAfterDrop(_board, event, _controller.registry));

  Component _item(CoreDragId id, String title, {required String label, CoreDragEndCallback? onDragEnd}) {
    final props = component.props;
    final enabled = page.dragPreviewEnabledOf(props);
    final handle = page.dragPreviewHandleOf(props);
    var visual = _itemFace(title, enabled: enabled, handle: handle);
    if (!handle && enabled) visual = _grabSurface(visual);
    if (page.dragPreviewFollowOf(props) == page.DragPreviewFollow.transform) visual = _following(id, visual);
    // 키를 id 로 주어, 같은 자리에 다른 카드가 오면 항목을 새로 만든다.
    return DragItem(
      key: ValueKey(id),
      id: id,
      enabled: enabled,
      activationConstraint: page.dragPreviewConstraintOf(props),
      label: label,
      hint: page.kDragItemHint,
      onDragEnd: onDragEnd,
      child: visual,
    );
  }

  Component _zoneStage() => _stack(width: page.kDragStageWidth, [
    DropZone(
      id: page.kDragZoneId,
      builder: _buildZone,
      child: Text(_dropped ? page.kDragZoneDroppedTitle : page.kDragZoneTitle).bodyMedium.onSurfaceVariant,
    ),
    _item(
      page.kDragCardId,
      page.dragPreviewCardTitle(component.props),
      label: page.kDragItemLabel,
      onDragEnd: _handleZoneDrop,
    ),
  ]);

  Component _boardStage() => div(
    styles: Styles(
      raw: {
        'display': 'flex',
        'align-items': 'flex-start',
        'gap': pinnedLengthCss(CoreSpace.space8),
        'width': pinnedLengthCss(page.kDragBoardWidth),
        'max-width': '100%',
      },
    ),
    [
      for (final column in _board.keys)
        div(
          key: ValueKey(column),
          styles: Styles(raw: {'flex': '1 1 0', 'min-width': '0'}),
          [_column(column)],
        ),
    ],
  );

  Component _column(CoreDragId column) => DropZone(
    id: column,
    builder: (context, dropDetails, child) => Card(
      variant: CoreCardVariant.outlined,
      cardStyle: dropDetails.isOver ? page.kDragColumnOverCardStyle : page.kDragColumnCardStyle,
      child: child,
    ),
    child: _stack(fill: true, gap: CoreSpace.space8, [
      Text(page.dragColumnTitle(column)).labelMedium.onSurfaceVariant,
      for (final card in _board[column]!)
        _item(card, card.value, label: page.dragBoardCardLabel(card), onDragEnd: _handleBoardDrop),
    ]),
  );

  Component _clipStage() => _stack(width: page.kDragStageWidth, [
    _clipBox(
      _item(page.kDragCardId, page.dragPreviewCardTitle(component.props), label: page.kDragItemLabel),
    ),
  ]);

  /// 사본에 원본 자리의 폭을 준다.
  Component _buildCopy(BuildContext context, CoreDragSession session) {
    final width = _controller.registry.itemRects[session.activeId]?.width;
    final board = page.dragPreviewLayoutOf(component.props) == page.DragPreviewLayout.board;
    return div(
      styles: Styles(raw: {if (width != null) 'width': '${width}px'}),
      [_copyCard(board ? session.activeId.value : page.dragPreviewCardTitle(component.props))],
    );
  }

  @override
  Component build(BuildContext context) {
    final props = component.props;
    final stage = switch (page.dragPreviewLayoutOf(props)) {
      page.DragPreviewLayout.zone => _zoneStage(),
      page.DragPreviewLayout.board => _boardStage(),
      page.DragPreviewLayout.clip => _clipStage(),
    };
    // 끌기가 없을 때의 `DragOverlay` 는 빈 상자라, 간격이 있는 상자 밖에 둔다.
    return DragScope(
      controller: _controller,
      child: div([
        _stack(gap: CoreSpace.space12, align: 'center', [
          stage,
          if (component.showHint) Text(page.dragPreviewHint(props)).labelSmall.onSurfaceVariant,
        ]),
        if (page.dragPreviewFollowOf(props) == page.DragPreviewFollow.overlay) DragOverlay(builder: _buildCopy),
      ]),
    );
  }
}

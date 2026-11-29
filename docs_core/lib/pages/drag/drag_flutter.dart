/// Drag 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="drag/...">` 와 구조 그림이 읽는다. 같은 이름의 Web
/// 파일(`drag_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// 다섯 컴포넌트는 겉모습을 그리지 않으므로 상태에 따른 색은 이 파일의
/// 카드가 정한다. Flutter 는 뒤의 형제를 위에 그리므로, 항목 하나짜리
/// 구성에서는 영역을 항목 위에 둔다 — 항목 자체를 옮겨 영역에 올려도
/// 영역에 가려지지 않는다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'drag_page.dart' as page;

/// 속성 → Widget.
///
/// 구성(`layout`)이 바뀌면 끌기 상태와 보드를 새로 만든다.
FlutterPropPreviewBuilder? get propPreview =>
    (props, _) => _DragPreview(key: ValueKey(page.dragPreviewLayoutOf(props)), props: props);

/// 장면 이름(`drag/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'drag/anatomy': _anatomy,
  'drag/overlay': _overlayFigure,
  'drag/states': _states,
  'drag/board': () => const _DragPreview(props: page.kDragBoardSceneProps, showHint: false),
};

/// 구조 그림 — 영역 · 손잡이를 둔 항목 · 자리를 설명하려고 그린 사본.
Widget _anatomy() => DragScope(
  child: SizedBox(
    width: page.kDragStageWidth,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CoreSpace.space16,
      children: [
        DropZone(
          id: page.kDragZoneId,
          builder: _buildZone,
          child: Text(page.kDragZoneTitle).bodyMedium.onSurfaceVariant,
        ),
        DragItem(
          id: page.kDragCardId,
          label: page.kDragItemLabel,
          child: _itemFace(page.kDragAnatomyCardTitle, enabled: true, handle: true),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: CoreSpace.space48),
          child: _copyCard(page.kDragAnatomyCopyTitle),
        ),
      ],
    ),
  ),
);

/// 사본의 자리를 설명하는 정지 그림.
Widget _overlayFigure() => SizedBox(
  width: page.kDragStageWidth,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CoreSpace.space8,
    children: [
      Text(page.kDragClipCaption).labelSmall.onSurfaceVariant,
      _clipBox(_itemFace(page.kDragCardClipTitle, enabled: true, handle: false)),
      Text(page.kDragCopyCaption).labelSmall.onSurfaceVariant,
      Padding(
        padding: const EdgeInsetsDirectional.only(start: CoreSpace.space48),
        child: _copyCard(page.kDragCardClipTitle),
      ),
    ],
  ),
);

/// 상태 그림 — 예제가 정한 겉모습 셋.
Widget _states() => SizedBox(
  width: page.kDragStageWidth,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CoreSpace.space16,
    children: [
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
    ],
  ),
);

/// 위에 이름을 단 장면 조각.
Widget _captioned(String caption, Widget child) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: CoreSpace.space8,
  children: [Text(caption).labelSmall.onSurfaceVariant, child],
);

/// `DropZone.builder` — 끌기가 위에 있는지로 카드를 바꾼다.
Widget _buildZone(BuildContext context, CoreDropZoneDetails details, Widget child) =>
    _zoneCard(isOver: details.isOver, child: child);

Widget _zoneCard({required bool isOver, required Widget child}) => Card(
  variant: CoreCardVariant.outlined,
  cardStyle: isOver ? page.kDragZoneOverCardStyle : page.kDragZoneCardStyle,
  child: child,
);

/// 항목의 겉모습. [handle] 이 켜지면 손잡이만 잡는 면이 된다.
Widget _itemFace(String title, {required bool enabled, required bool handle}) {
  final text = enabled ? Text(title).bodyMedium.onSurface : Text(title).bodyMedium.onSurfaceVariant;
  return Card(
    variant: CoreCardVariant.outlined,
    cardStyle: enabled ? page.kDragItemCardStyle : page.kDragItemDisabledCardStyle,
    child: handle
        ? Row(
            mainAxisSize: MainAxisSize.min,
            spacing: CoreSpace.space8,
            children: [
              DragHandle(child: _grip()),
              Flexible(child: text),
            ],
          )
        : text,
  );
}

/// 손잡이 아이콘 — 잡는 면이 아이콘보다 조금 넓게 여백을 둔다.
Widget _grip() => Padding(
  padding: const EdgeInsets.all(CoreSpace.space4),
  child: Icon(LucideIcons.gripVertical),
);

Widget _copyCard(String title) => Card(
  cardStyle: page.kDragCopyCardStyle,
  child: Text(title).bodyMedium.onPrimaryContainer,
);

/// 내용을 잘라 내는 상자.
Widget _clipBox(Widget child) => Card(
  variant: CoreCardVariant.outlined,
  cardStyle: page.kDragClipCardStyle,
  child: ClipRect(
    child: SizedBox(
      height: CoreSize.size64,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [child],
      ),
    ),
  ),
);

/// `transformOf` 를 읽어 [child] 를 포인터를 따라 옮긴다.
Widget _following(CoreDragId id, Widget child) => Builder(
  builder: (context) {
    final offset = DragScope.maybeOf(context)?.transformOf(id) ?? CoreDragOffset.zero;
    return Transform.translate(offset: Offset(offset.x, offset.y), child: child);
  },
);

/// 속성으로 그리는 미리보기 — 놓은 결과와 보드의 순서를 기억한다.
class _DragPreview extends StatefulWidget {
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

  Widget _item(CoreDragId id, String title, {required String label, CoreDragEndCallback? onDragEnd}) {
    final props = widget.props;
    final enabled = page.dragPreviewEnabledOf(props);
    final face = _itemFace(title, enabled: enabled, handle: page.dragPreviewHandleOf(props));
    return DragItem(
      key: ValueKey(id),
      id: id,
      enabled: enabled,
      activationConstraint: page.dragPreviewConstraintOf(props),
      label: label,
      hint: page.kDragItemHint,
      onDragEnd: onDragEnd,
      child: page.dragPreviewFollowOf(props) == page.DragPreviewFollow.transform ? _following(id, face) : face,
    );
  }

  Widget _zoneStage() => SizedBox(
    width: page.kDragStageWidth,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CoreSpace.space16,
      children: [
        DropZone(
          id: page.kDragZoneId,
          builder: _buildZone,
          child: Text(_dropped ? page.kDragZoneDroppedTitle : page.kDragZoneTitle).bodyMedium.onSurfaceVariant,
        ),
        _item(
          page.kDragCardId,
          page.dragPreviewCardTitle(widget.props),
          label: page.kDragItemLabel,
          onDragEnd: _handleZoneDrop,
        ),
      ],
    ),
  );

  Widget _boardStage() => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: page.kDragBoardWidth),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CoreSpace.space8,
      children: [for (final column in _board.keys) Expanded(child: _column(column))],
    ),
  );

  Widget _column(CoreDragId column) => DropZone(
    key: ValueKey(column),
    id: column,
    builder: (context, details, child) => Card(
      variant: CoreCardVariant.outlined,
      cardStyle: details.isOver ? page.kDragColumnOverCardStyle : page.kDragColumnCardStyle,
      child: child,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CoreSpace.space8,
      children: [
        Text(page.dragColumnTitle(column)).labelMedium.onSurfaceVariant,
        for (final card in _board[column]!)
          _item(card, card.value, label: page.dragBoardCardLabel(card), onDragEnd: _handleBoardDrop),
      ],
    ),
  );

  Widget _clipStage() => SizedBox(
    width: page.kDragStageWidth,
    child: _clipBox(
      _item(page.kDragCardId, page.dragPreviewCardTitle(widget.props), label: page.kDragItemLabel),
    ),
  );

  /// 사본은 폭 제약 없이 놓이므로 원본 자리의 폭을 준다.
  Widget _buildCopy(BuildContext context, CoreDragSession session) {
    final board = page.dragPreviewLayoutOf(widget.props) == page.DragPreviewLayout.board;
    return SizedBox(
      width: _controller.registry.itemRects[session.activeId]?.width,
      child: _copyCard(board ? session.activeId.value : page.dragPreviewCardTitle(widget.props)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final props = widget.props;
    final stage = switch (page.dragPreviewLayoutOf(props)) {
      page.DragPreviewLayout.zone => _zoneStage(),
      page.DragPreviewLayout.board => _boardStage(),
      page.DragPreviewLayout.clip => _clipStage(),
    };
    return DragScope(
      controller: _controller,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          stage,
          if (widget.showHint) ...[
            const Gap.space12(),
            Text(page.dragPreviewHint(props)).labelSmall.onSurfaceVariant,
          ],
          if (page.dragPreviewFollowOf(props) == page.DragPreviewFollow.overlay) DragOverlay(builder: _buildCopy),
        ],
      ),
    );
  }
}

/// SwipeActions 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="swipe-actions/...">` 가 읽는다. 같은 이름의 Web 파일
/// (`swipe_actions_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// 열린 행은 그림이다. 행을 코드로 여는 파라미터가 없어, 발판은 킷의 `Button` ·
/// `Gap` · 글자를 `CoreSwipeActionsStyle` 의 기본값대로 놓고, 행 본문은 발판의
/// 폭만큼 밀린 자리에 둔다. `CoreSwipeActionsTheme` 은 그림에 닿지 않는다.
///
/// Flutter 의 `SwipeActions` 는 밀린 행을 자기 상자 밖에도 그리므로, 테두리 친
/// 상자는 `ClipRect` 로 감싼다. 그림 속 행은 높이를 정하지 않고 놓아, 밀도가
/// 행을 키워도 상자를 넘쳤다는 오류가 나지 않는다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'swipe_actions_page.dart' as page;

/// 속성 → Widget.
///
/// 실행한 액션을 아래 한 줄에 보이므로 빌더가 상태를 갖는다 — Web 빌더와
/// 같다.
FlutterPropPreviewBuilder? get propPreview =>
    (props, _) => _SwipeActionsPreview(props: props);

/// 장면 이름(`swipe-actions/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'swipe-actions/anatomy': () => _Frame(
    child: _openRow(
      CoreSwipeSide.leading,
      page.demoAnatomyLeading,
      height: page.demoAnatomyHeight,
      subtitle: page.demoAnatomySubtitle,
    ),
  ),
  'swipe-actions/variants': () => _inline([
    _captioned('defaultVariant', _platterPicture(const [page.demoArchive])),
    _captioned('destructive', _platterPicture(const [page.demoDelete])),
  ]),
  'swipe-actions/labels': () => _inline([
    _captioned('showLabels: true', _platterPicture(page.demoTrailing.reversed.toList())),
    _captioned('showLabels: false', _platterPicture(page.demoTrailing.reversed.toList(), showLabels: false)),
  ]),
  'swipe-actions/states': () => _stack([
    _captioned('닫힘', _Frame(child: _closedRow())),
    _captioned('시작 쪽 열림', _Frame(child: _openRow(CoreSwipeSide.leading, page.demoLeading))),
    _captioned('끝 쪽 열림', _Frame(child: _openRow(CoreSwipeSide.trailing, page.demoTrailing))),
  ]),
};

CoreSwipeAction<Widget> _action(page.DemoSwipeAction action, VoidCallback onPressed) =>
    CoreSwipeAction(label: action.label, icon: Icon(action.icon), variant: action.variant, onPressed: onPressed);

/// 행 본문 — 코드 상자의 `child` 와 같은 구성이다.
Widget _mail(String title, String subtitle) => Basic(
  leading: const Icon(LucideIcons.mail),
  title: Text(title),
  subtitle: Text(subtitle),
  showTrailingIcon: false,
  basicStyle: const CoreBasicStyle(padding: CoreEdgeInsets.all(page.demoRowPadding)),
);

/// 닫힌 실제 `SwipeActions`.
Widget _closedRow() => SwipeActions(
  leadingActions: [for (final action in page.demoLeading) _action(action, () {})],
  trailingActions: [for (final action in page.demoTrailing) _action(action, () {})],
  child: _mail(page.demoFirstTitle, page.demoPictureSubtitle),
);

/// [side] 가 열린 행의 그림. [actions] 는 선언한 순서(첫 항목이 가장 바깥)다.
Widget _openRow(
  CoreSwipeSide side,
  List<page.DemoSwipeAction> actions, {
  double height = page.demoPictureHeight,
  String subtitle = page.demoPictureSubtitle,
}) {
  final leading = side == CoreSwipeSide.leading;
  final platter = _platterPicture(leading ? actions : actions.reversed.toList());
  // 행은 발판의 폭만큼 밀려, 밀린 쪽의 반대 끝이 상자 밖으로 잘린다.
  final row = Expanded(
    child: ClipRect(
      child: OverflowBox(
        alignment: leading ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
        minWidth: page.demoRowWidth,
        maxWidth: page.demoRowWidth,
        minHeight: 0,
        maxHeight: double.infinity,
        child: _mail(page.demoFirstTitle, subtitle),
      ),
    ),
  );

  return SizedBox(
    height: height,
    child: Row(children: leading ? [platter, row] : [row, platter]),
  );
}

/// 발판 그림. [actions] 는 화면에 놓이는 순서(왼쪽부터)다. 칸 너비와 간격은
/// 위젯처럼 테마의 밀도와 크기 배율을 따른다.
Widget _platterPicture(List<page.DemoSwipeAction> actions, {bool showLabels = true}) => Builder(
  builder: (context) {
    final theme = Theme.of(context);
    final inset = theme.geometry.space(CoreSwipeActionsStyle.defaultPlatterInset) * theme.scaling;
    final spacing = theme.geometry.space(CoreSwipeActionsStyle.defaultActionSpacing) * theme.scaling;
    final width = theme.geometry.controlHeight(CoreSwipeActionsStyle.defaultActionWidth) * theme.scaling;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: spacing,
        children: [for (final action in actions) _cell(action, width: width, showLabels: showLabels)],
      ),
    );
  },
);

/// 발판의 칸 하나 — 버튼과 그 아래 라벨.
Widget _cell(page.DemoSwipeAction action, {required double width, required bool showLabels}) => SizedBox(
  width: width,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Button(
        variant: action.variant.toButtonVariant(),
        size: CoreSwipeActionsContract.actionButtonSize,
        shape: CoreSwipeActionsContract.actionButtonShape,
        onPressed: () {},
        child: Icon(action.icon),
      ),
      if (showLabels) ...[
        const Gap(gapStyle: CoreSwipeActionsStyle.defaultLabelGapStyle),
        Text(
          action.label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ).labelSmall.onSurfaceVariant,
      ],
    ],
  ),
);

/// 세로로 쌓은 묶음 — 폭은 행의 폭이고, 좁은 화면에서는 줄어든다.
Widget _stack(List<Widget> children) => SizedBox(
  width: page.demoRowWidth,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CoreSpace.space16,
    children: children,
  ),
);

/// 가로로 놓고 자리가 모자라면 줄을 바꾸는 묶음.
Widget _inline(List<Widget> children) => Wrap(
  alignment: WrapAlignment.center,
  spacing: CoreSpace.space24,
  runSpacing: CoreSpace.space24,
  children: children,
);

/// 아래에 이름을 단 장면 조각.
Widget _captioned(String caption, Widget child) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: CoreSpace.space8,
  children: [child, Text(caption).labelSmall.onSurfaceVariant],
);

/// 행의 경계를 보이는 테두리 상자. `SwipeActions` 는 테두리를 그리지 않는다.
class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context).colorScheme.resolve(const CoreColor.token(CoreColors.outlineVariant)).toValue();

    return SizedBox(
      width: page.demoRowWidth,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: line),
          borderRadius: const BorderRadius.all(Radius.circular(CoreRadiusRole.control)),
        ),
        child: ClipRect(child: child),
      ),
    );
  }
}

/// 속성으로 그리는 두 행 — 마지막으로 실행한 액션을 기억한다.
class _SwipeActionsPreview extends StatefulWidget {
  const _SwipeActionsPreview({required this.props});

  final Map<String, String> props;

  @override
  State<_SwipeActionsPreview> createState() => _SwipeActionsPreviewState();
}

class _SwipeActionsPreviewState extends State<_SwipeActionsPreview> {
  String? _ran;

  @override
  void didUpdateWidget(covariant _SwipeActionsPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ran = null;
  }

  void _handleRun(String title, String action) => setState(() => _ran = page.demoRanCaption(title, action));

  Widget _row(String title, String subtitle) {
    final props = widget.props;
    return SwipeActions(
      leadingActions: [
        if (page.demoShowsLeading(props))
          for (final action in page.demoLeading) _action(action, () => _handleRun(title, action.label)),
      ],
      trailingActions: [
        for (final action in page.demoTrailing) _action(action, () => _handleRun(title, action.label)),
      ],
      allowsFullSwipe: page.demoAllowsFullSwipe(props),
      showLabels: page.demoShowLabels(props),
      enabled: page.demoEnabled(props),
      child: _mail(title, subtitle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final props = widget.props;
    final rows = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _row(page.demoFirstTitle, page.demoDirectionHint(props)),
        _row(page.demoSecondTitle, page.demoScopeHint(props)),
      ],
    );

    return SizedBox(
      width: page.demoRowWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Frame(child: page.demoScoped(props) ? SwipeActionScope(child: rows) : rows),
          const Gap.space8(),
          Text(
            _ran ?? page.demoCaption(props),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ).labelSmall.onSurfaceVariant,
        ],
      ),
    );
  }
}

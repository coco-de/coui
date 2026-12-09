/// SwipeActions 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="swipe-actions/...">` 가 읽는다. 같은 이름의 Flutter 파일
/// (`swipe_actions_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
///
/// 열린 행은 그림이다. 행을 코드로 여는 파라미터가 없어, 발판은 킷의 `Button` ·
/// `Gap` · 글자를 `CoreSwipeActionsStyle` 의 기본값대로 놓고, 행 본문은 발판의
/// 폭만큼 밀린 자리에 둔다. `CoreSwipeActionsTheme` 은 그림에 닿지 않는다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'swipe_actions_page.dart' as page;

/// 속성 → Component.
///
/// 실행한 액션을 아래 한 줄에 보이므로 빌더가 상태를 갖는다. 밀기는
/// 브라우저에서 깨어나는 플레이그라운드에서만 된다.
WebPropPreviewBuilder? get propPreview =>
    (props, _) => _SwipeActionsPreview(props: props);

/// 장면 이름(`swipe-actions/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  // 구조 — 좁은 화면에서는 왼쪽의 상자 번호가 들어갈 자리를 남기고 줄어든다.
  'swipe-actions/anatomy': () => _frame(
    _openRow(
      CoreSwipeSide.leading,
      page.demoAnatomyLeading,
      height: page.demoAnatomyHeight,
      marked: true,
      subtitle: page.demoAnatomySubtitle,
    ),
    width: 'min(${pinnedLengthCss(page.demoRowWidth)}, calc(100vw - 8rem))',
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
    _captioned('닫힘', _frame(_closedRow())),
    _captioned('시작 쪽 열림', _frame(_openRow(CoreSwipeSide.leading, page.demoLeading))),
    _captioned('끝 쪽 열림', _frame(_openRow(CoreSwipeSide.trailing, page.demoTrailing))),
  ], gap: CoreSpace.space16),
};

CoreSwipeAction<Component> _action(page.DemoSwipeAction action, void Function() onPressed) =>
    CoreSwipeAction(label: action.label, icon: Icon(action.icon), variant: action.variant, onPressed: onPressed);

/// 행 본문 — 코드 상자의 `child` 와 같은 구성이다.
Component _mail(String title, String subtitle) => Basic(
  leading: const Icon(LucideIcons.mail),
  title: Text(title),
  subtitle: Text(subtitle),
  showTrailingIcon: false,
  basicStyle: const CoreBasicStyle(padding: CoreEdgeInsets.all(page.demoRowPadding)),
);

/// 닫힌 실제 `SwipeActions`.
Component _closedRow() => SwipeActions(
  leadingActions: [for (final action in page.demoLeading) _action(action, () {})],
  trailingActions: [for (final action in page.demoTrailing) _action(action, () {})],
  child: _mail(page.demoFirstTitle, page.demoPictureSubtitle),
);

/// [side] 가 열린 행의 그림. [actions] 는 선언한 순서(첫 항목이 가장 바깥)다.
/// [marked] 면 구조 번호가 찾는 표지를 단다.
Component _openRow(
  CoreSwipeSide side,
  List<page.DemoSwipeAction> actions, {
  double height = page.demoPictureHeight,
  bool marked = false,
  String subtitle = page.demoPictureSubtitle,
}) {
  final leading = side == CoreSwipeSide.leading;
  final platter = _platterPicture(leading ? actions : actions.reversed.toList(), marked: marked);
  // 행은 발판의 폭만큼 밀려, 밀린 쪽의 반대 끝이 상자 밖으로 잘린다.
  final row = div(
    attributes: marked ? const {'data-docs-part': 'row'} : null,
    styles: Styles(
      raw: {
        'display': 'flex',
        'flex': '1 1 0%',
        'min-width': '0',
        'align-items': 'center',
        'justify-content': leading ? 'flex-start' : 'flex-end',
        'overflow': 'clip',
      },
    ),
    [
      div(styles: Styles(raw: {'flex': '0 0 auto', 'width': pinnedLengthCss(page.demoRowWidth)}), [
        _mail(page.demoFirstTitle, subtitle),
      ]),
    ],
  );

  return div(
    styles: Styles(raw: {'display': 'flex', 'align-items': 'stretch', 'height': pinnedLengthCss(height)}),
    leading ? [platter, row] : [row, platter],
  );
}

/// 발판 그림. [actions] 는 화면에 놓이는 순서(왼쪽부터)다.
Component _platterPicture(List<page.DemoSwipeAction> actions, {bool showLabels = true, bool marked = false}) => div(
  attributes: marked ? const {'data-docs-part': 'platter'} : null,
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex': '0 0 auto',
      'align-items': 'center',
      'padding-inline': spaceCss(CoreSwipeActionsStyle.defaultPlatterInset),
      'gap': spaceCss(CoreSwipeActionsStyle.defaultActionSpacing),
    },
  ),
  [
    for (final (index, action) in actions.indexed)
      _cell(
        action,
        showLabels: showLabels,
        part: marked && index == 0 ? 'action' : null,
        markInside: marked && index == 1,
      ),
  ],
);

/// 발판의 칸 하나 — 버튼과 그 아래 라벨. [markInside] 면 아이콘과 라벨에
/// 표지를 단다.
Component _cell(
  page.DemoSwipeAction action, {
  required bool showLabels,
  String? part,
  bool markInside = false,
}) => div(
  attributes: part == null ? null : {'data-docs-part': part},
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'align-items': 'center',
      'flex': '0 0 auto',
      'width': controlHeightCss(CoreSwipeActionsStyle.defaultActionWidth),
    },
  ),
  [
    Button(
      variant: action.variant.toButtonVariant(),
      size: CoreSwipeActionsContract.actionButtonSize,
      shape: CoreSwipeActionsContract.actionButtonShape,
      attributes: {'aria-label': action.label},
      onPressed: () {},
      child: markInside
          ? span(
              attributes: const {'data-docs-part': 'icon'},
              styles: const Styles(raw: {'display': 'inline-flex'}),
              [Icon(action.icon)],
            )
          : Icon(action.icon),
    ),
    if (showLabels) ...[
      const Gap(gapStyle: CoreSwipeActionsStyle.defaultLabelGapStyle),
      div(
        // 실제 발판처럼 보이는 라벨은 보조 기술에서 뺀다 — 이름은 버튼이 갖는다.
        attributes: {'aria-hidden': 'true', if (markInside) 'data-docs-part': 'label'},
        styles: const Styles(
          raw: {'width': '100%', 'text-align': 'center', 'white-space': 'nowrap', 'overflow': 'hidden'},
        ),
        [Text(action.label).labelSmall.onSurfaceVariant],
      ),
    ],
  ],
);

/// 행의 경계를 보이는 테두리 상자. `SwipeActions` 는 테두리를 그리지 않는다.
Component _frame(Component child, {String? width}) => div(
  styles: Styles(
    raw: {
      'width': width ?? pinnedLengthCss(page.demoRowWidth),
      'max-width': '100%',
      'border':
          '${strokeWidthCss(CoreStrokeWidth.stroke1)} solid '
          '${const CoreColor.token(CoreColors.outlineVariant).toValue()}',
      'border-radius': radiusCss(CoreRadiusRole.control),
    },
  ),
  [child],
);

/// 세로로 쌓은 묶음 — 폭은 행의 폭이고, 좁은 화면에서는 줄어든다. [gap] 은
/// logical px.
Component _stack(List<Component> children, {required double gap}) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'gap': spaceCss(gap),
      'width': pinnedLengthCss(page.demoRowWidth),
      'max-width': '100%',
    },
  ),
  children,
);

/// 가로로 놓고 자리가 모자라면 줄을 바꾸는 묶음.
Component _inline(List<Component> children) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-wrap': 'wrap',
      'justify-content': 'center',
      'align-items': 'flex-start',
      'gap': spaceCss(CoreSpace.space24),
    },
  ),
  children,
);

/// 아래에 이름을 단 장면 조각.
Component _captioned(String caption, Component child) => div(
  styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space8)}),
  [child, Text(caption).labelSmall.onSurfaceVariant],
);

/// 속성으로 그리는 두 행 — 마지막으로 실행한 액션을 기억한다.
class _SwipeActionsPreview extends StatefulComponent {
  const _SwipeActionsPreview({required this.props});

  final Map<String, String> props;

  @override
  State<_SwipeActionsPreview> createState() => _SwipeActionsPreviewState();
}

class _SwipeActionsPreviewState extends State<_SwipeActionsPreview> {
  String? _ran;

  @override
  void didUpdateComponent(covariant _SwipeActionsPreview oldComponent) {
    super.didUpdateComponent(oldComponent);
    _ran = null;
  }

  void _handleRun(String title, String action) => setState(() => _ran = page.demoRanCaption(title, action));

  Component _row(String title, String subtitle) {
    final props = component.props;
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
  Component build(BuildContext context) {
    final props = component.props;
    final rows = div(styles: const Styles(raw: {'display': 'flex', 'flex-direction': 'column'}), [
      _row(page.demoFirstTitle, page.demoDirectionHint(props)),
      _row(page.demoSecondTitle, page.demoScopeHint(props)),
    ]);

    return _stack([
      _frame(page.demoScoped(props) ? SwipeActionScope(child: rows) : rows),
      Text(_ran ?? page.demoCaption(props)).labelSmall.onSurfaceVariant,
    ], gap: CoreSpace.space8);
  }
}

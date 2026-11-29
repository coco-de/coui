/// Tree 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="tree/...">` 가 읽는다. 같은 이름의 Flutter 파일
/// (`tree_flutter.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'tree_page.dart';

/// 속성 → Component.
///
/// 선택은 `Tree` 가 기억하지 않으므로 빌더가 `selectedId` 를 들고 있는다.
/// 서버에서 그리는 블록에서는 처음 모습만 보이고, 브라우저에서 깨어나는
/// 플레이그라운드에서는 펼치고 접고 선택할 수 있다.
WebPropPreviewBuilder? get propPreview =>
    (props, _) => _TreePreview(props: props);

/// 장면 이름(`tree/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'tree/anatomy': () => _sized(_anatomyTree()),
  'tree/selected': () => _sized(const Tree(nodes: kTreeSelectedNodes)),
  'tree/leading': () => _sized(_leadingTree()),
  'tree/trailing': () => _sized(_trailingTree()),
  'tree/show-roots': () => _captionedTrees(const [
    ('showRoots: true (기본)', Tree(nodes: kTreeWorkspaceNodes)),
    ('showRoots: false', Tree(nodes: kTreeWorkspaceNodes, showRoots: false)),
  ]),
  'tree/row-spacing': () => _captionedTrees(const [
    ('rowSpacing: 0 (기본)', Tree(nodes: kTreeSpacingNodes)),
    (
      'rowSpacing: 8',
      Tree(
        nodes: kTreeSpacingNodes,
        treeStyle: CoreTreeStyle(rowSpacing: CoreSpace.space8),
      ),
    ),
  ]),
  'tree/do-empty-folder': () => _sized(const Tree(nodes: kTreeEmptyFolderNodes), width: kTreeCardWidth),
  'tree/dont-empty-folder': () => _sized(const Tree(nodes: kTreeFileLikeNodes), width: kTreeCardWidth),
  'tree/related-accordion': () => _sized(
    Accordion(
      items: [
        AccordionItem(title: '배송은 얼마나 걸리나요?', content: const Text('보통 2~3일 걸려요.'), expanded: true),
        AccordionItem(title: '환불할 수 있나요?', content: const Text('30일 안에 요청할 수 있어요.')),
      ],
    ),
    width: kTreeRelatedWidth,
  ),
  'tree/related-collapsible': () => _sized(
    Collapsible(
      trigger: Text('고급 설정'),
      content: Text('접었다 펴는 내용'),
      expanded: true,
      onExpandedChanged: (_) {},
    ),
    width: kTreeRelatedWidth,
  ),
  'tree/related-menu': () => Menu(
    ariaLabel: '파일 작업',
    items: [
      CoreMenuItem.action('이름 바꾸기', onPressed: () {}),
      CoreMenuItem.action('복제', onPressed: () {}),
      CoreMenuItem.action('삭제', onPressed: () {}),
    ],
  ),
};

/// 폭을 정한 상자 — 좁은 화면에서는 함께 줄어든다. [width] 는 logical px.
Component _sized(Component child, {double width = kTreePreviewWidth}) =>
    div(styles: Styles(raw: {'width': pinnedLengthCss(width), 'max-width': '100%'}), [child]);

/// 위에 이름을 단 트리 여러 개를 아래로 쌓는다.
Component _captionedTrees(List<(String, Component)> parts) => _sized(
  div(
    styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space8)}),
    [
      for (final (index, (caption, tree)) in parts.indexed) ...[
        if (index > 0) const Gap.space8(),
        Text(caption).labelSmall.onSurfaceVariant,
        tree,
      ],
    ],
  ),
);

/// 줄 끝 표시 글자.
Component _statusText(String status) => Text(status).labelXs.bold.onWarningContainer;

/// 구조 그림 — 표시가 있는 행에만 `data-docs-part` 를 단다.
Component _anatomyTree() => Tree(
  nodes: kTreeAnatomyNodes,
  trailingBuilder: (context, node, {required expanded}) => switch (kTreeStatusByLabel[node.label]) {
    final status? => span([_statusText(status)], attributes: const {'data-docs-part': 'trailing'}),
    null => const Component.empty(),
  },
);

Component _leadingTree() => Tree(
  nodes: kTreeLeadingNodes,
  leadingBuilder: (context, node, {required expanded}) =>
      Icon(treeLeadingIcon(node, expanded: expanded), iconStyle: kTreeLeadingIconStyle),
);

Component _trailingTree() => Tree(
  nodes: kTreeTrailingNodes,
  trailingBuilder: (context, node, {required expanded}) => _statusText(kTreeStatusByLabel[node.label] ?? ''),
);

/// 속성으로 그리는 트리 — 선택한 노드를 기억한다.
class _TreePreview extends StatefulComponent {
  const _TreePreview({required this.props});

  final Map<String, String> props;

  @override
  State<_TreePreview> createState() => _TreePreviewState();
}

class _TreePreviewState extends State<_TreePreview> {
  late String _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = treePreviewInitialSelection(component.props);
  }

  @override
  void didUpdateComponent(covariant _TreePreview oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (treePreviewSelectsFolders(oldComponent.props) != treePreviewSelectsFolders(component.props)) {
      _selectedId = treePreviewInitialSelection(component.props);
    }
  }

  void _handleSelect(CoreTreeNode node) => setState(() => _selectedId = node.id ?? _selectedId);

  @override
  Component build(BuildContext context) {
    final props = component.props;
    final showRoots = treePreviewShowsRoots(props);
    return _sized(
      Tree(
        // 루트 숨김을 바꾸면 새로 만든다 — 접어 둔 루트를 숨기면 트리가 비고,
        // 숨긴 루트는 다시 펼칠 행이 없다.
        key: ValueKey(showRoots),
        nodes: kTreePreviewNodes,
        showRoots: showRoots,
        selectedId: _selectedId,
        selectFolders: treePreviewSelectsFolders(props),
        onNodeSelect: _handleSelect,
        trailingBuilder: treePreviewHasTrailing(props)
            ? (context, node, {required expanded}) => _statusText(kTreePreviewStatus[node.id] ?? '')
            : null,
        treeStyle: CoreTreeStyle(rowSpacing: treePreviewRowSpacing(props)),
      ),
    );
  }
}

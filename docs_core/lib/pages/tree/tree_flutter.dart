/// Tree 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="tree/...">` 가 읽는다. 같은 이름의 Web 파일
/// (`tree_web.dart`)과 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'tree_page.dart';

/// 속성 → Widget.
///
/// 선택은 `Tree` 가 기억하지 않으므로 빌더가 `selectedId` 를 들고 있는다 —
/// Web 빌더와 같다.
FlutterPropPreviewBuilder? get propPreview =>
    (props, _) => _TreePreview(props: props);

/// 장면 이름(`tree/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'tree/anatomy': () => _sized(_trailingByLabelTree(kTreeAnatomyNodes)),
  'tree/selected': () => _sized(const Tree(nodes: kTreeSelectedNodes)),
  'tree/leading': () => _sized(_leadingTree()),
  'tree/trailing': () => _sized(_trailingByLabelTree(kTreeTrailingNodes)),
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
  'tree/related-accordion': () => const SizedBox(
    width: kTreeRelatedWidth,
    child: Accordion(
      items: [
        AccordionItem(title: '배송은 얼마나 걸리나요?', content: Text('보통 2~3일 걸려요.'), expanded: true),
        AccordionItem(title: '환불할 수 있나요?', content: Text('30일 안에 요청할 수 있어요.')),
      ],
    ),
  ),
  'tree/related-collapsible': () => SizedBox(
    width: kTreeRelatedWidth,
    child: Collapsible(
      trigger: const Text('고급 설정'),
      content: const Text('접었다 펴는 내용'),
      expanded: true,
      onExpandedChanged: (_) {},
    ),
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

/// 폭을 정한 상자. `Tree` 는 폭이 정해진 부모가 필요하다. [width] 는 logical px.
Widget _sized(Widget child, {double width = kTreePreviewWidth}) => SizedBox(width: width, child: child);

/// 위에 이름을 단 트리 여러 개를 아래로 쌓는다.
Widget _captionedTrees(List<(String, Widget)> parts) => _sized(
  Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CoreSpace.space8,
    children: [
      for (final (index, (caption, tree)) in parts.indexed) ...[
        if (index > 0) const Gap.space8(),
        Text(caption).labelSmall.onSurfaceVariant,
        tree,
      ],
    ],
  ),
);

/// 줄 끝 표시 글자.
Widget _statusText(String status) => Text(status).labelXs.bold.onWarningContainer;

/// 이름별 줄 끝 표시를 단 트리 — 구조 그림과 줄 끝 표시 장면.
Widget _trailingByLabelTree(List<CoreTreeNode> nodes) => Tree(
  nodes: nodes,
  trailingBuilder: (context, node, {required expanded}) => _statusText(kTreeStatusByLabel[node.label] ?? ''),
);

Widget _leadingTree() => Tree(
  nodes: kTreeLeadingNodes,
  leadingBuilder: (context, node, {required expanded}) =>
      Icon(treeLeadingIcon(node, expanded: expanded), iconStyle: kTreeLeadingIconStyle),
);

/// 속성으로 그리는 트리 — 선택한 노드를 기억한다.
class _TreePreview extends StatefulWidget {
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
    _selectedId = treePreviewInitialSelection(widget.props);
  }

  @override
  void didUpdateWidget(covariant _TreePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (treePreviewSelectsFolders(oldWidget.props) != treePreviewSelectsFolders(widget.props)) {
      _selectedId = treePreviewInitialSelection(widget.props);
    }
  }

  void _handleSelect(CoreTreeNode node) => setState(() => _selectedId = node.id ?? _selectedId);

  @override
  Widget build(BuildContext context) {
    final props = widget.props;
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

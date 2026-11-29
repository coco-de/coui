/// Tree 페이지 — 플레이그라운드와 장면의 노드. 순수 Dart.
///
/// 사이트(Jaspr)와 네이티브 문서 앱(Flutter)이 함께 읽는다. 미리보기는 같은
/// 폴더의 `tree_web.dart` · `tree_flutter.dart` 가 그린다. 이 폴더는
/// `tool/gen_page_registry.dart` 가 찾아 레지스트리에 싣는다.
///
/// 플레이그라운드의 속성은 생성자의 이름을 그대로 쓴다 — `selectFolders` ·
/// `trailingBuilder` · `showRoots`. `rowSpacing` 은 `treeStyle` 의 필드다.
/// 해석은 이 파일 한 곳에 두어 두 플랫폼의 그림과 코드가 같은 뜻으로 읽는다.
///
/// 노드 id 는 이 파일의 상수뿐이다. 정지 장면은 누른 결과를 보일 일이 없어
/// id 없이 `selected` 로 선택을 그린다.
library;

import 'package:coui_core/coui_core.dart';

import '../../shared/playground_spec.dart';
import '../../shared/preview_props.dart';
import '../../shared/size_spec.dart';

/// 문서 슬러그 — `docs_core/content/components/tree.md`.
const String slug = 'tree';

/// 플레이그라운드와 본문 장면의 트리 폭(logical px).
const double kTreePreviewWidth = 280;

/// 권장 · 금지 카드 안의 트리 폭(logical px).
const double kTreeCardWidth = 224;

/// 관련 컴포넌트 카드의 폭(logical px).
const double kTreeRelatedWidth = 192;

/// 플레이그라운드에서 처음 선택하는 파일 노드의 id.
const String kTreePreviewFileId = 'main';

/// `selectFolders` 를 켰을 때 처음 선택하는 폴더 노드의 id.
const String kTreePreviewFolderId = 'lib';

/// 플레이그라운드의 노드.
const List<CoreTreeNode> kTreePreviewNodes = [
  CoreTreeNode(
    id: 'project',
    label: 'my_app',
    expanded: true,
    children: [
      CoreTreeNode(
        id: kTreePreviewFolderId,
        label: 'lib',
        expanded: true,
        children: [
          CoreTreeNode(id: kTreePreviewFileId, label: 'main.dart'),
          CoreTreeNode(id: 'app', label: 'app.dart'),
        ],
      ),
      CoreTreeNode(
        id: 'test',
        label: 'test',
        children: [CoreTreeNode(id: 'app-test', label: 'app_test.dart')],
      ),
      CoreTreeNode(id: 'readme', label: 'README.md'),
    ],
  ),
];

/// 플레이그라운드의 줄 끝 표시 — 노드 id 별 글자.
const Map<String, String> kTreePreviewStatus = {kTreePreviewFileId: 'M', 'app': 'A'};

/// 정지 장면의 줄 끝 표시 — 노드 이름별 글자.
const Map<String, String> kTreeStatusByLabel = {'app.dart': 'M', 'button.dart': 'A', 'legacy.dart': 'D'};

/// 구조 그림의 노드.
const List<CoreTreeNode> kTreeAnatomyNodes = [
  CoreTreeNode(
    label: 'src',
    expanded: true,
    children: [
      CoreTreeNode(label: 'app.dart', selected: true),
      CoreTreeNode(label: 'theme.dart'),
    ],
  ),
  CoreTreeNode(label: 'README.md'),
];

/// 선택 장면의 노드.
const List<CoreTreeNode> kTreeSelectedNodes = [
  CoreTreeNode(
    label: '문서',
    expanded: true,
    children: [
      CoreTreeNode(label: '이력서.pdf', selected: true),
      CoreTreeNode(label: '자기소개서.pdf'),
    ],
  ),
  CoreTreeNode(
    label: '이미지',
    children: [CoreTreeNode(label: '사진.png')],
  ),
];

/// `leadingBuilder` 장면의 노드.
const List<CoreTreeNode> kTreeLeadingNodes = [
  CoreTreeNode(
    label: 'docs',
    expanded: true,
    children: [CoreTreeNode(label: 'guide.md')],
  ),
  CoreTreeNode(
    label: 'lib',
    expanded: true,
    children: [CoreTreeNode(label: 'main.dart')],
  ),
  CoreTreeNode(
    label: 'test',
    children: [CoreTreeNode(label: 'app_test.dart')],
  ),
];

/// `trailingBuilder` 장면의 노드.
const List<CoreTreeNode> kTreeTrailingNodes = [
  CoreTreeNode(
    label: 'src',
    expanded: true,
    children: [
      CoreTreeNode(label: 'app.dart'),
      CoreTreeNode(label: 'button.dart'),
      CoreTreeNode(label: 'legacy.dart'),
      CoreTreeNode(label: 'theme.dart'),
    ],
  ),
  CoreTreeNode(label: 'README.md'),
];

/// 행 간격 장면의 노드 — 선택 배경 둘이 붙는지 떨어지는지 보이게 이웃한 두
/// 행을 선택해 둔다.
const List<CoreTreeNode> kTreeSpacingNodes = [
  CoreTreeNode(
    label: 'lib',
    expanded: true,
    children: [
      CoreTreeNode(label: 'app.dart', selected: true),
      CoreTreeNode(label: 'theme.dart', selected: true),
    ],
  ),
];

/// 루트 숨김 장면의 노드.
const List<CoreTreeNode> kTreeWorkspaceNodes = [
  CoreTreeNode(
    label: '워크스페이스',
    expanded: true,
    children: [
      CoreTreeNode(
        label: 'lib',
        expanded: true,
        children: [CoreTreeNode(label: 'main.dart', selected: true)],
      ),
      CoreTreeNode(label: 'README.md'),
    ],
  ),
];

/// 권장 카드 — 자식을 아직 받지 않은 폴더를 `canHaveChildren` 으로 알린다.
const List<CoreTreeNode> kTreeEmptyFolderNodes = [
  CoreTreeNode(label: 'assets', canHaveChildren: true),
  CoreTreeNode(label: 'README.md'),
];

/// 금지 카드 — 자식 목록만 비어 있어 파일로 그려지는 노드.
const List<CoreTreeNode> kTreeFileLikeNodes = [
  CoreTreeNode(label: 'assets'),
  CoreTreeNode(label: 'README.md'),
];

/// `leadingBuilder` 장면의 아이콘 모양. 크기는 트리의 기본 아이콘과 같고, 두
/// 플랫폼이 같은 색이 되게 색도 적는다.
const CoreIconStyle kTreeLeadingIconStyle = CoreIconStyle(
  size: CoreIconSize.size14,
  color: CoreColor.token(CoreColors.onSurfaceVariant),
);

/// `leadingBuilder` 장면의 앞 아이콘 — builder 는 폴더 행의 아이콘도 바꾸므로
/// 가지와 파일을 함께 고른다.
IconName treeLeadingIcon(CoreTreeNode node, {required bool expanded}) {
  final isBranch = node.canHaveChildren || node.children.isNotEmpty;
  if (isBranch) return expanded ? LucideIcons.folderOpen : LucideIcons.folderClosed;
  return node.label.endsWith('.dart') ? LucideIcons.code : LucideIcons.file;
}

/// 속성의 `selectFolders`.
bool treePreviewSelectsFolders(Map<String, String> props) => previewFlag(props, 'selectFolders');

/// 속성의 `showRoots` — 없으면 켠 것.
bool treePreviewShowsRoots(Map<String, String> props) => previewFlag(props, 'showRoots', fallback: true);

/// 속성의 `trailingBuilder`.
bool treePreviewHasTrailing(Map<String, String> props) => previewFlag(props, 'trailingBuilder');

/// 속성의 `rowSpacing` — 없거나 모르는 값이면 기본값.
double treePreviewRowSpacing(Map<String, String> props) => switch (props['rowSpacing']) {
  '4' => CoreSpace.space4,
  '8' => CoreSpace.space8,
  _ => CoreTreeStyle.defaultRowSpacing,
};

/// 플레이그라운드가 처음 선택하는 노드 — 폴더 선택을 켜면 폴더다.
String treePreviewInitialSelection(Map<String, String> props) =>
    treePreviewSelectsFolders(props) ? kTreePreviewFolderId : kTreePreviewFileId;

/// 플레이그라운드. 없는 컴포넌트는 `null`.
DocsPlaygroundSpec? get playground => const DocsPlaygroundSpec(
  initial: {'rowSpacing': '0'},
  controls: [
    DocsPlaygroundFlag(label: '폴더 선택', on: {'selectFolders': 'true'}),
    DocsPlaygroundFlag(label: '줄 끝 표시', on: {'trailingBuilder': 'true'}),
    DocsPlaygroundFlag(label: '루트 숨김', on: {'showRoots': 'false'}),
    DocsPlaygroundChoice(label: 'rowSpacing', prop: 'rowSpacing', options: ['0', '4', '8'], segmented: true),
  ],
  code: _treeCode,
);

/// 크기 표. 크기 축이 없는 컴포넌트는 `null` — `CoreTreeStyle` 에는
/// `defaultsBySize` 가 없다.
DocsSizeSpec Function()? get sizeSpec => null;

/// 두 플랫폼이 같이 쓰는 코드 — 생성자와 `Text` 체인이 같다.
String _treeCode(Map<String, String> props, String? label) {
  final spacing = treePreviewRowSpacing(props);
  final lines = [
    'nodes: nodes,',
    'selectedId: selectedId,',
    'onNodeSelect: (node) => setState(() => selectedId = node.id),',
    if (treePreviewSelectsFolders(props)) 'selectFolders: true,',
    if (!treePreviewShowsRoots(props)) 'showRoots: false,',
    if (treePreviewHasTrailing(props)) ...[
      'trailingBuilder: (context, node, {required expanded}) =>',
      "    Text(statusById[node.id] ?? '').labelXs.bold.onWarningContainer,",
    ],
    if (spacing != CoreTreeStyle.defaultRowSpacing)
      'treeStyle: const CoreTreeStyle(rowSpacing: CoreSpace.space${spacing.toInt()}),',
  ];
  return 'Tree(\n${lines.map((l) => '  $l').join('\n')}\n)';
}

---
title: Tree
description: 계층적 데이터를 트리 구조로 표시하고 탐색하는 컴포넌트
category: layout
platforms: [flutter, web]
related: [accordion, menu, collapsible]
tags: [tree, hierarchy, navigation, file-explorer]
template: v2
source: layout/tree
---

# Tree

파일 탐색기나 조직도처럼 계층적 데이터를 트리 구조로 표시하는 컴포넌트입니다.

<a id="live-preview"></a>

## 플레이그라운드

폴더 선택, 줄 끝 표시, 루트 숨김, 행 간격을 바꿔 보며 트리를 확인하고, 만들어진 코드를 복사하세요. 미리보기에서 폴더를 펼치고 접을 수 있고, 파일을 누르면 선택이 옮겨 갑니다.

<Playground component="tree" />

`Tree`는 선택을 기억하지 않습니다. 미리보기는 `onNodeSelect`에서 `selectedId`를 바꿔 다시 그립니다. 코드의 `nodes`는 노드 목록이고, `selectedId`와 `statusById`(노드 `id`마다의 표시 글자를 담은 `Map`)는 앱이 가진 값입니다.

- **폴더 선택**을 켜면 `lib` 폴더가 선택된 채로 시작합니다. 이때 폴더 행을 누르면 선택만 하고, 펼치기와 접기는 셰브론이 맡습니다. 웹에서는 셰브론을 누르면 행도 함께 눌립니다([알려진 제약](#알려진-제약)).
- **루트 숨김**을 바꾸면 미리보기를 처음 펼침 상태로 다시 만듭니다.

## 구조

`Tree`는 지금 보이는 노드를 위에서 아래로 한 행씩 놓습니다.

<Anatomy demo="tree/anatomy">
<AnatomyItem part="container" name="Container">

보이는 행을 쌓은 목록입니다. 목록 상자에는 배경, 테두리, 안쪽 여백이 없습니다.

</AnatomyItem>
<AnatomyItem select="[aria-level='2']" side="right" name="row">

노드 하나의 행입니다. 최소 높이 28, 좌우 안쪽 여백 6, 모서리 6이고, 깊이마다 왼쪽을 18씩 더 들여 씁니다. 선택된 행은 `surfaceContainerHigh` 배경을 받습니다.

</AnatomyItem>
<AnatomyItem part="leading" side="top" name="chevron">

가지 행에 있는 12 크기의 `LucideIcons.chevronRight`입니다. 펼치면 90도 돕니다. 자식이 없는 행은 같은 폭을 비워 두어 형제 행과 줄이 맞습니다.

</AnatomyItem>
<AnatomyItem select="[aria-level='2'] span + span + span" side="left" name="icon">

14 크기의 아이콘입니다. 접힌 가지는 `folderClosed`, 펼친 가지는 `folderOpen`, 나머지는 `file`입니다. `leadingBuilder`를 주면 그 내용이 대신합니다.

</AnatomyItem>
<AnatomyItem part="label" side="top" name="label">

노드의 `label`입니다. 한 줄로 그리고 넘치면 말줄임합니다. 글자는 `codeSm`이고, 평소에는 `onSurfaceVariant`, 선택하면 `onSurface`입니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=trailing]" side="top" name="trailing">

행 끝에 놓는 내용입니다. `trailingBuilder`를 주면 이름이 남은 폭을 차지해 이 내용이 줄 끝에 맞춰집니다.

</AnatomyItem>
</Anatomy>

<a id="기본-사용법-basic-usage"></a>

## 노드 데이터

트리는 `CoreTreeNode` 목록으로 만듭니다. 두 플랫폼이 같은 타입을 씁니다.

```dart
Tree(
  nodes: const [
    CoreTreeNode(
      label: '문서',
      expanded: true,
      children: [
        CoreTreeNode(label: '이력서.pdf'),
        CoreTreeNode(label: '자기소개서.pdf'),
      ],
    ),
    CoreTreeNode(
      label: '이미지',
      children: [
        CoreTreeNode(label: '사진.png'),
      ],
    ),
    CoreTreeNode(label: 'README.md'),
  ],
  onNodeSelect: (node) => print('selected: ${node.label}'),
  onNodeToggle: (node) => print('toggled: ${node.label}'),
)
```

| 구분 | 조건 |
| --- | --- |
| 가지(폴더) | `children`이 비어 있지 않거나 `canHaveChildren: true`입니다. |
| 잎(파일) | 그 밖의 노드입니다. `children: []`만으로는 파일과 빈 폴더를 구분하지 못합니다. |

`id`는 노드를 가리키는 안정적인 이름입니다. `selectedId`, 이름 바꾸기 명령, 끌어서 옮기기, 파일 놓기가 이 값을 씁니다. 한 트리 안에서 겹치지 않아야 합니다.

- `id`가 있으면 형제를 더하거나 순서를 바꿔도 폴더의 펼침 상태가 유지되고, Flutter 행의 `Key` 값도 그대로입니다.
- `id`가 없으면 깊이, 형제 순번, 이름으로 노드를 구분합니다. 순서가 바뀌면 펼침 상태가 따라가지 않습니다. 부모가 달라도 이 셋이 같은 가지(예: 두 폴더의 첫 자식인 `src`)는 펼침 상태와 늦게 불러온 자식을 함께 씁니다.

`Tree`는 `nodes`를 고치지 않습니다. 이름 바꾸기, 이동, 삭제는 앱이 데이터를 바꾼 뒤 새 목록을 넘깁니다. 같은 `List` 객체의 안쪽만 고치면 Flutter의 가상 목록은 행 목록을 다시 계산하지 않고, 두 플랫폼 모두 펼쳐진 가지의 자식 불러오기를 다시 확인하지 않습니다.

## 펼치기와 접기

기본(`expansionControlled: false`)에서는 트리가 펼침 상태를 직접 가집니다. 처음 마운트할 때 `children`으로 넘긴 모든 노드의 `expanded`를 한 번 읽습니다.

- 그 뒤에 `expanded` 값만 바꿔 넘겨도 읽지 않습니다.
- 마운트한 뒤에 새로 더한 노드와 `loadChildren`으로 받은 노드는 `expanded: true`여도 접힌 채로 나타납니다.
- `onNodeToggle`은 사용자가 가지를 펼치거나 접을 때마다 불립니다. 이때 받는 노드는 넘긴 데이터 그대로라, `node.expanded`는 지금 화면의 상태가 아닙니다.

펼침 상태를 앱이 가지려면 `expansionControlled: true`를 줍니다. 트리는 매 빌드마다 `CoreTreeNode.expanded`를 따르고 상태를 저장하지 않습니다. 사용자가 누르면 `onNodeToggle`만 부르므로, 앱이 값을 뒤집어 새 목록을 넘겨야 화면이 바뀝니다. 이 모드에서 `node.expanded`는 누르기 전의 값입니다.

```dart
// openIds 는 앱이 가진 Set<String> 상태입니다.
Tree(
  nodes: [
    CoreTreeNode(
      id: 'src',
      label: 'src',
      expanded: openIds.contains('src'),
      children: const [CoreTreeNode(id: 'main', label: 'main.dart')],
    ),
  ],
  expansionControlled: true,
  onNodeToggle: (node) => setState(() {
    if (node.expanded) {
      openIds.remove(node.id);
    } else {
      openIds.add(node.id!);
    }
  }),
)
```

<a id="동작-스펙-behavior"></a>

## 상태

<Preview demo="tree/selected" />

| 상태 | 모습 |
| --- | --- |
| 기본 | 행 배경이 없습니다. 이름과 폴더 아이콘은 `onSurfaceVariant`, 파일 아이콘과 셰브론은 `onSurfaceSubtle`입니다. |
| 선택 | 행 배경이 불투명한 `surfaceContainerHigh`이고 이름만 `onSurface`가 됩니다. 폴더 아이콘, 파일 아이콘, 셰브론의 색은 그대로입니다. |
| 펼침 | 셰브론이 90도 돌고, 기본 폴더 아이콘이 `folderOpen`이 됩니다. |
| Hover | 기본 배경 변화는 없습니다. `nodeHoverColor`를 줄 때만 배경이 생깁니다. |
| 포커스 | 행이 포커스 링을 그립니다. 어떤 행이 포커스를 받는지는 [접근성](#키보드)에 있습니다. |
| 끌어 놓을 자리 | `onNodeDrop`을 쓸 때 폴더 행은 `primary` 10% 배경, 잎 행은 위쪽에 2px `primary` 선을 받습니다. |

트리 전체나 노드 하나를 비활성으로 만드는 속성은 없습니다.

### 인터랙션

행을 눌렀을 때의 동작은 노드의 종류와 속성에 따라 정해집니다.

| 누른 행 | 설정 | 동작 |
| --- | --- | --- |
| 잎 | `onNodeSelect`가 있음 | `onNodeSelect`를 부릅니다. |
| 잎 | `onNodeSelect`가 없음 | 아무것도 부르지 않습니다. |
| 가지 | 기본 | 펼치거나 접고 `onNodeToggle`을 부릅니다. `onNodeSelect`는 부르지 않습니다. |
| 가지 | `selectFolders: true` | `onNodeSelect`만 부릅니다. 펼치기와 접기는 셰브론이 맡습니다. `onNodeSelect`가 없으면 행 누름은 아무 일도 하지 않습니다. 웹에서는 셰브론을 눌러도 행 누름이 함께 일어납니다. |
| 가지 | `selectFolders: true` + `toggleFoldersOnSelect: true` | `onNodeSelect`를 부른 뒤 펼치거나 접습니다. Flutter의 셰브론은 펼치기와 접기만 합니다. |

`toggleFoldersOnSelect`는 `selectFolders` 없이 주면 달라지는 것이 없습니다. 폴더를 선택 대상으로 삼으면서 행 전체로 여닫는 IDE 파일 트리처럼 만들 때 둘을 함께 켭니다. 웹에서 자식 불러오기에 실패한 행은 누르면 위 동작 대신 [다시 불러옵니다](#자식-늦게-불러오기).

### 선택

`Tree`는 선택 상태를 저장하지 않습니다. 행을 눌러도 앱이 데이터를 바꾸기 전까지 강조는 옮겨 가지 않습니다.

| `selectedId` | 강조되는 행 |
| --- | --- |
| `null`(기본) | `selected: true`인 노드. 여러 개일 수 있습니다. |
| 값이 있음 | `id`가 같은 노드. `CoreTreeNode.selected`는 보지 않고, `id`가 없는 노드는 선택되지 않습니다. 늦게 불러온 자식에도 적용됩니다. |

```dart
Tree(
  nodes: nodes,
  selectedId: selectedId,
  selectFolders: true,
  toggleFoldersOnSelect: true,
  onNodeSelect: (node) => setState(() => selectedId = node.id),
)
```

## 자식 늦게 불러오기

아직 자식을 받지 않은 폴더는 `canHaveChildren: true`로 선언하고, `loadChildren`으로 자식을 돌려줍니다.

```dart
Tree(
  nodes: const [CoreTreeNode(id: 'src', label: 'src', canHaveChildren: true)],
  loadChildren: (node) => repository.children(node.id!),
  selectFolders: true,
  onNodeSelect: (node) => select(node.id!),
)
```

| 시점 | 동작 |
| --- | --- |
| 가지를 펼칠 때 | `children`이 비어 있고 아직 받은 적이 없으면 `loadChildren`을 부릅니다. 불러오는 중에는 같은 가지를 다시 부르지 않습니다. |
| 처음부터 펼친 가지 | 마운트한 직후에 불러옵니다. 접힌 가지 안의 가지는 [알려진 제약](#알려진-제약)을 보세요. |
| 성공 | 빈 목록이어도 결과를 보관해 다시 요청하지 않습니다. 빈 가지도 계속 펼치고 접을 수 있습니다. |
| 실패 | 가지는 열린 채 오류를 보이고, 다시 시도할 수 있습니다. |
| `nodes`에 새 목록을 넘길 때 | 펼쳐져 있고 아직 자식을 받지 못한 가지를 다시 확인해, 실패한 가지는 다시 요청합니다. 빌드할 때마다 목록을 새로 만드는 코드에서는 부모를 다시 그릴 때마다 실패한 요청이 다시 나갑니다. |

받은 자식은 트리가 살아 있는 동안 보관합니다. 내용을 갱신하려면 노드의 `children`을 채워 넘기거나(보관한 값보다 먼저 씁니다), 트리의 `key`를 바꿔 새로 만듭니다. `children`을 다시 빈 목록으로 넘기면 보관한 값이 다시 보입니다.

불러오는 줄과 오류 줄이 놓이는 자리는 두 플랫폼이 다릅니다.

| | Flutter | Jaspr Web |
| --- | --- | --- |
| 불러오는 중 | 가지 아래에 한 단계 들여 쓴 별도 줄 | 가지 행 안, 이름 뒤 |
| 실패 | 가지 아래의 별도 줄. 그 줄을 누르면 다시 시도합니다. | 가지 행 안. 그 행을 누르면(클릭, `Enter`, `Space`) 선택이나 펼침 대신 다시 시도합니다. |

기본 불러오기 줄은 현재 언어의 로딩 문구를 글자로 보여 줍니다. 기본 오류 문구는 `Unable to load · Retry`입니다. `loadingBuilder`와 `errorBuilder`로 바꿉니다. `errorBuilder`의 내용은 다시 시도하는 누름 영역 안에 놓이므로 그 안에 버튼을 따로 두지 않습니다.

```dart
Tree(
  nodes: nodes,
  loadChildren: (node) => repository.children(node.id!),
  loadingBuilder: (context, node) =>
      const Text('불러오는 중').bodySmall.onSurfaceVariant,
  errorBuilder: (context, node, error) =>
      const Text('불러오지 못했어요. 눌러서 다시 시도하세요.').bodySmall.onSurfaceVariant,
)
```

## 행 내용

### 앞 아이콘 바꾸기

<Preview demo="tree/leading" />

`leadingBuilder`는 노드와 펼침 여부를 받아 이름 앞의 내용을 그립니다. 파일 아이콘뿐 아니라 폴더 아이콘도 바꾸므로 가지와 잎을 함께 처리합니다. 셰브론은 그대로 남습니다.

`treeStyle`의 아이콘 크기는 builder의 내용에 적용되지 않습니다. 색도 플랫폼마다 다르게 물려받으므로, 두 플랫폼을 같게 그리려면 크기와 색을 직접 적습니다.

```dart
Tree(
  nodes: nodes,
  leadingBuilder: (context, node, {required expanded}) {
    final isBranch = node.canHaveChildren || node.children.isNotEmpty;
    return Icon(
      !isBranch
          ? (node.label.endsWith('.dart') ? LucideIcons.code : LucideIcons.file)
          : expanded
          ? LucideIcons.folderOpen
          : LucideIcons.folderClosed,
      iconStyle: const CoreIconStyle(
        size: CoreIconSize.size14,
        color: CoreColor.token(CoreColors.onSurfaceVariant),
      ),
    );
  },
)
```

### 줄 끝 요소

<Preview demo="tree/trailing" />

`trailingBuilder`를 주면 이름이 남은 폭을 모두 차지해(길면 말줄임) 내용이 줄 끝에 맞춰지고, 이름과 내용 사이에는 `labelGapStyle` 간격이 놓입니다. builder는 모든 행에서 불리므로, 표시가 없는 행에는 빈 내용을 돌려줍니다. 깃 변경 표시(M · A · D)처럼 어떤 색과 글자를 쓸지는 제품마다 다르므로 스타일 필드가 없습니다. `Text(...)` 체인으로 직접 그립니다.

```dart
// statusById 는 앱이 가진 Map<String, String> 입니다.
Tree(
  nodes: nodes,
  trailingBuilder: (context, node, {required expanded}) =>
      Text(statusById[node.id] ?? '').labelXs.bold.onWarningContainer,
)
```

## 이름 바꾸기

`onNodeRename`을 주면 행의 이름을 제자리에서 바꿀 수 있습니다. 행을 더블클릭하거나 행에 포커스가 있을 때 `F2`를 누르면 이름 자리가 현재 이름이 든 입력칸으로 바뀝니다. `canRenameNode`가 `false`를 돌려주는 행은 바꿀 수 없습니다.

| 항목 | 동작 |
| --- | --- |
| 처음 선택 범위 | 잎은 마지막 점 앞까지(`main.dart`에서 `main`) 선택합니다. 가지, 점이 없는 이름, `.gitignore`처럼 점이 첫 글자뿐인 이름은 전체를 선택합니다. |
| 확정 | `Enter`를 누르거나, 입력칸 밖을 누르거나, 포커스가 빠지면 확정합니다. |
| 취소 | `Esc`를 누릅니다. |
| 알리는 값 | 앞뒤 공백을 다듬은 이름이 비었거나 그대로면 부르지 않습니다(`CoreTreeRenameRules.committedLabel`). 콜백은 편집을 시작할 때의 노드와 새 이름을 받습니다. |
| 반영 | 트리는 이름을 바꾸지 않습니다. 앱이 데이터를 바꾸고 새 목록을 넘깁니다. |
| 동시에 편집 | 입력칸은 한 번에 하나입니다. 다른 행에서 시작하면 열려 있던 편집은 입력한 값으로 끝납니다. |

더블클릭의 첫 클릭은 기다리지 않고 평소대로 동작하고(선택, 펼침), 두 번째 클릭만 이름 바꾸기로 갑니다. 그래서 한 번 클릭이 느려지지 않습니다. 이름을 바꾸는 동안 그 행은 누름과 끌기를 받지 않고 맥락 메뉴도 없으며, 입력칸의 키 입력은 트리의 키 조작으로 넘어가지 않습니다.

키보드 조작이 행 밖에 있는 화면(자기 커서를 움직이고 행에는 포커스를 주지 않는 IDE 탐색기 등)은 행의 `F2`를 쓸 수 없습니다. 이때는 `CoreTreeController`를 넘기고 `startRename(노드 id)`를 부릅니다. 그 행이 더블클릭이나 `F2`와 똑같이 열립니다. `onNodeRename`이 없거나, `canRenameNode`가 거부하거나, 보이는 행이 아니면(없는 `id`, 접힌 조상) 아무 일도 하지 않습니다. 다 쓴 컨트롤러는 `dispose()`합니다.

```dart
// controller 는 State 가 가진 CoreTreeController() 입니다.
Tree(
  nodes: nodes,
  controller: controller,
  onNodeRename: (node, label) => rename(node.id!, label),
  canRenameNode: (node) => node.id != 'root',
)
```

```dart
controller.startRename('main');
```

## 행 메뉴

`nodeContextMenu`는 노드마다 `CoreMenuItem` 목록을 돌려줍니다. 행을 우클릭하거나 터치 화면에서 길게 누르면 [ContextMenu](/components/context-menu)가 포인터 위치에 열립니다. 포커스가 있는 행에서 컨텍스트 메뉴 키나 `Shift+F10`을 눌러도 열립니다.

- 메뉴를 여는 동작은 행을 선택하지도 펼치지도 않습니다.
- 빈 목록을 돌려준 노드와 이름을 바꾸는 행에는 메뉴가 없습니다.
- 이 함수는 트리를 그릴 때 보이는 행마다 부르므로, 오래 걸리는 일은 넣지 않습니다.
- "이름 바꾸기" 항목은 `CoreTreeController`의 `startRename(node.id!)`로 잇습니다.

```dart
Tree(
  nodes: nodes,
  controller: controller,
  onNodeRename: (node, label) => rename(node.id!, label),
  nodeContextMenu: (node) => [
    CoreMenuItem.action(
      '이름 바꾸기',
      onPressed: () => controller.startRename(node.id!),
    ),
  ],
)
```

## 끌어서 옮기기

트리는 옮기려는 뜻만 알려 줍니다. CoUI의 `DragScope` · `DragItem` · `DropZone`이 포인터와 키보드 입력, 끌기 표시를 맡고, 데이터 이동, 권한과 이름 충돌 검사, 새 목록 전달은 앱이 맡습니다. 알려 받는 방식은 둘입니다.

| | `onNodeDrop` | `onNodePlace` |
| --- | --- | --- |
| 받는 값 | 옮기는 노드와 대상 폴더 | 옮기는 노드와 `CoreTreeDropTarget`(기준 행, 대상 폴더, 앞 · 안 · 뒤, 깊이) |
| 놓을 수 있는 자리 | 폴더 행. 잎 행에 놓으면 그 잎의 부모 폴더가 대상입니다. | 행의 앞과 뒤, 폴더의 안 |
| 앱이 더하는 거부 조건 | `canDrop` | `canPlace` |
| 끄는 동안의 표시 | 끌리는 행은 포인터를 따라오지 않고, 놓을 자리만 강조합니다. | 끌리는 행의 복사본이 포인터를 따라가고, 원래 행은 숨깁니다. 뒤의 행이 밀려 자리를 비우고 2px 선이 놓일 곳을 보입니다. |

- `id`가 있는 노드만 끌 수 있습니다. `canDragNode`가 `false`인 노드(예: 작업 공간 루트)는 끌 수 없지만 놓을 대상은 될 수 있습니다.
- 대상 폴더는 `canHaveChildren: true`이거나 `children`이 있는 노드입니다. 자기 자신과 자기 아래의 노드(늦게 불러온 자식 포함)는 거부합니다.
- 지금 있는 폴더에 다시 놓는 것은 거르지 않으므로 앱에서 확인합니다.
- 두 콜백을 함께 주면 `onNodePlace`만 씁니다. 이때 `canDrop`은 보지 않습니다.

```dart
// move 와 lockedIds 는 앱의 함수와 값입니다.
Tree(
  nodes: nodes,
  onNodeDrop: (source, directory) => move(source.id!, into: directory.id!),
  canDrop: (source, directory) => !lockedIds.contains(source.id),
)
```

`onNodePlace`는 행 높이의 위쪽 4분의 1을 앞, 아래쪽 4분의 1을 뒤로 봅니다. 가운데는 폴더면 안(첫 자식), 잎이면 위 절반이 앞, 아래 절반이 뒤입니다. 부모가 없는 최상위 행에는 앞과 뒤가 없고 폴더의 안에만 놓을 수 있습니다. 최상위에서도 순서를 바꾸려면 `id`를 가진 루트 노드 하나로 감싸고 `showRoots: false`로 숨깁니다.

```dart
// items, place, lockedIds 는 앱의 값과 함수입니다.
Tree(
  nodes: [
    CoreTreeNode(id: 'root', label: 'root', expanded: true, children: items),
  ],
  showRoots: false,
  onNodePlace: (source, target) => place(
    source.id!,
    anchor: target.anchor.id!,
    directory: target.directory.id!,
    position: target.position,
  ),
  canPlace: (source, target) => !lockedIds.contains(target.directory.id),
  canDragNode: (node) => !lockedIds.contains(node.id),
)
```

### 운영체제에서 파일 놓기

`onFilesDroppedOnNode`는 운영체제에서 끌어 온 파일과 대상 폴더를, `onFilesPlaced`는 파일과 `CoreTreeDropTarget`을 알려 줍니다. 둘 다 주면 `onFilesPlaced`만 부릅니다.

- 놓을 수 있는 곳은 `id`가 있는 폴더 행과, 부모 폴더가 있는 `id`가 있는 잎 행입니다. 부모가 없는 최상위 잎 행은 대상이 아닙니다.
- 트리는 파일 내용을 읽거나 저장하지 않습니다.
- `canDrop`과 `canPlace`는 파일 놓기에 쓰지 않으므로 앱에서 확인합니다.
- 파일 타입은 플랫폼마다 다릅니다. Flutter는 `List<XFile>`, Jaspr Web은 `web.FileList`를 받습니다. 웹은 놓은 폴더 안의 파일을 펼쳐 한 목록으로 넘기고, Flutter는 폴더 항목을 넘기지 않습니다.

```dart
// upload 는 앱의 함수입니다. files 의 타입은 플랫폼마다 다릅니다.
Tree(
  nodes: nodes,
  onFilesDroppedOnNode: (files, directory) => upload(files, directory.id!),
)
```

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

### 언제 쓰나

- 파일 탐색기처럼 폴더와 파일의 계층을 보여 줄 때
- 조직도, 카테고리 분류처럼 부모와 자식 관계의 데이터를 탐색할 때
- 부모와 자식 노드의 펼침, 선택, 늦게 불러오기, 이름 바꾸기가 필요할 때

`Tree`는 파일 이동이나 이름 저장을 직접 하지 않고, 앱의 콜백에 뜻을 전달합니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 컴포넌트 |
| --- | --- |
| 정해진 수의 콘텐츠 섹션을 묶어 접고 펼칠 때 | [Accordion](/components/accordion) |
| 한 영역만 접고 펼칠 때 | [Collapsible](/components/collapsible) |
| 계층 없이 명령이나 이동 항목을 나열할 때 | [Menu](/components/menu) |
| 계층 없는 목록의 순서를 바꿀 때 | [Sortable](/components/sortable) |

### 지킬 것

<a id="do"></a>
<a id="dont"></a>

<Cards columns="2">
<Card demo="tree/do-empty-folder" tone="do" eyebrow="이렇게 하세요">

비어 있거나 아직 자식을 받지 않은 폴더는 `canHaveChildren: true`로 선언합니다.

</Card>
<Card demo="tree/dont-empty-folder" tone="dont" eyebrow="이렇게 하지 마세요">

`children: []`만 두지 않습니다. `assets`가 파일로 그려지고 펼칠 수 없습니다.

</Card>
<Card tone="do" eyebrow="이렇게 하세요">

잎 행을 누를 수 있게 하려면 `onNodeSelect`를 줍니다. 그 행은 클릭 커서와 포커스 링을 갖고, 누르면 콜백을 부릅니다. Hover 배경은 `nodeHoverColor`로 따로 정합니다.

</Card>
<Card tone="dont" eyebrow="이렇게 하지 마세요">

`onNodeSelect` 없이 잎 행의 누름 반응을 기대하지 않습니다. Flutter는 누를 수 없는 내용으로 그려 포커스도 주지 않습니다(이름을 바꿀 수 있는 행은 제외). 웹은 키보드로 읽을 수 있게 포커스는 주지만 누름 반응과 클릭 커서가 없습니다.

</Card>
<Card tone="do" eyebrow="이렇게 하세요">

`expanded`는 기본 모드에서 처음 값입니다. 사용자가 펼치고 접는 것을 앱에서도 알아야 하면 `onNodeToggle`로 받습니다.

</Card>
<Card tone="dont" eyebrow="이렇게 하지 마세요">

기본 모드에서 `expanded`만 바꾼 `nodes`를 넘기고 트리가 따라 펼쳐지길 기대하지 않습니다. 화면은 이전 상태로 남습니다. 따라오게 하려면 `expansionControlled: true`를 씁니다.

</Card>
<Card tone="do" eyebrow="이렇게 하세요">

순서가 바뀌거나 늘고 주는 데이터에는 겹치지 않는 `id`를 줍니다.

</Card>
<Card tone="dont" eyebrow="이렇게 하지 마세요">

두 노드에 같은 `id`를 주지 않습니다. 펼침 상태를 함께 쓰고, 선택과 옮기기 대상을 구분할 수 없습니다.

</Card>
</Cards>

## 배치

`Tree`는 부모의 폭을 채우고, 높이는 보이는 행만큼입니다. 가상 목록을 켜지 않으면 스스로 스크롤하지 않으므로, 긴 트리는 스크롤 영역 안에 둡니다. Flutter에서는 폭이 정해진 부모가 필요합니다. `Row` 안에 둘 때는 `Expanded`나 폭을 정한 상자로 감쌉니다.

이름은 한 줄로 그리고 넘치면 말줄임합니다. 좁은 폭에서도 줄을 바꾸지 않습니다.

### 작업 공간 루트와 행 간격

<Preview demo="tree/show-roots" />

앱 헤더에 이미 작업 공간 이름이 있으면 중복되는 루트 행을 숨길 수 있습니다. `showRoots: false`는 펼쳐진 루트의 자식을 화면의 최상위로 올립니다. 내부의 부모 관계는 유지되어, 숨긴 루트도 파일 놓기와 앞 · 뒤 삽입의 부모가 됩니다.

숨긴 루트의 자식은 루트가 펼쳐져 있을 때만 보입니다. 사용자가 누를 행이 없으므로 루트에 `expanded: true`를 줍니다. 펼침 상태를 정하는 방식은 다른 노드와 같아서, 기본 모드에서는 처음 값만 읽고 `expansionControlled: true`에서는 매번 따릅니다. 기본 모드에서 사용자가 접어 둔 루트를 나중에 숨기면 그 루트의 자식은 보이지 않습니다. 숨긴 루트가 자식이 없는 잎이면 그 노드는 어디에도 나타나지 않습니다.

<Preview demo="tree/row-spacing" />

`rowSpacing`은 선택 배경과 hover 배경의 바깥에 두는 간격입니다. 기본값 0은 행을 붙여 그립니다.

```dart
Tree(
  nodes: [
    CoreTreeNode(
      id: 'root',
      label: '워크스페이스',
      expanded: true,
      children: files,
    ),
  ],
  showRoots: false,
  treeStyle: const CoreTreeStyle(rowSpacing: CoreSpace.space8),
  virtualRowHeight: CoreTreeStyle.defaultNodeMinHeight,
  virtualViewportHeight: 480,
)
```

### 긴 목록

`virtualRowHeight`와 `virtualViewportHeight`를 **함께** 주면 그 높이의 창 안에 보이는 행 위주로만 그립니다. 하나만 주거나 0 이하를 주면 assert에 걸립니다.

| 항목 | 동작 |
| --- | --- |
| `virtualRowHeight` | `rowSpacing`을 뺀 행 높이를 넘깁니다. 기본 행은 28(`CoreTreeStyle.defaultNodeMinHeight`)입니다. 밀도를 바꿔도 이 값은 그대로입니다. |
| Flutter | 각 행의 높이를 `virtualRowHeight`로 맞춥니다. 스크롤 위치를 다루려면 `scrollController`를 넘깁니다. `onNodeDrop`이나 `onNodePlace`를 쓰면 마우스 끌기는 스크롤에 쓰지 않고, 휠 · 트랙패드 · 터치 스크롤은 그대로입니다. |
| Jaspr Web | 행의 높이를 `virtualRowHeight`로 맞추지는 않고, 보이는 범위와 스크롤 위치 계산, 끌어 놓을 때 비우는 자리의 높이에 씁니다. 실제 행 높이와 같은 값을 넘겨야 위치가 어긋나지 않습니다. `nodeMinHeight`나 위아래 여백을 바꾸면 이 값도 함께 바꿉니다. |

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

`Tree`의 겉모습(색, 크기, 간격)과 안쪽 부품의 스타일은 `treeStyle`(`CoreTreeStyle`) 하나로 바꿉니다. 앱 전체의 기본값은 `CoreComponentTheme.tree`에 둡니다.

<a id="시맨틱-vs-스타일"></a>

### 파라미터와 스타일

- **내용과 동작**은 위젯 속성으로 직접 넘깁니다(`nodes`, `onNodeSelect`, `onNodeToggle`, `selectFolders` 등).
- **겉모습**은 `CoreTreeStyle`에 담습니다. 행(`nodeBackgroundColor`, `nodeSelectedColor`, `nodeHoverColor`, `nodePadding`, `nodeMinHeight`, `rowSpacing`, `indent`, `borderRadius`), 들여쓰기 선(`indentLineColor`, `indentLineThickness`), 글자와 아이콘(`nodeTextStyle`, `nodeSelectedTextStyle`, `iconStyle`, `leafIconStyle`, `chevronIconStyle`)을 여기서 정합니다. 전체 필드는 [API](#coretreestyle-필드)의 표에 있습니다.

<Split>

<Code language="dart" title="트리 하나만 바꾸기">
Tree(
  nodes: nodes,
  treeStyle: const CoreTreeStyle(
    indent: CoreSpace.space24,
    nodeHoverColor: CoreColor.token(CoreColors.surfaceContainer),
    leafIconStyle: CoreIconStyle(color: CoreColor.token(CoreColors.primary)),
  ),
)
</Code>

<Code language="dart" title="앱 전체 기본값 바꾸기">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: const CoreComponentTheme(
    tree: CoreTreeTheme(
      style: CoreTreeStyle(
        indent: CoreSpace.space24,
        nodeHoverColor: CoreColor.token(CoreColors.surfaceContainer),
      ),
    ),
  ),
)
</Code>

</Split>

<a id="resolve-chain"></a>

### 값이 정해지는 순서

뒤로 갈수록 우선합니다.

```text
CoreTreeStyle.defaultX              // 디자인 시스템 기본값
  → CoreComponentTheme.tree.style   // 앱 전체
  → treeStyle                       // 인스턴스
```

안쪽 부품의 스타일(`nodeTextStyle`, `nodeSelectedTextStyle`, `iconStyle`, `leafIconStyle`, `chevronIconStyle`)은 트리의 기본값 위에 필드 단위로 합칩니다. 예를 들어 `chevronIconStyle`에 색만 주면 크기는 기본값이 남고, `nodeTextStyle`에 색만 주면 글자 역할은 `codeSm`이 남습니다. 아이콘은 `Icon`이 받은 값을 자기 기본값 · 아이콘 테마 위에 한 번 더 합칩니다. 아이콘 테마의 색이 닿는 방식은 [플랫폼마다 다릅니다](#플랫폼-차이).

### 기본값

| 부분 | 기본값 |
| --- | --- |
| 행 높이 | 최소 28(`nodeMinHeight`). 글자 줄 높이에 위아래 여백을 더한 값이 이보다 크면 그만큼 늘어납니다. |
| 행 안쪽 여백 | 좌우 6, 위아래 0 |
| 들여쓰기 | 깊이마다 18 |
| 행 간격 | 0 |
| 모서리 | 6 |
| 행 배경 | 선택하면 `surfaceContainerHigh`. 평소 배경과 hover 배경은 없습니다. |
| 이름 | `codeSm`(고정폭 12, 줄 높이 21). `onSurfaceVariant`, 선택하면 `onSurface` |
| 폴더 아이콘 | 14, `onSurfaceVariant` |
| 파일 아이콘 | 14, `onSurfaceSubtle` |
| 셰브론 | 12, `onSurfaceSubtle`. 선택해도 같은 색입니다. 잎 행은 셰브론 폭만큼 자리를 비웁니다. |
| 셰브론과 아이콘, 아이콘과 이름 사이 | 각각 6 |
| 놓을 자리 표시 | 폴더 배경 `primary` 10%, 선 2px `primary` |

- 밀도(compact · spacious)는 여백, 들여쓰기, 간격에 적용됩니다. 행의 최소 높이와 잎 행이 비워 두는 셰브론 폭은 밀도로 바뀌지 않습니다.
- `iconStyle`의 `size`는 폴더와 파일 아이콘에 적용되고 셰브론 크기는 바꾸지 않습니다. `iconStyle`의 `color`는 폴더와 파일에 함께 적용됩니다. 파일 아이콘만 바꾸려면 `leafIconStyle`을, 셰브론은 `chevronIconStyle`을 씁니다.
- `indentLineColor`를 주면 웹은 깊이 1 이상인 행의 왼쪽 가장자리에 선을 그립니다(기본 두께 1). Flutter는 그리지 않습니다.

### 애니메이션

가지의 셰브론은 `CoreDuration.fast`(150ms) 동안 돕니다. `transitionDuration`으로 바꿉니다. Flutter는 `AnimatedRotation`, 웹은 `transition-transform`이 같은 시간을 씁니다.

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

이미 만든 `Tree` 인스턴스에 스타일을 빠르게 덧붙이고 싶다면 `withStyle` 체인을 쓸 수 있습니다. 생성자의 `treeStyle` 인자와 같게 동작하고, 같은 필드는 나중에 준 값이 이깁니다. `.radius4`처럼 Core 토큰 상수 이름과 똑같은 getter도 있습니다. `withStyle`을 한 번 더 줄인 것으로, 이름이 곧 값이라(`.radius4`는 `CoreRadius.radius4`) 어느 컴포넌트에서 써도 뜻이 갈리지 않습니다. `Tree`에서는 행의 모서리(`borderRadius`)를 정합니다.

<Preview component="tree" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class TreeChainExample extends StatelessWidget {
  const TreeChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Tree(
          nodes: [
            CoreTreeNode(
              label: '문서',
              expanded: true,
              children: [
                CoreTreeNode(label: '이력서.pdf'),
                CoreTreeNode(label: '자기소개서.pdf'),
              ],
            ),
            CoreTreeNode(
              label: '이미지',
              children: [
                CoreTreeNode(label: '사진.png'),
                CoreTreeNode(label: '배너.jpg'),
              ],
            ),
            CoreTreeNode(label: 'README.md'),
          ],
        )
        .withStyle(
          const CoreTreeStyle(
            nodeBackgroundColor: CoreColor.token(CoreColors.surfaceContainer),
            nodePadding: CoreEdgeInsets.symmetric(
              horizontal: CoreSpace.space12,
              vertical: CoreSpace.space8,
            ),
            indent: CoreSpace.space24,
          ),
        )
        .radius16;
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class TreeChainExample extends StatelessComponent {
  const TreeChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return const Tree(
          nodes: [
            CoreTreeNode(
              label: '문서',
              expanded: true,
              children: [
                CoreTreeNode(label: '이력서.pdf'),
                CoreTreeNode(label: '자기소개서.pdf'),
              ],
            ),
            CoreTreeNode(
              label: '이미지',
              children: [
                CoreTreeNode(label: '사진.png'),
                CoreTreeNode(label: '배너.jpg'),
              ],
            ),
            CoreTreeNode(label: 'README.md'),
          ],
        )
        .withStyle(
          const CoreTreeStyle(
            nodeBackgroundColor: CoreColor.token(CoreColors.surfaceContainer),
            nodePadding: CoreEdgeInsets.symmetric(
              horizontal: CoreSpace.space12,
              vertical: CoreSpace.space8,
            ),
            indent: CoreSpace.space24,
          ),
        )
        .radius16;
  }
}
```

  </TabItem>
</Tabs>
<!-- CHAIN_SNIPPET:END -->

<a id="접근성-accessibility"></a>

## 접근성

### 역할

| 플랫폼 | 역할과 상태 |
| --- | --- |
| Jaspr Web | 트리 상자는 `role="tree"`, 보이는 행은 누를 수 없는 행까지 모두 `role="treeitem"`입니다. 행은 DOM에서 한 단계로 나란히 놓이므로 계층은 행마다 `aria-level` · `aria-posinset` · `aria-setsize`로 적습니다. 가지 행에는 `aria-expanded`가 붙습니다. `aria-selected`는 눌러서 선택할 수 있는 행과 선택된 행에만 붙습니다. |
| Flutter | 트리 역할을 붙이지 않습니다. Flutter에는 대응하는 역할이 없고, 깊이나 형제 중 순번도 전달하지 않습니다. 누를 수 있는 행(이름을 바꿀 수 있는 행 포함)은 버튼으로 전달되고, 그중 가지 행은 펼침 상태를 함께 전달합니다. 선택된 행은 선택 상태를 전달합니다. |

- 웹에서 `selectFolders: true`의 셰브론은 `aria-hidden="true"` · `tabindex="-1"`이고 버튼 역할이 없습니다.
- 트리의 접근 가능한 이름은 컴포넌트가 붙이지 않습니다. 웹에서는 `attributes`로 `aria-label`을 줍니다.
- 웹에서 끌어서 옮기기를 켜면 끌 수 있는 행의 바깥에 `role="application"` 상자(이름은 노드의 `label`)가 한 겹 생기고, 놓을 수 있는 행에는 `aria-dropeffect` 상자가 생깁니다.

```dart
// Jaspr Web
Tree(nodes: nodes, attributes: const {'aria-label': '프로젝트 파일'})
```

### 키보드

| 키 | Flutter | Jaspr Web |
| --- | --- | --- |
| `Enter` · `Space` | 포커스된 행을 누릅니다([인터랙션](#인터랙션)). | 포커스된 행을 누릅니다. 불러오기에 실패한 행은 다시 시도합니다. |
| `Tab` | 누를 수 있는 행마다 정지점이 하나씩입니다. 누를 수 없는 행은 건너뜁니다. | 트리 전체가 정지점 하나입니다(roving tabindex). |
| `↑` · `↓` | 트리는 처리하지 않습니다. 앱의 단축키를 따릅니다. | 보이는 행 사이를 이동하고 끝에서 멈춥니다. |
| `→` | 트리는 처리하지 않습니다. | 닫힌 가지는 펼치고, 열린 가지는 첫 자식으로 갑니다. |
| `←` | 트리는 처리하지 않습니다. | 열린 가지는 접고, 그 밖의 행은 부모 행으로 갑니다. 부모 행이 없으면 그대로입니다. |
| `Home` · `End` | 트리는 처리하지 않습니다. | 첫 행 · 마지막으로 보이는 행으로 갑니다. |
| 글자 입력 | 없음 | 그 글자로 시작하는 다음 행으로 갑니다. 500ms 안에 이어 친 글자는 이어서 찾습니다. |
| `F2` | 포커스된 행의 이름 바꾸기(`onNodeRename`이 있을 때) | 활성 행의 이름 바꾸기(`onNodeRename`이 있을 때) |
| 이름 입력칸의 `Enter` · `Esc` | 확정 · 취소 | 확정 · 취소. 끝나면 그 행으로 포커스가 돌아옵니다. |
| 컨텍스트 메뉴 키 · `Shift+F10` | 포커스된 행의 메뉴를 엽니다(`nodeContextMenu`가 있을 때). | 같음 |

- Flutter의 화살표 키는 앱의 단축키가 정합니다. Flutter 기본 단축키에서 데스크톱과 모바일은 방향에 따라 포커스를 옮기고(트리 밖으로도 넘어갑니다), 웹은 스크롤합니다. 어느 쪽도 가지를 펼치거나 접지 않습니다.
- Flutter에서 `selectFolders: true`면 셰브론이 정지점을 하나 더 만들고, 거기서 `Enter`나 `Space`를 누르면 펼치거나 접습니다. 웹의 셰브론은 포인터 전용이고, 키보드는 `→` · `←`로 여닫습니다.
- 웹은 WAI-ARIA 트리 패턴의 키 조작을 씁니다. 누를 수 없는 잎도 이동 대상에 들어갑니다. 키보드가 닿지 못하는 행은 스크린 리더도 읽을 수 없기 때문입니다.

#### 끌어서 옮기기를 켠 트리

`onNodeDrop`이나 `onNodePlace`를 주면 끌 수 있는 행마다 키보드로 끄는 정지점이 하나씩 더 생깁니다. 웹에서도 이 정지점은 트리의 정지점 하나에 합쳐지지 않습니다. 이 정지점에서 `Space`나 `Enter`로 집고, 화살표 키로 한 번에 25씩 옮기고, `Space`나 `Enter`로 놓으며, `Esc`로 취소합니다.

#### 브라우저에서 확인하는 방법

저장소의 `tool/parity/keyboard_probe.dart`는 빌드해 띄운 문서 사이트에서 트리의 `↑` · `↓` · `←` · `→` · `Home` · `End` · 글자 이동을 실제로 눌러, 포커스가 기대한 행으로 옮겨 갔는지 확인합니다. 핸들러가 달렸는지가 아니라 포커스의 위치를 봅니다.

### 스크린 리더

- 웹은 행마다 이름과 `treeitem` 역할을 두고, 깊이 · 형제 중 순번 · 펼침 상태를 속성으로 전달합니다. `aria-selected`는 선택이 의미 있는 행에만 붙으므로, `onNodeSelect`도 선택 표시도 없는 트리에서는 행마다 "선택 안 됨"을 반복해 읽지 않습니다.
- 앞 아이콘과 셰브론에는 이름을 붙이지 않습니다.
- 웹은 불러오기 문구, 오류 문구, `trailingBuilder`의 내용이 그 행 안에 들어갑니다. Flutter의 불러오기 줄과 오류 줄은 별도 줄이고, 오류 줄은 버튼으로 전달됩니다.
- 가지를 펼치거나 접은 결과, 불러오기의 시작 · 성공 · 실패를 따로 알리는 live region은 없습니다.
- 끌어서 옮길 때의 단계는 `DragScope`가 알립니다. 웹은 `aria-live="polite"` 영역, Flutter는 플랫폼 알림(`SemanticsService`)을 씁니다.

### 포커스 관리

| 상황 | 동작 |
| --- | --- |
| 진입과 이탈 | 트리는 나타날 때 포커스를 옮기지 않고, 가두지도 않습니다. 웹에서 `Tab`은 트리에 한 번 들어와 마지막으로 머문 행(처음에는 첫 행)에 멈추고, 다음 `Tab`은 트리 밖으로 나갑니다. 끌어서 옮기기를 켠 트리는 위의 정지점이 더 있습니다. |
| 가지를 접을 때(웹) | 정지점이 접히는 가지 아래에 있었으면 그 가지 행으로 옮깁니다. 누르지 않고 앱의 데이터로 접어서 정지점의 행이 사라지면 첫 행이 정지점이 됩니다. |
| 가지를 접을 때(Flutter) | 트리는 포커스를 따로 옮기지 않습니다. 포커스가 있던 행이 사라지면 Flutter 프레임워크의 기본 처리를 따릅니다. |
| 이름 바꾸기 | 입력칸으로 포커스가 갑니다. `Enter`나 `Esc`로 끝내면 Flutter는 편집을 시작하기 전에 포커스가 있던 곳으로, 웹은 그 행으로 돌려줍니다. `startRename`으로 시작해도 같습니다. |
| 긴 목록(웹) | 키보드로 창 밖의 행에 가면 그 행이 보이게 스크롤한 뒤 포커스를 옮깁니다. |

### 알려진 제약

| 플랫폼 | 내용 |
| --- | --- |
| 공통 | 기본 오류 문구 `Unable to load · Retry`는 언어 설정과 상관없이 영어입니다. 다른 언어는 `errorBuilder`로 보입니다. |
| 공통 | `id`가 없는 가지는 깊이, 형제 순번, 이름이 같으면 부모가 달라도 펼침 상태와 늦게 불러온 자식을 함께 씁니다. `onNodeRename`을 쓰면 이 셋이 같은 행(잎 포함)은 이름 입력칸도 함께 열립니다. `id`를 주세요. |
| 공통 | 기본 펼침 모드에서, 접힌 가지 안에 처음부터 `expanded: true`인 미적재 가지는 부모를 펼쳐도 자식을 불러오지 않습니다. 그 가지를 접었다가 다시 펼치면 불러옵니다. |
| Flutter | 누를 수 있는 행 수만큼 `Tab` 정지점이 생기고, 화살표 키로 펼치고 접는 조작이 없습니다. |
| Flutter | 누를 수 없는 행은 행 자체가 포커스를 받지 않습니다. `nodeContextMenu`가 있어도 그 행에는 키보드로 메뉴를 열 방법이 없습니다. |
| Flutter | `selectFolders: true`의 셰브론은 이름이 없는 버튼이고 `Tab` 정지점이 하나 더 됩니다. |
| Flutter | 트리 역할과 깊이 정보가 없어 계층이 웹처럼 전달되지 않습니다. |
| Flutter | `indentLineColor`와 `indentLineThickness`를 주어도 들여쓰기 선을 그리지 않습니다. |
| Jaspr Web | 펼쳐져 있지만 보이는 자식 행이 없는 가지(불러오는 중, 불러오기 실패, 빈 폴더)에서 `→`를 누르면 다음 행으로 포커스가 갑니다. 그 가지가 마지막 행이면 갈 행이 없어 오류가 나고 포커스는 움직이지 않습니다. |
| Jaspr Web | `showRoots: false`로 숨긴 루트를 `loadChildren`으로 불러올 때는 불러오기 줄과 오류 줄이 나타나지 않습니다. 실패해도 화면에서 다시 시도할 방법이 없습니다. |
| Jaspr Web | `selectFolders: true`에서 셰브론을 누르면 행 누름도 함께 일어납니다. `onNodeSelect`가 있으면 그 폴더가 선택됩니다. `toggleFoldersOnSelect: true`까지 켜면 펼침이 두 번 뒤집혀 기본 펼침 모드에서는 상태가 그대로이고 `onNodeToggle`이 두 번 불립니다. 키보드 `→` · `←`는 영향이 없습니다. |
| Jaspr Web | 끌어서 옮기기를 켠 트리에서 끌 수 있는 행에 포커스를 두고 `Enter`나 `Space`를 누르면, 행의 동작과 함께 키보드 끌기도 시작합니다. 시작한 끌기는 `Esc`로 취소합니다. |

reduced motion · 고대비 · 최소 터치 타겟처럼 컴포넌트를 가로지르는 축은 [전역 접근성 축](/accessibility)에서 다룹니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

클래스 이름은 두 플랫폼 모두 `Tree`이고, 노드 데이터와 테마(`CoreTreeTheme`), 기본 아이콘(`LucideIcons.folderOpen` · `folderClosed` · `file`)이 같습니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 그리는 방식 | 보이는 행을 `Column`에 쌓습니다(가상 목록은 `CustomScrollView`). 폭이 정해진 부모가 필요합니다. | `role="tree"`인 `<div>`에 보이는 행을 나란히 놓습니다. 계층은 행의 왼쪽 여백으로 나타냅니다. |
| 셰브론 회전 | `AnimatedRotation` | `transition-transform` |
| 노드 builder | 첫 인자는 Flutter `BuildContext`, 반환값은 `Widget`입니다. 이름과 나머지 인자는 웹과 같습니다. | 첫 인자는 Jaspr `BuildContext`, 반환값은 `Component`입니다. |
| 시맨틱 | 트리 역할이 없습니다. | `role="tree"` · `role="treeitem"` |
| 키보드 | 행마다 정지점. 화살표는 트리가 처리하지 않습니다. | 정지점 하나와 트리 키 조작 |
| 누를 수 없는 행 | 포커스를 받지 않습니다. | 포커스를 받고, 커서는 기본 모양입니다. |
| `nodeHoverColor`가 적용되는 행 | 누를 수 있는 행 | 누를 수 없는 행까지 모든 행 |
| `selectFolders: true`의 셰브론 클릭 | 펼치거나 접기만 합니다. | 행 누름도 함께 일어납니다. |
| 들여쓰기 선 | 그리지 않습니다. | `indentLineColor`를 주면 그립니다. |
| 간격 스타일 | `iconGapStyle` · `labelGapStyle`을 `Gap`에 그대로 넘깁니다. | 두 스타일에서 `size`만 읽습니다. |
| `leadingBuilder`의 색 | 트리가 색을 입히지 않습니다. | 색을 정하지 않은 아이콘은 폴더 아이콘 색(`onSurfaceVariant` 또는 `iconStyle`의 `color`)을 물려받습니다. 파일 행도 같습니다. |
| 아이콘 테마의 색 | 트리가 정한 아이콘 색이 우선합니다. | 앱의 아이콘 테마(`CoreComponentTheme.icon`)가 색을 정하면 트리의 폴더 · 파일 · 셰브론 색보다 우선합니다. |
| `onNodePlace`의 끌리는 행 | 기본 아이콘으로 그립니다. | `leadingBuilder`가 있으면 그 내용으로 그립니다. |
| 불러오기 줄과 오류 줄 | 가지 아래의 별도 줄 | 가지 행 안 |
| 가상 목록의 행 높이 | `virtualRowHeight`로 맞춥니다. | 행의 실제 높이를 둡니다. |
| 파일 놓기 타입 | `List<XFile>`. 폴더 항목은 넘기지 않습니다. | `web.FileList`. 폴더는 안의 파일로 펼칩니다. |
| 이름 바꾸기를 키로 끝낸 뒤의 포커스 | 편집을 시작하기 전의 위치 | 그 행 |
| 플랫폼 전용 속성 | `scrollController` | `id` · `classes` · `css` · `attributes` · `eventHandlers`와 DOM 이벤트 |

<a id="props-parameters"></a>

## API

Flutter와 Jaspr Web이 같은 이름을 씁니다. `W`는 위젯의 타입으로, Flutter에서는 `Widget`, 웹에서는 `Component`입니다. `virtualRowHeight`, `virtualViewportHeight`와 들여쓰기 치수의 단위는 논리 px입니다. 노드의 `id`는 화면에서 몇 번째 행인지와는 다른 값입니다.

### 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `nodes` | `List<CoreTreeNode>` | 필수 | 트리의 최상위 노드 목록 |
| `showRoots` | `bool` | `true` | `false`면 펼쳐진 루트의 자식부터 보입니다. 숨긴 루트는 파일 놓기와 삽입의 부모로 남습니다. |
| `onNodeSelect` | `ValueChanged<CoreTreeNode>?` | `null` | 잎 행을 누르면 부릅니다. `selectFolders: true`면 가지 행을 눌러도 부릅니다. |
| `onNodeToggle` | `ValueChanged<CoreTreeNode>?` | `null` | 가지를 펼치거나 접는 조작을 할 때 부릅니다. |
| `selectFolders` | `bool` | `false` | 폴더 행의 선택과 셰브론의 펼침을 나눕니다. |
| `toggleFoldersOnSelect` | `bool` | `false` | `selectFolders`와 함께 켜면 폴더 행을 누를 때 선택과 펼침 · 접힘을 함께 합니다. |
| `expansionControlled` | `bool` | `false` | 매 빌드마다 `CoreTreeNode.expanded`를 따릅니다. |
| `selectedId` | `String?` | `null` | `id`로 선택 상태를 정합니다. `null`이면 노드의 `selected`를 씁니다. |
| `loadChildren` | `Future<List<CoreTreeNode>> Function(CoreTreeNode node)?` | `null` | 자식을 넘기지 않은 가지를 펼칠 때 자식을 불러옵니다. |
| `leadingBuilder` | `TreeNodeBuilder?` | `null` | 폴더 · 파일 아이콘을 대신합니다. `W Function(BuildContext context, CoreTreeNode node, {required bool expanded})` |
| `trailingBuilder` | `TreeNodeBuilder?` | `null` | 이름 뒤, 줄 끝의 내용. 형식은 `leadingBuilder`와 같습니다. |
| `loadingBuilder` | `W Function(BuildContext context, CoreTreeNode node)?` | `null` | 불러오는 동안의 내용 |
| `errorBuilder` | `TreeLoadErrorBuilder?` | `null` | 불러오기 실패의 내용. `W Function(BuildContext context, CoreTreeNode node, Object error)` |
| `onNodeRename` | `CoreTreeRenameCallback?` | `null` | `void Function(CoreTreeNode node, String label)`. 주면 이름 바꾸기를 켭니다. |
| `canRenameNode` | `CoreTreeRenamePredicate?` | `null` | `false`를 돌려준 행은 이름을 바꿀 수 없습니다. `null`이면 모든 행이 가능합니다. |
| `controller` | `CoreTreeController?` | `null` | 트리 밖에서 이름 바꾸기를 시작합니다. |
| `nodeContextMenu` | `CoreTreeNodeMenuBuilder<W>?` | `null` | 노드의 맥락 메뉴 항목(`List<CoreMenuItem<W>>`) |
| `onNodeDrop` | `CoreTreeDropCallback?` | `null` | `void Function(CoreTreeNode source, CoreTreeNode destination)`. 노드를 폴더에 놓았을 때 부릅니다. |
| `canDrop` | `CoreTreeDropPredicate?` | `null` | `onNodeDrop`의 추가 거부 조건. `bool Function(CoreTreeNode source, CoreTreeNode destination)` |
| `onNodePlace` | `CoreTreePlaceCallback?` | `null` | `void Function(CoreTreeNode source, CoreTreeDropTarget target)`. 앞 · 안 · 뒤의 정확한 자리를 알립니다. |
| `canPlace` | `CoreTreePlacePredicate?` | `null` | `onNodePlace`의 추가 거부 조건. `bool Function(CoreTreeNode source, CoreTreeDropTarget target)` |
| `canDragNode` | `CoreTreeDragPredicate?` | `null` | `bool Function(CoreTreeNode node)`. `false`인 노드는 끌 수 없습니다. |
| `onFilesDroppedOnNode` | `CoreTreeFilesDropCallback<Files>?` | `null` | `void Function(Files files, CoreTreeNode directory)`. `Files`는 Flutter `List<XFile>`, 웹 `web.FileList`입니다. |
| `onFilesPlaced` | `CoreTreeFilesPlaceCallback<Files>?` | `null` | `void Function(Files files, CoreTreeDropTarget target)` |
| `virtualRowHeight` | `double?` | `null` | 가상 목록의 행 높이. `virtualViewportHeight`와 함께 줍니다. |
| `virtualViewportHeight` | `double?` | `null` | 가상 목록의 창 높이 |
| `nodeKeyPrefix` | `String?` | `null` | `id`가 있는 행의 Key / id 접두사 |
| `treeStyle` | `CoreTreeStyle?` | `null` | 이 트리의 겉모습과 안쪽 부품의 스타일 |

### 플랫폼 전용 파라미터

| 이름 | 타입 | 플랫폼 | 설명 |
| --- | --- | --- | --- |
| `scrollController` | `ScrollController?` | Flutter | 가상 목록의 스크롤 컨트롤러 |
| `id` | `String?` | Jaspr Web | 루트의 HTML `id` |
| `classes` | `String?` | Jaspr Web | 루트에 더하는 클래스 |
| `css` | `Styles?` | Jaspr Web | 루트에 더하는 스타일 |
| `attributes` | `Map<String, String>?` | Jaspr Web | 루트에 더하는 HTML 속성. `role`은 늘 `tree`입니다. |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | Jaspr Web | 루트에 더하는 DOM 이벤트 핸들러 |
| `onClick` | `UiMouseEventHandler?` | Jaspr Web | 루트의 click |
| `onChange` | `UiInputEventHandler?` | Jaspr Web | 받지만 지금 코드에서는 불리지 않습니다. `change`는 `eventHandlers`로 받습니다. |
| `onInput` | `UiInputEventHandler?` | Jaspr Web | 받지만 지금 코드에서는 불리지 않습니다. `input`은 `eventHandlers`로 받습니다. |
| `onKeyDown` | `UiKeyboardEventHandler?` | Jaspr Web | 루트의 keydown |
| `onKeyUp` | `UiKeyboardEventHandler?` | Jaspr Web | 루트의 keyup |
| `onMouseEnter` | `UiMouseEventHandler?` | Jaspr Web | 루트의 mouseenter |
| `onMouseLeave` | `UiMouseEventHandler?` | Jaspr Web | 루트의 mouseleave |

### `CoreTreeNode`

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `label` | `String` | 필수 | 행에 보이는 이름 |
| `children` | `List<CoreTreeNode>` | `const []` | 자식 노드 |
| `expanded` | `bool` | `false` | 펼침. 기본 모드에서는 처음 값, `expansionControlled: true`에서는 지금 상태입니다. |
| `id` | `String?` | `null` | 노드의 안정적인 이름. 한 트리 안에서 겹치지 않아야 합니다. |
| `selected` | `bool` | `false` | 선택 표시. 트리의 `selectedId`가 `null`일 때만 씁니다. |
| `canHaveChildren` | `bool` | `false` | 자식 목록이 비어 있어도 가지로 다룹니다. |

### `CoreTreeDropTarget`

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `anchor` | `CoreTreeNode` | 놓는 위치의 기준이 되는 보이는 행 |
| `directory` | `CoreTreeNode` | 앞 · 뒤면 `anchor`의 부모, 안이면 `anchor` 폴더 |
| `position` | `CoreTreeDropPosition` | `before` · `inside`(첫 자식) · `after` |
| `depth` | `int` | 새 자리의 화면 들여쓰기 깊이. 최상위가 0이고, `showRoots: false`면 숨긴 루트는 세지 않습니다. |

### `CoreTreeController`

| 멤버 | 설명 |
| --- | --- |
| `startRename(String nodeId)` | 보이는 행 가운데 `id`가 같은 행의 이름 입력칸을 엽니다. |
| `void dispose()` | 등록된 리스너를 모두 해제합니다. |

### 그 밖의 멤버

| 이름 | 설명 |
| --- | --- |
| `withStyle(CoreTreeStyle patch)` | `treeStyle`에 `patch`를 합친 사본을 돌려줍니다. 겹치는 필드는 `patch`가 이깁니다. |
| `copyWith({nodes, treeStyle, …})` | 바꾼 값으로 사본을 만듭니다. |
| `.radius0` · `.radius2` · `.radius4` · `.radius6` · `.radius8` · `.radius10` · `.radius12` · `.radius14` · `.radius16` · `.radius20` · `.radius24` · `.radius28` · `.radius32` · `.radius36` · `.radius40` · `.radius48` · `.radius56` · `.radius64` · `.radius9999` | 행 모서리를 같은 이름의 `CoreRadius` 값으로 정합니다. |

### 테마

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `CoreComponentTheme.tree` | `CoreTreeTheme?` | 앱 전체 기본값. `style: CoreTreeStyle?` 하나를 가집니다. |

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreTreeStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `nodeBackgroundColor` | `CoreColor?` | Node row background fill colour. |
| `nodeSelectedColor` | `CoreColor?` | Node row background colour when selected. `null` defers to [defaultNodeSelectedColor]. |
| `dropTargetColor` | `CoreColor?` | Tint behind a folder row while a dragged node hovers it as a valid drop target. `null` defers to [defaultDropTargetColor]. Independent of [nodeSelectedColor]. A leaf row that is a valid target takes the top edge in [dropIndicatorColor] instead of a tint. |
| `dropIndicatorColor` | `CoreColor?` | Colour of the drop indicator line — the 2px insertion line between rows and the top edge of a leaf row that is a valid target. `null` defers to [defaultDropIndicatorColor]. Independent of [nodeSelectedColor]. |
| `nodeHoverColor` | `CoreColor?` | Node row background colour on hover. |
| `nodePadding` | `CoreEdgeInsets?` | Node row padding. |
| `nodeMinHeight` | `double?` | Node row minimum height (logical px). Defaults to [defaultNodeMinHeight]. |
| `rowSpacing` | `double?` | Space between visible rows, outside the selected and hover faces. |
| `indent` | `double?` | Per-depth indent (logical px). |
| `borderRadius` | `CoreBorderRadius?` | Node row border radius. `null` defers to [defaultBorderRadius]. |
| `iconStyle` | `CoreIconStyle?` | Leading folder / file icon style override. `size` defers to [defaultIconStyle]. It does not resize the disclosure chevron — that is [chevronIconStyle]. A `color` given here colours folder and file glyphs alike; [leafIconStyle] overrides the file glyph alone. |
| `leafIconStyle` | `CoreIconStyle?` | Leaf-row (file) icon style override, applied on top of [iconStyle] for leaf rows only. Chain for a leaf glyph, lowest to highest: the leading default ([defaultIconStyle]) → [defaultLeafIconStyle] (`onSurfaceSubtle`) → the caller's [iconStyle] → this slot. A branch (folder) row never reads it. |
| `transitionDuration` | `Duration?` | Chevron rotate transition duration. `null` defers to [defaultTransitionDuration]. |
| `indentLineColor` | `CoreColor?` | Indent line colour. |
| `indentLineThickness` | `double?` | Indent line thickness (logical px). |
| `nodeTextStyle` | `CoreTextStyle?` | Node label text style override — unselected state. Role and colour defer to [defaultNodeTextStyle] (`codeSm`, `onSurfaceVariant`). |
| `nodeSelectedTextStyle` | `CoreTextStyle?` | Node label text style override — selected state. Role and colour defer to [defaultNodeSelectedTextStyle] (`codeSm`, `onSurface`). |
| `chevronIconStyle` | `CoreIconStyle?` | Disclosure chevron icon style. |
| `chevronPlaceholderGapStyle` | `CoreGapStyle?` | Space a leaf row keeps where a parent row draws the disclosure chevron; its `size` is that width, so leaf rows stay aligned with their siblings. It holds a glyph's place, so it is a fixed width that density does not change. Laid over [defaultChevronPlaceholderGapStyle]. |
| `iconGapStyle` | `CoreGapStyle?` | Space between the chevron slot and the folder / file icon. Laid over [defaultIconGapStyle] and passed as is to `Gap(gapStyle: …)`, which applies its own scaling. |
| `labelGapStyle` | `CoreGapStyle?` | Space between the folder / file icon and the label. Laid over [defaultLabelGapStyle] and passed as is to `Gap(gapStyle: …)`, which applies its own scaling. |
| `clickableStyle` | `CoreClickableStyle?` | Style for each row's `Clickable` — press scale, durations, focus ring, disabled opacity. Laid over [defaultClickableStyle] and passed to the `Clickable` as is; it fills in the rest. |

<!-- STYLE_TABLE:END -->

<Note>

표의 설명과 함께 다음 동작을 확인하세요. Flutter는 `indentLineColor`와 `indentLineThickness`로 선을 그리지 않습니다. 웹은 `indentLineColor`를 주었을 때만 선을 그립니다. 웹은 `iconGapStyle`과 `labelGapStyle`을 `Gap`에 넘기지 않고 `size`만 읽습니다. `nodeHoverColor`는 Flutter에서는 누를 수 있는 행에만, 웹에서는 모든 행에 적용됩니다.

</Note>

<a id="관련-컴포넌트-related-components"></a>

## 관련 컴포넌트

<Cards columns="2">
<Card demo="tree/related-accordion" title="Accordion">

정해진 수의 섹션을 묶어 접고 펼칩니다. [Accordion 문서](/components/accordion)

</Card>
<Card demo="tree/related-collapsible" title="Collapsible">

한 영역을 접고 펼칩니다. [Collapsible 문서](/components/collapsible)

</Card>
<Card demo="tree/related-menu" title="Menu">

계층 없이 명령과 이동 항목을 나열합니다. [Menu 문서](/components/menu)

</Card>
</Cards>

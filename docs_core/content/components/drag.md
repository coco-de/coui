---
title: Drag
description: 끌어다 놓는 동작을 DragScope · DragItem · DragHandle · DropZone · DragOverlay로 직접 조립합니다. 칸반 보드처럼 준비된 컴포넌트로 만들기 어려운 화면에 씁니다.
category: infra
platforms: [flutter, web]
related: [sortable, draggable-panel]
tags: [interactive, drag-drop, primitive]
template: v2
source: infra/drag_scope
---

# Drag

<a id="live-preview"></a>
<a id="기본-사용법-basic-usage"></a>

## 플레이그라운드

구성과 끌리는 모습을 바꿔 보며 확인하고, 만들어진 코드를 복사하세요. 미리보기에서는 항목을 끌 수 있고, `Tab`으로 항목에 간 뒤 `Space`와 화살표 키로도 옮길 수 있습니다.

<Playground component="drag" />

| 컨트롤 | 바꾸는 것 |
| --- | --- |
| 구성 | `zone`은 항목 하나와 영역 하나, `board`는 두 컬럼 사이에서 카드 옮기기, `clip`은 내용을 잘라 내는 상자 안의 항목입니다. |
| 끌리는 모습 | `none`은 아무것도 옮기지 않고, `transform`은 `transformOf`로 항목을 옮기고, `overlay`는 `DragOverlay`로 사본을 띄웁니다. |
| DragHandle | 잡는 면을 손잡이로 좁힙니다. |
| 길게 눌러 집기 | `activationConstraint`에 200ms의 `delay`를 줍니다. |
| 비활성 | `enabled: false` |

구성을 `clip`으로 두고 끌리는 모습을 `transform`과 `overlay`로 바꿔 보세요. 항목 자체를 옮기면 상자 가장자리에서 잘리고, 사본은 상자 밖에서도 보입니다.

`Sortable` · `DraggablePanel` · `Tree`도 안에서 같은 끌기 컴포넌트를 씁니다. 준비된 컴포넌트로 표현되지 않는 상호작용은 직접 조립합니다. 끌기의 시작 조건, 어느 영역 위인지의 판정, 끌기 한 번의 상태는 `coui_core`의 순수 Dart 코드가 정하고, 각 플랫폼은 입력과 위치 측정을 맡습니다.

가장 작은 구성은 항목 하나와 영역 하나입니다. 아래 코드는 놓은 곳만 확인하며, 카드는 제자리에 있습니다. 카드가 포인터를 따라가게 하려면 [따라 움직이기](#따라-움직이기)를 보세요. `_dropped`는 `State`의 필드입니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
const cardId = CoreDragId('card');
const binId = CoreDragId('bin');

DragScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      DragItem(
        id: cardId,
        label: '예제 카드',
        onDragEnd: (event) => setState(() => _dropped = event.overId == binId),
        child: Card(child: Text('끌어 보세요').bodyMedium.onSurface),
      ),
      DropZone(
        id: binId,
        builder: (context, details, child) =>
            Opacity(opacity: details.isOver ? 1 : 0.6, child: child),
        child: Text(_dropped ? '놓았어요' : '여기에 놓으세요').bodyMedium.onSurfaceVariant,
      ),
    ],
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
const cardId = CoreDragId('card');
const binId = CoreDragId('bin');

DragScope(
  child: div([
    DragItem(
      id: cardId,
      label: '예제 카드',
      onDragEnd: (event) => setState(() => _dropped = event.overId == binId),
      child: Card(child: Text('끌어 보세요').bodyMedium.onSurface),
    ),
    DropZone(
      id: binId,
      builder: (context, details, child) => div(
        [child],
        styles: Styles(raw: {'opacity': details.isOver ? '1' : '0.6'}),
      ),
      child: Text(_dropped ? '놓았어요' : '여기에 놓으세요').bodyMedium.onSurfaceVariant,
    ),
  ]),
)
```

  </TabItem>
</Tabs>

<a id="구성-요소"></a>

## 구조

<Anatomy demo="drag/anatomy">
<AnatomyItem part="container" side="top" name="DragScope">

끌기 상태 하나를 안쪽에 나눠 주는 범위입니다. 안의 항목과 영역은 이 범위를 기준으로 위치를 잽니다.

</AnatomyItem>
<AnatomyItem select="[role=application]" side="right" name="DragItem">

안쪽 내용을 끌 수 있게 합니다. 콜백으로 끌기의 시작 · 이동 · 놓기 · 취소를 알립니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=handle]" side="left" name="DragHandle">

포인터로 잡는 면을 이 자리로 좁힙니다. 없으면 항목 전체가 잡힙니다.

</AnatomyItem>
<AnatomyItem select="[aria-dropeffect]" side="left" name="DropZone">

놓는 영역으로 등록합니다. `builder`로 끌기가 위에 있는 모습을 그립니다.

</AnatomyItem>
<AnatomyItem select="[data-docs-part=overlay-copy]" side="right" name="DragOverlay">

끌리는 항목의 사본을 다른 내용 위에 그립니다.

</AnatomyItem>
</Anatomy>

<Note>

맨 아래 상자는 `DragOverlay` 사본을 설명하려고 그린 그림입니다. 실제 `DragOverlay`는 끄는 동안에만 사본을 그립니다. 상자의 색과 테두리는 예제의 `Card`가 정했습니다.

</Note>

다섯 컴포넌트는 색 · 간격 · 테두리를 그리지 않습니다. Style 클래스와 테마 자리가 없고, 겉모습은 `child`와 `builder`에 넣는 위젯이 정합니다.

<a id="동작-스펙-behavior"></a>

## 따라 움직이기

### DragItem 은 스스로 움직이지 않는다

끈다고 항목이 저절로 옮겨 가지 않습니다. 화면의 위치는 앱이 끌기 상태를 읽어 정합니다. `DraggablePanel`처럼 같은 끌기 값으로 이미 위치를 계산하는 곳에서 항목까지 스스로 움직이면 이동이 두 번 적용되기 때문입니다. 놓은 뒤에도 앱 데이터의 위치나 순서는 바뀌지 않습니다. `onDragEnd`의 `overId`를 읽어 앱이 옮깁니다.

| 방법 | 하는 일 | 고르는 때 |
| --- | --- | --- |
| `transformOf(id)` | 항목 자체를 이동량만큼 옮깁니다. | 항목이 지금 있는 상자 안에서 보이면 될 때 |
| `DragOverlay` | 원본은 두고 사본을 다른 내용 위에 그립니다. | 내용을 잘라 내는 상자 밖으로 나가거나 컨테이너를 넘나들 때 |

### 항목 자체 옮기기

`DragScope.maybeOf(context)`는 `DragScope` 아래의 `context`로 부릅니다. 이렇게 읽은 위젯은 끌기 상태가 바뀔 때 다시 그려집니다. `transformOf(id)`는 그 항목을 끌고 있지 않으면 `CoreDragOffset.zero`입니다. 아래의 `cardId`는 항목의 `CoreDragId`, `card`는 앱의 내용입니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
DragItem(
  id: cardId,
  child: Builder(
    builder: (context) {
      final offset = DragScope.maybeOf(context)?.transformOf(cardId) ?? CoreDragOffset.zero;
      return Transform.translate(offset: Offset(offset.x, offset.y), child: card);
    },
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
DragItem(
  id: cardId,
  child: Builder(
    builder: (context) {
      final offset = DragScope.maybeOf(context)?.transformOf(cardId) ?? CoreDragOffset.zero;
      return div(
        [card],
        styles: Styles(raw: {'transform': 'translate(${offset.x}px, ${offset.y}px)'}),
      );
    },
  ),
)
```

  </TabItem>
</Tabs>

### 사본 띄우기

<Preview demo="drag/overlay" />

<Note>

위 그림은 사본의 자리를 설명하려고 그린 것입니다. 실제 사본은 끄는 동안에만 보입니다. 플레이그라운드에서 구성을 `clip`, 끌리는 모습을 `overlay`로 두면 확인할 수 있습니다.

</Note>

`DragOverlay`는 따라갈 `DragScope` 안에 둡니다. 끌기가 없으면 아무것도 보이지 않습니다. `builder`는 진행 중인 끌기(`CoreDragSession`)를 받으므로, `session.activeId`로 앱 데이터를 찾아 사본을 만듭니다. 사본의 왼쪽 위는 원본이 있던 자리에 지금까지의 이동량을 더한 곳입니다.

```dart
DragOverlay(
  builder: (context, session) =>
      Card(child: Text(session.activeId.value).bodyMedium.onSurface),
)
```

원본과 폭을 맞추려면 `controller.registry.itemRects[session.activeId]?.width`를 읽습니다. Flutter의 사본은 폭 제약 없이 놓입니다. `Expanded`처럼 남는 폭을 채우는 위젯이 들어 있으면 사본의 폭을 `SizedBox`로 정하세요.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 그리는 곳 | 가장 가까운 `Overlay`. `Overlay`가 없으면 아무것도 그리지 않습니다. | `position: fixed` 층(z-index 1080) |
| 포인터 | `IgnorePointer`로 감싸 받지 않습니다. | `pointer-events: none` |
| `builder`의 `context` | `Overlay` 쪽의 것입니다. 그 `Overlay`가 `DragScope` 바깥에 있으면(보통의 화면) `DragScope.maybeOf(context)`가 `null`이므로, 필요한 값은 `session`이나 직접 가진 컨트롤러에서 읽습니다. | `DragOverlay`가 있는 자리의 것 |

<Note>

Flutter의 `DragOverlay`는 원본의 화면 좌표를 `Overlay` 안의 위치로 그대로 씁니다. 감싼 `Overlay`가 화면 왼쪽 위에서 시작하지 않으면(화면 일부만 차지하는 안쪽 `Navigator` 등) 사본이 그만큼 어긋나 그려집니다.

</Note>

## 끌기 시작

### 시작 조건

`activationConstraint`(`CoreDragActivationConstraint`)로 누른 것과 끌기를 가릅니다.

| 필드 | 기본값 | 뜻 |
| --- | --- | --- |
| `distance` | `0` | 누른 곳에서 이만큼(논리 픽셀, 직선 거리) 움직여야 시작합니다. |
| `delay` | `Duration.zero` | 누른 뒤 이 시간이 지나야 시작합니다. |

- 기본값 `CoreDragActivationConstraint.immediate`는 둘 다 0입니다. Flutter에서 같은 누름을 누르기나 스크롤 동작도 받으려 하면, 끌기로 판정될 만큼 움직인 뒤에 시작합니다.
- 시작하기 전에 놓으면 끌기 콜백을 부르지 않습니다. 같은 자리의 누르기 동작은 `child`가 처리합니다.
- 이동량은 시작한 지점이 아니라 처음 누른 지점부터 셉니다.
- 키보드로 집을 때는 이 조건을 쓰지 않습니다.

`delay`가 동작하는 방식은 플랫폼마다 다릅니다.

| 플랫폼 | `delay`를 준 항목 |
| --- | --- |
| Flutter | 시간이 차기 전까지 거의 움직이지 않고 누르고 있어야 합니다. 그 전에 허용 오차보다 많이 움직이면 그 누름으로는 끌 수 없습니다. `distance`가 0이면 시간이 차는 순간 시작합니다. |
| Jaspr Web | 시간이 지난 뒤의 첫 이동에서 시작합니다. 그 전에 움직여도 취소되지 않고, 가만히 있으면 시작하지 않습니다. |

Flutter에서 `delay`와 `distance`를 함께 주면, 길게 누르기가 끝난 때부터 다시 `delay`가 지난 뒤의 이동에서만 시작할 수 있습니다.

### 트랙패드 두 손가락 제스처는 끌기를 시작하지 않는다

포인터 끌기는 누르는 입력으로만 시작합니다. 마우스(트랙패드 클릭과 클릭한 채 끌기 포함), 터치, 펜이 해당합니다. 트랙패드의 두 손가락 스크롤 · 이동 · 확대는 끌기를 시작하지 않고 감싼 스크롤 영역으로 갑니다. Flutter에서는 이 제스처가 `trackpad` 종류의 pan-zoom 이벤트이고 Web에서는 `wheel` 이벤트라, 두 플랫폼의 결과가 같습니다. 그래서 `immediate` 항목도 데스크톱의 두 손가락 스크롤을 가로채지 않습니다.

마우스 버튼은 다릅니다. Flutter는 기본(보통 왼쪽) 버튼만 받습니다. Web은 어느 버튼인지 확인하지 않아, 오른쪽이나 가운데 버튼을 누른 채 움직여도 끌기가 시작됩니다.

### 터치와 스크롤

| 플랫폼 | 스크롤 영역과 함께 쓸 때 |
| --- | --- |
| Flutter | `delay`가 없는 항목을 세로 스크롤 영역 안에서 터치로 위아래로 끌면, 스크롤이 먼저 반응해 끌기가 시작되지 않을 수 있습니다. `delay`를 주면 바로 쓸어 넘길 때는 스크롤되고, 길게 누른 뒤 움직이면 끌립니다. |
| Jaspr Web | `DragItem`과 `DragHandle`은 `touch-action`과 `user-select`를 정하지 않습니다. 브라우저가 터치를 스크롤로 가져가면 포인터와 함께 끌기도 취소됩니다. 잡는 면에 `touch-action: none`을 직접 주세요. `Sortable`과 `DraggablePanel`도 손잡이에 이 값을 둡니다. |

Web에서 `touch-action: none`을 준 면은 터치로 스크롤할 수 없습니다. 스크롤하는 목록에서는 `DragHandle` 안쪽에만 주세요. `delay`는 이 설정을 대신하지 않습니다. `user-select: none`은 마우스로 끌 때 글자가 선택되지 않게 합니다.

### 잡는 면 좁히기

항목 안에 `DragHandle`을 두면 포인터로는 손잡이에서만 끌 수 있어, 나머지 내용은 누르거나 선택할 수 있습니다. 한 항목에 여러 개를 둘 수 있고, `DragItem` 밖의 `DragHandle`은 아무 일도 하지 않습니다. 키보드로는 손잡이가 아니라 항목에서 집습니다. 커서는 `grab`이며 끄는 동안 `grabbing`으로 바꾸지 않습니다. 처음에는 항목이 다시 그려지기 전까지 항목 전체에 `grab` 커서가 보이지만, 끌기는 손잡이에서만 시작합니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
DragItem(
  id: const CoreDragId('row'),
  label: '예제 행',
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: CoreSpace.space8,
    children: [
      DragHandle(child: Icon(LucideIcons.gripVertical)),
      Text('손잡이로 끌기').bodyMedium.onSurface,
    ],
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
DragItem(
  id: const CoreDragId('row'),
  label: '예제 행',
  child: div(
    [
      DragHandle(
        child: span(
          [Icon(LucideIcons.gripVertical)],
          styles: Styles(raw: {'touch-action': 'none', 'user-select': 'none'}),
        ),
      ),
      Text('손잡이로 끌기').bodyMedium.onSurface,
    ],
    classes: 'flex items-center gap-${CoreSpace.scale.space8}',
  ),
)
```

  </TabItem>
</Tabs>

## 상태

<Preview demo="drag/states" />

<Note>

그림의 색과 테두리는 예제의 카드가 정한 것입니다. 다섯 컴포넌트는 상태에 따라 겉모습을 바꾸지 않습니다. 비활성 항목의 모습도 앱이 정합니다.

</Note>

### 드롭 영역의 상태

`DropZone`의 `builder`는 `context`, `CoreDropZoneDetails`, `child`를 받습니다.

| 값 | 뜻 |
| --- | --- |
| `isOver` | 진행 중인 끌기가 이 영역 위로 판정됐는지 |
| `activeId` | 끌리는 항목의 id. 끌기가 없으면 `null` |
| `session` | 진행 중인 끌기. 없으면 `null` |

- `enabled: false`인 영역은 판정 대상에서 빠집니다. `builder`는 늘 `isOver: false`, `session: null`을 받습니다.
- 끌기 위치가 들어 있는 영역이 대상입니다. 여러 영역이 겹치면 중심이 끌기 위치에서 가장 가까운 것을 고릅니다. 끌리는 항목과 id가 같은 영역은 대상에서 뺍니다.
- 포인터로 끌 때의 끌기 위치는 포인터 자리이고, 키보드로 끌 때는 항목의 가운데에서 시작합니다. [이동 제약](#이동-제약)이 있으면 제약을 적용한 위치입니다.
- `DragScope`에는 이 판정 방식을 바꾸는 파라미터가 없습니다.

### 콜백과 취소

| 콜백 | 불리는 때 | 이벤트에서 읽는 값 |
| --- | --- | --- |
| `onDragStart` | 시작 조건을 채워 끌기가 시작될 때 한 번 | `activeId`, `session` |
| `onDragMove` | 시작 직후, 그리고 끌기 위치가 갱신될 때마다(포인터 이동 · 화살표 키 · 자동 스크롤) | `activeId`, `session`, `overId` |
| `onDragEnd` | 놓았을 때. 영역 밖에 놓아도 부릅니다. | `activeId`, `session`, `overId`(영역 밖이면 `null`) |
| `onDragCancel` | 놓지 않고 끝났을 때 | `activeId`, `session`, `reason` |

| `reason` (`CoreDragCancelReason`) | 원인 |
| --- | --- |
| `pointerCancelled` | 시스템이나 브라우저가 포인터를 가져갔습니다. |
| `dismissed` | `Escape`로 취소했습니다. `Escape`는 끌리는 항목에 키보드 포커스가 있을 때만 받습니다. 포인터로 끌기를 시작해도 컴포넌트가 포커스를 옮기지는 않습니다. |
| `itemRemoved` | 끌리는 항목이 화면 트리에서 사라졌습니다. |

- `enabled: false`인 항목은 포인터로도 키보드로도 끌기를 시작하지 않습니다.
- 한 `DragScope`에서는 한 번에 하나의 끌기만 진행합니다. 항목과 영역은 같은 `DragScope`를 쓰는 것끼리 만납니다.
- `DragScope` 밖의 `DragItem`과 `DropZone`은 오류 없이 내용을 그리며 끌기에 참여하지 않습니다.
- 이벤트에는 `data`가 실리지 않습니다. `controller.registry.itemData(id)`와 `dropZoneData(id)`로 읽습니다.
- `session.inputKind`는 키보드 끌기면 `keyboard`입니다. 포인터 끌기는 `pointer`이고, Flutter에서 `delay`로 시작한 끌기는 마우스여도 `touch`입니다. 입력 장치를 가리는 값으로 쓰지 마세요.

## 보드 — 컨테이너 사이 이동

<Preview demo="drag/board" />

위 그림은 보드의 구성입니다. 카드를 옮겨 보려면 플레이그라운드에서 구성을 `board`로 고르세요.

보드 컴포넌트는 없습니다. 컬럼을 `DropZone`으로, 카드를 `DragItem`으로 두면 `CoreSortableAcross.resolve`가 앱의 목록과 두 측정값을 읽어 카드가 놓일 자리를 알려 줍니다. 컬럼을 영역으로 등록했으므로 컨테이너의 측정값은 `registry.dropZoneRects`에 있습니다. 아래는 두 플랫폼이 같이 쓰는 `State`의 코드입니다.

```dart
// 파일의 맨 바깥
const todoId = CoreDragId('todo');
const doingId = CoreDragId('doing');

// 아래는 State 클래스 안
final controller = DragScopeController();

var board = <CoreDragId, List<CoreDragId>>{
  todoId: const [CoreDragId('명세 작성'), CoreDragId('코드 리뷰')],
  doingId: const [CoreDragId('버그 수정')],
};

void handleDragEnd(CoreDragEndEvent event) {
  final result = CoreSortableAcross.resolve(
    activeId: event.session.activeId,
    containers: board,
    itemRects: controller.registry.itemRects,
    containerRects: controller.registry.dropZoneRects,
    pointer: event.session.pointer,
    transform: event.session.transform,
  );
  if (!result.moves) return;

  setState(() {
    final next = {
      for (final entry in board.entries) entry.key: [...entry.value],
    };
    next[result.fromContainer]!.removeAt(result.fromIndex);
    next[result.toContainer]!.insert(result.toIndex, event.session.activeId);
    board = next;
  });
}

@override
void dispose() {
  controller.dispose();
  super.dispose();
}
```

| 결과 | 뜻 |
| --- | --- |
| `fromContainer` · `fromIndex` | 카드가 있던 컨테이너와 자리 |
| `toContainer` · `toIndex` | 놓일 컨테이너와 자리. `toIndex`는 옮길 카드를 먼저 뺀 목록에 넣을 자리입니다. |
| `moves` | 지금 놓으면 달라지는지 |
| `changesContainer` | 다른 컨테이너로 가는지 |
| `displacements` | 같은 컨테이너 안에서 비켜 줄 항목의 이동량. 다른 컨테이너로 갈 때는 비어 있습니다. |

- 놓일 컨테이너는 `containers`에 적은 것 가운데 포인터가 들어 있는 곳입니다. 어디에도 없으면 원래 컨테이너를 기준으로 계산합니다.
- 같은 컨테이너 안에서는 `Sortable`과 같은 계산(`CoreSortable.resolve`)을 씁니다. 놓일 자리와 형제의 이동량이 한 번에 나오므로, 미리 보여 준 자리와 놓는 자리가 갈라지지 않습니다.
- 다른 컨테이너에서는 포인터 위치로 넣을 자리를 정합니다.
- `axis`의 기본값은 `CoreSortableAxis.vertical`입니다.

목록 안의 `DragItem`에는 id로 만든 `key`를 주세요. Web의 `DragItem`은 id만 바뀐 것을 바로 다시 등록하지 않고 이전 id의 등록도 지우지 않으므로, 다른 카드가 올 자리는 새로 만들게 해야 합니다. 컨테이너를 넘나드는 끌기에는 `DragOverlay`를 쓰세요. Flutter는 뒤에 그리는 컬럼에 배경이 있으면, `transformOf`로 옮긴 카드가 그 뒤에 가려집니다.

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
DragScope(
  controller: controller,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CoreSpace.space8,
        children: [
          for (final column in board.keys)
            Expanded(
              child: DropZone(
                id: column,
                builder: (context, details, child) => Card(
                  variant: CoreCardVariant.outlined,
                  cardStyle: CoreCardStyle(
                    padding: const CoreEdgeInsets.all(CoreSpace.space8),
                    backgroundColor: details.isOver
                        ? const CoreColor.token(CoreColors.primaryContainer)
                        : null,
                  ),
                  child: child,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: CoreSpace.space8,
                  children: [
                    Text(column == todoId ? '할 일' : '진행 중').labelMedium.onSurfaceVariant,
                    for (final card in board[column]!)
                      DragItem(
                        key: ValueKey(card),
                        id: card,
                        label: '${card.value} 카드',
                        onDragEnd: handleDragEnd,
                        child: Card(child: Text(card.value).bodySmall.onSurface),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
      DragOverlay(
        builder: (context, session) =>
            Card(child: Text(session.activeId.value).bodySmall.onSurface),
      ),
    ],
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
DragScope(
  controller: controller,
  child: div([
    div(
      [
        for (final column in board.keys)
          div(
            [
              DropZone(
                id: column,
                builder: (context, details, child) => Card(
                  variant: CoreCardVariant.outlined,
                  cardStyle: CoreCardStyle(
                    padding: const CoreEdgeInsets.all(CoreSpace.space8),
                    backgroundColor: details.isOver
                        ? const CoreColor.token(CoreColors.primaryContainer)
                        : null,
                  ),
                  child: child,
                ),
                child: div(
                  [
                    Text(column == todoId ? '할 일' : '진행 중').labelMedium.onSurfaceVariant,
                    for (final card in board[column]!)
                      DragItem(
                        key: ValueKey(card),
                        id: card,
                        label: '${card.value} 카드',
                        onDragEnd: handleDragEnd,
                        child: div(
                          [Card(child: Text(card.value).bodySmall.onSurface)],
                          styles: Styles(raw: {'touch-action': 'none', 'user-select': 'none'}),
                        ),
                      ),
                  ],
                  classes: 'flex w-full flex-col gap-${CoreSpace.scale.space8}',
                ),
              ),
            ],
            classes: 'flex-1',
          ),
      ],
      classes: 'flex items-start gap-${CoreSpace.scale.space8}',
    ),
    DragOverlay(
      builder: (context, session) =>
          Card(child: Text(session.activeId.value).bodySmall.onSurface),
    ),
  ]),
)
```

  </TabItem>
</Tabs>

<a id="이동-제약-modifier"></a>

## 이동 제약

축 잠금 · 경계 · 격자 맞춤은 `DragScopeController(modifiers:)`에 줍니다. 그릴 때 좌표를 직접 버리지 마세요. 제약은 보이는 위치만이 아니라 끌기 위치 자체에 적용되므로, 영역 판정 · `session.pointer` · `transformOf` · 자동 스크롤이 모두 제약을 거친 좌표를 씁니다.

| 제약 | 동작 |
| --- | --- |
| `CoreDragModifiers.restrictToVerticalAxis` | 세로로만 움직입니다. |
| `CoreDragModifiers.restrictToHorizontalAxis` | 가로로만 움직입니다. |
| `CoreDragModifiers.restrictToRect` | 항목이 `DragScope`의 상자를 벗어나지 않게 합니다. 상자나 항목의 측정값이 없으면 제한하지 않습니다. |
| `CoreDragModifiers.snapToGrid(x:, y:)` | 이동량을 `x`, `y`의 배수로 맞춥니다. 0 이하인 축은 맞추지 않습니다. |

직접 만들 수도 있습니다. `CoreDragModifier`는 `CoreDragModifierInput`(`transform` · `itemRect` · `containerRect`)을 받아 `CoreDragOffset`을 돌려주는 함수입니다.

```dart
final controller = DragScopeController(
  modifiers: [
    CoreDragModifiers.snapToGrid(x: CoreSpace.space8, y: CoreSpace.space8),
    CoreDragModifiers.restrictToRect,
  ],
);
```

**순서가 중요합니다. 마지막 제약만 지켜진다고 보장됩니다.** 목록의 앞에서부터 적용하고, 앞의 결과가 다음의 입력이 됩니다. 경계로 자른 뒤 격자에 맞추면 방금 지킨 경계를 다시 넘을 수 있으므로, 꼭 지켜야 하는 제약을 맨 뒤에 둡니다.

<Note>

Web의 `DragScope`는 자기 상자 크기를 만들어지는 시점에 재는데, 브라우저에서 새로 그릴 때는 그 시점에 상자가 아직 없습니다. 평소에는 다시 재지 않아 `restrictToRect`가 제한 없이 지나갑니다. Web에서는 항목의 `onDragStart`에서 Web 컨트롤러의 `controller.measureContainer()`를 부르면 그 뒤의 이동부터 적용됩니다.

</Note>

```dart
// Web 전용: Flutter 의 컨트롤러에는 이 메서드가 없습니다.
DragItem(
  id: const CoreDragId('card'),
  onDragStart: (_) => controller.measureContainer(),
  child: card,
)
```

## 자동 스크롤

끄는 동안 끌기 위치가 `DragScope`를 감싼 스크롤 영역의 가장자리 48(논리 픽셀) 안에 들어오면 그 영역을 스크롤합니다. 가장자리에 가까울수록 빨라지고, 끝과 그 바깥에서는 초당 900입니다. 포인터를 멈춰 두어도 계속 스크롤하며, 끌기가 끝나면 멈춥니다. 키보드 끌기에도 적용됩니다.

`DragScope` **안쪽**의 스크롤 영역(컬럼마다 스크롤하는 보드 등)은 대상이 아닙니다.

| 플랫폼 | 스크롤하는 대상 |
| --- | --- |
| Flutter | `DragScope`를 감싼 가장 가까운 스크롤 위젯(`Scrollable`). 그 스크롤 방향으로만 움직입니다. |
| Jaspr Web | 감싼 조상 가운데 `overflow`가 `auto`나 `scroll`이고 실제로 내용이 넘치는 가장 가까운 요소. 페이지 자체의 기본 스크롤은 대상이 아닙니다. |

세기는 `CoreDragAutoScrollConfig`로 바꿉니다. `threshold`(기본 48)는 당기기 시작하는 가장자리 폭이고, `maxVelocity`(기본 900)는 초당 최대 이동량입니다. 둘 중 하나를 0 이하로 주면 자동 스크롤을 끕니다.

```dart
final controller = DragScopeController(
  autoScroll: const CoreDragAutoScrollConfig(
    threshold: CoreSpace.space64,
    maxVelocity: 600,
  ),
);
```

<a id="진단-diagnostics"></a>

## 진단

한 `DragScope`에서 같은 `CoreDragId`를 두 `DragItem`이나 두 `DropZone`이 등록하면 **나중에 등록한 것이 조용히 이깁니다.** 그 뒤의 끌기와 놓기가 다른 항목에 닿는데, 겉으로는 "가끔 다른 항목이 움직인다"로만 보여 원인을 찾기 어렵습니다. 항목끼리, 영역끼리는 id가 서로 달라야 합니다.

`diagnostics`의 `onWarning`을 주면 중복 등록을 알려 줍니다.

```dart
// State 에 한 번 만들고, DragScope(controller: controller, ...) 에 넘깁니다.
final controller = DragScopeController(
  diagnostics: const CoreDragDiagnosticsConfig(onWarning: print),
);
```

기본은 아무것도 알리지 않습니다(`CoreDragDiagnosticsConfig.silent`). 앱의 콘솔에 경고를 남길지는 앱이 정할 일이고, 원인을 고칠 수 있는 사람도 앱 작성자이기 때문입니다. 같은 위젯이 다시 그려지며 재등록하는 것은 경고하지 않습니다. 항목을 다른 컨테이너로 옮기거나 `key` 없이 순서를 바꾸면, 이전 자리가 등록을 지우기 전에 새 자리가 같은 id를 등록해 중복이 아니어도 경고가 올 수 있습니다.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

### 언제 쓰나

- 여러 컨테이너 사이로 항목을 옮길 때 (칸반 보드)
- 놓는 곳이 목록이 아닐 때 (휴지통, 즐겨찾기 영역)
- 캔버스에 자유롭게 배치할 때
- 끌기의 결과를 앱이 직접 해석해야 할 때

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 컴포넌트 |
| --- | --- |
| 한 목록 안에서 순서만 바꿀 때 | [Sortable](/components/sortable). 손잡이 · 제거 버튼 · 정렬 계산이 이미 들어 있습니다. |
| 떠 있는 패널 하나의 위치와 가장자리 도킹을 다룰 때 | [DraggablePanel](/components/draggable-panel) |
| 계층 목록의 노드를 끌어 옮길 때 | [Tree](/components/tree) |

### 만들 때 지킬 것

<a id="do"></a>
<a id="dont"></a>

<Cards columns="2">
<Card tone="do" eyebrow="이렇게 하세요">

목록과 함께 스크롤하는 항목은 Flutter에서 `delay`를 주어 쓸어 넘기기와 가릅니다. Web은 [터치와 스크롤](#터치와-스크롤)처럼 손잡이를 함께 씁니다.

```dart
DragItem(
  id: const CoreDragId('row-3'),
  activationConstraint: const CoreDragActivationConstraint(
    delay: Duration(milliseconds: 200),
  ),
  child: rowContent,
)
```

</Card>
<Card tone="dont" eyebrow="이렇게 하지 마세요">

`DragItem`이 스스로 위치를 옮긴다고 가정하지 않습니다. 아래 코드만으로는 끌어도 카드가 움직이지 않습니다. `transformOf`나 `DragOverlay`로 위치를 반영합니다.

```dart
DragItem(
  id: const CoreDragId('card'),
  child: card,
)
```

</Card>
<Card tone="do" eyebrow="이렇게 하세요">

꼭 지켜야 하는 제약은 `modifiers`의 마지막에 둡니다.

```dart
DragScopeController(
  modifiers: [
    CoreDragModifiers.snapToGrid(
      x: CoreSpace.space8,
      y: CoreSpace.space8,
    ),
    CoreDragModifiers.restrictToRect,
  ],
)
```

</Card>
<Card tone="dont" eyebrow="이렇게 하지 마세요">

꼭 지켜야 하는 제약을 앞에 두지 않습니다. 뒤의 격자 맞춤이 경계를 다시 넘길 수 있습니다.

```dart
DragScopeController(
  modifiers: [
    CoreDragModifiers.restrictToRect,
    CoreDragModifiers.snapToGrid(
      x: CoreSpace.space8,
      y: CoreSpace.space8,
    ),
  ],
)
```

</Card>
<Card tone="do" eyebrow="이렇게 하세요">

끌 수 있는 항목에는 무엇인지 알 수 있는 `label`을 줍니다. 조작법은 `hint`에 적습니다.

</Card>
<Card tone="dont" eyebrow="이렇게 하지 마세요">

끌기를 옮기는 유일한 방법으로 두지 않습니다. 끌기 어려운 사람이 쓸 버튼이나 메뉴를 함께 둡니다.

</Card>
</Cards>

<a id="접근성-accessibility"></a>

## 접근성

모션 감소 · 고대비 · 터치 영역처럼 모든 컴포넌트에 공통인 항목은 [전역 접근성 축](/accessibility)에 정리되어 있습니다.

### 역할

| 부분 | Flutter | Jaspr Web |
| --- | --- | --- |
| `DragItem` | `Semantics(enabled:, label:, hint:)`. 따로 정하는 역할이 없고 "집혀 있음" 상태도 싣지 않습니다. | `role="application"`, `aria-grabbed`(끄는 동안 `true`), `aria-disabled`, `tabindex`(`0`, 비활성은 `-1`). `keyboardDraggable: false`면 이 네 가지를 붙이지 않습니다. `aria-label`(`label`)과 `aria-description`(`hint`)은 `keyboardDraggable` 값과 상관없이, 값을 주면 붙습니다. |
| `DropZone` | `Semantics(container: true)`만 둡니다. | `aria-dropeffect`(끌기가 위에 있으면 `move`, 아니면 `none`), 비활성이면 `aria-disabled="true"`. 역할과 이름은 붙이지 않습니다. |
| `DragScope` | 역할이 없습니다. | 역할이 없습니다. `announcements`가 켜져 있으면 숨은 라이브 영역(`aria-live="polite"`, `aria-atomic="true"`)을 함께 둡니다. |
| `DragHandle` · `DragOverlay` | 역할이 없습니다. | 역할이 없습니다. |

Web의 `DragItem`이 `role="application"`을 쓰는 것은 키 때문입니다. 이 역할이 없으면 스크린 리더의 읽기 모드가 화살표 키를 자기 가상 커서에 써서, 키가 항목에 닿지 않고 키보드 끌기가 동작하지 않을 수 있습니다.

### 키보드

`DragItem`에 포커스가 있을 때의 동작이며, 두 플랫폼이 같은 키를 씁니다.

| 키 | 동작 |
| --- | --- |
| `Tab` · `Shift+Tab` | 앱의 포커스 순서대로 이동합니다. 활성이고 `keyboardDraggable`인 `DragItem`은 항목 자체가 탭 정지 하나입니다. |
| `Space` · `Enter` | 항목을 집습니다. 집은 상태면 지금 자리에 놓습니다. |
| `←` `→` `↑` `↓` | 집은 뒤 끌기 위치를 `keyboardDragStep`(기본 25 논리 픽셀)만큼 옮깁니다. |
| `Escape` | 집은 뒤 끌기를 취소합니다. |

- 키보드 끌기는 항목의 가운데에서 시작하고, 포인터 끌기와 같은 판정과 콜백을 씁니다.
- 집지 않은 상태의 화살표와 `Escape`는 처리하지 않습니다. 앱이나 브라우저의 원래 동작으로 넘어갑니다.
- 다음 `DropZone`으로 건너뛰는 키는 없습니다.
- `DragHandle`은 포커스를 받지 않습니다. 손잡이를 두어도 키보드 끌기는 항목에서 시작합니다.
- 비활성 항목과 `keyboardDraggable: false`인 항목은 이 키들을 처리하지 않습니다.

### 스크린 리더

항목의 이름은 `label`, 설명은 `hint`에서 옵니다. 둘 다 선택 파라미터이고 언어별 기본 문구가 없습니다. 주지 않으면 컴포넌트가 붙이는 이름이 없으므로, 끌 수 있는 항목에는 `label`을 주세요.

`DragScope`는 아래 네 순간을 앱의 언어로 알립니다. Flutter는 플랫폼 알림(`SemanticsService`)을 쓰며 플랫폼이 알림을 지원하지 않으면 건너뜁니다. Web은 숨은 라이브 영역에 문장을 넣습니다.

| 순간 | 한국어 | 영어 |
| --- | --- | --- |
| 집기 | 집었어요. | Picked up. |
| 놓는 영역에 들어감 | 드롭 대상 위예요. | Over a drop target. |
| 놓기 | 놓았어요. | Dropped. |
| 취소 | 취소했어요. | Cancelled. |

- 화살표로 옮긴 거리는 알리지 않습니다. 영역에서 벗어나거나 같은 영역 위에 계속 있는 것도 알리지 않습니다.
- 영역 밖에 놓아도 놓기 문장이 나옵니다. 문장에는 항목이나 영역의 이름이 없습니다.
- 시작하는 순간 이미 영역 위라면 집기와 영역 진입이 이어서 일어납니다. 보드의 카드처럼 영역 안에 있는 항목이 해당합니다. Jaspr Web에서는 두 문장이 같은 화면 갱신에 합쳐져 라이브 영역에 영역 진입 문장만 남고, 집었다는 문장은 전달되지 않습니다. Flutter는 두 안내를 따로 보냅니다.
- `announcements: false`로 끕니다.

#### 안내 문장 바꾸기

`controller.describeAnnouncement`에 함수를 넣으면 네 순간의 문장을 바꿀 수 있습니다. `null`을 돌려주면 기본 문장을 씁니다. 그 밖의 순간은 `controller.announce(message)`로 알립니다. `announcements: false`면 직접 넣은 문장도 나오지 않습니다. 집기 · 놓기 · 취소 문장은 항목의 `onDragStart` · `onDragEnd` · `onDragCancel`이 불리기 전에 정해집니다.

```dart
controller.describeAnnouncement = (announcement) => switch (announcement) {
  CoreDragAnnouncement.dropped => '카드를 놓았어요.',
  _ => null,
};
```

### 포커스 관리

- 오버레이가 아니므로 포커스를 옮겨 들이거나, 가두거나, 되돌리는 동작이 없습니다.
- 집기 · 놓기 · 취소는 포커스를 옮기지 않습니다.
- 집은 채로 포커스가 다른 곳으로 가도 끌기는 끝나지 않습니다([알려진 제약](#알려진-제약)).
- 항목을 다른 컨테이너로 옮겨 새로 만들면 포커스가 따라가지 않습니다. 필요하면 앱이 옮깁니다.
- 비활성 항목과 `keyboardDraggable: false`인 항목은 탭 순서에 들어가지 않습니다. Flutter는 포커스를 받을 수 없게 하고, Web은 비활성에 `tabindex="-1"`을 두고 `keyboardDraggable: false`에는 `tabindex`를 두지 않습니다.
- `DragOverlay`는 포커스를 가져가지 않습니다.

#### Flutter에서 포커스 표시 그리기

Flutter의 `DragItem`은 포커스 표시를 그리지 않습니다. 항목 안에서 `Focus.of(context)`를 읽어 직접 그립니다.

```dart
DragItem(
  id: const CoreDragId('card'),
  label: '명세 작성 카드',
  child: Builder(
    builder: (context) => FocusOutline(
      focused: Focus.of(context).hasPrimaryFocus,
      child: Card(child: Text('명세 작성').bodyMedium.onSurface),
    ),
  ),
)
```

### 알려진 제약

| 플랫폼 | 제약 | 대신 할 일 |
| --- | --- | --- |
| Jaspr Web | `keyboardDraggable`이 켜진(기본) `DragItem`은 끌지 않을 때도 `role="application"`입니다. 스크린 리더가 항목 안의 글 · 링크 · 버튼을 평소의 읽기 모드로 훑기 어렵습니다. | 읽을 내용은 항목 밖에 두고 항목 안에는 `DragHandle`처럼 필요한 것만 둡니다. `keyboardDraggable: false`는 역할과 탭 정지를 빼지만 키보드 끌기도 없어지므로, 키보드로 옮길 방법을 따로 둡니다. Web `DragItem`은 `attributes`를 받지 않아 `role`을 다른 값으로 바꿀 수 없습니다. |
| Jaspr Web | 항목 안의 입력란 · 버튼 · 링크에서 누른 `Space`와 `Enter`도 항목이 받아, 원래 동작을 막고 끌기를 시작합니다. 입력란에 띄어쓰기를 넣을 수 없습니다. | 조작 요소를 `DragItem` 밖에 둡니다. `DragHandle`을 두어도 키 처리는 항목에 남습니다. `keyboardDraggable: false`면 항목이 키를 받지 않지만 키보드 끌기도 없어집니다. |
| Flutter | 항목 안의 `TextField`처럼 `Space` · `Enter`를 스스로 가져가지 않는 위젯에서 누른 키도 항목이 받아 끌기를 시작합니다. CoUI `Button`은 먼저 가져갑니다. | 입력란은 `DragItem` 밖에 둡니다. |
| 공통 | 드롭 대상까지 화살표 키로 여러 번 옮겨야 합니다. | 영역이 멀리 떨어진 화면에서는 `keyboardDragStep`을 키웁니다. 대신 세밀한 이동이 어려워집니다. |
| 공통 | 집은 채 포커스를 옮겨도 취소되지 않습니다. 이때 다른 `DragItem`에서 `Space`나 `Enter`를 누르면 새로 집지 않고, 들고 있던 항목의 끌기 위치가 그 항목의 가운데로 옮겨 갑니다. | 원래 항목으로 돌아가 놓거나 `Escape`로 취소합니다. |
| 공통 | `Space`나 `Enter`를 누르고 있어 입력이 반복되면 그때마다 집기와 놓기가 번갈아 일어납니다. | 짧게 한 번씩 누릅니다. |
| 공통 | `restrictToRect`를 쓸 때 키보드로 경계 밖까지 누른 화살표도 거리에 쌓입니다. 되돌아오려면 넘어간 만큼 반대 화살표를 더 눌러야 합니다. | `Escape`로 취소하고 다시 집습니다. |
| 공통 | 누르기만으로 집고 놓는 동작이 없습니다. 포인터로 끌거나 키보드 키로 옮깁니다. | 끌지 않고 옮길 버튼이나 메뉴를 함께 둡니다. |
| 공통 | `DragOverlay`의 사본은 보조 기술에서 숨기지 않습니다. | `builder`에서 사본을 직접 숨깁니다. Flutter는 `ExcludeSemantics`로, Web은 `aria-hidden="true"`를 준 요소로 감쌉니다. |
| Flutter | `DragItem`에는 `aria-grabbed`에 해당하는 상태가 없고, `DropZone`은 끌기가 위에 있는 상태와 비활성 상태를 보조 기술에 싣지 않습니다. `DragScope`의 순간별 알림은 별개입니다. | `DragScope.maybeOf(context)`의 `activeId` · `overId` · `session`을 읽어 `Semantics`나 알림을 직접 붙입니다. |
| Flutter | `DragItem`은 포커스 표시를 그리지 않습니다. | [포커스 표시를 직접 그립니다](#flutter에서-포커스-표시-그리기). |

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

끌기의 시작 조건 · 영역 판정 · 제약 · 보드 계산은 두 플랫폼이 같은 `coui_core` 코드를 씁니다. 아래는 입력, 측정, 그리는 방식의 차이입니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 포인터 입력 | 제스처 인식기. `delay`가 있으면 지연 multi-drag 인식기를 씁니다. | `pointerdown` 뒤에 `document`의 포인터 이벤트를 받습니다. |
| 마우스 버튼 | 기본 버튼만 | 버튼을 가리지 않습니다. |
| `delay` | 시간이 차기까지 가만히 누릅니다. | 시간이 지난 뒤의 첫 이동에서 시작합니다. |
| 터치 | 스크롤 영역과 제스처를 겨룹니다. | `touch-action`을 앱이 정합니다. |
| 키보드 | `Focus`의 키 이벤트 | DOM `keydown` |
| 항목 안 버튼의 `Space` · `Enter` | CoUI `Button`이 먼저 받습니다. | 항목이 가로챕니다. |
| 항목 안 입력란의 `Space` · `Enter` | `TextField`처럼 키를 가져가지 않으면 항목도 받습니다. | 항목이 가로챕니다. |
| 측정 좌표 | 렌더 상자의 위치를 `DragScope` 원점 기준으로 바꿉니다. | DOM 상자의 위치를 `DragScope` 원점 기준으로 바꿉니다. |
| 항목 · 영역을 다시 재는 때 | 컴포넌트를 다시 그린 프레임 뒤 | 크기가 바뀔 때, 끌기 상태가 바뀔 때. 끄는 항목은 집기 직전에 잽니다. |
| 만드는 상자 | `DragScope`는 레이아웃 상자를 더하지 않습니다. | `DragScope`는 웹 전용 파라미터를 주지 않으면 `inline-flex` 상자를 하나 그려 내용만큼의 폭을 씁니다. `DragItem` · `DragHandle` · `DropZone`은 각각 `<div>`로 감쌉니다. |
| `restrictToRect` | 적용됩니다. | 브라우저에서 새로 그린 `DragScope`는 [상자를 다시 재야](#이동-제약) 합니다. |
| `controller` 교체 | 새 컨트롤러에 다시 연결합니다. | 하위 항목에는 새 컨트롤러를 넘기지만 측정 기준 · 다시 그리기 · 안내는 다시 연결하지 않아 끊깁니다. 처음 넘긴 컨트롤러를 바꾸지 말고 계속 넘기세요. |
| 컨트롤러 구독 | `ChangeNotifier`의 `addListener` · `removeListener` | `addListener`가 해제 함수를 돌려줍니다. |
| `DragItem` · `DropZone`의 id나 `data` 교체 | 다시 그릴 때 새 값으로 등록합니다. | 끌기 상태가 바뀔 때 새 값으로 등록하고, 이전 id의 등록은 지우지 않습니다. id가 달라지면 `key`로 새로 만드세요. |
| 알림 | `SemanticsService` | `aria-live="polite"` 영역 |
| 자동 스크롤 대상 | 감싼 `Scrollable` | `overflow`로 스크롤하는 조상 |
| `delay` 끌기의 `inputKind` | `touch` | `pointer` |
| 사본 | `Overlay`에 그립니다. | `position: fixed`로 그립니다. |

<a id="props-parameters"></a>

## API

`W`는 Flutter의 `Widget`, Jaspr Web의 `Component`입니다. 다섯 컴포넌트의 이름 있는 파라미터는 두 플랫폼이 같고, Web의 `DragScope`에만 웹 전용 파라미터가 하나 더 있습니다. `child`와 빌더의 타입은 플랫폼을 따릅니다. 모두 `key`를 받으며, `copyWith`와 `withStyle`은 없습니다.

### DragScope

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `W` | 필수 | 이 끌기 상태를 함께 쓸 내용 |
| `controller` | `DragScopeController?` | `null` | 직접 만든 컨트롤러. `null`이면 `DragScope`가 만들고 정리합니다. 직접 만든 것은 앱이 `dispose`합니다. |
| `announcements` | `bool` | `true` | 끌기의 네 순간을 스크린 리더에 알릴지 |

웹 전용 파라미터입니다.

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `originElementId` | `String?` | 이미 그리고 있는 요소를 측정 기준으로 삼을 때 주는 HTML id |

`DragScope.maybeOf(context)`는 가장 가까운 `DragScope`의 컨트롤러를 돌려주고, 없으면 `null`입니다. 이 값을 읽은 위젯은 끌기 상태가 바뀌면 다시 그려집니다.

### DragScopeController

`State`에 한 번 만들어 넘기고, `build` 안에서 새로 만들지 않습니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `modifiers` | `Iterable<CoreDragModifier>` | `const []` | 모든 이동에 순서대로 적용하는 [이동 제약](#이동-제약) |
| `autoScroll` | `CoreDragAutoScrollConfig` | `CoreDragAutoScrollConfig.standard` | [자동 스크롤](#자동-스크롤) 세기 |
| `diagnostics` | `CoreDragDiagnosticsConfig` | `CoreDragDiagnosticsConfig.silent` | 중복 id 등록을 알려 받는 설정([진단](#진단)) |

| 하는 일 | 멤버 |
| --- | --- |
| 끌리는 항목, 아래의 영역, 진행 중인 끌기 읽기. 시작 전에는 모두 `null`입니다. | `activeId` · `overId` · `session` |
| 끌기 상태와 그 상태를 움직이는 객체 | `state` · `runtime` |
| 등록된 항목 · 영역의 측정값과 `data` | `registry`의 `itemRects` · `dropZoneRects` · `itemData(id)` · `dropZoneData(id)` |
| 항목의 이동량 | `transformOf(id)` |
| 영역이 그릴 값 | `detailsForZone(id)` |
| 안내 문장 | `describeAnnouncement` · `announce(message)` |
| 상태 변화 듣기 | `addListener` |
| 정리 | `dispose()` |
| 범위 상자의 크기 다시 재기(Web) | `measureContainer()` |

### DragItem

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `id` | `CoreDragId` | 필수 | 항목을 구분하는 값. 같은 `DragScope`의 항목끼리 겹치지 않아야 합니다. |
| `child` | `W` | 필수 | 끌 수 있는 내용 |
| `enabled` | `bool?` | `null` (`true`) | 끌 수 있는지 |
| `data` | `Object?` | `null` | 항목과 함께 등록하는 앱의 값 |
| `activationConstraint` | `CoreDragActivationConstraint` | `CoreDragActivationConstraint.immediate` | 포인터 끌기의 [시작 조건](#시작-조건) |
| `keyboardDragStep` | `double` | `25` | 화살표 키 한 번에 옮기는 거리(논리 픽셀) |
| `keyboardDraggable` | `bool` | `true` | 항목이 키보드 포커스를 받고 키보드 끌기를 할지. `false`는 안쪽 부품이 키보드 조작을 맡을 때 쓰며, 포인터 끌기는 그대로입니다. |
| `label` | `String?` | `null` | 스크린 리더에 전할 이름 |
| `hint` | `String?` | `null` | 스크린 리더에 전할 설명 |
| `onDragStart` | `CoreDragStartCallback?` | `null` | 끌기가 시작될 때 |
| `onDragMove` | `CoreDragMoveCallback?` | `null` | 끌기 위치가 갱신될 때마다 |
| `onDragEnd` | `CoreDragEndCallback?` | `null` | 놓았을 때. `event.overId`로 영역을 확인합니다. |
| `onDragCancel` | `CoreDragCancelCallback?` | `null` | 놓지 않고 끝났을 때 |

### DragHandle

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `W` | 필수 | 포인터로 잡는 면 |

### DropZone

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `id` | `CoreDragId` | 필수 | 영역을 구분하는 값. 같은 `DragScope`의 영역끼리 겹치지 않아야 합니다. |
| `child` | `W` | 필수 | 영역의 내용 |
| `builder` | `DropZoneBuilder?` | `null` | [영역의 상태](#드롭-영역의-상태)를 받아 `child`를 감싸 그립니다. |
| `enabled` | `bool?` | `null` (`true`) | 놓는 대상이 되는지 |
| `data` | `Object?` | `null` | 영역과 함께 등록하는 앱의 값 |

### DragOverlay

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `builder` | `DragOverlayBuilder` | 필수 | 진행 중인 끌기를 받아 사본을 만듭니다. |

### 빌더와 id 타입

두 빌더의 모양입니다. Jaspr Web에서는 `Widget` 자리가 `Component`입니다.

```dart
typedef DropZoneBuilder =
    Widget Function(BuildContext context, CoreDropZoneDetails details, Widget child);

typedef DragOverlayBuilder = Widget Function(BuildContext context, CoreDragSession session);
```

`CoreDragId(String value)`는 `value`가 같으면 같은 id입니다. 같은 항목에는 다시 그려도 같은 id를 주세요. `CoreDragSession`은 `activeId`, 시작 위치 `origin`, 지금 위치 `pointer`, `inputKind`, 이동량 `transform`을 가집니다. 좌표는 `DragScope`의 왼쪽 위를 기준으로 합니다.

## 관련 컴포넌트

<Cards columns="3">
<Card title="Sortable" href="/components/sortable" more="Sortable 보기">

한 목록 안의 순서만 바꾸면 될 때 씁니다.

</Card>
<Card title="DraggablePanel" href="/components/draggable-panel" more="DraggablePanel 보기">

화면에 떠 있는 패널 하나를 옮기고 가장자리에 붙일 때 씁니다.

</Card>
<Card title="Tree" href="/components/tree" more="Tree 보기">

계층 목록의 노드를 끌어 옮길 때 씁니다.

</Card>
</Cards>

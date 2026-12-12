---
title: Table
description: 행·열·셀 구조의 데이터 테이블. rowSpan/columnSpan, hover/selection, flex · 고정 · 내용 맞춤 사이징, frozen cells, 드래그 리사이즈를 지원한다.
category: layout
platforms: [flutter, web]
related: [card, pagination]
tags: [data, grid, table, sortable]
template: v2
source: layout/table
---

# Table

<a id="live-preview"></a>

## 플레이그라운드

열 크기 · 푸터 행 · 선택 행 · 줄무늬 · 바깥 테두리를 바꿔 보고, 만들어진 코드를 복사하세요.

<Playground component="table" />

| 열 크기 | 미리보기 |
| --- | --- |
| `flex` | 기본값입니다. 세 열이 폭을 똑같이 나눠 갖습니다. |
| `intrinsic` | 첫 열과 마지막 열은 내용 크기(`CoreIntrinsicTableSize`)이고, 가운데 열이 남는 폭을 갖습니다. |
| `fixed` | 모든 열이 `CoreFixedTableSize(CoreSpace.space88)`입니다. |
| `resizable` | `ResizableTable`로 바뀝니다. 열 사이의 경계나 행의 아래 경계를 끌어 크기를 바꿉니다. 핸들은 폭이 좁으며, 마우스 포인터를 경계에 맞추면 칠해집니다. |

`Table`은 행(`CoreTableRowData<W>`)과 셀(`CoreTableCellData<W>`)의 목록을 받아 표를 그립니다. `W`는 Flutter의 `Widget`, Web의 `Component`입니다. 셀 단위의 hover · 선택, 행 · 열 병합(`rowSpan` · `columnSpan`), flex · 고정 · 내용 크기의 열과 행, 고정 행 · 열(`frozenCells`)과 스크롤 위치를 받습니다. 열이나 행의 크기를 끌어서 바꿔야 하면 `ResizableTable`과 `ResizableTableController`를 씁니다. 두 플랫폼이 같은 데이터 타입과 같은 이름의 속성을 쓰지만, 그리는 방식과 일부 동작은 다릅니다([플랫폼 차이](#플랫폼-차이)).

## Flutter에서 목록 데이터 표시하기

`Table.data<T, S>`에 현재 페이지의 항목과 `TableColumnDef<T, S>` 목록을 전달합니다.
높이가 제한된 영역에서는 보이는 행과 그 주변만 만들고, 세로로 스크롤할 때 열 제목을 고정합니다.

```dart
Table.data<String, String>(
  items: const ['Atlas', 'Index'],
  columns: [
    TableColumnDef(
      id: 'title',
      headerText: '제목',
      width: 200,
      resizable: true,
      cellBuilder: (_, title) => Text(title),
    ),
  ],
  enableColumnResize: true,
)
```

`enableColumnResize`를 켜고 열에 `resizable: true`를 주면 머리글의 끝 경계(오른쪽에서 왼쪽으로 쓰는 언어에서는 왼쪽 경계)를 끌어 폭을 바꿉니다. 경계선은 포인터를 올리거나 끄는 동안에만 칠해집니다. 폭은 `minWidth`(기본 50)와 `maxWidth` 사이에 머물고, 바뀔 때마다 `onColumnResized`가 열 번호와 새 폭을 알려 줍니다. 정한 폭을 두었다가 다시 쓰려면 `TableResizeController(columnWidths: …)`에 담아 넘깁니다.

`expandColumnsToFill`로 열을 보이는 폭에 맞춘 표는 늘 그 폭을 채웁니다. 끈 경계는 포인터를 따라가고, 마지막 열이 남는 폭을 받아 빈틈이 생기지 않습니다. 그래서 마지막 열에는 끄는 경계가 없고, 그 사이의 열은 폭이 그대로입니다. 열이 보이는 폭보다 넓어 가로로 스크롤하는 표에서는 모든 `resizable` 열에 경계가 있습니다.

`sortState`와 `onSortChanged`로 정렬 방향을 받아 목록을 다시 조회할 수 있습니다.
페이지 번호는 1부터 시작하며, `onSelectAll`은 현재 페이지를 기준으로 동작합니다.
열의 표시와 순서를 바꾸는 화면에서는 `toolbarBuilder`에서 가시성 컨트롤러를 받고,
`enableColumnReorder`로 헤더 드래그를 켭니다. 푸터에는 `Pagination`을 배치할 수 있습니다.

## 구조

표는 행으로, 행은 셀로 이루어집니다. 마지막 행에서 시작하는 셀을 빼면 셀마다 아래에 구분선이 있고, 세로선은 없습니다. 바깥 테두리와 표 전체의 배경은 기본으로 없습니다.

<Anatomy demo="table/anatomy">
<AnatomyItem part="container" name="Container">

표 전체입니다. 모서리 반지름의 기본값은 8입니다. 배경이 없어 표가 놓인 면이 비칩니다.

</AnatomyItem>
<AnatomyItem select="[role=columnheader]" side="top" name="header">

머리글 행의 셀입니다. 글자는 `labelMedium`에 `onSurfaceSubtle` 색이고, 안쪽 여백은 세로 10 · 가로 12입니다.

</AnatomyItem>
<AnatomyItem select="[role=row] > [role=cell]:last-child" side="right" name="cell">

본문 행의 셀입니다. 글자는 `labelLarge`이고, 안쪽 여백은 세로 12 · 가로 12입니다. 내용은 세로 가운데에 놓입니다.

</AnatomyItem>
<AnatomyItem select="[role=row]:last-child > [role=cell]" side="left" name="footer">

푸터 행의 셀입니다. 본문 셀과 글자 · 여백이 같고, `surfaceContainer` 배경을 가집니다.

</AnatomyItem>
</Anatomy>

<a id="기본-사용법-basic-usage"></a>
<a id="동작-스펙-behavior"></a>

## 행과 셀

`rows`에 적은 순서대로 행을 그리고, 각 행의 `cells`가 왼쪽부터 놓입니다. 열 수는 행마다 `columnSpan`을 더한 값 가운데 가장 큰 값입니다.

<Code language="dart" title="Flutter · Web 공통">
Table(
  rows: [
    CoreTableRowData.header(
      cells: [
        CoreTableCellData(child: Text('이름')),
        CoreTableCellData(child: Text('상태')),
        CoreTableCellData(child: Text('역할')),
      ],
    ),
    CoreTableRowData(
      cells: [
        CoreTableCellData(child: Text('김코드')),
        CoreTableCellData(
          child: Badge(tone: CoreBadgeTone.primary, child: Text('활성')),
        ),
        CoreTableCellData(child: Text('관리자')),
      ],
    ),
  ],
)
</Code>

`rows:`에 바로 적으면 타입 인자가 문맥에서 정해져 같은 코드를 두 플랫폼에서 씁니다. 행 목록을 변수나 함수로 따로 만들 때는 Flutter는 `List<CoreTableRowData<Widget>>`, Web은 `List<CoreTableRowData<Component>>`로 타입을 적어 두면 분명합니다.

### 행의 종류

행의 `kind`가 머리글 · 본문 · 푸터의 모습을 고릅니다.

| 만드는 법 | `kind` | 기본 모습 | 셀의 역할 |
| --- | --- | --- | --- |
| `CoreTableRowData(...)` | `body` | 배경 없음, `labelLarge`, 여백 세로 12 · 가로 12 | `cell` |
| `CoreTableRowData.header(...)` | `header` | 투명한 배경, `labelMedium` · `onSurfaceSubtle`, 여백 세로 10 · 가로 12 | `columnheader` |
| `CoreTableRowData.footer(...)` | `footer` | `surfaceContainer` 배경, `labelLarge`, 여백 세로 12 · 가로 12 | `cell` |

### 셀 병합

`columnSpan`은 셀이 차지하는 열 수, `rowSpan`은 차지하는 행 수입니다. 기본값은 둘 다 1입니다.

<Preview demo="table/span" />

<Code language="dart" title="Flutter · Web 공통">
Table(
  rows: [
    CoreTableRowData.header(
      cells: [
        CoreTableCellData(child: Text('이름')),
        CoreTableCellData(child: Text('담당 업무')),
        CoreTableCellData(child: Text('팀')),
      ],
    ),
    CoreTableRowData(
      cells: [
        CoreTableCellData(child: Text('김코드')),
        CoreTableCellData(child: Text('디자인')),
        CoreTableCellData(rowSpan: 2, child: Text('플랫폼')),
      ],
    ),
    // 셋째 열은 위의 rowSpan 셀이 덮으므로 적지 않습니다.
    CoreTableRowData(
      cells: [
        CoreTableCellData(child: Text('이코드')),
        CoreTableCellData(child: Text('문서 작성')),
      ],
    ),
    CoreTableRowData.footer(
      cells: [
        CoreTableCellData(child: Text('합계')),
        CoreTableCellData(columnSpan: 2, child: Text('2명')),
      ],
    ),
  ],
)
</Code>

**`rowSpan` 셀은 맨 오른쪽 열에 두세요.** 두 플랫폼은 셀의 자리를 다르게 정합니다.

- Flutter는 행마다 첫 열부터 `columnSpan`만큼 차례로 놓습니다. 위 행의 `rowSpan` 셀이 차지한 자리를 건너뛰지 않습니다.
- Web은 위 행의 `rowSpan` 셀이 차지한 자리를 건너뛰고 다음 빈 칸에 놓습니다.

그래서 왼쪽이나 가운데 열에 `rowSpan`을 두면 같은 `rows`가 두 플랫폼에서 다르게 놓입니다. 덮이는 자리가 맨 오른쪽이면, 다음 행에서 그 셀을 적지 않는 것만으로 두 플랫폼이 같은 자리에 그립니다. 여러 열에 `rowSpan`을 둘 때는, 아래의 모든 행에서 덮이는 자리가 오른쪽 끝에 이어져야 합니다.

- `rowSpan` · `columnSpan`을 센 뒤에도 모든 행이 열을 빠짐없이 채워야 합니다. 셀이 모자라면 Flutter는 그 자리를 비워 두고, Web은 다음 행의 셀이 그 자리로 올라옵니다.
- 구분선은 셀이 시작한 행이 마지막 행인지로 정합니다. 위 행에서 시작해 마지막 행까지 내려오는 셀은 아래에 선이 남습니다.
- Flutter에서는 내용 크기 열에서 시작하는 `columnSpan` 셀이 flex 열까지 걸치면, flex 열이 남는 폭보다 좁게 계산되어 열 폭의 합이 부모의 폭에 못 미칩니다. 그런 병합 셀은 flex 열에서 시작하게 하세요.

## 열과 행 크기

열과 행의 크기는 `CoreTableSize` 세 가지 가운데 하나입니다.

<Preview demo="table/column-sizes" />

| 타입 | 뜻 | Flutter | Jaspr Web |
| --- | --- | --- | --- |
| `CoreFlexTableSize(flex: 1)` | 남는 크기를 `flex` 비율로 나눕니다. | 그 방향의 크기가 정해진 부모가 필요합니다. 없으면 크기가 0입니다. | CSS Grid의 `fr` 트랙 |
| `CoreFixedTableSize(CoreSpace.space96)` | 정한 크기를 씁니다. | 논리 px 그대로 | 같은 값을 `rem`으로 바꿉니다(16이 1rem). |
| `CoreIntrinsicTableSize()` | 내용에 맞춥니다. | 가장 큰 내용의 크기 | CSS Grid의 `auto` 트랙. flex 열이 하나도 없으면 남는 폭을 나눠 받아 내용보다 넓어질 수 있습니다. |

- 열은 `columnWidths[열 번호]`를 쓰고, 없으면 `defaultColumnWidth`(기본 `CoreFlexTableSize()`)를 씁니다.
- 행은 `rowHeights[행 번호]`를 쓰고, 없으면 `defaultRowHeight`(기본 `CoreIntrinsicTableSize()`)를 씁니다.
- 번호는 0부터 셉니다. 행 번호는 머리글과 푸터를 포함한 `rows`의 순서입니다.

<Code language="dart" title="Flutter · Web 공통">
Table(
  columnWidths: const {
    0: CoreFixedTableSize(CoreSpace.space96),
    1: CoreFlexTableSize(flex: 2),
    2: CoreIntrinsicTableSize(),
  },
  rows: rows,
)
</Code>

<Note>

Flutter에서 가로 스크롤 뷰, `ScrollableClient`, `Row`의 직계 자식처럼 폭에 제한이 없는 자리에 두면 flex 열의 폭이 0이 되어 보이지 않습니다. 그런 자리에서는 모든 열을 고정 크기나 내용 크기로 정하세요. 행에 flex를 쓸 때도 높이가 정해진 부모가 필요합니다. 세로 스크롤 뷰 안에서는 flex 행의 높이가 0입니다.

</Note>

## 끌어서 크기 조절

`ResizableTable`은 열 폭과 행 높이를 `ResizableTableController`에서 읽고, 셀의 오른쪽과 아래 경계에 끌기 핸들을 둡니다. 핸들은 평소에는 투명하고, 포인터를 올리거나 끄는 동안에만 칠해집니다.

<Preview demo="table/resizable" />

<Note>

웹 문서의 이 그림은 브라우저에서 실행되지 않는 화면이라 크기가 바뀌지 않습니다. [플레이그라운드](#플레이그라운드)에서 열 크기를 `resizable`로 골라 확인하세요.

</Note>

컨트롤러는 상태를 가진 객체입니다. `State`에서 한 번 만들고 `dispose`합니다. 두 플랫폼의 코드가 같습니다.

<Code language="dart" title="State 클래스 안">
late final controller = ResizableTableController(
  defaultColumnWidth: CoreSpace.space96,
  defaultRowHeight: CoreSpace.space56,
  columnWidths: {1: CoreSpace.space160},
  defaultWidthConstraint: const CoreConstrainedTableSize(min: CoreSpace.space64),
);

@override
void dispose() {
  controller.dispose();
  super.dispose();
}
</Code>

<Code language="dart" title="build 안">
ResizableTable(controller: controller, rows: rows)
</Code>

### 조절 방식

`columnResizeMode`와 `rowResizeMode`는 `CoreTableCellResizeMode`입니다.

| 값 | 끌었을 때 | 핸들 |
| --- | --- | --- |
| `reallocate`(열의 기본값) | 경계의 한쪽이 늘고 반대쪽이 그만큼 줄어, 제약의 `max`에 닿지 않는 한 전체 크기가 유지됩니다. 줄어드는 칸이 최소 크기에 닿으면 그 너머의 칸이 이어서 줄어듭니다. 더 줄일 칸이 모자라면 마지막으로 반영한 크기에 머뭅니다. | 마지막 열(행)의 바깥 경계에는 없습니다. |
| `expand`(행의 기본값) | 끈 칸만 바뀌고, 표 전체의 크기가 함께 바뀝니다. | 마지막 열(행)에도 있습니다. |
| `none` | 그 방향은 조절하지 않습니다. | 없습니다. |

병합한 셀의 핸들은 그 셀이 걸친 마지막 열(행)의 크기를 바꿉니다.

### 크기 제약

- `defaultWidthConstraint` · `defaultHeightConstraint`는 모든 열 · 행에 적용합니다. `widthConstraints` · `heightConstraints`에 번호를 적으면, 그 열 · 행은 기본 제약 대신 적은 제약의 `min`과 `max`를 모두 씁니다.
- **제약을 줄 때는 `min`을 늘 적으세요.** `CoreConstrainedTableSize`의 `min`을 생략하면 음의 무한대입니다. 그러면 `reallocate`에서 줄어드는 칸의 계산값이 0보다 작아질 수 있고, 컨트롤러는 음수를 받지 않아 그 칸은 그대로인 채 늘어나는 칸만 커질 수 있습니다.
- `reallocate`에서 늘어나는 칸이 `max`에 닿으면, 그 칸은 `max`에 멈추지만 반대쪽 칸은 끈 거리만큼 계속 줄어 표 전체가 좁아집니다(행이면 낮아집니다).
- 처음에 넘긴 기본 크기와 `columnWidths` · `rowHeights`의 값은 제약으로 맞추지 않습니다. 제약 범위 안의 값을 넘기세요.

코드에서 크기를 바꾸려면 `controller.resizeColumn(1, CoreSpace.space120)`처럼 부릅니다. 제약 범위로 맞춰 적용하고, 값이 바뀌면 `true`를 돌려주며 표를 다시 그립니다.

### `Table`과 다른 점

- 크기는 컨트롤러가 정합니다. `columnWidths` · `rowHeights` · `defaultColumnWidth` · `defaultRowHeight` 파라미터는 없습니다.
- 모든 열과 행이 고정 크기입니다. 행 높이는 내용에 맞춰 늘어나지 않으므로 내용이 들어갈 크기를 주세요.
- 스크롤을 만들지 않습니다. 열 폭의 합이 부모보다 넓으면 기본 `clipBehavior`에서 넘친 부분이 잘립니다.
- Web의 `ResizableTable`은 `frozenCells` · `horizontalOffset` · `verticalOffset`을 받지만 반영하지 않습니다.

## 상태

<Preview demo="table/states" />

<Note>

웹 문서의 이 그림은 브라우저에서 실행되지 않는 화면이라 hover가 반응하지 않습니다.

</Note>

| 상태 | 정하는 값 | 모습 | 동작 |
| --- | --- | --- | --- |
| 선택 | `CoreTableRowData.selected` 또는 `CoreTableCellData.selected` | 배경 `rowSelectedColor`(기본 `surfaceContainerHigh`) | 눌러도 저절로 바뀌지 않습니다. 새 `rows`를 만들어 넘깁니다. |
| 비활성 | `CoreTableCellData.enabled: false` | 글자색 `disabledForegroundColor`(기본 `disabledContent`) | 그 셀은 hover 강조를 받지 않고, `onPressed`를 부르지 않습니다. |
| hover | 포인터 | 배경 `rowHoverColor`(기본은 옅은 `onSurface`) | 머리글 · 본문 · 푸터 행에 모두 적용됩니다. |

- 배경은 선택, hover, 행의 기본 배경 순서로 우선합니다. Web은 배경을 직접 정한 셀에서 이 순서가 달라집니다([플랫폼 차이](#플랫폼-차이)). `rowSelectedColor` · `rowHoverColor`를 함께 정하면 두 플랫폼에서 선택과 hover가 보입니다.
- 비활성은 셀 단위입니다. 글자색은 셀이 내려 주는 기본 글자 스타일을 따르는 글자만 바뀝니다. 셀 안의 `Badge`처럼 자기 색을 가진 부품은 그대로이고, 셀 안의 `Button` 같은 컨트롤은 비활성이 되지 않습니다.
- `headerTextStyle` · `cellTextStyle`에 `color`를 주면 비활성 셀도 그 색을 씁니다.

### hover가 칠하는 범위

`rowHover`(기본 `true`)와 `columnHover`(기본 `false`)는 **칠해질 셀**에서 읽습니다.

- `rowHover`가 `true`인 셀은 같은 행의 셀에 포인터가 올라가면 함께 칠해집니다.
- `columnHover`가 `true`인 셀은 같은 열의 셀에 포인터가 올라가면 함께 칠해집니다. 열 전체를 강조하려면 그 열의 모든 셀에 `columnHover: true`를 줍니다.
- 비활성 셀에 포인터를 올리면 강조가 생기지 않습니다.

병합한 셀과, 두 값이 모두 `false`인 셀은 [플랫폼마다 다릅니다](#플랫폼-차이).

### 셀 누르기

`onPressed`를 준 활성 셀은 누르면 콜백을 부르고, 포인터 모양이 바뀝니다. 선택 상태는 콜백에서 직접 바꿉니다. 아래의 `selectedName`과 `selectMember`는 직접 만든 상태와 함수입니다.

<Code language="dart" title="Flutter · Web 공통">
CoreTableRowData(
  selected: selectedName == '김코드',
  cells: [
    CoreTableCellData(
      onPressed: () => selectMember('김코드'),
      child: Text('김코드'),
    ),
    CoreTableCellData(child: Text('디자인')),
  ],
)
</Code>

`onPressed`는 키보드로 실행할 수 없습니다. 꼭 필요한 동작이면 [셀 안에 컨트롤을 두세요](#눌러야-하는-동작은-셀-안의-컨트롤로).

## 고정 행 · 열과 스크롤

`Table`은 스스로 스크롤하지 않습니다. 가로 · 세로로 스크롤하면서 머리글 행이나 첫 열을 남기려면 [ScrollableClient](/components/scrollable-client)에 담고, `frozenCells`와 스크롤 위치를 넘깁니다. 아래 그림은 안을 가로 · 세로로 스크롤할 수 있습니다.

<Preview demo="table/scrollable" />

<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
SizedBox(
  height: CoreSpace.space240,
  child: ScrollableClient(
    primary: false,
    diagonalDragBehavior: CoreDiagonalDragBehavior.free,
    builder: (context, offset, viewportSize, child) => Table(
      horizontalOffset: offset.dx,
      verticalOffset: offset.dy,
      defaultColumnWidth: const CoreFixedTableSize(CoreSpace.space96),
      defaultRowHeight: const CoreFixedTableSize(CoreSpace.space48),
      frozenCells: const CoreFrozenTableData(
        frozenRows: [CoreTableRef(0)],
        frozenColumns: [CoreTableRef(0)],
      ),
      tableStyle: CoreTableStyle(
        viewportWidth: viewportSize.width,
        viewportHeight: viewportSize.height,
        frozenCellBackgroundColor: const CoreColor.token(CoreColors.surface),
        rowHoverColor: const CoreColor.token(CoreColors.surfaceContainer),
      ),
      rows: rows,
    ),
  ),
)
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
div(
  styles: Styles(raw: {'height': pinnedLengthCss(CoreSpace.space240)}),
  [
    ScrollableClient(
      diagonalDragBehavior: CoreDiagonalDragBehavior.free,
      builder: (context, offset, viewportSize, child) => Table(
        horizontalOffset: offset.dx,
        verticalOffset: offset.dy,
        defaultColumnWidth: const CoreFixedTableSize(CoreSpace.space96),
        defaultRowHeight: const CoreFixedTableSize(CoreSpace.space48),
        frozenCells: const CoreFrozenTableData(
          frozenRows: [CoreTableRef(0)],
          frozenColumns: [CoreTableRef(0)],
        ),
        tableStyle: CoreTableStyle(
          viewportWidth: viewportSize.width,
          viewportHeight: viewportSize.height,
          frozenCellBackgroundColor: const CoreColor.token(CoreColors.surface),
          rowHoverColor: const CoreColor.token(CoreColors.surfaceContainer),
        ),
        rows: rows,
      ),
    ),
  ],
)
```

  </TabItem>
</Tabs>

`CoreTableRef(index, span)`은 `index`부터 `span`개(기본 1)의 행이나 열을 가리킵니다. 병합한 셀은 시작하는 행 · 열이 이 범위에 있을 때 고정됩니다.

두 플랫폼에서 같은 결과를 얻으려면 **첫 행 · 첫 열부터 이어서 고정하고**, 크기를 `CoreFixedTableSize`로 정하세요. Flutter의 `primary: false`는 [ScrollableClient의 설명](/components/scrollable-client#flutter-모바일의-primary)을 보세요.

### Flutter에서 챙길 것

- `frozenCells`를 쓰는 표는 **보이는 영역만큼의 최소 크기를 주는 부모**에 둡니다. `ScrollableClient`의 `builder` 안이 그런 자리입니다. 최소 높이가 0인 자리(`Column`의 자식, 세로 스크롤 뷰 안 등)에서는 고정 행이 표의 위쪽 바깥에 놓이고, 최소 폭이 0인 자리(`Center`나 가로 스크롤 뷰 안 등)에서는 고정 열이 왼쪽 바깥에 놓여 기본 클립에서 보이지 않습니다.
- `ScrollableClient` 안은 폭에 제한이 없어 flex 열의 폭이 0입니다. 고정 크기나 내용 크기를 쓰세요.
- 고정한 본문 셀은 **기본으로 배경이 없어** 뒤로 지나가는 내용이 비칩니다. `frozenCellBackgroundColor`에 불투명한 색을 주세요. 줄무늬 색(`rowAlternateBackgroundColor`), 고정한 머리글의 `headerBackgroundColor`, 고정한 푸터 셀의 `footerBackgroundColor`를 정하면 그 색도 불투명해야 합니다. `frozenCellBackgroundColor`를 비우고 `rowBackgroundColor` · `backgroundColor`로 채울 때도 불투명한 색을 씁니다.
- hover한 셀은 `rowHoverColor`만 칠합니다. 기본값은 반투명이라 고정 셀 뒤가 비칠 수 있습니다. 예제처럼 불투명한 색을 주세요.
- `horizontalOffset` · `verticalOffset`은 표를 움직이지 않습니다. 스크롤은 바깥이 하고, 표는 이 값으로 고정 셀의 자리를 다시 정합니다.

### Web에서 챙길 것

- 스크롤은 브라우저가 하고, 고정 셀은 `position: sticky`로 남습니다. `horizontalOffset` · `verticalOffset`의 **숫자는 쓰지 않습니다**.
- 기본 `clipBehavior`의 `Table`은 넘친 부분을 스스로 자르며, 이 상태에서는 고정 셀이 바깥 스크롤을 따라오지 않습니다. 위 예제처럼 `horizontalOffset` · `verticalOffset`(또는 `viewportWidth` · `viewportHeight`)을 넘기거나, `clipBehavior: CoreClipMode.none`을 씁니다.
- 고정 위치는 앞에 있는 열 · 행의 `CoreFixedTableSize` 값을 더해 정합니다. flex와 내용 크기는 0으로 셉니다. 둘째 이후의 열 · 행을 고정할 때는 그 앞을 모두 고정 크기로 정하세요.

<a id="사용-시기-when-to-use"></a>
<a id="사용-가이드라인-usage-guidelines"></a>

## 사용 가이드

다음 경우에 씁니다.

- 데이터를 행과 열로 비교하거나 분석해야 할 때
- 머리글 · 본문 · 푸터 구조가 필요한 목록일 때
- 셀 병합이나 고정 행 · 열이 필요한 스프레드시트 형태의 화면일 때

행과 열의 관계, 머리글 · 병합 · 고정 셀이 중요하면 `Table`을, 사용자가 크기까지 조절해야 하면 `ResizableTable`을 씁니다.

정렬 · 필터 · 페이지 나누기는 `Table`이 하지 않습니다. 결과에 맞는 `rows`를 만들어 넘깁니다. [Pagination](/components/pagination)은 페이지를 옮기는 컨트롤이며 표의 행을 자동으로 나누지 않습니다.

### 다른 컴포넌트가 더 맞는 경우

| 이런 경우에는 | 대신 쓸 것 |
| --- | --- |
| 항목마다 복잡한 배치가 필요할 때 | [Card](/components/card) 목록 |
| 행마다 상세 정보를 펼쳐 보여 줄 때 | [Accordion](/components/accordion) |
| 열 관계가 없는 목록일 때 | [Listing](/components/listing) |
| 화면 폭에 따라 카드를 칸에 배치할 때 | [ResponsiveGrid](/components/responsive-grid) |
| 한 항목의 이름과 값을 짝지어 보일 때 | [DefinitionList](/components/definition-list) |

<a id="do"></a>

### 크기 조절은 컨트롤러에 맡기기

끌어서 크기를 바꿔야 하면 `ResizableTable`과 `ResizableTableController`를 쓰고, 크기는 컨트롤러에서만 정합니다. `ResizableTable`은 `columnWidths` · `rowHeights` · `defaultColumnWidth` · `defaultRowHeight`를 받지 않아, `Table`의 크기 파라미터를 그대로 옮기면 컴파일되지 않습니다.

<Split>

<Code language="dart" title="이렇게 하세요">
// State 에서 한 번 만들고 dispose 합니다.
final controller = ResizableTableController(
  defaultColumnWidth: CoreSpace.space96,
  defaultRowHeight: CoreSpace.space56,
  columnWidths: {1: CoreSpace.space160},
);

ResizableTable(controller: controller, rows: rows)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// columnWidths 파라미터가 없어 컴파일되지 않습니다.
ResizableTable(
  controller: controller,
  columnWidths: const {1: CoreFixedTableSize(CoreSpace.space160)},
  rows: rows,
)
</Code>

</Split>

<a id="dont"></a>

### 선택 · 비활성을 색으로만 알리지 않기

`selected`와 `enabled: false`는 화면의 배경과 글자색, hover · 누르기 동작을 바꿀 뿐입니다. `aria-selected` · `Semantics(selected:)`, `aria-disabled` · `Semantics(enabled:)`를 붙이지 않고, 행이나 셀에 접근성 속성을 더하는 파라미터도 없습니다. 이 상태가 중요하면 셀의 글자나 컨트롤로 함께 보여 주세요.

<Split>

<Code language="dart" title="이렇게 하세요">
CoreTableRowData(
  selected: true,
  cells: [
    CoreTableCellData(child: Text('이코드')),
    CoreTableCellData(child: Text('선택됨')),
  ],
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 색만 바뀌고 선택 여부는 보조 기술에 전달되지 않습니다.
CoreTableRowData(
  selected: true,
  cells: [
    CoreTableCellData(child: Text('이코드')),
    CoreTableCellData(child: Text('문서 작성')),
  ],
)
</Code>

</Split>

### 눌러야 하는 동작은 셀 안의 컨트롤로

셀의 `onPressed`는 키보드로 실행할 수 없고, 눌리는 셀에는 버튼 역할도 없습니다. 키보드와 보조 기술로 확실히 써야 하는 동작은 셀 안에 `Button`이나 `Link`를 둡니다. 아래의 `openDetail`은 직접 만든 함수입니다.

<Split>

<Code language="dart" title="이렇게 하세요">
CoreTableCellData(
  child: Button(
    variant: CoreButtonVariant.outline,
    onPressed: openDetail,
    child: Text('상세 보기'),
  ),
)
</Code>

<Code language="dart" title="이렇게 하지 마세요">
// 키보드로는 실행할 수 없습니다.
CoreTableCellData(
  onPressed: openDetail,
  child: Text('상세 보기'),
)
</Code>

</Split>

## 배치

`Table`과 `ResizableTable`은 스크롤을 만들지 않습니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 표 상자의 폭 | 부모가 폭을 정해 주면 그 폭입니다. 그렇지 않으면 flex 열이 있는 `Table`은 부모의 최대 폭을, 없는 표는 열 폭의 합을 씁니다. | 부모의 폭을 채웁니다. `Table`에 `horizontalOffset` · `verticalOffset` · `viewportWidth` · `viewportHeight` 가운데 하나를 넘기면 내용의 폭을 씁니다. |
| 높이 | 내용 크기 행(기본)이면 행 높이의 합입니다. 세로 스크롤 뷰에 그대로 놓을 수 있습니다. | 내용 크기 행(기본)이면 내용만큼의 높이입니다. |
| 부모보다 넓은 열 | 기본 `clipBehavior`에서 넘친 부분이 잘립니다. 가로 스크롤 뷰에 담을 때는 flex 열을 쓰지 않습니다. | 기본 `clipBehavior`에서는 표 상자가 넘친 열을 잘라, 바깥의 가로 스크롤로도 볼 수 없습니다. `clipBehavior: CoreClipMode.none`을 주거나, `Table`이면 [고정 행 · 열과 스크롤](#고정-행-열과-스크롤)의 방식을 씁니다. |

<a id="스타일-시스템-style-system"></a>

## 테마와 스타일

표의 겉모습(색 · 크기 · 간격)과 머리글 · 셀 글자의 스타일은 `CoreTableStyle` 하나로 바꿉니다. 인스턴스 하나는 `tableStyle`로, 앱 전체는 테마로 바꿉니다.

<a id="시맨틱-vs-스타일"></a>
<a id="파라미터와-스타일"></a>

### 위젯 속성과 Style 나누기

- **내용 · 구조 · 동작 · 스크롤 위치**는 위젯에 직접 넘깁니다. `rows`, `columnWidths`, `rowHeights`, `defaultColumnWidth`, `defaultRowHeight`, `frozenCells`, `horizontalOffset`, `verticalOffset`, `clipBehavior`와 `ResizableTable`의 `controller`, `columnResizeMode`, `rowResizeMode`입니다.
- **겉모습**은 `CoreTableStyle`에 적습니다. 표 상자 · 머리글 · 푸터 · 행 · 셀 · 선 · 핸들의 값, `headerTextStyle` · `cellTextStyle`, 그리고 보이는 영역의 크기 `viewportWidth` · `viewportHeight`입니다.

<Preview demo="table/style" />

<Code language="dart" title="Flutter · Web 공통">
Table(
  tableStyle: const CoreTableStyle(
    outerBorderWidth: CoreStrokeWidth.stroke1,
    borderRadius: CoreBorderRadius.all(CoreRadius.radius12),
    headerBackgroundColor: CoreColor.token(CoreColors.surfaceContainer),
    headerPadding: CoreEdgeInsets.symmetric(
      vertical: CoreSpace.space8,
      horizontal: CoreSpace.space12,
    ),
    cellPadding: CoreEdgeInsets.symmetric(
      vertical: CoreSpace.space8,
      horizontal: CoreSpace.space12,
    ),
  ),
  rows: rows,
)
</Code>

기본 가로 여백은 4입니다. 바깥 테두리나 배경을 쓰면 예제처럼 여백을 늘리는 편이 읽기 좋습니다.

`headerPadding` · `cellPadding`에는 방향이 있는 여백(`CoreEdgeInsets.directional`)을 쓸 수 없습니다. 두 플랫폼 모두 `ArgumentError`가 납니다. `symmetric` · `all` · `only` · `fromLTRB`를 쓰세요.

### 기본값

| 필드 | 기본값 |
| --- | --- |
| `backgroundColor` | 없음 |
| `borderRadius` | `radius8` |
| `borderColor` · `borderWidth` | `outlineVariant` · 1 |
| `outerBorderWidth` | 0(바깥 테두리 없음) |
| `headerBackgroundColor` · `footerBackgroundColor` | 투명 · `surfaceContainer` |
| `rowBackgroundColor` · `rowAlternateBackgroundColor` | 없음 |
| `rowHoverColor` | `onSurface`에 `CoreOpacity.hover`의 불투명도 |
| `rowSelectedColor` | `surfaceContainerHigh` |
| `headerPadding` · `cellPadding` | 세로 10 · 가로 12, 세로 12 · 가로 12 |
| `headerHeight` · `rowHeight` | 없음 |
| `headerTextStyle` · `cellTextStyle` | `labelMedium` + `onSurfaceSubtle`, `labelLarge` |
| `disabledForegroundColor` | `disabledContent` |
| `resizerThickness` | 2 |
| `resizerHoverColor` · `resizerDragColor` | `resizerColor`, 없으면 `primary` |

`rowAlternateBackgroundColor`는 본문 행만 세어 첫째 · 셋째 · 다섯째 행처럼 한 줄씩 건너 칠합니다. 머리글과 푸터는 세지 않습니다. Web에서 줄무늬 행의 선택과 hover를 보이려면 `rowSelectedColor` · `rowHoverColor`도 정하세요.

<a id="resolve-chain"></a>

### 값이 정해지는 순서

뒤의 값이 앞의 값을 필드 단위로 덮습니다.

```text
CoreTableStyle.defaultX                   // 디자인 시스템 기본값
  → CoreComponentTheme.table.style        // 앱 테마
  → theme.style                           // 위젯의 theme
  → tableStyle                            // 인스턴스
```

위젯의 `theme`은 앱 테마를 통째로 바꾸지 않습니다. `theme.style`에 적지 않은 필드는 앱 테마의 값이 남습니다. `headerTextStyle` · `cellTextStyle`은 `CoreTextStyle`끼리 필드 단위로 한 번 더 합쳐집니다.

셀 글자색은 앞의 것이 이깁니다.

| 셀 | 순서 |
| --- | --- |
| 활성 머리글 | `headerTextStyle`의 색 → `foregroundColor` → `onSurfaceSubtle` |
| 활성 본문 · 푸터 | `cellTextStyle`의 색 → `foregroundColor` → Flutter는 `onSurface`, Web은 주변 글자색 |
| 비활성 | `headerTextStyle` · `cellTextStyle`의 색 → `disabledForegroundColor` → `disabledContent` |

### 테마 (`CoreTableTheme`)

`CoreTableTheme`은 `style`(`CoreTableStyle?`) 하나를 가집니다. 앱 전체의 겉모습은 `CoreComponentTheme.table`에 넣고, 인스턴스별 값은 `tableStyle`로 넣습니다.

<Code language="dart" title="Flutter · Web 공통">
ThemeData.fromCore(
  CoreThemePresets.light,
  coreComponentTheme: const CoreComponentTheme(
    table: CoreTableTheme(
      style: CoreTableStyle(
        headerBackgroundColor: CoreColor.token(CoreColors.surfaceContainer),
        borderRadius: CoreBorderRadius.all(CoreRadius.radius12),
      ),
    ),
  ),
)
</Code>

<a id="빠른-오버라이드-chain"></a>

### 빠른 덮어쓰기

이미 만든 `Table`이나 `ResizableTable`에 `.withStyle(CoreTableStyle(...))`을 이어 붙이면 그 값이 `tableStyle` 위에 합쳐지고, 뒤에 붙인 것이 이깁니다. 생성자의 `tableStyle`에 적은 것과 같은 결과를, 이미 만든 위젯에서 이어 씁니다.

- `.borderColor(색)` · `.borderWidth(굵기)` · `.foregroundColor(색)` · `.backgroundColor(색)`은 같은 이름의 필드를 바꿉니다.
- `.radius4`처럼 Core 토큰 상수와 이름이 같은 getter는 `borderRadius`를 바꿉니다. 이름이 곧 값이라 `.radius4`는 어느 컴포넌트에서나 `CoreRadius.radius4`입니다.
- `.primary` · `.surface` · `.surfaceContainer` · `.transparent` 같은 색 getter는 `backgroundColor`를 바꿉니다. `.outline`도 테두리가 아니라 배경을 `outline` 색으로 칠합니다. 글자색은 함께 바뀌지 않으므로, 진한 배경에는 `foregroundColor`를 맞춰 주세요. 머리글이나 푸터에 자기 배경이 있으면 그 배경이 위에 칠해집니다.

<Preview component="table" example="chain" />

<!-- CHAIN_SNIPPET:BEGIN — auto-generated by `dart run tool/generate_chain_artifacts.dart` (write mode). Do not hand-edit between these markers; edit the chain example (`*_chain_example.dart`), regenerate its code sample (`cd docs_core && dart run tool/gen_code_samples.dart`), then regenerate. -->
<Tabs groupId="platform">
  <TabItem label="Flutter" value="flutter">

```dart
class TableChainExample extends StatelessWidget {
  const TableChainExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        Table(
          rows: [
            CoreTableRowData<Widget>.header(
              cells: const [
                CoreTableCellData<Widget>(child: Text('이름')),
                CoreTableCellData<Widget>(child: Text('상태')),
                CoreTableCellData<Widget>(child: Text('역할')),
              ],
            ),
            CoreTableRowData<Widget>(
              cells: [
                const CoreTableCellData<Widget>(child: Text('김코드')),
                CoreTableCellData<Widget>(
                  child: Badge(
                    tone: CoreBadgeTone.primary,
                    child: const Text('활성'),
                  ),
                ),
                const CoreTableCellData<Widget>(child: Text('관리자')),
              ],
            ),
            CoreTableRowData<Widget>(
              cells: [
                const CoreTableCellData<Widget>(child: Text('이코드')),
                CoreTableCellData<Widget>(
                  child: Badge(
                    tone: CoreBadgeTone.neutral,
                    child: const Text('비활성'),
                  ),
                ),
                const CoreTableCellData<Widget>(child: Text('사용자')),
              ],
            ),
          ],
        ).radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(borderWidth)까지 한 번에.
        Table(
          rows: [
            CoreTableRowData<Widget>.header(
              cells: const [
                CoreTableCellData<Widget>(child: Text('이름')),
                CoreTableCellData<Widget>(child: Text('상태')),
                CoreTableCellData<Widget>(child: Text('역할')),
              ],
            ),
            CoreTableRowData<Widget>(
              cells: [
                const CoreTableCellData<Widget>(child: Text('김코드')),
                CoreTableCellData<Widget>(
                  child: Badge(
                    tone: CoreBadgeTone.primary,
                    child: const Text('활성'),
                  ),
                ),
                const CoreTableCellData<Widget>(child: Text('관리자')),
              ],
            ),
            CoreTableRowData<Widget>(
              cells: [
                const CoreTableCellData<Widget>(child: Text('이코드')),
                CoreTableCellData<Widget>(
                  child: Badge(
                    tone: CoreBadgeTone.neutral,
                    child: const Text('비활성'),
                  ),
                ),
                const CoreTableCellData<Widget>(child: Text('사용자')),
              ],
            ),
          ],
        ).withStyle(
          const CoreTableStyle(
            headerBackgroundColor: CoreColor.token(CoreColors.tertiary),
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            borderWidth: CoreStrokeWidth.stroke2,
          ),
        ),
      ],
    );
  }
}
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
class TableChainExample extends StatelessComponent {
  const TableChainExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        // 토큰-정확 getter combo — 이름이 곧 값 (getter 이름 = Core 토큰 상수 1:1).
        Table(
          rows: [
            CoreTableRowData<Component>.header(
              cells: [
                CoreTableCellData<Component>(child: Text('이름')),
                CoreTableCellData<Component>(child: Text('상태')),
                CoreTableCellData<Component>(child: Text('역할')),
              ],
            ),
            CoreTableRowData<Component>(
              cells: [
                CoreTableCellData<Component>(child: Text('김코드')),
                CoreTableCellData<Component>(
                  child: Badge(
                    tone: CoreBadgeTone.primary,
                    child: Text('활성'),
                  ),
                ),
                CoreTableCellData<Component>(child: Text('관리자')),
              ],
            ),
            CoreTableRowData<Component>(
              cells: [
                CoreTableCellData<Component>(child: Text('이코드')),
                CoreTableCellData<Component>(
                  child: Badge(
                    tone: CoreBadgeTone.neutral,
                    child: Text('비활성'),
                  ),
                ),
                CoreTableCellData<Component>(child: Text('사용자')),
              ],
            ),
          ],
        ).radius16.primary,
        const Gap.space12(),
        // withStyle full-control — getter 가 없는 필드(borderWidth)까지 한 번에.
        Table(
          rows: [
            CoreTableRowData<Component>.header(
              cells: [
                CoreTableCellData<Component>(child: Text('이름')),
                CoreTableCellData<Component>(child: Text('상태')),
                CoreTableCellData<Component>(child: Text('역할')),
              ],
            ),
            CoreTableRowData<Component>(
              cells: [
                CoreTableCellData<Component>(child: Text('김코드')),
                CoreTableCellData<Component>(
                  child: Badge(
                    tone: CoreBadgeTone.primary,
                    child: Text('활성'),
                  ),
                ),
                CoreTableCellData<Component>(child: Text('관리자')),
              ],
            ),
            CoreTableRowData<Component>(
              cells: [
                CoreTableCellData<Component>(child: Text('이코드')),
                CoreTableCellData<Component>(
                  child: Badge(
                    tone: CoreBadgeTone.neutral,
                    child: Text('비활성'),
                  ),
                ),
                CoreTableCellData<Component>(child: Text('사용자')),
              ],
            ),
          ],
        ).withStyle(
          const CoreTableStyle(
            headerBackgroundColor: CoreColor.token(CoreColors.tertiary),
            borderRadius: CoreBorderRadius.all(CoreRadius.radius24),
            borderWidth: CoreStrokeWidth.stroke2,
          ),
        ),
      ],
      classes: 'flex flex-col items-start',
    );
  }
}
```

  </TabItem>
</Tabs>
<!-- CHAIN_SNIPPET:END -->

<a id="접근성-accessibility"></a>

## 접근성

두 플랫폼 모두 표, 행, 머리글 셀과 셀의 구조를 전달합니다. 키보드 조작과 상태 안내는 없습니다. 아래는 `Table`과 `ResizableTable`에 공통입니다.

### 역할

| 부분 | Flutter | Jaspr Web |
| --- | --- | --- |
| 표 | `SemanticsRole.table` | 루트의 `role="table"` |
| 행 | `SemanticsRole.row`. 표의 렌더 객체(`RenderTableLayoutBox`)가 셀을 행 번호로 묶어 만듭니다. | `role="row"`인 `<div>`. `display: contents`라 CSS Grid의 배치에는 관여하지 않고, 접근성 트리의 묶음만 만듭니다. |
| 머리글 행의 셀 | `SemanticsRole.columnHeader` | `role="columnheader"` |
| 본문 · 푸터의 셀 | `SemanticsRole.cell` | `role="cell"` |
| 병합한 셀 | 병합한 행 · 열 수를 따로 전달하지 않습니다. | `columnSpan` · `rowSpan`이 1보다 크면 `aria-colspan` · `aria-rowspan` |

행 머리글 역할은 없습니다. 첫 열의 본문 셀도 `cell`입니다.

머리글과 셀을 잇는 `headers`나 `aria-describedby`는 붙이지 않고, 위 역할 구조에 맡깁니다. 실제로 읽어 주는 방식은 보조 기술에 따라 다릅니다.

### 키보드

없음. 표가 처리하는 키가 없습니다.

- 셀의 `onPressed`는 키보드로 실행할 수 없습니다. Flutter는 `Clickable`이 아니라 `GestureDetector`라 `Enter` · `Space`를 받지 않고, Web은 포커스를 받지 않는 `<div>`에 `click` 처리만 붙입니다.
- 열 · 행의 크기 조절은 끌기 전용입니다.
- 키보드만 쓰는 사용자는 **눌리는 셀을 실행할 수도, 크기를 조절할 수도 없습니다**. 셀 안에 둔 `Button` · `Link`는 각자의 키보드 동작을 그대로 가집니다.
- `ScrollableClient`에 담으면 화살표 키 스크롤은 [ScrollableClient](/components/scrollable-client#키보드)가 맡습니다.

### 스크린 리더

- 표, 행, 머리글 셀, 셀의 구조를 전달합니다.
- 표의 이름이나 설명(caption)을 받는 파라미터가 없습니다. Web은 `attributes: {'aria-label': '팀원 목록'}`처럼 루트에 이름을 붙일 수 있습니다. Flutter는 표 앞에 제목 글자를 두세요.
- 행 · 열의 번호와 전체 개수(`aria-rowindex` · `aria-colindex` · `aria-rowcount` · `aria-colcount`)는 붙이지 않습니다.
- 눌리는 셀에도 버튼 역할이 없고 `cell` · `columnheader` 역할 그대로입니다. Flutter는 `GestureDetector`가 시맨틱 트리에 탭 동작을 더합니다.
- 선택, 비활성, 정렬, 고정(`frozenCells`) 상태는 화면에만 보입니다.
- 크기 조절 핸들에는 접근성 이름과 역할을 붙이지 않고, 크기가 바뀌어도 알리지 않습니다.

### 포커스 관리

없음. 표, 행, 셀, 크기 조절 핸들 가운데 포커스를 받는 것은 없습니다. roving tabindex, 화살표로 셀을 옮기는 그리드 탐색, 포커스를 가두거나 되돌리는 처리도 없습니다. 있는 것은 포인터에 대한 반응(hover 강조와 커서 모양 변경)뿐입니다. 눌리는 활성 셀은 누르기 커서, 크기 조절 핸들은 열 · 행 크기 조절 커서가 됩니다. 셀 안에 둔 컨트롤은 각자 포커스를 받습니다.

### 알려진 제약

- 행 · 열의 번호와 전체 개수를 안내하지 않습니다.
- 셀의 `onPressed`와 열 · 행 크기 조절을 키보드로 할 수 없습니다.
- 포커스 관리와 화살표 키 그리드 탐색이 없습니다.
- 선택 상태를 색으로만 보이며 `aria-selected` · `Semantics(selected:)`를 붙이지 않습니다.
- 비활성 셀은 hover와 누르기를 막고 글자색을 바꿀 뿐, `aria-disabled` · `Semantics(enabled:)`를 붙이지 않습니다.
- 정렬 상태를 안내하는 속성이 없고, 고정 셀은 화면에서만 구분됩니다.
- 행 머리글 역할이 없습니다.
- Flutter는 병합한 행 · 열 수를 전달하지 않습니다.
- Flutter의 크기 조절 핸들은 두께(`resizerThickness`, 기본 2) 가운데 **셀 안쪽에 걸친 절반만** 포인터를 받습니다. 기본값에서는 잡을 수 있는 폭이 약 1px이라 마우스나 터치로 잡기 어렵습니다. `resizerThickness`를 키우면 넓어집니다.

위 정보가 필요한 데이터 표라면, 중요한 상태를 셀의 글자와 컨트롤로 보여 주세요.

모션 감소 · 고대비 · 강제 색상 · 최소 터치 타깃처럼 모든 컴포넌트에 공통으로 적용되는 축은 [전역 접근성 축](/accessibility)에 정리되어 있습니다.

<a id="크로스-플랫폼-차이점-platform-differences"></a>

## 플랫폼 차이

데이터 타입과 속성 이름은 같고, 배치와 일부 동작이 다릅니다.

| 항목 | Flutter | Jaspr Web |
| --- | --- | --- |
| 배치 | 전용 렌더 객체 `RenderTableLayoutBox`가 크기, 병합, 고정 셀의 자리를 계산합니다. | CSS Grid. 병합은 `span`으로 그립니다. |
| `rowSpan` 아래 행의 셀 자리 | 덮인 자리를 건너뛰지 않습니다. | 덮인 자리를 건너뜁니다. |
| 열을 다 채우지 못한 행 | 빈자리로 남습니다. | 다음 행의 셀이 빈자리를 채웁니다. |
| `expand`에서 최소 크기보다 작게 끌 때 | 최소 크기까지 줄여 맞춥니다. | 그 이동은 반영하지 않아, 마지막으로 반영한 크기에 머뭅니다. |
| flex 열 · 행 | 그 방향의 크기가 정해진 부모가 없으면 0입니다. | CSS Grid의 `fr` 트랙입니다. |
| 내용 크기 열 | 내용에 맞춘 폭 | flex 열이 없으면 남는 폭을 나눠 받을 수 있습니다. |
| 내용 크기 열에서 flex 열까지 걸친 병합 | flex 열이 남는 폭보다 좁아집니다. | CSS Grid가 남는 폭을 flex 열에 줍니다. |
| hover와 병합 셀 | 셀이 걸친 모든 행 · 열을 비교합니다. | 셀이 시작하는 행 · 열만 비교합니다. |
| `rowHover` · `columnHover`가 모두 `false`인 셀 | 포인터를 올린 그 셀은 칠합니다. | 칠하지 않습니다. |
| hover가 동작하는 조건 | 항상 | 브라우저에서 실행되는 화면에서만 |
| 배경을 정한 셀의 선택 · hover | 선택색과 hover 색이 지정한 배경보다 우선합니다. | `rowSelectedColor` · `rowHoverColor`를 정하지 않으면, 아래 배경을 정한 셀에는 기본 선택색과 hover 색이 보이지 않습니다. 줄무늬 행의 `rowAlternateBackgroundColor`, 머리글의 `headerBackgroundColor`, 푸터의 `footerBackgroundColor`입니다. 고정한 본문 셀(과 배경이 투명한 고정 머리글)은 `frozenCellBackgroundColor`, `backgroundColor`, `rowBackgroundColor`도 해당합니다. 두 색을 직접 정하면 보입니다. |
| 고정 셀의 방식 | `horizontalOffset` · `verticalOffset`으로 자리를 다시 정합니다. 부모가 보이는 영역만큼의 최소 크기를 줘야 합니다. | `position: sticky`. offset의 숫자는 쓰지 않고, 앞의 열 · 행은 고정 크기여야 합니다. |
| 중간이나 끝의 행 · 열 고정 | 보이는 영역의 양쪽 가장자리에 붙습니다. 아직 화면 아래(오른쪽)에 있는 고정 행(열)은 아래(오른쪽) 가장자리에 놓입니다. | 위 · 왼쪽 기준으로만 고정하며, 아래 · 오른쪽 가장자리에는 붙지 않습니다. 붙는 자리는 앞의 열(행) 크기를 모두 더한 곳입니다. |
| 고정한 본문 셀의 기본 배경 | 없음 | `surface` |
| `ResizableTable`의 고정 셀 · offset · 보이는 영역 크기 | 반영합니다. 보이는 영역 크기는 `viewportWidth` · `viewportHeight`가 모두 있을 때 씁니다. | 반영하지 않습니다. |
| `rowBackgroundColor` | 본문 셀에 칠하고, 없으면 `backgroundColor`를 칠합니다. | `Table`은 `backgroundColor`가 없을 때만 표 전체의 배경으로 칠해 투명한 머리글에도 보입니다. 고정한 본문 셀에도 쓰일 수 있습니다. `backgroundColor`가 있으면 쓰지 않고, `ResizableTable`은 반영하지 않습니다. |
| 본문 글자의 기본색 | `onSurface` | 주변 글자색을 이어받습니다. |
| `headerHeight` · `rowHeight` | 내용 크기 행의 최소 높이입니다. 고정 크기 행과 `ResizableTable`에는 적용되지 않습니다. | 셀의 최소 높이입니다. 고정 크기 행보다 크면 셀이 행 밖으로 넘칩니다. |
| 크기 배율 | 안쪽 여백, 모서리, 선 굵기, 최소 높이, 핸들 두께에 테마의 크기 배율을 적용합니다. 고정 크기와 컨트롤러의 값에는 곱하지 않습니다. | 고정 크기와 컨트롤러의 값을 `rem`으로 그려 브라우저의 기본 글자 크기를 따릅니다. |
| 글 방향(RTL) | 열을 늘 왼쪽부터 놓고, 셀 내용을 왼쪽에 둡니다. | CSS의 문서 방향을 따릅니다. |
| `clipBehavior` | `CoreClipMode`의 값에 맞는 `Clip`으로 자릅니다. | `none`이 아닌 세 값은 모두 넘친 부분을 자릅니다. |
| 크기 조절 핸들을 잡는 폭 | 두께의 절반(셀 안쪽) | 핸들의 폭 전체 |
| 함께 쓰는 스크롤 | `ScrollableClient`(`TwoDimensionalScrollable`) | `ScrollableClient`(`overflow: auto`와 `scroll` 이벤트) |
| 플랫폼 전용 설정 | — | HTML 속성 · class · 스타일 · 이벤트 파라미터([Web 전용](#web-전용)) |

<a id="props"></a>
<a id="props-parameters"></a>

## API

`W`는 셀 내용의 타입이며 Flutter는 `Widget`, Web은 `Component`입니다. offset과 고정 크기의 숫자는 논리 px입니다.

### `Table` / `ResizableTable`

#### `Table` 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `rows` | `List<CoreTableRowData<W>>` | 필수 | 그릴 행. 적은 순서대로 놓습니다. |
| `defaultColumnWidth` | `CoreTableSize` | `CoreFlexTableSize()` | `columnWidths`에 없는 열의 크기 |
| `defaultRowHeight` | `CoreTableSize` | `CoreIntrinsicTableSize()` | `rowHeights`에 없는 행의 크기 |
| `columnWidths` | `Map<int, CoreTableSize>?` | `null` | 열 번호별 크기 |
| `rowHeights` | `Map<int, CoreTableSize>?` | `null` | 행 번호별 크기 |
| `frozenCells` | `CoreFrozenTableData?` | `null` | 고정할 행과 열 |
| `horizontalOffset` | `double?` | `null` | 바깥 스크롤의 가로 위치. 표를 스크롤하지 않습니다. |
| `verticalOffset` | `double?` | `null` | 바깥 스크롤의 세로 위치. 표를 스크롤하지 않습니다. |
| `clipBehavior` | `CoreClipMode` | `CoreClipMode.hardEdge` | 표 상자와 모서리를 넘는 부분을 자르는 방식 |
| `theme` | `CoreTableTheme?` | `null` | 이 위젯에 더하는 테마 |
| `tableStyle` | `CoreTableStyle?` | `null` | 이 인스턴스의 겉모습 |
| `key` | `Key?` | `null` | 위젯 · 컴포넌트의 key |

#### `ResizableTable` 생성자

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `rows` | `List<CoreTableRowData<W>>` | 필수 | 그릴 행 |
| `controller` | `ResizableTableController` | 필수 | 열 폭과 행 높이 |
| `columnResizeMode` | `CoreTableCellResizeMode` | `reallocate` | 열의 [조절 방식](#조절-방식) |
| `rowResizeMode` | `CoreTableCellResizeMode` | `expand` | 행의 [조절 방식](#조절-방식) |
| `frozenCells` | `CoreFrozenTableData?` | `null` | 고정할 행과 열. Web은 반영하지 않습니다. |
| `horizontalOffset` | `double?` | `null` | 가로 스크롤 위치. Web은 반영하지 않습니다. |
| `verticalOffset` | `double?` | `null` | 세로 스크롤 위치. Web은 반영하지 않습니다. |
| `clipBehavior` | `CoreClipMode` | `CoreClipMode.hardEdge` | 넘는 부분을 자르는 방식 |
| `theme` | `CoreTableTheme?` | `null` | 이 위젯에 더하는 테마 |
| `tableStyle` | `CoreTableStyle?` | `null` | 이 인스턴스의 겉모습 |
| `key` | `Key?` | `null` | 위젯 · 컴포넌트의 key |

`CoreClipMode`는 `none` · `hardEdge` · `antiAlias` · `antiAliasWithSaveLayer`입니다. `CoreTableCellResizeMode`는 `expand` · `none` · `reallocate`입니다.

### Web 전용

Web의 두 컴포넌트는 루트 요소에 적용하는 다음 파라미터도 받습니다.

| 이름 | 타입 | 설명 |
| --- | --- | --- |
| `id` | `String?` | 루트 요소의 HTML id |
| `classes` | `String?` | 루트에 더하는 class |
| `css` | `Styles?` | 루트에 더하는 스타일 |
| `attributes` | `Map<String, String>?` | 루트에 더하는 HTML 속성. 같은 이름이면 이 값이 우선합니다. |
| `eventHandlers` | `Map<String, List<UiEventHandler>>?` | 이름으로 지정하는 이벤트 처리 |
| `onClick` | `UiMouseEventHandler?` | `click` 이벤트 |
| `onMouseEnter` | `UiMouseEventHandler?` | `mouseenter` 이벤트 |
| `onMouseLeave` | `UiMouseEventHandler?` | `mouseleave` 이벤트 |
| `onKeyDown` | `UiKeyboardEventHandler?` | `keydown` 이벤트 |
| `onKeyUp` | `UiKeyboardEventHandler?` | `keyup` 이벤트 |
| `onInput` | `UiInputEventHandler?` | 받지만 지금 코드에서는 불리지 않습니다. `input` 이벤트는 `eventHandlers`로 받습니다. |
| `onChange` | `UiInputEventHandler?` | 받지만 지금 코드에서는 불리지 않습니다. `change` 이벤트는 `eventHandlers`로 받습니다. |

### `CoreTableRowData`

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `cells` | `List<CoreTableCellData<W>>` | 필수 | 행의 셀 |
| `kind` | `CoreTableRowKind` | `CoreTableRowKind.body` | `body` · `header` · `footer`. `.header` · `.footer` 생성자는 이 값을 정해 두므로 `kind`를 받지 않습니다. |
| `selected` | `bool` | `false` | 행 전체를 선택 상태로 그립니다. |

### `CoreTableCellData`

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `child` | `W` | 필수 | 셀의 내용 |
| `columnSpan` | `int` | `1` | 차지하는 열 수 |
| `rowSpan` | `int` | `1` | 차지하는 행 수. [셀 병합](#셀-병합)의 조건을 확인하세요. |
| `enabled` | `bool` | `true` | `false`면 hover와 누르기를 막고 글자색을 바꿉니다. |
| `selected` | `bool` | `false` | 셀을 선택 상태로 그립니다. |
| `rowHover` | `bool` | `true` | 같은 행에 hover가 있을 때 이 셀도 칠합니다. |
| `columnHover` | `bool` | `false` | 같은 열에 hover가 있을 때 이 셀도 칠합니다. |

셀의 누르기 콜백은 `onPressed`(`void Function()?`, 기본 `null`)입니다. 활성 셀을 클릭하거나 탭하면 부릅니다.

### 크기 타입

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `flex` | `double` | `1` | `CoreFlexTableSize`의 비율 |
| `value` | `double` | 필수(위치 인자) | `CoreFixedTableSize`의 크기 |
| `min` | `double` | `double.negativeInfinity` | `CoreConstrainedTableSize`의 최소 크기 |
| `max` | `double` | `double.infinity` | `CoreConstrainedTableSize`의 최대 크기 |

`CoreIntrinsicTableSize()`는 값이 없습니다. `CoreFlexTableSize` · `CoreFixedTableSize` · `CoreIntrinsicTableSize`는 `CoreTableSize`이고, `CoreConstrainedTableSize`는 크기 조절의 제약에만 씁니다.

### `CoreFrozenTableData` · `CoreTableRef`

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `frozenRows` | `List<CoreTableRef>` | `[]` | 고정할 행의 범위 |
| `frozenColumns` | `List<CoreTableRef>` | `[]` | 고정할 열의 범위 |
| `index` | `int` | 필수(위치 인자) | `CoreTableRef`가 시작하는 번호(0부터) |
| `span` | `int` | `1`(위치 인자) | `CoreTableRef`가 가리키는 개수 |

### `ResizableTableController`

두 플랫폼의 생성자가 같고, 둘 다 `CoreResizableTableState`를 구현합니다. 길이는 논리 px입니다.

| 이름 | 타입 | 기본값 | 설명 |
| --- | --- | --- | --- |
| `defaultColumnWidth` | `double` | 필수 | 따로 정하지 않은 열의 폭 |
| `defaultRowHeight` | `double` | 필수 | 따로 정하지 않은 행의 높이 |
| `columnWidths` | `Map<int, double>?` | `null` | 열 번호별 처음 폭 |
| `rowHeights` | `Map<int, double>?` | `null` | 행 번호별 처음 높이 |
| `defaultWidthConstraint` · `widthConstraints` | `CoreConstrainedTableSize?` · `Map<int, CoreConstrainedTableSize>?` | `null` | 모든 열의 제약 · 열 번호별 제약 |
| `defaultHeightConstraint` · `heightConstraints` | `CoreConstrainedTableSize?` · `Map<int, CoreConstrainedTableSize>?` | `null` | 모든 행의 제약 · 행 번호별 제약 |

메서드는 다음과 같습니다.

- `resizeColumn(column, width)` · `resizeRow(row, height)` — 제약 범위로 맞춰 적용합니다. 값이 바뀌면 `true`를 돌려주고 알립니다. 번호나 크기가 음수면 적용하지 않고 `false`입니다.
- `getColumnWidth(column)` · `getRowHeight(row)` — 지금 크기
- `getColumnMinWidth(column)` · `getColumnMaxWidth(column)` · `getRowMinHeight(row)` · `getRowMaxHeight(row)` — 적용되는 제약. 제약이 없으면 `null`입니다.
- `hasCustomColumnWidth(column)` · `hasCustomRowHeight(row)` — 처음에 넘겼거나 조절해서 따로 가진 크기가 있는지
- `addListener` · `removeListener` · `dispose()` — 크기 변경을 구독하고 정리합니다. Flutter의 컨트롤러는 `ChangeNotifier`입니다.

### 그 밖의 멤버

| 이름 | 설명 |
| --- | --- |
| `withStyle(CoreTableStyle patch)` | `tableStyle`에 `patch`를 합친 사본을 돌려줍니다. 겹치는 필드는 `patch`가 이깁니다. |
| `copyWith({rows, tableStyle, …})` | 바꾼 값으로 사본을 만듭니다. `null`을 넘기면 원래 값이 남아, 값을 비울 수는 없습니다. |

두 멤버와 [빠른 덮어쓰기](#빠른-덮어쓰기)의 체인은 `Table`과 `ResizableTable`에 모두 있습니다.

<!-- STYLE_TABLE:BEGIN — auto-generated by `dart run tool/generate_style_tables.dart` (write mode). Do not hand-edit between these markers; edit the CoreXxxStyle source and regenerate. -->

### `CoreTableStyle` 필드

| 필드 | 타입 | 설명 |
|------|------|------|
| `backgroundColor` | `CoreColor?` | Table container background colour. |
| `borderRadius` | `CoreBorderRadius?` | Table container border radius. |
| `viewportWidth` | `double?` | Viewport width (logical px). When set together with the widget's `horizontalOffset`, the table enables horizontal virtual scroll inside this width. |
| `viewportHeight` | `double?` | Viewport height (logical px). When set together with the widget's `verticalOffset`, the table enables vertical virtual scroll inside this height. |
| `headerBackgroundColor` | `CoreColor?` | Header row background colour. |
| `headerHeight` | `double?` | Header row height (logical px). |
| `headerPadding` | `CoreEdgeInsets?` | Header cell padding. |
| `footerBackgroundColor` | `CoreColor?` | Footer row background colour. |
| `rowBackgroundColor` | `CoreColor?` | Body row background colour. |
| `rowAlternateBackgroundColor` | `CoreColor?` | Alternate (zebra-stripe) body row background colour. |
| `rowHoverColor` | `CoreColor?` | Body row background colour on hover. |
| `rowSelectedColor` | `CoreColor?` | Body row background colour when selected. |
| `rowHeight` | `double?` | Body row height (logical px). |
| `cellPadding` | `CoreEdgeInsets?` | Body cell padding. |
| `borderColor` | `CoreColor?` | Row / header separator border colour. The outer box, when [outerBorderWidth] draws one, reads the same colour. |
| `borderWidth` | `double?` | Row / header separator border width (logical px). |
| `outerBorderWidth` | `double?` | Outer box border width (logical px). `0` draws no box around the table; the row and header separators keep reading [borderWidth]. `null` → [defaultOuterBorderWidth]. |
| `resizerHoverColor` | `CoreColor?` | Column/row resizer handle colour on hover. |
| `resizerDragColor` | `CoreColor?` | Column/row resizer handle colour while dragging. |
| `resizerThickness` | `double?` | Resizer handle thickness (logical px). |
| `headerTextStyle` | `CoreTextStyle?` | Header cell text style override. |
| `cellTextStyle` | `CoreTextStyle?` | Body cell text style override. |
| `frozenCellBackgroundColor` | `CoreColor?` | Frozen (pinned) cell background colour override. `null` → [defaultFrozenCellBackgroundColor]. |
| `resizerColor` | `CoreColor?` | Column-resizer handle idle colour override. `null` → [defaultResizerColor]. |
| `foregroundColor` | `CoreColor?` | Cell foreground (text) colour override. `null` → [defaultForegroundColor]. |
| `disabledForegroundColor` | `CoreColor?` | Disabled-state cell foreground colour override. `null` → [defaultDisabledForegroundColor]. |

<!-- STYLE_TABLE:END -->

<Note>

위 표의 설명과 지금 동작이 다른 곳입니다.

- `viewportWidth` · `viewportHeight` — 보이는 부분만 골라 그리는 가상 스크롤은 없고, 두 플랫폼 모두 모든 셀을 그립니다. Flutter는 두 값이 모두 있을 때, 고정 셀의 자리를 계산하는 offset을 표 크기 안의 범위로 맞춥니다. Web의 `Table`은 값이 있는지만 보고 표를 내용의 폭으로 둡니다. 그 크기의 스크롤 영역을 만들지 않습니다.
- `headerHeight` · `rowHeight` — 행의 높이를 고정하지 않는 최소 높이입니다. 고정 크기 행에서의 차이는 [플랫폼 차이](#플랫폼-차이)에 있습니다.
- `cellPadding` · `cellTextStyle` · `rowHeight`는 푸터 셀에도 적용합니다. `rowHoverColor` · `rowSelectedColor`는 본문뿐 아니라 머리글과 푸터 셀에도 적용합니다. Web의 예외는 [플랫폼 차이](#플랫폼-차이)에 있습니다.
- `rowBackgroundColor` — Web의 반영 범위는 [플랫폼 차이](#플랫폼-차이)에 있습니다.
- `frozenCellBackgroundColor` — 비워 두면 Flutter의 고정한 본문 셀은 `surface`가 아니라 `rowBackgroundColor`, `backgroundColor`를 차례로 쓰고, 둘 다 없으면 배경이 없습니다. 줄무늬를 칠하는 행은 줄무늬 색이 먼저입니다. 투명한 고정 머리글도 이 색을 칠합니다. 비워 두면 Flutter는 `surface`를 칠하고, Web의 `Table`은 `backgroundColor`, `rowBackgroundColor`를 차례로 쓰며 둘 다 없으면 `surface`를 칠합니다.
- `foregroundColor` — 비우면 머리글은 `onSurfaceSubtle`, 본문은 Flutter에서 `onSurface`, Web에서 주변 글자색입니다.
- `resizerColor` — 가만히 있는 핸들은 투명합니다. 이 색은 `resizerHoverColor` · `resizerDragColor`를 비웠을 때 hover와 끄는 동안의 색입니다.
- `resizerColor` · `resizerHoverColor` · `resizerDragColor` · `resizerThickness` 네 필드는 `ResizableTable`에서만 그려집니다.

</Note>

## 관련 컴포넌트

<Cards columns="3">
<Card title="Pagination" href="/components/pagination" more="Pagination 보기">

여러 페이지로 나눈 데이터에서 페이지를 옮기는 컨트롤입니다. 현재 페이지에 맞는 `rows`는 직접 만들어 넘깁니다.

</Card>
<Card title="ScrollableClient" href="/components/scrollable-client" more="ScrollableClient 보기">

가로 · 세로로 스크롤하면서 위치를 알려 주는 영역입니다. 고정 행 · 열을 만들 때 표를 담습니다.

</Card>
<Card title="DefinitionList" href="/components/definition-list" more="DefinitionList 보기">

한 항목의 이름과 값을 짝지어 보여 줍니다. 여러 항목을 같은 열로 견줄 때는 Table이 맞습니다.

</Card>
</Cards>

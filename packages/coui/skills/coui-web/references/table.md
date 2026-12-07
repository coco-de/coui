# Table

Data table

- Package: `coui_web`
- Group: Layout
- Documentation: https://coui.cocode.im/components/table
- Related: [Card](card.md), [Pagination](pagination.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_web/coui_web.dart';

class TableDefaultExample extends StatelessComponent {
  const TableDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return Table(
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
    );
  }
}
```

### `chain`

```dart
import 'package:coui_web/coui_web.dart';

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

### `resizable`

```dart
import 'package:coui_web/coui_web.dart';

class TableResizableExample extends StatefulComponent {
  const TableResizableExample({super.key});

  @override
  State<TableResizableExample> createState() => _TableResizableExampleState();
}

class _TableResizableExampleState extends State<TableResizableExample> {
  late final ResizableTableController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ResizableTableController(
      defaultColumnWidth: 300,
      defaultRowHeight: 56,
      defaultWidthConstraint: const CoreConstrainedTableSize(min: 80),
      defaultHeightConstraint: const CoreConstrainedTableSize(min: 44),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    return ResizableTable(
      controller: _controller,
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
    );
  }
}
```

### `scrollable`

```dart
import 'package:coui_web/coui_web.dart';

class TableScrollableExample extends StatelessComponent {
  const TableScrollableExample({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      [
        ScrollableClient(
          diagonalDragBehavior: CoreDiagonalDragBehavior.free,
          builder: (context, offset, viewportSize, child) {
            return Table(
              horizontalOffset: offset.dx,
              verticalOffset: offset.dy,
              tableStyle: CoreTableStyle(
                viewportWidth: viewportSize.width,
                viewportHeight: viewportSize.height,
              ),
              defaultColumnWidth: const CoreFixedTableSize(160),
              defaultRowHeight: const CoreFixedTableSize(44),
              frozenCells: const CoreFrozenTableData(
                frozenRows: [CoreTableRef(0)],
                frozenColumns: [CoreTableRef(0)],
              ),
              rows: [
                CoreTableRowData<Component>.header(
                  cells: List.generate(
                    6,
                    (index) => CoreTableCellData<Component>(
                      child: Text('${index + 1}열'),
                    ),
                  ),
                ),
                for (var r = 1; r <= 12; r++)
                  CoreTableRowData<Component>(
                    cells: List.generate(
                      6,
                      (c) => CoreTableCellData<Component>(
                        child: Text('$r행 · ${c + 1}열'),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
      styles: Styles(
        raw: const {
          'height': '320px',
          'width': '100%',
          // Prevent the flex parent from shrinking this container below the
          // grid's natural width — otherwise the ScrollableClient can't
          // detect horizontal overflow.
          'min-width': '0',
        },
      ),
    );
  }
}
```

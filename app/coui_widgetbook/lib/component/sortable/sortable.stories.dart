import 'package:coui_flutter/coui_flutter.dart';
import 'package:widgetbook/widgetbook.dart';

part 'sortable.stories.g.dart';

/// Default number of sortable items.
const _kDefaultItemCount = 5;

/// Number of items in the tiles story — two full rows of three.
const _kTilesItemCount = 6;

/// Columns in the tiles story.
const _kTilesColumns = 3;

/// Height of a tile in the tiles story (logical px).
const _kTileHeight = 64.0;

/// Interactive demo host for [Sortable] stories.
///
/// Owns the item list so drag-reordering persists. The list rebuilds
/// whenever the [itemCount] knob changes, and is made anew when [axis]
/// changes — the drag's direction lock is set when the list is first built.
class SortableDemo extends StatefulWidget {
  /// Creates a [SortableDemo].
  const SortableDemo({
    super.key,
    this.itemCount = _kDefaultItemCount,
    this.axis = CoreSortableContract.defaultAxis,
    this.columns,
    this.dragActivation = CoreSortableContract.defaultDragActivation,
    this.showHandles = true,
  });

  /// Number of sortable items.
  final int itemCount;

  /// The direction the list lays its items out in.
  final CoreSortableAxis axis;

  /// Equal columns of a `grid` list (null = wrap by content).
  final int? columns;

  /// How a press picks an item up.
  final CoreSortableDragActivation dragActivation;

  /// Whether each row places the drag handle. Without it the whole row is
  /// the grab surface and the row itself takes the keyboard.
  final bool showHandles;

  @override
  State<SortableDemo> createState() => _SortableDemoState();
}

class _SortableDemoState extends State<SortableDemo> {
  // deferred init must read widget.
  late List<String> _items = _freshItems;

  List<String> get _freshItems => [
    for (int i = 1; i <= widget.itemCount; i += 1) 'Item $i',
  ];

  @override
  void didUpdateWidget(SortableDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemCount != widget.itemCount) {
      _items = _freshItems;
    }
  }

  void handleReorder({required int oldIndex, required int newIndex}) {
    setState(() {
      final newItems = [..._items];
      final item = newItems.removeAt(oldIndex);
      newItems.insert(newIndex, item);
      _items = newItems;
    });
  }

  @override
  Widget build(BuildContext context) {
    final columns = widget.columns;

    return Sortable(
      key: ValueKey(widget.axis),
      itemCount: _items.length,
      axis: widget.axis,
      columns: columns != null && columns > 0 ? columns : null,
      dragActivation: widget.dragActivation,
      itemBuilder: (context, index, dragHandle, removeButton) {
        if (!widget.showHandles) {
          return SizedBox(
            height: _kTileHeight,
            child: Center(child: Text(_items[index])),
          );
        }

        return Row(
          mainAxisSize: .min,
          spacing: CoreSpace.space8,
          children: [
            dragHandle,
            Text(_items[index]),
          ],
        );
      },
      onReorder: (oldIndex, newIndex) =>
          handleReorder(oldIndex: oldIndex, newIndex: newIndex),
    );
  }
}

/// Navigation metadata for the Sortable component.
const kComponentMeta = ComponentMeta(name: 'Sortable', path: 'form');

/// Story metadata for [SortableDemo].
const kMeta = Meta(SortableDemo.new);

/// Drag-to-reorder list with an item count knob.
final $Default = _Story();

/// A handle-less grid of tiles in equal columns that a long press lifts —
/// a short tap stays the tile's, a swipe scrolls.
final $Tiles = _Story(
  name: 'Tiles',
  args: _Args(
    itemCount: IntArg(_kTilesItemCount),
    axis: EnumArg(CoreSortableAxis.grid, values: CoreSortableAxis.values),
    columns: NullableIntArg(_kTilesColumns),
    dragActivation: EnumArg(
      CoreSortableDragActivation.longPress,
      values: CoreSortableDragActivation.values,
    ),
    showHandles: BoolArg(false),
  ),
);

// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Flutter previews of `sortable`, by variant.
String sortableCode(String? variant) {
  return switch (variant) {
    'chain' => _sortableChainExample,
    'tiles' => _sortableTilesExample,
    _ => _sortableDefaultExample,
  };
}

// sortable/sortable_chain_example.dart
const _sortableChainExample = '''
class SortableChainExample extends StatefulWidget {
  const SortableChainExample({super.key});

  @override
  State<SortableChainExample> createState() => _SortableChainExampleState();
}

class _SortableChainExampleState extends State<SortableChainExample> {
  List<String> _items = const ['항목 1', '항목 2', '항목 3'];

  void handleReorder(int oldIndex, int newIndex) {
    setState(() {
      final newItems = [..._items];
      final item = newItems.removeAt(oldIndex);
      newItems.insert(newIndex, item);
      _items = newItems;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Sortable(
      itemCount: _items.length,
      onReorder: handleReorder,
      itemBuilder: (context, index, dragHandle, removeButton) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Theme.of(context).geometry.space(CoreSpace.space8),
          children: [
            dragHandle,
            Text(_items[index]),
          ],
        );
      },
    ).withStyle(
      const CoreSortableStyle(
        itemBackgroundColor: CoreColor.token(CoreColors.surfaceContainerHigh),
        itemBorderRadius: CoreBorderRadius.all(CoreRadius.radius16),
        itemPadding: CoreEdgeInsets.symmetric(
          horizontal: CoreSpace.space16,
          vertical: CoreSpace.space12,
        ),
        handleColor: CoreColor.token(CoreColors.primary),
      ),
    );
  }
}''';

// sortable/sortable_tiles_example.dart
const _sortableTilesExample = r'''
class SortableTilesExample extends StatefulWidget {
  const SortableTilesExample({super.key});

  @override
  State<SortableTilesExample> createState() => _SortableTilesExampleState();
}

class _SortableTilesExampleState extends State<SortableTilesExample> {
  List<String> _pages = const ['1쪽', '2쪽', '3쪽', '4쪽', '5쪽', '6쪽'];
  String _status = '눌러서 열고, 길게 눌러 옮겨 보세요.';

  void handleReorder(int oldIndex, int newIndex) {
    setState(() {
      final pages = [..._pages];
      pages.insert(newIndex, pages.removeAt(oldIndex));
      _pages = pages;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Theme.of(context).geometry.space(CoreSpace.space8),
      children: [
        Sortable(
          itemCount: _pages.length,
          axis: CoreSortableAxis.grid,
          // 목록 폭을 같은 폭의 세 열로 나눕니다.
          columns: 3,
          // 짧게 누르면 타일이 받고, 쓸어 넘기면 화면이 스크롤됩니다.
          // 길게 누르고 있으면 타일이 들리고, 손을 떼지 않고 끌어 옮깁니다.
          dragActivation: CoreSortableDragActivation.longPress,
          onReorder: handleReorder,
          // onReorderEnd 는 onReorder 다음에 불려, index 가 놓인 자리입니다.
          onReorderStart: (index) => setState(() => _status = '${_pages[index]}을 옮기는 중이에요.'),
          onReorderEnd: (index) => setState(() => _status = '${_pages[index]}을 놓았어요.'),
          // dragHandle 을 놓지 않으면 타일 전체를 잡아 끕니다. 키보드로는
          // 타일을 감싼 행에 포커스를 두고 같은 키로 옮깁니다.
          itemBuilder: (context, index, dragHandle, removeButton) => Clickable(
            onPressed: () => setState(() => _status = '${_pages[index]}을 열었어요.'),
            child: SizedBox(
              height: 64,
              child: Center(child: Text(_pages[index])),
            ),
          ),
        ),
        Text(_status).labelMedium.onSurfaceVariant,
      ],
    );
  }
}''';

// sortable/sortable_default_example.dart
const _sortableDefaultExample = '''
class SortableDefaultExample extends StatefulWidget {
  const SortableDefaultExample({super.key});

  @override
  State<SortableDefaultExample> createState() => _SortableDefaultExampleState();
}

class _SortableDefaultExampleState extends State<SortableDefaultExample> {
  List<String> _items = const ['항목 1', '항목 2', '항목 3'];

  void handleReorder(int oldIndex, int newIndex) {
    setState(() {
      final newItems = [..._items];
      final item = newItems.removeAt(oldIndex);
      newItems.insert(newIndex, item);
      _items = newItems;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Sortable(
      itemCount: _items.length,
      onReorder: handleReorder,
      itemBuilder: (context, index, dragHandle, removeButton) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Theme.of(context).geometry.space(CoreSpace.space10),
          children: [
            dragHandle,
            Text(_items[index]),
          ],
        );
      },
    );
  }
}''';

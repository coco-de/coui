import 'package:coui_flutter/coui_flutter.dart';

/// A grid of pages that ends in a button adding a page — `trailing` after the
/// last item, and `itemRunSpacing` spacing the rows apart on their own. The
/// button is not one of the pages: it stays put while a page is dragged, and
/// no page lands on it. Mirrors the Web example of the same name.
class SortableTrailingExample extends StatefulWidget {
  const SortableTrailingExample({super.key});

  @override
  State<SortableTrailingExample> createState() => _SortableTrailingExampleState();
}

class _SortableTrailingExampleState extends State<SortableTrailingExample> {
  List<String> _pages = const ['1쪽', '2쪽', '3쪽', '4쪽'];

  void handleReorder(int oldIndex, int newIndex) {
    setState(() {
      final pages = [..._pages];
      pages.insert(newIndex, pages.removeAt(oldIndex));
      _pages = pages;
    });
  }

  void handleAdd() {
    setState(() => _pages = [..._pages, '${_pages.length + 1}쪽']);
  }

  @override
  Widget build(BuildContext context) {
    return Sortable(
      itemCount: _pages.length,
      axis: CoreSortableAxis.grid,
      columns: 3,
      onReorder: handleReorder,
      // 줄 사이만 칸 사이보다 넓힙니다. 세로 · 가로 목록은 읽지 않습니다.
      sortableStyle: const CoreSortableStyle(itemRunSpacing: CoreSpace.space16),
      itemBuilder: (context, index, dragHandle, removeButton) => Row(
        spacing: Theme.of(context).geometry.space(CoreSpace.space8),
        children: [
          dragHandle,
          Expanded(child: Text(_pages[index])),
        ],
      ),
      // 마지막 쪽 다음 칸에 놓입니다. 순서를 바꾸는 대상이 아니라 끄는 동안
      // 움직이지 않고, 그 위에 놓아도 이 칸의 자리가 되지 않습니다.
      trailing: Button(
        variant: .outline,
        size: .lg,
        expanded: true,
        onPressed: handleAdd,
        leading: const Icon(LucideIcons.plus),
        child: const Text('추가'),
      ),
    );
  }
}

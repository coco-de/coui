import 'package:coui_flutter/coui_flutter.dart';

/// A handle-less grid of tiles that a tap opens and a long press lifts —
/// `axis: grid` with `columns`, `dragActivation: longPress` and the reorder
/// start / end callbacks together. Each tile is a `Clickable`, so the focus
/// order of a handle-less row (the row, then the tile, then the next row)
/// shows too. Mirrors the Web example of the same name.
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
}

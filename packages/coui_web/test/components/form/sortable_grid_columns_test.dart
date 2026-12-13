// `columns` on a `grid` list: the list becomes a CSS grid of equal columns —
// `minmax(0, 1fr)`, so a wide item cannot widen its column, the way the
// Flutter twin hands every item the same width — and a `grid` without it,
// or a list on another axis, renders as it always has.
//
// `testServer` because the assertion is about the markup the page gets.
import 'package:coui_web/coui_web.dart';
import 'package:html/dom.dart' as html;
import 'package:jaspr_test/server_test.dart';

Component _sortable({
  CoreSortableAxis axis = .grid,
  int? columns,
  bool reorderable = true,
}) => Sortable(
  itemCount: 7,
  axis: axis,
  columns: columns,
  onReorder: reorderable ? (_, _) {} : null,
  itemBuilder: (index, handle, remove) => div([handle, Text('Item $index')]),
);

Future<html.Element> _list(ServerTester tester, Component sortable) async {
  tester.pumpComponent(CoUIWeb(theme: .coui, child: sortable));
  final response = await tester.request('/');

  return response.document!.querySelector('[role="list"]')!;
}

Set<String> _classesOf(html.Element element) =>
    (element.attributes['class'] ?? '').split(' ').toSet();

/// The rows the list owns — `<style>` takes no part in the layout.
List<html.Element> _cellsOf(html.Element list) =>
    list.children.where((child) => child.localName != 'style').toList();

void main() {
  group('Sortable grid with columns', () {
    testServer('lays its items out in equal columns', (tester) async {
      final list = await _list(tester, _sortable(columns: 3));

      expect(_classesOf(list), containsAll(['grid', 'w-full']));
      expect(_classesOf(list), isNot(contains('flex-wrap')));
      expect(
        list.attributes['style'],
        contains('grid-template-columns: repeat(3, minmax(0, 1fr))'),
      );
      // The gap still separates cells on both axes.
      expect(list.attributes['style'], contains('gap'));
      // Every item is a cell of the grid itself, not of a wrapper.
      expect(_cellsOf(list), hasLength(7));
    });

    testServer('a list that cannot reorder keeps its columns', (tester) async {
      final list = await _list(
        tester,
        _sortable(columns: 2, reorderable: false),
      );

      expect(
        list.attributes['style'],
        contains('grid-template-columns: repeat(2, minmax(0, 1fr))'),
      );
      expect(_cellsOf(list), hasLength(7));
    });

    testServer('a grid without columns still wraps by content', (
      tester,
    ) async {
      final list = await _list(tester, _sortable());

      expect(_classesOf(list), containsAll(['flex', 'flex-wrap', 'w-full']));
      expect(_classesOf(list), isNot(contains('grid')));
      expect(
        list.attributes['style'],
        isNot(contains('grid-template-columns')),
      );
    });

    for (final axis in const <CoreSortableAxis>[.vertical, .horizontal]) {
      testServer('a ${axis.name} list ignores columns', (tester) async {
        final withColumns = await _list(
          tester,
          _sortable(axis: axis, columns: 3),
        );
        final classes = _classesOf(withColumns);
        final style = withColumns.attributes['style'];

        final without = await _list(tester, _sortable(axis: axis));
        expect(classes, _classesOf(without));
        expect(style, without.attributes['style']);
        expect(style, isNot(contains('grid-template-columns')));
      });
    }

    test('needs at least one column', () {
      expect(
        () => Sortable(
          itemCount: 1,
          axis: .grid,
          columns: 0,
          itemBuilder: (index, handle, remove) => handle,
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}

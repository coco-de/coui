// `CoreSortableStyle.itemTouchTargetSize` on the Web: each row holds an
// element of its own that carries the kit's pointer-target marker, whose
// global `::after` grows to the floor around a smaller row and draws
// nothing. The row cannot carry the marker itself — a row is a surface, and
// a material preset draws on the surface's own `::after` and `::before` —
// so these tests pin where the marker sits: inside every row, last, over the
// row's box and under its content, never on the row and never in the
// trailing. The floor is stated on that element only when a style sets it;
// the marker's rule falls back to the default otherwise. The browser file
// beside this one (`sortable_touch_target_browser_test.dart`) shows the
// region accepting a pointer.
import 'package:coui_web/coui_web.dart';
import 'package:html/dom.dart' as html;
import 'package:jaspr_test/jaspr_test.dart';
import 'package:jaspr_test/server_test.dart' as server;

import '../../helpers/pump_with_theme.dart';

typedef _Layout = ({String name, CoreSortableAxis axis, int? columns});

const List<_Layout> _kLayouts = [
  (name: 'vertical', axis: .vertical, columns: null),
  (name: 'horizontal', axis: .horizontal, columns: null),
  (name: 'grid', axis: .grid, columns: null),
  (name: 'grid with columns', axis: .grid, columns: 3),
];

Component _sortable({
  CoreSortableAxis axis = .vertical,
  int? columns,
  bool reorderable = true,
  bool trailing = false,
  CoreSortableStyle? sortableStyle,
}) => Sortable(
  itemCount: 3,
  axis: axis,
  columns: columns,
  onReorder: reorderable ? (_, _) {} : null,
  sortableStyle: sortableStyle,
  itemBuilder: (index, handle, remove) => div([Component.text('Row $index')]),
  trailing: trailing ? const button([Component.text('Add')]) : null,
);

Future<html.Element> _list(
  server.ServerTester tester,
  Component sortable, {
  ThemeData? theme,
}) async {
  tester.pumpComponent(CoUIWeb(theme: theme ?? .coui, child: sortable));
  final response = await tester.request('/');

  return response.document!.querySelector('[role="list"]')!;
}

List<html.Element> _rows(html.Element list) =>
    list.querySelectorAll('[role="listitem"][data-index]');

List<String> _classesOf(html.Element element) =>
    (element.attributes['class'] ?? '').split(' ');

/// An element's inline declarations, by property.
Map<String, String> _styleOf(html.Element element) => {
  for (final declaration in (element.attributes['style'] ?? '').split(';'))
    if (declaration.contains(':'))
      declaration.substring(0, declaration.indexOf(':')).trim(): declaration
          .substring(declaration.indexOf(':') + 1)
          .trim(),
};

/// The row's own element that carries the marker.
html.Element _target(html.Element row) {
  final marked = row.querySelectorAll('.$kWebTouchTargetMarker');
  expect(marked, hasLength(1), reason: 'one marked element per row');

  return marked.single;
}

/// Captures the ambient themed [BuildContext] so a resolver-level test can
/// call `resolveSortable` directly.
class _ContextCapture extends StatelessComponent {
  const _ContextCapture(this.onBuild);

  final void Function(BuildContext context) onBuild;

  @override
  Component build(BuildContext context) {
    onBuild(context);

    return const div([]);
  }
}

ThemeData _themeWith(CoreSortableStyle style) => ThemeData(
  coreComponentTheme: CoreComponentTheme(
    sortable: CoreSortableTheme(style: style),
  ),
);

void main() {
  group('Sortable row pointer region (server)', () {
    for (final layout in _kLayouts) {
      for (final reorderable in [true, false]) {
        final kind = reorderable ? 'reorderable' : 'fixed';

        server.testServer('a $kind ${layout.name} list marks an element of '
            'each row, not the row', (tester) async {
          final list = await _list(
            tester,
            _sortable(
              axis: layout.axis,
              columns: layout.columns,
              reorderable: reorderable,
            ),
          );
          final rows = _rows(list);

          expect(rows, hasLength(3));
          expect(
            list.querySelectorAll('.$kWebTouchTargetMarker'),
            hasLength(3),
          );
          for (final row in rows) {
            // The row is a surface; its pseudo-elements are the material's.
            expect(_classesOf(row), contains(kWebSurfaceMarker));
            expect(_classesOf(row), isNot(contains(kWebTouchTargetMarker)));

            final target = _target(row);
            // After the content, so the content stays the row's first child.
            expect(row.children.last, same(target));
            expect(row.children.first.text, startsWith('Row'));
            expect(target.parent, same(row));
            expect(target.localName, 'div');
            expect(target.children, isEmpty);
            expect(target.text, isEmpty);
            expect(target.attributes['aria-hidden'], 'true');
            expect(_classesOf(target), [kWebTouchTargetMarker]);
            // Over the row's box, out of its flow, under its content.
            expect(_styleOf(target), {
              'position': 'absolute',
              'inset': '0',
              'z-index': '-1',
            });
            // The row is the box it is placed in and the layer it sits in.
            expect(_styleOf(row), containsPair('position', 'relative'));
            expect(_styleOf(row), containsPair('isolation', 'isolate'));
          }
        });
      }
    }

    server.testServer('the trailing has none', (tester) async {
      final list = await _list(tester, _sortable(trailing: true));
      final tile = list.querySelector('[data-sortable-trailing]')!;

      expect(tile.querySelectorAll('.$kWebTouchTargetMarker'), isEmpty);
      expect(tile.attributes.containsKey('class'), isFalse);
      expect(tile.children.single.outerHtml, '<button>Add</button>');
      expect(
        list.querySelectorAll('.$kWebTouchTargetMarker'),
        hasLength(3),
      );
    });

    server.testServer('states no floor of its own by default', (tester) async {
      final list = await _list(tester, _sortable());

      for (final row in _rows(list)) {
        expect(
          _styleOf(_target(row)).containsKey(kWebTouchTargetVar),
          isFalse,
        );
      }
    });

    server.testServer('states the floor a style sets, in rem', (tester) async {
      final list = await _list(
        tester,
        _sortable(
          sortableStyle: const CoreSortableStyle(itemTouchTargetSize: 48),
        ),
      );

      // 48 logical px at the 16px root.
      expect(48 / kRemDivisor, 3);
      for (final row in _rows(list)) {
        expect(
          _styleOf(_target(row)),
          containsPair(kWebTouchTargetVar, '${48 / kRemDivisor}rem'),
        );
      }
    });

    server.testServer('a floor of 0 is stated too — no region past the row', (
      tester,
    ) async {
      final list = await _list(
        tester,
        _sortable(
          sortableStyle: const CoreSortableStyle(itemTouchTargetSize: 0),
        ),
      );

      expect(
        _styleOf(_target(_rows(list).first)),
        containsPair(kWebTouchTargetVar, '${0 / kRemDivisor}rem'),
      );
    });

    server.testServer('a theme sets it, and the instance wins', (tester) async {
      final themed = await _list(
        tester,
        _sortable(),
        theme: _themeWith(const CoreSortableStyle(itemTouchTargetSize: 32)),
      );
      expect(
        _styleOf(_target(_rows(themed).first)),
        containsPair(kWebTouchTargetVar, '${32 / kRemDivisor}rem'),
      );

      final overridden = await _list(
        tester,
        _sortable(
          sortableStyle: const CoreSortableStyle(itemTouchTargetSize: 48),
        ),
        theme: _themeWith(const CoreSortableStyle(itemTouchTargetSize: 32)),
      );
      expect(
        _styleOf(_target(_rows(overridden).first)),
        containsPair(kWebTouchTargetVar, '${48 / kRemDivisor}rem'),
      );
    });
  });

  group('Sortable row pointer region (resolver)', () {
    testComponents('rides its own chrome, the floor only when set', (
      tester,
    ) async {
      late BuildContext context;
      pumpWithTheme(tester, _ContextCapture((captured) => context = captured));
      final plain = resolveSortable(context, enabled: true);
      final sized = resolveSortable(
        context,
        enabled: true,
        sortableStyle: const CoreSortableStyle(itemTouchTargetSize: 40),
      );

      expect(plain.itemTouchTarget.className, kWebTouchTargetMarker);
      expect(plain.itemTouchTarget.inlineStyles?.properties, {
        'position': 'absolute',
        'inset': '0',
        'z-index': '-1',
      });
      expect(sized.itemTouchTarget.inlineStyles?.properties, {
        'position': 'absolute',
        'inset': '0',
        'z-index': '-1',
        kWebTouchTargetVar: '${40 / kRemDivisor}rem',
      });
      // The row's own chrome never takes the marker, and is the box and
      // the layer the marked element is placed in.
      expect(
        plain.item.className.split(' '),
        isNot(contains(kWebTouchTargetMarker)),
      );
      expect(
        plain.item.inlineStyles?.properties,
        allOf(
          containsPair('position', 'relative'),
          containsPair('isolation', 'isolate'),
        ),
      );
    });
  });
}

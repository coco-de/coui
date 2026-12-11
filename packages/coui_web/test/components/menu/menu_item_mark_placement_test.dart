// #281 — `CoreMenuItemStyle.markPlacement: end` puts the mark seat (the
// drawn mark and the reserved column alike) after the trailing slot, and
// `selectedLabelStyle` lays its typography over a chosen row's label in the
// selected foreground. A menu whose marks sit at the end keeps no leading
// column on its headings for the toggle rows. The Flutter twin asserts the
// same (`coui_flutter/test/components/menu/menu_item_mark_placement_test.dart`).
import 'package:coui_web/coui_web.dart';
import 'package:html/dom.dart' as html;
import 'package:jaspr_test/server_test.dart';

const CoreMenuItemStyle _kEnd = CoreMenuItemStyle(markPlacement: .end);

Component _host(Component child, {ThemeData? theme}) =>
    CoUIWeb(theme: theme ?? ThemeData.coui, child: child);

/// A bare element, so the test finds it whatever `Icon` renders.
Component _glyph(String name) =>
    Component.element(tag: 'i', attributes: {'data-glyph': name});

html.Element _glyphIn(html.Document document, String name) =>
    document.querySelector('[data-glyph="$name"]')!;

/// The row's seats in order — its children without the scoped `<style>` and
/// the wash overlay.
List<html.Element> _seats(html.Element row) => [
  for (final child in row.children)
    if (child.localName != 'style' &&
        !child.classes.contains('co-menu-item-wash'))
      child,
];

/// The row whose label reads exactly [label].
html.Element _rowOf(html.Document document, String label) {
  html.Element? node = _labelOf(document, label);
  while (node != null && !node.classes.contains('co-menu-item-row')) {
    node = node.parent;
  }
  return node!;
}

/// The flex row inside a heading entry: its leading column (when kept), the
/// gap after it, and the label.
html.Element _headingRow(html.Document document, String label) => document
    .querySelectorAll('[role="presentation"]')
    .singleWhere((entry) => entry.text.trim() == label)
    .children
    .single;

html.Element _labelOf(html.Document document, String label) => document
    .querySelectorAll('.co-menu-item-ink')
    .singleWhere((element) => element.text.trim() == label);

List<CoreMenuItem<Component>> _sortItems(String suffix) => [
  CoreMenuItem.label('Sort$suffix'),
  CoreMenuItem.radio('Name$suffix', selected: true),
  CoreMenuItem.radio('Date$suffix'),
];

void main() {
  group('MenuItem mark placement (#281)', () {
    testServer('end: the mark seat closes the row after the trailing slot', (
      tester,
    ) async {
      tester.pumpComponent(
        _host(
          MenuItem(
            label: const Text('End'),
            mark: _glyph('mark'),
            trailing: _glyph('trailing'),
            menuItemStyle: _kEnd,
            onPressed: () {},
          ),
        ),
      );
      final document = (await tester.request('/')).document!;
      final seats = _seats(_rowOf(document, 'End'));
      final markSeat = _glyphIn(document, 'mark').parent!;

      expect(seats.last, markSeat);
      expect(
        seats.indexOf(_glyphIn(document, 'trailing')),
        lessThan(seats.indexOf(markSeat)),
      );
    });

    testServer('start, the default: the mark seat still opens the row', (
      tester,
    ) async {
      tester.pumpComponent(
        _host(
          MenuItem(
            label: const Text('Start'),
            mark: _glyph('mark'),
            trailing: _glyph('trailing'),
            onPressed: () {},
          ),
        ),
      );
      final document = (await tester.request('/')).document!;

      expect(
        _seats(_rowOf(document, 'Start')).first,
        _glyphIn(document, 'mark').parent,
      );
    });

    testServer('end: a reserved column is the same seat, last in the row', (
      tester,
    ) async {
      tester.pumpComponent(
        _host(
          Component.fragment([
            MenuItem(
              label: const Text('Reserved at start'),
              reserveMark: true,
              onPressed: () {},
            ),
            MenuItem(
              label: const Text('Reserved at end'),
              trailing: _glyph('trailing'),
              reserveMark: true,
              menuItemStyle: _kEnd,
              onPressed: () {},
            ),
          ]),
        ),
      );
      final document = (await tester.request('/')).document!;
      final atStart = _seats(_rowOf(document, 'Reserved at start')).first;
      final atEnd = _seats(_rowOf(document, 'Reserved at end')).last;

      expect(atEnd.children, isEmpty);
      expect(atEnd.className, atStart.className);
      expect(atEnd.attributes['style'], atStart.attributes['style']);
    });
  });

  group('MenuItem selected label (#281)', () {
    testServer('only an enabled selected row takes the stated typography, '
        'in its selected foreground', (tester) async {
      const bold = CoreMenuItemStyle(
        selectedLabelStyle: CoreTextStyle(
          fontWeight: CoreFontWeight.bold,
          // Colour stays with `selectedForegroundColor`.
          color: CoreColor.primary,
        ),
      );
      tester.pumpComponent(
        _host(
          Component.fragment([
            MenuItem(
              label: const Text('Chosen'),
              selected: true,
              menuItemStyle: bold,
              onPressed: () {},
            ),
            MenuItem(
              label: const Text('Other'),
              menuItemStyle: bold,
              onPressed: () {},
            ),
            const MenuItem(
              label: Text('Inert'),
              selected: true,
              menuItemStyle: bold,
            ),
          ]),
        ),
      );
      final document = (await tester.request('/')).document!;
      final chosen = _labelOf(document, 'Chosen');

      expect(chosen.attributes['style'], contains('font-weight: 700'));
      expect(chosen.classes, contains('text-on-surface'));
      expect(chosen.classes, isNot(contains('text-primary')));
      for (final label in ['Other', 'Inert']) {
        expect(
          _labelOf(document, label).attributes['style'] ?? '',
          isNot(contains('font-weight')),
          reason: label,
        );
      }
    });
  });

  group('Menu with its marks at the end (#281)', () {
    testServer('the heading keeps no leading column and the checks close '
        'the rows', (tester) async {
      tester.pumpComponent(
        _host(
          Component.fragment([
            Menu(
              menuStyle: const CoreMenuStyle(itemStyle: _kEnd),
              items: _sortItems(''),
            ),
            Menu(items: _sortItems(' (start)')),
          ]),
        ),
      );
      final document = (await tester.request('/')).document!;

      expect(_headingRow(document, 'Sort').children, hasLength(1));
      expect(_seats(_rowOf(document, 'Name')).last.children, isNotEmpty);
      // The default menu still keeps the column and opens its rows with the
      // mark seat.
      expect(
        _headingRow(document, 'Sort (start)').children.length,
        greaterThan(1),
      );
      expect(
        _seats(_rowOf(document, 'Name (start)')).first.children,
        isNotEmpty,
      );
    });

    testServer('the app row theme moves them as the row slot does', (
      tester,
    ) async {
      tester.pumpComponent(
        _host(
          Menu(items: _sortItems('')),
          theme: ThemeData.coui.copyWith(
            coreComponentTheme: const CoreComponentTheme(
              menuItem: CoreMenuItemTheme(style: _kEnd),
            ),
          ),
        ),
      );
      final document = (await tester.request('/')).document!;

      expect(_headingRow(document, 'Sort').children, hasLength(1));
      expect(_seats(_rowOf(document, 'Name')).last.children, isNotEmpty);
    });
  });
}

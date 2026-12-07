// Which items of a group a browser's Tab key stops on, read off the markup:
// an element is a tab stop when it carries `tabindex="0"`.
//
// Accordion, NavigationBar and ChipGroup give every item its own stop and
// handle no arrow key, Home or End, which is what the `coui_flutter` widgets
// of the same name do
// (`packages/coui_flutter/test/components/keyboard_traversal_test.dart`).
// The groups that are one tab stop are pinned next to their components:
// `navigation/tablist_keyboard_test.dart`, `control/toggle_group_test.dart`,
// `menu/menu_item_test.dart`, `menu/menubar_keyboard_test.dart`,
// `form/multiple_choice_keyboard_test.dart` and `form/radio_group_test.dart`.
// The last case here is the one those leave out: a radio group with nothing
// checked.
import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/server_test.dart';

const _labels = ['One', 'Two', 'Three'];

Component _host(Component child) => CoUIWeb(theme: .coui, child: child);

/// The `tabindex` of every element under [child] that has one, in document
/// order, each with its role.
Future<List<String>> _tabIndices(ServerTester tester, Component child) async {
  tester.pumpComponent(_host(child));
  final document = (await tester.request('/')).document!;

  return [
    for (final element in document.querySelectorAll('[tabindex]'))
      '${element.attributes['role']} ${element.attributes['tabindex']}',
  ];
}

void main() {
  testServer('every Accordion trigger is a tab stop', (tester) async {
    expect(
      await _tabIndices(
        tester,
        Accordion(
          items: [
            for (final label in _labels)
              AccordionItem(
                title: label,
                content: const Component.text('Content'),
              ),
          ],
        ),
      ),
      ['button 0', 'button 0', 'button 0'],
    );
  });

  testServer('every NavigationBar destination is a tab stop', (tester) async {
    expect(
      await _tabIndices(
        tester,
        NavigationBar(
          items: [
            for (final label in _labels)
              CoreNavigationBarItem.destination(label: label),
          ],
          selectedIndex: 0,
          onSelected: (_) {},
        ),
      ),
      ['button 0', 'button 0', 'button 0'],
    );
  });

  testServer('every chip of a ChipGroup is a tab stop', (tester) async {
    expect(
      await _tabIndices(
        tester,
        ChipGroup<String>(
          items: _labels,
          onChanged: (_) {},
          chipBuilder:
              (item, {required selected, required enabled, required onTap}) =>
                  Chip(
                    label: item,
                    selected: selected,
                    enabled: enabled,
                    onTap: onTap,
                  ),
        ),
      ),
      ['button 0', 'button 0', 'button 0'],
    );
  });

  // One stop, as rendered: the roving value replaces the `tabindex` the
  // option's own `Clickable` writes. The rest of what the group needs for
  // its keys is pinned in `form/multiple_choice_keyboard_test.dart`.
  testServer('the selected MultipleChoice option is the one tab stop', (
    tester,
  ) async {
    expect(
      await _tabIndices(
        tester,
        MultipleChoice<String>(
          options: [for (final label in _labels) (value: label, label: label)],
          value: 'Two',
          onChanged: (_) {},
        ),
      ),
      ['radio -1', 'radio 0', 'radio -1'],
    );
  });

  testServer('a disabled MultipleChoice has no tab stop', (tester) async {
    expect(
      await _tabIndices(
        tester,
        MultipleChoice<String>(
          options: [for (final label in _labels) (value: label, label: label)],
          value: 'Two',
          enabled: false,
          onChanged: (_) {},
        ),
      ),
      isEmpty,
    );
  });

  // A radio that takes keyboard focus checks itself, and the others then
  // leave the tab order. Until one is checked, each of them has to be
  // reachable.
  testServer('with nothing checked, every radio of a RadioGroup is a tab '
      'stop', (tester) async {
    expect(
      await _tabIndices(
        tester,
        RadioGroup(
          options: [for (final label in _labels) (value: label, label: label)],
          onChanged: (_) {},
        ),
      ),
      ['radio 0', 'radio 0', 'radio 0'],
    );
  });
}

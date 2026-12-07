// What the keyboard does inside nine composite widgets on a desktop target,
// next to what the `coui_web` component of the same name does.
//
// Three facts are recorded for each widget: which items Tab stops on between
// the control before the group and the one after it, what each arrow key
// does while an item holds focus, and whether Home and End do anything.
//
// The arrow keys are pressed twice: once in an app with the framework's own
// shortcuts — a desktop `WidgetsApp` maps the arrows to directional focus
// traversal, which moves to whatever focusable sits in that direction — and
// once with those shortcuts taken out, which shows what the widget itself
// adds. A Flutter web build has no such shortcuts (the arrows scroll there),
// so the second press is also what a browser user gets.
//
// Where the two platforms agree, the test pins the behaviour, and its name
// ends in "as on Web". Where Flutter differs on purpose, the comment above
// the test says what Web does.
//
// - Tabs — the same on both: the selected tab is the one tab stop, Left
//   and Right move focus between the tabs without selecting and wrap, and
//   Home and End go to the first and the last tab. Two things are Flutter's
//   own: a disabled tab is stepped over, where Web lets the arrows reach it,
//   and Left and Right follow the reading direction.
// - ToggleGroup — the same on both: the chosen item is the one tab stop,
//   the first item when nothing is chosen. All four arrows move focus and
//   choose, wrapping, and Home and End choose the first and the last item.
//   Flutter's own: Left and Right follow the reading direction, with focus
//   on the trailing widget the group handles no key, and a press on an item
//   chooses it without giving it focus.
// - Menu — the same on both: the menu is one tab stop, Up and Down move
//   between the rows and wrap (Left and Right in a horizontal menu), Home
//   and End go to the first and the last row, and a typed letter goes to the
//   next row whose label starts with it. A disabled row stays in the
//   rotation. Flutter's own: Left and Right follow the reading direction.
// - Menubar — the same on both: the bar is one tab stop, Left and Right
//   move between the triggers and wrap, Home and End go to the first and
//   the last trigger, and Down and Up open the menu on its first and its
//   last row. In an open menu, Left and Right open the menu next to it, and
//   Tab and Escape close it and give focus back to its trigger. Flutter's
//   own: Left and Right follow the reading direction, a key in a chord is
//   left to the application, a press on a trigger opens its menu without
//   giving it focus, and choosing a row gives focus back to the trigger.
// - Accordion, NavigationBar, ChipGroup — the same on both: every item is a
//   tab stop and the component has no arrow key, Home or End.
// - MultipleChoice — the same on both: the selected option is the one tab
//   stop, the first option when nothing is selected. All four arrows move
//   focus and select, wrapping, and Home and End select the first and the
//   last option. These keys never clear the selection; with
//   `allowUnselect`, a press on the selected option does, and so do Enter
//   and Space on it. Flutter's own: Left and Right follow the reading
//   direction, a key in a chord is left to the application, and a press on
//   an option selects it without giving it focus. The Web keys are run in a
//   browser by `multiple_choice_keys_browser_test.dart` of `coui_web`.
// - RadioGroup — the same on both: the checked radio is the one tab stop,
//   and with nothing checked Tab lands on the first radio and checks it. All
//   four arrows move, wrap and check, and Home and End do nothing.
//
// The Web side is read from `packages/coui_web/lib/src/base/roving_focus.dart`
// and the nine components. Its tab stops are pinned in
// `packages/coui_web/test/components/keyboard_tab_stops_test.dart` and in the
// tests that file names.
import 'dart:ui' show SemanticsRole;

import 'package:coui_flutter/coui_flutter.dart';
import 'package:coui_flutter/src/components/infra/roving_focus/roving_focus.dart';
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;

/// Builds one group. What its callbacks report is appended to `log`.
typedef _GroupBuilder = Widget Function(List<String> log);

const _kBefore = 'before';
const _kAfter = 'after';
const _kNothing = 'nothing';
const _kHandled = 'key handled';
const _kLabels = ['One', 'Two', 'Three'];

/// Long enough for the focus and selection animations of every group here.
const _kSettle = Duration(milliseconds: 400);

/// The most Tab presses a group of three items can need, with room to spare.
const _kMaxTabPresses = 12;

const Map<String, LogicalKeyboardKey> _kArrows = {
  'Right': LogicalKeyboardKey.arrowRight,
  'Left': LogicalKeyboardKey.arrowLeft,
  'Down': LogicalKeyboardKey.arrowDown,
  'Up': LogicalKeyboardKey.arrowUp,
};

const Map<String, LogicalKeyboardKey> _kHomeEnd = {
  'Home': LogicalKeyboardKey.home,
  'End': LogicalKeyboardKey.end,
};

/// The shortcuts of the app without the arrow keys' directional traversal.
Map<ShortcutActivator, Intent> get _shortcutsWithoutArrows => {
  for (final MapEntry(key: activator, value: intent)
      in WidgetsApp.defaultShortcuts.entries)
    if (intent is! DirectionalFocusIntent) activator: intent,
};

/// A column of a focusable control, the group, and another focusable control.
Widget _harness(Widget group, {required bool frameworkArrows}) {
  return material.MaterialApp(
    key: UniqueKey(),
    shortcuts: frameworkArrows ? null : _shortcutsWithoutArrows,
    home: Theme(
      data: const ThemeData(),
      child: material.Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Focus(child: Text(_kBefore)),
              group,
              const Focus(child: Text(_kAfter)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The first text under the widget that holds focus — the label of an item,
/// or of one of the two controls around the group.
///
/// A focus scope holds focus when no widget inside it does. That is reported
/// as nothing, and not as the first text of the whole page.
String _focused() {
  final node = FocusManager.instance.primaryFocus;
  final context = node?.context;
  if (node == null || node is FocusScopeNode || context == null) {
    return _kNothing;
  }
  String? label;
  void visit(Element element) {
    if (label != null) return;
    final widget = element.widget;
    if (widget is Text) {
      label = widget.data ?? widget.textSpan?.toPlainText();
    } else if (widget is RichText) {
      label = widget.text.toPlainText();
    } else {
      element.visitChildren(visit);
    }
  }

  context.visitChildElements(visit);

  return label ?? _kNothing;
}

/// Like [_focused], and `close <label>` when focus is on the close × of the
/// tab with that label. The × has no text of its own, so its tab is read
/// from the nearest row around it that holds one.
String _focusedTabPart() {
  final label = _focused();
  final context = FocusManager.instance.primaryFocus?.context;
  if (label != _kNothing || context == null) return label;
  String? tab;
  context.visitAncestorElements((ancestor) {
    if (ancestor.widget is! Row) return true;
    void visit(Element element) {
      if (tab != null) return;
      final widget = element.widget;
      if (widget is Text) {
        tab = widget.data;
      } else {
        element.visitChildren(visit);
      }
    }

    ancestor.visitChildren(visit);

    return tab == null;
  });

  return tab == null ? _kNothing : 'close $tab';
}

/// Presses [key] with Shift held, and returns whether anything handled it.
Future<bool> _pressShifted(WidgetTester tester, LogicalKeyboardKey key) async {
  final _ = await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  final handled = await _press(tester, key);
  final _ = await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();

  return handled;
}

Future<void> _pump(
  WidgetTester tester,
  _GroupBuilder build,
  List<String> log, {
  bool frameworkArrows = true,
}) async {
  log.clear();
  await tester.pumpWidget(
    _harness(build(log), frameworkArrows: frameworkArrows),
  );
  await tester.pump(_kSettle);
}

/// Presses [key] and returns whether anything in the app handled it.
Future<bool> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  final handled = await tester.sendKeyEvent(key);
  await tester.pump();
  await tester.pump(_kSettle);

  return handled;
}

/// Where focus is, followed by what the group reported, if anything, and by
/// [_kHandled] when [handled] is set.
String _outcome(List<String> log, {bool handled = false}) => [
  _focused(),
  if (log.isNotEmpty) log.join(', '),
  if (handled) _kHandled,
].join('; ');

/// The outcome of each Tab press on the way from the control before the
/// group to the control after it: the label focus lands on, and what the
/// group reported for that press, if anything.
Future<List<String>> _tabStops(
  WidgetTester tester,
  _GroupBuilder build,
) async {
  final log = <String>[];
  await _pump(tester, build, log);
  expect(_focused(), _kNothing);
  final _ = await _press(tester, LogicalKeyboardKey.tab);
  expect(_outcome(log), _kBefore);
  final stops = <String>[];
  for (var presses = 0; presses < _kMaxTabPresses; presses += 1) {
    log.clear();
    final _ = await _press(tester, LogicalKeyboardKey.tab);
    if (_focused() == _kAfter) {
      expect(_outcome(log), _kAfter);

      return stops;
    }
    stops.add(_outcome(log));
  }
  fail('Tab did not leave the group after $_kMaxTabPresses presses: $stops');
}

/// Gives focus to the item labelled [label] without a key press, the way a
/// group that is one tab stop lets an item be reached other than by Tab.
///
/// The last text with the label is taken. A segment of a toggle group lays
/// its label out twice, to keep its width when the weight changes, and the
/// first of the two is invisible and shut out of focus.
Future<void> _focusItem(WidgetTester tester, String label) async {
  Focus.of(tester.element(find.text(label).last)).requestFocus();
  await tester.pump();
  await tester.pump(_kSettle);
}

/// Presses each of [keys] with the item labelled [from] holding focus, each
/// time in a freshly built group, and returns the outcome under the key's
/// name. Focus is brought to the item with Tab, and with [then] after it.
///
/// A group that is one tab stop sets [oneTabStop]: Tab brings focus into
/// the group, and the item then takes focus directly, so that reaching it
/// does not rest on the keys under test.
///
/// With [reportHandled] the outcome also says when something handled the
/// key. A key can be consumed without moving focus or reporting anything,
/// and this is what shows it.
Future<Map<String, String>> _pressFrom(
  WidgetTester tester,
  _GroupBuilder build,
  String from,
  Map<String, LogicalKeyboardKey> keys, {
  bool frameworkArrows = true,
  bool reportHandled = false,
  bool oneTabStop = false,
  LogicalKeyboardKey? then,
}) async {
  final outcomes = <String, String>{};
  for (final MapEntry(key: name, value: key) in keys.entries) {
    final log = <String>[];
    await _pump(tester, build, log, frameworkArrows: frameworkArrows);
    if (oneTabStop) {
      final _ = await _press(tester, LogicalKeyboardKey.tab);
      final _ = await _press(tester, LogicalKeyboardKey.tab);
      expect(_focused(), isNot(anyOf(_kBefore, _kAfter, _kNothing)));
      await _focusItem(tester, from);
    } else {
      for (var presses = 0; presses < _kMaxTabPresses; presses += 1) {
        if (_focused() == from || _focused() == _kAfter) break;
        final _ = await _press(tester, LogicalKeyboardKey.tab);
      }
    }
    if (then != null) {
      final _ = await _press(tester, then);
    }
    expect(_focused(), from, reason: 'could not bring focus to $from');
    log.clear();
    final handled = await _press(tester, key);
    outcomes[name] = _outcome(log, handled: reportHandled && handled);
  }

  return outcomes;
}

/// The outcome of a key that does nothing: focus stays, nothing is reported
/// and nothing handles the key.
Map<String, String> _unmoved(String from, Map<String, Object> keys) => {
  for (final name in keys.keys) name: from,
};

Widget _tabs(List<String> log) => _tabsWith()(log);

/// Tabs with the tab labelled [selected] selected, the tabs labelled in
/// [disabled] disabled, and text running in [direction]. With [closable]
/// every tab has a close ×, and with [inert] the tabs have no `onChanged`.
_GroupBuilder _tabsWith({
  String selected = 'One',
  Set<String> disabled = const {},
  TextDirection direction = TextDirection.ltr,
  bool closable = false,
  bool inert = false,
}) => (log) {
  var index = _kLabels.indexOf(selected);

  return Directionality(
    textDirection: direction,
    child: StatefulBuilder(
      builder: (context, setState) => Tabs(
        tabs: [
          for (final label in _kLabels)
            CoreTabItem<Widget>(
              label: label,
              enabled: !disabled.contains(label),
              onClose: closable ? () => log.add('closed $label') : null,
            ),
        ],
        selectedIndex: index,
        onChanged: inert
            ? null
            : (next) {
                log.add('selected ${_kLabels[next]}');
                setState(() => index = next);
              },
      ),
    ),
  );
};

Widget _toggleGroup(List<String> log) => _toggleGroupWith()(log);

/// A toggle group with the item labelled [chosen] chosen, or none with
/// null, running along [axis] in text that runs in [direction]. With
/// [enabled] false the group is inert, and [trailing] sits after the items.
_GroupBuilder _toggleGroupWith({
  String? chosen = 'One',
  CoreAxis axis = CoreAxis.horizontal,
  TextDirection direction = TextDirection.ltr,
  bool enabled = true,
  bool inert = false,
  Widget? trailing,
}) => (log) {
  var value = chosen;

  return Directionality(
    textDirection: direction,
    child: StatefulBuilder(
      builder: (context, setState) => ToggleGroup<String>(
        items: [
          for (final label in _kLabels)
            CoreToggleGroupItem(value: label, label: label),
        ],
        value: value,
        onChanged: inert
            ? null
            : (next) {
                log.add('chose $next');
                setState(() => value = next);
              },
        enabled: enabled,
        direction: axis,
        trailing: trailing,
      ),
    ),
  );
};

Widget _menu(List<String> log) => _menuWith()(log);

/// A menu of three action rows, with the rows labelled in [disabled]
/// disabled. With [structure] a heading sits above the rows and a divider
/// between the first and the second, and with [vertical] false the rows run
/// in a line, in text that runs in [direction].
_GroupBuilder _menuWith({
  Set<String> disabled = const {},
  bool structure = false,
  bool vertical = true,
  TextDirection direction = TextDirection.ltr,
}) =>
    (log) => Directionality(
      textDirection: direction,
      child: Menu(
        vertical: vertical,
        items: [
          if (structure) const CoreMenuItem<Widget>.label('Heading'),
          for (final label in _kLabels) ...[
            CoreMenuItem<Widget>.action(
              label,
              disabled: disabled.contains(label),
              onPressed: () => log.add('pressed $label'),
            ),
            if (structure && label == _kLabels.first)
              const CoreMenuItem<Widget>.divider(),
          ],
        ],
      ),
    );

/// A menu whose second row has a list of two rows under it.
Widget _menuWithSubmenu(List<String> log) => Menu(
  items: [
    for (final label in _kLabels)
      CoreMenuItem<Widget>.action(
        label,
        onPressed: () => log.add('pressed $label'),
        submenu: label == 'Two'
            ? [
                for (final inner in ['Inner a', 'Inner b'])
                  CoreMenuItem<Widget>.action(
                    inner,
                    onPressed: () => log.add('pressed $inner'),
                  ),
              ]
            : null,
      ),
  ],
);

/// A button labelled `Open` that opens a panel of three action rows.
Widget _dropdownMenu(List<String> log) => DropdownMenu(
  trigger: Button(onPressed: () {}, child: const Text('Open')),
  items: [
    for (final label in _kLabels)
      CoreMenuItem<Widget>.action(
        label,
        onPressed: () => log.add('pressed $label'),
      ),
  ],
);

/// A button labelled `Open` whose context menu is a panel of three action
/// rows.
Widget _contextMenu(List<String> log) => ContextMenu(
  items: [
    for (final label in _kLabels)
      CoreMenuItem<Widget>.action(
        label,
        onPressed: () => log.add('pressed $label'),
      ),
  ],
  child: Button(onPressed: () {}, child: const Text('Open')),
);

Widget _menubar(List<String> log) => _menubarWith()(log);

/// A bar of three menus with two rows each, `<menu> first` and
/// `<menu> last`, in text that runs in [direction]. [entries] replaces the
/// rows of the menus it answers for.
_GroupBuilder _menubarWith({
  TextDirection direction = TextDirection.ltr,
  List<CoreMenubarEntry>? Function(String label)? entries,
}) =>
    (log) => Directionality(
      textDirection: direction,
      child: Menubar(
        menus: [
          for (final label in _kLabels)
            CoreMenubarMenu(
              label: label,
              entries:
                  entries?.call(label) ??
                  [
                    for (final row in ['$label first', '$label last'])
                      CoreMenubarEntry.action(
                        label: row,
                        onSelect: () => log.add('chose $row'),
                      ),
                  ],
            ),
        ],
        onActiveIndexChanged: (index) =>
            log.add(index == null ? 'closed' : 'opened ${_kLabels[index]}'),
      ),
    );

Widget _accordion(List<String> log) => SizedBox(
  width: 300,
  child: Accordion(
    items: [
      for (final label in _kLabels)
        AccordionItem(
          trigger: AccordionTrigger(child: Text(label)),
          content: Text('$label content'),
        ),
    ],
  ),
);

Widget _navigationBar(List<String> log) {
  var selected = 0;

  return StatefulBuilder(
    builder: (context, setState) => NavigationBar(
      items: [
        for (final label in _kLabels)
          CoreNavigationBarItem.destination(label: label),
      ],
      selectedIndex: selected,
      onSelected: (index) {
        log.add('selected ${_kLabels[index]}');
        setState(() => selected = index);
      },
    ),
  );
}

Widget _chipGroup(List<String> log) => ChipGroup<String>(
  items: _kLabels,
  onChanged: (value) => log.add('selected ${value.join(' ')}'),
  chipBuilder: (item, {required selected, required enabled, required onTap}) =>
      Chip(onTap: onTap, label: item, enabled: enabled, selected: selected),
);

Widget _multipleChoice(List<String> log) => _multipleChoiceWith()(log);

/// Three options with the one labelled [selected] selected, or none with
/// null, in text that runs in [direction]. With [enabled] false the group is
/// disabled, with [inert] it has no `onChanged`, and with [allowUnselect] a
/// press on the selected option clears the selection.
_GroupBuilder _multipleChoiceWith({
  String? selected,
  TextDirection direction = TextDirection.ltr,
  bool enabled = true,
  bool inert = false,
  bool allowUnselect = false,
  double? width,
}) => (log) {
  var value = selected;

  return Directionality(
    textDirection: direction,
    child: SizedBox(
      width: width,
      child: StatefulBuilder(
        builder: (context, setState) => MultipleChoice<String>(
          options: [for (final label in _kLabels) (value: label, label: label)],
          value: value,
          enabled: enabled,
          allowUnselect: allowUnselect,
          onChanged: inert
              ? null
              : (next) {
                  log.add('selected $next');
                  setState(() => value = next);
                },
        ),
      ),
    ),
  );
};

_GroupBuilder _radioGroup({required String? checked}) => (log) {
  var value = checked;

  return StatefulBuilder(
    builder: (context, setState) => RadioGroup<String>(
      options: [for (final label in _kLabels) (value: label, label: label)],
      value: value,
      onChanged: (next) {
        log.add('checked $next');
        setState(() => value = next);
      },
    ),
  );
};

void main() {
  final desktop = TargetPlatformVariant.desktop();

  // Web: the tablist is one tab stop, the selected tab. Left and Right move
  // focus between tabs without selecting and wrap at the ends; Home and End
  // go to the first and the last tab; Up and Down are left to the page.
  group('Tabs', () {
    testWidgets(
      'Tab stops on the selected tab only, as on Web',
      variant: desktop,
      (
        tester,
      ) async {
        expect(await _tabStops(tester, _tabs), ['One']);
        expect(await _tabStops(tester, _tabsWith(selected: 'Two')), ['Two']);
        expect(await _tabStops(tester, _tabsWith(selected: 'Three')), [
          'Three',
        ]);
      },
    );

    for (final frameworkArrows in [true, false]) {
      final app = frameworkArrows
          ? "with the framework's arrow shortcuts"
          : 'without them';

      testWidgets(
        'Left and Right move focus without selecting and wrap, as on Web, '
        '$app',
        variant: desktop,
        (tester) async {
          Future<Map<String, String>> from(String label) => _pressFrom(
            tester,
            _tabs,
            label,
            {'Right': _kArrows['Right']!, 'Left': _kArrows['Left']!},
            frameworkArrows: frameworkArrows,
            reportHandled: true,
            oneTabStop: true,
          );

          expect(await from('One'), {
            'Right': 'Two; $_kHandled',
            'Left': 'Three; $_kHandled',
          });
          expect(await from('Two'), {
            'Right': 'Three; $_kHandled',
            'Left': 'One; $_kHandled',
          });
          expect(await from('Three'), {
            'Right': 'One; $_kHandled',
            'Left': 'Two; $_kHandled',
          });
        },
      );

      testWidgets(
        'Home and End go to the first and the last tab, as on Web, $app',
        variant: desktop,
        (tester) async {
          Future<Map<String, String>> from(String label) => _pressFrom(
            tester,
            _tabs,
            label,
            _kHomeEnd,
            frameworkArrows: frameworkArrows,
            reportHandled: true,
            oneTabStop: true,
          );

          expect(await from('Two'), {
            'Home': 'One; $_kHandled',
            'End': 'Three; $_kHandled',
          });
          // At an end the key is still the tab list's, and focus stays.
          expect(await from('One'), {
            'Home': 'One; $_kHandled',
            'End': 'Three; $_kHandled',
          });
        },
      );
    }

    testWidgets(
      'Up and Down are not its keys, as on Web: the framework leaves the '
      'tab list with them, and without its shortcuts they do nothing',
      variant: desktop,
      (tester) async {
        final upDown = {'Down': _kArrows['Down']!, 'Up': _kArrows['Up']!};

        expect(
          await _pressFrom(tester, _tabs, 'Two', upDown, oneTabStop: true),
          {'Down': _kAfter, 'Up': _kBefore},
        );
        expect(
          await _pressFrom(
            tester,
            _tabs,
            'Two',
            upDown,
            frameworkArrows: false,
            reportHandled: true,
            oneTabStop: true,
          ),
          _unmoved('Two', upDown),
        );
      },
    );

    testWidgets(
      'Enter and Space select the tab that holds focus',
      variant: desktop,
      (
        tester,
      ) async {
        expect(
          await _pressFrom(
            tester,
            _tabs,
            'Two',
            {
              'Enter': LogicalKeyboardKey.enter,
              'Space': LogicalKeyboardKey.space,
            },
            reportHandled: true,
            oneTabStop: true,
          ),
          {
            'Enter': 'Two; selected Two; $_kHandled',
            'Space': 'Two; selected Two; $_kHandled',
          },
        );
      },
    );

    // The tab that holds focus is the only stop while it does. With the
    // selected tab as a second stop, Tab from a tab before it would land on
    // it and stay in the tab list.
    testWidgets(
      'Tab and Shift+Tab leave the tab list from a tab that is not selected',
      variant: desktop,
      (tester) async {
        for (final selected in _kLabels) {
          final log = <String>[];
          await _pump(tester, _tabsWith(selected: selected), log);
          final _ = await _press(tester, LogicalKeyboardKey.tab);
          final _ = await _press(tester, LogicalKeyboardKey.tab);
          expect(_focused(), selected);

          final other = selected == 'Two' ? 'One' : 'Two';
          await _focusItem(tester, other);
          final _ = await _press(tester, LogicalKeyboardKey.tab);
          expect(_outcome(log), _kAfter, reason: 'Tab, $selected selected');

          await _focusItem(tester, other);
          final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
          expect(
            _outcome(log),
            _kBefore,
            reason: 'Shift+Tab, $selected selected',
          );
        }
      },
    );

    testWidgets(
      'Shift+Tab from the control after it lands on the selected tab',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        await _pump(tester, _tabsWith(selected: 'Two'), log);
        for (var presses = 0; presses < 3; presses += 1) {
          final _ = await _press(tester, LogicalKeyboardKey.tab);
        }
        expect(_focused(), _kAfter);

        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'Two');
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), _kBefore);
      },
    );

    testWidgets('the stop follows the selection', variant: desktop, (
      tester,
    ) async {
      final log = <String>[];
      await _pump(tester, _tabs, log);
      final _ = await _press(tester, LogicalKeyboardKey.tab);
      final _ = await _press(tester, LogicalKeyboardKey.tab);
      final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
      final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
      final _ = await _press(tester, LogicalKeyboardKey.enter);
      expect(_outcome(log), 'Three; selected Three');

      // Focus moves on without selecting, and leaves the tab list.
      final _ = await _press(tester, LogicalKeyboardKey.arrowLeft);
      final _ = await _press(tester, LogicalKeyboardKey.tab);
      expect(_focused(), _kAfter);

      final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
      expect(_focused(), 'Three');
    });

    testWidgets('tabs that cannot be selected are no stop', variant: desktop, (
      tester,
    ) async {
      expect(await _tabStops(tester, _tabsWith(inert: true)), isEmpty);
      expect(
        await _tabStops(tester, _tabsWith(disabled: _kLabels.toSet())),
        isEmpty,
      );
    });

    // As on Web, where the × is a button beside the tab and outside the
    // roving items. What an arrow does on a × differs: Web moves focus to
    // the tab next to the selected one, and here the tab list leaves the
    // key alone.
    testWidgets(
      'a close × is a stop of its own, and the keys of the tab list do '
      'nothing on it',
      variant: desktop,
      (tester) async {
        final closable = _tabsWith(selected: 'Two', closable: true);
        final log = <String>[];
        await _pump(tester, closable, log, frameworkArrows: false);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_focused(), _kBefore);
        final stops = <String>[];
        for (var presses = 0; presses < _kMaxTabPresses; presses += 1) {
          final _ = await _press(tester, LogicalKeyboardKey.tab);
          if (_focused() == _kAfter) break;
          stops.add(_focusedTabPart());
        }
        expect(stops, ['close One', 'Two', 'close Two', 'close Three']);
        expect(log, isEmpty);

        for (final MapEntry(key: name, value: key) in {
          ..._kArrows,
          ..._kHomeEnd,
        }.entries) {
          await _pump(tester, closable, log, frameworkArrows: false);
          for (var presses = 0; presses < 4; presses += 1) {
            final _ = await _press(tester, LogicalKeyboardKey.tab);
          }
          expect(_focusedTabPart(), 'close Two');

          expect(await _press(tester, key), isFalse, reason: name);
          expect(_focusedTabPart(), 'close Two', reason: name);
          expect(log, isEmpty, reason: name);
        }

        // The arrows on a tab pass over the ×.
        await _pump(tester, closable, log, frameworkArrows: false);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_focusedTabPart(), 'Two');
        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_focusedTabPart(), 'Three');
        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_focusedTabPart(), 'One');
      },
    );

    // On Web the arrows reach a disabled tab, which stays inert. A disabled
    // Flutter control takes no focus, so the arrows go on to the next tab.
    // The framework's arrow shortcuts are taken out, so that a key reported
    // as handled was handled by the tab list.
    testWidgets('a disabled tab is stepped over', variant: desktop, (
      tester,
    ) async {
      final arrows = {'Right': _kArrows['Right']!, 'Left': _kArrows['Left']!};
      Future<Map<String, String>> from(
        _GroupBuilder build,
        String label,
        Map<String, LogicalKeyboardKey> keys,
      ) => _pressFrom(
        tester,
        build,
        label,
        keys,
        frameworkArrows: false,
        reportHandled: true,
        oneTabStop: true,
      );

      final middleDisabled = _tabsWith(disabled: {'Two'});
      expect(await _tabStops(tester, middleDisabled), ['One']);
      expect(await from(middleDisabled, 'One', arrows), {
        'Right': 'Three; $_kHandled',
        'Left': 'Three; $_kHandled',
      });
      expect(await from(middleDisabled, 'Three', arrows), {
        'Right': 'One; $_kHandled',
        'Left': 'One; $_kHandled',
      });

      // Home and End go to the first and the last tab that can take focus.
      final firstDisabled = _tabsWith(selected: 'Two', disabled: {'One'});
      expect(await from(firstDisabled, 'Three', _kHomeEnd), {
        'Home': 'Two; $_kHandled',
        'End': 'Three; $_kHandled',
      });
      expect(await from(firstDisabled, 'Three', arrows), {
        'Right': 'Two; $_kHandled',
        'Left': 'Two; $_kHandled',
      });
      final lastDisabled = _tabsWith(disabled: {'Three'});
      expect(await from(lastDisabled, 'One', _kHomeEnd), {
        'Home': 'One; $_kHandled',
        'End': 'Two; $_kHandled',
      });

      // With one tab left to go to, every key stays on it and is handled.
      final endsDisabled = _tabsWith(
        selected: 'Two',
        disabled: {'One', 'Three'},
      );
      expect(await from(endsDisabled, 'Two', {...arrows, ..._kHomeEnd}), {
        for (final name in [...arrows.keys, ..._kHomeEnd.keys])
          name: 'Two; $_kHandled',
      });
      // A selected tab that is disabled cannot be the stop: the first tab
      // that can take focus is.
      expect(await _tabStops(tester, _tabsWith(disabled: {'One'})), ['Two']);
    });

    // The Web arrows take Right for the next tab in either direction.
    testWidgets(
      'Left and Right follow the reading direction',
      variant: desktop,
      (tester) async {
        expect(
          await _pressFrom(
            tester,
            _tabsWith(direction: TextDirection.rtl),
            'One',
            {'Right': _kArrows['Right']!, 'Left': _kArrows['Left']!},
            frameworkArrows: false,
            oneTabStop: true,
          ),
          {'Right': 'Three', 'Left': 'Two'},
        );
      },
    );

    testWidgets(
      'an arrow in a chord is left to the application',
      variant: desktop,
      (
        tester,
      ) async {
        final log = <String>[];
        await _pump(tester, _tabs, log, frameworkArrows: false);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_focused(), 'One');

        for (final modifier in [
          LogicalKeyboardKey.shiftLeft,
          LogicalKeyboardKey.altLeft,
          LogicalKeyboardKey.controlLeft,
          LogicalKeyboardKey.metaLeft,
        ]) {
          final _ = await tester.sendKeyDownEvent(modifier);
          final handled = await _press(tester, LogicalKeyboardKey.arrowRight);
          final _ = await tester.sendKeyUpEvent(modifier);
          await tester.pump();

          expect(handled, isFalse, reason: modifier.debugName);
          expect(_outcome(log), 'One', reason: modifier.debugName);
        }
      },
    );
  });

  // Web: the group is one tab stop, the chosen item. Every arrow moves focus
  // and chooses the item it lands on, wrapping at the ends; Home and End
  // choose the first and the last item.
  group('ToggleGroup', () {
    testWidgets(
      'Tab stops on the chosen item only, and on the first item when '
      'nothing is chosen, as on Web',
      variant: desktop,
      (tester) async {
        expect(await _tabStops(tester, _toggleGroup), ['One']);
        expect(await _tabStops(tester, _toggleGroupWith(chosen: 'Three')), [
          'Three',
        ]);
        // Tab does not choose on the way in.
        expect(await _tabStops(tester, _toggleGroupWith(chosen: null)), [
          'One',
        ]);
      },
    );

    for (final frameworkArrows in [true, false]) {
      final app = frameworkArrows
          ? "with the framework's arrow shortcuts"
          : 'without them';

      testWidgets(
        'every arrow moves focus, chooses and wraps, as on Web, $app',
        variant: desktop,
        (tester) async {
          Future<Map<String, String>> from(String label) => _pressFrom(
            tester,
            _toggleGroup,
            label,
            _kArrows,
            frameworkArrows: frameworkArrows,
            reportHandled: true,
            oneTabStop: true,
          );

          expect(await from('One'), {
            'Right': 'Two; chose Two; $_kHandled',
            'Left': 'Three; chose Three; $_kHandled',
            'Down': 'Two; chose Two; $_kHandled',
            'Up': 'Three; chose Three; $_kHandled',
          });
          expect(await from('Two'), {
            'Right': 'Three; chose Three; $_kHandled',
            'Left': 'One; chose One; $_kHandled',
            'Down': 'Three; chose Three; $_kHandled',
            'Up': 'One; chose One; $_kHandled',
          });
          expect(await from('Three'), {
            'Right': 'One; chose One; $_kHandled',
            'Left': 'Two; chose Two; $_kHandled',
            'Down': 'One; chose One; $_kHandled',
            'Up': 'Two; chose Two; $_kHandled',
          });
        },
      );

      testWidgets(
        'Home and End choose the first and the last item, as on Web, $app',
        variant: desktop,
        (tester) async {
          Future<Map<String, String>> from(String label) => _pressFrom(
            tester,
            _toggleGroup,
            label,
            _kHomeEnd,
            frameworkArrows: frameworkArrows,
            reportHandled: true,
            oneTabStop: true,
          );

          expect(await from('Two'), {
            'Home': 'One; chose One; $_kHandled',
            'End': 'Three; chose Three; $_kHandled',
          });
          // On the item the key goes to, focus stays and the item is
          // chosen again, as a press on a chosen item does.
          expect(await from('One'), {
            'Home': 'One; chose One; $_kHandled',
            'End': 'Three; chose Three; $_kHandled',
          });
        },
      );
    }

    testWidgets(
      'the arrows are the same in a vertical group, as on Web',
      variant: desktop,
      (
        tester,
      ) async {
        expect(
          await _pressFrom(
            tester,
            _toggleGroupWith(axis: CoreAxis.vertical),
            'One',
            _kArrows,
            frameworkArrows: false,
            oneTabStop: true,
          ),
          {
            'Right': 'Two; chose Two',
            'Left': 'Three; chose Three',
            'Down': 'Two; chose Two',
            'Up': 'Three; chose Three',
          },
        );
      },
    );

    testWidgets(
      'Enter and Space choose the item that holds focus',
      variant: desktop,
      (
        tester,
      ) async {
        expect(
          await _pressFrom(
            tester,
            _toggleGroup,
            'Two',
            {
              'Enter': LogicalKeyboardKey.enter,
              'Space': LogicalKeyboardKey.space,
            },
            reportHandled: true,
            oneTabStop: true,
          ),
          {
            'Enter': 'Two; chose Two; $_kHandled',
            'Space': 'Two; chose Two; $_kHandled',
          },
        );
      },
    );

    testWidgets(
      'Tab and Shift+Tab leave the group, and Shift+Tab comes back to the '
      'chosen item',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        await _pump(tester, _toggleGroupWith(chosen: 'Two'), log);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'Two');
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), _kAfter);

        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'Two');
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), _kBefore);

        // An arrow chooses, and the stop goes with the choice.
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_outcome(log), 'Three; chose Three');
        log.clear();
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), _kAfter);
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'Three');
      },
    );

    testWidgets(
      'a disabled group is no stop, as on Web',
      variant: desktop,
      (tester) async {
        expect(
          await _tabStops(tester, _toggleGroupWith(enabled: false)),
          isEmpty,
        );
      },
    );

    // On Web the items of such a group stay in the tab order.
    testWidgets(
      'an enabled group without onChanged is no stop',
      variant: desktop,
      (tester) async {
        expect(
          await _tabStops(tester, _toggleGroupWith(inert: true)),
          isEmpty,
        );
      },
    );

    testWidgets(
      'with nothing chosen, Home on the first item chooses it, as on Web',
      variant: desktop,
      (tester) async {
        const home = {'Home': LogicalKeyboardKey.home};

        expect(
          await _pressFrom(
            tester,
            _toggleGroupWith(chosen: null),
            'One',
            home,
            frameworkArrows: false,
            reportHandled: true,
            oneTabStop: true,
          ),
          {'Home': 'One; chose One; $_kHandled'},
        );
      },
    );

    // On Web a press gives the item focus, so there the arrows always start
    // from the chosen item.
    testWidgets(
      'a press chooses without moving focus, and the arrows start from the '
      'item that holds focus',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        await _pump(tester, _toggleGroup, log, frameworkArrows: false);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'One');

        await tester.tap(find.text('Three').last);
        await tester.pump();
        await tester.pump(_kSettle);
        expect(_outcome(log), 'One; chose Three');

        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_outcome(log), 'Two; chose Three, chose Two');
      },
    );

    // The Web arrows take Right for the next item in either direction.
    testWidgets(
      'Left and Right follow the reading direction, Up and Down do not',
      variant: desktop,
      (tester) async {
        expect(
          await _pressFrom(
            tester,
            _toggleGroupWith(direction: TextDirection.rtl),
            'One',
            _kArrows,
            frameworkArrows: false,
            oneTabStop: true,
          ),
          {
            'Right': 'Three; chose Three',
            'Left': 'Two; chose Two',
            'Down': 'Two; chose Two',
            'Up': 'Three; chose Three',
          },
        );
      },
    );

    // On Web an arrow pressed on the trailing widget moves focus and the
    // choice from the chosen item. Here the group leaves the key alone.
    testWidgets(
      'the trailing widget is a stop of its own, and the keys of the group '
      'do nothing on it',
      variant: desktop,
      (tester) async {
        final withTrailing = _toggleGroupWith(
          chosen: 'Two',
          trailing: Clickable(onPressed: () {}, child: const Text('trailing')),
        );
        expect(await _tabStops(tester, withTrailing), ['Two', 'trailing']);
        expect(
          await _pressFrom(
            tester,
            withTrailing,
            'trailing',
            {..._kArrows, ..._kHomeEnd},
            frameworkArrows: false,
            reportHandled: true,
          ),
          _unmoved('trailing', {..._kArrows, ..._kHomeEnd}),
        );
      },
    );

    testWidgets(
      'an arrow in a chord is left to the application',
      variant: desktop,
      (
        tester,
      ) async {
        final log = <String>[];
        await _pump(tester, _toggleGroup, log, frameworkArrows: false);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_focused(), 'One');

        for (final modifier in [
          LogicalKeyboardKey.shiftLeft,
          LogicalKeyboardKey.altLeft,
          LogicalKeyboardKey.controlLeft,
          LogicalKeyboardKey.metaLeft,
        ]) {
          final _ = await tester.sendKeyDownEvent(modifier);
          final handled = await _press(tester, LogicalKeyboardKey.arrowRight);
          final _ = await tester.sendKeyUpEvent(modifier);
          await tester.pump();

          expect(handled, isFalse, reason: modifier.debugName);
          expect(_outcome(log), 'One', reason: modifier.debugName);
        }
      },
    );
  });

  // Web: the menu is one tab stop. Up and Down move between rows and wrap at
  // the ends; Home and End go to the first and the last row; a typed letter
  // goes to the next row that starts with it.
  group('Menu', () {
    const upDown = {
      'Down': LogicalKeyboardKey.arrowDown,
      'Up': LogicalKeyboardKey.arrowUp,
    };
    const leftRight = {
      'Right': LogicalKeyboardKey.arrowRight,
      'Left': LogicalKeyboardKey.arrowLeft,
    };

    testWidgets(
      'Tab stops on one row: the first, then the row that last held focus, '
      'as on Web',
      variant: desktop,
      (tester) async {
        expect(await _tabStops(tester, _menu), ['One']);

        final log = <String>[];
        await _pump(tester, _menu, log);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
        expect(_outcome(log), 'Two');
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), _kAfter);
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'Two');
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), _kBefore);
      },
    );

    for (final frameworkArrows in [true, false]) {
      final app = frameworkArrows
          ? "with the framework's arrow shortcuts"
          : 'without them';

      testWidgets(
        'Up and Down move focus between the rows and wrap, as on Web, $app',
        variant: desktop,
        (tester) async {
          Future<Map<String, String>> from(String label) => _pressFrom(
            tester,
            _menu,
            label,
            upDown,
            frameworkArrows: frameworkArrows,
            reportHandled: true,
            oneTabStop: true,
          );

          expect(await from('One'), {
            'Down': 'Two; $_kHandled',
            'Up': 'Three; $_kHandled',
          });
          expect(await from('Two'), {
            'Down': 'Three; $_kHandled',
            'Up': 'One; $_kHandled',
          });
          expect(await from('Three'), {
            'Down': 'One; $_kHandled',
            'Up': 'Two; $_kHandled',
          });
        },
      );

      testWidgets(
        'Home and End go to the first and the last row, as on Web, $app',
        variant: desktop,
        (tester) async {
          expect(
            await _pressFrom(
              tester,
              _menu,
              'Two',
              _kHomeEnd,
              frameworkArrows: frameworkArrows,
              reportHandled: true,
              oneTabStop: true,
            ),
            {'Home': 'One; $_kHandled', 'End': 'Three; $_kHandled'},
          );
        },
      );
    }

    testWidgets(
      'Left and Right are not the keys of a vertical menu, as on Web',
      variant: desktop,
      (tester) async {
        expect(
          await _pressFrom(
            tester,
            _menu,
            'Two',
            leftRight,
            frameworkArrows: false,
            reportHandled: true,
            oneTabStop: true,
          ),
          _unmoved('Two', leftRight),
        );
      },
    );

    testWidgets(
      'a horizontal menu walks with Left and Right, as on Web, and follows '
      'the reading direction',
      variant: desktop,
      (tester) async {
        Future<Map<String, String>> from(
          String label, {
          TextDirection direction = TextDirection.ltr,
        }) => _pressFrom(
          tester,
          _menuWith(vertical: false, direction: direction),
          label,
          _kArrows,
          frameworkArrows: false,
          reportHandled: true,
          oneTabStop: true,
        );

        expect(await from('One'), {
          'Right': 'Two; $_kHandled',
          'Left': 'Three; $_kHandled',
          'Down': 'One',
          'Up': 'One',
        });
        // The Web arrows take Right for the next row in either direction.
        expect(await from('One', direction: TextDirection.rtl), {
          'Right': 'Three; $_kHandled',
          'Left': 'Two; $_kHandled',
          'Down': 'One',
          'Up': 'One',
        });
      },
    );

    testWidgets(
      'a typed letter goes to the next row whose label starts with it, as '
      'on Web',
      variant: desktop,
      (tester) async {
        Future<String> typed(String from, String letters) async {
          final log = <String>[];
          await _pump(tester, _menu, log);
          final _ = await _press(tester, LogicalKeyboardKey.tab);
          final _ = await _press(tester, LogicalKeyboardKey.tab);
          await _focusItem(tester, from);
          var handled = true;
          for (final letter in letters.split('')) {
            handled = await tester.sendKeyEvent(
              LogicalKeyboardKey(letter.toLowerCase().codeUnitAt(0)),
              character: letter,
            );
            await tester.pump();
          }

          return _outcome(log, handled: handled);
        }

        expect(await typed('One', 't'), 'Two; $_kHandled');
        // The same letter again goes on to the next row with it, and
        // round to the first.
        expect(await typed('One', 'tt'), 'Three; $_kHandled');
        expect(await typed('One', 'ttt'), 'Two; $_kHandled');
        expect(await typed('Two', 't'), 'Three; $_kHandled');
        // Letters that follow each other at once are one run.
        expect(await typed('One', 'th'), 'Three; $_kHandled');
        // The case of the letter does not matter.
        expect(await typed('Three', 'O'), 'One; $_kHandled');
        // A letter no row starts with is nobody's key.
        expect(await typed('Two', 'x'), 'Two');
      },
    );

    testWidgets('a pause starts a new run of letters', variant: desktop, (
      tester,
    ) async {
      final log = <String>[];
      await _pump(tester, _menu, log);
      final _ = await _press(tester, LogicalKeyboardKey.tab);
      final _ = await _press(tester, LogicalKeyboardKey.tab);
      expect(_focused(), 'One');

      final _ = await tester.sendKeyEvent(
        LogicalKeyboardKey.keyT,
        character: 't',
      );
      await tester.pump(const Duration(seconds: 2));
      expect(_focused(), 'Two');
      // Within the run this would be "to", which no row starts with.
      final _ = await tester.sendKeyEvent(
        LogicalKeyboardKey.keyO,
        character: 'o',
      );
      await tester.pump();
      expect(_focused(), 'One');
    });

    testWidgets(
      'Enter and Space activate the row that holds focus, and Space starts '
      'no run of letters',
      variant: desktop,
      (tester) async {
        expect(
          await _pressFrom(
            tester,
            _menu,
            'Two',
            {
              'Enter': LogicalKeyboardKey.enter,
              'Space': LogicalKeyboardKey.space,
            },
            reportHandled: true,
            oneTabStop: true,
          ),
          {
            'Enter': 'Two; pressed Two; $_kHandled',
            'Space': 'Two; pressed Two; $_kHandled',
          },
        );
      },
    );

    testWidgets(
      'a letter typed right after Space is searched alone',
      variant: desktop,
      (tester) async {
        // A row takes Space itself, enabled or not, so the key is no
        // letter of a run. That a space starts no run where an item leaves
        // the key alone is pinned in `roving_focus_test.dart`.
        for (final (build, pressed) in [
          (_menu, 'Two; pressed One'),
          (_menuWith(disabled: {'One'}), 'Two'),
        ]) {
          final log = <String>[];
          await _pump(tester, build, log);
          final _ = await _press(tester, LogicalKeyboardKey.tab);
          final _ = await _press(tester, LogicalKeyboardKey.tab);
          expect(_focused(), 'One');

          // No pause between the two keys.
          final _ = await tester.sendKeyEvent(
            LogicalKeyboardKey.space,
            character: ' ',
          );
          final _ = await tester.sendKeyEvent(
            LogicalKeyboardKey.keyT,
            character: 't',
          );
          await tester.pump();
          await tester.pump(_kSettle);

          expect(_outcome(log), pressed);
        }
      },
    );

    testWidgets(
      'a disabled row keeps its place in the rotation and does nothing, as '
      'on Web',
      variant: desktop,
      (tester) async {
        final middleDisabled = _menuWith(disabled: {'Two'});
        expect(
          await _pressFrom(
            tester,
            middleDisabled,
            'One',
            upDown,
            frameworkArrows: false,
            oneTabStop: true,
          ),
          {'Down': 'Two', 'Up': 'Three'},
        );
        expect(
          await _pressFrom(tester, middleDisabled, 'Two', {
            'Enter': LogicalKeyboardKey.enter,
            'Space': LogicalKeyboardKey.space,
          }, oneTabStop: true),
          {'Enter': 'Two', 'Space': 'Two'},
        );
        expect(await _tabStops(tester, _menuWith(disabled: {'One'})), ['One']);
        // Home, End and a letter reach a disabled row as the arrows do.
        final ends = _menuWith(disabled: {'One', 'Three'});
        expect(
          await _pressFrom(
            tester,
            ends,
            'Two',
            _kHomeEnd,
            frameworkArrows: false,
            oneTabStop: true,
          ),
          {'Home': 'One', 'End': 'Three'},
        );
        final log = <String>[];
        await _pump(tester, ends, log);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        await _focusItem(tester, 'Two');
        final _ = await tester.sendKeyEvent(
          LogicalKeyboardKey.keyT,
          character: 't',
        );
        await tester.pump();
        await tester.pump(_kSettle);
        expect(_focused(), 'Three');
      },
    );

    testWidgets(
      'a heading and a divider are no rows: the keys pass over them, as on '
      'Web',
      variant: desktop,
      (tester) async {
        final withStructure = _menuWith(structure: true);
        expect(await _tabStops(tester, withStructure), ['One']);
        expect(
          await _pressFrom(
            tester,
            withStructure,
            'One',
            {...upDown, ..._kHomeEnd},
            frameworkArrows: false,
            oneTabStop: true,
          ),
          {'Down': 'Two', 'Up': 'Three', 'Home': 'One', 'End': 'Three'},
        );
        expect(
          await _pressFrom(
            tester,
            withStructure,
            'Three',
            {'H': LogicalKeyboardKey.keyH},
            frameworkArrows: false,
            reportHandled: true,
            oneTabStop: true,
          ),
          _unmoved('Three', {'H': LogicalKeyboardKey.keyH}),
        );
        // A letter still finds the rows among them.
        final log = <String>[];
        await _pump(tester, withStructure, log);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await tester.sendKeyEvent(
          LogicalKeyboardKey.keyT,
          character: 't',
        );
        await tester.pump();
        await tester.pump(_kSettle);
        expect(_focused(), 'Two');
      },
    );

    testWidgets(
      'a press on a row does not move the stop, as on Web',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        await _pump(tester, _menu, log);
        await tester.tap(find.text('Two'));
        await tester.pump();
        await tester.pump(_kSettle);
        expect(_outcome(log), '$_kNothing; pressed Two');

        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_focused(), 'One');
      },
    );

    testWidgets(
      'a list under a row is a stop of its own, and the keys of each list '
      'stay in it, as on Web',
      variant: desktop,
      (tester) async {
        expect(await _tabStops(tester, _menuWithSubmenu), ['One', 'Inner a']);

        Future<Map<String, String>> from(
          String label,
          Map<String, LogicalKeyboardKey> keys,
        ) => _pressFrom(
          tester,
          _menuWithSubmenu,
          label,
          keys,
          frameworkArrows: false,
          reportHandled: true,
          oneTabStop: true,
        );

        // The outer list passes over the rows of the inner one.
        expect(await from('Two', upDown), {
          'Down': 'Three; $_kHandled',
          'Up': 'One; $_kHandled',
        });
        expect(await from('Inner a', {...upDown, ..._kHomeEnd}), {
          'Down': 'Inner b; $_kHandled',
          'Up': 'Inner b; $_kHandled',
          // The key is the list's even where it has nowhere to go.
          'Home': 'Inner a; $_kHandled',
          'End': 'Inner b; $_kHandled',
        });
        // A letter that names a row of the outer list only is not a key of
        // the inner one, and the outer list leaves it alone.
        const letterT = {'T': LogicalKeyboardKey.keyT};
        expect(await from('Inner a', letterT), _unmoved('Inner a', letterT));
      },
    );

    for (final (host, build, open) in [
      ('DropdownMenu', _dropdownMenu, LogicalKeyboardKey.enter),
      ('ContextMenu', _contextMenu, LogicalKeyboardKey.contextMenu),
    ]) {
      testWidgets(
        'the panel of a $host is one stop, and the keys walk its rows',
        variant: desktop,
        (tester) async {
          final log = <String>[];
          await _pump(tester, build, log, frameworkArrows: false);
          final _ = await _press(tester, LogicalKeyboardKey.tab);
          final _ = await _press(tester, LogicalKeyboardKey.tab);
          expect(_focused(), 'Open');
          final _ = await _press(tester, open);
          // The panel takes focus as it opens, and no row does.
          expect(_focused(), _kNothing);
          expect(find.text('Two'), findsOneWidget);

          final _ = await _press(tester, LogicalKeyboardKey.tab);
          expect(_focused(), 'One');
          final walked = <String>[];
          for (final key in [
            LogicalKeyboardKey.arrowDown,
            LogicalKeyboardKey.arrowDown,
            LogicalKeyboardKey.arrowDown,
            LogicalKeyboardKey.arrowUp,
            LogicalKeyboardKey.home,
            LogicalKeyboardKey.end,
          ]) {
            final _ = await _press(tester, key);
            walked.add(_focused());
          }
          expect(walked, ['Two', 'Three', 'One', 'Three', 'One', 'Three']);
          // Tab stays in the open panel, and the panel has one stop. The
          // key is the panel's all the same: left unhandled, it would go on
          // to the platform.
          expect(await _press(tester, LogicalKeyboardKey.tab), isTrue);
          expect(_focused(), 'Three');
          expect(await _pressShifted(tester, LogicalKeyboardKey.tab), isTrue);
          expect(_focused(), 'Three');

          final _ = await _press(tester, LogicalKeyboardKey.enter);
          expect(log, ['pressed Three']);
          expect(find.text('Two'), findsNothing);
        },
      );
    }

    testWidgets(
      'a row that becomes a heading does not pass focus to the row after '
      'it',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        var loading = false;
        await _pump(
          tester,
          (log) => StatefulBuilder(
            builder: (context, setState) => Menu(
              items: [
                CoreMenuItem<Widget>.action(
                  'One',
                  onPressed: () => log.add('pressed One'),
                ),
                if (loading)
                  const CoreMenuItem<Widget>.label('Loading')
                else
                  CoreMenuItem<Widget>.action(
                    'Two',
                    onPressed: () {
                      log.add('pressed Two');
                      setState(() => loading = true);
                    },
                  ),
                CoreMenuItem<Widget>.action(
                  'Three',
                  onPressed: () => log.add('pressed Three'),
                ),
              ],
            ),
          ),
          log,
        );
        // Focus goes to the row directly, with no other row before it. When
        // a focused widget goes away, the framework gives focus back to
        // what held it before, which here is the control before the menu.
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        await _focusItem(tester, 'Two');
        expect(_outcome(log), 'Two');

        final _ = await _press(tester, LogicalKeyboardKey.enter);
        expect(find.text('Loading'), findsOneWidget);
        // The row is gone, and the row after it did not inherit the focus:
        // a second Enter presses nothing.
        expect(_focused(), _kBefore);
        final _ = await _press(tester, LogicalKeyboardKey.enter);
        expect(log, ['pressed Two']);
      },
    );

    testWidgets(
      'a heading that becomes a row leaves focus on the row it was on',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        late StateSetter rebuild;
        var heading = true;
        await _pump(
          tester,
          (log) => StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;

              return Menu(
                items: [
                  if (heading)
                    const CoreMenuItem<Widget>.label('Zero')
                  else
                    CoreMenuItem<Widget>.action('Zero', onPressed: () {}),
                  for (final label in _kLabels)
                    CoreMenuItem<Widget>.action(label, onPressed: () {}),
                ],
              );
            },
          ),
          log,
        );
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_focused(), 'One');

        rebuild(() => heading = false);
        await tester.pump();
        await tester.pump(_kSettle);

        expect(_focused(), 'One');
        final _ = await _press(tester, LogicalKeyboardKey.arrowUp);
        expect(_focused(), 'Zero');
      },
    );

    testWidgets(
      'a row placed in a slot of a menu row keeps a focus node of its own',
      variant: desktop,
      (tester) async {
        expect(
          await _tabStops(
            tester,
            (log) => Menu(
              items: [
                CoreMenuItem<Widget>.action(
                  'One',
                  onPressed: () {},
                  trailing: SizedBox(
                    width: 120,
                    child: MenuItem(
                      label: const Text('Inner'),
                      onPressed: () {},
                    ),
                  ),
                ),
                CoreMenuItem<Widget>.action('Two', onPressed: () {}),
              ],
            ),
          ),
          ['One', 'Inner'],
        );
      },
    );

    // A chip takes the node of a group of chips the same way a row takes
    // the node of its menu.
    testWidgets(
      'a chip placed in a slot of a menu row keeps a focus node of its own',
      variant: desktop,
      (tester) async {
        expect(
          await _tabStops(
            tester,
            (log) => Menu(
              items: [
                CoreMenuItem<Widget>.action(
                  'One',
                  onPressed: () {},
                  trailing: Chip(label: 'Inner', onTap: () {}),
                ),
                CoreMenuItem<Widget>.action('Two', onPressed: () {}),
              ],
            ),
          ),
          ['One', 'Inner'],
        );
      },
    );

    // A menubar sends focus to an end of the menu it opens.
    testWidgets(
      'focus sent to an end of a menu goes to its own rows, and not to a '
      'list under one of them',
      variant: desktop,
      (tester) async {
        final controller = RovingFocusController();
        final log = <String>[];
        await _pump(
          tester,
          (log) => RovingFocusControllerScope(
            controller: controller,
            child: _menuWithSubmenu(log),
          ),
          log,
        );

        controller.focusEnd(last: true);
        await tester.pump();
        expect(_focused(), 'Three');
        controller.focusEnd(last: false);
        await tester.pump();
        expect(_focused(), 'One');
      },
    );

    testWidgets(
      'focus sent to the last row of a menu that ends in a divider goes to '
      'the last row',
      variant: desktop,
      (tester) async {
        final controller = RovingFocusController();
        final log = <String>[];
        await _pump(
          tester,
          (log) => RovingFocusControllerScope(
            controller: controller,
            child: Menu(
              items: [
                const CoreMenuItem<Widget>.label('Heading'),
                for (final label in _kLabels)
                  CoreMenuItem<Widget>.action(label, onPressed: () {}),
                const CoreMenuItem<Widget>.divider(),
              ],
            ),
          ),
          log,
        );

        controller.focusEnd(last: true);
        await tester.pump();
        expect(_focused(), 'Three');
        controller.focusEnd(last: false);
        await tester.pump();
        expect(_focused(), 'One');
      },
    );

    testWidgets(
      'a key in a chord is left to the application',
      variant: desktop,
      (
        tester,
      ) async {
        final log = <String>[];
        await _pump(tester, _menu, log, frameworkArrows: false);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_focused(), 'One');

        for (final modifier in [
          LogicalKeyboardKey.shiftLeft,
          LogicalKeyboardKey.altLeft,
          LogicalKeyboardKey.controlLeft,
          LogicalKeyboardKey.metaLeft,
        ]) {
          final _ = await tester.sendKeyDownEvent(modifier);
          final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
          final _ = await tester.sendKeyUpEvent(modifier);
          await tester.pump();

          // Whether the key is handled is the application's affair: Ctrl
          // or Meta with an arrow scrolls, and a menu has rows to scroll.
          expect(_outcome(log), 'One', reason: modifier.debugName);
        }
        // A letter with Ctrl, Alt or Meta is a shortcut of the application.
        for (final modifier in [
          LogicalKeyboardKey.altLeft,
          LogicalKeyboardKey.controlLeft,
          LogicalKeyboardKey.metaLeft,
        ]) {
          final _ = await tester.sendKeyDownEvent(modifier);
          final handled = await tester.sendKeyEvent(
            LogicalKeyboardKey.keyT,
            character: 't',
          );
          final _ = await tester.sendKeyUpEvent(modifier);
          await tester.pump();

          expect(handled, isFalse, reason: modifier.debugName);
          expect(_outcome(log), 'One', reason: modifier.debugName);
        }
        // Shift only picks the case of a letter.
        final _ = await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        final _ = await tester.sendKeyEvent(
          LogicalKeyboardKey.keyT,
          character: 'T',
        );
        final _ = await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pump();
        expect(_outcome(log), 'Two');
      },
    );
  });

  // Web: the bar is one tab stop. Left and Right move between triggers and
  // wrap at the ends; Home and End go to the first and the last trigger;
  // Down opens the focused menu on its first row and Up on its last, and
  // inside the open menu Up and Down move between its rows, Left and Right
  // open the menu next to it, and Tab and Escape close it.
  group('Menubar', () {
    const leftRight = {
      'Right': LogicalKeyboardKey.arrowRight,
      'Left': LogicalKeyboardKey.arrowLeft,
    };
    const downUp = {
      'Down': LogicalKeyboardKey.arrowDown,
      'Up': LogicalKeyboardKey.arrowUp,
    };

    /// Brings focus to the first trigger of a freshly built bar.
    Future<List<String>> enter(
      WidgetTester tester, {
      _GroupBuilder build = _menubar,
      bool frameworkArrows = false,
    }) async {
      final log = <String>[];
      await _pump(tester, build, log, frameworkArrows: frameworkArrows);
      final _ = await _press(tester, LogicalKeyboardKey.tab);
      final _ = await _press(tester, LogicalKeyboardKey.tab);
      expect(_outcome(log), 'One');

      return log;
    }

    /// Presses [key] and returns the outcome of that press alone.
    Future<String> after(
      WidgetTester tester,
      List<String> log,
      LogicalKeyboardKey key,
    ) async {
      log.clear();
      final handled = await _press(tester, key);

      return _outcome(log, handled: handled);
    }

    testWidgets(
      'Tab stops on one trigger: the first, then the trigger the keys last '
      'went to, as on Web',
      variant: desktop,
      (tester) async {
        expect(await _tabStops(tester, _menubar), ['One']);

        final log = await enter(tester);
        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_outcome(log), 'Two');
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), _kAfter);
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'Two');
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), _kBefore);
      },
    );

    for (final frameworkArrows in [true, false]) {
      final app = frameworkArrows
          ? "with the framework's arrow shortcuts"
          : 'without them';

      testWidgets(
        'Left and Right move focus between the triggers and wrap, as on '
        'Web, $app',
        variant: desktop,
        (tester) async {
          Future<Map<String, String>> from(String label) => _pressFrom(
            tester,
            _menubar,
            label,
            leftRight,
            frameworkArrows: frameworkArrows,
            reportHandled: true,
            oneTabStop: true,
          );

          expect(await from('One'), {
            'Right': 'Two; $_kHandled',
            'Left': 'Three; $_kHandled',
          });
          expect(await from('Three'), {
            'Right': 'One; $_kHandled',
            'Left': 'Two; $_kHandled',
          });
        },
      );

      testWidgets(
        'Home and End go to the first and the last trigger, as on Web, $app',
        variant: desktop,
        (tester) async {
          expect(
            await _pressFrom(
              tester,
              _menubar,
              'Two',
              _kHomeEnd,
              frameworkArrows: frameworkArrows,
              reportHandled: true,
              oneTabStop: true,
            ),
            {'Home': 'One; $_kHandled', 'End': 'Three; $_kHandled'},
          );
        },
      );

      testWidgets(
        'Down opens the menu of the trigger on its first row and Up on its '
        'last, as on Web, $app',
        variant: desktop,
        (tester) async {
          expect(
            await _pressFrom(
              tester,
              _menubar,
              'Two',
              downUp,
              frameworkArrows: frameworkArrows,
              reportHandled: true,
              oneTabStop: true,
            ),
            {
              'Down': 'Two first; opened Two; $_kHandled',
              'Up': 'Two last; opened Two; $_kHandled',
            },
          );
        },
      );

      testWidgets(
        'with the menu open, Down and Up move into it, as on Web, $app',
        variant: desktop,
        (tester) async {
          expect(
            await _pressFrom(
              tester,
              _menubar,
              'One',
              downUp,
              frameworkArrows: frameworkArrows,
              reportHandled: true,
              then: LogicalKeyboardKey.enter,
            ),
            {'Down': 'One first; $_kHandled', 'Up': 'One last; $_kHandled'},
          );
        },
      );
    }

    testWidgets(
      'Enter on a trigger opens its menu and keeps focus, as on Web',
      variant: desktop,
      (tester) async {
        final log = await enter(tester);
        expect(find.text('One first'), findsNothing);

        expect(
          await after(tester, log, LogicalKeyboardKey.enter),
          'One; opened One; $_kHandled',
        );
        expect(find.text('One first'), findsOneWidget);
      },
    );

    testWidgets(
      'with a menu open, the open menu follows the trigger the keys go to, '
      'as on Web',
      variant: desktop,
      (tester) async {
        expect(
          await _pressFrom(
            tester,
            _menubar,
            'One',
            {...leftRight, ..._kHomeEnd},
            frameworkArrows: false,
            then: LogicalKeyboardKey.enter,
          ),
          {
            'Right': 'Two; opened Two',
            'Left': 'Three; opened Three',
            'Home': 'One',
            'End': 'Three; opened Three',
          },
        );
      },
    );

    testWidgets(
      'the rows of an open menu walk with the keys of a menu',
      variant: desktop,
      (tester) async {
        final log = await enter(tester);
        final walked = <String>[];
        for (final key in [
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.end,
          LogicalKeyboardKey.home,
          LogicalKeyboardKey.arrowUp,
        ]) {
          final _ = await _press(tester, key);
          walked.add(_focused());
        }

        expect(walked, [
          'One first',
          'One last',
          'One first',
          'One last',
          'One first',
          'One last',
        ]);
        expect(log, ['opened One']);
      },
    );

    testWidgets(
      'in an open menu, Left and Right open the menu next to it on its '
      'first row, as on Web',
      variant: desktop,
      (tester) async {
        final log = await enter(tester);
        final _ = await _press(tester, LogicalKeyboardKey.arrowUp);
        expect(_outcome(log), 'One last; opened One');

        expect(
          await after(tester, log, LogicalKeyboardKey.arrowRight),
          'Two first; opened Two; $_kHandled',
        );
        expect(
          await after(tester, log, LogicalKeyboardKey.arrowLeft),
          'One first; opened One; $_kHandled',
        );
        expect(
          await after(tester, log, LogicalKeyboardKey.arrowLeft),
          'Three first; opened Three; $_kHandled',
        );
        // Escape gives focus to the trigger of the menu it closes, and the
        // stop of the bar is there.
        expect(
          await after(tester, log, LogicalKeyboardKey.escape),
          'Three; closed; $_kHandled',
        );
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_focused(), 'Three');
      },
    );

    for (final (name, shifted, key) in [
      ('Escape', false, LogicalKeyboardKey.escape),
      ('Tab', false, LogicalKeyboardKey.tab),
      ('Shift+Tab', true, LogicalKeyboardKey.tab),
    ]) {
      testWidgets(
        '$name in an open menu closes it and gives focus back to its '
        'trigger, as on Web',
        variant: desktop,
        (tester) async {
          final log = await enter(tester);
          final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
          final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
          expect(_outcome(log), 'Two first; opened Two');

          log.clear();
          final handled = shifted
              ? await _pressShifted(tester, key)
              : await _press(tester, key);

          expect(_outcome(log, handled: handled), 'Two; closed; $_kHandled');
          expect(find.text('Two first'), findsNothing);
        },
      );
    }

    testWidgets(
      'Escape on a trigger closes its open menu, and is left alone with the '
      'menu closed',
      variant: desktop,
      (tester) async {
        final log = await enter(tester);
        final _ = await _press(tester, LogicalKeyboardKey.enter);
        expect(_outcome(log), 'One; opened One');

        expect(
          await after(tester, log, LogicalKeyboardKey.escape),
          'One; closed; $_kHandled',
        );
        expect(await after(tester, log, LogicalKeyboardKey.escape), 'One');
      },
    );

    testWidgets(
      'choosing a row with Enter closes the menu first, and focus is back '
      'on the trigger',
      variant: desktop,
      (tester) async {
        final log = await enter(tester);
        final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
        expect(_outcome(log), 'One first; opened One');

        log.clear();
        final _ = await _press(tester, LogicalKeyboardKey.enter);

        expect(_outcome(log), 'One; closed, chose One first');
        expect(find.text('One first'), findsNothing);
      },
    );

    testWidgets(
      'a press on a trigger opens its menu without moving the stop, as on '
      'Web',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        await _pump(tester, _menubar, log);
        await tester.tap(find.text('Two'));
        await tester.pump();
        await tester.pump(_kSettle);
        expect(_outcome(log), '$_kNothing; opened Two');
        // Focus is neither on the bar nor in the menu, so Escape does not
        // reach the bar.
        expect(await after(tester, log, LogicalKeyboardKey.escape), _kNothing);
        expect(find.text('Two first'), findsOneWidget);

        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_focused(), 'One');
        // Down on another trigger than the one whose menu is open opens
        // the menu of the trigger that holds focus.
        expect(
          await after(tester, log, LogicalKeyboardKey.arrowDown),
          'One first; opened One; $_kHandled',
        );
      },
    );

    testWidgets(
      'Tab on a trigger leaves the bar, and its open menu stays open, as on '
      'Web',
      variant: desktop,
      (tester) async {
        final log = await enter(tester);
        final _ = await _press(tester, LogicalKeyboardKey.enter);
        expect(_outcome(log), 'One; opened One');

        expect(
          await after(tester, log, LogicalKeyboardKey.tab),
          contains(_kAfter),
        );
        expect(log, isEmpty);
        expect(find.text('One first'), findsOneWidget);
      },
    );

    testWidgets(
      'a menu that opens for another reason than the key that asked takes '
      'no focus',
      variant: desktop,
      (tester) async {
        // The parent holds the open menu and does not follow the bar.
        final log = <String>[];
        late StateSetter rebuild;
        var open = 1;
        await _pump(
          tester,
          (log) => StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;

              return Menubar(
                activeIndex: open,
                menus: [
                  for (final label in _kLabels)
                    CoreMenubarMenu(
                      label: label,
                      entries: [CoreMenubarEntry.action(label: '$label first')],
                    ),
                ],
                onActiveIndexChanged: (index) => log.add('asked $index'),
              );
            },
          ),
          log,
          frameworkArrows: false,
        );
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_focused(), 'One');
        expect(find.text('Two first'), findsOneWidget);

        // Down asks for the menu of One. The parent keeps Two open.
        final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
        expect(_outcome(log), 'One; asked 0');

        // Later the parent opens Three, for a reason of its own.
        rebuild(() => open = 2);
        await tester.pump();
        await tester.pump(_kSettle);
        await tester.pump(_kSettle);

        expect(find.text('Three first'), findsOneWidget);
        expect(_focused(), 'One');
      },
    );

    testWidgets(
      'Up on a trigger of a menu longer than the view brings its last row '
      'into view',
      variant: desktop,
      (tester) async {
        final log = await enter(
          tester,
          build: _menubarWith(
            entries: (label) => [
              for (var row = 0; row < 40; row += 1)
                CoreMenubarEntry.action(label: '$label row $row'),
            ],
          ),
        );
        final _ = await _press(tester, LogicalKeyboardKey.arrowUp);
        await tester.pump(_kSettle);
        expect(_outcome(log), 'One row 39; opened One');

        final view = tester.view.physicalSize / tester.view.devicePixelRatio;
        final row = tester.getRect(find.text('One row 39'));
        expect(row.top, greaterThanOrEqualTo(0));
        expect(row.bottom, lessThanOrEqualTo(view.height));
      },
    );

    testWidgets(
      'two keys one frame apart both count',
      variant: desktop,
      (tester) async {
        final log = await enter(tester);
        final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
        expect(_outcome(log), 'One first; opened One');

        Future<void> both(
          LogicalKeyboardKey first,
          LogicalKeyboardKey second, {
          bool aFrameApart = true,
        }) async {
          final _ = await tester.sendKeyEvent(first);
          if (aFrameApart) await tester.pump();
          final _ = await tester.sendKeyEvent(second);
          await tester.pump();
          await tester.pump(_kSettle);
          await tester.pump(_kSettle);
        }

        // After the first Right, focus is on the trigger of Two while its
        // menu opens. The second Right is a key of the bar there: focus and
        // the open menu go on to Three together, and no row of Two takes
        // focus from under them.
        await both(
          LogicalKeyboardKey.arrowRight,
          LogicalKeyboardKey.arrowRight,
        );
        expect(_focused(), 'Three');
        expect(find.text('Three first'), findsOneWidget);
        expect(find.text('Two first'), findsNothing);

        // A key that comes before the rows of the menu exist is kept for
        // them.
        final _ = await _press(tester, LogicalKeyboardKey.escape);
        expect(_focused(), 'Three');
        await both(LogicalKeyboardKey.enter, LogicalKeyboardKey.arrowDown);
        expect(_focused(), 'Three first');

        // Escape and Down in one frame: the menu is open, and Down counts.
        await both(
          LogicalKeyboardKey.escape,
          LogicalKeyboardKey.arrowDown,
          aFrameApart: false,
        );
        expect(_focused(), 'Three first');
        expect(find.text('Three last'), findsOneWidget);
      },
    );

    testWidgets(
      'a key that asked for a menu is forgotten when the menu closes',
      variant: desktop,
      (tester) async {
        final log = await enter(tester);

        // Down and Escape in one frame: the menu never shows.
        final _ = await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        final _ = await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump(_kSettle);
        expect(_focused(), 'One');
        expect(find.text('One first'), findsNothing);

        // A press opens the menu later. Focus stays where it is.
        log.clear();
        await tester.tap(find.text('One').last);
        await tester.pump();
        await tester.pump(_kSettle);
        expect(_outcome(log), 'One; opened One');
        expect(find.text('One first'), findsOneWidget);
      },
    );

    // Web gives focus to the trigger before it opens the menu, too.
    testWidgets(
      'Left and Right in an open menu stop on the trigger of a menu that '
      'has no row, as on Web',
      variant: desktop,
      (tester) async {
        final log = await enter(
          tester,
          build: _menubarWith(
            entries: (label) =>
                label == 'Two' ? const [CoreMenubarEntry.divider()] : null,
          ),
        );
        final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
        expect(_outcome(log), 'One first; opened One');

        expect(
          await after(tester, log, LogicalKeyboardKey.arrowRight),
          'Two; opened Two; $_kHandled',
        );
        // Down has no row to go to, and focus stays on the trigger.
        expect(
          await after(tester, log, LogicalKeyboardKey.arrowDown),
          'Two; $_kHandled',
        );
      },
    );

    testWidgets(
      'after Left and Right in open menus, choosing a row gives focus back '
      'to the trigger of its menu',
      variant: desktop,
      (tester) async {
        final log = await enter(tester);
        final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_focused(), 'Three first');

        log.clear();
        final _ = await _press(tester, LogicalKeyboardKey.enter);
        expect(_outcome(log), 'Three; closed, chose Three first');

        // The stop of the bar is that trigger.
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_focused(), 'Three');
      },
    );

    testWidgets(
      'Shift with Escape closes too, on a trigger and in the menu',
      variant: desktop,
      (tester) async {
        final log = await enter(tester);

        Future<String> shiftEscape() async {
          log.clear();
          final handled = await _pressShifted(
            tester,
            LogicalKeyboardKey.escape,
          );

          return _outcome(log, handled: handled);
        }

        final _ = await _press(tester, LogicalKeyboardKey.enter);
        expect(await shiftEscape(), 'One; closed; $_kHandled');
        final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
        expect(_focused(), 'One first');
        expect(await shiftEscape(), 'One; closed; $_kHandled');
      },
    );

    testWidgets(
      'Escape with focus on another trigger closes the open menu and gives '
      'focus to its trigger, as on Web',
      variant: desktop,
      (tester) async {
        final log = await enter(tester);
        await tester.tap(find.text('Two').last);
        await tester.pump();
        await tester.pump(_kSettle);
        expect(_outcome(log), 'One; opened Two');

        expect(
          await after(tester, log, LogicalKeyboardKey.escape),
          'Two; closed; $_kHandled',
        );
      },
    );

    testWidgets(
      'a menu the parent opens long after the key takes no focus that has '
      'left the bar',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        late StateSetter rebuild;
        int? open;
        var menus = _kLabels;
        await _pump(
          tester,
          (log) => StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;

              return Menubar(
                // The parent decides, and here it does not follow the bar.
                activeIndex: open ?? -1,
                menus: [
                  for (final label in menus)
                    CoreMenubarMenu(
                      label: label,
                      entries: [CoreMenubarEntry.action(label: '$label first')],
                    ),
                ],
                onActiveIndexChanged: (index) => log.add('asked $index'),
              );
            },
          ),
          log,
          frameworkArrows: false,
        );
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
        expect(_outcome(log), 'One; asked 0');

        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_focused(), _kAfter);
        rebuild(() => open = 0);
        await tester.pump();
        await tester.pump(_kSettle);
        await tester.pump(_kSettle);
        expect(find.text('One first'), findsOneWidget);
        expect(_focused(), _kAfter);

        // While focus is still on the trigger, the menu that opens late
        // takes it.
        rebuild(() => open = null);
        await tester.pump();
        await tester.pump(_kSettle);
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
        expect(_focused(), 'One');
        rebuild(() => open = 0);
        await tester.pump();
        await tester.pump(_kSettle);
        await tester.pump(_kSettle);
        expect(_focused(), 'One first');

        // The menus go while the panel is open. A key in it finds none to
        // go to.
        rebuild(() => menus = const []);
        await tester.pump();
        final _ = await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        await tester.pump(_kSettle);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'the listener for the keys of an open menu puts no node of its own '
      'above the menu',
      variant: desktop,
      (tester) async {
        final semantics = tester.ensureSemantics();
        final _ = await enter(tester);
        final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
        await tester.pump(_kSettle);
        expect(_focused(), 'One first');

        List<SemanticsNode> upFrom(SemanticsNode node) => [
          for (SemanticsNode? at = node; at != null; at = at.parent) at,
        ];
        final aboveRow = upFrom(tester.getSemantics(find.text('One first')));
        final menu = aboveRow.firstWhere(
          (node) => node.getSemanticsData().role == SemanticsRole.menu,
        );
        final aboveBar = upFrom(
          tester.getSemantics(find.bySemanticsLabel('Menubar')),
        );

        // The menu hangs from a node that the bar is under as well: there
        // is nothing between the menu and what the overlay gives every
        // panel.
        expect(aboveBar, contains(menu.parent));
        semantics.dispose();
      },
    );

    // The Web arrows take Right for the next trigger in either direction.
    testWidgets(
      'Left and Right follow the reading direction, on the bar and in an '
      'open menu',
      variant: desktop,
      (tester) async {
        final rtl = _menubarWith(direction: TextDirection.rtl);
        expect(
          await _pressFrom(
            tester,
            rtl,
            'One',
            leftRight,
            frameworkArrows: false,
            oneTabStop: true,
          ),
          {'Right': 'Three', 'Left': 'Two'},
        );

        final log = await enter(tester, build: rtl);
        final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
        expect(
          await after(tester, log, LogicalKeyboardKey.arrowLeft),
          'Two first; opened Two; $_kHandled',
        );
        expect(
          await after(tester, log, LogicalKeyboardKey.arrowRight),
          'One first; opened One; $_kHandled',
        );
      },
    );

    testWidgets(
      'a key in a chord is left to the application',
      variant: desktop,
      (tester) async {
        final log = await enter(tester);

        for (final modifier in [
          LogicalKeyboardKey.shiftLeft,
          LogicalKeyboardKey.altLeft,
          LogicalKeyboardKey.controlLeft,
          LogicalKeyboardKey.metaLeft,
        ]) {
          for (final key in [
            LogicalKeyboardKey.arrowRight,
            LogicalKeyboardKey.arrowDown,
            LogicalKeyboardKey.end,
          ]) {
            final _ = await tester.sendKeyDownEvent(modifier);
            final _ = await _press(tester, key);
            final _ = await tester.sendKeyUpEvent(modifier);
            await tester.pump();

            final chord = '${modifier.debugName} + ${key.debugName}';
            expect(_outcome(log), 'One', reason: chord);
            expect(find.text('One first'), findsNothing, reason: chord);
          }
        }

        // In an open menu, Left and Right in a chord open no other menu.
        expect(
          await after(tester, log, LogicalKeyboardKey.arrowDown),
          'One first; opened One; $_kHandled',
        );
        log.clear();
        for (final modifier in [
          LogicalKeyboardKey.shiftLeft,
          LogicalKeyboardKey.altLeft,
          LogicalKeyboardKey.controlLeft,
          LogicalKeyboardKey.metaLeft,
        ]) {
          for (final key in [
            LogicalKeyboardKey.arrowRight,
            LogicalKeyboardKey.arrowLeft,
          ]) {
            final _ = await tester.sendKeyDownEvent(modifier);
            final _ = await _press(tester, key);
            final _ = await tester.sendKeyUpEvent(modifier);
            await tester.pump();

            final chord = '${modifier.debugName} + ${key.debugName}';
            expect(_focused(), 'One first', reason: chord);
            expect(log, isEmpty, reason: chord);
          }
        }
      },
    );
  });

  // Web: every trigger is a tab stop, and the component handles no arrow
  // key, Home or End. The accordion pattern makes those keys optional.
  group('Accordion', () {
    testWidgets('Tab stops on every trigger, as on Web', variant: desktop, (
      tester,
    ) async {
      expect(await _tabStops(tester, _accordion), _kLabels);
    });

    testWidgets(
      'the framework moves focus down the column and out of the accordion '
      'at both ends',
      variant: desktop,
      (tester) async {
        expect(await _pressFrom(tester, _accordion, 'One', _kArrows), {
          'Right': 'One',
          'Left': 'One',
          'Down': 'Two',
          'Up': _kBefore,
        });
        expect(await _pressFrom(tester, _accordion, 'Three', _kArrows), {
          'Right': 'Three',
          'Left': 'Three',
          'Down': _kAfter,
          'Up': 'Two',
        });
      },
    );

    testWidgets('has no arrow keys of its own, as on Web', variant: desktop, (
      tester,
    ) async {
      expect(
        await _pressFrom(
          tester,
          _accordion,
          'Two',
          _kArrows,
          frameworkArrows: false,
          reportHandled: true,
        ),
        _unmoved('Two', _kArrows),
      );
    });

    testWidgets('Home and End do nothing, as on Web', variant: desktop, (
      tester,
    ) async {
      expect(
        await _pressFrom(
          tester,
          _accordion,
          'Two',
          _kHomeEnd,
          reportHandled: true,
        ),
        _unmoved('Two', _kHomeEnd),
      );
    });
  });

  // Web: every destination is a tab stop, and the component handles no arrow
  // key, Home or End.
  group('NavigationBar', () {
    testWidgets('Tab stops on every destination, as on Web', variant: desktop, (
      tester,
    ) async {
      expect(await _tabStops(tester, _navigationBar), _kLabels);
    });

    testWidgets(
      'the framework moves focus along the bar without selecting, and stops '
      'at both ends',
      variant: desktop,
      (tester) async {
        expect(await _pressFrom(tester, _navigationBar, 'One', _kArrows), {
          'Right': 'Two',
          'Left': 'One',
          'Down': _kAfter,
          'Up': _kBefore,
        });
        expect(await _pressFrom(tester, _navigationBar, 'Three', _kArrows), {
          'Right': 'Three',
          'Left': 'Two',
          'Down': _kAfter,
          'Up': _kBefore,
        });
      },
    );

    testWidgets('has no arrow keys of its own, as on Web', variant: desktop, (
      tester,
    ) async {
      expect(
        await _pressFrom(
          tester,
          _navigationBar,
          'Two',
          _kArrows,
          frameworkArrows: false,
          reportHandled: true,
        ),
        _unmoved('Two', _kArrows),
      );
    });

    testWidgets('Home and End do nothing, as on Web', variant: desktop, (
      tester,
    ) async {
      expect(
        await _pressFrom(
          tester,
          _navigationBar,
          'Two',
          _kHomeEnd,
          reportHandled: true,
        ),
        _unmoved('Two', _kHomeEnd),
      );
    });
  });

  // Web: every chip is a tab stop, and the component handles no arrow key,
  // Home or End.
  group('ChipGroup', () {
    testWidgets('Tab stops on every chip, as on Web', variant: desktop, (
      tester,
    ) async {
      expect(await _tabStops(tester, _chipGroup), _kLabels);
    });

    testWidgets(
      'the framework moves focus along the row without selecting, and stops '
      'at both ends',
      variant: desktop,
      (tester) async {
        expect(await _pressFrom(tester, _chipGroup, 'One', _kArrows), {
          'Right': 'Two',
          'Left': 'One',
          'Down': _kAfter,
          'Up': _kBefore,
        });
        expect(await _pressFrom(tester, _chipGroup, 'Three', _kArrows), {
          'Right': 'Three',
          'Left': 'Two',
          'Down': _kAfter,
          'Up': _kBefore,
        });
      },
    );

    testWidgets('has no arrow keys of its own, as on Web', variant: desktop, (
      tester,
    ) async {
      expect(
        await _pressFrom(
          tester,
          _chipGroup,
          'Two',
          _kArrows,
          frameworkArrows: false,
          reportHandled: true,
        ),
        _unmoved('Two', _kArrows),
      );
    });

    testWidgets('Home and End do nothing, as on Web', variant: desktop, (
      tester,
    ) async {
      expect(
        await _pressFrom(
          tester,
          _chipGroup,
          'Two',
          _kHomeEnd,
          reportHandled: true,
        ),
        _unmoved('Two', _kHomeEnd),
      );
    });
  });

  // Web: the options are radios in a radio group, one tab stop: the selected
  // option, or the first one when nothing is selected. Each of the four
  // arrows moves focus, wraps at the ends and selects the option it lands
  // on, and Home and End select the first and the last. All of it is the
  // same here. These keys never clear the selection; with `allowUnselect`,
  // a press on the selected option does, and so do Enter and Space on it,
  // on both platforms.
  group('MultipleChoice', () {
    testWidgets(
      'Tab stops on the selected option only, and on the first option when '
      'nothing is selected, as on Web',
      variant: desktop,
      (tester) async {
        // Tab does not select on the way in.
        expect(await _tabStops(tester, _multipleChoice), ['One']);
        expect(
          await _tabStops(tester, _multipleChoiceWith(selected: 'Three')),
          ['Three'],
        );
      },
    );

    for (final frameworkArrows in [true, false]) {
      final app = frameworkArrows
          ? "with the framework's arrow shortcuts"
          : 'without them';

      testWidgets(
        'every arrow moves focus, selects and wraps, as on Web, $app',
        variant: desktop,
        (tester) async {
          Future<Map<String, String>> from(String label) => _pressFrom(
            tester,
            _multipleChoice,
            label,
            _kArrows,
            frameworkArrows: frameworkArrows,
            reportHandled: true,
            oneTabStop: true,
          );

          expect(await from('One'), {
            'Right': 'Two; selected Two; $_kHandled',
            'Left': 'Three; selected Three; $_kHandled',
            'Down': 'Two; selected Two; $_kHandled',
            'Up': 'Three; selected Three; $_kHandled',
          });
          expect(await from('Two'), {
            'Right': 'Three; selected Three; $_kHandled',
            'Left': 'One; selected One; $_kHandled',
            'Down': 'Three; selected Three; $_kHandled',
            'Up': 'One; selected One; $_kHandled',
          });
          expect(await from('Three'), {
            'Right': 'One; selected One; $_kHandled',
            'Left': 'Two; selected Two; $_kHandled',
            'Down': 'One; selected One; $_kHandled',
            'Up': 'Two; selected Two; $_kHandled',
          });
        },
      );

      testWidgets(
        'Home and End select the first and the last option, as on Web, $app',
        variant: desktop,
        (tester) async {
          Future<Map<String, String>> from(
            String label, {
            String? selected,
          }) => _pressFrom(
            tester,
            _multipleChoiceWith(selected: selected),
            label,
            _kHomeEnd,
            frameworkArrows: frameworkArrows,
            reportHandled: true,
            oneTabStop: true,
          );

          expect(await from('Two'), {
            'Home': 'One; selected One; $_kHandled',
            'End': 'Three; selected Three; $_kHandled',
          });
          // With nothing selected, the key that lands on the option focus
          // is on selects it.
          expect(await from('One'), {
            'Home': 'One; selected One; $_kHandled',
            'End': 'Three; selected Three; $_kHandled',
          });
          // On the selected option the key is taken and reports nothing,
          // as a press on a selected option reports nothing.
          expect(await from('One', selected: 'One'), {
            'Home': 'One; $_kHandled',
            'End': 'Three; selected Three; $_kHandled',
          });
        },
      );
    }

    testWidgets(
      'Enter and Space select the option that holds focus',
      variant: desktop,
      (tester) async {
        expect(
          await _pressFrom(
            tester,
            _multipleChoice,
            'Two',
            {
              'Enter': LogicalKeyboardKey.enter,
              'Space': LogicalKeyboardKey.space,
            },
            reportHandled: true,
            oneTabStop: true,
          ),
          {
            'Enter': 'Two; selected Two; $_kHandled',
            'Space': 'Two; selected Two; $_kHandled',
          },
        );
      },
    );

    testWidgets(
      'Tab and Shift+Tab leave the group, and Shift+Tab comes back to the '
      'selected option',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        await _pump(tester, _multipleChoiceWith(selected: 'Two'), log);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'Two');
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), _kAfter);

        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'Two');
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), _kBefore);

        // An arrow selects, and the stop goes with the selection.
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_outcome(log), 'Three; selected Three');
        log.clear();
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), _kAfter);
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'Three');
      },
    );

    testWidgets('a disabled group is no stop, as on Web', variant: desktop, (
      tester,
    ) async {
      expect(
        await _tabStops(
          tester,
          _multipleChoiceWith(selected: 'Two', enabled: false),
        ),
        isEmpty,
      );
    });

    testWidgets(
      'an enabled group without onChanged is one stop whose arrows move '
      'focus and select nothing, as on Web',
      variant: desktop,
      (tester) async {
        final inert = _multipleChoiceWith(inert: true);
        expect(await _tabStops(tester, inert), ['One']);
        expect(
          await _pressFrom(
            tester,
            inert,
            'One',
            _kArrows,
            frameworkArrows: false,
            reportHandled: true,
            oneTabStop: true,
          ),
          {
            'Right': 'Two; $_kHandled',
            'Left': 'Three; $_kHandled',
            'Down': 'Two; $_kHandled',
            'Up': 'Three; $_kHandled',
          },
        );
      },
    );

    testWidgets(
      'with allowUnselect, Space, Enter and a press on the selected option '
      'clear the selection, and an arrow, Home or End never does, as on Web',
      variant: desktop,
      (tester) async {
        final clearable = _multipleChoiceWith(
          selected: 'Two',
          allowUnselect: true,
        );
        // Home and End that land on the selected option leave it selected.
        expect(
          await _pressFrom(
            tester,
            _multipleChoiceWith(selected: 'One', allowUnselect: true),
            'One',
            {'Home': LogicalKeyboardKey.home},
            frameworkArrows: false,
            reportHandled: true,
            oneTabStop: true,
          ),
          {'Home': 'One; $_kHandled'},
        );
        expect(
          await _pressFrom(
            tester,
            _multipleChoiceWith(selected: 'Three', allowUnselect: true),
            'Three',
            {'End': LogicalKeyboardKey.end},
            frameworkArrows: false,
            reportHandled: true,
            oneTabStop: true,
          ),
          {'End': 'Three; $_kHandled'},
        );

        final log = <String>[];
        await _pump(tester, clearable, log, frameworkArrows: false);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'Two');

        // An arrow lands on the selected option only after it has selected
        // another one: it selects every time, and never reports null.
        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        final _ = await _press(tester, LogicalKeyboardKey.arrowLeft);
        expect(_outcome(log), 'Two; selected Three, selected Two');
        log.clear();

        // A press, Enter and Space on the selected option each clear it.
        await tester.tap(find.text('Two').last);
        await tester.pump(_kSettle);
        expect(_outcome(log), 'Two; selected null');
        final _ = await _press(tester, LogicalKeyboardKey.enter);
        await tester.pump(_kSettle);
        final _ = await _press(tester, LogicalKeyboardKey.enter);
        await tester.pump(_kSettle);
        expect(
          _outcome(log),
          'Two; selected null, selected Two, selected null',
        );
        final _ = await _press(tester, LogicalKeyboardKey.space);
        await tester.pump(_kSettle);
        log.clear();

        final _ = await _press(tester, LogicalKeyboardKey.space);
        await tester.pump(_kSettle);
        expect(_outcome(log), 'Two; selected null');
        log.clear();

        // Focus stays where it was, and an arrow selects again.
        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_outcome(log), 'Three; selected Three');
        final _ = await _press(tester, LogicalKeyboardKey.space);
        await tester.pump(_kSettle);
        log.clear();

        // With nothing selected, the stop is the first option again.
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), _kAfter);
        final _ = await _pressShifted(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'One');
      },
    );

    // On Web a press gives the option focus, so there the arrows always
    // start from the option that was pressed.
    testWidgets(
      'a press selects without moving focus, and the arrows start from the '
      'option that holds focus',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        await _pump(tester, _multipleChoice, log, frameworkArrows: false);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_outcome(log), 'One');

        await tester.tap(find.text('Three').last);
        await tester.pump();
        await tester.pump(_kSettle);
        expect(_outcome(log), 'One; selected Three');

        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_outcome(log), 'Two; selected Three, selected Two');
      },
    );

    // The Web arrows take Right for the next option in either direction.
    testWidgets(
      'Left and Right follow the reading direction, Up and Down do not',
      variant: desktop,
      (tester) async {
        expect(
          await _pressFrom(
            tester,
            _multipleChoiceWith(direction: TextDirection.rtl),
            'One',
            _kArrows,
            frameworkArrows: false,
            oneTabStop: true,
          ),
          {
            'Right': 'Three; selected Three',
            'Left': 'Two; selected Two',
            'Down': 'Two; selected Two',
            'Up': 'Three; selected Three',
          },
        );
      },
    );

    testWidgets(
      'in a group that wraps onto several lines, the arrows still go to the '
      'next and the previous option, as on Web',
      variant: desktop,
      (tester) async {
        // Narrow enough for one option on a line.
        final wrapped = _multipleChoiceWith(width: 80);
        final log = <String>[];
        await _pump(tester, wrapped, log, frameworkArrows: false);
        expect(
          tester.getTopLeft(find.text('Two').last).dy,
          greaterThan(tester.getTopLeft(find.text('One').last).dy),
        );

        expect(
          await _pressFrom(
            tester,
            wrapped,
            'Two',
            _kArrows,
            frameworkArrows: false,
            oneTabStop: true,
          ),
          {
            'Right': 'Three; selected Three',
            'Left': 'One; selected One',
            'Down': 'Three; selected Three',
            'Up': 'One; selected One',
          },
        );
      },
    );

    testWidgets(
      'an arrow, Home or End in a chord is left to the application',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        await _pump(tester, _multipleChoice, log, frameworkArrows: false);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_outcome(log), 'Two; selected Two');
        log.clear();

        for (final modifier in [
          LogicalKeyboardKey.shiftLeft,
          LogicalKeyboardKey.altLeft,
          LogicalKeyboardKey.controlLeft,
          LogicalKeyboardKey.metaLeft,
        ]) {
          for (final key in [
            LogicalKeyboardKey.arrowRight,
            LogicalKeyboardKey.arrowUp,
            LogicalKeyboardKey.home,
            LogicalKeyboardKey.end,
          ]) {
            final reason = '${modifier.debugName} + ${key.debugName}';
            final _ = await tester.sendKeyDownEvent(modifier);
            final handled = await _press(tester, key);
            final _ = await tester.sendKeyUpEvent(modifier);
            await tester.pump();

            expect(handled, isFalse, reason: reason);
            expect(_outcome(log), 'Two', reason: reason);
          }
        }
      },
    );

    // The group hands every chip its node through a scope. A chip does not
    // pass it on to what is in its own slots.
    testWidgets(
      'a chip in a slot of a chip of a group keeps a focus node of its own',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        await _pump(
          tester,
          (log) => RovingFocusGroup(
            count: 1,
            builder: (context, focusNodes) => RovingFocusNodeScope(
              node: focusNodes.first,
              child: Chip(
                label: 'Outer',
                onTap: () => log.add('pressed Outer'),
                trailing: Chip(
                  label: 'Inner',
                  onTap: () => log.add('pressed Inner'),
                ),
              ),
            ),
          ),
          log,
        );
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.enter);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.enter);

        expect(tester.takeException(), isNull);
        expect(_outcome(log), 'Inner; pressed Outer, pressed Inner');
      },
    );
  });

  // Web: the group is one tab stop, the checked radio; with nothing checked,
  // Tab lands on the first radio and checks it. Every arrow moves focus,
  // wraps at the ends and checks the radio it lands on. Home and End are not
  // handled. All of it is the same here.
  group('RadioGroup', () {
    testWidgets(
      'Tab stops on the checked radio only, as on Web',
      variant: desktop,
      (
        tester,
      ) async {
        expect(await _tabStops(tester, _radioGroup(checked: 'Two')), ['Two']);
      },
    );

    testWidgets(
      'with nothing checked, Tab stops on the first radio and checks it, as '
      'on Web',
      variant: desktop,
      (tester) async {
        final log = <String>[];
        await _pump(tester, _radioGroup(checked: null), log);
        await _press(tester, LogicalKeyboardKey.tab);
        await _press(tester, LogicalKeyboardKey.tab);

        expect(_outcome(log), 'One; checked One');

        await _press(tester, LogicalKeyboardKey.tab);

        expect(_focused(), _kAfter);
      },
    );

    for (final frameworkArrows in [true, false]) {
      testWidgets(
        'every arrow moves focus, wraps and checks, as on Web — '
        '${frameworkArrows ? 'with' : 'without'} the framework shortcuts',
        variant: desktop,
        (tester) async {
          Future<Map<String, String>> from(String checked) => _pressFrom(
            tester,
            _radioGroup(checked: checked),
            checked,
            _kArrows,
            frameworkArrows: frameworkArrows,
          );

          expect(await from('One'), {
            'Right': 'Two; checked Two',
            'Left': 'Three; checked Three',
            'Down': 'Two; checked Two',
            'Up': 'Three; checked Three',
          });
          expect(await from('Three'), {
            'Right': 'One; checked One',
            'Left': 'Two; checked Two',
            'Down': 'One; checked One',
            'Up': 'Two; checked Two',
          });
        },
      );
    }

    testWidgets('Home and End do nothing, as on Web', variant: desktop, (
      tester,
    ) async {
      expect(
        await _pressFrom(
          tester,
          _radioGroup(checked: 'Two'),
          'Two',
          _kHomeEnd,
          reportHandled: true,
        ),
        _unmoved('Two', _kHomeEnd),
      );
    });
  });
}

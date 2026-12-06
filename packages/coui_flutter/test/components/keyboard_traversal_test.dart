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
// Where the two platforms agree, the test pins the behaviour. Where they
// differ, the test records what Flutter does today and names the issue that
// tracks the difference; the expectation changes together with the fix.
//
// - Tabs — Flutter stops on every tab, Web on the selected tab only. Web
//   moves between tabs with Left and Right, wrapping, and goes to the first
//   and the last tab with Home and End; Flutter has no key of its own.
//   coco-de/coui#164
// - ToggleGroup — Flutter stops on every item, Web on the chosen item only.
//   Web moves and chooses with all four arrows, wrapping, and chooses the
//   first and the last item with Home and End; Flutter has no key of its
//   own. coco-de/coui#165
// - Menu — Flutter stops on every row, Web on one row. Web moves between
//   rows with Up and Down, wrapping, with Home and End, and with a typed
//   letter; Flutter has no key of its own. coco-de/coui#166
// - Menubar — Flutter stops on every trigger, Web on one trigger. Web moves
//   between triggers with Left and Right, wrapping, and with Home and End,
//   and opens a menu with Down and Up; Flutter has no key of its own.
//   coco-de/coui#167
// - Accordion, NavigationBar, ChipGroup — the same on both: every item is a
//   tab stop and the component has no arrow key, Home or End.
// - MultipleChoice — the same on both, as above. On Web its options are
//   radios in a radio group, and that role promises one tab stop and arrows
//   that move and check. coco-de/coui#168
// - RadioGroup — the same on both: the checked radio is the one tab stop,
//   and with nothing checked Tab lands on the first radio and checks it. All
//   four arrows move, wrap and check, and Home and End do nothing.
//
// The Web side is read from `packages/coui_web/lib/src/base/roving_focus.dart`
// and the nine components. Its tab stops are pinned in
// `packages/coui_web/test/components/keyboard_tab_stops_test.dart` and in the
// tests that file names.
import 'package:coui_flutter/coui_flutter.dart';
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

/// Presses each of [keys] with the item labelled [from] holding focus, each
/// time in a freshly built group, and returns the outcome under the key's
/// name. Focus is brought to the item with Tab, and with [then] after it.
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
  LogicalKeyboardKey? then,
}) async {
  final outcomes = <String, String>{};
  for (final MapEntry(key: name, value: key) in keys.entries) {
    final log = <String>[];
    await _pump(tester, build, log, frameworkArrows: frameworkArrows);
    for (var presses = 0; presses < _kMaxTabPresses; presses += 1) {
      if (_focused() == from || _focused() == _kAfter) break;
      final _ = await _press(tester, LogicalKeyboardKey.tab);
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

Widget _tabs(List<String> log) {
  var selected = 0;

  return StatefulBuilder(
    builder: (context, setState) => Tabs(
      tabs: [for (final label in _kLabels) CoreTabItem<Widget>(label: label)],
      selectedIndex: selected,
      onChanged: (index) {
        log.add('selected ${_kLabels[index]}');
        setState(() => selected = index);
      },
    ),
  );
}

Widget _toggleGroup(List<String> log) {
  var chosen = _kLabels.first;

  return StatefulBuilder(
    builder: (context, setState) => ToggleGroup<String>(
      items: [
        for (final label in _kLabels)
          CoreToggleGroupItem(value: label, label: label),
      ],
      value: chosen,
      onChanged: (value) {
        log.add('chose $value');
        setState(() => chosen = value);
      },
    ),
  );
}

Widget _menu(List<String> log) => Menu(
  items: [
    for (final label in _kLabels)
      CoreMenuItem<Widget>.action(
        label,
        onPressed: () => log.add('pressed $label'),
      ),
  ],
);

Widget _menubar(List<String> log) => Menubar(
  menus: [
    for (final label in _kLabels)
      CoreMenubarMenu(
        label: label,
        entries: [
          CoreMenubarEntry.action(label: '$label first'),
          CoreMenubarEntry.action(label: '$label last'),
        ],
      ),
  ],
  onActiveIndexChanged: (index) =>
      log.add(index == null ? 'closed' : 'opened ${_kLabels[index]}'),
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

Widget _multipleChoice(List<String> log) {
  String? value;

  return StatefulBuilder(
    builder: (context, setState) => MultipleChoice<String>(
      options: [for (final label in _kLabels) (value: label, label: label)],
      value: value,
      onChanged: (next) {
        log.add('selected $next');
        setState(() => value = next);
      },
    ),
  );
}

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
  // Differences are tracked in coco-de/coui#164.
  group('Tabs', () {
    testWidgets('Tab stops on every tab', variant: desktop, (tester) async {
      expect(await _tabStops(tester, _tabs), _kLabels);
    });

    testWidgets(
      'the framework moves focus along the row without selecting, and stops '
      'at both ends',
      variant: desktop,
      (tester) async {
        expect(await _pressFrom(tester, _tabs, 'One', _kArrows), {
          'Right': 'Two',
          'Left': 'One',
          'Down': _kAfter,
          'Up': _kBefore,
        });
        expect(await _pressFrom(tester, _tabs, 'Two', _kArrows), {
          'Right': 'Three',
          'Left': 'One',
          'Down': _kAfter,
          'Up': _kBefore,
        });
        expect(await _pressFrom(tester, _tabs, 'Three', _kArrows), {
          'Right': 'Three',
          'Left': 'Two',
          'Down': _kAfter,
          'Up': _kBefore,
        });
      },
    );

    testWidgets('has no arrow keys of its own', variant: desktop, (
      tester,
    ) async {
      expect(
        await _pressFrom(
          tester,
          _tabs,
          'Two',
          _kArrows,
          frameworkArrows: false,
          reportHandled: true,
        ),
        _unmoved('Two', _kArrows),
      );
    });

    testWidgets('Home and End do nothing', variant: desktop, (tester) async {
      expect(
        await _pressFrom(tester, _tabs, 'Two', _kHomeEnd, reportHandled: true),
        _unmoved('Two', _kHomeEnd),
      );
    });
  });

  // Web: the group is one tab stop, the chosen item. Every arrow moves focus
  // and chooses the item it lands on, wrapping at the ends; Home and End
  // choose the first and the last item. Differences are tracked in
  // coco-de/coui#165.
  group('ToggleGroup', () {
    testWidgets('Tab stops on every item', variant: desktop, (tester) async {
      expect(await _tabStops(tester, _toggleGroup), _kLabels);
    });

    testWidgets(
      'the framework moves focus along the row without choosing, and stops '
      'at both ends',
      variant: desktop,
      (tester) async {
        expect(await _pressFrom(tester, _toggleGroup, 'One', _kArrows), {
          'Right': 'Two',
          'Left': 'One',
          'Down': _kAfter,
          'Up': _kBefore,
        });
        expect(await _pressFrom(tester, _toggleGroup, 'Three', _kArrows), {
          'Right': 'Three',
          'Left': 'Two',
          'Down': _kAfter,
          'Up': _kBefore,
        });
      },
    );

    testWidgets('has no arrow keys of its own', variant: desktop, (
      tester,
    ) async {
      expect(
        await _pressFrom(
          tester,
          _toggleGroup,
          'Two',
          _kArrows,
          frameworkArrows: false,
          reportHandled: true,
        ),
        _unmoved('Two', _kArrows),
      );
    });

    testWidgets('Home and End do nothing', variant: desktop, (tester) async {
      expect(
        await _pressFrom(
          tester,
          _toggleGroup,
          'Two',
          _kHomeEnd,
          reportHandled: true,
        ),
        _unmoved('Two', _kHomeEnd),
      );
    });
  });

  // Web: the menu is one tab stop. Up and Down move between rows and wrap at
  // the ends; Home and End go to the first and the last row; a typed letter
  // goes to the next row that starts with it. Differences are tracked in
  // coco-de/coui#166.
  group('Menu', () {
    testWidgets('Tab stops on every row', variant: desktop, (tester) async {
      expect(await _tabStops(tester, _menu), _kLabels);
    });

    testWidgets(
      'the framework moves focus down the column and out of the menu at '
      'both ends',
      variant: desktop,
      (tester) async {
        expect(await _pressFrom(tester, _menu, 'One', _kArrows), {
          'Right': 'One',
          'Left': 'One',
          'Down': 'Two',
          'Up': _kBefore,
        });
        expect(await _pressFrom(tester, _menu, 'Three', _kArrows), {
          'Right': 'Three',
          'Left': 'Three',
          'Down': _kAfter,
          'Up': 'Two',
        });
      },
    );

    testWidgets('has no arrow keys of its own', variant: desktop, (
      tester,
    ) async {
      expect(
        await _pressFrom(
          tester,
          _menu,
          'Two',
          _kArrows,
          frameworkArrows: false,
          reportHandled: true,
        ),
        _unmoved('Two', _kArrows),
      );
    });

    testWidgets('Home, End and a typed letter do nothing', variant: desktop, (
      tester,
    ) async {
      const keys = {..._kHomeEnd, 'T': LogicalKeyboardKey.keyT};

      expect(
        await _pressFrom(tester, _menu, 'Two', keys, reportHandled: true),
        _unmoved('Two', keys),
      );
    });
  });

  // Web: the bar is one tab stop. Left and Right move between triggers and
  // wrap at the ends; Home and End go to the first and the last trigger;
  // Down opens the focused menu on its first row and Up on its last, and
  // inside the open menu Up and Down move between its rows. Differences are
  // tracked in coco-de/coui#167.
  group('Menubar', () {
    testWidgets('Tab stops on every trigger', variant: desktop, (
      tester,
    ) async {
      expect(await _tabStops(tester, _menubar), _kLabels);
    });

    testWidgets(
      'the framework moves focus along the bar without opening a menu, and '
      'stops at both ends',
      variant: desktop,
      (tester) async {
        expect(await _pressFrom(tester, _menubar, 'One', _kArrows), {
          'Right': 'Two',
          'Left': 'One',
          'Down': _kAfter,
          'Up': _kBefore,
        });
        expect(await _pressFrom(tester, _menubar, 'Three', _kArrows), {
          'Right': 'Three',
          'Left': 'Two',
          'Down': _kAfter,
          'Up': _kBefore,
        });
      },
    );

    testWidgets('has no arrow keys of its own', variant: desktop, (
      tester,
    ) async {
      expect(
        await _pressFrom(
          tester,
          _menubar,
          'Two',
          _kArrows,
          frameworkArrows: false,
          reportHandled: true,
        ),
        _unmoved('Two', _kArrows),
      );
    });

    testWidgets('Home and End do nothing', variant: desktop, (tester) async {
      expect(
        await _pressFrom(
          tester,
          _menubar,
          'Two',
          _kHomeEnd,
          reportHandled: true,
        ),
        _unmoved('Two', _kHomeEnd),
      );
    });

    testWidgets(
      'Enter on a trigger opens its menu and keeps focus',
      variant: desktop,
      (
        tester,
      ) async {
        final log = <String>[];
        await _pump(tester, _menubar, log);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(find.text('One first'), findsNothing);

        final _ = await _press(tester, LogicalKeyboardKey.enter);

        expect(_outcome(log), 'One; opened One');
        expect(find.text('One first'), findsOneWidget);
      },
    );

    testWidgets(
      'with a menu open, the arrow keys do what they do with it closed: none '
      'moves focus into the menu',
      variant: desktop,
      (tester) async {
        expect(
          await _pressFrom(
            tester,
            _menubar,
            'One',
            _kArrows,
            then: LogicalKeyboardKey.enter,
          ),
          {'Right': 'Two', 'Left': 'One', 'Down': _kAfter, 'Up': _kBefore},
        );
        expect(
          await _pressFrom(
            tester,
            _menubar,
            'One',
            _kArrows,
            frameworkArrows: false,
            reportHandled: true,
            then: LogicalKeyboardKey.enter,
          ),
          _unmoved('One', _kArrows),
        );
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

  // Web: every option is a tab stop, and the component handles no arrow key,
  // Home or End — the same as here. On Web the options are radios in a radio
  // group, and the pattern for that role is one tab stop with arrows that
  // move and check. Tracked for both platforms in coco-de/coui#168.
  group('MultipleChoice', () {
    testWidgets('Tab stops on every option, as on Web', variant: desktop, (
      tester,
    ) async {
      expect(await _tabStops(tester, _multipleChoice), _kLabels);
    });

    testWidgets(
      'the framework moves focus along the row without selecting, and stops '
      'at both ends',
      variant: desktop,
      (tester) async {
        expect(await _pressFrom(tester, _multipleChoice, 'One', _kArrows), {
          'Right': 'Two',
          'Left': 'One',
          'Down': _kAfter,
          'Up': _kBefore,
        });
        expect(await _pressFrom(tester, _multipleChoice, 'Three', _kArrows), {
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
          _multipleChoice,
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
          _multipleChoice,
          'Two',
          _kHomeEnd,
          reportHandled: true,
        ),
        _unmoved('Two', _kHomeEnd),
      );
    });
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

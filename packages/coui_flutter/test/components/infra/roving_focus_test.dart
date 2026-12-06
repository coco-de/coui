// `RovingFocusGroup` makes a run of focusable items one tab stop and walks
// it with the arrow keys, Home and End. The composite widgets that use it
// are tested through their own keys in `keyboard_traversal_test.dart`; this
// pins the options none of them shows on its own.
import 'package:coui_flutter/coui_flutter.dart';
import 'package:coui_flutter/src/components/infra/roving_focus/roving_focus.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as material;

const _kLabels = ['One', 'Two', 'Three'];

/// The shortcuts of the app without the arrow keys' directional traversal,
/// so that an arrow the group does not take visibly does nothing.
Map<ShortcutActivator, Intent> get _shortcutsWithoutArrows => {
  for (final MapEntry(key: activator, value: intent)
      in WidgetsApp.defaultShortcuts.entries)
    if (intent is! DirectionalFocusIntent) activator: intent,
};

/// A focusable before the group, the group, and a focusable after it.
Widget _app({
  List<String> labels = _kLabels,
  int? tabStop,
  Axis axis = Axis.horizontal,
  bool bothAxes = false,
  bool wrap = true,
  Set<String> disabled = const {},
  ValueChanged<int>? onMove,
  bool typeahead = false,
  RovingFocusController? controller,
  bool withGroup = true,
}) {
  return WidgetsApp(
    color: const Color(0xFF000000),
    shortcuts: _shortcutsWithoutArrows,
    builder: (context, _) => Column(
      children: [
        const Focus(child: Text('before')),
        if (withGroup)
          RovingFocusGroup(
            count: labels.length,
            controller: controller,
            tabStop: tabStop,
            axis: axis,
            bothAxes: bothAxes,
            wrap: wrap,
            isEnabled: (index) => !disabled.contains(labels[index]),
            onMove: onMove,
            labels: typeahead ? labels : null,
            builder: (context, nodes) => Flex(
              direction: axis,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (index, label) in labels.indexed)
                  Focus(
                    focusNode: nodes[index],
                    canRequestFocus: !disabled.contains(label),
                    child: Text(label),
                  ),
              ],
            ),
          ),
        const Focus(child: Text('after')),
      ],
    ),
  );
}

/// The text under the widget that holds focus.
String _focused() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null || FocusManager.instance.primaryFocus is FocusScopeNode) {
    return 'nothing';
  }
  String? label;
  void visit(Element element) {
    if (label != null) return;
    final widget = element.widget;
    if (widget is Text) {
      label = widget.data;
    } else {
      element.visitChildren(visit);
    }
  }

  context.visitChildElements(visit);

  return label ?? 'nothing';
}

Future<bool> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  final handled = await tester.sendKeyEvent(key);
  await tester.pump();

  return handled;
}

Future<void> _focus(WidgetTester tester, String label) async {
  Focus.of(tester.element(find.text(label))).requestFocus();
  await tester.pump();
}

/// The labels Tab lands on from the control before the group to the one
/// after it.
Future<List<String>> _tabStops(WidgetTester tester) async {
  await _focus(tester, 'before');
  final stops = <String>[];
  for (var presses = 0; presses < 8; presses += 1) {
    final _ = await _press(tester, LogicalKeyboardKey.tab);
    if (_focused() == 'after') return stops;
    stops.add(_focused());
  }
  fail('Tab did not leave the group: $stops');
}

void main() {
  group('the tab stop', () {
    testWidgets('is the stated item', (tester) async {
      await tester.pumpWidget(_app(tabStop: 1));

      expect(await _tabStops(tester), ['Two']);
    });

    testWidgets('moves when the stated item changes', (tester) async {
      await tester.pumpWidget(_app(tabStop: 0));
      await tester.pumpWidget(_app(tabStop: 2));

      expect(await _tabStops(tester), ['Three']);
    });

    testWidgets(
      'without a stated item is the first one, then the item that last held '
      'focus',
      (tester) async {
        await tester.pumpWidget(_app());
        expect(await _tabStops(tester), ['One']);

        await _focus(tester, 'One');
        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        expect(_focused(), 'Two');

        expect(await _tabStops(tester), ['Two']);
      },
    );

    testWidgets('is never a disabled item', (tester) async {
      await tester.pumpWidget(_app(tabStop: 0, disabled: {'One'}));
      expect(await _tabStops(tester), ['Two']);

      await tester.pumpWidget(_app(disabled: {'One', 'Two', 'Three'}));
      expect(await _tabStops(tester), isEmpty);
    });

    testWidgets('falls back when the stated item is out of range', (
      tester,
    ) async {
      await tester.pumpWidget(_app(tabStop: 7));
      expect(await _tabStops(tester), ['One']);

      await tester.pumpWidget(_app(tabStop: -1));
      expect(await _tabStops(tester), ['One']);
    });

    testWidgets('survives a change of the number of items', (tester) async {
      await tester.pumpWidget(_app());
      await _focus(tester, 'Three');
      expect(await _tabStops(tester), ['Three']);

      // The item that last held focus is gone, so the first one is the stop.
      await tester.pumpWidget(_app(labels: const ['One', 'Two']));
      expect(await _tabStops(tester), ['One']);

      await tester.pumpWidget(
        _app(labels: const ['One', 'Two', 'Three', 'Four']),
      );
      await _focus(tester, 'One');
      final _ = await _press(tester, LogicalKeyboardKey.end);
      expect(_focused(), 'Four');

      await tester.pumpWidget(_app(labels: const []));
      expect(await _tabStops(tester), isEmpty);
      expect(tester.takeException(), isNull);
    });
  });

  group('the arrow keys', () {
    Future<Map<String, String>> pressEach(
      WidgetTester tester,
      Widget app,
      String from,
    ) async {
      const keys = {
        'Right': LogicalKeyboardKey.arrowRight,
        'Left': LogicalKeyboardKey.arrowLeft,
        'Down': LogicalKeyboardKey.arrowDown,
        'Up': LogicalKeyboardKey.arrowUp,
      };
      final outcomes = <String, String>{};
      for (final MapEntry(key: name, value: key) in keys.entries) {
        await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app));
        await _focus(tester, from);
        final handled = await _press(tester, key);
        outcomes[name] = '${_focused()}${handled ? '' : ', not handled'}';
      }

      return outcomes;
    }

    testWidgets('of a horizontal group are Left and Right', (tester) async {
      expect(await pressEach(tester, _app(), 'Two'), {
        'Right': 'Three',
        'Left': 'One',
        'Down': 'Two, not handled',
        'Up': 'Two, not handled',
      });
    });

    testWidgets('of a vertical group are Up and Down', (tester) async {
      expect(await pressEach(tester, _app(axis: Axis.vertical), 'Two'), {
        'Right': 'Two, not handled',
        'Left': 'Two, not handled',
        'Down': 'Three',
        'Up': 'One',
      });
    });

    testWidgets('are all four with bothAxes', (tester) async {
      for (final axis in Axis.values) {
        expect(
          await pressEach(tester, _app(axis: axis, bothAxes: true), 'Two'),
          {'Right': 'Three', 'Left': 'One', 'Down': 'Three', 'Up': 'One'},
          reason: '$axis',
        );
      }
    });

    testWidgets('join the ends with wrap, and stop at them without', (
      tester,
    ) async {
      expect(
        await pressEach(tester, _app(), 'Three'),
        containsPair('Right', 'One'),
      );
      expect(
        await pressEach(tester, _app(), 'One'),
        containsPair('Left', 'Three'),
      );
      // At a wall the key is still the group's: it is handled and focus
      // stays, so that the application does not move focus out with it.
      expect(
        await pressEach(tester, _app(wrap: false), 'Three'),
        containsPair('Right', 'Three'),
      );
      expect(
        await pressEach(tester, _app(wrap: false), 'One'),
        containsPair('Left', 'One'),
      );
    });

    testWidgets('step over a disabled item, also at a wall', (tester) async {
      expect(
        await pressEach(tester, _app(disabled: {'Two'}), 'One'),
        containsPair('Right', 'Three'),
      );
      expect(
        await pressEach(tester, _app(wrap: false, disabled: {'Three'}), 'Two'),
        containsPair('Right', 'Two'),
      );
    });
  });

  group('onMove', () {
    testWidgets('runs for a key of the group, with the item it moved to', (
      tester,
    ) async {
      final moves = <int>[];
      await tester.pumpWidget(_app(onMove: moves.add));
      await _focus(tester, 'One');

      final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
      final _ = await _press(tester, LogicalKeyboardKey.end);
      final _ = await _press(tester, LogicalKeyboardKey.home);

      expect(moves, [1, 2, 0]);
    });

    testWidgets(
      'does not run when focus arrives another way, at a wall, or for a key '
      'the group does not take',
      (tester) async {
        final moves = <int>[];
        await tester.pumpWidget(_app(wrap: false, onMove: moves.add));

        await _focus(tester, 'Two');
        await _focus(tester, 'Three');
        final _ = await _press(tester, LogicalKeyboardKey.arrowRight);
        final _ = await _press(tester, LogicalKeyboardKey.arrowDown);

        expect(moves, isEmpty);
      },
    );

    testWidgets('runs again for a key that lands on the item focus is on', (
      tester,
    ) async {
      final moves = <int>[];
      await tester.pumpWidget(_app(onMove: moves.add));
      await _focus(tester, 'One');
      final _ = await _press(tester, LogicalKeyboardKey.home);
      await _focus(tester, 'Three');
      final _ = await _press(tester, LogicalKeyboardKey.end);

      expect(moves, [0, 2]);
      expect(_focused(), 'Three');

      // With the ends joined, an arrow in a group of one comes back to the
      // only item.
      moves.clear();
      await tester.pumpWidget(_app(labels: const ['One'], onMove: moves.add));
      await _focus(tester, 'One');
      final handled = [
        await _press(tester, LogicalKeyboardKey.arrowRight),
        await _press(tester, LogicalKeyboardKey.arrowLeft),
      ];

      expect(moves, [0, 0]);
      expect(handled, [isTrue, isTrue]);
    });
  });

  testWidgets('a key in something focusable inside an item is not taken', (
    tester,
  ) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        shortcuts: _shortcutsWithoutArrows,
        builder: (context, _) => RovingFocusGroup(
          count: 2,
          builder: (context, nodes) => Row(
            children: [
              Focus(
                focusNode: nodes.first,
                child: const Focus(child: Text('inner')),
              ),
              Focus(focusNode: nodes.last, child: const Text('Two')),
            ],
          ),
        ),
      ),
    );
    await _focus(tester, 'inner');

    expect(await _press(tester, LogicalKeyboardKey.arrowRight), isFalse);
    expect(_focused(), 'inner');
  });

  group('a typed letter', () {
    Future<bool> type(WidgetTester tester, String letter) async {
      final handled = await tester.sendKeyEvent(
        letter == ' '
            ? LogicalKeyboardKey.space
            : LogicalKeyboardKey(letter.toLowerCase().codeUnitAt(0)),
        character: letter,
      );
      await tester.pump();

      return handled;
    }

    testWidgets('is left alone in a group without labels', (tester) async {
      await tester.pumpWidget(_app());
      await _focus(tester, 'One');

      expect(await type(tester, 't'), isFalse);
      expect(_focused(), 'One');
    });

    testWidgets('goes to the next item whose label starts with it', (
      tester,
    ) async {
      await tester.pumpWidget(_app(typeahead: true));
      await _focus(tester, 'One');

      expect(await type(tester, 't'), isTrue);
      expect(_focused(), 'Two');
      // The same letter again goes on, and letters in a row are one run.
      expect(await type(tester, 't'), isTrue);
      expect(_focused(), 'Three');
      await tester.pump(kRovingTypeaheadWindow * 2);
      expect(await type(tester, 't'), isTrue);
      expect(await type(tester, 'h'), isTrue);
      expect(_focused(), 'Three');
      await tester.pump(kRovingTypeaheadWindow * 2);
    });

    testWidgets('steps over a disabled item', (tester) async {
      await tester.pumpWidget(_app(typeahead: true, disabled: {'Two'}));
      await _focus(tester, 'One');

      expect(await type(tester, 't'), isTrue);
      expect(_focused(), 'Three');
      await tester.pump(kRovingTypeaheadWindow * 2);
    });

    testWidgets('a run is searched from the item focus is on', (tester) async {
      const labels = ['Tab', 'Table', 'Tail'];
      await tester.pumpWidget(_app(labels: labels, typeahead: true));
      await _focus(tester, 'Tab');

      // One letter goes on to the next item. A second, different letter
      // makes a run, and the item focus is on still starts with it.
      expect(await type(tester, 't'), isTrue);
      expect(_focused(), 'Table');
      expect(await type(tester, 'a'), isTrue);
      expect(_focused(), 'Table');
      expect(await type(tester, 'i'), isTrue);
      expect(_focused(), 'Tail');
      await tester.pump(kRovingTypeaheadWindow * 2);
    });

    testWidgets('a character of more than one code unit repeats as one', (
      tester,
    ) async {
      const labels = ['\u{1F34E} one', '\u{1F34E} two', 'three'];
      await tester.pumpWidget(_app(labels: labels, typeahead: true));
      await _focus(tester, labels.first);

      for (final expected in [labels[1], labels.first, labels[1]]) {
        final handled = await tester.sendKeyEvent(
          LogicalKeyboardKey.keyA,
          character: '\u{1F34E}',
        );
        await tester.pump();
        expect(handled, isTrue);
        expect(_focused(), expected);
      }
      await tester.pump(kRovingTypeaheadWindow * 2);
    });

    testWidgets(
      'a key that carries a control character or more than one character '
      'is no letter',
      (tester) async {
        await tester.pumpWidget(_app(typeahead: true));
        await _focus(tester, 'One');

        // Enter carries a carriage return. It is not searched, and it is
        // not kept in the run either: the letter after it is found.
        final enter = await tester.sendKeyEvent(
          LogicalKeyboardKey.enter,
          character: '\r',
        );
        expect(enter, isFalse);
        expect(await type(tester, 't'), isTrue);
        expect(_focused(), 'Two');
        await tester.pump(kRovingTypeaheadWindow * 2);

        await _focus(tester, 'One');
        final pasted = await tester.sendKeyEvent(
          LogicalKeyboardKey.keyT,
          character: 'th',
        );
        await tester.pump();
        expect(pasted, isFalse);
        expect(_focused(), 'One');
      },
    );

    testWidgets('Shift with Home or End is left alone', (tester) async {
      await tester.pumpWidget(_app(typeahead: true));
      await _focus(tester, 'Two');

      for (final key in [LogicalKeyboardKey.home, LogicalKeyboardKey.end]) {
        final _ = await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        final handled = await _press(tester, key);
        final _ = await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pump();

        expect(handled, isFalse);
        expect(_focused(), 'Two');
      }
    });

    testWidgets('a space starts no run, and belongs to one that is open', (
      tester,
    ) async {
      const labels = ['One', 'New tab', 'New window'];
      await tester.pumpWidget(_app(labels: labels, typeahead: true));
      await _focus(tester, 'One');

      // The space is left to whatever activates the item, and the letter
      // after it is searched alone.
      expect(await type(tester, ' '), isFalse);
      expect(await type(tester, 'n'), isTrue);
      expect(_focused(), 'New tab');
      await tester.pump(kRovingTypeaheadWindow * 2);

      for (final letter in 'new w'.split('')) {
        final _ = await type(tester, letter);
      }
      expect(_focused(), 'New window');
      await tester.pump(kRovingTypeaheadWindow * 2);
    });
  });

  testWidgets('the stop moves with the key, and does not wait for a frame', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tabStop: 1));
    await _focus(tester, 'Two');

    // No frame between the two keys.
    final _ = await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    final _ = await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    expect(_focused(), 'after');
  });

  testWidgets('a key that moves focus brings the item into view', (
    tester,
  ) async {
    const labels = ['One', 'Two', 'Three', 'Four', 'Five', 'Six'];
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        shortcuts: _shortcutsWithoutArrows,
        builder: (context, _) => Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: 100,
            child: SingleChildScrollView(
              controller: scroll,
              child: RovingFocusGroup(
                count: labels.length,
                axis: Axis.vertical,
                builder: (context, nodes) => Column(
                  children: [
                    for (final (index, label) in labels.indexed)
                      Focus(
                        focusNode: nodes[index],
                        child: SizedBox(height: 40, child: Text(label)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await _focus(tester, 'One');

    bool inView(String label) {
      final rect = tester.getRect(find.text(label));

      return rect.top >= 0 && rect.bottom <= 100;
    }

    for (final label in labels.skip(1)) {
      final _ = await _press(tester, LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_focused(), label);
      expect(inView(label), isTrue, reason: label);
    }
    expect(scroll.offset, greaterThan(0));

    // Back over the joined ends, and with Home and End.
    for (final (key, label) in [
      (LogicalKeyboardKey.arrowDown, 'One'),
      (LogicalKeyboardKey.end, 'Six'),
      (LogicalKeyboardKey.home, 'One'),
      (LogicalKeyboardKey.arrowUp, 'Six'),
      (LogicalKeyboardKey.arrowUp, 'Five'),
    ]) {
      final _ = await _press(tester, key);
      await tester.pump();
      expect(_focused(), label);
      expect(inView(label), isTrue, reason: label);
    }
  });

  testWidgets('Tab and Shift+Tab leave the group from any item', (
    tester,
  ) async {
    for (final tabStop in [0, 1, 2]) {
      for (final from in _kLabels) {
        await tester.pumpWidget(
          KeyedSubtree(
            key: UniqueKey(),
            child: _app(tabStop: tabStop),
          ),
        );
        await _focus(tester, from);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        expect(_focused(), 'after', reason: 'Tab from $from, stop $tabStop');

        await _focus(tester, from);
        final _ = await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        final _ = await _press(tester, LogicalKeyboardKey.tab);
        final _ = await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pump();
        expect(
          _focused(),
          'before',
          reason: 'Shift+Tab from $from, stop $tabStop',
        );
      }
    }
  });

  // The wrapper only listens for keys. With its own semantics it would put
  // an empty node between the items and what is around the group. That node
  // appears in a route, when the items sit in a container of their own, as
  // the tabs of a tab list do, next to a control that says something about
  // focus too.
  testWidgets('the group leaves the semantics tree as it is', (tester) async {
    final handle = tester.ensureSemantics();
    final ownNode = FocusNode();
    addTearDown(ownNode.dispose);
    Widget items(FocusNode node) => Semantics(
      container: true,
      label: 'inside',
      child: Focus(focusNode: node, child: const Text('item')),
    );
    Future<String> treeOf(Widget group) async {
      await tester.pumpWidget(
        material.MaterialApp(
          key: UniqueKey(),
          home: material.Scaffold(
            body: Column(
              children: [
                const Focus(child: Text('beside')),
                group,
              ],
            ),
          ),
        ),
      );

      return tester.binding.renderViews.single.debugSemantics!
          .toStringDeep()
          .replaceAll(RegExp(r'#\d+'), '#');
    }

    final plain = await treeOf(items(ownNode));
    final grouped = await treeOf(
      RovingFocusGroup(
        count: 1,
        builder: (context, nodes) => items(nodes.single),
      ),
    );

    expect(plain, contains('inside'));
    expect(grouped, plain);
    handle.dispose();
  });

  testWidgets('a key release and a key outside the group are not handled', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await _focus(tester, 'One');

    expect(
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight),
      isTrue,
    );
    expect(await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight), isFalse);
    expect(await _press(tester, LogicalKeyboardKey.keyA), isFalse);

    await _focus(tester, 'before');
    expect(await _press(tester, LogicalKeyboardKey.arrowRight), isFalse);
    expect(_focused(), 'before');
  });
  group('a controller', () {
    testWidgets('sends focus to the first and to the last item, and the stop '
        'goes with it', (tester) async {
      final controller = RovingFocusController();
      await tester.pumpWidget(_app(controller: controller));
      await _focus(tester, 'before');

      controller.focusEnd(last: true);
      await tester.pump();
      expect(_focused(), 'Three');
      expect(await _tabStops(tester), ['Three']);

      controller.focusEnd(last: false);
      await tester.pump();
      expect(_focused(), 'One');
      expect(await _tabStops(tester), ['One']);
    });

    testWidgets('steps over an item that is not enabled', (tester) async {
      final controller = RovingFocusController();
      await tester.pumpWidget(
        _app(controller: controller, disabled: {'One', 'Three'}),
      );

      controller.focusEnd(last: true);
      await tester.pump();
      expect(_focused(), 'Two');
      await _focus(tester, 'before');
      controller.focusEnd(last: false);
      await tester.pump();
      expect(_focused(), 'Two');
    });

    testWidgets('keeps a request for the group that takes it', (tester) async {
      final controller = RovingFocusController();
      await tester.pumpWidget(_app(controller: controller, withGroup: false));
      await _focus(tester, 'before');

      controller.focusEnd(last: true);
      await tester.pump();
      expect(_focused(), 'before');

      await tester.pumpWidget(_app(controller: controller));
      await tester.pump();
      expect(_focused(), 'Three');
    });

    testWidgets('answers a kept request once', (tester) async {
      final controller = RovingFocusController();
      await tester.pumpWidget(_app(controller: controller, withGroup: false));
      controller.focusEnd(last: true);
      await tester.pumpWidget(_app(controller: controller));
      await tester.pump();
      expect(_focused(), 'Three');

      // The group goes and another one takes the controller. Nothing is
      // asked of it.
      await tester.pumpWidget(_app(controller: controller, withGroup: false));
      await _focus(tester, 'before');
      await tester.pumpWidget(_app(controller: controller));
      await tester.pump();
      expect(_focused(), 'before');
    });

    testWidgets('once its group is gone, keeps a request for the next one', (
      tester,
    ) async {
      final controller = RovingFocusController();
      await tester.pumpWidget(_app(controller: controller));
      await tester.pumpWidget(_app(controller: controller, withGroup: false));
      await _focus(tester, 'before');

      controller.focusEnd(last: false);
      await tester.pump();
      expect(_focused(), 'before');

      await tester.pumpWidget(_app(controller: controller));
      await tester.pump();
      expect(_focused(), 'One');
    });

    testWidgets('brings the item it sends focus to into view', (tester) async {
      final controller = RovingFocusController();
      final labels = [for (var index = 0; index < 40; index++) 'Row $index'];
      Widget app({required bool withGroup}) => WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, _) => Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: 200,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const Focus(child: Text('before')),
                  if (withGroup)
                    RovingFocusGroup(
                      count: labels.length,
                      axis: Axis.vertical,
                      controller: controller,
                      builder: (context, nodes) => Column(
                        children: [
                          for (final (index, label) in labels.indexed)
                            Focus(
                              focusNode: nodes[index],
                              child: SizedBox(height: 40, child: Text(label)),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      bool visible(String label) {
        final rect = tester.getRect(find.text(label));

        return rect.top >= 0 && rect.bottom <= 200;
      }

      // Asked of a group that is there.
      await tester.pumpWidget(app(withGroup: true));
      expect(visible('Row 39'), isFalse);
      controller.focusEnd(last: true);
      await tester.pumpAndSettle();
      expect(_focused(), 'Row 39');
      expect(visible('Row 39'), isTrue);

      // Asked before the group is there.
      await tester.pumpWidget(app(withGroup: false));
      controller.focusEnd(last: true);
      await tester.pumpWidget(app(withGroup: true));
      await tester.pumpAndSettle();
      expect(_focused(), 'Row 39');
      expect(visible('Row 39'), isTrue);
    });

    testWidgets('a group that is given the controller later answers to it', (
      tester,
    ) async {
      final controller = RovingFocusController();
      await tester.pumpWidget(_app());
      await tester.pumpWidget(_app(controller: controller));

      controller.focusEnd(last: true);
      await tester.pump();
      expect(_focused(), 'Three');

      // And no longer once the controller is taken away.
      await tester.pumpWidget(_app());
      await _focus(tester, 'before');
      controller.focusEnd(last: false);
      await tester.pump();
      expect(_focused(), 'before');
    });
  });
}

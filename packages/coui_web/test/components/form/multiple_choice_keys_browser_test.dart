// The keys of `MultipleChoice`, pressed in a browser.
//
// The VM suite cannot dispatch a key: it pins the rendered tab stop and the
// roving markers in `multiple_choice_keyboard_test.dart`. This file runs the
// handlers themselves. It is a browser test, so `dart test` leaves it out
// unless a browser platform is asked for:
//
//     dart test -p chrome test/components/form/multiple_choice_keys_browser_test.dart
//
// The keys are synthetic `keydown` events dispatched on the focused option.
// What the browser itself does with a key (Tab, a shortcut of its own) is
// not run here.
@TestOn('browser')
library;

import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

const _labels = ['One', 'Two', 'Three'];

/// A group of three options that keeps its own value, the way a page does.
class _Host extends StatefulComponent {
  const _Host({
    required this.log,
    this.selected,
    this.allowUnselect = false,
    this.inert = false,
    this.enabled = true,
    this.id = 'group',
  });

  final List<String> log;
  final String? selected;
  final bool allowUnselect;

  /// No `onChanged`: the group reports nothing and its value never changes.
  final bool inert;
  final bool enabled;
  final String id;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late String? _value = component.selected;

  @override
  Component build(BuildContext context) => MultipleChoice<String>(
    id: component.id,
    options: [for (final label in _labels) (value: label, label: label)],
    value: _value,
    enabled: component.enabled,
    allowUnselect: component.allowUnselect,
    onChanged: component.inert
        ? null
        : (next) {
            component.log.add('selected $next');
            setState(() => _value = next);
          },
  );
}

Component _page(List<Component> groups, {bool rightToLeft = false}) => CoUIWeb(
  theme: .coui,
  child: div(attributes: {if (rightToLeft) 'dir': 'rtl'}, groups),
);

List<web.HTMLElement> _options(String id) {
  final found = web.document.querySelectorAll('#$id [role="radio"]');

  return [
    for (var index = 0; index < found.length; index += 1)
      found.item(index)! as web.HTMLElement,
  ];
}

/// The option of [id] that has focus, `-` when none has; then the checked
/// one; then the tab stops.
String _state(String id) {
  final options = _options(id);
  String named(bool Function(web.HTMLElement entry) test) {
    final hits = [
      for (final (index, option) in options.indexed)
        if (test(option)) _labels[index],
    ];

    return hits.isEmpty ? '-' : hits.join('+');
  }

  final active = web.document.activeElement;

  return 'focus ${named((o) => o == active)}, '
      'checked ${named((o) => o.getAttribute('aria-checked') == 'true')}, '
      'stop ${named((o) => o.getAttribute('tabindex') == '0')}';
}

/// Dispatches a `keydown` on the focused element, and says whether a
/// handler took it.
Future<bool> _press(
  String key, {
  bool shift = false,
  bool ctrl = false,
  bool alt = false,
  bool meta = false,
}) async {
  final event = web.KeyboardEvent(
    'keydown',
    web.KeyboardEventInit(
      key: key,
      bubbles: true,
      cancelable: true,
      shiftKey: shift,
      ctrlKey: ctrl,
      altKey: alt,
      metaKey: meta,
    ),
  );
  final _ = web.document.activeElement!.dispatchEvent(event);
  await pumpEventQueue();

  return event.defaultPrevented;
}

Future<void> _focus(String id, int index) async {
  _options(id)[index].focus();
  await pumpEventQueue();
}

void main() {
  testClient(
    'every arrow moves focus, wraps and selects; Home and End select the '
    'first and the last option',
    (tester) async {
      final log = <String>[];
      tester.pumpComponent(_page([_Host(log: log)]));
      await pumpEventQueue();
      expect(_state('group'), 'focus -, checked -, stop One');

      await _focus('group', 0);
      final seen = <String>[];
      for (final key in [
        'ArrowRight',
        'ArrowDown',
        'ArrowRight',
        'ArrowLeft',
        'ArrowUp',
        'Home',
        'End',
      ]) {
        final taken = await _press(key);
        seen.add('$key: ${_state('group')}${taken ? '' : ' (not taken)'}');
      }

      expect(seen, [
        'ArrowRight: focus Two, checked Two, stop Two',
        'ArrowDown: focus Three, checked Three, stop Three',
        'ArrowRight: focus One, checked One, stop One',
        'ArrowLeft: focus Three, checked Three, stop Three',
        'ArrowUp: focus Two, checked Two, stop Two',
        'Home: focus One, checked One, stop One',
        'End: focus Three, checked Three, stop Three',
      ]);
      expect(log, [
        'selected Two',
        'selected Three',
        'selected One',
        'selected Three',
        'selected Two',
        'selected One',
        'selected Three',
      ]);
    },
  );

  testClient('a key the group does not own is left alone', (tester) async {
    final log = <String>[];
    tester.pumpComponent(_page([_Host(log: log, selected: 'Two')]));
    await pumpEventQueue();
    await _focus('group', 1);

    expect(await _press('a'), isFalse);
    expect(await _press('PageDown'), isFalse);
    expect(_state('group'), 'focus Two, checked Two, stop Two');
    expect(log, isEmpty);
  });

  testClient(
    'with allowUnselect an arrow, Home or End never clears the selection, '
    'and a press, Enter or Space on the selected option does',
    (tester) async {
      final log = <String>[];
      tester.pumpComponent(
        _page([_Host(log: log, selected: 'Three', allowUnselect: true)]),
      );
      await pumpEventQueue();
      await _focus('group', 2);

      // End lands on the option that is selected already.
      expect(await _press('End'), isTrue);
      expect(log, isEmpty);
      expect(_state('group'), 'focus Three, checked Three, stop Three');

      // An arrow reaches the selected option only after it selected another.
      final _ = await _press('ArrowLeft');
      final _ = await _press('ArrowRight');
      expect(log, ['selected Two', 'selected Three']);
      log.clear();

      _options('group')[2].click();
      await pumpEventQueue();
      expect(log, ['selected null']);
      final _ = await _press('Enter');
      final _ = await _press('Enter');
      final _ = await _press(' ');
      final _ = await _press(' ');
      expect(log, [
        'selected null',
        'selected Three',
        'selected null',
        'selected Three',
        'selected null',
      ]);
    },
  );

  // The stop is taken from the value alone. With nothing selected it stays
  // on the first option while focus is on another one.
  testClient(
    'a group without onChanged moves focus and selects nothing, and its '
    'stop stays on the first option',
    (tester) async {
      final log = <String>[];
      tester.pumpComponent(_page([_Host(log: log, inert: true)]));
      await pumpEventQueue();
      await _focus('group', 0);

      expect(await _press('ArrowRight'), isTrue);
      expect(await _press('ArrowRight'), isTrue);
      expect(_state('group'), 'focus Three, checked -, stop One');
      expect(await _press('Home'), isTrue);
      expect(_state('group'), 'focus One, checked -, stop One');
      expect(log, isEmpty);
    },
  );

  testClient('a disabled group takes no key', (tester) async {
    final log = <String>[];
    tester.pumpComponent(
      _page([_Host(log: log, selected: 'Two', enabled: false)]),
    );
    await pumpEventQueue();
    // A disabled option cannot take focus. The key is sent to it directly.
    final event = web.KeyboardEvent(
      'keydown',
      web.KeyboardEventInit(key: 'ArrowRight', bubbles: true, cancelable: true),
    );
    final _ = _options('group')[1].dispatchEvent(event);
    await pumpEventQueue();

    expect(event.defaultPrevented, isFalse);
    expect(_state('group'), 'focus -, checked Two, stop -');
    expect(log, isEmpty);
  });

  // Flutter follows the reading direction here.
  testClient(
    'Right is the next option where the text runs right to left, too',
    (tester) async {
      final log = <String>[];
      tester.pumpComponent(_page([_Host(log: log)], rightToLeft: true));
      await pumpEventQueue();
      await _focus('group', 0);

      final _ = await _press('ArrowRight');
      expect(_state('group'), 'focus Two, checked Two, stop Two');
      final _ = await _press('ArrowLeft');
      expect(_state('group'), 'focus One, checked One, stop One');
    },
  );

  // Flutter leaves these to the application.
  testClient('an arrow pressed with a modifier moves and selects, too', (
    tester,
  ) async {
    final log = <String>[];
    tester.pumpComponent(_page([_Host(log: log)]));
    await pumpEventQueue();
    await _focus('group', 0);

    expect(await _press('ArrowRight', shift: true), isTrue);
    expect(await _press('ArrowRight', ctrl: true), isTrue);
    expect(await _press('ArrowRight', alt: true), isTrue);
    expect(await _press('ArrowRight', meta: true), isTrue);
    expect(log, [
      'selected Two',
      'selected Three',
      'selected One',
      'selected Two',
    ]);
  });

  testClient('a key in one group leaves another group alone', (tester) async {
    final first = <String>[];
    final second = <String>[];
    tester.pumpComponent(
      _page([
        _Host(log: first, selected: 'Two', id: 'first'),
        _Host(log: second, selected: 'Two', id: 'second'),
      ]),
    );
    await pumpEventQueue();
    await _focus('second', 1);

    final _ = await _press('ArrowRight');
    final _ = await _press('ArrowRight');
    expect(_state('second'), 'focus One, checked One, stop One');
    expect(_state('first'), 'focus -, checked Two, stop Two');
    expect(first, isEmpty);
    expect(second, ['selected Three', 'selected One']);
  });
}

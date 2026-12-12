// A Sortable whose rows place no handle, driven in a browser.
//
// The VM suite cannot dispatch a key or time a press against real pointer
// events: it pins the rendered tab stops in `sortable_handleless_test.dart`
// and the press tracker in `sortable_press_test.dart`. This file runs the
// handlers themselves. It is a browser test, so `dart test` leaves it out
// unless a browser platform is asked for:
//
//     dart test -p chrome test/components/form/sortable_rows_browser_test.dart
//
// The keys and pointers are synthetic events dispatched on the page; what the
// browser itself does with them (scrolling, its own menus) is not run here,
// only whether the list refuses it.
@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

const _items = ['Alpha', 'Bravo', 'Charlie'];

/// A three-row list that keeps its own order, the way a page does. Each row
/// holds a button of its own. Along [CoreSortableAxis.horizontal] the rows
/// stand side by side, like a row of swatches.
class _Host extends StatefulComponent {
  const _Host({
    required this.log,
    this.handles = false,
    this.dragActivation = CoreSortableDragActivation.immediate,
    this.axis = CoreSortableContract.defaultAxis,
  });

  final List<String> log;
  final bool handles;
  final CoreSortableDragActivation dragActivation;
  final CoreSortableAxis axis;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  List<String> _order = _items;

  @override
  Component build(BuildContext context) => div(
    styles: Styles(
      raw: {'width': component.axis == .horizontal ? '720px' : '320px'},
    ),
    [
      Sortable(
        id: 'list',
        axis: component.axis,
        itemCount: _order.length,
        dragActivation: component.dragActivation,
        onReorderStart: (index) => component.log.add('start $index'),
        onReorderEnd: (index) => component.log.add('end $index'),
        onReorder: (from, to) {
          component.log.add('reorder $from $to');
          setState(() {
            final next = [..._order];
            next.insert(to, next.removeAt(from));
            _order = next;
          });
        },
        itemBuilder: (index, handle, remove) => div(
          [
            if (component.handles) handle,
            span([Text(_order[index])], classes: 'flex-1'),
            button(
              [Text('Open ${_order[index]}')],
              attributes: {'data-open': _order[index]},
              events: {
                'keydown': (_) => component.log.add('key on Open'),
              },
            ),
          ],
          classes: 'flex flex-1 items-center gap-2',
        ),
      ),
    ],
  );
}

/// The page. The app's own document-wide `contextmenu` block is off, so a
/// refused menu is the list's doing.
Component _page(_Host host) =>
    CoUIWeb(theme: .coui, disableBrowserContextMenu: false, child: host);

web.HTMLElement _row(int index) =>
    web.document.querySelector('#list [role="listitem"][data-index="$index"]')!
        as web.HTMLElement;

web.HTMLElement _open(String item) =>
    web.document.querySelector('[data-open="$item"]')! as web.HTMLElement;

/// Which row has focus, by its position — `-` for none, `content` when the
/// focus is inside a row rather than on it.
String _focused() {
  final active = web.document.activeElement;
  for (var index = 0; index < _items.length; index += 1) {
    final row = _row(index);
    if (row == active) return 'row $index';
    if (active != null && row.contains(active)) return 'content';
  }

  return '-';
}

/// Dispatches a `keydown` on the focused element, and says whether a
/// handler took it.
Future<bool> _press(String key) async {
  final event = web.KeyboardEvent(
    'keydown',
    web.KeyboardEventInit(key: key, bubbles: true, cancelable: true),
  );
  final _ = web.document.activeElement!.dispatchEvent(event);
  await _settle();

  return event.defaultPrevented;
}

/// Lets the list's frame callbacks, its commit hold and the engine's
/// listeners run.
Future<void> _settle() async {
  await pumpEventQueue();
  await Future<void>.delayed(const Duration(milliseconds: 80));
  await pumpEventQueue();
}

({double x, double y}) _centerOf(web.Element element) {
  final rect = element.getBoundingClientRect();

  return (x: rect.left + rect.width / 2, y: rect.top + rect.height / 2);
}

web.PointerEvent _pointer(String type, double x, double y) => web.PointerEvent(
  type,
  web.PointerEventInit(
    pointerId: 7,
    pointerType: 'mouse',
    isPrimary: true,
    button: type == 'pointermove' ? -1 : 0,
    buttons: type == 'pointerup' ? 0 : 1,
    clientX: x.round(),
    clientY: y.round(),
    bubbles: true,
    cancelable: true,
  ),
);

/// Dispatches [type] on [target], and says whether a handler refused the
/// browser's own answer to it.
bool _refused(web.EventTarget target, String type) {
  final event = web.Event(
    type,
    web.EventInit(bubbles: true, cancelable: true),
  );
  final _ = target.dispatchEvent(event);

  return event.defaultPrevented;
}

void main() {
  group('Sortable row without a handle, keys', () {
    testClient('the row is a tab stop that picks up, moves and drops with '
        'the keys, and focus follows the item', (tester) async {
      final log = <String>[];
      tester.pumpComponent(_page(_Host(log: log)));
      await _settle();

      _row(0).focus();
      await _settle();
      expect(_focused(), 'row 0');

      expect(await _press(' '), isTrue);
      expect(await _press('ArrowDown'), isTrue);
      expect(await _press('ArrowDown'), isTrue);
      expect(await _press(' '), isTrue);

      expect(log, ['start 0', 'reorder 0 2', 'end 2']);
      expect(_focused(), 'row 2');
      expect(_row(2).textContent, contains('Alpha'));
    });

    testClient('Escape puts the item back where it started', (tester) async {
      final log = <String>[];
      tester.pumpComponent(_page(_Host(log: log)));
      await _settle();

      _row(1).focus();
      await _settle();
      await _press('Enter');
      await _press('ArrowUp');
      expect(await _press('Escape'), isTrue);

      expect(log, ['start 1', 'end 1']);
      expect(_focused(), 'row 1');
    });

    testClient('a key pressed on the content is the content’s', (
      tester,
    ) async {
      final log = <String>[];
      tester.pumpComponent(_page(_Host(log: log)));
      await _settle();

      _open('Alpha').focus();
      await _settle();
      expect(_focused(), 'content');

      expect(await _press(' '), isFalse);
      expect(await _press('ArrowDown'), isFalse);
      expect(log, ['key on Open', 'key on Open']);
    });

    testClient('moving focus into the row’s content puts the item back', (
      tester,
    ) async {
      final log = <String>[];
      tester.pumpComponent(_page(_Host(log: log)));
      await _settle();

      _row(0).focus();
      await _settle();
      await _press(' ');
      await _press('ArrowDown');
      _open('Alpha').focus();
      await _settle();

      expect(log, ['start 0', 'end 0']);
    });

    testClient('a handle of a list just drawn picks up with the keys before '
        'anything has pressed it', (tester) async {
      final log = <String>[];
      tester.pumpComponent(_page(_Host(log: log, handles: true)));
      await _settle();

      (web.document.querySelector('[data-sortable-handle]')! as web.HTMLElement)
          .focus();
      await _settle();
      expect(await _press(' '), isTrue);
      await _press('ArrowDown');
      await _press(' ');

      expect(log, ['start 0', 'reorder 0 1', 'end 1']);
    });

    testClient('a row whose handle is placed is not a tab stop', (
      tester,
    ) async {
      final log = <String>[];
      tester.pumpComponent(_page(_Host(log: log, handles: true)));
      await _settle();

      expect(_row(0).getAttribute('tabindex'), isNull);
      expect(
        web.document.querySelectorAll('[data-sortable-handle]').length,
        3,
      );
    });
  });

  group('Sortable dragActivation: longPress, pointer', () {
    testClient('a press that rests lifts the item, the same pointer carries '
        'it, and the release is no click', (tester) async {
      final log = <String>[];
      tester.pumpComponent(
        _page(_Host(log: log, dragActivation: .longPress)),
      );
      await _settle();

      final from = _centerOf(_row(0));
      // Past the middle of the last row: the list lands an item on a row
      // only once its centre has gone beyond that row's centre.
      final last = _centerOf(_row(2));
      final to = (x: last.x, y: last.y + 10);
      final _ = _row(0).dispatchEvent(
        _pointer('pointerdown', from.x, from.y),
      );
      // While the press rests, the browser's own answer to it is refused.
      expect(_refused(_row(0), 'contextmenu'), isTrue);
      await Future<void>.delayed(
        CoreSortableContract.longPressDelay + const Duration(milliseconds: 150),
      );
      expect(log, ['start 0']);

      web.document.dispatchEvent(_pointer('pointermove', to.x, to.y));
      await _settle();

      // The release's click — dispatched in the same task, as the browser
      // does — never reaches the page.
      final clicks = <String>[];
      void onClick(web.Event _) => clicks.add('click');
      final listener = onClick.toJS;
      web.document.addEventListener('click', listener);
      web.document.dispatchEvent(_pointer('pointerup', to.x, to.y));
      final click = web.MouseEvent(
        'click',
        web.MouseEventInit(bubbles: true, cancelable: true),
      );
      final _ = _row(0).dispatchEvent(click);
      web.document.removeEventListener('click', listener);
      expect(click.defaultPrevented, isTrue);
      expect(clicks, isEmpty);

      await _settle();
      expect(log, ['start 0', 'reorder 0 2', 'end 2']);
    });

    testClient('a row of swatches: a press that rests lifts one and the same '
        'pointer carries it along the row', (tester) async {
      final log = <String>[];
      tester.pumpComponent(
        _page(_Host(log: log, axis: .horizontal, dragActivation: .longPress)),
      );
      await _settle();

      final from = _centerOf(_row(0));
      // Past the middle of the last swatch, as in the vertical list.
      final last = _centerOf(_row(2));
      final to = (x: last.x + 10, y: last.y);
      final _ = _row(0).dispatchEvent(
        _pointer('pointerdown', from.x, from.y),
      );
      await Future<void>.delayed(
        CoreSortableContract.longPressDelay + const Duration(milliseconds: 150),
      );
      expect(log, ['start 0']);

      web.document.dispatchEvent(_pointer('pointermove', to.x, to.y));
      await _settle();
      web.document.dispatchEvent(_pointer('pointerup', to.x, to.y));
      await _settle();

      expect(log, ['start 0', 'reorder 0 2', 'end 2']);
    });

    testClient('a press let go before the delay is a tap: nothing lifts and '
        'its click arrives', (tester) async {
      final log = <String>[];
      tester.pumpComponent(
        _page(_Host(log: log, dragActivation: .longPress)),
      );
      await _settle();

      final at = _centerOf(_row(1));
      final _ = _row(1).dispatchEvent(_pointer('pointerdown', at.x, at.y));
      await Future<void>.delayed(const Duration(milliseconds: 120));
      web.document.dispatchEvent(_pointer('pointerup', at.x, at.y));
      await Future<void>.delayed(CoreSortableContract.longPressDelay);

      expect(log, isEmpty);
      final click = web.MouseEvent(
        'click',
        web.MouseEventInit(bubbles: true, cancelable: true),
      );
      final _ = _row(1).dispatchEvent(click);
      expect(click.defaultPrevented, isFalse);
      // And the page's own answers to a press are its own again.
      expect(_refused(_row(1), 'contextmenu'), isFalse);
    });

    testClient('a press that travels first is not held: nothing lifts', (
      tester,
    ) async {
      final log = <String>[];
      tester.pumpComponent(
        _page(_Host(log: log, dragActivation: .longPress)),
      );
      await _settle();

      final at = _centerOf(_row(0));
      final _ = _row(0).dispatchEvent(_pointer('pointerdown', at.x, at.y));
      web.document.dispatchEvent(_pointer('pointermove', at.x, at.y + 30));
      await Future<void>.delayed(
        CoreSortableContract.longPressDelay + const Duration(milliseconds: 150),
      );
      web.document.dispatchEvent(_pointer('pointermove', at.x, at.y + 120));
      web.document.dispatchEvent(_pointer('pointerup', at.x, at.y + 120));
      await _settle();

      expect(log, isEmpty);
    });

    testClient('a press beside a handle is not timed', (tester) async {
      final log = <String>[];
      tester.pumpComponent(
        _page(_Host(log: log, handles: true, dragActivation: .longPress)),
      );
      await _settle();

      final label = web.document.querySelector(
        '#list [data-index="0"] span.flex-1',
      )!;
      final at = _centerOf(label);
      final _ = label.dispatchEvent(_pointer('pointerdown', at.x, at.y));
      // The content keeps its own menu.
      expect(_refused(label, 'contextmenu'), isFalse);
      await Future<void>.delayed(
        CoreSortableContract.longPressDelay + const Duration(milliseconds: 150),
      );
      web.document.dispatchEvent(_pointer('pointerup', at.x, at.y));
      await _settle();

      expect(log, isEmpty);
    });
  });
}

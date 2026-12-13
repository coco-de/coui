// A Sortable with a `trailing` cell, driven in a browser.
//
// The VM suite cannot dispatch a key or lay the rows out: it pins the cell's
// markup and the engine's view of it in `sortable_trailing_test.dart`. This
// file runs the keys and a pointer against the laid-out list. It is a
// browser test, so `dart test` leaves it out unless a browser platform is
// asked for:
//
//     dart test -p chrome test/components/form/sortable_trailing_browser_test.dart
//
// The keys and pointers are synthetic events dispatched on the page; what
// the browser itself does with them (Tab's own focus walk, scrolling) is not
// run here. The page loads no utility stylesheet, so only a vertical list —
// block flow, one row under the next — is laid out the way a real page lays
// it out; the other axes' markup is pinned in the VM suite.
@TestOn('browser')
library;

import 'dart:async';

import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

const _items = ['Alpha', 'Bravo', 'Charlie'];

/// A three-item vertical list that keeps its own order, the way a page
/// does, with an "Add" button after the last item.
class _Host extends StatefulComponent {
  const _Host({
    required this.log,
    this.dragActivation = CoreSortableDragActivation.immediate,
  });

  final List<String> log;
  final CoreSortableDragActivation dragActivation;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  List<String> _order = _items;

  @override
  Component build(BuildContext context) => div(
    styles: const Styles(raw: {'width': '320px'}),
    [
      Sortable(
        id: 'list',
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
            // A long press lifts the row itself, so that list places none.
            if (component.dragActivation == .immediate) handle,
            span([Text(_order[index])], classes: 'flex-1'),
          ],
          classes: 'flex flex-1 items-center gap-2',
        ),
        trailing: button(
          const [Text('Add')],
          attributes: const {'data-add': ''},
          events: {'keydown': (_) => component.log.add('key on Add')},
        ),
      ),
    ],
  );
}

Component _page(_Host host) => CoUIWeb(theme: .coui, child: host);

web.HTMLElement _row(int index) =>
    web.document.querySelector('#list [role="listitem"][data-index="$index"]')!
        as web.HTMLElement;

web.HTMLElement _handleOf(int index) =>
    _row(index).querySelector('[data-sortable-handle]')! as web.HTMLElement;

web.HTMLElement _cell() =>
    web.document.querySelector('#list > [data-sortable-trailing]')!
        as web.HTMLElement;

web.HTMLElement _add() =>
    web.document.querySelector('[data-add]')! as web.HTMLElement;

/// What the live regions on the page say now, without the zero-width space
/// a repeated sentence carries.
String _said() {
  final regions = web.document.querySelectorAll('[aria-live="polite"]');
  final sentences = <String>[
    for (var index = 0; index < regions.length; index += 1)
      regions.item(index)?.textContent ?? '',
  ];

  return sentences.join(' ').replaceAll('​', '').trim();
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

({double left, double top, double width, double height}) _boxOf(
  web.Element element,
) {
  final rect = element.getBoundingClientRect();

  return (
    left: rect.left,
    top: rect.top,
    width: rect.width,
    height: rect.height,
  );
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

/// Picks up the item at [index] with the keys, presses [keys], drops it,
/// and returns what was said after each step.
Future<List<String>> _carry(int index, List<String> keys) async {
  _handleOf(index).focus();
  await _settle();
  final said = <String>[];
  for (final key in [' ', ...keys, ' ']) {
    final _ = await _press(key);
    said.add(_said());
  }

  return said;
}

void main() {
  group('Sortable trailing, keys', () {
    testClient('End carries an item to the last item, and what is said '
        'counts the items only', (tester) async {
      final log = <String>[];
      tester.pumpComponent(_page(_Host(log: log)));
      await _settle();

      final said = await _carry(0, ['End']);

      expect(said, [
        contains('item 1 of 3'),
        contains('position 3 of 3'),
        contains('position 3 of 3'),
      ]);
      expect(log, ['start 0', 'reorder 0 2', 'end 2']);
      expect(_row(2).textContent, contains('Alpha'));
      // The cell still follows every item.
      for (var index = 0; index < _items.length; index += 1) {
        expect(
          _row(index).compareDocumentPosition(_cell()) &
              web.Node.DOCUMENT_POSITION_FOLLOWING,
          isNonZero,
        );
      }
    });

    testClient('an arrow past the last item stays on it', (tester) async {
      final log = <String>[];
      tester.pumpComponent(_page(_Host(log: log)));
      await _settle();

      final said = await _carry(2, ['ArrowDown']);

      expect(said.first, contains('item 3 of 3'));
      expect(said.join(' '), isNot(contains('of 4')));
      expect(log, ['start 2', 'end 2']);
    });

    testClient('a key pressed on the cell’s content is the content’s', (
      tester,
    ) async {
      final log = <String>[];
      tester.pumpComponent(_page(_Host(log: log)));
      await _settle();

      _add().focus();
      await _settle();
      expect(web.document.activeElement, _add());

      expect(await _press(' '), isFalse);
      expect(await _press('ArrowUp'), isFalse);
      expect(await _press('End'), isFalse);
      expect(log, ['key on Add', 'key on Add', 'key on Add']);
    });
  });

  group('Sortable trailing, pointer', () {
    testClient('an item carried over the cell lands on the last item, and '
        'the cell stays where it was', (tester) async {
      final log = <String>[];
      tester.pumpComponent(_page(_Host(log: log, dragActivation: .longPress)));
      await _settle();

      final resting = _boxOf(_cell());
      final from = _centerOf(_row(0));
      final over = _centerOf(_cell());
      final _ = _row(0).dispatchEvent(_pointer('pointerdown', from.x, from.y));
      await Future<void>.delayed(
        CoreSortableContract.longPressDelay + const Duration(milliseconds: 150),
      );
      expect(log, ['start 0']);

      web.document.dispatchEvent(_pointer('pointermove', over.x, over.y));
      await _settle();
      // The rows open the gap; the cell is not one of them.
      expect(_boxOf(_cell()), resting);
      expect(_cell().getAttribute('style'), isNull);

      web.document.dispatchEvent(_pointer('pointerup', over.x, over.y));
      await _settle();

      expect(log, ['start 0', 'reorder 0 2', 'end 2']);
      expect(_boxOf(_cell()), resting);
    });
  });
}

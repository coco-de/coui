// A ContextMenu that docks beside its child (`anchor:
// CoreContextMenuAnchor.child`), driven in a browser.
//
// The VM suite pins the arithmetic between what the positioner measures and
// the rule (`context_menu_dock_test.dart`). This file runs the page: the child
// measured where the browser laid it out, the positioner placing the panel at
// the origin the dock gives, for a right click and for the controller, against
// the end edge of the window, in right-to-left text and through a scroll. It
// is a browser test, so `dart test` leaves it out unless a browser platform is
// asked for:
//
//     dart test -p chrome test/components/menu/context_menu_dock_browser_test.dart
@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

const double _gap = CoreContextMenuStyle.defaultMenuOffset;

/// A page with one card at [left] (or [right]) and [top] of the document,
/// 168 by 200, that opens [anchor]'s menu.
Component _page({
  required CoreContextMenuAnchor anchor,
  PopoverController? controller,
  String left = '300px',
  String? right,
  String top = '152px',
  bool rtl = false,
  bool lift = false,
}) => CoUIWeb(
  theme: .coui,
  disableBrowserContextMenu: false,
  child: div(
    [
      div(
        [
          ContextMenu(
            anchor: anchor,
            controller: controller,
            liftChild: lift,
            items: [
              for (final row in ['Copy', 'Rename', 'Delete'])
                CoreMenuItem<Component>.action(row, onPressed: () {}),
            ],
            child: const div(
              [Text('card')],
              id: 'card',
              styles: Styles(raw: {'width': '168px', 'height': '200px'}),
            ),
          ),
        ],
        styles: Styles(
          raw: {
            'position': 'absolute',
            'top': top,
            if (right == null) 'left': left else 'right': right,
          },
        ),
      ),
      // Room to scroll the card by.
      const div([], styles: Styles(raw: {'height': '3000px'})),
    ],
    attributes: {if (rtl) 'dir': 'rtl'},
  ),
);

/// Lets the menu's frames, the positioner's measuring and the entrance run.
Future<void> _settle() async {
  for (var i = 0; i < 4; i++) {
    await pumpEventQueue();
    await Future<void>.delayed(const Duration(milliseconds: 60));
  }
}

web.DOMRect _rect(String selector) =>
    web.document.querySelector(selector)!.getBoundingClientRect();

web.DOMRect _card() => _rect('#card');

web.DOMRect _panel() => _rect('[id^="co-context-menu-panel-"]');

void _rightClick(double x, double y) {
  final _ = web.document
      .querySelector('#card')!
      .dispatchEvent(
        web.MouseEvent(
          'contextmenu',
          web.MouseEventInit(
            clientX: x.round(),
            clientY: y.round(),
            button: 2,
            bubbles: true,
            cancelable: true,
          ),
        ),
      );
}

Future<void> _escape() async {
  final _ = web.document.dispatchEvent(
    web.KeyboardEvent(
      'keydown',
      web.KeyboardEventInit(key: 'Escape', bubbles: true, cancelable: true),
    ),
  );
  await _settle();
}

void main() {
  setUp(() => web.window.scrollTo(0.toJS, 0));

  group('a docked ContextMenu in a browser', () {
    testClient('a right click docks the panel the gap after the card', (
      tester,
    ) async {
      tester.pumpComponent(_page(anchor: .child));
      await _settle();
      final card = _card();

      _rightClick(card.left + 10, card.top + 10);
      await _settle();
      expect(_panel().left, closeTo(card.right + _gap, 0.5));
      expect(_panel().top, closeTo(card.top, 0.5));
      await _escape();

      // Anywhere on the card: the same place.
      _rightClick(card.right - 10, card.bottom - 10);
      await _settle();
      expect(_panel().left, closeTo(card.right + _gap, 0.5));
      expect(_panel().top, closeTo(card.top, 0.5));
      await _escape();
    });

    testClient('the controller docks it the same way', (tester) async {
      final controller = PopoverController();
      tester.pumpComponent(_page(anchor: .child, controller: controller));
      await _settle();
      final card = _card();

      controller.show();
      await _settle();
      expect(_panel().left, closeTo(card.right + _gap, 0.5));
      expect(_panel().top, closeTo(card.top, 0.5));
      controller.close();
      await _settle();
    });

    testClient('against the end edge of the window it docks on the start '
        'side', (tester) async {
      tester.pumpComponent(_page(anchor: .child, right: '20px'));
      await _settle();
      final card = _card();

      _rightClick(card.left + 10, card.top + 10);
      await _settle();
      expect(_panel().right, closeTo(card.left - _gap, 0.5));
      expect(_panel().top, closeTo(card.top, 0.5));
      await _escape();
    });

    testClient('in right-to-left text the end is the left', (tester) async {
      tester.pumpComponent(_page(anchor: .child, rtl: true));
      await _settle();
      final card = _card();

      _rightClick(card.left + 10, card.top + 10);
      await _settle();
      expect(_panel().right, closeTo(card.left - _gap, 0.5));
      expect(_panel().top, closeTo(card.top, 0.5));
      await _escape();
    });

    testClient('the panel follows the card through a scroll', (tester) async {
      tester.pumpComponent(_page(anchor: .child));
      await _settle();
      final card = _card();
      _rightClick(card.left + 10, card.top + 10);
      await _settle();

      web.window.scrollTo(0.toJS, 60);
      await _settle();
      final moved = _card();
      expect(moved.top, closeTo(card.top - 60, 0.5));
      expect(_panel().left, closeTo(moved.right + _gap, 0.5));
      expect(_panel().top, closeTo(moved.top, 0.5));
      await _escape();
    });

    testClient('a lifted card has the panel beside its copy', (tester) async {
      tester.pumpComponent(_page(anchor: .child, lift: true));
      await _settle();
      final card = _card();

      _rightClick(card.left + 10, card.top + 10);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await _settle();
      // The copy is 1.04 times the card, about its centre.
      final growth = card.width * (CoreContextMenuStyle.defaultLiftScale - 1);
      expect(_panel().left, closeTo(card.right + growth / 2 + _gap, 0.5));
      await _escape();
    });

    testClient('the default still opens at the pointer', (tester) async {
      // The page has no Tailwind build, and the pointer's 1×1 anchor is put
      // at the pointer by the `absolute` utility: this test gives that one
      // rule by hand. (The docked panel above needs none — the dock measures
      // the card itself.)
      final style = web.document.createElement('style')
        ..textContent = '.absolute { position: absolute; }';
      final _ = web.document.head!.appendChild(style);
      // An interop member cannot be torn off.
      void removeStyle() => style.remove();
      addTearDown(removeStyle);
      tester.pumpComponent(_page(anchor: .pointer));
      await _settle();
      final card = _card();

      final x = card.left + 60;
      final y = card.top + 50;
      _rightClick(x, y);
      await _settle();
      // Below the 1×1 anchor, start-aligned with it: one pixel under the
      // pointer.
      expect(_panel().left, closeTo(x.roundToDouble(), 0.5));
      expect(_panel().top, closeTo(y.roundToDouble() + 1, 0.5));
      await _escape();
    });
  });
}

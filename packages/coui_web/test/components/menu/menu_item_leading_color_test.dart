// #280 — a colour stated on the leading slot seats the caller's glyph in a
// box carrying that colour and the ink marker, so an ink the row states for
// its active fill reaches it as it reaches the label. A selected or inert
// row gives the seat its own foreground. No colour keeps the glyph straight
// in the row, as before. The Flutter twin asserts the same states
// (`coui_flutter/test/components/menu/menu_item_leading_color_test.dart`).
//
// #293 — the colour is a neutral row's only: a critical row reads none, so
// its glyph sits straight in the row on the tone's foreground (and takes
// the row's selected / disabled / active ink with it).
import 'package:coui_web/coui_web.dart';
import 'package:html/dom.dart' as html;
import 'package:jaspr_test/server_test.dart';

Component _host(Component child) => CoUIWeb(theme: .coui, child: child);

/// [_host] under a theme that states the leading colour for every row.
Component _themedHost(Component child) => CoUIWeb(
  theme: ThemeData.coui.copyWith(
    coreComponentTheme: const CoreComponentTheme(
      menuItem: CoreMenuItemTheme(style: _kMuted),
    ),
  ),
  child: child,
);

/// The caller's glyph — a bare element, so the test finds it whatever
/// `Icon` renders.
Component _glyph() => const Component.element(
  tag: 'i',
  attributes: {'data-glyph': 'leading'},
);

const CoreMenuItemStyle _kMuted = CoreMenuItemStyle(
  leadingIconStyle: CoreIconStyle(
    color: CoreColor.onSurfaceVariant,
  ),
);

html.Element _glyphIn(DocumentResponse response) =>
    response.document!.querySelector('[data-glyph="leading"]')!;

void main() {
  group('MenuItem leading colour (#280)', () {
    testServer('no colour: the glyph sits straight in the row', (
      tester,
    ) async {
      tester.pumpComponent(
        _host(
          MenuItem(
            label: const Text('Copy'),
            leading: _glyph(),
            onPressed: () {},
          ),
        ),
      );
      final response = await tester.request('/');
      final glyph = _glyphIn(response);

      expect(glyph.parent!.attributes['role'], 'menuitem');
      expect(
        response.document!.querySelectorAll('.co-menu-item-ink').length,
        1,
        reason: 'only the label carries the ink marker',
      );
    });

    testServer('a stated colour seats the glyph in a box that carries it', (
      tester,
    ) async {
      tester.pumpComponent(
        _host(
          MenuItem(
            label: const Text('Copy'),
            leading: _glyph(),
            menuItemStyle: _kMuted,
            onPressed: () {},
          ),
        ),
      );
      final response = await tester.request('/');
      final seat = _glyphIn(response).parent!;
      final row = response.document!.querySelector('[role="menuitem"]')!;

      expect(seat.parent, row);
      expect(seat.classes, contains('co-menu-item-ink'));
      expect(seat.classes, contains('text-on-surface-variant'));
      // The row keeps its own foreground for the label.
      expect(row.classes, contains('text-on-surface'));
      expect(row.classes, isNot(contains('text-on-surface-variant')));
    });

    testServer('a selected row gives the seat the selected foreground', (
      tester,
    ) async {
      tester.pumpComponent(
        _host(
          MenuItem(
            label: const Text('Copy'),
            leading: _glyph(),
            selected: true,
            menuItemStyle: _kMuted,
            onPressed: () {},
          ),
        ),
      );
      final seat = _glyphIn(await tester.request('/')).parent!;

      expect(seat.classes, contains('text-on-surface'));
      expect(seat.classes, isNot(contains('text-on-surface-variant')));
    });

    testServer('an inert row gives the seat the disabled foreground', (
      tester,
    ) async {
      tester.pumpComponent(
        _host(
          MenuItem(
            label: const Text('Copy'),
            leading: _glyph(),
            menuItemStyle: _kMuted,
          ),
        ),
      );
      final seat = _glyphIn(await tester.request('/')).parent!;

      expect(seat.classes, contains('text-disabled-content'));
      expect(seat.classes, isNot(contains('text-on-surface-variant')));
    });

    testServer('an ink the row states for its active fill reaches the seat', (
      tester,
    ) async {
      tester.pumpComponent(
        _host(
          MenuItem(
            label: const Text('Copy'),
            leading: _glyph(),
            menuItemStyle: _kMuted.copyWith(
              hoverBackgroundColor: CoreColor.surfaceContainer,
              activeForegroundColor: CoreColor.primary,
            ),
            onPressed: () {},
          ),
        ),
      );
      final response = await tester.request('/');
      final css = response.document!
          .querySelectorAll('style')
          .map((e) => e.text)
          .join();
      final row = response.document!.querySelector('[role="menuitem"]')!;
      final scopeClass = row.classes.singleWhere(
        (name) =>
            name.startsWith('co-menu-item-') && name != 'co-menu-item-row',
      );

      expect(_glyphIn(response).parent!.classes, contains('co-menu-item-ink'));
      expect(css, contains('.$scopeClass:hover .co-menu-item-ink'));
      expect(css, contains('color:rgb(var(--coui-primary))'));
    });
  });

  group('a critical row reads no stated leading colour (#293)', () {
    testServer('a themed colour seats a neutral row, not a critical one', (
      tester,
    ) async {
      tester.pumpComponent(
        _themedHost(
          Component.fragment([
            MenuItem(
              label: const Text('Copy'),
              leading: const Component.element(
                tag: 'i',
                attributes: {'data-glyph': 'neutral'},
              ),
              onPressed: () {},
            ),
            MenuItem(
              label: const Text('Delete'),
              tone: CoreMenuItemTone.critical,
              leading: _glyph(),
              onPressed: () {},
            ),
          ]),
        ),
      );
      final response = await tester.request('/');
      final neutralSeat = response.document!
          .querySelector('[data-glyph="neutral"]')!
          .parent!;
      final critical = _glyphIn(response).parent!;

      expect(neutralSeat.classes, contains('text-on-surface-variant'));
      expect(critical.attributes['role'], 'menuitem');
      expect(critical.classes, contains('text-error'));
      expect(critical.classes, isNot(contains('text-on-surface-variant')));
    });

    testServer('an instance colour does not seat a critical row either', (
      tester,
    ) async {
      tester.pumpComponent(
        _host(
          MenuItem(
            label: const Text('Delete'),
            tone: CoreMenuItemTone.critical,
            leading: _glyph(),
            menuItemStyle: _kMuted,
            onPressed: () {},
          ),
        ),
      );
      final response = await tester.request('/');
      final row = _glyphIn(response).parent!;

      expect(row.attributes['role'], 'menuitem');
      expect(row.classes, contains('text-error'));
      expect(
        response.document!.querySelectorAll('.text-on-surface-variant'),
        isEmpty,
      );
    });

    testServer('an inert critical row draws the glyph in the disabled '
        'foreground', (tester) async {
      tester.pumpComponent(
        _themedHost(
          MenuItem(
            label: const Text('Delete'),
            tone: CoreMenuItemTone.critical,
            leading: _glyph(),
          ),
        ),
      );
      final row = _glyphIn(await tester.request('/')).parent!;

      expect(row.attributes['role'], 'menuitem');
      expect(row.classes, contains('text-disabled-content'));
    });

    testServer('an ink the row states for its active fill reaches the glyph '
        'through the row', (tester) async {
      tester.pumpComponent(
        _themedHost(
          MenuItem(
            label: const Text('Delete'),
            tone: CoreMenuItemTone.critical,
            leading: _glyph(),
            menuItemStyle: const CoreMenuItemStyle(
              activeForegroundColor: CoreColor.primary,
            ),
            onPressed: () {},
          ),
        ),
      );
      final response = await tester.request('/');
      final css = response.document!
          .querySelectorAll('style')
          .map((e) => e.text)
          .join();
      final row = _glyphIn(response).parent!;
      final scopeClass = row.classes.singleWhere(
        (name) =>
            name.startsWith('co-menu-item-') && name != 'co-menu-item-row',
      );

      expect(row.attributes['role'], 'menuitem');
      expect(css, contains('.$scopeClass:hover,'));
      expect(css, contains('color:rgb(var(--coui-primary))'));
    });
  });
}

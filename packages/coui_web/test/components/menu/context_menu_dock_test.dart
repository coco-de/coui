// A ContextMenu with `anchor: CoreContextMenuAnchor.child` docks its panel
// beside its child instead of opening it at the pointer. Where is one rule in
// Core (`CoreContextMenuDock`), pinned by the shared table
// (`context_menu_dock_vectors.json`) that the Core test replays on the rule.
//
// What a VM can pin is the Web half's arithmetic: the table replayed through
// `dockContextMenuPanel`, which turns what the overlay positioner measured
// (the panel's size, the viewport and its padding) and the child's box into
// the origin the positioner is given; that this origin is what the panel's
// wrapper is written at; the gap the resolver settles; that the option
// changes no markup, so a default menu renders exactly as before; and the
// contract. What it cannot is the page measuring the child: that is the
// browser test beside this one (`context_menu_dock_browser_test.dart`).
import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart';
import 'package:coui_web/src/components/menu/context_menu/context_menu_dock.dart';
import 'package:jaspr_test/server_test.dart';

const String _kVectorsPath =
    '../coui_core/test/fixtures/context_menu_dock_vectors.json';

List<double> _numbers(Object? value) =>
    (value! as List).cast<num>().map((v) => v.toDouble()).toList();

List<Map<String, Object?>> _list(Object? value) =>
    (value! as List).cast<Map<String, Object?>>();

/// A viewport of the size and padding that leave [room] — the room the
/// positioner keeps panels in — with an 8 px margin on the far sides.
OverlayViewport _viewportLeaving(List<double> room) => OverlayViewport(
  width: room[2] + 8,
  height: room[3] + 8,
  paddingLeft: room[0],
  paddingTop: room[1],
  paddingRight: 8,
  paddingBottom: 8,
);

Map<String, String> _css(Styles? styles) => styles?.properties ?? const {};

void main() {
  final doc =
      jsonDecode(File(_kVectorsPath).readAsStringSync())
          as Map<String, Object?>;
  final cases = _list(doc['cases']);

  group('dockContextMenuPanel replays the shared table', () {
    test('the table is not empty, and states the default gap', () {
      expect(cases, isNotEmpty);
      expect(
        (doc['gap']! as num).toDouble(),
        CoreContextMenuStyle.defaultMenuOffset,
      );
    });

    for (final vector in cases) {
      test(vector['name']! as String, () {
        final child = _numbers(vector['child']);
        final menu = _numbers(vector['menu']);
        final placed = dockContextMenuPanel(
          child: (
            left: child[0],
            top: child[1],
            width: child[2] - child[0],
            height: child[3] - child[1],
          ),
          panel: OverlaySize(width: menu[0], height: menu[1]),
          viewport: _viewportLeaving(_numbers(vector['room'])),
          gap:
              (vector['gap'] as num?)?.toDouble() ??
              CoreContextMenuStyle.defaultMenuOffset,
          rtl: vector['direction'] == 'rtl',
          liftScale: (vector['liftScale'] as num?)?.toDouble() ?? 1,
        );
        final expected = vector['expect'] as Map<String, Object?>?;
        if (expected == null) {
          expect(placed, isNull);

          return;
        }
        final box = _numbers(expected['box']);
        expect(placed, isNotNull);
        expect(placed!.left, box[0]);
        expect(placed.top, box[1]);
      });
    }

    test('a child of no size still docks: the gap from its edge', () {
      final placed = dockContextMenuPanel(
        child: (left: 300, top: 152, width: 0, height: 0),
        panel: const OverlaySize(width: 200, height: 150),
        viewport: const OverlayViewport.all(
          width: 1024,
          height: 768,
          padding: 8,
        ),
        gap: 12,
        rtl: false,
      );
      expect(placed?.left, 312);
      expect(placed?.top, 152);
    });
  });

  group('the docked origin', () {
    testComponents('is what the panel wrapper is written at', (tester) async {
      // The padding the positioner keeps every panel inside.
      const padding = CorePopoverStyle.defaultViewportPadding;
      final placed = dockContextMenuPanel(
        child: (left: 300, top: 152, width: 168, height: 200),
        panel: const OverlaySize(width: 200, height: 150),
        viewport: OverlayViewport(
          width: 1024,
          height: 768,
          paddingLeft: padding.left,
          paddingTop: padding.top,
          paddingRight: padding.right,
          paddingBottom: padding.bottom,
        ),
        gap: CoreContextMenuStyle.defaultMenuOffset,
        rtl: false,
      )!;
      // The card at x 300, 168 wide, gets its panel at x 480, level with it.
      expect(placed.left, 480);
      expect(placed.top, 152);

      late ResolvedContextMenu resolved;
      tester.pumpComponent(
        Theme.defaults(
          child: Builder(
            builder: (context) {
              resolved = resolveContextMenu(
                context,
                left: placed.left,
                top: placed.top,
              );

              return const div([]);
            },
          ),
        ),
      );
      await tester.pump();
      expect(_css(resolved.positioner.inlineStyles), {
        'top': '${152 / 16}rem',
        'left': '${480 / 16}rem',
      });
    });
  });

  group('the gap', () {
    ResolvedContextMenuRuntime runtimeOf(
      ComponentTester tester, {
      CoreContextMenuStyle? style,
      CoreContextMenuTheme? theme,
    }) {
      late ResolvedContextMenuRuntime result;
      tester.pumpComponent(
        Theme(
          data: ThemeData.coui.copyWith(
            coreComponentTheme: theme == null
                ? null
                : CoreComponentTheme(contextMenu: theme),
          ),
          child: Builder(
            builder: (context) {
              result = resolveContextMenu(
                context,
                contextMenuStyle: style,
              ).runtime;

              return const div([]);
            },
          ),
        ),
      );

      return result;
    }

    testComponents('is 12 when nothing states it', (tester) async {
      expect(runtimeOf(tester).menuOffset, 12);
    });

    testComponents('is the theme one, and a menu own wins over it', (
      tester,
    ) async {
      const theme = CoreContextMenuTheme(
        style: CoreContextMenuStyle(menuOffset: 4),
      );
      expect(runtimeOf(tester, theme: theme).menuOffset, 4);
      expect(
        runtimeOf(
          tester,
          theme: theme,
          style: const CoreContextMenuStyle(menuOffset: 20),
        ).menuOffset,
        20,
      );
    });
  });

  group('the option changes no markup', () {
    Component page(ContextMenu menu) =>
        CoUIWeb(theme: .coui, child: div([menu]));

    ContextMenu menu({CoreContextMenuAnchor? anchor, bool lift = false}) {
      final items = [CoreMenuItem<Component>.action('Copy', onPressed: () {})];
      const child = div([Text('card')], id: 'card');

      return anchor == null
          ? ContextMenu(id: 'menu', items: items, liftChild: lift, child: child)
          : ContextMenu(
              id: 'menu',
              items: items,
              anchor: anchor,
              liftChild: lift,
              child: child,
            );
    }

    Future<String> render(ServerTester tester, ContextMenu menu) async {
      tester.pumpComponent(page(menu));
      final response = await tester.request('/');
      final root = response.document?.getElementById('menu');
      expect(root, isNotNull);

      // The ids a menu mints for itself count up across the process.
      return root!.outerHtml.replaceAll(RegExp(r'-\d+\b'), '-N');
    }

    for (final lift in [false, true]) {
      testServer('a closed menu renders the same at either anchor'
          '${lift ? ', lifting' : ''}', (tester) async {
        final byDefault = await render(tester, menu(lift: lift));
        final atPointer = await render(
          tester,
          menu(anchor: CoreContextMenuAnchor.pointer, lift: lift),
        );
        final docked = await render(
          tester,
          menu(anchor: CoreContextMenuAnchor.child, lift: lift),
        );
        expect(atPointer, byDefault);
        expect(docked, byDefault);
        expect(byDefault, contains('id="card"'));
        expect(byDefault, isNot(contains('co-context-menu-anchor')));
      });
    }
  });

  group('ContextMenu', () {
    ContextMenu menu({CoreContextMenuAnchor? anchor}) => anchor == null
        ? const ContextMenu(items: [], child: div([]))
        : ContextMenu(items: const [], anchor: anchor, child: const div([]));

    test('opens at the pointer unless asked to dock', () {
      expect(menu().anchor, CoreContextMenuAnchor.pointer);
      expect(menu().anchor, CoreContextMenuContract.defaultAnchor);
      expect(
        menu(anchor: CoreContextMenuAnchor.child).anchor,
        CoreContextMenuAnchor.child,
      );
    });

    test('copyWith carries the anchor, and keeps it', () {
      final docked = menu().copyWith(anchor: CoreContextMenuAnchor.child);
      expect(docked.anchor, CoreContextMenuAnchor.child);
      expect(
        docked.copyWith(enabled: false).anchor,
        CoreContextMenuAnchor.child,
      );
      expect(menu().copyWith().anchor, CoreContextMenuAnchor.pointer);
    });
  });

  group('OverlayPositioner on the server', () {
    test('takes a placement rule and never asks it', () {
      var asked = 0;
      OverlayPosition? rule(OverlaySize panel, OverlayViewport viewport) {
        asked++;

        return const OverlayPosition(left: 0, top: 0);
      }

      final positioner =
          OverlayPositioner(
              triggerId: 'trigger',
              popoverId: 'panel',
              placePanel: rule,
            )
            ..open()
            ..update()
            ..dispose();
      expect(positioner.placePanel, same(rule));
      expect(asked, 0);
    });
  });
}

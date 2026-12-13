// The row's pointer region (`CoreSortableStyle.itemTouchTargetSize`), asked
// of a browser.
//
// The VM suite pins where the marker sits (`sortable_touch_target_test.dart`);
// only a browser can say what a point on the page hits. This file loads the
// kit's own stylesheet — the pointer-target rule and the surface styles —
// the way an app's `<head>` does, and asks `elementFromPoint`. It is a
// browser test, so `dart test` leaves it out unless a browser platform is
// asked for:
//
//     dart test -p chrome test/components/form/sortable_touch_target_browser_test.dart
//
// No utility stylesheet is loaded, so the list is laid out as a flex column
// by the test itself, the way the list's own classes lay it out on a page.
@TestOn('browser')
library;

import 'dart:async';

import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

/// A list of three rows [rowHeight] tall, [spacing] apart, and — when
/// [trailing] — a 12-tall tile after them. Each row holds a button of its
/// own across its whole width, half as tall as the row. With [above], a
/// 20-tall block sits right on top of the list.
Component _page({
  required List<String> log,
  required double rowHeight,
  required double spacing,
  double? itemTouchTargetSize,
  bool trailing = false,
  bool above = false,
  CoreSortableDragActivation dragActivation = .longPress,
}) => CoUIWeb(
  theme: .coui,
  disableBrowserContextMenu: false,
  child: div(
    styles: const Styles(raw: {'width': '320px', 'margin': '40px'}),
    [
      if (above)
        const div(
          styles: Styles(raw: {'height': '20px'}),
          attributes: {'data-above': ''},
          [],
        ),
      Sortable(
        id: 'list',
        itemCount: 3,
        dragActivation: dragActivation,
        onReorderStart: (index) => log.add('start $index'),
        onReorder: (from, to) => log.add('reorder $from $to'),
        css: const Styles(raw: {'display': 'flex', 'flex-direction': 'column'}),
        sortableStyle: CoreSortableStyle(
          itemPadding: CoreEdgeInsets.zero,
          itemBorderWidth: 0,
          itemMinHeight: 0,
          itemSpacing: spacing,
          itemTouchTargetSize: itemTouchTargetSize,
        ),
        itemBuilder: (index, handle, remove) => div(
          styles: Styles(
            raw: {'height': '${rowHeight}px', 'display': 'flex'},
          ),
          [
            button(
              styles: Styles(
                raw: {
                  'width': '100%',
                  'height': '${rowHeight / 2}px',
                  'padding': '0',
                  'border': '0',
                },
              ),
              attributes: {'data-open': '$index'},
              [Component.text('Open $index')],
            ),
          ],
        ),
        trailing: trailing
            ? const div(
                styles: Styles(raw: {'height': '12px'}),
                attributes: {'data-tile': ''},
                [],
              )
            : null,
      ),
    ],
  ),
);

web.HTMLStyleElement? _sheet;

/// Loads the kit's stylesheet, as an app's `<head>` does, under the surface
/// [style] — on `<html>` before the page mounts, as a style switcher sets it.
void _load({CoreSurfaceStyleId? style}) {
  final config = ThemeConfig.defaults();
  _sheet = (web.document.createElement('style') as web.HTMLStyleElement)
    ..textContent =
        '${config.cssVariables}${config.surfaceStyleVariableBlocks}';
  web.document.head!.append(_sheet!);
  if (style != null) {
    web.document.documentElement!.setAttribute(
      kSurfaceStyleAttribute,
      style.name,
    );
  }
}

void _unload() {
  _sheet?.remove();
  _sheet = null;
  web.document.documentElement!.removeAttribute(kSurfaceStyleAttribute);
}

/// Lets the list's frame callbacks and the engine's listeners run.
Future<void> _settle() async {
  await pumpEventQueue();
  await Future<void>.delayed(const Duration(milliseconds: 80));
  await pumpEventQueue();
}

web.HTMLElement _row(int index) =>
    web.document.querySelector('#list [role="listitem"][data-index="$index"]')!
        as web.HTMLElement;

/// The element of the row's own that holds its region.
web.Element _region(int index) =>
    _row(index).querySelector('.$kWebTouchTargetMarker')!;

web.Element get _list => web.document.querySelector('#list')!;

/// What a point [distance] below row [index] hits.
web.Element _below(int index, double distance) {
  final rect = _row(index).getBoundingClientRect();

  return web.document.elementFromPoint(
    rect.left + rect.width / 2,
    rect.bottom + distance,
  )!;
}

/// Which row the element a pointer hits belongs to, `-` for none.
String _rowOf(web.Element hit) {
  for (var index = 0; index < 3; index += 1) {
    if (_row(index).contains(hit)) return 'row $index';
  }

  return '-';
}

web.PointerEvent _pointer(String type, double x, double y) => web.PointerEvent(
  type,
  web.PointerEventInit(
    pointerId: 7,
    pointerType: 'touch',
    isPrimary: true,
    button: type == 'pointermove' ? -1 : 0,
    buttons: type == 'pointerup' ? 0 : 1,
    clientX: x.round(),
    clientY: y.round(),
    bubbles: true,
    cancelable: true,
  ),
);

void main() {
  tearDown(_unload);

  group('Sortable row pointer region in a browser: the default floor', () {
    testClient('a 12-tall row is hit 5 below it, not 7, and the rows keep '
        'their size', (tester) async {
      _load();
      tester.pumpComponent(
        _page(log: [], rowHeight: 12, spacing: 24),
      );
      await _settle();

      final first = _row(0).getBoundingClientRect();
      final second = _row(1).getBoundingClientRect();
      expect(first.height, 12);
      expect(second.top - first.bottom, 24);

      expect(_below(0, 5), same(_region(0)));
      expect(_rowOf(_below(0, 7)), '-');
      expect(_below(0, 7), same(_list));
      // And 5 above the next row is the next row's.
      final rect = _row(1).getBoundingClientRect();
      expect(
        web.document.elementFromPoint(
          rect.left + rect.width / 2,
          rect.top - 5,
        ),
        same(_region(1)),
      );
    });

    testClient('the content is drawn over the region and keeps its pointer', (
      tester,
    ) async {
      _load();
      tester.pumpComponent(_page(log: [], rowHeight: 12, spacing: 24));
      await _settle();

      final open = web.document.querySelector('[data-open="0"]')!;
      final rect = open.getBoundingClientRect();
      expect(
        web.document.elementFromPoint(
          rect.left + rect.width / 2,
          rect.top + rect.height / 2,
        ),
        same(open),
      );
      // Beside the button, inside the row, the row's own box answers.
      final row = _row(0).getBoundingClientRect();
      expect(
        _rowOf(
          web.document.elementFromPoint(row.left + 10, row.bottom - 1)!,
        ),
        'row 0',
      );
    });

    testClient('a long press on the region lifts the row', (tester) async {
      final log = <String>[];
      _load();
      tester.pumpComponent(_page(log: log, rowHeight: 12, spacing: 24));
      await _settle();

      final rect = _row(0).getBoundingClientRect();
      final x = rect.left + rect.width / 2;
      final y = rect.bottom + 5;
      final hit = web.document.elementFromPoint(x, y)!;
      expect(hit, same(_region(0)));
      final _ = hit.dispatchEvent(_pointer('pointerdown', x, y));
      await Future<void>.delayed(
        CoreSortableContract.longPressDelay + const Duration(milliseconds: 150),
      );
      web.document.dispatchEvent(_pointer('pointerup', x, y));
      await _settle();

      expect(log, ['start 0']);
    });

    testClient('a drag from the region lifts the row and carries it', (
      tester,
    ) async {
      final log = <String>[];
      _load();
      tester.pumpComponent(
        _page(log: log, rowHeight: 12, spacing: 24, dragActivation: .immediate),
      );
      await _settle();

      final rect = _row(0).getBoundingClientRect();
      final x = rect.left + rect.width / 2;
      final y = rect.bottom + 5;
      final hit = web.document.elementFromPoint(x, y)!;
      expect(hit, same(_region(0)));
      final _ = hit.dispatchEvent(_pointer('pointerdown', x, y));
      // Past the middle of the last row, as a drag from the row would go.
      for (var step = 1; step <= 8; step += 1) {
        web.document.dispatchEvent(_pointer('pointermove', x, y + step * 10));
        await pumpEventQueue();
      }
      await _settle();
      web.document.dispatchEvent(_pointer('pointerup', x, y + 80));
      await _settle();

      expect(log, ['start 0', 'reorder 0 2']);
    });

    testClient('the region reaches past the list, over what sits beside it', (
      tester,
    ) async {
      _load();
      tester.pumpComponent(
        _page(log: [], rowHeight: 12, spacing: 24, above: true),
      );
      await _settle();

      final list = _list.getBoundingClientRect();
      final row = _row(0).getBoundingClientRect();
      // The first row is the list's top edge; the block sits on it.
      expect(row.top, list.top);
      final block = web.document.querySelector('[data-above]')!;
      expect(block.getBoundingClientRect().bottom, list.top);

      final x = row.left + row.width / 2;
      expect(web.document.elementFromPoint(x, row.top - 5), same(_region(0)));
      expect(web.document.elementFromPoint(x, row.top - 7), same(block));
    });

    testClient('where two regions overlap the later row takes the pointer', (
      tester,
    ) async {
      _load();
      tester.pumpComponent(_page(log: [], rowHeight: 12, spacing: 4));
      await _settle();

      // Each region reaches 6 past its row: the next row's covers the gap
      // and the last 2 of this row too, as on Flutter.
      final first = _row(0).getBoundingClientRect();
      final x = first.left + 10;
      expect(
        _rowOf(web.document.elementFromPoint(x, first.bottom - 3)!),
        'row 0',
      );
      expect(
        web.document.elementFromPoint(x, first.bottom - 1),
        same(_region(1)),
      );
      expect(
        web.document.elementFromPoint(x, first.bottom + 2),
        same(_region(1)),
      );
    });

    testClient('a floor of 0 reaches nothing past the row', (tester) async {
      _load();
      tester.pumpComponent(
        _page(log: [], rowHeight: 12, spacing: 4, itemTouchTargetSize: 0),
      );
      await _settle();

      final first = _row(0).getBoundingClientRect();
      final x = first.left + 10;
      expect(
        _rowOf(web.document.elementFromPoint(x, first.bottom - 1)!),
        'row 0',
      );
      expect(_rowOf(web.document.elementFromPoint(x, first.bottom + 1)!), '-');
    });

    testClient('a 40-tall row is past the floor and gains nothing', (
      tester,
    ) async {
      _load();
      tester.pumpComponent(_page(log: [], rowHeight: 40, spacing: 24));
      await _settle();

      expect(_row(0).getBoundingClientRect().height, 40);
      expect(_rowOf(_below(0, 1)), '-');
      expect(_rowOf(_below(0, -1)), 'row 0');
    });

    testClient('the trailing is hit where it is drawn only', (tester) async {
      _load();
      tester.pumpComponent(
        _page(log: [], rowHeight: 12, spacing: 24, trailing: true),
      );
      await _settle();

      final tile = web.document.querySelector('[data-tile]')!;
      final rect = tile.getBoundingClientRect();
      final x = rect.left + rect.width / 2;
      expect(rect.height, 12);
      // 5 above the tile is 19 below the last row: neither one's.
      final above = web.document.elementFromPoint(x, rect.top - 5)!;
      expect(tile.contains(above), isFalse);
      expect(_rowOf(above), '-');
      expect(
        tile.contains(web.document.elementFromPoint(x, rect.top + 1)),
        isTrue,
      );
    });
  });

  group('Sortable row pointer region in a browser: the trailing', () {
    testClient('the last row reaching into the tile takes its edge', (
      tester,
    ) async {
      // 4 between the last row and the tile, and the row reaches 6. The row
      // is a stacking context over the page's in-flow boxes, so its region
      // covers the tile's first 2 — the Flutter twin's tile, the later
      // child, keeps them. Recorded as a known constraint in the docs.
      _load();
      tester.pumpComponent(
        _page(log: [], rowHeight: 12, spacing: 4, trailing: true),
      );
      await _settle();

      final tile = web.document.querySelector('[data-tile]')!;
      final rect = tile.getBoundingClientRect();
      final x = rect.left + 10;
      expect(rect.top - _row(2).getBoundingClientRect().bottom, 4);
      expect(web.document.elementFromPoint(x, rect.top + 1), same(_region(2)));
      expect(
        tile.contains(web.document.elementFromPoint(x, rect.top + 3)),
        isTrue,
      );
    });
  });

  group('Sortable row pointer region in a browser: a stated floor (48)', () {
    testClient('36-tall rows 12 apart split the gap between them', (
      tester,
    ) async {
      _load();
      tester.pumpComponent(
        _page(log: [], rowHeight: 36, spacing: 12, itemTouchTargetSize: 48),
      );
      await _settle();

      expect(_row(0).getBoundingClientRect().height, 36);
      expect(_below(0, 5), same(_region(0)));
      // 7 below the first row is 5 above the second.
      expect(_below(0, 7), same(_region(1)));
    });
  });

  group('Sortable row pointer region in a browser: a material preset', () {
    testClient('liquid glass keeps its band on the row, and the region on its '
        'own element', (tester) async {
      _load(style: .liquidGlass);
      tester.pumpComponent(_page(log: [], rowHeight: 12, spacing: 24));
      await _settle();

      // The band is the row's `::after`: drawn over the row's own box, with
      // no pointer events — nothing of the pointer-target rule reaches it.
      final band = web.window.getComputedStyle(_row(0), '::after');
      expect(band.content, isNot('none'));
      expect(band.pointerEvents, 'none');
      expect(band.transform, 'none');
      // The region is the marked element's `::after`, which takes the
      // pointer and is centred on the row.
      final region = web.window.getComputedStyle(_region(0), '::after');
      expect(region.pointerEvents, isNot('none'));
      expect(region.transform, isNot('none'));
      expect(region.height, '24px');

      expect(_below(0, 5), same(_region(0)));
      expect(_rowOf(_below(0, 7)), '-');
    });
  });
}

// A ContextMenu that docks beside its child (`anchor:
// CoreContextMenuAnchor.child`) puts its panel where one rule in Core says
// (`CoreContextMenuDock.place`), which both seats read. This file pins the
// rule against the shared table's exact cases and against what it promises
// for any input — the panel is never over the child, never outside the room,
// always the gap away and on the end side whenever the end side has the room —
// and pins the gap's default, the lifted box and the anchor's default.
import 'dart:convert';
import 'dart:io';

import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

/// The vector table shared with the Web ContextMenu tests.
const String kContextMenuDockVectorsPath =
    'test/fixtures/context_menu_dock_vectors.json';

CoreMenuBox _box(Object? edges) {
  final e = (edges! as List).cast<num>().map((v) => v.toDouble()).toList();

  return CoreMenuBox(left: e[0], top: e[1], right: e[2], bottom: e[3]);
}

List<Map<String, Object?>> _list(Object? value) =>
    (value! as List).cast<Map<String, Object?>>();

void main() {
  final doc =
      jsonDecode(File(kContextMenuDockVectorsPath).readAsStringSync())
          as Map<String, Object?>;
  final cases = _list(doc['cases']);

  CoreContextMenuDockPlacement? place(Map<String, Object?> vector) {
    final menu = (vector['menu']! as List).cast<num>();
    final liftScale = (vector['liftScale'] as num?)?.toDouble() ?? 1;

    return CoreContextMenuDock.place(
      child: CoreContextMenuDock.lifted(
        _box(vector['child']),
        liftScale: liftScale,
      ),
      menuWidth: menu[0].toDouble(),
      menuHeight: menu[1].toDouble(),
      viewport: _box(vector['room']),
      gap:
          (vector['gap'] as num?)?.toDouble() ??
          CoreContextMenuStyle.defaultMenuOffset,
      direction: vector['direction'] == 'rtl' ? .rtl : .ltr,
    );
  }

  group('the gap', () {
    test('is the 12 px grid step', () {
      expect(CoreContextMenuStyle.defaultMenuOffset, 12);
      expect(CoreContextMenuStyle.defaultMenuOffset, CoreSpace.space12);
    });

    test('the table states the number it was written against', () {
      expect(
        (doc['gap']! as num).toDouble(),
        CoreContextMenuStyle.defaultMenuOffset,
      );
    });

    test('is the default of the rule itself', () {
      const child = CoreMenuBox(left: 300, top: 152, right: 468, bottom: 352);
      const room = CoreMenuBox(left: 8, top: 8, right: 1016, bottom: 760);
      final placed = CoreContextMenuDock.place(
        child: child,
        menuWidth: 200,
        menuHeight: 150,
        viewport: room,
      );
      expect(placed!.box.left, child.right + 12);
    });
  });

  group('the anchor', () {
    test('defaults to the pointer, where every menu opened before it', () {
      expect(
        CoreContextMenuContract.defaultAnchor,
        CoreContextMenuAnchor.pointer,
      );
    });

    test('names the two places a menu opens', () {
      expect(CoreContextMenuAnchor.values, [
        CoreContextMenuAnchor.pointer,
        CoreContextMenuAnchor.child,
      ]);
    });
  });

  group('CoreContextMenuDock.place against the vectors', () {
    test('the table is not empty', () => expect(cases, isNotEmpty));

    for (final vector in cases) {
      test(vector['name']! as String, () {
        final placed = place(vector);
        final expected = vector['expect'] as Map<String, Object?>?;
        if (expected == null) {
          expect(placed, isNull);

          return;
        }
        expect(placed, isNotNull);
        expect(
          placed!.side,
          CoreContextMenuDockSide.values.byName(expected['side']! as String),
        );
        expect(placed.box, _box(expected['box']));
      });
    }
  });

  group('CoreContextMenuDock.lifted', () {
    const child = CoreMenuBox(left: 300, top: 152, right: 468, bottom: 352);

    test('scales the box about its centre by the full lift', () {
      final lifted = CoreContextMenuDock.lifted(child, liftScale: 1.25);
      expect(
        lifted,
        const CoreMenuBox(left: 279, top: 127, right: 489, bottom: 377),
      );
    });

    test('is the box itself at a scale of 1', () {
      expect(CoreContextMenuDock.lifted(child, liftScale: 1), child);
    });

    test('holds the scale to 1 or more, as the lift does', () {
      expect(CoreContextMenuDock.lifted(child, liftScale: 0.5), child);
      expect(CoreContextMenuDock.lifted(child, liftScale: double.nan), child);
    });

    test('at the default lift the copy is 1.04 times the child', () {
      final lifted = CoreContextMenuDock.lifted(
        child,
        liftScale: CoreContextMenuStyle.defaultLiftScale,
      );
      expect(lifted.width, closeTo(child.width * 1.04, 1e-9));
      expect(lifted.height, closeTo(child.height * 1.04, 1e-9));
      expect(lifted.left + lifted.width / 2, closeTo(384, 1e-9));
      expect(lifted.top + lifted.height / 2, closeTo(252, 1e-9));
    });
  });

  group('what the rule promises for any input', () {
    const room = CoreMenuBox(left: 8, top: 8, right: 1016, bottom: 760);
    const menuWidth = 200.0;
    const menuHeight = 150.0;
    const gap = CoreContextMenuStyle.defaultMenuOffset;

    // Every child from the room's left edge to past its right, narrow and
    // wide, in both directions, high and low.
    final inputs = [
      for (final direction in CoreTextDirection.values)
        for (var left = -40.0; left <= 1040; left += 37)
          for (final width in [40.0, 168.0, 420.0, 900.0])
            for (final top in [-60.0, 0.0, 152.0, 700.0])
              (
                direction: direction,
                child: CoreMenuBox.fromLTWH(left, top, width, 200),
              ),
    ];

    CoreContextMenuDockPlacement? dock(
      ({CoreTextDirection direction, CoreMenuBox child}) input,
    ) => CoreContextMenuDock.place(
      child: input.child,
      menuWidth: menuWidth,
      menuHeight: menuHeight,
      viewport: room,
      direction: input.direction,
    );

    bool endFits(({CoreTextDirection direction, CoreMenuBox child}) input) {
      final left = input.direction == .rtl
          ? input.child.left - gap - menuWidth
          : input.child.right + gap;

      return left >= room.left && left + menuWidth <= room.right;
    }

    test('the panel lies inside the room, across and along', () {
      for (final input in inputs) {
        final box = dock(input)?.box;
        if (box == null) continue;
        expect(box.left, greaterThanOrEqualTo(room.left), reason: '$input');
        expect(box.right, lessThanOrEqualTo(room.right), reason: '$input');
        expect(box.top, greaterThanOrEqualTo(room.top), reason: '$input');
        expect(box.bottom, lessThanOrEqualTo(room.bottom), reason: '$input');
      }
    });

    test('the panel is never over the child, and always the gap away', () {
      for (final input in inputs) {
        final box = dock(input)?.box;
        if (box == null) continue;
        final child = input.child;
        final distance = box.left >= child.right
            ? box.left - child.right
            : child.left - box.right;
        expect(distance, gap, reason: '$input');
      }
    });

    test('the end side is taken whenever it has the room', () {
      for (final input in inputs) {
        final placed = dock(input);
        if (endFits(input)) {
          expect(placed?.side, CoreContextMenuDockSide.end, reason: '$input');
        } else if (placed != null) {
          expect(placed.side, CoreContextMenuDockSide.start, reason: '$input');
        }
      }
    });

    test('the end is the right in left-to-right text and the left in '
        'right-to-left', () {
      for (final input in inputs) {
        final placed = dock(input);
        if (placed == null) continue;
        final onRight = placed.box.left >= input.child.right;
        final atEnd = placed.side == CoreContextMenuDockSide.end;
        expect(
          onRight,
          input.direction == .rtl ? !atEnd : atEnd,
          reason: '$input',
        );
      }
    });

    test('the tops are level wherever the room lets them be', () {
      for (final input in inputs) {
        final box = dock(input)?.box;
        if (box == null) continue;
        final fits =
            input.child.top >= room.top &&
            input.child.top + menuHeight <= room.bottom;
        if (fits) expect(box.top, input.child.top, reason: '$input');
      }
    });

    test('there is no place only when neither side has the room', () {
      bool fits(double left) =>
          left >= room.left && left + menuWidth <= room.right;
      for (final input in inputs) {
        final child = input.child;
        final either =
            fits(child.right + gap) || fits(child.left - gap - menuWidth);
        expect(dock(input) == null, !either, reason: '$input');
      }
    });
  });

  group('CoreContextMenuDockPlacement', () {
    const box = CoreMenuBox(left: 480, top: 152, right: 680, bottom: 302);

    test('is a value', () {
      const a = CoreContextMenuDockPlacement(
        side: CoreContextMenuDockSide.end,
        box: box,
      );
      const b = CoreContextMenuDockPlacement(
        side: CoreContextMenuDockSide.end,
        box: box,
      );
      const flipped = CoreContextMenuDockPlacement(
        side: CoreContextMenuDockSide.start,
        box: box,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(flipped));
      expect(a.toString(), contains('end'));
      expect(a.toString(), contains('480'));
    });
  });
}

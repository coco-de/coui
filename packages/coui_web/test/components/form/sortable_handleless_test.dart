// An item builder that places no `dragHandle` leaves the keyboard nothing to
// focus — unless the row takes the handle's place. Which handles a list's
// rows placed is known only once they have built, so the browser renders
// such a row as a tab stop after its first frame, and the server never does.
//
// What a key does on that row is the handle's path (`CoreSortableKeyboard`,
// pinned in Core and driven by real keys in the Flutter twin's test);
// `universal_web`'s `KeyboardEvent.key` throws on the VM this suite runs on.
// What this file pins is the markup that path needs, where focus goes after a
// keyboard drop, and the reorder callbacks — driven through the list's own
// engine, the way its drag sources drive it.
import 'dart:async';

import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/jaspr_test.dart';
import 'package:jaspr_test/server_test.dart' as server;

import '../../helpers/pump_with_theme.dart';

const _kHint =
    'Press Space or Enter to pick up and drop, the arrow keys to move, and '
    'Escape to cancel.';

/// What a list reported, in order.
final class _Log {
  final List<String> events = [];
}

/// A list the test can rebuild — with or without handles, enabled or not.
class _Harness extends StatefulComponent {
  const _Harness({required this.log, this.handles = false});

  final _Log log;
  final bool handles;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late bool handles = component.handles;
  bool enabled = true;

  void update({bool? handles, bool? enabled}) => setState(() {
    this.handles = handles ?? this.handles;
    this.enabled = enabled ?? this.enabled;
  });

  @override
  Component build(BuildContext context) => Sortable(
    itemCount: 3,
    enabled: enabled,
    onReorderStart: (index) => component.log.events.add('start $index'),
    onReorderEnd: (index) => component.log.events.add('end $index'),
    onReorder: (from, to) => component.log.events.add('reorder $from $to'),
    itemBuilder: (index, handle, remove) => div([
      if (handles) handle,
      Component.text('Item $index'),
    ]),
  );
}

_HarnessState _harness() =>
    (find.byType(_Harness).evaluate().single as StatefulElement).state
        as _HarnessState;

/// The `listitem` elements, in order.
List<DomComponent> _rows() => [
  for (final element
      in find
          .byComponentPredicate(
            (c) => c is DomComponent && c.attributes?['role'] == 'listitem',
          )
          .evaluate())
    element.component as DomComponent,
];

Finder _row(int index) => find.byComponentPredicate(
  (c) =>
      c is DomComponent &&
      c.attributes?['role'] == 'listitem' &&
      c.attributes?['data-index'] == '$index',
);

/// The handle `<span>`s, in order.
List<DomComponent> _handles() => [
  for (final element
      in find
          .byComponentPredicate(
            (c) =>
                c is DomComponent &&
                (c.attributes?.containsKey('data-sortable-handle') ?? false),
          )
          .evaluate())
    element.component as DomComponent,
];

DragScopeController _controller() =>
    (find.byType(DragScope).evaluate().single.component as DragScope)
        .controller!;

/// Lays the three rows out as the browser would, 48 tall and 8 apart.
void _measure(DragScopeController controller) {
  for (var i = 0; i < 3; i++) {
    controller.registry.measureItem(
      CoreDragId('$i'),
      CoreDragRect(left: 0, top: i * 56.0, width: 300, height: 48),
    );
  }
}

Future<_Log> _pump(ComponentTester tester, {bool handles = false}) async {
  final log = _Log();
  pumpWithTheme(tester, _Harness(log: log, handles: handles));
  // The rows that placed no handle are found once the frame is done.
  await tester.pump();

  return log;
}

void main() {
  group('Sortable row without a handle (browser)', () {
    testComponents('becomes a tab stop with the handle hint', (tester) async {
      await _pump(tester);

      final rows = _rows();
      expect(rows, hasLength(3));
      for (final (index, row) in rows.indexed) {
        expect(row.attributes?['tabindex'], '0');
        expect(row.attributes?['aria-description'], _kHint);
        expect(row.attributes?['data-sortable-row'], endsWith(':$index'));
        expect(row.id, endsWith('-row-$index'));
        // It stays a list item: its content keeps browse mode.
        expect(row.attributes?['role'], 'listitem');
        expect(row.events?.keys, containsAll(['keydown', 'focus', 'blur']));
      }
      expect(_handles(), isEmpty);
    });

    testComponents('a row whose handle is placed stays out of the way', (
      tester,
    ) async {
      await _pump(tester, handles: true);

      for (final row in _rows()) {
        expect(row.attributes?.containsKey('tabindex'), isFalse);
        expect(row.attributes?.containsKey('data-sortable-row'), isFalse);
        expect(row.events?.containsKey('keydown') ?? false, isFalse);
      }
      expect(_handles(), hasLength(3));
    });

    testComponents('follows its item builder in and out of handles', (
      tester,
    ) async {
      await _pump(tester, handles: true);

      _harness().update(handles: false);
      await tester.pump();
      expect(_rows().first.attributes?['tabindex'], '0');

      _harness().update(handles: true);
      await tester.pump();
      expect(_rows().first.attributes?.containsKey('tabindex'), isFalse);
    });

    testComponents('a list that cannot reorder has no row to focus', (
      tester,
    ) async {
      await _pump(tester);

      _harness().update(enabled: false);
      await tester.pump();
      for (final row in _rows()) {
        expect(row.attributes?.containsKey('tabindex'), isFalse);
      }
    });

    testComponents('a blur with no move in hand changes nothing', (
      tester,
    ) async {
      final log = await _pump(tester);

      tester.dispatchEvent(_row(1), 'blur');
      await tester.pump();

      expect(log.events, isEmpty);
      expect(_rows()[1].attributes?['tabindex'], '0');
    });

    testComponents('a blur leaves a pointer drag alone', (tester) async {
      final log = await _pump(tester);
      final controller = _controller();
      _measure(controller);

      // Only a move the keyboard carries is the row's to abandon; a pointer
      // that grabbed the row focuses it too, and blurs it on its way out.
      controller.runtime
        ..pointerDown(
          const CoreDragId('0'),
          position: const CoreDragPoint(150, 24),
        )
        ..pointerMove(const CoreDragPoint(150, 30));
      await tester.pump();

      tester.dispatchEvent(_row(0), 'blur');
      await tester.pump();

      expect(controller.runtime.session?.activeId, const CoreDragId('0'));
      expect(log.events, ['start 0']);
      controller.runtime.cancel();
    });
  });

  group('Sortable reorder callbacks (browser)', () {
    testComponents('a drop reports start, the reorder, then where it landed', (
      tester,
    ) async {
      final log = await _pump(tester);
      final controller = _controller();
      _measure(controller);

      controller.runtime
        ..pointerDown(
          const CoreDragId('0'),
          position: const CoreDragPoint(150, 24),
        )
        ..pointerMove(const CoreDragPoint(150, 30))
        ..pointerMove(const CoreDragPoint(150, 90));
      await tester.pump();
      controller.runtime.pointerUp();
      await tester.pump();
      // The commit frame's transition hold.
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(log.events, ['start 0', 'reorder 0 1', 'end 1']);
    });

    testComponents('a keyboard drop does the same', (tester) async {
      final log = await _pump(tester);
      final controller = _controller();
      _measure(controller);

      controller.runtime
        ..pointerDown(
          const CoreDragId('1'),
          position: const CoreDragPoint(150, 80),
          inputKind: .keyboard,
        )
        ..pointerMove(const CoreDragPoint(150, 80))
        ..pointerMove(const CoreDragPoint(150, 140));
      await tester.pump();
      controller.runtime.pointerUp();
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(log.events, ['start 1', 'reorder 1 2', 'end 2']);
    });

    testComponents('an item let go where it lifted ends where it started', (
      tester,
    ) async {
      final log = await _pump(tester);
      final controller = _controller();
      _measure(controller);

      controller.runtime
        ..pointerDown(
          const CoreDragId('2'),
          position: const CoreDragPoint(150, 136),
        )
        ..pointerMove(const CoreDragPoint(150, 138));
      controller.runtime.pointerUp();
      await tester.pump();

      expect(log.events, ['start 2', 'end 2']);
    });

    testComponents('a cancelled drag ends where it started', (tester) async {
      final log = await _pump(tester, handles: true);
      final controller = _controller();
      _measure(controller);

      controller.runtime
        ..pointerDown(
          const CoreDragId('0'),
          position: const CoreDragPoint(150, 24),
        )
        ..pointerMove(const CoreDragPoint(150, 90))
        ..cancel();
      await tester.pump();

      expect(log.events, ['start 0', 'end 0']);
    });
  });

  group('Sortable row without a handle (server)', () {
    server.testServer('renders no row tab stop before the page hydrates', (
      tester,
    ) async {
      tester.pumpComponent(
        CoUIWeb(
          theme: .coui,
          child: Sortable(
            itemCount: 3,
            onReorder: (_, _) {},
            itemBuilder: (index, handle, remove) =>
                div([Component.text('Item $index')]),
          ),
        ),
      );
      final document = (await tester.request('/')).document!;

      expect(document.querySelectorAll('[role="listitem"]'), hasLength(3));
      expect(document.querySelectorAll('[tabindex]'), isEmpty);
      expect(document.querySelectorAll('[data-sortable-row]'), isEmpty);
    });
  });
}

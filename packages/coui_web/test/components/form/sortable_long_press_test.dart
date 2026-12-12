// `dragActivation: .longPress` on the Web: the row keeps the browser's own
// answer to a touch (a swipe scrolls the page), the press is timed by
// `SortablePress` (replayed against the shared table in
// `sortable_press_test.dart`), and the item's drag source waits out the same
// delay. This file pins what the list hands each part — the engine its
// delay, the rows their listeners and the chrome that keeps the browser's
// long-press behaviour off them — and that the default is today's list.
import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/jaspr_test.dart';

import '../../helpers/pump_with_theme.dart';

/// Captures the ambient themed [BuildContext] so resolver-level tests can
/// call `resolveSortable` directly.
class _ContextCapture extends StatelessComponent {
  const _ContextCapture(this.onBuild);

  final void Function(BuildContext context) onBuild;

  @override
  Component build(BuildContext context) {
    onBuild(context);
    return const div([]);
  }
}

BuildContext _themedContext(ComponentTester tester) {
  late BuildContext context;
  pumpWithTheme(tester, _ContextCapture((c) => context = c));
  return context;
}

Sortable _tiles({
  CoreSortableDragActivation dragActivation = .longPress,
  bool reorderable = true,
  CoreSortableAxis axis = CoreSortableContract.defaultAxis,
}) => Sortable(
  axis: axis,
  itemCount: 2,
  dragActivation: dragActivation,
  onReorder: reorderable ? (_, _) {} : null,
  itemBuilder: (index, handle, remove) => div([Component.text('Tile $index')]),
);

List<DragItem> _dragItems() => [
  for (final element in find.byType(DragItem).evaluate())
    element.component as DragItem,
];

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

const _kLongPressEvents = [
  'pointerdown',
  'touchmove',
  'touchend',
  'dragstart',
  'contextmenu',
];

void main() {
  group('Sortable dragActivation: longPress (browser)', () {
    testComponents('hands the engine the long-press delay', (tester) async {
      pumpWithTheme(tester, _tiles());
      await tester.pump();

      for (final item in _dragItems()) {
        expect(
          item.activationConstraint,
          const CoreDragActivationConstraint(
            delay: CoreSortableContract.longPressDelay,
          ),
        );
      }
    });

    testComponents('times the press on every row', (tester) async {
      pumpWithTheme(tester, _tiles());
      await tester.pump();

      for (final row in _rows()) {
        expect(row.events?.keys, containsAll(_kLongPressEvents));
        // The browser's long-press behaviour stays off the row.
        expect(row.classes, contains('select-none'));
        expect(
          row.styles?.properties['-webkit-touch-callout'],
          'none',
        );
        // A swipe is still the page's: the row does not claim the touch.
        expect(row.styles?.properties.containsKey('touch-action'), isFalse);
      }
    });

    testComponents('times a row of swatches the same way', (tester) async {
      // The other layout the issue names: one horizontal row of swatches.
      pumpWithTheme(tester, _tiles(axis: .horizontal));
      await tester.pump();

      expect(_dragItems(), hasLength(2));
      for (final item in _dragItems()) {
        expect(
          item.activationConstraint,
          const CoreDragActivationConstraint(
            delay: CoreSortableContract.longPressDelay,
          ),
        );
      }
      for (final row in _rows()) {
        expect(row.events?.keys, containsAll(_kLongPressEvents));
        expect(row.classes, contains('select-none'));
        expect(row.styles?.properties.containsKey('touch-action'), isFalse);
      }
    });

    testComponents('lets every event through while nothing is lifted', (
      tester,
    ) async {
      pumpWithTheme(tester, _tiles());
      await tester.pump();

      // With no press in hand these must not stop the page — nor throw on an
      // event that carries no pointer.
      for (final event in _kLongPressEvents) {
        tester.dispatchEvent(_row(0), event);
      }
      await tester.pump();

      expect(_rows(), hasLength(2));
    });

    testComponents('a list that cannot reorder times nothing', (tester) async {
      pumpWithTheme(tester, _tiles(reorderable: false));
      await tester.pump();

      expect(_dragItems(), isEmpty);
      for (final row in _rows()) {
        expect(row.events?.containsKey('pointerdown') ?? false, isFalse);
        expect(row.classes, isNot(contains('select-none')));
      }
    });
  });

  group('Sortable dragActivation: immediate (the default)', () {
    test('is what a list gets unless told otherwise', () {
      final sortable = Sortable(
        itemCount: 1,
        itemBuilder: (index, handle, remove) => handle,
      );
      expect(sortable.dragActivation, CoreSortableDragActivation.immediate);
      expect(sortable.columns, isNull);
      expect(sortable.onReorderStart, isNull);
      expect(sortable.onReorderEnd, isNull);

      void start(int index) {}
      void end(int index) {}
      final copy = sortable.copyWith(
        dragActivation: .longPress,
        columns: 3,
        onReorderStart: start,
        onReorderEnd: end,
      );
      expect(copy.dragActivation, CoreSortableDragActivation.longPress);
      expect(copy.columns, 3);
      expect(copy.onReorderStart, start);
      expect(copy.onReorderEnd, end);
      final kept = copy.copyWith();
      expect(kept.dragActivation, CoreSortableDragActivation.longPress);
      expect(kept.columns, 3);
      expect(kept.onReorderStart, start);
      expect(kept.onReorderEnd, end);
    });

    testComponents('keeps today’s engine and rows', (tester) async {
      pumpWithTheme(tester, _tiles(dragActivation: .immediate));
      await tester.pump();

      for (final item in _dragItems()) {
        expect(
          item.activationConstraint,
          CoreDragItemContract.defaultActivationConstraint,
        );
      }
      for (final row in _rows()) {
        for (final event in _kLongPressEvents) {
          expect(row.events?.containsKey(event) ?? false, isFalse);
        }
        expect(row.classes, isNot(contains('select-none')));
        expect(
          row.styles?.properties.containsKey('-webkit-touch-callout'),
          isFalse,
        );
      }
    });

    testComponents('a long press adds only what keeps the browser off the '
        'row', (tester) async {
      final context = _themedContext(tester);
      final before = resolveSortable(context, enabled: true);
      final held = resolveSortable(
        context,
        enabled: true,
        dragActivation: .longPress,
      );

      expect(
        held.item.className.split(' ').toSet(),
        {...before.item.className.split(' '), 'select-none'},
      );
      expect(held.item.inlineStyles!.properties, {
        ...before.item.inlineStyles!.properties,
        '-webkit-touch-callout': 'none',
      });
      // Nothing else about the list moves.
      expect(held.root.className, before.root.className);
      expect(
        held.root.inlineStyles?.properties,
        before.root.inlineStyles?.properties,
      );
    });
  });

  group('Sortable row ring', () {
    testComponents('is the handle’s outline, on the row itself', (
      tester,
    ) async {
      final resolved = resolveSortable(_themedContext(tester), enabled: true);
      final ring = resolved.rowRing;

      expect(ring.className, 'outline');
      final declarations = ring.inlineStyles!.properties;
      expect(declarations.keys, contains('outline-color'));
      expect(declarations.keys, contains('outline-width'));
      // The row's own transition, corners and lift shadow stay its own.
      expect(declarations.containsKey('transition'), isFalse);
      expect(declarations.containsKey('border-radius'), isFalse);
      expect(declarations.containsKey('box-shadow'), isFalse);
    });

    testComponents('is layered on only while the row is ringed', (
      tester,
    ) async {
      final resolved = resolveSortable(_themedContext(tester), enabled: true);
      WebElementChrome compose({required bool ringed}) => composeSortableItem(
        resolved,
        shiftPx: 0,
        isDragSource: false,
        suppressTransition: false,
        sessionActive: false,
        dragOffsetY: 0,
        proxyScale: 1,
        proxyElevation: 0,
        ringed: ringed,
      );

      expect(identical(compose(ringed: false), resolved.item), isTrue);
      final ringed = compose(ringed: true);
      expect(ringed.className, '${resolved.item.className} outline');
      expect(
        ringed.inlineStyles!.properties['outline-color'],
        resolved.rowRing.inlineStyles!.properties['outline-color'],
      );
      // The row's own chrome is still all there.
      expect(
        ringed.inlineStyles!.properties['border-radius'],
        resolved.item.inlineStyles!.properties['border-radius'],
      );
    });
  });
}

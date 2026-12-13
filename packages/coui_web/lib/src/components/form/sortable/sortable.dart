import 'dart:async';

import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/base/ui_events.dart';
import 'package:coui_web/src/base/ui_stateful_component.dart';
import 'package:coui_web/src/base/web_dom_utils.dart';
import 'package:coui_web/src/components/control/button/button.dart';
import 'package:coui_web/src/components/form/sortable/sortable_press.dart';
import 'package:coui_web/src/components/form/sortable/sortable_style.dart';
import 'package:coui_web/src/components/icon/icon.dart';
import 'package:coui_web/src/components/infra/drag_item/drag_item.dart';
import 'package:coui_web/src/components/infra/drag_scope/drag_scope.dart';
import 'package:coui_web/src/components/infra/focus_outline/focus_outline.dart';
import 'package:coui_web/src/components/locale/coui_localizations/coui_localizations.dart';
import 'package:jaspr/dom.dart' hide Gap, Position, css, events;
import 'package:jaspr/jaspr.dart' hide Text;
import 'package:universal_web/web.dart' as web;

/// Builder function for creating sortable items in Web.
///
/// Parameters:
/// - [index]: Item index.
/// - [dragHandle]: A pre-built drag handle component.
/// - [removeButton]: A pre-built remove button component (null if not removable).
typedef SortableItemBuilder =
    Component Function(
      int index,
      Component dragHandle,
      Component? removeButton,
    );

/// Counter for generating unique root IDs.
int _coSortableIdCounter = 0;

/// How long the commit-frame transition suppression holds before the
/// reorder transitions come back. Not a design token — a technical
/// two-frame bound so the browser paints the reset transforms before
/// transitions re-enable.
const _kTransitionRestoreDelay = Duration(milliseconds: 50);

/// Unified cross-platform sortable list with token-based rendering (Web).
///
/// Drag the handle to reorder items. Both platforms run the same
/// `coui_core` engine (collision detection + sortable math + live
/// displacement): the grabbed row itself follows the pointer (lifted —
/// scale + elevation shadow) while the other rows slide out of the way in
/// real time (`transform: translateY(...)` + `transition`), and the
/// reorder commits on release.
///
/// The handle is also the keyboard's way in: it takes focus, Space or
/// Enter picks the item up, the arrow keys (and Home / End) move it one
/// position at a time, Space or Enter drops it and Escape puts it back.
/// Every step is announced with the item's position, and a drop calls
/// [onReorder] with the same `(oldIndex, newIndex)` a pointer drag would.
///
/// An [itemBuilder] that places no `dragHandle` makes the whole row the
/// grab surface, and the row then takes the keyboard itself: once the list
/// has been drawn in the browser it is a tab stop ahead of the focusable
/// content it holds, and answers the same keys while it — not a child —
/// has focus. [dragActivation] `longPress` leaves a short tap to that
/// content and a swipe to the page, lifting the item only after a press
/// has rested. A [CoreSortableAxis.grid] list with [columns] lays its
/// items out in equal columns, and [trailing] follows the last item in the
/// same flow without being one of them — an "add" tile at the end of the
/// grid.
///
/// Chrome / dimensional overrides flow through the single
/// [sortableStyle] slot ([CoreSortableStyle]); [resolveSortable]
/// (in `sortable_style.dart`) is the single entry point that merges
/// `CoreSortableTheme.style` with the per-instance style.
///
/// Example:
/// ```dart
/// Sortable(
///   itemCount: items.length,
///   onReorder: (oldIndex, newIndex) => reorderItems(oldIndex, newIndex),
///   itemBuilder: (index, dragHandle, removeButton) => div(
///     [
///       dragHandle,
///       span([text('Item $index')]),
///       if (removeButton != null) removeButton,
///     ],
///     classes: 'flex items-center gap-\${CoreSpace.scale.space8}',
///   ),
/// )
/// ```
///
/// surface:behind — each row paints its own box directly on its own
/// `<div role="listitem">` rather than composing `OutlinedContainer`, so
/// what shows through it is the page it is laid on.
///
/// surface:content — a face in the content layer alongside cards and
/// body panels.
class Sortable extends UiStatefulComponent
    implements
        CoreSortableContract<
          Component,
          Component Function(
            int index,
            Component dragHandle,
            Component? removeButton,
          )
        > {
  /// Creates a [Sortable].
  const Sortable({
    required this.itemCount,
    required this.itemBuilder,
    this.axis = CoreSortableContract.defaultAxis,
    super.attributes,
    super.classes,
    super.css,
    super.eventHandlers,
    super.id,
    super.key,
    super.onChange,
    super.onClick,
    super.onInput,
    super.onKeyDown,
    super.onKeyUp,
    super.onMouseEnter,
    super.onMouseLeave,
    this.onReorder,
    this.onRemove,
    this.enabled = true,
    this.removable = false,
    this.dragActivation = CoreSortableContract.defaultDragActivation,
    this.columns,
    this.onReorderStart,
    this.onReorderEnd,
    this.trailing,
    this.sortableStyle,
  }) : assert(
         columns == null || columns > 0,
         'A grid needs at least one column.',
       );

  @override
  final int itemCount;

  @override
  final CoreSortableAxis axis;

  @override
  final SortableItemBuilder itemBuilder;

  @override
  final CoreSortableReorderCallback? onReorder;

  @override
  final CoreSortableRemoveCallback? onRemove;

  @override
  final bool enabled;

  @override
  final bool removable;

  @override
  final CoreSortableDragActivation dragActivation;

  @override
  final int? columns;

  @override
  final CoreSortableReorderStartCallback? onReorderStart;

  @override
  final CoreSortableReorderEndCallback? onReorderEnd;

  @override
  final Component? trailing;

  @override
  final CoreSortableStyle? sortableStyle;

  /// Returns a copy of this [Sortable] with the given fields replaced.
  Sortable copyWith({
    Key? key,
    UiMouseEventHandler? onClick,
    int? itemCount,
    SortableItemBuilder? itemBuilder,
    CoreSortableAxis? axis,
    Map<String, String>? attributes,
    String? classes,
    Styles? css,
    Map<String, List<UiEventHandler>>? eventHandlers,
    String? id,
    UiInputEventHandler? onChange,
    UiInputEventHandler? onInput,
    UiKeyboardEventHandler? onKeyDown,
    UiKeyboardEventHandler? onKeyUp,
    UiMouseEventHandler? onMouseEnter,
    UiMouseEventHandler? onMouseLeave,
    CoreSortableReorderCallback? onReorder,
    CoreSortableRemoveCallback? onRemove,
    bool? enabled,
    bool? removable,
    CoreSortableDragActivation? dragActivation,
    int? columns,
    CoreSortableReorderStartCallback? onReorderStart,
    CoreSortableReorderEndCallback? onReorderEnd,
    Component? trailing,
    CoreSortableStyle? sortableStyle,
  }) {
    return Sortable(
      key: key ?? this.key,
      onClick: onClick ?? this.onClick,
      itemCount: itemCount ?? this.itemCount,
      itemBuilder: itemBuilder ?? this.itemBuilder,
      axis: axis ?? this.axis,
      attributes: attributes ?? userAttributes,
      classes: classes ?? this.classes,
      css: css ?? this.css,
      eventHandlers: eventHandlers ?? this.eventHandlers,
      id: id ?? this.id,
      onChange: onChange ?? this.onChange,
      onInput: onInput ?? this.onInput,
      onKeyDown: onKeyDown ?? this.onKeyDown,
      onKeyUp: onKeyUp ?? this.onKeyUp,
      onMouseEnter: onMouseEnter ?? this.onMouseEnter,
      onMouseLeave: onMouseLeave ?? this.onMouseLeave,
      onReorder: onReorder ?? this.onReorder,
      onRemove: onRemove ?? this.onRemove,
      enabled: enabled ?? this.enabled,
      removable: removable ?? this.removable,
      dragActivation: dragActivation ?? this.dragActivation,
      columns: columns ?? this.columns,
      onReorderStart: onReorderStart ?? this.onReorderStart,
      onReorderEnd: onReorderEnd ?? this.onReorderEnd,
      trailing: trailing ?? this.trailing,
      sortableStyle: sortableStyle ?? this.sortableStyle,
    );
  }

  @override
  State<Sortable> createState() => _SortableState();
}

class _SortableState extends State<Sortable> {
  static const _kDivTag = 'div';
  static const _kSpanTag = 'span';
  static const _kDataIndexAttr = 'data-index';
  static const _kRoleAttr = 'role';
  static const _kListItemRole = 'listitem';
  static const _kListRole = 'list';
  static const _kHandleAttr = 'data-sortable-handle';

  /// Marks a row that takes the keyboard itself — one whose caller placed
  /// no handle — so focus can find it again after a reorder.
  static const _kRowAttr = 'data-sortable-row';

  /// Marks the element that holds [Sortable.trailing], which follows the
  /// rows without being one.
  static const _kTrailingAttr = 'data-sortable-trailing';

  /// Keeps the trailing in place among the list's children when the item
  /// count changes — see [_buildTrailing].
  static const _kTrailingKey = ValueKey<String>('Sortable trailing');

  /// `role="application"` is what lets a screen reader in browse mode pass
  /// Space, Enter and the arrow keys through to the handle. As a plain
  /// button, a reader would turn Space into a click and keep the arrows
  /// for its own virtual cursor, and the keyboard path would silently
  /// never run.
  static const _kHandleRole = 'application';

  /// True while the engine runs a drag session (dragging or dropping) —
  /// rows drop their pointer events (stale-hover suppression) and the
  /// root keeps the grabbing cursor alive.
  bool _dragging = false;

  /// True for the single commit frame after a reorder — the reorder swaps
  /// row contents in place, so every row's transition is suppressed while
  /// the stale transforms clear (otherwise the list visibly animates a
  /// second time).
  bool _committing = false;

  /// Commit-frame restore timer.
  Timer? _restoreTimer;
  late final String _scopeId;

  /// The engine runtime — owned here so the session gate can watch drag
  /// lifecycle transitions and the list can read live reorder maths.
  /// A single-axis list locks that axis in the engine rather than each
  /// render site dropping the sideways component by hand. A grid locks
  /// nothing — both axes carry meaning there.
  late final DragScopeController _dragController = DragScopeController(
    modifiers: switch (component.axis) {
      .vertical => [
        CoreDragModifiers.restrictToVerticalAxis,
      ],
      .horizontal => [
        CoreDragModifiers.restrictToHorizontalAxis,
      ],
      .grid => const [],
    },
  );

  /// The reorder the live drag would commit, recomputed per engine tick.
  CoreSortableResolution _resolution = .none;

  /// The source row's transform as of the last render — the second render
  /// input the rebuild gate has to watch (see [handleEngineUpdate]).
  CoreDragOffset _dragTransform = .zero;

  /// Disposer for the engine subscription.
  void Function()? _unsubscribe;

  /// The keyboard reorder — drives the same engine as the pointer, one
  /// position per key.
  final CoreSortableKeyboard _keyboard = CoreSortableKeyboard();

  /// The handle whose focus is keyboard-visible, for its focus ring.
  int? _focusedHandleIndex;

  /// The row without a handle whose focus is keyboard-visible, for its
  /// focus ring.
  int? _focusedRowIndex;

  /// How many interactive handles are in the tree, per position. A
  /// position with none is a row whose caller left `dragHandle` out.
  final Map<int, int> _placedHandles = {};

  /// Positions whose row takes the keyboard itself, as of the last frame.
  ///
  /// Starts empty — every row is assumed to hold its handle, which is how a
  /// list that places one renders, on the server too. Which handles were
  /// placed is only known once the rows have built, so a row without one is
  /// found after the browser's frame and rendered as a tab stop then. The
  /// server cannot schedule that frame, so its markup has no row tab stops
  /// until the page hydrates.
  Set<int> _keyboardRows = const {};

  /// Whether the handles may have come or gone since [_keyboardRows] was
  /// last checked — the first build, or a new item builder.
  bool _keyboardRowsStale = true;

  /// Whether a check of [_keyboardRows] already waits for the frame to end.
  bool _keyboardRowsCheckScheduled = false;

  /// The press a long-press list is timing — a list lifts one item at a
  /// time, so one tracker serves every row.
  late final SortablePress _press = SortablePress(
    onHeld: handlePressHeld,
    onDrift: handlePressDrift,
  );

  /// The row [_press] went down on.
  int? _pressIndex;

  /// Whether [_press] is a touch, whose release the touch-end carries;
  /// a mouse's or a pen's release comes as a click instead.
  bool _pressByTouch = false;

  /// Disposer for the document listeners that follow [_press].
  void Function()? _stopPressPointer;

  /// Root element id — a caller-supplied id wins (passthrough); else the
  /// generated scope id.
  String get _effectiveScopeId => component.id ?? _scopeId;

  @override
  void initState() {
    super.initState();
    _scopeId = 'co-sortable-${_coSortableIdCounter++}';
    _unsubscribe = _dragController.addListener(handleEngineUpdate);
    _dragController.describeAnnouncement = handleDescribeAnnouncement;
  }

  @override
  void didUpdateComponent(Sortable oldComponent) {
    super.didUpdateComponent(oldComponent);
    // A new item builder may place its handles differently.
    _keyboardRowsStale = true;
  }

  /// Counts the interactive handle at [index] in or out of the tree.
  void handleHandlePlaced(int index, {required bool placed}) {
    final count = (_placedHandles[index] ?? 0) + (placed ? 1 : -1);
    if (count > 0) {
      _placedHandles[index] = count;
    } else {
      _placedHandles.remove(index);
    }
    if (mounted) _scheduleKeyboardRowsCheck();
  }

  /// Settles which rows take the keyboard themselves once the frame that
  /// built them is done — the handles they placed have mounted by then.
  void _scheduleKeyboardRowsCheck() {
    if (_keyboardRowsCheckScheduled || !context.binding.isClient) return;
    _keyboardRowsCheckScheduled = true;
    context.binding.addPostFrameCallback(() {
      _keyboardRowsCheckScheduled = false;
      if (!mounted) return;
      final rows = _canReorder
          ? {
              for (var i = 0; i < component.itemCount; i++)
                if (!_placedHandles.containsKey(i)) i,
            }
          : const <int>{};
      if (rows.length == _keyboardRows.length &&
          rows.containsAll(_keyboardRows)) {
        return;
      }
      setState(() => _keyboardRows = rows);
    });
  }

  /// The reorder [session] currently describes.
  CoreSortableResolution _resolveFor(CoreDragSession session) =>
      CoreSortable.resolve(
        activeId: session.activeId,
        itemIds: _itemIds,
        itemRects: _dragController.registry.itemRects,
        transform: session.transform,
        axis: component.axis,
      );

  /// Builds a drag handle component from the resolver-owned handle slot.
  ///
  /// The handle — not the row — is the drag source: [DragHandle]
  /// registers it as the only activation surface (the same contract as
  /// the Flutter twin's handle wrapper). Row content
  /// stays selectable and a grab anywhere else on the row does nothing.
  ///
  /// The grip glyph renders via [Icon] (`<iconify-icon>` lucide
  /// `grip-vertical`); with no per-instance icon colour it inherits the
  /// handle `<span>`'s `currentColor`.
  ///
  /// A reorderable handle is also the keyboard's way in — focusable, named
  /// after its item and position, and ringed while keyboard focus is on it.
  Component _buildDragHandle(int index, ResolvedSortable resolved) {
    final grip = Icon(
      LucideIcons.gripVertical,
      iconStyle: resolved.iconStyle,
    );
    if (!_canReorder) {
      return Component.element(
        tag: _kSpanTag,
        classes: resolved.handle.className,
        styles: resolved.handle.inlineStyles,
        children: [grip],
      );
    }

    final l10n = CouiLocalizations.of(context);
    final handle = Component.element(
      tag: _kSpanTag,
      classes: resolved.handle.className,
      styles: resolved.handle.inlineStyles,
      attributes: {
        _kHandleAttr: _handleKey(index),
        _kRoleAttr: _kHandleRole,
        'tabindex': '0',
        'aria-label': l10n.sortableHandleLabel(
          CoreSortableKeyboard.positionOf(index),
          component.itemCount,
        ),
        'aria-description': l10n.sortableHandleHint,
      },
      events: {
        'keydown': EventHandlers.createKeyboardEventHandler(
          (event) => handleHandleKeyDown(index, event),
        ),
        'focus': EventHandlers.createElementTargetEventHandler(
          (_, target) => handleHandleFocus(
            index,
            visible: target.matches(':focus-visible'),
          ),
        ),
        'blur': (_) => handleHandleBlur(index),
      },
      children: [grip],
    );

    // The presence count is how the list learns that this row placed its
    // handle — and so that the row is not the keyboard's way in itself. It
    // renders nothing of its own.
    return _SortableHandlePresence(
      index: index,
      onPlaced: handleHandlePlaced,
      child: DragHandle(
        child: FocusOutline(
          focused: _focusedHandleIndex == index,
          focusOutlineStyle: resolved.handleFocusOutlineStyle,
          classes: resolved.handleRing.className,
          child: handle,
        ),
      ),
    );
  }

  /// The value that finds the handle at [index] again after a reorder.
  String _handleKey(int index) => '$_effectiveScopeId:$index';

  /// The id of the row at [index] when it takes the keyboard itself.
  String _rowId(int index) => '$_effectiveScopeId-row-$index';

  /// The markup that makes the row at [index] the keyboard's way in to its
  /// own item: a tab stop, with the handle's hint, found again after a
  /// reorder by [_kRowAttr]. Its content still names it.
  Map<String, String> _keyboardRowAttributes(int index) => {
    'tabindex': '0',
    'aria-description': CouiLocalizations.of(context).sortableHandleHint,
    _kRowAttr: _handleKey(index),
  };

  /// The listeners that make the row at [index] answer the handle's keys.
  ///
  /// `focus` and `blur` do not bubble, so they are the row's own; a key
  /// does, so a key pressed on the content inside the row is left to the
  /// content.
  Map<String, EventCallback> _keyboardRowEvents(int index) => {
    'keydown': EventHandlers.createKeyboardEventHandler((event) {
      if (eventTargetHasId(event, _rowId(index))) {
        handleHandleKeyDown(index, event);
      }
    }),
    'focus': EventHandlers.createElementTargetEventHandler(
      (_, target) =>
          handleRowFocus(index, visible: target.matches(':focus-visible')),
    ),
    'blur': (_) => handleRowBlur(index),
  };

  /// The key a keyboard reorder understands, or `null` for any other key.
  static CoreSortableKey? _sortableKeyOf(String key) => switch (key) {
    ' ' || 'Enter' => .activate,
    'Escape' => .cancel,
    'ArrowUp' => .up,
    'ArrowDown' => .down,
    'ArrowLeft' => .left,
    'ArrowRight' => .right,
    'Home' => .first,
    'End' => .last,
    _ => null,
  };

  /// Routes a key pressed on the handle at [index] into the keyboard
  /// reorder, and speaks a move the engine has no transition for.
  void handleHandleKeyDown(int index, web.KeyboardEvent event) {
    final key = _sortableKeyOf(event.key);
    if (key == null) return;
    // A held Space would pick up and drop on alternate repeats.
    if (key == .activate && event.repeat) {
      event.preventDefault();

      return;
    }

    final result = _keyboard.handleKey(
      key,
      index: index,
      runtime: _dragController.runtime,
      itemIds: _itemIds,
      axis: component.axis,
    );
    if (!result.handled) return;

    event.preventDefault();
    final announcement = result.announcement;
    if (announcement != null) {
      _dragController.announce(_sentenceFor(announcement));
    }
  }

  /// Rings a row without a handle only for keyboard focus, as its handle
  /// would be.
  void handleRowFocus(int index, {required bool visible}) {
    if (!mounted) return;
    final ringed = visible ? index : null;
    if (ringed == _focusedRowIndex) return;
    setState(() => _focusedRowIndex = ringed);
  }

  /// Drops the ring, and abandons a keyboard move whose row lost focus —
  /// to another row, or to the content inside it: either way the next key
  /// no longer reaches the item.
  void handleRowBlur(int index) {
    if (!mounted) return;
    if (_keyboard.isActive && _keyboard.fromIndex == index) {
      _dragController.runtime.cancel(reason: .dismissed);
    }
    if (_focusedRowIndex != index) return;
    setState(() => _focusedRowIndex = null);
  }

  // ─── long press ───────────────────────────────────────────────────────

  /// The listeners a long-press list puts on the row at [index].
  ///
  /// The row keeps the browser's own answer to a touch — a swipe scrolls
  /// the page — so the press is timed here and the page is held still only
  /// once the item is up: a `touchmove` then would scroll, and the
  /// touch-end would tap whatever lies under the finger. The browser's own
  /// answers to a resting press are refused while it rests as well as once
  /// it has lifted the item — the menu a touchscreen opens with
  /// `contextmenu`, and its drag of the link or image under the finger —
  /// since either would race the lift and take the pointer from it.
  Map<String, EventCallback> _longPressEvents(int index) => {
    'pointerdown': EventHandlers.createEventHandler(
      (event) => handleRowPointerDown(index, event),
    ),
    'touchmove': EventHandlers.createEventHandler(_consumeWhileLifted),
    'touchend': EventHandlers.createEventHandler(_consumeWhileLifted),
    'contextmenu': EventHandlers.createEventHandler(_consumeWhilePressed),
    'dragstart': EventHandlers.createEventHandler(_consumeWhilePressed),
  };

  void _consumeWhileLifted(web.Event event) {
    if (_press.lifted && event.cancelable) event.preventDefault();
  }

  void _consumeWhilePressed(web.Event event) {
    if ((_press.holding || _press.lifted) && event.cancelable) {
      event.preventDefault();
    }
  }

  /// A primary pointer went down on the row at [index]: times the press.
  ///
  /// The row's own listener runs before the item's drag source sees the
  /// same event, so the press is armed first and asks the engine at the
  /// deadline whether the item claimed it. Only a press the item can claim
  /// is timed — anywhere on a row without a handle, on the handle of a row
  /// with one — so a press on the content beside a handle keeps its menu
  /// and its drag.
  void handleRowPointerDown(int index, web.Event event) {
    if (!isPrimaryPointerPress(event)) return;
    if (_placedHandles.containsKey(index) &&
        !eventTargetWithin(event, '[$_kHandleAttr]')) {
      return;
    }
    final x = mouseClientX(event);
    final y = mouseClientY(event);
    if (x == null || y == null) return;
    final kind = pointerTypeOf(event);
    _pressIndex = index;
    _pressByTouch = kind == 'touch';
    _press.down(x, y, mouse: kind == 'mouse');
    _stopPressPointer?.call();
    _stopPressPointer = registerDragListeners(
      onMove: (moved) {
        final mx = mouseClientX(moved);
        final my = mouseClientY(moved);
        if (mx != null && my != null) _press.move(mx, my);
      },
      onUp: (_) => _finishPress(released: true),
      onCancel: (_) => _finishPress(released: false),
      downEvent: event,
    );
  }

  /// The press ended — released, or taken by the system.
  void _finishPress({required bool released}) {
    final lifted = _press.lifted;
    if (released) {
      _press.up();
    } else {
      _press.cancel();
    }
    _stopPressPointer?.call();
    _stopPressPointer = null;
    // A touch's release is the touch-end, consumed above; a mouse or a pen
    // makes a click of it in the same task instead.
    if (released && lifted && !_pressByTouch) swallowClickOfRelease();
  }

  /// The press rested for the long-press delay: lifts its item, if the
  /// item claimed the press.
  bool handlePressHeld() {
    final index = _pressIndex;
    if (index == null || !mounted) return false;

    return liftHeldItem(_dragController.runtime, CoreDragId('$index'));
  }

  /// The press drifted past the slop first: it is a scroll, not a lift.
  void handlePressDrift() {
    final index = _pressIndex;
    if (index == null || !mounted) return;
    releaseHeldItem(_dragController.runtime, CoreDragId('$index'));
  }

  /// Rings the handle only for keyboard focus — a pointer grab focuses it
  /// too, and a ring flashing on every drag would read as a glitch.
  void handleHandleFocus(int index, {required bool visible}) {
    if (!mounted) return;
    setState(() => _focusedHandleIndex = visible ? index : null);
  }

  /// Drops the ring, and abandons a keyboard move whose handle lost focus —
  /// the item cannot stay carried by a key the user is no longer pressing
  /// into this list.
  void handleHandleBlur(int index) {
    if (!mounted) return;
    if (_keyboard.isActive && _keyboard.fromIndex == index) {
      _dragController.runtime.cancel(reason: .dismissed);
    }
    if (_focusedHandleIndex != index) return;
    setState(() => _focusedHandleIndex = null);
  }

  /// The fuller sentence for an engine transition during a keyboard move.
  String? handleDescribeAnnouncement(CoreDragAnnouncement announcement) {
    if (!mounted) return null;
    final described = _keyboard.describe(announcement);

    return described == null ? null : _sentenceFor(described);
  }

  String _sentenceFor(CoreSortableAnnouncement announcement) {
    final l10n = CouiLocalizations.of(context);
    final position = announcement.position;
    final count = announcement.count;

    return switch (announcement.kind) {
      .pickedUp => l10n.sortableAnnouncePickedUp(position, count),
      .moved => l10n.sortableAnnounceMoved(position, count),
      .dropped => l10n.sortableAnnounceDropped(position, count),
      .cancelled => l10n.sortableAnnounceCancelled(position, count),
    };
  }

  /// The position an engine item id stands for.
  static int _indexOf(CoreDragId id) => int.parse(id.value);

  /// Tells the caller an item was picked up, by a pointer or a key.
  void handleDragStart(CoreDragStartEvent event) =>
      component.onReorderStart?.call(_indexOf(event.session.activeId));

  /// Forgets a keyboard move the engine ended without a key from here —
  /// the item was removed, or focus left the handle — and tells the caller
  /// the item went back where it started.
  void handleDragCancel(CoreDragCancelEvent event) {
    _keyboard.release();
    component.onReorderEnd?.call(_indexOf(event.session.activeId));
  }

  /// Builds a remove button for the item at [index].
  ///
  /// The unified `Button(variant: .plain, size: .sm, shape: .square)`: the
  /// `plain` variant owns the quiet idle content and the hover, `square`
  /// the equal sides, and `resolved.removeButtonStyle` (raw-forward)
  /// supplies the 32-px side / corner / foreground. The glyph is an
  /// `Icon` child (size from the slot's `leadingIconStyle`; colour null so
  /// it inherits the button foreground).
  Component _buildRemoveButton(int index, ResolvedSortable resolved) {
    final currentOnRemove = component.onRemove;

    return Button(
      onPressed: currentOnRemove == null ? null : () => currentOnRemove(index),
      variant: .plain,
      size: .sm,
      shape: .square,
      buttonStyle: resolved.removeButtonStyle,
      attributes: {
        // The glyph is an icon alone, so the accessible name would be empty.
        // An explicit label gives it the localized string.
        'aria-label': CouiLocalizations.of(context).dismissLabel,
        if (currentOnRemove != null) _kDataIndexAttr: index.toString(),
      },
      child: Icon(
        LucideIcons.x,
        iconStyle: resolved.removeButtonStyle.leadingIconStyle,
      ),
    );
  }

  /// Wraps a row as an engine sortable item: the active row follows the
  /// drag transform under the lifted chrome, sibling rows slide along
  /// their engine-computed displacement, and all motion emission stays
  /// resolver-owned ([composeSortableItem]).
  Component _buildEngineItem(
    int index,
    Component itemContent,
    ResolvedSortable resolved, {
    required double proxyScale,
    required double proxyElevation,
    required Map<String, EventCallback> itemEvents,
  }) {
    final id = CoreDragId('$index');
    final isDragSource = _dragController.activeId == id;
    final displacement = _resolution.displacements[id] ?? .zero;
    final keyboardRow = _keyboardRows.contains(index);
    final longPress = component.dragActivation == .longPress;
    final events = {
      ...itemEvents,
      if (keyboardRow) ..._keyboardRowEvents(index),
      if (longPress) ..._longPressEvents(index),
    };
    final itemChrome = composeSortableItem(
      resolved,
      shiftPx: displacement.y,
      isDragSource: isDragSource,
      suppressTransition: (isDragSource && _dragging) || _committing,
      sessionActive: _dragging || _committing,
      dragOffsetY: isDragSource ? _dragController.transformOf(id).y : 0,
      proxyScale: proxyScale,
      proxyElevation: proxyElevation,
      shiftXPx: displacement.x,
      dragOffsetX: isDragSource ? _dragController.transformOf(id).x : 0,
      ringed: keyboardRow && _focusedRowIndex == index,
    );

    return DragItem(
      id: id,
      // A long press waits out the delay in the engine too, so a move
      // before the press tracker's verdict cannot lift the item early.
      activationConstraint: longPress
          ? const CoreDragActivationConstraint(
              delay: CoreSortableContract.longPressDelay,
            )
          : CoreDragItemContract.defaultActivationConstraint,
      // The handle — or a row without one — owns the keyboard path, one
      // position per key with the position announced, so the item is not a
      // second, pixel-stepping tab stop in front of it.
      keyboardDraggable: false,
      onDragStart: handleDragStart,
      onDragEnd: handleDragEnd,
      onDragCancel: handleDragCancel,
      child: Component.element(
        tag: _kDivTag,
        id: keyboardRow ? _rowId(index) : null,
        classes: itemChrome.className,
        styles: itemChrome.inlineStyles,
        attributes: {
          _kDataIndexAttr: index.toString(),
          _kRoleAttr: _kListItemRole,
          if (keyboardRow) ..._keyboardRowAttributes(index),
        },
        events: events.isEmpty ? null : events,
        children: [itemContent, _buildItemTouchTarget(resolved)],
      ),
    );
  }

  /// The element at the end of a row that holds the row's pointer region —
  /// see [ResolvedSortable.itemTouchTarget]. Empty and hidden from
  /// assistive technology: it draws nothing and names nothing, it only
  /// widens where a pointer reaches the row.
  Component _buildItemTouchTarget(ResolvedSortable resolved) {
    final chrome = resolved.itemTouchTarget;

    return Component.element(
      tag: _kDivTag,
      classes: chrome.className,
      styles: chrome.inlineStyles,
      attributes: const {'aria-hidden': 'true'},
    );
  }

  @override
  void dispose() {
    _restoreTimer?.cancel();
    _stopPressPointer?.call();
    _press.dispose();
    _unsubscribe?.call();
    _dragController
      ..describeAnnouncement = null
      ..dispose();
    super.dispose();
  }

  /// Recomputes the live reorder on every engine tick.
  ///
  /// Resolving landing index and sibling displacement in one call is what
  /// keeps the preview honest: the row the user sees open up is the slot
  /// the drop commits to, because both read the same resolution.
  ///
  /// The gate has to watch the live transform as well, because the source
  /// row's rendered position reads it directly
  /// (`_dragController.transformOf`) at build time — the resolution is not
  /// the only render input. Watching the resolution alone froze the row
  /// exactly where the resolution stops varying: `CoreSortable.resolve`
  /// returns the **constant** `.none` for the whole home-slot dead zone
  /// (`toIndex == fromIndex`), so a grab that hovered its own slot skipped
  /// every rebuild there and the row sat still under a moving pointer,
  /// then snapped a slot's worth the moment it crossed out. Measured on
  /// the docs list: frozen for 48 px of travel, then one 48 px jump.
  ///
  /// Outside that zone the displacements vary with the transform, so the
  /// old gate happened to pass on every tick — which is why the freeze
  /// showed up only over the item's own slot and read as the drag being
  /// choppy rather than as a stuck frame.
  void handleEngineUpdate() {
    final session = _dragController.session;
    final dragging = session != null;
    final resolution = session == null
        ? CoreSortableResolution.none
        : _resolveFor(session);
    final transform = session == null
        ? CoreDragOffset.zero
        : _dragController.transformOf(session.activeId);

    if (dragging == _dragging &&
        resolution == _resolution &&
        transform == _dragTransform) {
      return;
    }

    setState(() {
      _dragging = dragging;
      _resolution = resolution;
      _dragTransform = transform;
    });
  }

  List<CoreDragId> get _itemIds => [
    for (var i = 0; i < component.itemCount; i++) CoreDragId('$i'),
  ];

  /// Commits the reorder the drag previewed — the parent applies the new
  /// order while every row's transition is suppressed for the commit frame,
  /// so the content swap lands motionless (the rows already sit at their
  /// target slots visually).
  void handleDragEnd(CoreDragEndEvent event) {
    // Resolve from the session the drop ended with rather than the cached
    // preview: the engine goes idle before it reports the end, which has
    // already cleared that cache. Same function over the same rects and
    // transform, so the commit still matches what the preview showed.
    final resolution = _resolveFor(event.session);
    if (!resolution.moves) {
      component.onReorderEnd?.call(_indexOf(event.session.activeId));

      return;
    }

    // The rows are positional, so after the parent reorders its data the
    // item the keyboard carried sits under the handle at its new position —
    // or is the row there, when it has no handle. Focus follows it, or the
    // next arrow would move a different item.
    if (event.session.inputKind == .keyboard) {
      final landed = _handleKey(resolution.toIndex);
      focusElementBySelector(
        _keyboardRows.contains(resolution.toIndex)
            ? '[$_kRowAttr="$landed"]'
            : '[$_kHandleAttr="$landed"]',
      );
    }

    setState(() {
      _committing = true;
      _resolution = .none;
    });
    _restoreTimer?.cancel();
    _restoreTimer = Timer(_kTransitionRestoreDelay, () {
      _restoreTimer = null;
      if (!mounted) return;
      setState(() => _committing = false);
    });
    component.onReorder?.call(resolution.fromIndex, resolution.toIndex);
    component.onReorderEnd?.call(resolution.toIndex);
  }

  /// Whether items can be reordered — mirrors the Flutter twin's
  /// `enabled && onReorder != null` gate.
  bool get _canReorder => component.enabled && component.onReorder != null;

  /// The element that holds [Sortable.trailing] after the rows, or `null`
  /// without one.
  ///
  /// A direct child of the list like a row, so the list's `gap` and grid
  /// place it where the next row would go — but none of a row's classes,
  /// styles, index or events: no drag item wraps it, so the engine never
  /// measures it, never moves it aside and never lands an item on it.
  /// `role="listitem"` because a list owns list items only; the trailing's
  /// own content (an "add" button) would otherwise be a child the list
  /// does not allow.
  ///
  /// Keyed, because it moves along the children whenever the item count
  /// changes — the tile that adds an item is the usual trailing — and a
  /// list that cannot reorder renders its rows as the same kind of `<div>`,
  /// which an unkeyed trailing would be matched against.
  Component? _buildTrailing(ResolvedSortable resolved) {
    final trailing = component.trailing;
    if (trailing == null) return null;
    final chrome = resolved.trailing;

    return Component.element(
      key: _kTrailingKey,
      tag: _kDivTag,
      classes: chrome.className.isEmpty ? null : chrome.className,
      styles: chrome.inlineStyles,
      attributes: const {_kRoleAttr: _kListItemRole, _kTrailingAttr: ''},
      children: [trailing],
    );
  }

  @override
  Component build(BuildContext context) {
    final resolved = resolveSortable(
      context,
      enabled: component.enabled,
      axis: component.axis,
      columns: component.columns,
      // Only a list that can reorder lifts anything; the others keep their
      // rows' text selectable.
      dragActivation: _canReorder
          ? component.dragActivation
          : CoreSortableContract.defaultDragActivation,
      sortableStyle: component.sortableStyle,
    );
    if (_keyboardRowsStale) {
      _keyboardRowsStale = false;
      _scheduleKeyboardRowsCheck();
    }
    final runtime = resolveSortableRuntime(
      context,
      sortableStyle: component.sortableStyle,
    );
    final showsRemove = component.removable && component.onRemove != null;

    final items = <Component>[];

    final hoverOverride = runtime.hoverColor;

    for (var i = 0; i < component.itemCount; i++) {
      final dragHandle = _buildDragHandle(i, resolved);
      final removeButton = showsRemove ? _buildRemoveButton(i, resolved) : null;

      final itemContent = component.itemBuilder(i, dragHandle, removeButton);

      final itemEvents = <String, EventCallback>{
        if (component.enabled && hoverOverride != null)
          'mouseenter': EventHandlers.createMouseCurrentTargetEventHandler((
            _,
            currentTarget,
          ) {
            currentTarget.style.backgroundColor = hoverOverride;
          }),
        if (component.enabled && hoverOverride != null)
          'mouseleave': EventHandlers.createMouseCurrentTargetEventHandler((
            _,
            currentTarget,
          ) {
            currentTarget.style.backgroundColor = '';
          }),
      };

      if (_canReorder) {
        items.add(
          _buildEngineItem(
            i,
            itemContent,
            resolved,
            proxyScale: runtime.proxyScale,
            proxyElevation: runtime.proxyElevation,
            itemEvents: itemEvents,
          ),
        );
      } else {
        final itemChrome = composeSortableItem(
          resolved,
          shiftPx: 0,
          isDragSource: false,
          suppressTransition: false,
          sessionActive: false,
          dragOffsetY: 0,
          proxyScale: runtime.proxyScale,
          proxyElevation: runtime.proxyElevation,
        );
        items.add(
          Component.element(
            tag: _kDivTag,
            classes: itemChrome.className,
            styles: itemChrome.inlineStyles,
            attributes: {
              _kDataIndexAttr: i.toString(),
              _kRoleAttr: _kListItemRole,
            },
            events: itemEvents.isEmpty ? null : itemEvents,
            children: [itemContent, _buildItemTouchTarget(resolved)],
          ),
        );
      }
    }

    final sessionRootStyles = _dragging
        ? const Styles(raw: {'cursor': 'grabbing'})
        : null;
    final rootStyles = component.css != null || sessionRootStyles != null
        ? Styles.combine([
            ?resolved.root.inlineStyles,
            ?sessionRootStyles,
            ?component.css,
          ])
        : resolved.root.inlineStyles;

    final rootAttributes = {
      ...component.componentAttributes,
      _kRoleAttr: _kListRole,
    };

    final rootEvents = component.events;

    final root = Component.element(
      tag: _kDivTag,
      id: _effectiveScopeId,
      classes: component.rootClasses(resolved.root.className),
      styles: rootStyles,
      attributes: rootAttributes,
      events: rootEvents.isEmpty ? null : rootEvents,
      children: [...items, ?_buildTrailing(resolved)],
    );

    // The scope wraps the list and adopts it as the measurement origin,
    // rather than sitting inside it — the same shape the Flutter twin has.
    // Rows have to stay *direct* children of this element: it carries the
    // flex `gap`, and `gap` only separates children it owns, so a scope box
    // in between would leave the rows touching.
    return _canReorder
        ? DragScope(
            controller: _dragController,
            originElementId: _effectiveScopeId,
            child: root,
          )
        : root;
  }
}

/// Chain sugar mirroring the Flutter `Sortable.withStyle` extension —
/// merges a [CoreSortableStyle] patch into [Sortable.sortableStyle] via
/// the existing [Sortable.copyWith].
///
/// Later `.withStyle(...)` calls in a chain win on conflicting fields
/// (matches `CoreSortableStyle.merge` right-side-wins semantics).
extension SortableStyleChain on Sortable {
  /// Returns a copy of this [Sortable] with [patch] merged into
  /// [sortableStyle] (patch fields win on conflict).
  Sortable withStyle(CoreSortableStyle patch) => copyWith(
    sortableStyle: (sortableStyle ?? const CoreSortableStyle()).merge(patch),
  );
}

/// Counts one interactive handle in for as long as it is in the tree.
///
/// A row only learns whether its caller placed the handle by the handle
/// mounting, so the handle reports itself — from [State.initState] and
/// [State.dispose], which never rebuild the list from inside its own build.
/// It renders its child and nothing else.
class _SortableHandlePresence extends StatefulComponent {
  const _SortableHandlePresence({
    required this.index,
    required this.onPlaced,
    required this.child,
  });

  final int index;
  final void Function(int index, {required bool placed}) onPlaced;
  final Component child;

  @override
  State<_SortableHandlePresence> createState() =>
      _SortableHandlePresenceState();
}

class _SortableHandlePresenceState extends State<_SortableHandlePresence> {
  @override
  void initState() {
    super.initState();
    component.onPlaced(component.index, placed: true);
  }

  @override
  void didUpdateComponent(_SortableHandlePresence oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.index == component.index) return;
    oldComponent.onPlaced(oldComponent.index, placed: false);
    component.onPlaced(component.index, placed: true);
  }

  @override
  void dispose() {
    component.onPlaced(component.index, placed: false);
    super.dispose();
  }

  @override
  Component build(BuildContext context) => component.child;
}

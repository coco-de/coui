import 'dart:async';

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/services.dart';

/// How long a run of typed letters stays open. A pause longer than this
/// starts a new search. The Web side uses the same interval.
const Duration kRovingTypeaheadWindow = Duration(
  milliseconds: CoreDuration.slow,
);

/// Builds the items of a [RovingFocusGroup]. Item `i` takes `nodes[i]` as
/// its focus node.
typedef RovingFocusBuilder =
    Widget Function(BuildContext context, List<FocusNode> nodes);

/// Makes a run of focusable items one tab stop and moves focus between them
/// with the arrow keys, Home and End, and with typed letters when it is
/// given [labels].
///
/// This is the roving focus of the WAI-ARIA composite patterns (tabs, menu,
/// menubar, radio group), and what the Web side does in its
/// `roving_focus.dart`: from outside the group is one stop, the arrow keys
/// walk it, and Tab leaves it.
///
/// The group owns one [FocusNode] for each item and hands them to
/// [builder]. Every node but the tab stop skips Tab traversal, which is the
/// Flutter form of `tabindex="-1"`: the item still takes focus when an
/// arrow key asks for it.
///
/// While an item holds focus, that item is the stop. Tab and Shift+Tab
/// then leave the group from any item, and never land on another item of
/// it on the way out.
///
/// Internal to the kit. It is not exported.
class RovingFocusGroup extends StatefulWidget {
  /// Creates a roving focus group of [count] items.
  const RovingFocusGroup({
    super.key,
    required this.count,
    required this.builder,
    this.tabStop,
    this.axis = Axis.horizontal,
    this.bothAxes = false,
    this.wrap = true,
    this.isEnabled,
    this.onMove,
    this.labels,
    this.controller,
  });

  /// How many items the group holds.
  final int count;

  /// Builds the items around the focus nodes of the group.
  final RovingFocusBuilder builder;

  /// The item Tab lands on when it enters the group, such as the selected
  /// tab.
  ///
  /// When it is null, out of range or disabled, the stop is the item that
  /// last held focus, and the first enabled item until one has.
  final int? tabStop;

  /// The direction the items run in. Left and Right walk a horizontal
  /// group, Up and Down a vertical one. The other pair is not handled, so it
  /// stays with whatever is around the group.
  final Axis axis;

  /// Whether both arrow pairs walk the group: Right and Down forward, Left
  /// and Up back. A radio group does this.
  final bool bothAxes;

  /// Whether the ends join. Without it the first and the last item are
  /// walls.
  final bool wrap;

  /// Whether item `index` can take focus. A disabled item is stepped over.
  /// Every item is enabled when this is null.
  final bool Function(int index)? isEnabled;

  /// Runs after a key of the group went to item `index`, for a group whose
  /// choice follows focus. It also runs when the key lands on the item that
  /// already holds focus, such as Home on the first item.
  final ValueChanged<int>? onMove;

  /// The label of each item, for a group that moves focus to the item a
  /// typed letter names, as a menu does. Null for a group without that.
  ///
  /// Letters typed within [kRovingTypeaheadWindow] of each other form one
  /// run, and focus goes to the first item whose label starts with it. One
  /// letter typed again goes on to the next item with that letter.
  final List<String>? labels;

  /// Lets a widget outside the group send focus to its first or its last
  /// item, as a menubar does when Down or Up opens a menu.
  final RovingFocusController? controller;

  @override
  State<RovingFocusGroup> createState() => _RovingFocusGroupState();
}

/// Sends focus to the first or the last item of a [RovingFocusGroup] from
/// outside it.
///
/// A request can come before the group exists: a menubar asks for the first
/// row of a menu it has only just started to open. [focusEnd] can keep such
/// a request for the next group that takes this controller.
class RovingFocusController {
  _RovingFocusGroupState? _group;

  /// The end the next group to attach takes focus on: true for the last
  /// item, false for the first, null when nothing is asked.
  bool? _pendingLast;

  /// Moves focus to the first item of the attached group, or to the last
  /// one with [last]. Does nothing when no group is attached.
  ///
  /// With [onNextAttach] the group that is attached now is left alone, and
  /// the next group to attach takes focus on that end as it appears.
  void focusEnd({required bool last, bool onNextAttach = false}) {
    if (onNextAttach) {
      _pendingLast = last;

      return;
    }
    _group?._focusEnd(last: last);
  }

  /// Forgets a request that no group has answered.
  void cancel() => _pendingLast = null;

  void _attach(_RovingFocusGroupState group) {
    _group = group;
    final last = _pendingLast;
    _pendingLast = null;
    if (last != null) group._focusEnd(last: last);
  }

  void _detach(_RovingFocusGroupState group) {
    if (identical(_group, group)) _group = null;
  }
}

/// Hands a [RovingFocusController] to the group of the widget built under
/// it, for a widget that takes no controller as a parameter.
class RovingFocusControllerScope extends InheritedWidget {
  /// Hands [controller] to the group in [child].
  const RovingFocusControllerScope({
    super.key,
    required this.controller,
    required super.child,
  });

  /// The controller the group takes.
  final RovingFocusController controller;

  /// The controller handed down at [context], or null outside a scope.
  static RovingFocusController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<RovingFocusControllerScope>()
      ?.controller;

  @override
  bool updateShouldNotify(RovingFocusControllerScope oldWidget) =>
      !identical(controller, oldWidget.controller);
}

/// Hands a node of a [RovingFocusGroup] to the row built under it, for a
/// row widget that takes no focus node as a parameter.
///
/// The row reads [maybeOf] and gives the node to its own focusable. Around
/// its own content the row puts a scope without a node, so that the node
/// stops at the row.
class RovingFocusNodeScope extends InheritedWidget {
  /// Hands [node] to the row in [child], or keeps the node of a scope
  /// further up from [child] when [node] is null.
  const RovingFocusNodeScope({
    super.key,
    required this.node,
    required super.child,
  });

  /// The node the row takes, or null for none.
  final FocusNode? node;

  /// The node handed to the row at [context], or null outside a scope.
  static FocusNode? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RovingFocusNodeScope>()?.node;

  @override
  bool updateShouldNotify(RovingFocusNodeScope oldWidget) =>
      !identical(node, oldWidget.node);
}

class _RovingFocusGroupState extends State<RovingFocusGroup> {
  final List<FocusNode> _nodes = [];

  /// The item that holds focus now, if one does.
  FocusNode? _focused;

  /// The item that last held focus, by node, so that it survives a change
  /// of [RovingFocusGroup.count].
  FocusNode? _lastFocused;

  /// The letters of the run that is open, in lower case.
  String _typed = '';

  /// Closes the run when no letter follows in time.
  Timer? _typedTimer;

  @override
  void initState() {
    super.initState();
    _syncNodes();
    widget.controller?._attach(this);
  }

  @override
  void didUpdateWidget(RovingFocusGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNodes();
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this);
    }
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    _typedTimer?.cancel();
    for (final node in _nodes) {
      node
        ..removeListener(_handleFocusChange)
        ..dispose();
    }
    super.dispose();
  }

  bool _isEnabled(int index) => widget.isEnabled?.call(index) ?? true;

  /// Grows or shrinks the node list to [RovingFocusGroup.count].
  void _syncNodes() {
    while (_nodes.length > widget.count) {
      final node = _nodes.removeLast();
      if (identical(node, _focused)) _focused = null;
      if (identical(node, _lastFocused)) _lastFocused = null;
      node
        ..removeListener(_handleFocusChange)
        ..dispose();
    }
    while (_nodes.length < widget.count) {
      _nodes.add(
        FocusNode(debugLabel: 'RovingFocusGroup item ${_nodes.length}')
          ..addListener(_handleFocusChange),
      );
    }
  }

  /// Follows focus as it enters the group, moves in it and leaves it. The
  /// tab stop is marked in the next build and not here: a node that changes
  /// how it is traversed while the focus manager is telling its listeners
  /// about a change breaks that round.
  void _handleFocusChange() {
    final focused = _nodes.where((node) => node.hasFocus).firstOrNull;
    if (identical(focused, _focused)) return;
    setState(() {
      _focused = focused;
      _lastFocused = focused ?? _lastFocused;
    });
  }

  /// The index Tab lands on, or null when no item is enabled.
  int? get _tabStop {
    // The item that holds focus is the only stop. With a second one, Tab
    // from an item before the stated stop would land on that stop and not
    // leave the group.
    final focused = _focused == null ? -1 : _nodes.indexOf(_focused!);
    if (focused >= 0) return focused;
    final stated = widget.tabStop;
    if (stated != null &&
        stated >= 0 &&
        stated < _nodes.length &&
        _isEnabled(stated)) {
      return stated;
    }
    final last = _lastFocused == null ? -1 : _nodes.indexOf(_lastFocused!);
    if (last >= 0 && _isEnabled(last)) return last;
    for (var index = 0; index < _nodes.length; index++) {
      if (_isEnabled(index)) return index;
    }

    return null;
  }

  void _markTabStop() {
    final stop = _tabStop;
    for (var index = 0; index < _nodes.length; index++) {
      _nodes[index].skipTraversal = index != stop;
    }
  }

  /// How far [key] steps along the group: 1 forward, -1 back, or null when
  /// the key is not an arrow this group walks.
  int? _stepOf(LogicalKeyboardKey key) {
    final horizontal = widget.bothAxes || widget.axis == Axis.horizontal;
    final vertical = widget.bothAxes || widget.axis == Axis.vertical;
    // Right is forward where text runs left to right, and back where it
    // runs right to left: the key follows what the eye sees.
    final reading = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    if (horizontal && key == LogicalKeyboardKey.arrowRight) return reading;
    if (horizontal && key == LogicalKeyboardKey.arrowLeft) return -reading;
    if (vertical && key == LogicalKeyboardKey.arrowDown) return 1;
    if (vertical && key == LogicalKeyboardKey.arrowUp) return -1;

    return null;
  }

  /// The enabled item [step] away from [current], or null when a wall is
  /// in the way. With the ends joined it is [current] itself when no other
  /// item is enabled.
  int? _stepFrom(int current, int step) {
    final count = _nodes.length;
    var index = current;
    for (var tries = 0; tries < count; tries++) {
      index += step;
      if (widget.wrap) {
        index = (index % count + count) % count;
      } else if (index < 0 || index >= count) {
        return null;
      }
      if (index == current || _isEnabled(index)) return index;
    }

    return null;
  }

  /// The first enabled item from [start] in the direction of [step].
  int? _firstEnabled(int start, int step) {
    for (
      var index = start;
      index >= 0 && index < _nodes.length;
      index += step
    ) {
      if (_isEnabled(index)) return index;
    }

    return null;
  }

  /// The item a typed [character] names, searching from [current], or null
  /// when the character is not part of a search or nothing matches.
  ///
  /// A space that would start a run is no search: it is the key that
  /// activates the item focus is on.
  int? _typeaheadTarget(String character, int current) {
    final labels = widget.labels;
    if (labels == null || labels.length != _nodes.length) return null;
    if (_typed.isEmpty && character == ' ') return null;
    _typed += character.toLowerCase();
    _typedTimer?.cancel();
    _typedTimer = Timer(kRovingTypeaheadWindow, () => _typed = '');

    // One letter typed again means the next item with that letter, and not
    // an item that starts with the letter twice.
    // Counted in characters as a reader sees them: an emoji is one, and
    // more than one code unit.
    final repeated = _typed.characters.toSet().length == 1;
    final query = repeated ? _typed.characters.first : _typed;
    final start = repeated ? current + 1 : current;
    for (var offset = 0; offset < labels.length; offset++) {
      final index = (start + offset) % labels.length;
      if (_isEnabled(index) && labels[index].toLowerCase().startsWith(query)) {
        return index;
      }
    }

    return null;
  }

  /// The item the letter of [event] names, or null when the event carries
  /// no single printable character or the group has no labels.
  int? _typedTarget(KeyEvent event, int current) {
    final character = event.character;
    if (character == null || character.characters.length != 1) return null;
    // A control character, such as the one Enter or Tab carries.
    if (character.codeUnitAt(0) < 0x20 || character.codeUnitAt(0) == 0x7f) {
      return null;
    }

    return _typeaheadTarget(character, current);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    // A chord belongs to the application: Alt+Left is "back" in a browser.
    if (keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    // The item itself, and not something focusable inside it: a text field
    // in an item keeps its arrows.
    final current = _nodes.indexWhere((item) => item.hasPrimaryFocus);
    if (current < 0) return KeyEventResult.ignored;

    final key = event.logicalKey;
    // Shift is a chord for the keys that move, and only picks the case of
    // a typed letter.
    final shifted = keyboard.isShiftPressed;
    final step = shifted ? null : _stepOf(key);
    final int? target;
    if (step != null) {
      target = _stepFrom(current, step);
    } else if (!shifted && key == LogicalKeyboardKey.home) {
      target = _firstEnabled(0, 1);
    } else if (!shifted && key == LogicalKeyboardKey.end) {
      target = _firstEnabled(_nodes.length - 1, -1);
    } else {
      target = _typedTarget(event, current);
      if (target == null) return KeyEventResult.ignored;
    }
    // The key is the group's even when it has nowhere to go. Passing it on
    // would let the application move focus out of the group with it.
    if (target == null) return KeyEventResult.handled;
    if (target != current) _moveTo(target, forward: target > current);
    // Also when the key lands on the item focus is on, such as Home on the
    // first item: a group whose choice follows focus chooses that item.
    widget.onMove?.call(target);

    return KeyEventResult.handled;
  }

  /// Moves focus to the first enabled item, or to the last one with [last],
  /// for a [RovingFocusController].
  ///
  /// The group may not have built yet. A node that no widget has taken
  /// keeps the request until one does, and the item is brought into view
  /// once it is laid out.
  void _focusEnd({required bool last}) {
    final target = last
        ? _firstEnabled(_nodes.length - 1, -1)
        : _firstEnabled(0, 1);
    if (target == null) return;
    // The stop follows with the build that the change of focus asks for.
    final node = _nodes[target]..requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final item = node.context;
      if (!mounted || item == null || !node.hasFocus) return;
      Scrollable.ensureVisible(
        item,
        alignmentPolicy: last ? .keepVisibleAtEnd : .keepVisibleAtStart,
      ).ignore();
    });
  }

  /// Moves focus to item [target] and brings it into view.
  void _moveTo(int target, {required bool forward}) {
    final node = _nodes[target]..requestFocus();
    // The stop moves with the key and does not wait for the next build: a
    // Tab that follows in the same frame leaves the group from the item
    // the key went to. A key handler is not a focus listener, so the nodes
    // can change how they are traversed here.
    for (var index = 0; index < _nodes.length; index++) {
      _nodes[index].skipTraversal = index != target;
    }
    // The framework's own traversal scrolls to the widget it focuses. A
    // bare request for focus does not, and would leave the item a key
    // chose outside of what the user sees.
    final item = node.context;
    if (item == null) return;
    Scrollable.ensureVisible(
      item,
      alignmentPolicy: forward ? .keepVisibleAtEnd : .keepVisibleAtStart,
    ).ignore();
  }

  @override
  Widget build(BuildContext context) {
    _markTabStop();

    // The wrapper only listens for keys. With its semantics it would put an
    // empty node above the items.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _handleKeyEvent,
      child: widget.builder(context, List.unmodifiable(_nodes)),
    );
  }
}

/// Where a Web `ContextMenu` that docks beside its child puts its panel, in
/// the overlay positioner's terms.
///
/// The part of the dock with no DOM in it: `context_menu.dart` measures the
/// child where the browser has it and hands the box here, together with what
/// the positioner measured, so the VM tests read the same arithmetic the page
/// runs. The rule itself is `CoreContextMenuDock`, the one Flutter reads.
library;

import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/components/menu/context_menu/context_menu_press.dart';
import 'package:coui_web/src/overlay/positioning/positioner.dart';
import 'package:coui_web/src/overlay/positioning/rect.dart';

/// Docks a panel of [panel]'s size beside the [child] — its box in client
/// coordinates — inside [viewport], or returns `null` when neither side of
/// the child has the room (the positioner then places the panel at the
/// pointer, as a menu that does not dock).
///
/// The room is the viewport less its padding, the room the positioner keeps
/// every panel in. A child that lifts is docked beside its lifted copy at the
/// full lift: [liftScale] is the copy's size (1 for a child that does not
/// lift), and the box is scaled about its centre by it. [gap] is the style's
/// `menuOffset`, and [rtl] whether the child reads right to left.
OverlayPosition? dockContextMenuPanel({
  required ContextMenuBox child,
  required OverlaySize panel,
  required OverlayViewport viewport,
  required double gap,
  required bool rtl,
  double liftScale = 1,
}) {
  final placement = CoreContextMenuDock.place(
    child: CoreContextMenuDock.lifted(
      CoreMenuBox.fromLTWH(child.left, child.top, child.width, child.height),
      liftScale: liftScale,
    ),
    menuWidth: panel.width,
    menuHeight: panel.height,
    viewport: CoreMenuBox(
      left: viewport.paddingLeft,
      top: viewport.paddingTop,
      right: viewport.width - viewport.paddingRight,
      bottom: viewport.height - viewport.paddingBottom,
    ),
    gap: gap,
    direction: rtl ? CoreTextDirection.rtl : CoreTextDirection.ltr,
  );

  return placement == null
      ? null
      : OverlayPosition(left: placement.box.left, top: placement.box.top);
}

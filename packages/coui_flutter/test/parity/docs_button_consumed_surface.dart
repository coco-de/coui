import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' show DecoratedBox, Element, Widget;

/// Typed consumed objects only; semantic entry authorization stays outside.
abstract interface class NativeButtonConsumedSurface {
  coui.Button get button;
  RenderBox get geometry;
  Element get paintElement;
  RenderDecoratedBox get paint;
  Element get textElement;
  RenderParagraph get text;
  Element get interactionElement;
  RenderObject? get captureCoordinateRoot;
  void requireCurrent();
}

abstract interface class NativeButtonConsumedPaddingRoles {
  NativeButtonConsumedSurface get surface;
  TextDirection? get textDirection;
  EdgeInsets get ownPadding;
  EdgeInsets get borderInsets;
  EdgeInsets get renderedPadding;
  void requireCurrent();
}

Element nativeButtonProductionPaint(Element root, coui.Button button) {
  final content = nativeButtonProductionContent(root, button).content;
  final supplied = [button.child, button.leading, button.trailing];
  final candidates = <Element>[];
  void visit(Element e) {
    if (supplied.any((input) => identical(e.widget, input))) return;
    if (e.widget is DecoratedBox && e.renderObject is RenderDecoratedBox) {
      candidates.add(e);
    }
    e.visitChildren(visit);
  }

  visit(content);
  if (candidates.length != 1) {
    throw StateError(
      'DOCS_CAPTURE_SURFACE_UNPROVED: production paint ambiguity',
    );
  }
  return candidates.single;
}

({Element focus, Element interaction, Element content})
nativeButtonProductionContent(
  Element root,
  coui.Button button,
) {
  final supplied = [button.child, button.leading, button.trailing];
  final focusOwners = <Element>[];
  void visit(Element e) {
    if (supplied.any((input) => identical(e.widget, input))) return;
    if (e.widget is coui.FocusOutline) focusOwners.add(e);
    e.visitChildren(visit);
  }

  root.visitChildren(visit);
  if (focusOwners.length != 1) {
    throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: exterior focus ambiguity');
  }
  final focus = focusOwners.single;
  final focusInput = focus.widget as coui.FocusOutline;
  // Button.build declares this public forwarded child. FocusOutline's other
  // Stack children paint the exterior ring, even while transparent. They are
  // never candidates for the component's fill/padding owner.
  final interaction = nativeButtonIdentityDescendant(focus, focusInput.child);
  final interactionInput = interaction.widget;
  if (interactionInput is! coui.Clickable || interactionInput.focusOutline) {
    throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: production interaction');
  }
  final content = nativeButtonIdentityDescendant(
    interaction,
    interactionInput.child,
  );
  return (focus: focus, interaction: interaction, content: content);
}

Element nativeButtonIdentityDescendant(Element root, Widget original) {
  final matches = <Element>[];
  void visit(Element e) {
    if (identical(e.widget, original)) matches.add(e);
    e.visitChildren(visit);
  }

  root.visitChildren(visit);
  if (matches.length != 1) {
    throw StateError('DOCS_CAPTURE_SURFACE_AMBIGUOUS_DECLARED_CHILD');
  }
  return matches.single;
}

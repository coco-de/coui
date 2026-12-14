import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:flutter/rendering.dart' show RenderDecoratedBox;
import 'package:flutter/widgets.dart' show DecoratedBox, Element, Widget;

/// Actual production fill root; supplied Button slots are opaque.
Element nativeButtonRootPaint(Element root, coui.Button button) {
  final content = nativeButtonRootContent(root, button).content;
  final supplied = [button.child, button.leading, button.trailing];
  final candidates = <Element>[];
  void visit(Element element) {
    if (supplied.any((input) => identical(element.widget, input))) return;
    if (element.widget is DecoratedBox &&
        element.renderObject is RenderDecoratedBox) {
      candidates.add(element);
    }
    element.visitChildren(visit);
  }

  visit(content);
  if (candidates.length != 1) {
    throw StateError(
      'DOCS_CAPTURE_SURFACE_UNPROVED: production paint ambiguity',
    );
  }
  return candidates.single;
}

/// Public forwarded return edges, without State or supplied-content reads.
({Element focus, Element interaction, Element content}) nativeButtonRootContent(
  Element root,
  coui.Button button,
) {
  if (!root.mounted || root.dirty || !identical(root.widget, button)) {
    throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: original Button required');
  }
  final supplied = [button.child, button.leading, button.trailing];
  final focusOwners = <Element>[];
  void visit(Element element) {
    if (supplied.any((input) => identical(element.widget, input))) return;
    if (element.widget is coui.FocusOutline) focusOwners.add(element);
    element.visitChildren(visit);
  }

  root.visitChildren(visit);
  if (focusOwners.length != 1) {
    throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: exterior focus ambiguity');
  }
  final focus = focusOwners.single;
  final focusInput = focus.widget as coui.FocusOutline;
  final interaction = _declaredChild(focus, focusInput.child, supplied);
  final input = interaction.widget;
  if (input is! coui.Clickable || input.focusOutline) {
    throw StateError('DOCS_CAPTURE_SURFACE_UNPROVED: production interaction');
  }
  final content = _declaredChild(interaction, input.child, supplied);
  return (focus: focus, interaction: interaction, content: content);
}

// Separate from the existing generic identity finder used by text callers.
Element _declaredChild(Element root, Widget original, List<Widget?> supplied) {
  final matches = <Element>[];
  void visit(Element element) {
    if (identical(element.widget, original)) {
      matches.add(element);
      return;
    }
    if (supplied.any((input) => identical(element.widget, input))) return;
    element.visitChildren(visit);
  }

  root.visitChildren(visit);
  if (matches.length != 1) {
    throw StateError('DOCS_CAPTURE_SURFACE_AMBIGUOUS_DECLARED_CHILD');
  }
  return matches.single;
}

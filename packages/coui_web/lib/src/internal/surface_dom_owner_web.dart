import 'dart:js_interop';

import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

/// Whether this platform has real client DOM registration support.
const bool kSupportsSurfaceDomRegistration = true;

const _kSurfaceOwnerAttribute = 'data-coui-surface-owner';
const _kSurfaceOwnerValue = 'true';

final List<web.Element> _registeredNodes = [];

/// Registers the actual committed normal declaration and returns its revoker.
///
/// Source-internal platform bridge; no package-barrel export or effect writer.
void Function() registerSurfaceDomComponent(
  BuildContext context,
  DomComponent declaration,
  void Function() requireCommitCurrent,
) {
  requireCommitCurrent();
  final element = _onlyDeclaredChild(context, declaration);
  final render = element.renderObject;
  final rawNode = render.node;
  if (rawNode == null || !rawNode.isA<web.Element>()) {
    throw StateError('Normal surface commit has no actual element node.');
  }
  final node = rawNode as web.Element;
  if (!node.isConnected ||
      node.getAttribute(_kSurfaceOwnerAttribute) != _kSurfaceOwnerValue) {
    throw StateError('Normal surface ownership declaration was not committed.');
  }
  requireCommitCurrent();
  if (!identical(_onlyDeclaredChild(context, declaration), element) ||
      !identical(element.renderObject, render) ||
      !identical(render.node, node)) {
    throw StateError('Normal surface element/render/node changed.');
  }
  if (_registeredNodes.any((owned) => identical(owned, node))) {
    throw StateError('Actual surface node already has a normal owner.');
  }
  _registeredNodes.add(node);
  var registered = true;
  return () {
    if (!registered) return;
    registered = false;
    _registeredNodes.removeWhere((owned) => identical(owned, node));
  };
}

DomElement _onlyDeclaredChild(BuildContext context, DomComponent declaration) {
  final children = <Element>[];
  context.visitChildElements(children.add);
  if (children.length != 1 || children.single is! DomElement) {
    throw StateError('One direct normal surface DomElement child required.');
  }
  final child = children.single as DomElement;
  if (!identical(child.component, declaration)) {
    throw StateError('Actual normal surface declaration changed.');
  }
  return child;
}

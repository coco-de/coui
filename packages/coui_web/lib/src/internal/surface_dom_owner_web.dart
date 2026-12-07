import 'dart:js_interop';

import 'package:jaspr/dom.dart' show RawText;
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

/// Whether this platform has real client DOM registration support.
const bool kSupportsSurfaceDomRegistration = true;

const _kStartText = 'coui-surface-owner:start:v1';
const _kEndText = 'coui-surface-owner:end:v1';

final _kBoundaryWhitespaceText = RegExp(r'^[\t\n\f\r ]*$');

final List<web.Element> _registeredNodes = [];

/// Recognizes normal boundary markup, including pending server markup.
///
/// This routing convention is not authentication or a registration receipt.
/// Caller attributes, including data-coui-surface-owner, are not inspected.
bool hasSurfaceDomBoundary(web.Element node) {
  // Pretty SSR may put ASCII whitespace text around the declared comments.
  // This is pending-markup routing only, not the committed-owner guard below.
  var first = node.firstChild;
  while (_isWhitespaceText(first)) {
    first = first!.nextSibling;
  }
  var last = node.lastChild;
  while (_isWhitespaceText(last)) {
    last = last!.previousSibling;
  }
  return _isComment(first, _kStartText) && _isComment(last, _kEndText);
}

bool _isWhitespaceText(web.Node? node) =>
    node != null &&
    node.nodeType == 3 &&
    _kBoundaryWhitespaceText.hasMatch(node.nodeValue ?? '');

bool _isComment(web.Node? node, String text) =>
    node != null && node.nodeType == 8 && node.nodeValue == text;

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
  final start = node.firstChild;
  final end = node.lastChild;
  // A committed normal declaration must have the exact direct edge nodes.
  // Pending SSR whitespace tolerance never establishes registration.
  if (!node.isConnected ||
      !_isComment(start, _kStartText) ||
      !_isComment(end, _kEndText)) {
    throw StateError('Normal surface boundary was not committed.');
  }
  requireCommitCurrent();
  if (!identical(_onlyDeclaredChild(context, declaration), element) ||
      !identical(element.renderObject, render) ||
      !identical(render.node, node) ||
      !identical(node.firstChild, start) ||
      !identical(node.lastChild, end)) {
    throw StateError('Normal surface element/render/boundary changed.');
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
  final authored = declaration.children;
  if (!identical(child.component, declaration) ||
      context is! Element ||
      !identical(context.slot.target, child) ||
      authored == null ||
      authored.length < 2 ||
      authored.first is! RawText ||
      (authored.first as RawText).text != '<!--$_kStartText-->' ||
      authored.last is! RawText ||
      (authored.last as RawText).text != '<!--$_kEndText-->') {
    throw StateError('Actual normal surface declaration changed.');
  }
  final mounted = <Element>[];
  child.visitChildElements(mounted.add);
  if (mounted.length != authored.length ||
      Iterable<int>.generate(authored.length).any(
        (index) => !identical(mounted[index].component, authored[index]),
      )) {
    throw StateError('Actual normal surface boundary children changed.');
  }
  return child;
}

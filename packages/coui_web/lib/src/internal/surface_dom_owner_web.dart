import 'dart:async';
import 'dart:js_interop';

import 'package:coui_web/src/internal/surface_dom_owner_contract.dart';
import 'package:jaspr/dom.dart' show RawText;
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

/// Whether this platform has real client DOM registration support.
const bool kSupportsSurfaceDomRegistration = true;

const _kStartText = 'coui-surface-owner:start:v1';
const _kEndText = 'coui-surface-owner:end:v1';

final _kBoundaryWhitespaceText = RegExp(r'^[\t\n\f\r ]*$');

final Map<web.Element, SurfaceDomOwnerHandle> _owners = Map.identity();
final List<void Function()> _listeners = [];
Completer<void> _changed = Completer<void>();

/// Exact normal registration only; boundary markup alone supplies no lease.
SurfaceDomOwnerHandle? surfaceDomOwnerFor(web.Element node) => _owners[node];

/// Completes when the current owner registry next changes.
Future<void> get surfaceDomOwnersChanged => _changed.future;

/// Listens for normal owner registration or revocation until unsubscribed.
void Function() listenSurfaceDomOwners(void Function() listener) {
  _listeners.add(listener);
  return () => _listeners.remove(listener);
}

void _notifyOwners() {
  final changed = _changed;
  _changed = Completer<void>();
  changed.complete();
  for (final listener in List<void Function()>.of(_listeners)) {
    listener();
  }
}

/// Actual public mount/declaration identity plus normal State commit commands.
class SurfaceDomOwnerHandle {
  SurfaceDomOwnerHandle._(
    this.node,
    this._readCommit,
    this._commitPatch,
  );

  /// The exact client DOM element registered by the normal renderer.
  final web.Element node;
  final SurfaceDomCommitAck Function() _readCommit;
  final SurfaceDomCommitter? _commitPatch;
  final List<void Function()> _revoked = [];
  bool _active = true;

  /// Whether this handle has not yet been revoked.
  bool get active => _active;

  /// Reads the retained commit only while its source and mount remain current.
  SurfaceDomCommitAck readCurrent() {
    if (!_active || !identical(_owners[node], this)) {
      throw StateError('Normal surface source lifetime changed.');
    }
    final ack = _readCommit();
    ack.requireCurrent();
    if (!identical(ack.render.node, node)) {
      throw StateError('Normal surface actual node changed.');
    }
    return ack;
  }

  /// Applies a patch only to this handle's current owner source lifetime.
  Future<SurfaceDomCommitAck> commit(SurfaceDomPatch patch) async {
    final before = readCurrent();
    if (!identical(patch.sourceEpoch, before.sourceEpoch)) {
      throw StateError('Normal surface source lifetime changed.');
    }
    final commit = _commitPatch;
    if (commit == null) {
      throw StateError('Normal surface declaration committer unavailable.');
    }
    final ack = await commit(patch);
    final current = readCurrent();
    if (!identical(current.declaration, ack.declaration) ||
        !identical(ack.sourceEpoch, before.sourceEpoch)) {
      throw StateError('Normal surface declaration acknowledgment changed.');
    }
    return ack;
  }

  /// Registers a revocation listener and returns its unsubscribe callback.
  void Function() onRevoke(void Function() listener) {
    if (!_active) throw StateError('Normal surface source lifetime changed.');
    _revoked.add(listener);
    return () => _revoked.remove(listener);
  }

  void _revoke() {
    if (!_active) return;
    _active = false;
    for (final listener in List<void Function()>.of(_revoked)) {
      listener();
    }
    _revoked.clear();
  }
}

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

/// Derives an acknowledgment from the actual completed normal declaration.
SurfaceDomCommitAck readSurfaceDomCommit(
  BuildContext context,
  DomComponent declaration,
  Object sourceEpoch,
  int sequence,
  void Function() requireSourceCurrent,
) {
  requireSourceCurrent();
  final element = _onlyDeclaredChild(context, declaration);
  final render = element.renderObject;
  final rawNode = render.node;
  if (rawNode == null || !rawNode.isA<web.Element>()) {
    throw StateError('Normal surface commit has no actual element node.');
  }
  final node = rawNode as web.Element;
  final start = node.firstChild;
  final end = node.lastChild;
  void requireCurrent() {
    requireSourceCurrent();
    // Routing may recognize pretty SSR; a committed owner requires exact
    // captured direct comment edges after ordinary client hydration.
    if (!node.isConnected ||
        !_isComment(start, _kStartText) ||
        !_isComment(end, _kEndText) ||
        !identical(_onlyDeclaredChild(context, declaration), element) ||
        !identical(element.renderObject, render) ||
        !identical(render.node, node) ||
        !identical(node.firstChild, start) ||
        !identical(node.lastChild, end)) {
      throw StateError('Normal surface element/render/boundary changed.');
    }
  }

  requireCurrent();
  return SurfaceDomCommitAck(
    sourceEpoch: sourceEpoch,
    sequence: sequence,
    declaration: declaration,
    element: element,
    render: render,
    requireCurrent: requireCurrent,
    actualAttributes: Map<String, String>.unmodifiable({
      for (var index = 0; index < node.attributes.length; index++)
        node.attributes.item(index)!.name: node.attributes.item(index)!.value,
    }),
  );
}

/// Registers a normal declaration; no effect or ID is written here.
void Function() registerSurfaceDomComponent(
  BuildContext context,
  DomComponent declaration,
  void Function() requireCommitCurrent, {
  SurfaceDomCommitAck Function()? readCommit,
  SurfaceDomCommitter? commitPatch,
}) {
  final initial = readSurfaceDomCommit(
    context,
    declaration,
    Object(),
    0,
    requireCommitCurrent,
  );
  final node = initial.render.node! as web.Element;
  if (_owners.containsKey(node)) {
    throw StateError('Actual surface node already has a normal owner.');
  }
  final handle = SurfaceDomOwnerHandle._(
    node,
    readCommit ?? () => initial,
    commitPatch,
  );
  _owners[node] = handle;
  _notifyOwners();
  var registered = true;
  return () {
    if (!registered) return;
    registered = false;
    if (identical(_owners[node], handle)) _owners.remove(node);
    handle._revoke();
    _notifyOwners();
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

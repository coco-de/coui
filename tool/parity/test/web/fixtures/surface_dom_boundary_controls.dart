import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/src/internal/surface_dom_owner_web.dart' as owner_web;
import 'package:jaspr/client.dart' as client;
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'surface_dom_boundary_fixture.dart';

// A test commit deadline, not a product animation duration.
const _kCommitDeadline = Duration(seconds: 2);

@JS('__COUI_SURFACE_DOM_BOUNDARY__')
external set _bridge(JSFunction value);

bool _used = false;

/// One invocation per fresh document. Root supplies a genuine SSR body for
/// hydrate; the client never creates or rewrites server boundary markup.
void main() {
  _bridge = ((JSString command) => _dispatch(command.toDart).toJS).toJS;
}

Future<JSString> _dispatch(String command) async {
  try {
    return jsonEncode(await runSurfaceDomBoundaryControl(command)).toJS;
  } on Object catch (error, stack) {
    return jsonEncode({
      'passed': false,
      'command': command,
      'error': '$error',
      'stack': '$stack',
    }).toJS;
  }
}

Future<Map<String, Object?>> runSurfaceDomBoundaryControl(
  String command,
) async {
  if (_used) throw StateError('One control per fresh document required.');
  _used = true;
  if (!const {
    'client-mount',
    'hydrate',
    'update-remove-remount',
  }.contains(command)) {
    throw ArgumentError.value(command, 'command');
  }
  // IDs locate the pre-mount test prerequisites only. All post-mount ownership
  // checks below start from exact retained public Component/Element objects.
  final oldRoot = web.document.getElementById('boundary-raw-id');
  final oldNormal = web.document.getElementById('boundary-normal-button');
  final oldStart = _oldBoundaryComment(oldRoot, 'coui-surface-owner:start:v1');
  final oldEnd = _oldBoundaryComment(oldRoot, 'coui-surface-owner:end:v1');
  if (command == 'hydrate') {
    _check(
      oldRoot != null &&
          oldNormal != null &&
          oldStart != null &&
          oldEnd != null &&
          owner_web.hasSurfaceDomBoundary(oldRoot),
      'A genuine matching normal SSR fixture body is required.',
    );
  } else {
    _check(
      oldRoot == null && oldNormal == null,
      'Client-only control requires an empty fixture mount.',
    );
  }
  final fixture = SurfaceDomBoundaryFixture(
    includeDedicatedId: command != 'hydrate',
  );
  final binding = client.runApp(fixture.app, attachTo: '#boundary-harness');
  // runApp performs the initial build and frame synchronously. No callback is
  // added after that completed frame in order to start this control.
  final first = _capture(binding, fixture);
  _requireHealthy(first, fixture);
  final normal = _unique(binding.rootElement!, fixture.normalButton);
  _unique(normal, fixture.normalLabel);
  final normalTarget = normal.slot.target;
  _check(
    normalTarget is DomElement,
    'The actual normal Button must retain its single DOM root.',
  );
  final normalNode =
      (normalTarget! as DomElement).renderObject.node! as web.Element;
  _check(
    owner_web.hasSurfaceDomBoundary(normalNode),
    'Actual normal Button boundary was not rendered.',
  );
  (first.node as web.HTMLElement).click();
  (normalNode as web.HTMLElement).click();
  _check(
    fixture.clicks == 1 && fixture.normalClicks == 1,
    'Original event callbacks were not preserved.',
  );

  var hydrationRootRetaken = false;
  var oldCommentsRemoved = false;
  var sameRootAfterUpdate = false;
  var removalAndRemount = false;
  if (command == 'hydrate') {
    _check(
      identical(first.node, oldRoot) && identical(normalNode, oldNormal),
      'Hydration did not reuse the actual normal root nodes.',
    );
    _check(
      !identical(first.node.firstChild, oldStart) &&
          !identical(first.node.lastChild, oldEnd),
      'RawText client comments must not be claimed as retaken SSR nodes.',
    );
    _check(
      !oldStart!.isConnected && !oldEnd!.isConnected,
      'Unretaken SSR boundary comments remain connected.',
    );
    hydrationRootRetaken = true;
    oldCommentsRemoved = true;
  }
  if (command == 'update-remove-remount') {
    fixture.attributes = {
      ...fixture.attributes,
      'data-coui-surface-owner': 'later-caller-value',
    };
    await _commit(binding, fixture.updateOwner);
    final updated = _capture(binding, fixture);
    _requireHealthy(updated, fixture);
    _check(
      identical(updated.element, first.element) &&
          identical(updated.node, first.node),
      'Ordinary update replaced the normal root.',
    );
    _check(
      updated.node.getAttribute('data-coui-surface-owner') ==
          'later-caller-value',
      'Caller attribute update was lost.',
    );
    sameRootAfterUpdate = true;
    await _commit(binding, fixture.hideOwner);
    _check(!first.node.isConnected, 'Removed normal root remains connected.');
    await _commit(binding, fixture.showNewOwner);
    final remounted = _capture(binding, fixture);
    _requireHealthy(remounted, fixture);
    _check(
      !identical(remounted.element, first.element) &&
          !identical(remounted.node, first.node),
      'A removed root was reported as a retained mount.',
    );
    removalAndRemount = true;
  }
  return {
    'passed': true,
    'command': command,
    // The exact original mounts were each checked by _unique above.
    // These are not total fixture constructor or allocation counts.
    'retainedNormalButtonMounts': 1,
    'retainedNormalLabelMounts': 1,
    'runAppCalls': 1,
    'singleNormalDomSlot': true,
    'callerAttributeObjectRetained': true,
    'actualAutomaticRegistrationObserved': true,
    'originalChildObjectsAndOrderRetained': true,
    'originalEventsInvoked': true,
    'rootAttributesDoNotContainAnAddedMarker': true,
    'actualBoundaryComments': 2,
    'hydrationRootRetaken': hydrationRootRetaken,
    'oldSSRCommentsRemoved': oldCommentsRemoved,
    'SSRCommentIdentityPreserved': false,
    'sameRootAfterUpdate': sameRootAfterUpdate,
    'removalAndRemount': removalAndRemount,
    'sourceAuthenticated': false,
    'pairEligible': false,
    'visualOrFirstPaintQualification': false,
    'normalEffectLifecycleQualification': false,
  };
}

({Element owner, DomElement element, web.Element node}) _capture(
  client.ClientAppBinding binding,
  SurfaceDomBoundaryFixture fixture,
) {
  final owner = _unique(binding.rootElement!, fixture.owner);
  final children = <Element>[];
  owner.visitChildElements(children.add);
  _check(
    children.length == 1 && children.single is DomElement,
    'One direct normal DomElement is required.',
  );
  final element = children.single as DomElement;
  _check(
    identical(owner.slot.target, element),
    'Public owner slot no longer targets the actual normal DOM root.',
  );
  final raw = element.renderObject.node;
  _check(raw != null && raw.isA<web.Element>(), 'Actual element node missing.');
  return (owner: owner, element: element, node: raw! as web.Element);
}

void _requireHealthy(
  ({Element owner, DomElement element, web.Element node}) mounted,
  SurfaceDomBoundaryFixture fixture,
) {
  final declaration = mounted.element.component;
  _check(
    identical(declaration.attributes, fixture.attributes) &&
        identical(declaration.events, fixture.events),
    'Original attribute or event object changed.',
  );
  _check(
    declaration.id == fixture.base.id && mounted.node.id == 'boundary-raw-id',
    'Dedicated/raw ID channels lost the actual normal precedence.',
  );
  final expectedAttributes = fixture.attributes;
  _check(
    mounted.node.attributes.length == expectedAttributes.length,
    'Normal root acquired an extra attribute.',
  );
  for (final entry in expectedAttributes.entries) {
    _check(
      mounted.node.getAttribute(entry.key) == entry.value,
      'Original caller attribute changed.',
    );
  }
  final children = <Element>[];
  mounted.element.visitChildElements(children.add);
  _check(
    children.length == fixture.children.length + 2,
    'Unexpected normal child count.',
  );
  for (var index = 0; index < fixture.children.length; index++) {
    _check(
      identical(children[index + 1].component, fixture.children[index]),
      'An original child object or its order changed.',
    );
  }
  _check(
    owner_web.hasSurfaceDomBoundary(mounted.node),
    'Normal boundary comments are missing.',
  );
  var boundaryComments = 0;
  for (var index = 0; index < mounted.node.childNodes.length; index++) {
    final node = mounted.node.childNodes.item(index)!;
    if (node.nodeType == 8 &&
        const {
          'coui-surface-owner:start:v1',
          'coui-surface-owner:end:v1',
        }.contains(node.nodeValue)) {
      boundaryComments++;
    }
  }
  _check(
    boundaryComments == 2,
    'Duplicate or missing actual boundary comments.',
  );
  // Setup above is healthy before the exact duplicate-registration probe.
  // Unexpected acquisition is revoked and still fails this control.
  void requireCurrent() {
    _check(
      identical(mounted.owner.component, fixture.owner) &&
          identical(mounted.owner.slot.target, mounted.element) &&
          identical(mounted.element.component, declaration) &&
          identical(mounted.element.renderObject.node, mounted.node) &&
          mounted.node.isConnected,
      'The retained normal owner declaration is no longer current.',
    );
  }

  void Function()? unexpectedLease;
  var rejectedDuplicate = false;
  try {
    unexpectedLease = owner_web.registerSurfaceDomComponent(
      mounted.owner,
      declaration,
      requireCurrent,
    );
  } on Object catch (error) {
    if (error is! StateError ||
        error.message != 'Actual surface node already has a normal owner.') {
      rethrow;
    }
    rejectedDuplicate = true;
  } finally {
    unexpectedLease?.call();
  }
  _check(
    rejectedDuplicate,
    'Actual automatic normal owner registration was not observed.',
  );
}

// Retain the actual direct SSR comment objects, not pretty-print whitespace.
web.Node? _oldBoundaryComment(web.Element? root, String value) {
  if (root == null) return null;
  web.Node? found;
  for (var index = 0; index < root.childNodes.length; index++) {
    final candidate = root.childNodes.item(index)!;
    if (candidate.nodeType == 8 && candidate.nodeValue == value) {
      _check(found == null, 'Duplicate actual SSR boundary comment.');
      found = candidate;
    }
  }
  return found;
}

Element _unique(Element root, Component original) {
  final matches = <Element>[];
  void visit(Element element) {
    if (identical(element.component, original)) matches.add(element);
    element.visitChildren(visit);
  }

  visit(root);
  _check(matches.length == 1, 'One exact original component mount required.');
  return matches.single;
}

Future<void> _commit(client.ClientAppBinding binding, void Function() change) {
  final complete = Completer<void>();
  binding.addPostFrameCallback(complete.complete);
  change();
  return complete.future.timeout(_kCommitDeadline);
}

void _check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

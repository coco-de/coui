/// Client-only diagnostics compiled into the same normal embedded entry.
/// No second bootstrap, private State access or replacement mount is used.
library;

import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:docs_core/shared/playground_spec.dart' show kPlaygroundVariant;
import 'package:docs_core/shared/preview_panel_id.dart' show flutterEmbedElementId;
import 'package:jaspr/client.dart';
import 'package:web/web.dart' as web;

import '../components/docs_playground.dart';
import 'normal_playground_public_observer_client.dart';

@JS('globalThis')
external JSObject get _global;

const _normalPublication = '__couiNormalPlaygroundCapture';
const _testPublication = '__couiNormalPlaygroundTestControls';
const _route = 'mounted-normal-docs-playground-state-return-v1';

extension type _TestPublication._(JSObject _) implements JSObject {
  external factory _TestPublication({required JSFunction bindHeldLease});
}

extension type _Control._(JSObject _) implements JSObject {
  external factory _Control({required JSFunction observe, required JSFunction detach});
}

/// Only the default-false define in the internal client entry calls this.
/// The public binding identity must match the one returned by normal runApp.
void installNormalPlaygroundTestControls(ClientAppBinding binding) {
  if (!identical(binding, ClientAppBinding.ensureInitialized()) ||
      _global.getProperty<JSAny?>(_testPublication.toJS) != null) {
    throw StateError('Same-client one-shot test publication required.');
  }
  var attempted = false;
  JSObject bindHeldLease(JSObject originalPublication, JSObject lease) {
    if (attempted || !identical(_global.getProperty<JSAny?>(_normalPublication.toJS), originalPublication)) {
      throw StateError('Bind the actual normal publication exactly once.');
    }
    attempted = true;
    final facts = (jsonDecode(lease.getProperty<JSString>('facts'.toJS).toDart) as Map).cast<String, Object?>();
    final stage = lease.getProperty<web.Element>('stage'.toJS);
    bool current() => lease.callMethod<JSBoolean>('validate'.toJS).toDart;
    final root = binding.rootElement;
    if (root == null ||
        !current() ||
        facts['route'] != _route ||
        facts['factoryCalls'] != 1 ||
        facts['fullNormalCodeAndControlsRemainMounted'] != true ||
        _unproved.keys.any((key) => facts[key] != false) ||
        originalPublication.getProperty<JSString>('entryKey'.toJS).toDart != facts['entryKey'] ||
        originalPublication.getProperty<JSString>('sceneReference'.toJS).toDart != facts['sceneReference']) {
      throw StateError('An actual current normal held lease is required.');
    }
    // Find the held node first, exhaustively; then check its known public
    // component ancestry. No first-by-type/size/value selection is used.
    final nodes = <DomElement>[];
    void visit(Element element) {
      if (element is DomElement) {
        final render = element.renderObject;
        if (render is DomRenderElement && identical(render.node, stage)) {
          nodes.add(element);
        }
      }
      element.visitChildren(visit);
    }

    visit(root);
    if (nodes.length != 1) {
      throw StateError('The actual held node has no unique public Element.');
    }
    final owners = <Element>[];
    Element? next = nodes.single;
    var reachedRoot = false;
    while (next != null) {
      if (next.component is DocsPlayground) owners.add(next);
      if (identical(next, root)) {
        reachedRoot = true;
        break;
      }
      next = next.parent;
    }
    if (!reachedRoot || owners.length != 1 || owners.single is! StatefulElement) {
      throw StateError('The held node lacks its original normal public owner chain.');
    }
    final owner = owners.single;
    final declaration = owner.component as DocsPlayground;
    void requireSameOwnerPath() {
      if (!identical(owner.component, declaration)) {
        throw StateError('The original normal owner declaration changed.');
      }
      Element? element = owner;
      while (element != null) {
        if (identical(element, root)) return;
        element = element.parent;
      }
      throw StateError('The original normal owner is no longer in this tree.');
    }

    requireSameOwnerPath();
    observeNormalPlaygroundPublicState(
      normalElement: owner,
      originalDeclaration: declaration,
      heldStage: stage,
    );
    var detached = false;
    NormalFlutterMountIdentity? firstFlutter;
    String observe() {
      if (detached ||
          !identical(binding.rootElement, root) ||
          !identical(_global.getProperty<JSAny?>(_normalPublication.toJS), originalPublication)) {
        throw StateError('The same actual normal tree is no longer mounted.');
      }
      requireSameOwnerPath();
      final observation = observeNormalPlaygroundPublicState(
        normalElement: owner,
        originalDeclaration: declaration,
        heldStage: stage,
      );
      final mounted = observation.flutterMount;
      final retained = mounted == null ? null : firstFlutter?.sameMount(mounted);
      firstFlutter ??= mounted;
      return jsonEncode({
        ...observation.values,
        'entryKey': facts['entryKey'],
        'sceneReference': facts['sceneReference'],
        'sameClientBindingObserved': true,
        'flutterHostId': flutterEmbedElementId(
          component: declaration.component,
          variant: kPlaygroundVariant,
          panelId: declaration.panelId,
        ),
        'samePublicFlutterMountAsFirst': retained,
        // Observe the new normal State return without reauthorizing the old
        // capture route after a legitimate UI rebuild invalidated it.
        'oldCaptureLeaseCurrent': current(),
        ..._unproved,
      });
    }

    String detach() {
      if (detached || !identical(binding.rootElement, root)) {
        throw StateError('Detach the same normal test tree once, as a terminal control.');
      }
      requireSameOwnerPath();
      if (!root.mounted || !owner.mounted || !nodes.single.mounted) {
        throw StateError('The held public Elements must be mounted before detach.');
      }
      detached = true;
      // Normal public framework lifecycle recursively unmounts/disposes.
      // No direct State.dispose, DOM removal or remount is substituted.
      binding.detachRootComponent();
      final absent = _global.getProperty<JSAny?>(_normalPublication.toJS) == null;
      final oldRejected = !current();
      final heldElementsUnmounted = <String, bool>{
        'root': !root.mounted,
        'owner': !owner.mounted,
        'stage': !nodes.single.mounted,
      };
      if (binding.rootElement != null ||
          !absent ||
          !oldRejected ||
          heldElementsUnmounted.values.any((value) => !value)) {
        throw StateError('The normal framework detach did not finish the expected lifecycle.');
      }
      return jsonEncode({
        'rootElementNull': true,
        'ownNormalPublicationAbsent': true,
        'oldCaptureLeaseRejected': true,
        // Hydrated SSR DOM may stay connected after public unmount.
        'heldStageDisconnected': !stage.isConnected,
        'heldElementsUnmounted': heldElementsUnmounted,
        'publicFrameworkDetachInvoked': true,
        'remountAttempted': false,
        'privateStateRead': false,
        ..._unproved,
      });
    }

    return _Control(observe: observe.toJS, detach: detach.toJS);
  }

  _global.setProperty(_testPublication.toJS, _TestPublication(bindHeldLease: bindHeldLease.toJS));
}

const _unproved = {
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
};

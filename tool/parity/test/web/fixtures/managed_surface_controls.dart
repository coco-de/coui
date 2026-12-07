import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/base/surface_refraction_host.dart';
import 'package:coui_web/src/components/infra/outlined_container/refraction_map.dart';
import 'package:coui_web/src/internal/surface_dom_owner_web.dart';
import 'package:coui_web/src/util/web_constants.dart';
import 'package:jaspr/client.dart' as client;
import 'package:jaspr/jaspr.dart'
    show Component, DomComponent, DomElement, Element;
import 'package:universal_web/web.dart' as web;

import '../../../src/web/capture_settling.dart';
import 'managed_surface_fixture.dart';

const _kDeadline = Duration(seconds: 5);
const _kSourceChanged = 'Normal surface authored inputs changed.';
const _kCommands = {
  'healthy-noop-resize',
  'raw-id-current-rebuild',
  'raw-style-current-rebuild',
  'button-styles-current-rebuild',
  'style-disable-restore',
  'uninstall-reinstall-cleanup',
};

@JS('__COUI_MANAGED_SURFACE_CONTROLS__')
external set _bridge(JSFunction value);

bool _used = false;

void main() {
  _bridge = ((JSString command) => _dispatch(command.toDart).toJS).toJS;
}

Future<JSString> _dispatch(String command) async {
  try {
    return jsonEncode(await runManagedSurfaceControl(command)).toJS;
  } on Object catch (error, stack) {
    return jsonEncode({
      'passed': false,
      'command': command,
      'setupOrControlError': '$error',
      'stack': '$stack',
      'healthyBaselineBeforeExpectedRejection': false,
      'setupOrDispatchFailed': true,
    }).toJS;
  }
}

/// Each command needs a fresh document containing the genuine SSR counterpart
/// or the same normal emitter's empty named mount. No setup failure is negative
/// control credit, and this code never writes fixture HTML or product CSS.
Future<Map<String, Object?>> runManagedSurfaceControl(String command) async {
  if (_used) {
    throw StateError('One managed control per fresh document required.');
  }
  _used = true;
  if (!_kCommands.contains(command)) {
    throw ArgumentError.value(command, 'command');
  }
  final mount = web.document.getElementById(kManagedSurfaceHarnessId);
  _check(mount != null, 'Actual normal fixture mount is missing.');
  _check(
    webSurfaceRefractionSupported,
    'Actual SVG backdrop support required; no emulated capability.',
  );
  final fixture = ManagedSurfaceFixture();
  final beforeStyle = web.document.documentElement!.getAttribute(
    coui.kSurfaceStyleAttribute,
  );
  final beforeTheme = web.document.documentElement!.getAttribute('data-theme');
  coui.SurfaceStyleScope.setSurfaceStyle(coui.CoreSurfaceStyleId.liquidGlass);
  client.ClientAppBinding? binding;
  _ResizeProbe? probe;
  _CommitTrace? trace;
  Map<String, Object?>? facts;
  Object? failure;
  StackTrace? failureStack;
  Object? cleanupFailure;
  final cleanupErrors = <String>[];
  var healthyBaseline = false;
  var resourcesAbsent = false;
  var normalSubtreeRemoved = false;
  var originalSurfacesDisconnected = false;
  var emptyBindingDetached = false;
  final originalSurfaceNodes = <web.HTMLButtonElement>[];
  final baselineRuntimeFilters = _runtimeFilters().toSet();
  final trackedFilterIds = <String>{};
  try {
    binding = client.runApp(
      fixture.app,
      attachTo: '#$kManagedSurfaceHarnessId',
    );
    final initial = _Mount.capture(binding, fixture);
    originalSurfaceNodes.addAll([initial.button.node, initial.direct.node]);
    probe = _ResizeProbe(initial.button.node);
    trace = _CommitTrace(binding, fixture)..start();
    await probe.first.future.timeout(_kDeadline);
    final checkpoint = await _settle();
    final healthy = _Mount.capture(binding, fixture)..requireHealthy(fixture);
    _requireEffects(healthy.button);
    _requireEffects(healthy.direct);
    trackedFilterIds.addAll([healthy.button.filterId, healthy.direct.filterId]);
    _check(
      fixture.buttonConstructors == 1 && fixture.textConstructors == 1,
      'The original normal Button/Text constructors were replayed.',
    );
    // Every expected rejection below starts after this actual healthy baseline.
    healthyBaseline = true;
    facts = switch (command) {
      'healthy-noop-resize' => await _resize(
        binding,
        fixture,
        healthy,
        checkpoint,
        probe,
        trace,
        trackedFilterIds,
      ),
      'raw-id-current-rebuild' => await _mutateDirect(
        binding,
        fixture,
        healthy,
        checkpoint,
        id: true,
      ),
      'raw-style-current-rebuild' => await _mutateDirect(
        binding,
        fixture,
        healthy,
        checkpoint,
        id: false,
      ),
      'button-styles-current-rebuild' => await _mutateButtonStyles(
        binding,
        fixture,
        healthy,
        checkpoint,
      ),
      'style-disable-restore' => await _styleCycle(
        binding,
        fixture,
        healthy,
        trackedFilterIds,
      ),
      'uninstall-reinstall-cleanup' => await _reinstall(
        fixture,
        binding,
        healthy,
        trackedFilterIds,
      ),
      _ => throw StateError('Unreachable managed control command.'),
    };
    final finalMount = _Mount.capture(binding, fixture);
    trackedFilterIds.addAll([
      finalMount.button.filterId,
      finalMount.direct.filterId,
    ]);
    finalMount.button.node.click();
    _check(fixture.buttonClicks == 1, 'Original Button callback changed.');
  } on Object catch (error, stack) {
    failure = error;
    failureStack = stack;
  } finally {
    probe?.dispose();
    trace?.dispose();
    final liveBinding = binding;
    if (liveBinding != null) {
      try {
        await _frame(liveBinding, fixture.removeApp);
        _check(
          mount!.children.length == 0,
          'Normal parent removal left fixture elements mounted.',
        );
        normalSubtreeRemoved = true;
        _check(
          originalSurfaceNodes.length == 2 &&
              originalSurfaceNodes.every((node) => !node.isConnected),
          'Both retained original surfaces must be disconnected.',
        );
        originalSurfacesDisconnected = true;
      } on Object catch (error) {
        cleanupFailure ??= error;
        cleanupErrors.add('$error');
      }
    } else {
      final error = StateError(
        'Normal parent removal requires a retained binding.',
      );
      cleanupFailure ??= error;
      cleanupErrors.add('$error');
    }
    try {
      SurfaceRefractionHost.uninstall();
      final noHost = await SurfaceRefractionHost.whenSettled(
        timeout: _kDeadline,
      );
      _check(
        SurfaceRefractionHost.isCurrentSettlement(noHost),
        'Completed no-host lifecycle was not current.',
      );
      for (final id in trackedFilterIds) {
        _check(
          _filterCount(id) == 0,
          'An owned filter resource survived cleanup.',
        );
      }
      _check(
        _runtimeFilters().every(baselineRuntimeFilters.contains),
        'A newly created actual refraction resource survived cleanup.',
      );
      resourcesAbsent = true;
    } on Object catch (error) {
      cleanupFailure ??= error;
      cleanupErrors.add('$error');
    }
    if (normalSubtreeRemoved && liveBinding != null) {
      try {
        liveBinding.detachRootComponent();
        emptyBindingDetached = true;
      } on Object catch (error) {
        cleanupFailure ??= error;
        cleanupErrors.add('$error');
      }
    }
    try {
      _restoreAttribute(coui.kSurfaceStyleAttribute, beforeStyle);
      _restoreAttribute('data-theme', beforeTheme);
    } on Object catch (error) {
      cleanupFailure ??= error;
      cleanupErrors.add('$error');
    }
  }
  return {
    'passed': failure == null && cleanupFailure == null,
    'command': command,
    'healthyBaselineBeforeExpectedRejection': healthyBaseline,
    'normalButtonConstructors': fixture.buttonConstructors,
    'normalTextConstructors': fixture.textConstructors,
    'directNormalDOMDeclarations': fixture.directDeclarations,
    'originalButtonClicks': fixture.buttonClicks,
    'actualSVGBrowserSupport': webSurfaceRefractionSupported,
    'actualPublicResizeObserverDeliveries': probe?.deliveries ?? 0,
    'actualNormalAcknowledgments': trace?.json() ?? const <Object?>[],
    'trackedResourcesAbsentAfterCleanup': resourcesAbsent,
    'normalRendererSubtreeRemoved': normalSubtreeRemoved,
    'retainedOriginalSurfacesDisconnected': originalSurfacesDisconnected,
    'emptyBindingDetached': emptyBindingDetached,
    'cleanupComplete': cleanupFailure == null,
    'error': ?failure?.toString(),
    'stack': ?failureStack?.toString(),
    'cleanupError': ?cleanupFailure?.toString(),
    'cleanupErrors': cleanupErrors,
    'facts': facts,
    'libraryFixtureNotDocsRegistryFactory': true,
    'directDOMSeatIsSeparateFromOriginalButton': true,
    'producerReadOrRecordsCreated': false,
    'firstPaintOrNoFlashProven': false,
    'crossBrowserQualification': false,
    'sourceAuthenticated': false,
    'pairEligible': false,
    'componentFieldProofsPublished': false,
  };
}

Future<Map<String, Object?>> _resize(
  client.ClientAppBinding binding,
  ManagedSurfaceFixture fixture,
  _Mount before,
  Object checkpoint,
  _ResizeProbe probe,
  _CommitTrace trace,
  Set<String> filterIds,
) async {
  final declaration = before.button.declaration;
  final width = before.button.node.offsetWidth;
  final deliveries = probe.deliveries;
  await _twoFrames();
  await _settle();
  final steady = _Mount.capture(binding, fixture)..requireHealthy(fixture);
  _check(
    identical(steady.button.declaration, declaration),
    'Steady initial observer work redeclared identical normal output.',
  );
  _check(
    SurfaceRefractionHost.isCurrentSettlement(checkpoint),
    'No-op settling changed the actual normal generation.',
  );
  final changed = probe.nextChange();
  await _frame(binding, fixture.resizeParent);
  await changed.timeout(_kDeadline);
  await _settle();
  final resized = _Mount.capture(binding, fixture)..requireHealthy(fixture);
  _requireEffects(resized.button);
  _check(
    identical(resized.button.node, before.button.node) &&
        identical(resized.button.element, before.button.element),
    'Normal parent resize replaced the original Button seat.',
  );
  _check(
    resized.button.node.offsetWidth != width,
    'Actual Button did not resize.',
  );
  final image = _filter(
    resized.button.filterId,
  )!.querySelector('feImage[result="map"]');
  _check(
    image?.getAttribute('width') == '${resized.button.node.offsetWidth}',
    'Driver SVG width differs from the actual laid-out surface.',
  );
  filterIds.add(resized.button.filterId);
  return {
    'steadyNormalDeclarationIdentityPreserved': true,
    'steadySettlementCheckpointCurrent': true,
    'publicRODeliveriesBeforeResize': deliveries,
    'privateDriverCallbackIdentityClaimed': false,
    'actualWidthBefore': width,
    'actualWidthAfter': resized.button.node.offsetWidth,
    'actualSVGWidth': image!.getAttribute('width'),
    'sameActualNodeAfterResize': true,
    'normalAckTraceCount': trace.entries.length,
  };
}

Future<Map<String, Object?>> _mutateDirect(
  client.ClientAppBinding binding,
  ManagedSurfaceFixture fixture,
  _Mount before,
  Object checkpoint, {
  required bool id,
}) async {
  final oldView = before.direct.declaration.attributes!;
  _check(
    !identical(oldView, fixture.directAttributes),
    'Current direct seat has no actual owned patch view.',
  );
  if (id) {
    fixture.directAttributes['id'] = 'managed-caller-updated';
  } else {
    fixture.directAttributes['style'] = 'outline-offset: 1px';
  }
  final error = _requireAuthoredRejection(oldView);
  await _frame(binding, fixture.rebuildDirect);
  final fresh = await _settle();
  final after = _Mount.capture(binding, fixture)..requireHealthy(fixture);
  _requireEffects(after.direct);
  _check(
    identical(after.direct.node, before.direct.node),
    'A normal source rebuild replaced the actual direct DOM node.',
  );
  _check(
    !identical(after.direct.declaration, before.direct.declaration),
    'Source rebuild did not create a fresh normal declaration.',
  );
  oldView.entries.toList();
  _check(
    !SurfaceRefractionHost.isCurrentSettlement(checkpoint),
    'An old source checkpoint survived the actual source rebuild.',
  );
  _check(
    SurfaceRefractionHost.isCurrentSettlement(fresh),
    'Fresh normal source did not settle.',
  );
  if (id) {
    _check(
      after.direct.node.id == fixture.directAttributes['id'],
      'Fresh raw provided ID did not win its normal channel.',
    );
  } else {
    _check(
      after.direct.node.style.getPropertyValue('outline-offset') == '1px',
      'Fresh raw-style source did not reach the actual normal CSSOM.',
    );
  }
  return {
    'target': 'separate real mutable normal DOM source',
    'mutatedChannel': id ? 'raw-id' : 'raw-style',
    'exactCurrentDeclaredViewError': error,
    'oldRetiredViewReadableForFrameworkDiff': true,
    'sameNodeFreshNormalDeclaration': true,
    'oldCheckpointRejected': true,
    'freshCheckpointCurrent': true,
    'ButtonCallerRawMapNotFalselyClaimedLive': true,
  };
}

Future<Map<String, Object?>> _mutateButtonStyles(
  client.ClientAppBinding binding,
  ManagedSurfaceFixture fixture,
  _Mount before,
  Object checkpoint,
) async {
  final oldView = before.button.declaration.attributes!;
  _check(oldView['style'] != null, 'Actual Button has no owned style patch.');
  fixture.buttonStyles['outline-offset'] = '1px';
  final error = _requireAuthoredRejection(oldView);
  await _frame(binding, () => fixture.rebuildButton(before.button.original));
  final fresh = await _settle();
  final after = _Mount.capture(binding, fixture)..requireHealthy(fixture);
  _requireEffects(after.button);
  _check(
    after.button.node.style.getPropertyValue('outline-offset') == '1px',
    'Fresh Button Styles.raw did not reach the actual normal CSSOM.',
  );
  _check(
    identical(after.button.node, before.button.node) &&
        !identical(after.button.declaration, before.button.declaration),
    'Original Button normal rebuild did not replace its declaration in place.',
  );
  oldView.entries.toList();
  _check(
    !SurfaceRefractionHost.isCurrentSettlement(checkpoint) &&
        SurfaceRefractionHost.isCurrentSettlement(fresh),
    'Old/fresh Button source checkpoints were not distinguished.',
  );
  return {
    'target': 'original actual library Button Styles.raw',
    'exactCurrentDeclaredViewError': error,
    'normalPublicStatefulBuilderAndElementRebuild': true,
    'originalButtonAndTextRetained': true,
    'oldRetiredViewReadableForFrameworkDiff': true,
    'sameNodeFreshNormalDeclaration': true,
    'oldCheckpointRejected': true,
  };
}

Future<Map<String, Object?>> _styleCycle(
  client.ClientAppBinding binding,
  ManagedSurfaceFixture fixture,
  _Mount before,
  Set<String> filterIds,
) async {
  final id = before.direct.node.id;
  await _frame(
    binding,
    () => fixture.changeStyle(coui.CoreSurfaceStyleId.defaultStyle),
  );
  await _settle();
  final disabled = _Mount.capture(binding, fixture)..requireHealthy(fixture);
  _check(
    _filterCount(before.direct.filterId) == 0,
    'Disabled normal style retained its automatic refraction resource.',
  );
  _check(
    disabled.direct.node.id == id,
    'Private allocation was not retained for the same node across disable.',
  );
  await _frame(
    binding,
    () => fixture.changeStyle(coui.CoreSurfaceStyleId.liquidGlass),
  );
  await _settle();
  final restored = _Mount.capture(binding, fixture)..requireHealthy(fixture);
  _requireEffects(restored.button);
  _requireEffects(restored.direct);
  _check(
    identical(restored.direct.node, before.direct.node) &&
        restored.direct.node.id == id,
    'Normal style restore lost the same-node allocation.',
  );
  filterIds.addAll([restored.button.filterId, restored.direct.filterId]);
  return {
    'ordinaryStyleAPIUsed': true,
    'disabledAutomaticResourceAbsent': true,
    'restoredActualSVGAndRim': true,
    'sameNodePrivateIDRetained': true,
  };
}

Future<Map<String, Object?>> _reinstall(
  ManagedSurfaceFixture fixture,
  client.ClientAppBinding binding,
  _Mount before,
  Set<String> filterIds,
) async {
  // Observe the real document mutation that the ordinary host also observes.
  // No private host queue or artificial callback is invoked.
  final delivered = Completer<void>();
  final observer =
      web.MutationObserver(
        (JSArray<web.MutationRecord> records, web.MutationObserver _) {
          if (records.toDart.any(
                (record) => record.attributeName == coui.kSurfaceStyleAttribute,
              ) &&
              !delivered.isCompleted) {
            delivered.complete();
          }
        }.toJS,
      )..observe(
        web.document.documentElement!,
        web.MutationObserverInit(
          attributes: true,
          attributeFilter: [coui.kSurfaceStyleAttribute.toJS].toJS,
        ),
      );
  try {
    coui.SurfaceStyleScope.setSurfaceStyle(coui.CoreSurfaceStyleId.liquidGlass);
    await delivered.future.timeout(_kDeadline);
  } finally {
    observer.disconnect();
  }
  SurfaceRefractionHost.uninstall();
  SurfaceRefractionHost.install();
  final fresh = await _settle();
  final after = _Mount.capture(binding, fixture)..requireHealthy(fixture);
  _requireEffects(after.button);
  _requireEffects(after.direct);
  _check(
    identical(after.direct.node, before.direct.node),
    'Host reinstall replaced the actual normal source node.',
  );
  _check(
    _filterCount(after.direct.filterId) == 1 &&
        _filterCount(after.button.filterId) == 1,
    'Reinstall duplicated or lost actual filter resources.',
  );
  _check(
    SurfaceRefractionHost.isCurrentSettlement(fresh),
    'New host did not actually settle.',
  );
  filterIds.addAll([after.direct.filterId, after.button.filterId]);
  SurfaceRefractionHost.uninstall();
  final noHost = await SurfaceRefractionHost.whenSettled(timeout: _kDeadline);
  _check(
    SurfaceRefractionHost.isCurrentSettlement(noHost),
    'A complete no-work host state was rejected.',
  );
  _check(
    _filterCount(after.direct.filterId) == 0 &&
        _filterCount(after.button.filterId) == 0,
    'Actual resources retired before clear or survived normal shutdown.',
  );
  final cleared = _Mount.capture(binding, fixture)..requireHealthy(fixture);
  _check(
    cleared.direct.node.style.getPropertyValue(kWebSurfaceRimSweepVar).isEmpty,
    'Normal clear retained an owned inline rim.',
  );
  return {
    'actualDocumentStyleMutationDelivered': true,
    'privateRAFIdentityClaimed': false,
    'immediatePublicUninstallThenInstall': true,
    'sameNormalNode': true,
    'oneActualFilterPerSurfaceAfterReinstall': true,
    'finalNormalClearAcknowledged': true,
    'actualResourcesAbsent': true,
    'noHostNoWorkCheckpointValid': true,
  };
}

String _requireAuthoredRejection(Map<String, String> view) {
  Object? observed;
  try {
    view.entries.toList();
  } on Object catch (error) {
    if (error is! StateError || error.message != _kSourceChanged) rethrow;
    observed = error;
  }
  _check(observed != null, 'Current shadowed authored input was not rejected.');
  return '$observed';
}

Future<Object> _settle() async {
  final clock = Stopwatch()..start();
  Duration remaining() {
    final left = _kDeadline - clock.elapsed;
    if (left <= Duration.zero) {
      throw TimeoutException(
        'Managed fixture readiness timed out.',
        _kDeadline,
      );
    }
    return left;
  }

  await web.document.fonts.ready.toDart.timeout(remaining());
  while (true) {
    final token = await SurfaceRefractionHost.whenSettled(timeout: remaining());
    await settleFiniteCaptureAnimations().timeout(remaining());
    if (SurfaceRefractionHost.isCurrentSettlement(token)) return token;
  }
}

Future<void> _frame(client.ClientAppBinding binding, void Function() change) {
  final flushed = Completer<void>();
  binding.addPostFrameCallback(flushed.complete);
  change();
  return flushed.future.timeout(_kDeadline);
}

class _Mount {
  const _Mount(this.button, this.direct);

  factory _Mount.capture(
    client.ClientAppBinding binding,
    ManagedSurfaceFixture fixture,
  ) {
    final root = binding.rootElement!;
    final originalButton = _unique(root, fixture.button);
    _unique(originalButton, fixture.label);
    return _Mount(
      _Slot.capture(originalButton),
      _Slot.capture(_unique(root, fixture.directOwner)),
    );
  }

  final _Slot button;
  final _Slot direct;

  void requireHealthy(ManagedSurfaceFixture fixture) {
    button.requireHealthy();
    direct.requireHealthy();
    _check(
      fixture.buttonConstructors == 1 && fixture.textConstructors == 1,
      'Normal constructor count changed.',
    );
    _check(
      direct.declaration.events == fixture.directBase.events,
      'Original direct event map was replaced by the effect path.',
    );
    final children = <Element>[];
    direct.element.visitChildElements(children.add);
    _check(
      children.length == fixture.directChildren.length + 2,
      'Normal metadata/original child edges changed.',
    );
    for (var index = 0; index < fixture.directChildren.length; index++) {
      _check(
        identical(children[index + 1].component, fixture.directChildren[index]),
        'Original direct child identity/order changed.',
      );
    }
  }
}

class _Slot {
  const _Slot(this.original, this.element, this.declaration, this.node);

  factory _Slot.capture(Element original) {
    final target = original.slot.target;
    _check(
      target is DomElement,
      'Actual single normal DomElement slot required.',
    );
    final element = target! as DomElement;
    final raw = element.renderObject.node;
    _check(
      raw != null && raw.isA<web.HTMLButtonElement>(),
      'Actual normal button node missing.',
    );
    return _Slot(
      original,
      element,
      element.component,
      raw! as web.HTMLButtonElement,
    );
  }

  final Element original;
  final DomElement element;
  final DomComponent declaration;
  final web.HTMLButtonElement node;

  String get filterId => coui.refractionFilterId(node.id);

  void requireHealthy() {
    _check(
      node.isConnected &&
          identical(original.slot.target, element) &&
          identical(element.component, declaration) &&
          identical(element.renderObject.node, node),
      'Actual retained normal edge changed.',
    );
    final owner = surfaceDomOwnerFor(node);
    _check(owner != null, 'Actual automatic normal registration missing.');
    final ack = owner!.readCurrent();
    ack.requireCurrent();
    _check(
      identical(ack.declaration, declaration) &&
          identical(ack.element, element) &&
          identical(ack.render.node, node),
      'Actual normal acknowledgment differs from the retained DOM edge.',
    );
    final declared = <String, String>{
      'id': ?declaration.id,
      if (declaration.classes?.isNotEmpty == true)
        'class': declaration.classes!,
      if (declaration.styles != null &&
          declaration.styles!.properties.isNotEmpty)
        'style': declaration.styles!.properties.entries
            .map((entry) => '${entry.key}: ${entry.value}')
            .join('; '),
      ...?declaration.attributes,
    };
    final actual = <String, String>{
      for (var index = 0; index < node.attributes.length; index++)
        node.attributes.item(index)!.name: node.attributes.item(index)!.value,
    };
    _check(
      declaration.tag == node.localName &&
          actual.length == declared.length &&
          declared.entries.every((entry) => actual[entry.key] == entry.value),
      'Complete actual normal DOM declaration differs.',
    );
  }
}

void _requireEffects(_Slot slot) {
  final recipe = coui.CoreSurfaceRecipe.of(coui.CoreSurfaceStyleId.liquidGlass);
  _check(
    recipe.refraction != null &&
        (recipe
                .surfaceFor(coui.CoreSurfaceRole.functional)
                ?.sheen
                ?.bevel
                ?.drawsRim ??
            false),
    'This control needs the actual LiquidGlass bend and functional rim.',
  );
  _check(
    slot.node.id.isNotEmpty && _filterCount(slot.filterId) == 1,
    'Actual shared-driver SVG resource missing or duplicated.',
  );
  _check(
    slot.node.style
            .getPropertyValue('backdrop-filter')
            .contains(slot.filterId) &&
        slot.node.style.getPropertyValue(kWebSurfaceRimSweepVar).isNotEmpty,
    'Actual normal driver filter/rim declarations are missing.',
  );
}

web.Element? _filter(String id) => web.document.getElementById(id);

List<web.Element> _runtimeFilters() {
  final filters = web.document.querySelectorAll('filter');
  return [
    for (var index = 0; index < filters.length; index++)
      if ((filters.item(index)! as web.Element).id.startsWith(
        coui.kRefractionFilterIdPrefix,
      ))
        filters.item(index)! as web.Element,
  ];
}

int _filterCount(String id) {
  final filters = web.document.querySelectorAll('filter');
  var count = 0;
  for (var index = 0; index < filters.length; index++) {
    if ((filters.item(index)! as web.Element).id == id) count++;
  }
  return count;
}

Element _unique(Element root, Component original) {
  final matches = <Element>[];
  void visit(Element element) {
    if (identical(element.component, original)) matches.add(element);
    element.visitChildren(visit);
  }

  visit(root);
  _check(matches.length == 1, 'One actual original component mount required.');
  return matches.single;
}

class _ResizeProbe {
  _ResizeProbe(this.node) {
    _observer = web.ResizeObserver(
      (JSAny _, JSAny _) {
        deliveries++;
        if (!first.isCompleted) first.complete();
        final changed = _changed;
        if (changed != null &&
            !changed.isCompleted &&
            node.offsetWidth != _heldWidth) {
          changed.complete();
        }
      }.toJS,
    )..observe(node);
  }

  final web.HTMLElement node;
  final Completer<void> first = Completer<void>();
  late final web.ResizeObserver _observer;
  Completer<void>? _changed;
  int _heldWidth = 0;
  int deliveries = 0;

  Future<void> nextChange() {
    _heldWidth = node.offsetWidth;
    final changed = Completer<void>();
    _changed = changed;
    return changed.future;
  }

  void dispose() => _observer.disconnect();
}

// Passive public-frame observations only. Every entry reads the real owner ack;
// a callback alone is never reported as a declaration or raster-frame receipt.
class _CommitTrace {
  _CommitTrace(this.binding, this.fixture);

  final client.ClientAppBinding binding;
  final ManagedSurfaceFixture fixture;
  final List<Map<String, Object?>> entries = [];
  bool _active = true;

  void start() => _arm();

  void _arm() {
    binding.addPostFrameCallback(() {
      scheduleMicrotask(() {
        if (!_active) return;
        try {
          final mounted = _Mount.capture(binding, fixture);
          for (final entry in [
            ('button', mounted.button),
            ('direct', mounted.direct),
          ]) {
            final ack = surfaceDomOwnerFor(entry.$2.node)?.readCurrent();
            if (ack != null) {
              entries.add({
                'seat': entry.$1,
                'normalCommitSequence': ack.sequence,
                'actualWidth': entry.$2.node.offsetWidth,
                'hasActualOwnedURL': entry.$2.node.style
                    .getPropertyValue('backdrop-filter')
                    .contains(entry.$2.filterId),
              });
            }
          }
        } on Object catch (error) {
          entries.add({'passivePendingOrError': '$error'});
        }
      });
      if (_active) _arm();
    });
  }

  List<Map<String, Object?>> json() => List.of(entries);

  void dispose() => _active = false;
}

Future<void> _twoFrames() async {
  for (var index = 0; index < 2; index++) {
    final done = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => done.complete()).toJS);
    await done.future;
  }
}

void _restoreAttribute(String name, String? value) {
  final root = web.document.documentElement!;
  if (value == null) {
    root.removeAttribute(name);
  } else {
    root.setAttribute(name, value);
  }
}

void _check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

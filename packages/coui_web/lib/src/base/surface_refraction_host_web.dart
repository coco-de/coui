/// Attaches the active material's refraction to every marked surface.
///
/// ## Why this is one document-level thing and not per component
///
/// The first attempt put the fallback inside `OutlinedContainer`, on the
/// reading that it is the surface primitive. On Flutter that is true — the
/// surfaces compose it. On Web it is not: **two** components compose
/// `OutlinedContainer` (`card_image`, `window`), and the other eight draw
/// their own box and add `kWebSurfaceMarker` to it. So the fallback
/// reached almost nothing, and the browser said so — the card's surface
/// element had no id at all, meaning it never entered the refraction path.
///
/// The marker is already how the stylesheet finds these surfaces: the
/// preset's translucency, blur, chroma and edge band are all one rule
/// scoped to `.coui-surface`. Refraction is the same statement about the
/// same set, so it is aimed the same way. Wiring it per component instead
/// would be eight places to remember, and the ninth surface someone adds
/// would be glass without a rim, silently.
///
/// ## What it does not do
///
/// It does not decide *whether* a surface bends — the recipe does, and a
/// style stating no refraction detaches everything. It does not measure
/// anything either: each element keeps its own [SurfaceRefractionRuntime],
/// which reads that element's rectangle and rebuilds on resize exactly as
/// it did when a caller passed the request by hand.
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/base/adaptive_quality_scope.dart';
import 'package:coui_web/src/base/surface_runtime_inputs.dart';
import 'package:coui_web/src/base/surface_style_scope.dart';
import 'package:coui_web/src/components/infra/outlined_container/refraction_map_web.dart';
import 'package:coui_web/src/internal/managed_surface_controller_web.dart';
import 'package:coui_web/src/internal/surface_dom_owner_web.dart';
import 'package:coui_web/src/overlay/coui_web_dom.dart'
    show
        markSvgBackdropSupport,
        prefersDarkColorScheme,
        prefersPlainSurfaces,
        registerDarkColorSchemeListener,
        registerPlainSurfacesListener;
import 'package:coui_web/src/util/web_constants.dart';
import 'package:web/web.dart' as web;

/// The document attribute that carries the palette.
///
/// A scope sets it on its own element too, so the palette of a surface is
/// the one on its nearest ancestor that carries it.
const String _kThemeAttribute = 'data-theme';

/// Instance counter for surfaces this host had to name.
///
/// A surface only needs an id because the runtime finds its element by
/// one. Minted here rather than required of the component, so a component
/// that never asked for refraction keeps the markup it had.
int _hostIdSeed = 0;
final Map<web.Element, String> _managedIds = Map.identity();

/// Drives refraction for every marked surface in the document.
class SurfaceRefractionHost {
  SurfaceRefractionHost._();

  static SurfaceRefractionHost? _installed;
  static Object _hostLifetime = Object();

  final Map<web.Element, _Attachment> _runtimes = {};
  web.MutationObserver? _observer;
  void Function()? _disposeColorScheme;
  void Function()? _disposePlainSurfaces;
  bool _syncQueued = false;
  bool _managedClosed = false;
  bool _refreshManagedQueued = false;
  Completer<void>? _syncPass;
  final Map<web.Element, ManagedSurfaceController> _managed = Map.identity();
  final Map<web.Element, _Attachment> _retiringLegacy = Map.identity();
  final List<Future<void>> _stopping = [];
  Object? _managedStopError;
  StackTrace? _managedStopStack;
  void Function()? _disposeOwners;
  static Future<void>? _shutdown;
  static bool _shutdownPending = false;
  static Object? _shutdownToken;
  static Object? _shutdownError;
  static late StackTrace _shutdownStack;

  /// Installs the host, once per document.
  ///
  /// Idempotent: a second app root in the same page adopts the first
  /// host rather than starting a second one, which would attach two
  /// filters to every surface and composite the bend twice.
  ///
  /// Also says which browser this is to the stylesheet: the frost and the
  /// body shade are SVG filters in a surface's `backdrop-filter` list, a
  /// browser that does not draw them draws nothing for the list, and the
  /// sheet's rule for them is keyed on the attribute this writes (WebKit does
  /// not wait for it: the sheet answers that engine from the first paint). The
  /// host is the one document-level runtime every app root installs, so the
  /// answer is given once per page and from the same fact the refraction reads.
  static void install() {
    if (_installed != null) return;

    markSvgBackdropSupport();
    _hostLifetime = Object();
    final host = SurfaceRefractionHost._().._sync();
    _installed = host;
    host._disposeOwners = listenSurfaceDomOwners(host._queueSync);
    // Material changes, mounting/unmounting and framework identity/style
    // changes bring work. Animated styles on untracked elements are ignored.
    //
    // The third is not hypothetical — it is what this host was failing on.
    // The framework owns every attribute on these elements, so an id it
    // does not carry in its own model is removed on the next render, and
    // the runtime that finds its element by that id goes silently dead.
    // Watching `id` turns that into a re-attach instead.
    //
    // Re-setting the id from inside the callback cannot loop: the sync
    // returns early when the id it finds is the one it attached under.
    host._observer =
        web.MutationObserver(
          (JSArray<web.MutationRecord> records, web.MutationObserver observer) {
            // Only marked surfaces' style changes matter. Moving an unmarked
            // lens every frame must not rescan the document at frame rate.
            final actual = records.toDart;
            final refresh = host._managedContextChanged(actual);
            if (actual.any((record) {
                  final target = record.target;
                  if (target.isA<web.Element>()) {
                    final managed = host._managed[target as web.Element];
                    if (managed?.matchesLastNormalAttributes ?? false) {
                      return false;
                    }
                  }
                  return record.attributeName != 'style' ||
                      host._runtimes.containsKey(record.target);
                }) ||
                refresh) {
              host._queueSync(refresh);
            }
          }.toJS,
        )..observe(
          web.document.documentElement!,
          web.MutationObserverInit(
            attributes: true,
            attributeFilter: [
              kSurfaceStyleAttribute.toJS,
              // The palette. A theme switch writes this attribute and
              // rebuilds nothing, and the runtime appended its filter to
              // the list the stylesheet computed *for the palette it
              // attached under* — written inline, where it outranks the
              // other palette's rules. Without watching the mode, a switch
              // leaves the dimming and the chroma lift of the old one on
              // every refracted surface.
              _kThemeAttribute.toJS,
              // The adaptive-quality tier. A governor's step writes this
              // attribute and rebuilds nothing, and the bend is something
              // this host adds to a surface — so the host is what has to
              // take it away, and give it back.
              kQualityAttribute.toJS,
              'id'.toJS,
              'class'.toJS,
              'style'.toJS,
            ].toJS,
            childList: true,
            subtree: true,
          ),
        );
    // The other way a mode changes: the OS preference, for a page that
    // carries no palette attribute of its own.
    host._disposeColorScheme = registerDarkColorSchemeListener(
      ({required isDark}) => host._queueSync(),
    );
    // And the two preferences that take the stylesheet's frost and shade
    // away. The runtime copies the computed filter list onto the surface, so
    // a list computed before the preference flipped would keep the terms the
    // media query just removed — inline outranks the stylesheet.
    host._disposePlainSurfaces = registerPlainSurfacesListener(
      host._queueSync,
    );
  }

  /// Detaches everything and forgets the installation. For tests.
  static void uninstall() {
    final host = _installed;
    if (host == null) return;

    // Close this instance before callbacks or asynchronous clear work begin.
    _hostLifetime = Object();
    host._managedClosed = true;
    host._observer?.disconnect();
    host._disposeColorScheme?.call();
    host._disposePlainSurfaces?.call();
    host._disposeOwners?.call();
    final previousShutdown = _shutdown;
    final shutdownToken = Object();
    _shutdownToken = shutdownToken;
    _shutdownPending = true;
    final managedStops = host._managed.values.map((owner) => owner.stop());
    _shutdown =
        Future.wait<void>([
              ?previousShutdown,
              ...managedStops,
            ])
            .then<void>((_) {
              host._retireLegacy();
              retireUnusedManagedSurfaceResources();
              if (host._retiringLegacy.isNotEmpty ||
                  hasPendingManagedSurfaceRetirement) {
                throw StateError(
                  'Normal surface shutdown has referenced resources.',
                );
              }
            })
            .catchError((Object error, StackTrace stack) {
              _shutdownError = error;
              _shutdownStack = stack;
            })
            .whenComplete(() {
              if (identical(_shutdownToken, shutdownToken)) {
                _shutdownPending = false;
                _installed?._queueSync();
              }
            });
    host._managed.clear();
    for (final entry in host._runtimes.entries) {
      host._disposeLegacyOrDefer(entry.key, entry.value);
    }
    host._runtimes.clear();
    _installed = null;
  }

  /// Coalesces a burst of mutations into one pass.
  ///
  /// A render commits many nodes, and syncing per record would walk the
  /// whole surface set once per node. One frame's worth is one walk.
  void _queueSync([bool refreshManaged = false]) {
    _refreshManagedQueued = _refreshManagedQueued || refreshManaged;
    if (_syncQueued) return;
    _syncQueued = true;
    final pass = Completer<void>();
    _syncPass = pass;
    final _ = web.window.requestAnimationFrame(
      (JSNumber _) {
        _syncQueued = false;
        final refresh = _refreshManagedQueued;
        _refreshManagedQueued = false;
        try {
          _sync(refreshManaged: refresh);
        } finally {
          pass.complete();
        }
      }.toJS,
    );
  }

  // Normal owned commits and SVG resource mutations do not start a new base
  // transaction. Actual ancestor/root CSS context changes do.
  bool _managedContextChanged(List<web.MutationRecord> records) {
    for (final record in records) {
      final raw = record.target;
      final node = raw.isA<web.Element>()
          ? raw as web.Element
          : raw.parentElement;
      if (node == null) continue;
      if (_managed[node]?.matchesLastNormalAttributes ?? false) continue;
      if (record.attributeName != null &&
          _managed.keys.any(
            (surface) => identical(node, surface) || node.contains(surface),
          )) {
        return true;
      }
      if (node.localName == 'style') return true;
      for (var index = 0; index < record.addedNodes.length; index++) {
        final added = record.addedNodes.item(index)!;
        if (added.isA<web.Element>() &&
            (added as web.Element).localName == 'style') {
          return true;
        }
      }
    }
    return false;
  }

  /// Actual normal renderer/effect work, not a delay or sampling receipt.
  /// Pending SSR/owner registration and a connected referenced retirement
  /// cannot be reported as a completed lifecycle.
  static Future<Object> whenSettled({required Duration timeout}) async {
    final clock = Stopwatch()..start();
    Duration remaining() {
      final left = timeout - clock.elapsed;
      if (left <= Duration.zero) {
        throw TimeoutException(
          'Normal surface effect lifecycle is pending.',
          timeout,
        );
      }
      return left;
    }

    var shutdown = _shutdown;
    while (shutdown != null) {
      await shutdown.timeout(remaining());
      if (identical(shutdown, _shutdown) && !_shutdownPending) break;
      shutdown = _shutdown;
    }
    final shutdownError = _shutdownError;
    if (shutdownError != null) {
      Error.throwWithStackTrace(shutdownError, _shutdownStack);
    }
    final host = _installed;
    if (host == null) {
      if (hasPendingManagedSurfaceRetirement) {
        throw StateError('Normal surface resources are still pending.');
      }
      return _SurfaceHostSettlement(null, _hostLifetime, _shutdown, const {});
    }
    while (true) {
      if (host._syncQueued) {
        await host._syncPass!.future.timeout(remaining());
      } else {
        host._sync();
      }
      final snapshots = {
        for (final controller in host._managed.values)
          controller: controller.revision,
      };
      await Future.wait<void>([
        for (final controller in snapshots.keys) controller.settled,
        ...host._stopping,
      ]).timeout(remaining());
      host._retireLegacy();
      retireUnusedManagedSurfaceResources();
      final stopError = host._managedStopError;
      if (stopError != null) {
        Error.throwWithStackTrace(stopError, host._managedStopStack!);
      }
      if (host._hasPendingNormalOwner()) {
        await surfaceDomOwnersChanged.timeout(remaining());
        continue;
      }
      if (host._retiringLegacy.isNotEmpty ||
          hasPendingManagedSurfaceRetirement) {
        throw StateError(
          'Connected normal surface still references a retired filter.',
        );
      }
      if (host._syncQueued) continue;
      if (!identical(_installed, host)) {
        throw StateError('Normal surface host lifetime changed.');
      }
      if (snapshots.length == host._managed.length &&
          snapshots.entries.every(
            (entry) =>
                host._managed.values.contains(entry.key) &&
                entry.key.revision == entry.value,
          )) {
        final checkpoint = _SurfaceHostSettlement(
          host,
          _hostLifetime,
          _shutdown,
          Map<ManagedSurfaceController, Object>.unmodifiable({
            for (final controller in host._managed.values)
              controller: controller.captureSettlement(),
          }),
        );
        if (isCurrentSettlement(checkpoint)) return checkpoint;
      }
    }
  }

  /// Read-only revalidation of an actual completed normal work generation.
  /// Failure throws its original cause; a changed/pending generation is false.
  static bool isCurrentSettlement(Object checkpoint) {
    final shutdownError = _shutdownError;
    if (shutdownError != null) {
      Error.throwWithStackTrace(shutdownError, _shutdownStack);
    }
    if (checkpoint is! _SurfaceHostSettlement ||
        !identical(checkpoint.lifetime, _hostLifetime) ||
        _shutdownPending ||
        !identical(checkpoint.shutdown, _shutdown) ||
        hasPendingManagedSurfaceRetirement) {
      return false;
    }
    final host = checkpoint.host;
    if (host == null) return _installed == null;
    if (!identical(_installed, host) || host._managedClosed) return false;
    final stopError = host._managedStopError;
    if (stopError != null) {
      Error.throwWithStackTrace(stopError, host._managedStopStack!);
    }
    if (host._syncQueued ||
        host._stopping.isNotEmpty ||
        host._retiringLegacy.isNotEmpty ||
        host._hasPendingNormalOwner() ||
        host._managed.length != checkpoint.controllers.length) {
      return false;
    }
    for (final entry in checkpoint.controllers.entries) {
      if (!host._managed.values.contains(entry.key) ||
          !entry.key.isSettlementCurrent(entry.value)) {
        return false;
      }
    }
    return true;
  }

  bool _hasPendingNormalOwner() {
    final marked = web.document.querySelectorAll(
      '.$kWebSurfaceMarker, .$kWebLocalSurfaceMarker',
    );
    for (var index = 0; index < marked.length; index++) {
      final node = marked.item(index)! as web.Element;
      if (hasSurfaceDomBoundary(node) && surfaceDomOwnerFor(node) == null) {
        return true;
      }
    }
    return false;
  }

  bool _normalTarget(web.Element node) =>
      hasSurfaceDomBoundary(node) || surfaceDomOwnerFor(node) != null;

  void _disposeLegacyOrDefer(web.Element original, _Attachment attachment) {
    // The old lookup may now resolve a replacement normal node with the same
    // provided ID. Protect the actual resolved target, not only the map key.
    final resolved = web.document.getElementById(attachment.id);
    if (_normalTarget(original) ||
        (resolved != null && _normalTarget(resolved))) {
      suspendLegacySurfaceWritesForNormalOwner(attachment.runtime);
      _retiringLegacy[original] = attachment;
      _retireLegacy();
    } else {
      attachment.runtime.dispose();
    }
  }

  void _retireLegacy() {
    _retiringLegacy.removeWhere((original, attachment) {
      final resolved = web.document.getElementById(attachment.id);
      final normal = resolved != null && _normalTarget(resolved)
          ? resolved
          : _normalTarget(original)
          ? original
          : null;
      if (normal != null && normal.isConnected) {
        final owner = surfaceDomOwnerFor(normal);
        if (owner == null) return false;
        try {
          owner.readCurrent().requireCurrent();
        } on Object {
          return false;
        }
        if (referencesManagedSurfaceFilter(normal, attachment.id)) return false;
      }
      if (original.isConnected &&
          referencesManagedSurfaceFilter(original, attachment.id)) {
        return false;
      }
      attachment.runtime.dispose();
      return true;
    });
  }

  void _stopManaged(ManagedSurfaceController controller) {
    late Future<void> stop;
    stop = controller
        .stop()
        .then<void>(
          (_) {},
          onError: (Object error, StackTrace stack) {
            // Observe failure BEFORE releasing the pending-work condition.
            _managedStopError = error;
            _managedStopStack = stack;
            web.console.error('$error\n$stack'.toJS);
            Error.throwWithStackTrace(error, stack);
          },
        )
        .whenComplete(() => _stopping.remove(stop));
    _stopping.add(stop);
    // The original failure remains in the lifecycle state and tracked future.
    // This listener only avoids an unhandled-future diagnostic in ordinary UI.
    unawaited(
      stop.then<void>((_) {}, onError: (Object error, StackTrace stack) {}),
    );
  }

  void _sync({bool refreshManaged = false}) {
    // Read live rather than cached: the style is a document attribute and
    // switching it rebuilds nothing, so a value read once goes stale on
    // the next switch — which is the same reason the material itself is
    // emitted as a CSS rule instead of resolved in Dart.
    final globalStyle = SurfaceStyleScope.currentSurfaceStyle();
    // Read live for the same reason, and answered by the same ladder the
    // other seats ask: a tier that goes without the bend is a tier the
    // ladder says withholds it.
    final bendWithheld = CoreQualityLadder.standard.withholds(
      AdaptiveQualityScope.currentTier(),
      CoreQualityEffect.refraction,
    );

    // Every marked surface, whatever its role. Which role a node is comes
    // off its own class below; what that role gets comes off the recipe.
    final marked = web.document.querySelectorAll(
      '.$kWebSurfaceMarker, .$kWebLocalSurfaceMarker',
    );
    final present = <web.Element>{};
    // Whether the filter lists this pass reads were computed under a
    // preference that takes the frost and the shade away. Per pass, not per
    // surface: it is the document's, and every surface reads the same.
    final plain = prefersPlainSurfaces;
    // Read at most once per pass, and only by a surface that carries no
    // palette attribute above it.
    CoreBrightness? system;
    CoreBrightness modeOf(web.Element node) {
      switch (node
          .closest('[$_kThemeAttribute]')
          ?.getAttribute(_kThemeAttribute)) {
        case 'dark':
          return CoreBrightness.dark;
        case 'light':
          return CoreBrightness.light;
      }

      return system ??= prefersDarkColorScheme
          ? CoreBrightness.dark
          : CoreBrightness.light;
    }

    for (var i = 0; i < marked.length; i++) {
      final rawNode = marked.item(i);
      if (rawNode == null || !rawNode.isA<web.Element>()) continue;
      final node = rawNode as web.Element;

      present.add(node);
      final localStyles = CoreSurfaceStyleId.values.where(
        (id) => node.classList.contains('coui-material-${id.name}'),
      );
      final style = localStyles.firstOrNull ?? globalStyle;
      final mode = modeOf(node);
      final recipe = CoreSurfaceRecipe.of(style);
      final refraction = recipe.refraction;
      bool rimOn(CoreSurfaceRole role) =>
          recipe.surfaceFor(role)?.sheen?.bevel?.drawsRim ?? false;

      if (hasSurfaceDomBoundary(node) ||
          surfaceDomOwnerFor(node) != null ||
          _managed.containsKey(node)) {
        final legacy = _runtimes.remove(node);
        if (legacy != null) {
          suspendLegacySurfaceWritesForNormalOwner(legacy.runtime);
          _retiringLegacy[node] = legacy;
        }
        final owner = surfaceDomOwnerFor(node);
        // Normal SSR metadata with no current registration is pending. It
        // never authorizes an imperative legacy attachment.
        // A queued RAF can outlive uninstall. This instance's managed lifetime
        // is permanently closed even after the shared shutdown barrier ends.
        if (_managedClosed || owner == null || _shutdownPending) continue;
        // A new host may start legacy work synchronously, but its normal
        // commits cannot race the prior host's still-pending clear commits.
        var managed = _managed[node];
        if (managed == null ||
            !managed.active ||
            !identical(managed.owner, owner)) {
          if (managed != null) _stopManaged(managed);
          managed = ManagedSurfaceController(
            owner: owner,
            allocateId: () =>
                'coui-refracted-${(_hostIdSeed++).toRadixString(36)}',
            retainedAllocatedId: () => _managedIds[node],
            rememberAllocatedId: (id) => _managedIds[node] = id,
            retireOtherResources: _retireLegacy,
            onFailure: (error, stack) =>
                web.console.error('$error\n$stack'.toJS),
          );
          _managed[node] = managed;
        }
        final role = node.classList.contains(kWebSurfaceRoleFunctional)
            ? CoreSurfaceRole.functional
            : CoreSurfaceRole.content;
        managed.synchronize(
          ManagedSurfaceConfiguration(
            style: style,
            mode: mode,
            role: role,
            bendWithheld: bendWithheld,
            plain: plain,
          ),
          (actual) =>
              _resolveManagedEffects(actual, recipe, role, bendWithheld),
          refresh: refreshManaged,
        );
        continue;
      }

      // Re-asserted every pass rather than trusted once.
      //
      // The id is not ours to keep: it is a DOM attribute on an element
      // the framework re-renders, and a render that does not carry it in
      // its own model strips it. Measured — the filters were all built,
      // all five surfaces then had no id, and every filter pointed at an
      // element `getElementById` could no longer find. A `containsKey`
      // check alone skipped those elements forever, because they were the
      // same nodes the host had already seen.
      final tracked = _runtimes[node];
      if (tracked != null) {
        final inline = (node as web.HTMLElement).style;
        final filter = inline.getPropertyValue('backdrop-filter');
        final keepsBend =
            !tracked.hasBend || filter.contains(refractionFilterId(tracked.id));
        final keepsRim =
            !tracked.hasRim ||
            inline.getPropertyValue(kWebSurfaceRimSweepVar).isNotEmpty;
        if (node.id == tracked.id &&
            tracked.style == style &&
            tracked.mode == mode &&
            tracked.bendWithheld == bendWithheld &&
            tracked.plain == plain &&
            keepsBend &&
            keepsRim) {
          continue;
        }

        // Framework style updates can remove our filter without changing the
        // id or material. Rebind against the newly authored base, preserving
        // a caller's changed blur and allowing a new CSS material to resolve.
        _disposeLegacyOrDefer(node, tracked);
        if (filter.isEmpty || filter.contains(refractionFilterId(tracked.id))) {
          if (inline.getPropertyValue('backdrop-filter').isNotEmpty) {
            inline.removeProperty('backdrop-filter');
          }
        } else if (inline.getPropertyValue('backdrop-filter') != filter) {
          inline.setProperty('backdrop-filter', filter);
        }
        _runtimes.remove(node);
      }

      final role = node.classList.contains(kWebSurfaceRoleFunctional)
          ? CoreSurfaceRole.functional
          : CoreSurfaceRole.content;
      // What the stylesheet states about this surface that the preset does
      // not — an app's tuned light and law. Empty for an untuned sheet.
      final computed = web.window.getComputedStyle(node);
      // Not a tear-off of `getPropertyValue`: dart2js refuses to tear off an
      // external member of an interop type.
      String property(String name) => computed.getPropertyValue(name);
      final inputs = SurfaceRuntimeInputs.read(property);
      final rims = rimOn(role)
          ? inputs.rimsFor(recipe.surfaceFor(role)!.sheen!.bevel!)
          : null;
      final rim = rims?.light;

      // The bend goes only where there is a backdrop pass to bend. A
      // nested surface dropped its pass (the stylesheet says `none`), and
      // Flutter mounts no shader there either — a filter appended to
      // `none` is an invalid list the browser throws away, so this is
      // parity rather than economy.
      //
      // Nor where the browser cannot draw the filter. The runtime writes
      // nothing there, and a host that had counted on a bend would find its
      // filter missing on every pass and rebuild the attachment each time.
      //
      // A surface whose caller already stated a refraction has its own
      // runtime; a second one here would append a second filter and bend
      // the backdrop twice. It still gets the rim from here — the rim is
      // the theme's, not the caller's.
      //
      // "Carries a refraction" is asked of the refraction's own id, not of any
      // `url()`: the stylesheet puts filters of its own in the same list (the
      // frost, the body shade), and a surface with one of those would
      // otherwise read as already bent and never be bent.
      final existing = computed.getPropertyValue('backdrop-filter');
      final hasPass = existing.isNotEmpty && existing != 'none';
      // And not where the adaptive-quality tier goes without it: the bend is
      // the one effect this host adds on top of the stylesheet's material, so
      // it is the one a lower tier has to be told to leave out. The rim stays
      // — it is the edge band, which every tier keeps.
      final bend =
          !bendWithheld &&
              refraction != null &&
              hasPass &&
              !existing.contains('#$kRefractionFilterIdPrefix') &&
              webSurfaceRefractionSupported
          ? inputs.refractionFor(refraction)
          : null;
      if (bend == null && rim == null) continue;

      final id = node.id.isEmpty
          ? 'coui-refracted-${(_hostIdSeed++).toRadixString(36)}'
          : node.id;
      if (node.id != id) node.id = id;
      _runtimes[node] = _Attachment(
        id,
        style,
        mode,
        SurfaceRefractionRuntime(elementId: id)
          ..attach(bend, rim: rim, rimInDarkMode: rims?.dark),
        hasBend: bend != null,
        hasRim: rim != null,
        bendWithheld: bendWithheld,
        plain: plain,
      );
    }

    // Surfaces that left the document take their runtime with them —
    // otherwise the SVG filter host it appended outlives the element it
    // was built for, once per mount, for the life of the page.
    _runtimes.removeWhere((element, attachment) {
      if (present.contains(element)) return false;
      _disposeLegacyOrDefer(element, attachment);
      return true;
    });
    _managed.removeWhere((node, controller) {
      if (present.contains(node) && controller.owner.active) return false;
      _stopManaged(controller);
      return true;
    });
    _managedIds.removeWhere((node, _) => !node.isConnected);
    _retireLegacy();
    retireUnusedManagedSurfaceResources();
  }
}

/// One surface's runtime and the id it was attached under.
///
/// The id is kept beside the runtime because it is the only way to tell
/// that the attachment has gone stale: the runtime finds its element by
/// id, so an element whose id the framework stripped has a runtime that
/// can no longer reach it.
class _Attachment {
  const _Attachment(
    this.id,
    this.style,
    this.mode,
    this.runtime, {
    required this.hasBend,
    required this.hasRim,
    required this.bendWithheld,
    required this.plain,
  });

  /// Whether the filter list the runtime appended to was computed under a
  /// preference that takes the frost and the shade away (more contrast, or a
  /// forced palette). It is as stale as the palette is when that flips.
  final bool plain;

  final bool hasBend;
  final bool hasRim;

  /// Whether the quality tier the surface was attached under went without
  /// the bend. Kept so that a step either way makes the attachment stale:
  /// one made while the bend was withheld cannot be the one that gives it
  /// back, and one that carries it cannot be the one that withholds it.
  final bool bendWithheld;

  final CoreSurfaceStyleId style;

  /// The palette the filter was appended under. The base list the runtime
  /// appends to is the one the stylesheet computed for it, so an attachment
  /// made under the other palette is stale the moment the palette changes.
  final CoreBrightness mode;

  final String id;
  final SurfaceRefractionRuntime runtime;
}

// Same source recipe/tuning/eligibility calculation as the unmarked branch,
// performed on the actual acknowledged normal base, never an expected style.
ManagedSurfaceEffects _resolveManagedEffects(
  web.Element node,
  CoreSurfaceRecipe recipe,
  CoreSurfaceRole role,
  bool bendWithheld,
) {
  final computed = web.window.getComputedStyle(node);
  String property(String name) => computed.getPropertyValue(name);
  final inputs = SurfaceRuntimeInputs.read(property);
  final bevel = recipe.surfaceFor(role)?.sheen?.bevel;
  final rims = bevel?.drawsRim == true ? inputs.rimsFor(bevel!) : null;
  final refraction = recipe.refraction;
  final existing = computed.getPropertyValue('backdrop-filter');
  final hasPass = existing.isNotEmpty && existing != 'none';
  final bend =
      !bendWithheld &&
          refraction != null &&
          hasPass &&
          !existing.contains('#$kRefractionFilterIdPrefix') &&
          webSurfaceRefractionSupported
      ? inputs.refractionFor(refraction)
      : null;
  return ManagedSurfaceEffects(
    bend: bend,
    rim: rims?.light,
    darkRim: rims?.dark,
  );
}

class _SurfaceHostSettlement {
  const _SurfaceHostSettlement(
    this.host,
    this.lifetime,
    this.shutdown,
    this.controllers,
  );

  final SurfaceRefractionHost? host;
  final Object lifetime;
  final Future<void>? shutdown;
  final Map<ManagedSurfaceController, Object> controllers;
}

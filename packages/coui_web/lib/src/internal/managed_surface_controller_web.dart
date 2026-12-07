import 'dart:async';

import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/components/infra/outlined_container/refraction_map.dart';
import 'package:coui_web/src/internal/surface_dom_owner_contract.dart';
import 'package:coui_web/src/internal/surface_dom_owner_web.dart';
import 'package:coui_web/src/internal/surface_effect_driver_web.dart';
import 'package:meta/meta.dart';
import 'package:web/web.dart' as web;

/// Source recipe inputs retained independently from actual CSS/base reads.
@immutable
class ManagedSurfaceConfiguration {
  /// Retains the production recipe inputs used for one synchronization.
  const ManagedSurfaceConfiguration({
    required this.style,
    required this.mode,
    required this.role,
    required this.bendWithheld,
    required this.plain,
  });

  /// The actual selected material preset.
  final CoreSurfaceStyleId style;

  /// The actual palette used when resolving the surface.
  final CoreBrightness mode;

  /// The actual surface role used by the recipe.
  final CoreSurfaceRole role;

  /// Whether the current quality policy withholds refraction.
  final bool bendWithheld;

  /// Whether current user preferences request plain surfaces.
  final bool plain;

  @override
  bool operator ==(Object other) =>
      other is ManagedSurfaceConfiguration &&
      style == other.style &&
      mode == other.mode &&
      role == other.role &&
      bendWithheld == other.bendWithheld &&
      plain == other.plain;

  @override
  int get hashCode => Object.hash(style, mode, role, bendWithheld, plain);
}

/// Actual recipe/tuning resolution performed after the normal base ack.
class ManagedSurfaceEffects {
  /// Retains actual recipe and stylesheet tuning results for the driver.
  const ManagedSurfaceEffects({this.bend, this.rim, this.darkRim});

  /// The actual eligible refraction request, if any.
  final CoreSurfaceRefraction? bend;

  /// The actual light-palette rim request, if any.
  final CoreSurfaceEdgeBevel? rim;

  /// The actual alternate dark-palette rim request, if any.
  final CoreSurfaceEdgeBevel? darkRim;
}

final List<_RetiredDriver> _retired = [];

/// Retires resources only after the actual node no longer references them.
void retireUnusedManagedSurfaceResources() {
  _retired.removeWhere((retired) {
    if (retired.node.isConnected &&
        referencesManagedSurfaceFilter(retired.node, retired.id)) {
      return false;
    }
    retired.driver.dispose();
    return true;
  });
}

/// Whether managed resource retirement records remain unresolved.
bool get hasPendingManagedSurfaceRetirement => _retired.isNotEmpty;

/// Exact local resource references, not substring matching of caller IDs.
/// A malformed/unresolved URL remains conservatively pending for retirement.
bool referencesManagedSurfaceFilter(web.Element node, String id) {
  final filterId = refractionFilterId(id);
  final text = web.window
      .getComputedStyle(node)
      .getPropertyValue('backdrop-filter');
  try {
    for (final value in _cssFilterURLs(text)) {
      final url = web.URL(value, web.document.baseURI);
      final document = web.URL(web.document.URL);
      final local =
          value.startsWith('#') ||
          (url.origin == document.origin &&
              url.pathname == document.pathname &&
              url.search == document.search);
      if (!local || url.hash.isEmpty) continue;
      final encoded = url.hash
          .substring(1)
          .replaceAllMapped(
            RegExp('%(?![0-9a-fA-F]{2})'),
            (_) => '%25',
          );
      if (Uri.decodeComponent(encoded) == filterId) return true;
    }
    return false;
  } on FormatException {
    return true;
  }
}

Iterable<String> _cssFilterURLs(String css) sync* {
  final functions = RegExp(r'(?<![a-zA-Z0-9_-])url\s*\(', caseSensitive: false);
  var offset = 0;
  while (offset < css.length) {
    final match = functions.firstMatch(css.substring(offset));
    if (match == null) return;
    var index = offset + match.end;
    while (index < css.length && _cssSpace(css.codeUnitAt(index))) {
      index++;
    }
    final quote =
        index < css.length &&
            (css.codeUnitAt(index) == 34 || css.codeUnitAt(index) == 39)
        ? css.codeUnitAt(index++)
        : null;
    final value = StringBuffer();
    var closed = false;
    while (index < css.length) {
      final code = css.codeUnitAt(index++);
      if ((quote != null && code == quote) || (quote == null && code == 41)) {
        closed = true;
        break;
      }
      if (code != 92) {
        if (quote == null && _cssSpace(code)) {
          while (index < css.length && _cssSpace(css.codeUnitAt(index))) {
            index++;
          }
          if (index >= css.length || css.codeUnitAt(index++) != 41) {
            throw const FormatException('Unresolved actual CSS filter URL.');
          }
          closed = true;
          break;
        }
        value.writeCharCode(code);
        continue;
      }
      if (index >= css.length) {
        throw const FormatException('Unresolved actual CSS filter URL escape.');
      }
      final next = css.codeUnitAt(index);
      if (_cssHex(next)) {
        final start = index;
        while (index < css.length &&
            index - start < 6 &&
            _cssHex(css.codeUnitAt(index))) {
          index++;
        }
        final scalar = int.parse(css.substring(start, index), radix: 16);
        value.writeCharCode(
          scalar == 0 ||
                  scalar > 0x10ffff ||
                  (scalar >= 0xd800 && scalar <= 0xdfff)
              ? 0xfffd
              : scalar,
        );
        if (index < css.length && _cssSpace(css.codeUnitAt(index))) index++;
      } else if (next == 10 || next == 12 || next == 13) {
        index++;
        if (next == 13 && index < css.length && css.codeUnitAt(index) == 10) {
          index++;
        }
      } else {
        value.writeCharCode(next);
        index++;
      }
    }
    if (!closed) {
      throw const FormatException('Unterminated actual CSS filter URL.');
    }
    if (quote != null) {
      while (index < css.length && _cssSpace(css.codeUnitAt(index))) {
        index++;
      }
      if (index >= css.length || css.codeUnitAt(index++) != 41) {
        throw const FormatException('Unterminated actual CSS filter URL.');
      }
    }
    yield value.toString();
    offset = index;
  }
}

bool _cssSpace(int code) =>
    code == 9 || code == 10 || code == 12 || code == 13 || code == 32;

bool _cssHex(int code) =>
    (code >= 48 && code <= 57) ||
    (code >= 65 && code <= 70) ||
    (code >= 97 && code <= 102);

class _RetiredDriver {
  const _RetiredDriver(this.node, this.id, this.driver);

  final web.Element node;
  final String id;
  final SurfaceEffectDriver driver;
}

/// The first normal Button path. It never writes the named root's DOM/CSSOM.
class ManagedSurfaceController {
  /// Creates a controller for the exact registered normal owner.
  ManagedSurfaceController({
    required this.owner,
    required this.allocateId,
    required this.retainedAllocatedId,
    required this.rememberAllocatedId,
    required this.onFailure,
    required this.retireOtherResources,
  }) {
    _stopListening = owner.onRevoke(_revoke);
  }

  /// The exact actual owner supplying normal declaration commits.
  final SurfaceDomOwnerHandle owner;

  /// Allocates a private ID only when the actual effective base ID is empty.
  final String Function() allocateId;

  /// Reads the private allocation retained for this exact node.
  final String? Function() retainedAllocatedId;

  /// Retains a new private allocation for this exact node.
  final void Function(String id) rememberAllocatedId;

  /// Reports the retained actual transaction failure.
  final void Function(Object error, StackTrace stack) onFailure;

  /// Retires prior resources after a real normal clear acknowledgment.
  final void Function() retireOtherResources;
  late final void Function() _stopListening;
  Future<void> _tail = Future<void>.value();
  ManagedSurfaceConfiguration? _configuration;
  SurfaceEffectDriver? _driver;
  _NormalStyleTarget? _target;
  String? _driverId;
  String? _generatedId;
  String? _publishedStyle;
  String? _publishedGeneratedId;
  Object? _failure;
  late StackTrace _failureStack;
  int _request = 0;
  int _pendingOperations = 0;
  bool _closed = false;
  bool _attaching = false;
  final Set<SurfaceEffectDriver> _queuedOverlays = Set.identity();

  /// Whether this controller and its actual source owner remain active.
  bool get active => !_closed && owner.active;

  /// The actual requested transaction generation, never a browser frame ID.
  int get revision => _request;

  /// This is a local normal-commit condition, never a source/auth receipt.
  bool get matchesLastNormalAttributes {
    late Map<String, String> expected;
    try {
      expected = owner.readCurrent().actualAttributes;
    } on Object {
      return false;
    }
    final actual = owner.node.attributes;
    if (expected.length != actual.length) return false;
    for (var index = 0; index < actual.length; index++) {
      final attribute = actual.item(index)!;
      if (expected[attribute.name] != attribute.value) return false;
    }
    return true;
  }

  /// Completes after queued actual work, rethrowing its retained failure.
  Future<void> get settled async {
    while (true) {
      final pending = _tail;
      await pending;
      if (identical(pending, _tail)) break;
    }
    if (active) owner.readCurrent().requireCurrent();
    final failure = _failure;
    if (failure != null) {
      Error.throwWithStackTrace(failure, _failureStack);
    }
  }

  /// Opaque, engine-local completed-work condition. It has no frame semantics.
  Object captureSettlement() {
    _requireSettlementState();
    return _ManagedSurfaceSettlement(
      this,
      _request,
      owner.readCurrent(),
      _driver,
      _target,
    );
  }

  /// Revalidates the exact owner/commit and actual pending-work condition.
  bool isSettlementCurrent(Object checkpoint) {
    final failure = _failure;
    if (failure != null) Error.throwWithStackTrace(failure, _failureStack);
    if (checkpoint is! _ManagedSurfaceSettlement ||
        !identical(checkpoint.controller, this) ||
        !active ||
        _pendingOperations != 0 ||
        _attaching ||
        _queuedOverlays.isNotEmpty ||
        checkpoint.request != _request ||
        !identical(checkpoint.driver, _driver) ||
        !identical(checkpoint.target, _target)) {
      return false;
    }
    final current = owner.readCurrent();
    final held = checkpoint.ack;
    current.requireCurrent();
    return identical(current.sourceEpoch, held.sourceEpoch) &&
        current.sequence == held.sequence &&
        identical(current.declaration, held.declaration) &&
        identical(current.element, held.element) &&
        identical(current.render, held.render) &&
        matchesLastNormalAttributes;
  }

  void _requireSettlementState() {
    final failure = _failure;
    if (failure != null) Error.throwWithStackTrace(failure, _failureStack);
    if (!active ||
        _pendingOperations != 0 ||
        _attaching ||
        _queuedOverlays.isNotEmpty) {
      throw StateError('Normal surface transaction settlement is pending.');
    }
    owner.readCurrent().requireCurrent();
  }

  /// Queues actual changed recipe inputs or an explicit CSS-context refresh.
  void synchronize(
    ManagedSurfaceConfiguration configuration,
    ManagedSurfaceEffects Function(web.Element node) resolve, {
    bool refresh = false,
  }) {
    if (!active) return;
    if (!refresh && _configuration == configuration) return;
    _configuration = configuration;
    final request = ++_request;
    _schedule(() => _refresh(request, resolve));
  }

  void _schedule(Future<void> Function() operation, {bool cleanup = false}) {
    _pendingOperations++;
    _tail = _tail.then((_) async {
      try {
        if (_failure != null && !cleanup) return;
        await operation();
      } on _SupersededTransaction {
        return;
      } on Object catch (error, stack) {
        if (_closed && !cleanup) return;
        _failure = error;
        _failureStack = stack;
        onFailure(error, stack);
      } finally {
        _pendingOperations--;
      }
    });
  }

  void _require(int request) {
    if (!active || _request != request) {
      throw const _SupersededTransaction();
    }
    owner.readCurrent().requireCurrent();
  }

  Future<SurfaceDomCommitAck> _commit(
    int request, {
    String? generatedId,
    String? styleText,
  }) async {
    _require(request);
    final current = owner.readCurrent();
    final ack = await owner.commit(
      SurfaceDomPatch(
        sourceEpoch: current.sourceEpoch,
        generatedId: generatedId,
        styleText: styleText,
      ),
    );
    _require(request);
    ack.requireCurrent();
    if (generatedId != null && owner.node.id != generatedId) {
      throw StateError('Actual normal surface generated ID was not committed.');
    }
    if (styleText != null && owner.node.getAttribute('style') != styleText) {
      throw StateError('Actual normal surface effect style was not committed.');
    }
    return ack;
  }

  Future<void> _refresh(
    int request,
    ManagedSurfaceEffects Function(web.Element node) resolve,
  ) async {
    if (!active || request != _request) return;
    // The actual source/base commit temporarily omits our private automatic ID.
    // A real caller/scoped/raw ID is then read from the ordinary renderer.
    await _commit(request);
    _publishedStyle = null;
    _publishedGeneratedId = null;
    _disposeDriverAfterClear();
    retireOtherResources();
    retireUnusedManagedSurfaceResources();
    _require(request);
    final node = owner.node;
    final effects = resolve(node);
    final suppliedId = node.id;
    final needsEffects = effects.bend != null || effects.rim != null;
    String? generatedId;
    if (suppliedId.isEmpty) {
      generatedId = retainedAllocatedId();
      if (generatedId == null && needsEffects) {
        generatedId = allocateId();
        rememberAllocatedId(generatedId);
      }
    }
    _generatedId = generatedId;
    if (generatedId != null) {
      await _commit(request, generatedId: generatedId);
      if (node.id != generatedId) {
        throw StateError(
          'Actual normal surface generated ID was not committed.',
        );
      }
    }
    if (!needsEffects) return;
    _require(request);
    final id = node.id;
    if (id.isEmpty) throw StateError('Actual normal effect root needs an ID.');
    if (effects.bend != null &&
        web.document.getElementById(refractionFilterId(id)) != null) {
      throw StateError(
        'Normal surface filter ID already has another resource.',
      );
    }
    // Parse only the actual acknowledged inline declaration on a disconnected
    // scratch style object. It is not attached, laid out, sampled or rendered.
    late final _NormalStyleTarget target;
    late final SurfaceEffectDriver driver;
    target = _NormalStyleTarget(
      (node as web.HTMLElement).style.cssText,
      () => _queueOverlay(driver, target),
    );
    driver = SurfaceEffectDriver(
      elementId: () => id,
      currentElement: () => active ? node : null,
      supportsRefraction: () => webSurfaceRefractionSupported,
      styleTarget: (_) => target,
    );
    _target = target;
    _driver = driver;
    _driverId = id;
    _attaching = true;
    try {
      driver.attach(
        effects.bend,
        rim: effects.rim,
        rimInDarkMode: effects.darkRim,
      );
    } finally {
      _attaching = false;
    }
    // SVG resources have been created synchronously by the unchanged driver
    // before their actual URL is emitted by this normal declaration commit.
    await _publishOverlay(request, driver, target);
  }

  void _queueOverlay(
    SurfaceEffectDriver driver,
    _NormalStyleTarget target,
  ) {
    if (!active ||
        _attaching ||
        !identical(_driver, driver) ||
        !identical(_target, target) ||
        _queuedOverlays.contains(driver)) {
      return;
    }
    final request = _request;
    _queuedOverlays.add(driver);
    _schedule(() async {
      _queuedOverlays.remove(driver);
      if (!active || request != _request || !identical(_driver, driver)) return;
      await _publishOverlay(request, driver, target);
    });
  }

  Future<void> _publishOverlay(
    int request,
    SurfaceEffectDriver driver,
    _NormalStyleTarget target,
  ) async {
    if (!identical(_driver, driver)) return;
    final styleText = target.cssText;
    if (_publishedStyle == styleText &&
        _publishedGeneratedId == _generatedId &&
        matchesLastNormalAttributes) {
      owner.readCurrent().requireCurrent();
      return;
    }
    await _commit(request, generatedId: _generatedId, styleText: styleText);
    _publishedStyle = styleText;
    _publishedGeneratedId = _generatedId;
    if (target.cssText != styleText) _queueOverlay(driver, target);
  }

  void _disposeDriverAfterClear() {
    final driver = _driver;
    if (driver == null) return;
    final id = _driverId!;
    if (owner.node.isConnected &&
        referencesManagedSurfaceFilter(owner.node, id)) {
      throw StateError(
        'Normal surface clear acknowledgment retained its filter.',
      );
    }
    _driver = null;
    _target = null;
    _driverId = null;
    driver.dispose();
  }

  /// Stop requests clear through the actual owner before releasing resources.
  Future<void> stop() async {
    if (!active) return;
    if (_failure != null) {
      _revoke();
      await settled;
      return;
    }
    final request = ++_request;
    final done = Completer<void>();
    _schedule(() async {
      try {
        await _commit(request, generatedId: _generatedId);
        _disposeDriverAfterClear();
      } finally {
        _revoke();
        done.complete();
      }
    }, cleanup: true);
    await done.future;
    await settled;
  }

  void _revoke() {
    if (_closed) return;
    _closed = true;
    _request++;
    _stopListening();
    final driver = _driver;
    final id = _driverId;
    _driver = null;
    _target = null;
    _driverId = null;
    if (driver != null && id != null) {
      _retired.add(_RetiredDriver(owner.node, id, driver));
      retireUnusedManagedSurfaceResources();
    }
  }
}

/// Only the real driver's style operations alter this scratch declaration.
/// Publication is a later ordinary State commit, never a managed root write.
final class _NormalStyleTarget implements SurfaceEffectStyleTarget {
  _NormalStyleTarget(String actualInlineText, this.onChanged) {
    _style = (web.document.createElement('div') as web.HTMLElement).style;
    _style.cssText = actualInlineText;
  }

  late final web.CSSStyleDeclaration _style;
  final void Function() onChanged;

  String get cssText => _style.cssText;

  @override
  String getPropertyValue(String name) => _style.getPropertyValue(name);

  @override
  void setProperty(String name, String value) {
    final before = _style.cssText;
    _style.setProperty(name, value);
    if (_style.cssText != before) onChanged();
  }

  @override
  String removeProperty(String name) {
    final before = _style.cssText;
    final removed = _style.removeProperty(name);
    if (_style.cssText != before) onChanged();
    return removed;
  }
}

class _SupersededTransaction implements Exception {
  const _SupersededTransaction();
}

class _ManagedSurfaceSettlement {
  const _ManagedSurfaceSettlement(
    this.controller,
    this.request,
    this.ack,
    this.driver,
    this.target,
  );

  final ManagedSurfaceController controller;
  final int request;
  final SurfaceDomCommitAck ack;
  final SurfaceEffectDriver? driver;
  final _NormalStyleTarget? target;
}

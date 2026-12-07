import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_core/coui_core.dart';
import 'package:coui_web/src/components/infra/outlined_container/refraction_map_web.dart';
import 'package:coui_web/src/util/web_constants.dart';
import 'package:universal_web/web.dart' as web;

const _kObservationDeadline = Duration(seconds: 3);
const _kRequest = CoreSurfaceRefraction(bezel: 0.15, lens: 0.08);
const _kRim = CoreSurfaceEdgeBevel(
  thickness: 1,
  lightAngle: -45,
  lightIntensity: 0.6,
  rimWidth: 1,
  rimIntensity: 0.5,
);
const _kDarkRim = CoreSurfaceEdgeBevel(
  thickness: 1,
  lightAngle: 135,
  lightIntensity: 0.6,
  rimWidth: 1,
  rimIntensity: 0.5,
);

@JS('__COUI_LEGACY_SURFACE_REFRACTION__')
external set _bridge(JSFunction value);

/// Ordinary JS fixture entry.
/// Root may call the installer from a combined entry.
void main() => installLegacySurfaceRefractionControls();

void installLegacySurfaceRefractionControls() {
  _bridge = ((JSString command) => _dispatch(command.toDart).toJS).toJS;
}

Future<JSString> _dispatch(String command) async {
  try {
    return jsonEncode(await runLegacySurfaceRefractionControl(command)).toJS;
  } on Object catch (error, stack) {
    return jsonEncode({
      'passed': false,
      'command': command,
      'error': '$error',
      'stack': '$stack',
    }).toJS;
  }
}

Future<Map<String, Object?>> runLegacySurfaceRefractionControl(
  String command,
) async {
  final fixture = _Fixture(command);
  late Map<String, Object?> result;
  try {
    result = switch (command) {
      'attach-resize-dispose' => await _attachResize(fixture),
      'live-base-cache-lifetime' => await _liveBase(fixture),
      'no-refraction-and-actual-fallback' => _noRefraction(fixture),
      'virtual-id-getter' => await _virtualGetter(fixture),
      _ => throw ArgumentError.value(command, 'command'),
    };
  } finally {
    fixture.cleanup();
  }
  fixture.requireClean();
  return {
    'passed': true,
    'command': command,
    'browserUserAgent': web.window.navigator.userAgent,
    'actualRuntimeCapability': webSurfaceRefractionSupported,
    'actualCSSSupportQuery': web.CSS.supports(
      'backdrop-filter',
      'url("#coui-refraction-probe")',
    ),
    'syntheticOwnedDOMFixture': true,
    'normalComponentOrOwnerMount': false,
    'sourceAuthenticated': false,
    'pairEligible': false,
    'visualOrCrossBrowserQualification': false,
    'cleanupComplete': true,
    ...result,
  };
}

Future<Map<String, Object?>> _attachResize(_Fixture fixture) async {
  _requireRefraction();
  final node = fixture.element('resize');
  node.style.setProperty(kWebSurfacePassVar, 'blur(11px)');
  fixture.rule('#${node.id}{backdrop-filter:var($kWebSurfacePassVar)}');
  final before = _snapshot(node);
  final runtime = fixture.runtime(node.id)
    ..attach(_kRequest, rim: _kRim, rimInDarkMode: _kDarkRim);
  final attached = _snapshot(node);
  _check(attached['filter'] != null, 'Synchronous filter attachment missing.');
  _check(
    node.style.getPropertyValue(kWebSurfaceRimSweepVar).isNotEmpty,
    'Actual light rim missing.',
  );
  _check(
    node.style.getPropertyValue(kWebSurfaceRimSweepDarkVar).isNotEmpty,
    'Actual dark rim missing.',
  );
  final oldWidth = _mapWidth(node.id);
  node.style.width = '72px';
  await _until(
    () =>
        _mapWidth(node.id) == '${node.offsetWidth}' &&
        _mapWidth(node.id) != oldWidth,
  );
  final resized = _snapshot(node);
  fixture.dispose(runtime);
  final disposed = _snapshot(node);
  _check(_filter(node.id) == null, 'Disposed filter resource remains.');
  _check(
    node.style.getPropertyValue('backdrop-filter') ==
        (before['inlineBackdropFilter']! as String),
    'Original base not restored.',
  );
  _check(
    node.style.getPropertyValue(kWebSurfaceRimSweepVar).isEmpty &&
        node.style.getPropertyValue(kWebSurfaceRimSweepDarkVar).isEmpty,
    'Disposed rim bindings remain.',
  );
  node.style.width = '80px';
  await _twoFrames();
  _check(_filter(node.id) == null, 'Observer recreated a disposed filter.');
  // The real public dispose contract is idempotent, including root restoration.
  runtime.dispose();
  _check(
    node.style.getPropertyValue('backdrop-filter') ==
        (before['inlineBackdropFilter']! as String),
    'Second dispose changed base.',
  );
  return {
    'before': before,
    'attached': attached,
    'resized': resized,
    'disposed': disposed,
    'observerAfterDisposeResourceAbsent': true,
  };
}

Future<Map<String, Object?>> _liveBase(_Fixture fixture) async {
  _requireRefraction();
  final first = fixture.element('live');
  final second = fixture.element('same-geometry');
  first.style.removeProperty('backdrop-filter');
  first.style.setProperty(kWebSurfacePassVar, 'blur(3px)');
  fixture.rule('#${first.id}{backdrop-filter:var($kWebSurfacePassVar)}');
  final baseBefore = _snapshot(first);
  final cacheBefore = refractionMapCacheSize;
  final a = fixture.runtime(first.id)..attach(_kRequest);
  final cacheAfterFirst = refractionMapCacheSize;
  final mapBefore = _mapURI(first.id);
  _check(
    mapBefore != null && mapBefore.startsWith('data:image/png'),
    'Actual map image data is missing.',
  );
  final inline = first.style.getPropertyValue('backdrop-filter');
  _check(
    inline.startsWith('var($kWebSurfacePassVar) '),
    'Live variable reference was replaced with a sampled base.',
  );
  final b = fixture.runtime(second.id)..attach(_kRequest);
  _check(_mapURI(second.id) == mapBefore, 'Equal geometry map differs.');
  _check(
    refractionMapCacheSize == cacheAfterFirst,
    'Equal geometry unexpectedly grew the shared map cache.',
  );
  final liveBeforeChange = _snapshot(first);
  first.style.setProperty(kWebSurfacePassVar, 'blur(7px)');
  await _twoFrames();
  final liveAfter = _snapshot(first);
  _check(
    first.style.getPropertyValue('backdrop-filter') == inline,
    'Live base mutation rewrote the retained inline reference.',
  );
  _check(
    liveAfter['computedBackdropFilter'] !=
        liveBeforeChange['computedBackdropFilter'],
    'Actual computed backdrop did not respond to the live base.',
  );
  final secondFilter = _filter(second.id);
  fixture.dispose(a);
  _check(
    _filter(first.id) == null && identical(_filter(second.id), secondFilter),
    'Disposing one runtime damaged the other filter resource.',
  );
  _check(
    first.style.getPropertyValue('backdrop-filter') ==
        'var($kWebSurfacePassVar)',
    'Dispose lost the original live base.',
  );
  fixture.dispose(b);
  _check(_filter(second.id) == null, 'Second filter resource remains.');
  _check(
    refractionMapCacheSize == cacheAfterFirst,
    'Dispose unexpectedly removed shared cached maps.',
  );
  return {
    'before': baseBefore,
    'liveBeforeChange': liveBeforeChange,
    'liveAfter': liveAfter,
    'cacheBefore': cacheBefore,
    'cacheAfterFirst': cacheAfterFirst,
    'cacheAfterEqualGeometry': cacheAfterFirst,
    'cacheAfterDispose': refractionMapCacheSize,
    'actualSharedMapURI': mapBefore,
    'retainedInlineBase': inline,
    'separateResourceLifetime': true,
  };
}

Map<String, Object?> _noRefraction(_Fixture fixture) {
  final node = fixture.element('no-refraction');
  final before = _snapshot(node);
  final cacheBefore = refractionMapCacheSize;
  final runtime = fixture.runtime(node.id)
    ..attach(null, rim: _kRim, rimInDarkMode: _kDarkRim);
  final noRefraction = _snapshot(node);
  _check(
    _filter(node.id) == null && refractionMapCacheSize == cacheBefore,
    'No-refraction attachment created map/filter resources.',
  );
  _check(
    node.style.getPropertyValue('backdrop-filter') ==
        before['inlineBackdropFilter'],
    'No-refraction changed the base filter.',
  );
  _check(
    node.style.getPropertyValue(kWebSurfaceRimSweepVar).isNotEmpty,
    'No-refraction lost the actual requested rim.',
  );
  fixture.dispose(runtime);
  Map<String, Object?>? unsupportedObservation;
  if (!webSurfaceRefractionSupported) {
    final fallback = fixture.runtime(node.id)
      ..attach(_kRequest, rim: _kRim);
    unsupportedObservation = _snapshot(node);
    _check(
      _filter(node.id) == null &&
          refractionMapCacheSize == cacheBefore &&
          node.style.getPropertyValue('backdrop-filter') ==
              before['inlineBackdropFilter'],
      'Actual unsupported browser appended an SVG filter.',
    );
    fixture.dispose(fallback);
  }
  return {
    'before': before,
    'noRefraction': noRefraction,
    'actualUnsupportedBrowserObservation': unsupportedObservation,
    'unsupportedBrowserPathExecuted': unsupportedObservation != null,
    'WebKitExecutionClaim': false,
  };
}

Future<Map<String, Object?>> _virtualGetter(_Fixture fixture) async {
  _requireRefraction();
  final node = fixture.element('virtual');
  final runtime = _ObservedRuntime(node.id);
  fixture.track(runtime);
  _check(runtime.reads == 0, 'Construction evaluated the virtual ID getter.');
  runtime.attach(_kRequest);
  final afterSynchronousAttach = runtime.reads;
  _check(
    afterSynchronousAttach == 3,
    'Attach must preserve one lookup and both deferred filter-ID reads.',
  );
  _check(
    _filter(node.id) != null,
    'Overridden ID did not resolve actual node.',
  );
  await _twoFrames();
  final afterInitialObserver = runtime.reads;
  node.style.width = '88px';
  await _until(() => _mapWidth(node.id) == '${node.offsetWidth}');
  final afterResize = runtime.reads;
  _check(
    afterResize > afterInitialObserver &&
        (afterResize - afterSynchronousAttach) % 3 == 0,
    'Resize lost deferred lookup/filter-ID getter evaluations.',
  );
  fixture.dispose(runtime);
  _check(
    runtime.reads == afterResize + 1,
    'Dispose lost its original deferred target lookup.',
  );
  return {
    'constructorReads': 0,
    'afterSynchronousAttach': afterSynchronousAttach,
    'afterInitialObserver': afterInitialObserver,
    'afterActualResize': afterResize,
    'afterDispose': runtime.reads,
    'actualGetterValues': List<String>.of(runtime.values),
    'constructorArgumentIntentionallyDifferent': true,
    'sourceCallsites': {'targetLookups': 3, 'filterIdUsesPerApply': 2},
  };
}

final class _ObservedRuntime extends SurfaceRefractionRuntime {
  _ObservedRuntime(this._actualId) : super(elementId: 'unused-constructor-id');
  final String _actualId;
  int reads = 0;
  final List<String> values = [];
  @override
  String get elementId {
    reads++;
    values.add(_actualId);
    return _actualId;
  }
}

final class _Fixture {
  _Fixture(this.command);
  final String command;
  final List<web.HTMLElement> nodes = [];
  final List<web.HTMLStyleElement> sheets = [];
  final List<SurfaceRefractionRuntime> runtimes = [];
  web.HTMLElement element(String suffix) {
    final id = 'coui-legacy-control-$command-$suffix';
    _check(
      web.document.getElementById(id) == null,
      'Fixture ID already exists.',
    );
    final node = web.document.createElement('div') as web.HTMLElement
      ..id = id
      ..setAttribute(
        'style',
        'width:48px;height:32px;border-radius:6px;'
            'backdrop-filter:blur(2px);box-sizing:border-box',
      );
    nodes.add(node);
    web.document.body!.append(node);
    _check(
      node.isConnected && node.offsetWidth > 0 && node.offsetHeight > 0,
      'Owned DOM fixture is not actually laid out.',
    );
    return node;
  }

  void rule(String text) {
    final sheet = web.document.createElement('style') as web.HTMLStyleElement
      ..textContent = text;
    sheets.add(sheet);
    web.document.head!.append(sheet);
  }

  SurfaceRefractionRuntime runtime(String id) {
    final value = SurfaceRefractionRuntime(elementId: id);
    track(value);
    return value;
  }

  void track(SurfaceRefractionRuntime value) => runtimes.add(value);
  void dispose(SurfaceRefractionRuntime value) {
    value.dispose();
    runtimes.remove(value);
  }

  void cleanup() {
    for (final runtime in runtimes) {
      runtime.dispose();
    }
    runtimes.clear();
    for (final node in nodes) {
      node.remove();
    }
    for (final sheet in sheets) {
      sheet.remove();
    }
  }

  void requireClean() {
    for (final node in nodes) {
      _check(
        !node.isConnected && _filter(node.id) == null,
        'Owned node or filter leaked after cleanup.',
      );
    }
    _check(
      sheets.every((sheet) => !sheet.isConnected),
      'Owned stylesheet leaked.',
    );
  }
}

web.Element? _filter(String id) =>
    web.document.getElementById(refractionFilterId(id));
web.Element? _image(String id) =>
    _filter(id)?.querySelector('feImage[result="map"]');
String? _mapWidth(String id) => _image(id)?.getAttribute('width');
String? _mapURI(String id) => _image(id)?.getAttribute('href');
Map<String, Object?> _snapshot(web.HTMLElement node) => {
  'attributes': {
    for (var i = 0; i < node.attributes.length; i++)
      node.attributes.item(i)!.name: node.attributes.item(i)!.value,
  },
  'width': node.offsetWidth,
  'height': node.offsetHeight,
  'inlineBackdropFilter': node.style.getPropertyValue('backdrop-filter'),
  'computedBackdropFilter': web.window
      .getComputedStyle(node)
      .getPropertyValue('backdrop-filter'),
  'rim': node.style.getPropertyValue(kWebSurfaceRimSweepVar),
  'darkRim': node.style.getPropertyValue(kWebSurfaceRimSweepDarkVar),
  'filter': _filter(node.id)?.outerHTML,
  'mapWidth': _mapWidth(node.id),
  'mapURI': _mapURI(node.id),
};
void _requireRefraction() => _check(
  webSurfaceRefractionSupported,
  'REFRACTION_BROWSER_CAPABILITY_REQUIRED: no emulated support path.',
);
void _check(bool value, String message) {
  if (!value) throw StateError(message);
}

Future<void> _until(bool Function() predicate) async {
  final clock = Stopwatch()..start();
  while (!predicate()) {
    if (clock.elapsed >= _kObservationDeadline) {
      throw TimeoutException(
        'Actual ResizeObserver output did not arrive.',
        _kObservationDeadline,
      );
    }
    await _twoFrames().timeout(_kObservationDeadline - clock.elapsed);
  }
}

Future<void> _twoFrames() async {
  for (var i = 0; i < 2; i++) {
    final done = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => done.complete()).toJS);
    await done.future;
  }
}

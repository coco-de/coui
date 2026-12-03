// Test-only passive route inspection. Preview and controls remain opaque.
import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/base/fold_scope.dart'
    show FoldLayoutScope, FoldScopeHost;
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show div, section;

import '../../../src/model/box_observation_source_spec.dart';
import '../../../src/web/client_box_source_protocol.dart';
import '../../../src/web/runtime_capture_entry.dart' show runtimeCaptureApp;

const _kIdleWaitLimit = Duration(seconds: 5);

@JS('requestAnimationFrame')
external JSNumber _requestAnimationFrame(JSFunction callback);

@JS('CustomEvent')
extension type _CustomEvent._(JSObject _) implements JSObject {
  external factory _CustomEvent(String type, JSObject init);
}

extension type _EventInit._(JSObject _) implements JSObject {
  external factory _EventInit({
    required JSObject detail,
    required bool bubbles,
  });
}

extension type _Node(JSObject _) implements JSObject {
  external bool get isConnected;
  external bool dispatchEvent(JSObject event);
  external void setAttribute(String name, String value);
}

extension type _Exchange._(JSObject _) implements JSObject {
  external factory _Exchange({required JSObject request});
  external JSObject? get response;
  external String? get error;
}

extension type _Reply(JSObject _) implements JSObject {
  external JSObject get receipt;
  external JSFunction get validateCurrentBinding;
}

/// Original ColorPicker Playground values with portable document provenance.
/// Basis: current-main125-full-20261203/contracts/declaration-contract.CURRENT.
/// BEFORE-OBSERVATIONS.json, input color-picker/docs-v2-aa6c158e97a705fedb8d57f5276f20e0.
Map<String, Object?> docsPlaygroundLifecycleConfig() {
  const reference = 'docs-v2-aa6c158e97a705fedb8d57f5276f20e0';
  const key = 'color-picker-$reference-light-defaultStyle';
  return {
    'key': key,
    'component': 'color-picker',
    'variant': reference,
    'width': 800,
    'scene': {
      'tag': 'Playground',
      'attributes': {'component': 'color-picker'},
      'selections': [
        {
          'kind': 'props',
          'component': 'color-picker',
          'name': null,
          'props': {'pickerMode': 'rgb', 'promptMode': 'popover'},
          'label': null,
        },
      ],
      'origins': ['docs_core/content/components/color-picker.md:Playground[4]'],
      'anatomyParts': <Object?>[],
    },
    'currentClientBoxSource': {
      'kind': kClientDocsPlaygroundSourceKind,
      'entryKey': key,
      'source': BoxObservationSourceSpec.docsPlayground.toJson(),
      'renderPhase': kClientBoxSourcePhase,
    },
  };
}

/// Mount [app] once using runApp or testClient, then attach that same binding.
/// Root drives real viewport changes outside this fixture. No fake resize,
/// Fold feed, registry call, private State, CSS sampler or geometry is used.
class DocsPlaygroundLifecycleFixture {
  DocsPlaygroundLifecycleFixture(this.config) {
    if (jsonEncode(config) != jsonEncode(docsPlaygroundLifecycleConfig())) {
      throw StateError('Exact original ColorPicker lifecycle input required');
    }
    app = runtimeCaptureApp(config);
  }

  final Map<String, Object?> config;
  late final Component app;
  AppBinding? _binding;
  _Snapshot? _baseline;
  _Snapshot? _receiptSnapshot;
  JSObject? _reply;
  bool _requested = false;
  bool _mutated = false;

  void attach(AppBinding binding) {
    if (_binding != null) throw StateError('Fixture already attached');
    _binding = binding;
  }

  Future<Map<String, Object?>> ready() async {
    final current = await _idle();
    _baseline ??= current;
    return _describe(current);
  }

  Future<Map<String, Object?>> layout() async => _describe(await _idle());

  Future<Map<String, Object?>> exchange({
    required bool expectSuccess,
    bool requireResize = false,
    String expectedError = 'CLIENT_PLAYGROUND_ARMED_ROUTE_CHANGED',
  }) async {
    if (_requested) throw StateError('Only one original request per fixture');
    final current = await _idle();
    final baseline = _baseline;
    if (baseline == null) throw StateError('Call ready before exchange');
    if (requireResize) _assertResize(baseline, current);
    _requested = true;
    final request = config['currentClientBoxSource']!.jsify()! as JSObject;
    final detail = _Exchange(request: request);
    current.owned.first.dispatchEvent(
      _CustomEvent(
        kClientDocsPlaygroundSourceEvent,
        _EventInit(detail: detail, bubbles: false),
      ),
    );
    _reply = detail.response;
    final error = detail.error;
    if (expectSuccess) {
      if (_reply == null || error != null || !_valid()) {
        throw StateError('Expected original live reply, observed $error');
      }
      _receiptSnapshot = current;
    } else if (_reply != null ||
        error == null ||
        !error.contains(expectedError)) {
      throw StateError('Expected strict arm rejection, observed $error');
    }
    return {
      ..._describe(current),
      'passed': true,
      'responsePresent': _reply != null,
      'error': error,
      if (_reply != null) 'receipt': _Reply(_reply!).receipt.dartify(),
      'validation': _reply != null && _valid(),
    };
  }

  Future<Map<String, Object?>> validateAfterResize() async {
    final frozen = _receiptSnapshot;
    if (_reply == null || frozen == null) {
      throw StateError('Successful first exchange required');
    }
    final current = await _idle();
    _assertResize(frozen, current);
    final valid = _valid();
    if (valid) throw StateError('Retained receipt survived layout replacement');
    return {..._describe(current), 'passed': true, 'validation': valid};
  }

  /// A foreign Theme with the same ambient child must fail the original
  /// inherited child-forwarding check before any receipt can be minted.
  Future<Map<String, Object?>> replaceTheme({required bool equalValued}) async {
    if (_requested || _mutated || _baseline == null) {
      throw StateError('One pre-request mutation after ready required');
    }
    final current = await _idle();
    final old = current.theme.component as coui.Theme;
    final data = old.data;
    final foreign = coui.ThemeData(
      colorScheme: data.colorScheme,
      coreComponentTheme: data.coreComponentTheme,
      designSystem: data.designSystem,
      typography: data.typography,
      textScaling: equalValued ? data.textScaling : data.textScaling + 0.25,
      surfaceBlur: data.surfaceBlur,
      surfaceOpacity: data.surfaceOpacity,
    );
    current.theme.update(
      coui.Theme(key: old.key, data: foreign, child: old.child),
    );
    _mutated = true;
    await _idle();
    return {
      'mutation': 'public-Theme-input-and-data-replacement',
      'equalValued': equalValued,
      'sameChild': identical(
        (current.theme.component as coui.Theme).child,
        old.child,
      ),
      'sameData': identical(
        (current.theme.component as coui.Theme).data,
        data,
      ),
    };
  }

  Future<Map<String, Object?>> poisonOwnedAttribute() async {
    if (_requested || _mutated || _baseline == null) {
      throw StateError('One pre-request mutation after ready required');
    }
    final current = await _idle();
    current.owned[7].setAttribute('data-foreign-lifecycle-test', 'true');
    _mutated = true;
    return {'mutation': 'extra-owned-inner-attribute'};
  }

  bool _valid() =>
      _reply != null &&
      _Reply(
            _reply!,
          ).validateCurrentBinding.callAsFunction(null, _reply).dartify() ==
          true;

  Future<_Snapshot> _idle() async {
    final binding = _binding;
    if (binding == null) throw StateError('Mount and attach first');
    final deadline = DateTime.now().add(_kIdleWaitLimit);
    _Snapshot? previous;
    do {
      final frame = Completer<void>();
      _requestAnimationFrame(
        ((JSNumber _) {
          frame.complete();
        }).toJS,
      );
      await frame.future;
      if (binding.schedulerPhase.name != 'idle') continue;
      final current = _read(binding.rootElement!);
      if (previous != null && current.stableWith(previous)) return current;
      previous = current;
    } while (DateTime.now().isBefore(deadline));
    throw StateError('No two idle animation frames with the same public route');
  }

  Map<String, Object?> _describe(_Snapshot current) {
    final baseline = _baseline;
    return {
      'phase': _binding!.schedulerPhase.name,
      'layout': current.layoutValues,
      'ownedCount': current.owned.length,
      if (baseline != null) ...{
        'baselineLayout': baseline.layoutValues,
        'layoutValueChanged':
            jsonEncode(baseline.layoutValues) !=
            jsonEncode(current.layoutValues),
        'sameFoldElement': identical(baseline.fold, current.fold),
        'sameFoldInput': identical(baseline.scope, current.scope),
        'sameLayout': identical(baseline.scope.layout, current.scope.layout),
        'sameFoldChild': identical(baseline.scope.child, current.scope.child),
        'sameDirection': baseline.scope.direction == current.scope.direction,
        'sameOwned': _same(baseline.owned, current.owned),
      },
    };
  }

  _Snapshot _read(Element root) {
    final fragment = _one(root);
    if (!identical(fragment.component, app) || app is! Fragment) {
      throw StateError('Same original runtimeCaptureApp return required');
    }
    final top = _children(fragment);
    if (top.length != 2 || top[1].component is! coui.CoUIWeb) {
      throw StateError('Original Style and outer CoUIWeb required');
    }
    final outer = _application(top[1]);
    final observed = outer.child;
    final cap = _dom(_one(observed));
    final host = _dom(_one(cap));
    final contentTheme = _one(host);
    if (contentTheme.component is! InheritedComponent) {
      throw StateError('Original Content.wrapTheme return required');
    }
    final content = _one(contentTheme);
    final contentFragment = _one(content);
    if (contentFragment.component is! Fragment) {
      throw StateError('Original client Content fragment required');
    }
    final sectionRoot = _dom(_one(contentFragment));
    final playground = _dom(_one(sectionRoot));
    final nested = _application(_one(playground));
    final inner = _dom(nested.child);
    final innerChildren = _children(inner);
    if (innerChildren.length != 2) {
      throw StateError('Original main and opaque code frontier required');
    }
    final main = _dom(innerChildren.first);
    final stage = _dom(_children(main).first);
    final stageChildren = _children(stage);
    if (stageChildren.length != 2) {
      throw StateError('Original platforms and panes required');
    }
    final platforms = _dom(stageChildren[0]);
    final panes = _dom(stageChildren[1]);
    final pane = _dom(_one(panes));
    // Stop at pane and controls: neither opaque interior is traversed.
    final owned = [
      cap,
      host,
      sectionRoot,
      playground,
      nested.ambient,
      nested.scroll,
      nested.backdrop,
      inner,
      main,
      stage,
      platforms,
      panes,
      pane,
    ].map((e) => _Node((e.renderObject as DomRenderElement).node)).toList();
    if (owned.any((node) => !node.isConnected)) {
      throw StateError('Disconnected original owned node');
    }
    return _Snapshot(nested.fold, nested.theme, owned);
  }
}

void _assertResize(_Snapshot before, _Snapshot after) {
  if (jsonEncode(before.layoutValues) == jsonEncode(after.layoutValues) ||
      identical(before.scope, after.scope) ||
      identical(before.scope.layout, after.scope.layout) ||
      !identical(before.fold, after.fold) ||
      !identical(before.scope.child, after.scope.child) ||
      before.scope.direction != after.scope.direction ||
      !_same(before.owned, after.owned)) {
    throw StateError(
      'Real Fold value/input change with stable owners required',
    );
  }
}

class _Snapshot {
  _Snapshot(this.fold, this.theme, this.owned)
    : scope = fold.component as FoldLayoutScope,
      themeInput = theme.component;
  final Element fold;
  final InheritedElement theme;
  final FoldLayoutScope scope;
  final InheritedComponent themeInput;
  final List<_Node> owned;
  Map<String, Object?> get layoutValues => {
    'width': scope.layout.width,
    'height': scope.layout.height,
    'folds': scope.layout.folds.map((fold) => fold.toString()).toList(),
  };
  bool stableWith(_Snapshot other) =>
      identical(scope, other.scope) &&
      identical(scope.layout, other.scope.layout) &&
      identical(themeInput, other.themeInput) &&
      _same(owned, other.owned);
}

class _Application {
  _Application(
    this.fold,
    this.theme,
    this.ambient,
    this.scroll,
    this.backdrop,
    this.child,
  );
  final Element fold;
  final InheritedElement theme;
  final RenderObjectElement ambient;
  final RenderObjectElement scroll;
  final RenderObjectElement backdrop;
  final Element child;
}

// Closed public normal CoUIWeb route. Off-path head/styles/overlay layers,
// controls and preview are never walked, selected by RTTI strings, or sampled.
_Application _application(Element app) {
  if (app.component is! coui.CoUIWeb) {
    throw StateError('Original public CoUIWeb required');
  }
  final input = app.component as coui.CoUIWeb;
  final body = _one(app);
  final branches = _children(body);
  if (body.component is! Fragment || branches.length != 3) {
    throw StateError('Original three-branch CoUIWeb fragment required');
  }
  var e = branches[2];
  for (final type in [
    coui.CouiLocalizationsScope,
    coui.DensityScope,
    coui.AdaptiveQualityScope,
  ]) {
    if (e.component.runtimeType != type) {
      throw StateError('Original public inherited chain required');
    }
    e = _one(e);
  }
  if (e.component is! FoldScopeHost) {
    throw StateError('Original public FoldScopeHost required');
  }
  e = _one(e); // FoldScopeHost -> its current public FoldLayoutScope.
  if (e.component is! FoldLayoutScope) {
    throw StateError('Original public FoldLayoutScope required');
  }
  final fold = e;
  final theme = _one(e);
  if (theme is! InheritedElement || theme.component is! coui.Theme) {
    throw StateError('Original public Theme required');
  }
  final ambient = _dom(_one(theme));
  final ambientChildren = _children(ambient);
  if (ambientChildren.length != 3 ||
      ambientChildren[2].component is! coui.ScrollViewInterceptor) {
    throw StateError('Original styles and scroll branch required');
  }
  final scroll = _one(ambientChildren[2]);
  if (scroll is! RenderObjectElement ||
      scroll.renderObject is! DomRenderElement) {
    throw StateError('Original public direct scroll DOM required');
  }
  e = _one(scroll); // IconTheme.
  if (e.component is! coui.IconTheme) {
    throw StateError('Original IconTheme required');
  }
  e = _one(e); // RecentColorsScope.
  if (e.component is! coui.RecentColorsScope) {
    throw StateError('Original RecentColorsScope required');
  }
  e = _one(e); // Its actual public InheritedComponent return.
  if (e.component is! InheritedComponent) {
    throw StateError('Original RecentColors inherited return required');
  }
  e = _one(e); // OverlayHost.
  if (e.component is! coui.OverlayHost) {
    throw StateError('Original OverlayHost required');
  }
  e = _one(e); // OverlayPortal.
  if (e.component is! coui.OverlayPortal) {
    throw StateError('Original OverlayPortal required');
  }
  final overlay = _children(_one(e));
  if (overlay.length != 6) {
    throw StateError('Original complete overlay roster required');
  }
  final backdrop = _dom(overlay[1]);
  final child = _one(backdrop);
  if (!identical(child.component, input.child)) {
    throw StateError('Same original CoUIWeb child required');
  }
  return _Application(fold, theme, ambient, scroll, backdrop, child);
}

List<Element> _children(Element e) {
  final result = <Element>[];
  e.visitChildren(result.add);
  return result;
}

Element _one(Element e) {
  final children = _children(e);
  if (children.length != 1) throw StateError('One normal route child required');
  return children.single;
}

RenderObjectElement _dom(Element e) {
  if (e.component is! div && e.component is! section) {
    throw StateError('Original typed div or section required');
  }
  final dom = _one(e);
  if (dom is! RenderObjectElement || dom.renderObject is! DomRenderElement) {
    throw StateError('Original typed DOM render return required');
  }
  return dom;
}

bool _same(List<Object?> a, List<Object?> b) =>
    a.length == b.length && a.indexed.every((p) => identical(p.$2, b[p.$1]));

import 'dart:convert';

import 'package:jaspr/client.dart';
import 'package:universal_web/web.dart' as web;

import 'docs_capture_sample.dart';
import 'docs_text_role_output.dart';

/// Actual browser context around the existing normal Button scalar sample.
///
/// This is a companion diagnostic, not an incoming-constraint interpretation,
/// frame identity, source authenticator or cross-engine correspondence rule.
final class WebDocsCaptureContext {
  WebDocsCaptureContext._(
    this.sample,
    this.observerGeneration,
    this._generationCurrent,
    this._snapshot,
  ) : _stableBytes = jsonEncode(_snapshot.facts);

  factory WebDocsCaptureContext.read({
    required WebDocsCaptureSample sample,
    int? observerGeneration,
    bool Function()? isObserverGenerationCurrent,
  }) {
    if ((observerGeneration == null) != (isObserverGenerationCurrent == null) ||
        (observerGeneration != null && observerGeneration < 1)) {
      throw ArgumentError(
        'Supply a genuine generation and live guard together',
      );
    }
    sample.requireCurrent();
    if (isObserverGenerationCurrent?.call() == false) {
      throw StateError('DOCS_CAPTURE_CONTEXT_GENERATION_CHANGED');
    }
    final snapshot = _readContext(sample);
    sample.requireCurrent();
    return WebDocsCaptureContext._(
      sample,
      observerGeneration,
      isObserverGenerationCurrent,
      snapshot,
    )..requireCurrent();
  }

  final WebDocsCaptureSample sample;
  final int? observerGeneration;
  final bool Function()? _generationCurrent;
  final _ContextSnapshot _snapshot;
  final String _stableBytes;

  /// Defensive data copies; serialized facts are never live proof objects.
  Map<String, Object?> get raw =>
      (jsonDecode(_stableBytes) as Map).cast<String, Object?>();

  /// The clock is an actual local read and is excluded from stable comparison.
  Map<String, Object?> get checkpoint => {
    'readOperation': 'synchronous-owned-context-read',
    'observerGeneration': observerGeneration == null
        ? {
            'kind': 'unavailable',
            'reason': 'No genuine observer generation supplied at this seam.',
          }
        : {
            'kind': 'available',
            'value': observerGeneration,
            'origin': 'Live observer generation supplied by the caller.',
          },
    'localClock': jsonDecode(jsonEncode(_snapshot.clock)),
    'rasterFrameRelation': {
      'kind': 'unavailable',
      'reason':
          'Neither a generation nor performance.now '
          'is a raster frame ID.',
    },
  };

  static const _constraintLimitation =
      'Raw CSS does not prove a containing-block '
      'or cross-engine constraint rule.';
  static const _fontLimitation =
      'FontFaceSet status does not identify '
      'the actual font file used for glyphs.';

  static const List<String> limitations = [
    'DOMRect is an output rectangle, not incoming BoxConstraints.',
    _constraintLimitation,
    _fontLimitation,
    'Normal asset and executable bytes need separate operator evidence.',
    'No source authentication, pair eligibility, crop or whole-paint proof.',
  ];

  void requireCurrent() {
    sample.requireCurrent();
    if (_generationCurrent?.call() == false) {
      throw StateError('DOCS_CAPTURE_CONTEXT_GENERATION_CHANGED');
    }
    final current = _readContext(sample);
    sample.requireCurrent();
    if (!_sameObjects(_snapshot.nodes, current.nodes) ||
        !_sameObjects(_snapshot.parents, current.parents) ||
        !_sameObjects(_snapshot.routeHeld, current.routeHeld) ||
        !identical(_snapshot.document, current.document) ||
        _snapshot.routeParameters != current.routeParameters ||
        _snapshot.routeRaw != current.routeRaw ||
        jsonEncode(current.facts) != _stableBytes) {
      throw StateError('DOCS_CAPTURE_CONTEXT_CHANGED');
    }
  }
}

final class _ContextSnapshot {
  const _ContextSnapshot({
    required this.facts,
    required this.clock,
    required this.nodes,
    required this.parents,
    required this.routeHeld,
    required this.routeParameters,
    required this.routeRaw,
    required this.document,
  });
  final Map<String, Object?> facts;
  final Map<String, Object?> clock;
  final List<web.Element> nodes;
  final List<web.Element?> parents;
  final List<Object?> routeHeld;
  final String routeParameters;
  final String routeRaw;
  final web.Document document;
}

_ContextSnapshot _readContext(WebDocsCaptureSample sample) {
  final surface = sample.surface;
  final route = surface.input.read(surface.captureElement);
  final document = web.document;
  final documentElement = document.documentElement;
  if (documentElement == null) {
    throw StateError('DOCS_CAPTURE_CONTEXT_DOCUMENT_UNAVAILABLE');
  }
  final nodes = <web.Element>[];
  final parents = <web.Element?>[];
  final serializedNodes = <Map<String, Object?>>[];
  int retain(web.Element node) {
    final existing = nodes.indexWhere((n) => identical(n, node));
    if (existing >= 0) return existing;
    if (!node.isConnected || !identical(node.ownerDocument, document)) {
      throw StateError('DOCS_CAPTURE_CONTEXT_DETACHED_NODE');
    }
    final index = nodes.length;
    final rect = node.getBoundingClientRect();
    final css = web.window.getComputedStyle(node);
    nodes.add(node);
    parents.add(node.parentElement);
    serializedNodes.add({
      'localIndex': index,
      'tag': node.localName,
      'namespace': node.namespaceURI,
      'outputRect': {
        'x': _finite(rect.x),
        'y': _finite(rect.y),
        'width': _finite(rect.width, nonnegative: true),
        'height': _finite(rect.height, nonnegative: true),
      },
      'computedCSS': {
        for (final channel in _kContextChannels)
          channel: _cssFact(css.getPropertyValue(channel).trim()),
      },
    });
    return index;
  }

  List<int> chain(web.Element root) {
    final result = <int>[];
    for (web.Element? node = root; node != null; node = node.parentElement) {
      result.add(retain(node));
    }
    if (result.isEmpty || !identical(nodes[result.last], documentElement)) {
      throw StateError('DOCS_CAPTURE_CONTEXT_ANCESTOR_PATH_UNPROVED');
    }
    return result;
  }

  final geometryChain = chain(surface.geometry.node);
  final paintChain = chain(surface.paint.node);
  final textChain = chain(surface.text.node);
  final pane = route.previewPaneElement.slot.target?.renderObject;
  if (pane is! DomRenderElement) {
    throw StateError('DOCS_CAPTURE_CONTEXT_PANE_CHANGED');
  }
  int boundary(DomRenderElement render) {
    final index = nodes.indexWhere((n) => identical(n, render.node));
    if (index < 0 || !geometryChain.contains(index)) {
      throw StateError('DOCS_CAPTURE_CONTEXT_ROUTE_BOUNDARY_CHANGED');
    }
    return index;
  }

  final facts = <String, Object?>{
    'roleOutput': WebDocsTextRoleOutput.read(sample: sample).raw,
    'roleChains': {
      'geometry': geometryChain,
      'paint': paintChain,
      'text': textChain,
    },
    'routeBoundaries': {
      'capture': boundary(route.capture),
      'registry': boundary(route.registry),
      'stage': boundary(route.stage),
      'previewPane': boundary(pane),
    },
    'nodes': serializedNodes,
    'viewport': {
      'innerWidthPx': _finite(web.window.innerWidth, nonnegative: true),
      'innerHeightPx': _finite(web.window.innerHeight, nonnegative: true),
      'devicePixelRatio': _finite(web.window.devicePixelRatio, positive: true),
      'documentClientWidthPx': _finite(
        documentElement.clientWidth,
        nonnegative: true,
      ),
      'documentClientHeightPx': _finite(
        documentElement.clientHeight,
        nonnegative: true,
      ),
      'visualViewport': _visualViewport(),
    },
    'publicFontState': _fontState(),
  };
  for (var i = 0; i < nodes.length; i++) {
    final parent = parents[i];
    final parentIndex = parent == null
        ? null
        : nodes.indexWhere((n) => identical(n, parent));
    if (parentIndex != null && parentIndex < 0) {
      throw StateError('DOCS_CAPTURE_CONTEXT_CHANGED_DURING_READ');
    }
    serializedNodes[i]['parentLocalIndex'] = parentIndex;
  }
  return _ContextSnapshot(
    facts: facts,
    clock: _clock(),
    nodes: nodes,
    parents: parents,
    routeHeld: List.of(route.held),
    routeParameters: jsonEncode(route.parameters),
    routeRaw: jsonEncode(route.raw),
    document: document,
  );
}

Map<String, Object> _finite(
  num value, {
  bool nonnegative = false,
  bool positive = false,
}) {
  if (!value.isFinite ||
      (nonnegative && value < 0) ||
      (positive && value <= 0)) {
    throw StateError('DOCS_CAPTURE_CONTEXT_INVALID_ACTUAL_NUMBER');
  }
  // A lossless finite decimal fact avoids the safe-JSON integer limit; it is
  // not a normalized comparison value or an expected scalar.
  return {'kind': 'finite-number', 'valueDecimal': value.toString()};
}

Map<String, String> _cssFact(String raw) => raw.isEmpty
    ? {
        'kind': 'unavailable',
        'reason': 'CSSOM returned no value for this fixed channel.',
      }
    : {'kind': 'available', 'raw': raw};

Map<String, Object?> _visualViewport() {
  final viewport = web.window.visualViewport;
  if (viewport == null) {
    return {
      'kind': 'unavailable',
      'reason': 'The public visualViewport API is unavailable.',
    };
  }
  return {
    'kind': 'available',
    'widthPx': _finite(viewport.width, nonnegative: true),
    'heightPx': _finite(viewport.height, nonnegative: true),
    'scale': _finite(viewport.scale, positive: true),
    'offsetLeftPx': _finite(viewport.offsetLeft),
    'offsetTopPx': _finite(viewport.offsetTop),
  };
}

Map<String, Object?> _fontState() {
  try {
    return {
      'kind': 'available',
      'fontFaceSetStatus': web.document.fonts.status,
    };
  } on Object {
    return {
      'kind': 'unavailable',
      'reason': 'The public FontFaceSet status API is unavailable.',
    };
  }
}

Map<String, Object?> _clock() {
  try {
    return {
      'kind': 'available',
      'origin': 'window.performance.now',
      'unit': 'milliseconds',
      'value': _finite(web.window.performance.now(), nonnegative: true),
    };
  } on Object {
    return {
      'kind': 'unavailable',
      'reason': 'The public monotonic Performance clock is unavailable.',
    };
  }
}

bool _sameObjects(List<Object?> a, List<Object?> b) =>
    a.length == b.length && a.indexed.every((p) => identical(p.$2, b[p.$1]));

const _kContextChannels = [
  'direction',
  'writing-mode',
  'display',
  'position',
  'box-sizing',
  'width',
  'min-width',
  'max-width',
  'height',
  'min-height',
  'max-height',
  'padding-top',
  'padding-right',
  'padding-bottom',
  'padding-left',
  'border-top-width',
  'border-right-width',
  'border-bottom-width',
  'border-left-width',
  'overflow-x',
  'overflow-y',
  'flex-basis',
  'flex-grow',
  'flex-shrink',
  'align-self',
  'align-items',
  'grid-template-columns',
  'grid-template-rows',
  'grid-auto-flow',
  'transform',
  'translate',
  'rotate',
  'scale',
  'perspective',
  'transform-origin',
  'zoom',
  'font-family',
  'font-weight',
  'font-size',
  'line-height',
  'letter-spacing',
];

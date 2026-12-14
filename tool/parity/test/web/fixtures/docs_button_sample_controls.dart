import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:universal_web/web.dart' as web;

import '../../../src/model/property_field.dart';
import '../../../src/model/property_snapshot.dart';
import '../../../src/web/docs_capture_sample.dart';
import '../../../src/web/docs_capture_surface.dart';
import 'docs_button_surface_controls.dart';

/// A normal scene mounted once. External CSS is used only by negative controls;
/// the healthy sample receives no replacement UI or style adjustments.
class DocsButtonSampleFixture {
  final DocsButtonSurfaceFixture owner = DocsButtonSurfaceFixture();
  WebDocsCaptureSample? _sample;

  Future<Map<String, Object?>> ready() async {
    final ownerEvidence = await owner.ready();
    await web.document.fonts.ready.toDart;
    for (var i = 0; i < 2; i++) {
      final done = Completer<void>();
      web.window.requestAnimationFrame(((JSNumber _) => done.complete()).toJS);
      await done.future;
    }
    final sample = WebDocsCaptureSample.read(owner.currentWitness);
    _requireBaselineFields(sample);
    _requireObservedOwnOpacity(sample, owner.currentWitness);
    sample.requireCurrent();
    _sample = sample;
    return {'owner': ownerEvidence, 'sample': _describe(sample)};
  }

  Map<String, Object?> mutateAndReject(String mutation) {
    final sample = _sample;
    if (sample == null) throw StateError('Ready must precede mutation');
    final surface = owner.currentWitness;
    // A stale baseline is a setup failure, outside the rejection catch.
    sample.requireCurrent();
    return switch (mutation) {
      'ancestor-transform' => _ancestorTransform(sample, surface),
      'external-letter-spacing' => _externalLetterSpacing(sample, surface),
      'outline-solid' ||
      'outline-transparent' ||
      'outline-faint' ||
      'outline-none' => _outlineControl(sample, surface, mutation),
      'own-opacity' ||
      'external-stage-opacity' ||
      'slot-child-opacity' => _opacityControl(sample, surface, mutation),
      _ => throw ArgumentError.value(mutation),
    };
  }
}

Map<String, Object?> _ancestorTransform(
  WebDocsCaptureSample sample,
  WebDocsCaptureSurface surface,
) {
  final body = web.document.body;
  if (body == null || !body.contains(surface.geometry.node)) {
    throw StateError('The actual body ancestor is required');
  }
  final originalStyle = body.getAttribute('style');
  final rootAttributes = _attributes(surface.geometry.node);
  final textAttributes = _attributes(surface.text.node);
  late final Map<String, Object?> result;
  try {
    // Negative-only input on an existing ancestor outside the capture subtree.
    body.setAttribute(
      'style',
      '${originalStyle ?? ''}; transform: translateX(17px);',
    );
    surface.requireCurrent();
    _requireSameAttributes(surface, rootAttributes, textAttributes);
    final reason = _rejectCachedSample(sample);
    final fresh = WebDocsCaptureSample.read(surface);
    _requireRoster(fresh);
    for (final field in [PropertyField.widthPx, PropertyField.heightPx]) {
      if (fresh.values.containsKey(field) ||
          !fresh.unproved.containsKey(field)) {
        throw StateError('Transformed visual geometry became a layout value');
      }
    }
    result = {
      'mutation': 'ancestor-transform',
      'ownerWitnessRemainedCurrent': true,
      'declaredRootAndTextAttributesUnchanged': true,
      'cachedSampleRejected': true,
      'reason': reason,
      'freshSample': _describe(fresh),
    };
  } finally {
    if (originalStyle == null) {
      body.removeAttribute('style');
    } else {
      body.setAttribute('style', originalStyle);
    }
  }
  if (body.getAttribute('style') != originalStyle) {
    throw StateError('Original ancestor style was not restored');
  }
  surface.requireCurrent();
  sample.requireCurrent();
  return {...result, 'externalInputRestored': true};
}

Map<String, Object?> _externalLetterSpacing(
  WebDocsCaptureSample sample,
  WebDocsCaptureSurface surface,
) {
  const changedSpacing = 7.0;
  if (sample.values[PropertyField.letterSpacingPx] == changedSpacing) {
    throw StateError('The negative input must differ from the healthy sample');
  }
  final head = web.document.head;
  if (head == null || surface.geometry.node.contains(head)) {
    throw StateError('An external document stylesheet seat is required');
  }
  final rootAttributes = _attributes(surface.geometry.node);
  final textAttributes = _attributes(surface.text.node);
  final style = web.document.createElement('style')
    ..textContent = 'span { letter-spacing: 7px !important; }';
  late final Map<String, Object?> result;
  try {
    // This broad test-only rule never selects an owner or changes positive CSS.
    head.appendChild(style);
    surface.requireCurrent();
    _requireSameAttributes(surface, rootAttributes, textAttributes);
    final reason = _rejectCachedSample(sample);
    final fresh = WebDocsCaptureSample.read(surface);
    _requireBaselineFields(fresh);
    if (fresh.values[PropertyField.letterSpacingPx] != changedSpacing) {
      throw StateError('The fresh sample did not read the actual CSS change');
    }
    result = {
      'mutation': 'external-letter-spacing',
      'ownerWitnessRemainedCurrent': true,
      'declaredRootAndTextAttributesUnchanged': true,
      'cachedSampleRejected': true,
      'reason': reason,
      'freshSample': _describe(fresh),
    };
  } finally {
    style.remove();
  }
  if (style.isConnected) throw StateError('The negative stylesheet remains');
  surface.requireCurrent();
  sample.requireCurrent();
  return {...result, 'externalInputRestored': true};
}

Map<String, Object?> _outlineControl(
  WebDocsCaptureSample baseline,
  WebDocsCaptureSurface surface,
  String control,
) {
  final head = web.document.head;
  if (head == null ||
      surface.paint.node.localName != 'button' ||
      surface.paint.node.contains(head)) {
    throw StateError(
      'Actual normal Button and outside stylesheet are required',
    );
  }
  // This value-free selector targets the retained original root without
  // changing attributes. Its specificity beats the normal class transition.
  const selector = 'button[class]';
  final selected = web.document.querySelectorAll(selector);
  if (selected.length != 1 ||
      !identical(selected.item(0), surface.paint.node)) {
    throw StateError('The negative outline must target only its own root');
  }
  final rootAttributes = _attributes(surface.geometry.node);
  final textAttributes = _attributes(surface.text.node);
  final before = jsonEncode(baseline.raw);
  final color = switch (control) {
    'outline-transparent' => 'rgba(12,34,56,0)',
    'outline-faint' => 'rgba(12,34,56,0.0004)',
    _ => 'rgb(12,34,56)',
  };
  final styleValue = control == 'outline-none' ? 'none' : 'solid';
  final style = web.document.createElement('style')
    ..textContent =
        '$selector { outline-width:3px !important; '
        'outline-style:$styleValue !important; '
        'outline-color:$color !important; '
        'outline-offset:1px !important; transition:none !important; }';
  late final Map<String, Object?> result;
  try {
    // Negative-only CSS on the actual retained root; healthy CSS is untouched.
    head.appendChild(style);
    final transition = web.window
        .getComputedStyle(surface.paint.node)
        .getPropertyValue('transition-property')
        .trim();
    if (transition != 'none') {
      throw StateError('The negative outline transition was not disabled');
    }
    surface.requireCurrent();
    _requireSameAttributes(surface, rootAttributes, textAttributes);
    final reason = _rejectCachedSample(baseline);
    final fresh = WebDocsCaptureSample.read(surface);
    _requireBaselineFields(fresh);
    final paint = fresh.raw['paint']! as Map<String, Object?>;
    final actual = web.window.getComputedStyle(surface.paint.node);
    for (final field in [
      'outline-width',
      'outline-style',
      'outline-color',
      'outline-offset',
    ]) {
      if (paint[field] != actual.getPropertyValue(field).trim()) {
        throw StateError('The outline sample did not retain its actual input');
      }
    }
    fresh.requireCurrent();
    result = {
      'mutation': control,
      'cachedSampleRejected': true,
      'reason': reason,
      'declaredRootAndTextAttributesUnchanged': true,
      'freshSample': _describe(fresh),
    };
  } finally {
    try {
      // Remove the negative outline while suppressing a return transition.
      style.textContent = '$selector { transition:none !important; }';
      final restored = web.window.getComputedStyle(surface.paint.node);
      final originalPaint = baseline.raw['paint']! as Map<String, Object?>;
      for (final field in [
        'outline-width',
        'outline-style',
        'outline-color',
        'outline-offset',
      ]) {
        if (restored.getPropertyValue(field).trim() != originalPaint[field]) {
          throw StateError('The original outline CSS was not restored');
        }
      }
    } finally {
      style.remove();
    }
  }
  if (style.isConnected) throw StateError('The outline stylesheet remains');
  surface.requireCurrent();
  _requireSameAttributes(surface, rootAttributes, textAttributes);
  baseline.requireCurrent();
  if (jsonEncode(baseline.raw) != before) {
    throw StateError('The exact original outline read was not restored');
  }
  return {...result, 'externalInputRestored': true};
}

Map<String, Object?> _opacityControl(
  WebDocsCaptureSample baseline,
  WebDocsCaptureSurface surface,
  String control,
) {
  if (baseline.values[PropertyField.opacity] == 0.375) {
    throw StateError('The own opacity input must differ from the baseline');
  }
  final head = web.document.head;
  final root = surface.paint.node;
  final child = surface.text.node;
  final stage = surface.input.read(surface.captureElement).stage.node;
  if (head == null ||
      root.localName != 'button' ||
      child.localName != 'span' ||
      !root.contains(child) ||
      stage.localName != 'div' ||
      identical(stage, root) ||
      !stage.contains(root) ||
      root.contains(head)) {
    throw StateError('Actual normal Button, slot child and stage are required');
  }
  final rootAttributes = _attributes(root);
  final textAttributes = _attributes(child);
  final baselineRaw = jsonEncode(baseline.raw);
  const ownRule =
      'button { opacity: 0.375 !important; transition: none !important; }';
  final style = web.document.createElement('style')..textContent = ownRule;
  late final Map<String, Object?> result;
  try {
    // Negative-only CSS changes actual computed input, never owner attributes.
    head.appendChild(style);
    surface.requireCurrent();
    _requireSameAttributes(surface, rootAttributes, textAttributes);
    final ownRaw = web.window
        .getComputedStyle(root)
        .getPropertyValue('opacity')
        .trim();
    if (ownRaw != '0.375') {
      throw StateError('The real own opacity input was not applied exactly');
    }
    final reason = _rejectCachedSample(baseline);
    final fractional = WebDocsCaptureSample.read(surface);
    _requireBaselineFields(fractional);
    _requireObservedOwnOpacity(fractional, surface);
    if (fractional.values[PropertyField.opacity] != 0.375) {
      throw StateError('The sample did not observe actual fractional opacity');
    }
    final cachedRaw = jsonEncode(fractional.raw);
    web.Element? outside;
    switch (control) {
      case 'own-opacity':
        break;
      case 'external-stage-opacity':
        // An existing normal stage is outside the actual Button paint root.
        style.textContent =
            '$ownRule '
            'div { opacity: 0.25 !important; transition: none !important; }';
        outside = stage;
      case 'slot-child-opacity':
        style.textContent =
            '$ownRule button span { opacity: 0.25 !important; '
            'transition: none !important; }';
        outside = child;
      default:
        throw ArgumentError.value(control);
    }
    final outsideRaw = outside == null
        ? null
        : web.window
              .getComputedStyle(outside)
              .getPropertyValue('opacity')
              .trim();
    if (outside != null && outsideRaw != '0.25') {
      throw StateError(
        'The real outside-own-root opacity input was not applied',
      );
    }
    surface.requireCurrent();
    _requireSameAttributes(surface, rootAttributes, textAttributes);
    fractional.requireCurrent();
    _requireObservedOwnOpacity(fractional, surface);
    if (jsonEncode(fractional.raw) != cachedRaw ||
        fractional.values[PropertyField.opacity] != 0.375) {
      throw StateError('Outside opacity was folded into the retained own read');
    }
    result = {
      'mutation': control,
      'ownerWitnessRemainedCurrent': true,
      'declaredRootAndTextAttributesUnchanged': true,
      'cachedSampleRejected': true,
      'reason': reason,
      'ownComputedOpacityRaw': ownRaw,
      'outsideComputedOpacityRaw': outsideRaw,
      'outsideOwnRootOpacityExcluded': outside != null,
      'cachedRawExactlyRetained': true,
      'freshSample': _describe(fractional),
    };
  } finally {
    try {
      // Restore the original opacity while the negative transition override is
      // still active; removing it afterwards cannot start a return transition.
      style.textContent =
          'button, div, button span { transition: none !important; }';
      for (final node in [root, stage, child]) {
        web.window.getComputedStyle(node).getPropertyValue('opacity');
      }
    } finally {
      style.remove();
    }
  }
  if (style.isConnected) throw StateError('The opacity stylesheet remains');
  surface.requireCurrent();
  _requireSameAttributes(surface, rootAttributes, textAttributes);
  baseline.requireCurrent();
  if (jsonEncode(baseline.raw) != baselineRaw) {
    throw StateError('The original cached read was not restored exactly');
  }
  return {...result, 'externalInputRestored': true};
}

void _requireObservedOwnOpacity(
  WebDocsCaptureSample sample,
  WebDocsCaptureSurface surface,
) {
  final actual = web.window
      .getComputedStyle(surface.paint.node)
      .getPropertyValue('opacity')
      .trim();
  final parsed = double.tryParse(actual);
  final paint = sample.raw['paint']! as Map<String, Object?>;
  if (actual.isEmpty ||
      parsed == null ||
      !parsed.isFinite ||
      parsed < 0 ||
      parsed > 1 ||
      paint['opacity'] != actual ||
      sample.values[PropertyField.opacity] != roundAlpha(parsed) ||
      sample.unproved.containsKey(PropertyField.opacity)) {
    throw StateError(
      'The sample must retain its exact actual own opacity read',
    );
  }
  final cachedRaw = jsonEncode(sample.raw);
  sample.requireCurrent();
  if (jsonEncode(sample.raw) != cachedRaw) {
    throw StateError('The cached raw read changed during currentness checks');
  }
}

String _rejectCachedSample(WebDocsCaptureSample sample) {
  try {
    sample.requireCurrent();
  } on Object catch (error) {
    if (error is! StateError ||
        error.message != 'DOCS_CAPTURE_SAMPLE_CHANGED') {
      rethrow;
    }
    return error.message;
  }
  throw StateError('The cached sample accepted changed actual channels');
}

Map<String, String> _attributes(web.Element node) => {
  for (var i = 0; i < node.attributes.length; i++)
    node.attributes.item(i)!.name: node.attributes.item(i)!.value,
};

void _requireSameAttributes(
  WebDocsCaptureSurface surface,
  Map<String, String> root,
  Map<String, String> text,
) {
  bool same(Map<String, String> a, Map<String, String> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
  if (!same(root, _attributes(surface.geometry.node)) ||
      !same(text, _attributes(surface.text.node))) {
    throw StateError('The negative altered a declared owner attribute');
  }
}

void _requireRoster(WebDocsCaptureSample sample) {
  final fields = {...sample.values.keys, ...sample.unproved.keys};
  if (fields.length != PropertyField.values.length ||
      !fields.containsAll(PropertyField.values) ||
      sample.values.keys.any(sample.unproved.containsKey)) {
    throw StateError('The sample must retain every field exactly once');
  }
}

void _requireBaselineFields(WebDocsCaptureSample sample) {
  _requireRoster(sample);
  if (sample.values.length != PropertyField.values.length ||
      sample.unproved.isNotEmpty) {
    throw StateError('The normal sample must retain all17 actual fields');
  }
}

Map<String, Object?> _describe(WebDocsCaptureSample sample) => {
  'fieldCount': PropertyField.values.length,
  'valueCount': sample.values.length,
  'unprovedCount': sample.unproved.length,
  'fields': [
    for (final field in PropertyField.values)
      if (sample.values.containsKey(field))
        {
          'field': field.name,
          'status': 'observed',
          'value': _valueJson(sample.values[field]!),
        }
      else
        {
          'field': field.name,
          'status': 'unproved',
          'reason': sample.unproved[field]!,
        },
  ],
  'raw': sample.raw,
  'sourceAuthenticatedEligible': false,
  'crossPlatformPairEligibilityProved': false,
  'wholePaintExtentProved': false,
  'productionCoordinatorIntegrated': false,
};

Object _valueJson(Object value) => switch (value) {
  final NormalizedColor c => c.toJson(),
  final FourSidePx p => p.toJson(),
  final List<BoxShadowLayer> s => s.map((layer) => layer.toJson()).toList(),
  _ => value,
};

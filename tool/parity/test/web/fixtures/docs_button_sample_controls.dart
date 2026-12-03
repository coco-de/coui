import 'dart:async';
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
  const expectedUnproved = {
    PropertyField.outlineWidthPx,
    PropertyField.outlineOffsetPx,
    PropertyField.opacity,
  };
  if (sample.values.length != 14 ||
      sample.unproved.length != expectedUnproved.length ||
      !sample.unproved.keys.toSet().containsAll(expectedUnproved)) {
    throw StateError('The normal sample must record14 values and3 unproved');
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

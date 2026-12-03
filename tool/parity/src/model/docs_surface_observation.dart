import 'property_field.dart';
import 'property_snapshot.dart';

/// Source identity shared by a declared quantity, not by platform render IDs.
final class DocsSurfaceIdentity {
  DocsSurfaceIdentity({
    required String quantityId,
    required int recipeVersion,
    required String sceneValueSha256,
    required String descriptorSha256,
    required String sourceHead,
    required String sourceTree,
    required String? sharedCaseId,
    required String? sharedCaseSha256,
  }) : _json = Map.unmodifiable({
         'quantityId': _name(quantityId),
         'recipeVersion': _positiveInt(recipeVersion),
         'sceneValueSha256': _hash(sceneValueSha256, 64),
         'descriptorSha256': _hash(descriptorSha256, 64),
         'sourceHead': _hash(sourceHead, 40),
         'sourceTree': _hash(sourceTree, 40),
         'sharedCaseId': sharedCaseId == null ? null : _name(sharedCaseId),
         'sharedCaseSha256': sharedCaseSha256 == null
             ? null
             : _hash(sharedCaseSha256, 64),
       }) {
    if ((sharedCaseId == null) != (sharedCaseSha256 == null)) {
      throw const FormatException('Incomplete shared case identity.');
    }
  }

  factory DocsSurfaceIdentity.fromJson(Object? value) {
    final v = _object(value);
    _keys(v, const {
      'quantityId',
      'recipeVersion',
      'sceneValueSha256',
      'descriptorSha256',
      'sourceHead',
      'sourceTree',
      'sharedCaseId',
      'sharedCaseSha256',
    });
    return DocsSurfaceIdentity(
      quantityId: _name(v['quantityId']),
      recipeVersion: _positiveInt(v['recipeVersion']),
      sceneValueSha256: _hash(v['sceneValueSha256'], 64),
      descriptorSha256: _hash(v['descriptorSha256'], 64),
      sourceHead: _hash(v['sourceHead'], 40),
      sourceTree: _hash(v['sourceTree'], 40),
      sharedCaseId: v['sharedCaseId'] == null ? null : _name(v['sharedCaseId']),
      sharedCaseSha256: v['sharedCaseSha256'] == null
          ? null
          : _hash(v['sharedCaseSha256'], 64),
    );
  }

  final Map<String, Object?> _json;
  bool get hasSharedCase => _json['sharedCaseId'] != null;
  Map<String, Object?> toJson() => Map.of(_json);
}

/// Declared semantic checkpoint and inputs; never inferred from output sizes.
final class DocsSurfaceContext {
  DocsSurfaceContext({
    required String themeMode,
    required String style,
    required String interactionCase,
    required String semanticCheckpoint,
    required String settlingPolicy,
    required String constraintPolicyId,
    required Map<String, Object?> constraintParameters,
  }) : _json = Map.unmodifiable({
         'themeMode': _name(themeMode),
         'style': _name(style),
         'interactionCase': _name(interactionCase),
         'semanticCheckpoint': _name(semanticCheckpoint),
         'settlingPolicy': _name(settlingPolicy),
         'constraintPolicyId': _name(constraintPolicyId),
         'constraintParameters': _freezeJson(constraintParameters),
       });

  factory DocsSurfaceContext.fromJson(Object? value) {
    final v = _object(value);
    _keys(v, const {
      'themeMode',
      'style',
      'interactionCase',
      'semanticCheckpoint',
      'settlingPolicy',
      'constraintPolicyId',
      'constraintParameters',
    });
    return DocsSurfaceContext(
      themeMode: _name(v['themeMode']),
      style: _name(v['style']),
      interactionCase: _name(v['interactionCase']),
      semanticCheckpoint: _name(v['semanticCheckpoint']),
      settlingPolicy: _name(v['settlingPolicy']),
      constraintPolicyId: _name(v['constraintPolicyId']),
      constraintParameters: _object(v['constraintParameters']),
    );
  }

  final Map<String, Object?> _json;
  Map<String, Object?> toJson() => Map.of(_json);
}

/// Platform-local references. Their presence is not authentication.
final class DocsSurfaceLocalEvidence {
  DocsSurfaceLocalEvidence({
    required this.captureId,
    required this.frameId,
    required this.sourceProofId,
  }) {
    _name(captureId);
    switch (frameId) {
      case null:
        break;
      case final String id:
        _name(id);
      case final int id when id >= 0:
        break;
      default:
        throw const FormatException('Invalid local frame ID.');
    }
    if (sourceProofId != null) {
      _name(sourceProofId);
    }
  }

  factory DocsSurfaceLocalEvidence.fromJson(Object? value) {
    final v = _object(value);
    _keys(v, const {'captureId', 'frameId', 'sourceProofId'});
    return DocsSurfaceLocalEvidence(
      captureId: _name(v['captureId']),
      frameId: v['frameId'],
      sourceProofId: v['sourceProofId'] == null
          ? null
          : _name(v['sourceProofId']),
    );
  }

  final String captureId;
  final Object? frameId;
  final String? sourceProofId;
  bool get hasReferences => frameId != null && sourceProofId != null;
  Map<String, Object?> toJson() => {
    'captureId': captureId,
    'frameId': frameId,
    'sourceProofId': sourceProofId,
  };
}

/// Every requested field has one explicit state, including unsupported fields.
sealed class DocsFieldObservation {
  const DocsFieldObservation(this.field);

  factory DocsFieldObservation.fromJson(Object? value) {
    final v = _object(value);
    final field = _field(v['field']);
    switch (v['status']) {
      case 'observed':
        _keys(v, const {'field', 'status', 'value', 'proofId', 'dependencies'});
        return DocsObservedField(
          field,
          value: v['value'],
          proofId: _name(v['proofId']),
          dependencies: _dependencies(v['dependencies'], field),
        );
      case 'verifiedAbsent':
        _keys(v, const {'field', 'status', 'proofId', 'dependencies'});
        return DocsAbsentField(
          field,
          proofId: _name(v['proofId']),
          dependencies: _dependencies(v['dependencies'], field),
        );
      case 'unproved':
        _keys(v, const {'field', 'status', 'reason'});
        return DocsUnprovedField(field, _name(v['reason']));
      default:
        throw const FormatException('Unknown field observation status.');
    }
  }

  final PropertyField field;
  String? get proofId;
  Set<PropertyField> get dependencies;
  Map<String, Object?> toJson();
}

/// A non-null actual value. The reference must still be authenticated.
final class DocsObservedField extends DocsFieldObservation {
  DocsObservedField(
    super.field, {
    required Object? value,
    required String proofId,
    required Set<PropertyField> dependencies,
  }) : value = _value(field, value),
       proofId = _name(proofId),
       dependencies = _checkedDependencies(dependencies, field);

  final Object value;
  @override
  final String proofId;
  @override
  final Set<PropertyField> dependencies;
  @override
  Map<String, Object?> toJson() => {
    'field': field.name,
    'status': 'observed',
    'value': _valueJson(value),
    'proofId': proofId,
    'dependencies': _dependencyJson(dependencies),
  };
}

/// A claimed actual absence; no null/default/boolean establishes this proof.
final class DocsAbsentField extends DocsFieldObservation {
  DocsAbsentField(
    super.field, {
    required String proofId,
    required Set<PropertyField> dependencies,
  }) : proofId = _name(proofId),
       dependencies = _checkedDependencies(dependencies, field);

  @override
  final String proofId;
  @override
  final Set<PropertyField> dependencies;
  @override
  Map<String, Object?> toJson() => {
    'field': field.name,
    'status': 'verifiedAbsent',
    'proofId': proofId,
    'dependencies': _dependencyJson(dependencies),
  };
}

final class DocsUnprovedField extends DocsFieldObservation {
  DocsUnprovedField(super.field, String reason) : reason = _name(reason);
  final String reason;
  @override
  String? get proofId => null;
  @override
  Set<PropertyField> get dependencies => const {};
  @override
  Map<String, Object?> toJson() => {
    'field': field.name,
    'status': 'unproved',
    'reason': reason,
  };
}

/// Strict additive sidecar data. It never reads legacy root scalar snapshots.
final class DocsSurfaceObservation {
  DocsSurfaceObservation({
    required this.key,
    required this.platform,
    required this.identity,
    required this.context,
    required this.localEvidence,
    required Iterable<DocsFieldObservation> fields,
  }) : fields = List.unmodifiable(fields) {
    _name(key);
    if (platform != 'flutter' && platform != 'web') {
      throw const FormatException('Unknown observation platform.');
    }
    if (this.fields.length != PropertyField.values.length ||
        this.fields.indexed.any(
          (p) => p.$2.field != PropertyField.values[p.$1],
        )) {
      throw const FormatException('Expected all17 fields once in enum order.');
    }
  }

  factory DocsSurfaceObservation.fromJson(Object? value) {
    final v = _object(value);
    _keys(v, const {
      'schemaVersion',
      'key',
      'platform',
      'identity',
      'context',
      'localEvidence',
      'fields',
    });
    if (v['schemaVersion'] is! int ||
        v['schemaVersion'] != 1 ||
        v['fields'] is! List) {
      throw const FormatException('Invalid observation version/fields.');
    }
    return DocsSurfaceObservation(
      key: _name(v['key']),
      platform: _name(v['platform']),
      identity: DocsSurfaceIdentity.fromJson(v['identity']),
      context: DocsSurfaceContext.fromJson(v['context']),
      localEvidence: DocsSurfaceLocalEvidence.fromJson(v['localEvidence']),
      fields: (v['fields']! as List).map(DocsFieldObservation.fromJson),
    );
  }

  final String key;
  final String platform;
  final DocsSurfaceIdentity identity;
  final DocsSurfaceContext context;
  final DocsSurfaceLocalEvidence localEvidence;
  final List<DocsFieldObservation> fields;
  DocsFieldObservation operator [](PropertyField field) => fields[field.index];
  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'key': key,
    'platform': platform,
    'identity': identity.toJson(),
    'context': context.toJson(),
    'localEvidence': localEvidence.toJson(),
    'fields': fields.map((f) => f.toJson()).toList(),
  };
}

/// Stable equality for semantic declarations, not platform-local evidence.
bool docsSurfaceDeclarationsEqual(Object? a, Object? b) =>
    _sameJson(_freezeJson(a), _freezeJson(b));

bool _sameJson(Object? a, Object? b) {
  if (a is Map<String, Object?> && b is Map<String, Object?>) {
    return a.length == b.length &&
        a.keys.every((k) => b.containsKey(k) && _sameJson(a[k], b[k]));
  }
  if (a is List<Object?> && b is List<Object?>) {
    return a.length == b.length &&
        a.indexed.every((p) => _sameJson(p.$2, b[p.$1]));
  }
  // JSON numbers have no int/double distinction; this is exact, not tolerance.
  return a == b;
}

Map<String, Object?> _object(Object? value) {
  if (value is! Map || value.keys.any((k) => k is! String)) {
    throw const FormatException('Expected a JSON object.');
  }
  return Map<String, Object?>.from(value);
}

void _keys(Map<String, Object?> value, Set<String> expected) {
  if (value.length != expected.length || !expected.containsAll(value.keys)) {
    throw const FormatException('Unexpected or missing object keys.');
  }
}

String _name(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Expected a nonempty string.');
  }
  return value;
}

int _positiveInt(Object? value) {
  if (value is! int || value <= 0) {
    throw const FormatException('Expected a positive integer.');
  }
  return value;
}

String _hash(Object? value, int length) {
  final text = _name(value);
  if (!RegExp('^[0-9a-f]{$length}\$').hasMatch(text)) {
    throw const FormatException('Invalid source digest.');
  }
  return text;
}

PropertyField _field(Object? name) {
  for (final f in PropertyField.values) {
    if (f.name == name) {
      return f;
    }
  }
  throw const FormatException('Unknown property field.');
}

Set<PropertyField> _dependencies(Object? value, PropertyField field) {
  if (value is! List) {
    throw const FormatException('Expected dependencies.');
  }
  final fields = value.map(_field).toList();
  if (fields.toSet().length != fields.length) {
    throw const FormatException('Duplicate dependency.');
  }
  return _checkedDependencies(fields.toSet(), field);
}

Set<PropertyField> _checkedDependencies(
  Set<PropertyField> value,
  PropertyField field,
) {
  if (value.contains(field)) {
    throw const FormatException('Self dependency.');
  }
  return Set.unmodifiable(value);
}

List<String> _dependencyJson(Set<PropertyField> fields) => [
  for (final f in PropertyField.values)
    if (fields.contains(f)) f.name,
];

Object? _freezeJson(Object? v) {
  if (v == null || v is String || v is bool) {
    return v;
  }
  if (v is num && v.isFinite) {
    return v;
  }
  if (v is List) {
    return List<Object?>.unmodifiable(v.map(_freezeJson));
  }
  if (v is Map) {
    final m = _object(v);
    return Map<String, Object?>.unmodifiable({
      for (final k in m.keys.toList()..sort()) k: _freezeJson(m[k]),
    });
  }
  throw const FormatException('Expected finite JSON data.');
}

double _number(Object? value) {
  if (value is! num || !value.isFinite) {
    throw const FormatException('Expected finite observed number.');
  }
  return value.toDouble();
}

NormalizedColor _color(Object? raw) {
  final v = raw is NormalizedColor ? raw.toJson() : _object(raw);
  _keys(v, const {'r', 'g', 'b', 'a'});
  for (final c in ['r', 'g', 'b']) {
    final n = v[c];
    if (n is! int || n < 0 || n > 255) {
      throw const FormatException('Invalid color channel.');
    }
  }
  final alpha = _number(v['a']);
  if (alpha < 0 || alpha > 1) {
    throw const FormatException('Invalid alpha.');
  }
  return NormalizedColor.fromJson(v);
}

Object _value(PropertyField field, Object? raw) {
  switch (field) {
    case PropertyField.fontFamily:
      return _name(raw);
    case PropertyField.fontWeight:
      if (raw is! int || raw < 1 || raw > 1000) {
        throw const FormatException('Expected font weight integer 1..1000.');
      }
      return raw;
    case PropertyField.color:
    case PropertyField.backgroundColor:
    case PropertyField.borderColor:
      return _color(raw);
    case PropertyField.paddingPx:
    case PropertyField.borderRadiusPx:
      final v = raw is FourSidePx ? raw.toJson() : raw;
      if (v is! List || v.length != 4) {
        throw const FormatException('Expected four-sided observed value.');
      }
      final sides = v.map(_number).toList();
      if (sides.any((n) => n < 0)) {
        throw const FormatException('Negative radius/padding.');
      }
      return FourSidePx.fromJson(sides);
    case PropertyField.boxShadow:
      if (raw is! List) {
        throw const FormatException('Expected shadow list.');
      }
      return List<BoxShadowLayer>.unmodifiable(
        raw.map((layer) {
          final v = layer is BoxShadowLayer ? layer.toJson() : _object(layer);
          final allowed = {
            'offsetX',
            'offsetY',
            'blur',
            'spread',
            'color',
            if (v.containsKey('inset')) 'inset',
            if (v.containsKey('blurStyle')) 'blurStyle',
          };
          _keys(v, allowed);
          if (v.containsKey('inset') && v['inset'] is! bool) {
            throw const FormatException('Invalid shadow placement.');
          }
          if (v.containsKey('blurStyle') &&
              !const {
                'normal',
                'solid',
                'outer',
                'inner',
              }.contains(v['blurStyle'])) {
            throw const FormatException('Unknown shadow blur style.');
          }
          final blur = _number(v['blur']);
          if (blur < 0) {
            throw const FormatException('Negative shadow blur.');
          }
          return BoxShadowLayer(
            offsetX: _number(v['offsetX']),
            offsetY: _number(v['offsetY']),
            blur: blur,
            spread: _number(v['spread']),
            color: _color(v['color']),
            inset: v['inset'] as bool? ?? false,
            blurStyle: v['blurStyle'] as String? ?? 'normal',
          );
        }),
      );
    case PropertyField.fontSizePx:
    case PropertyField.lineHeightPx:
    case PropertyField.borderWidthPx:
    case PropertyField.outlineWidthPx:
    case PropertyField.widthPx:
    case PropertyField.heightPx:
      final number = _number(raw);
      if (number < 0) {
        throw const FormatException('Negative physical length.');
      }
      return number;
    case PropertyField.opacity:
      final number = _number(raw);
      if (number < 0 || number > 1) {
        throw const FormatException('Invalid observed opacity.');
      }
      return number;
    case PropertyField.letterSpacingPx:
    case PropertyField.outlineOffsetPx:
      return _number(raw);
  }
}

/// Validates one actual parsed value without creating or authenticating proof.
/// Accepts existing typed values or their supported wire shapes; never rounds.
Object validateDocsSurfaceFieldValue(PropertyField field, Object? value) =>
    _value(field, value);

Object _valueJson(Object value) => switch (value) {
  final NormalizedColor c => c.toJson(),
  final FourSidePx p => p.toJson(),
  final List<BoxShadowLayer> s => s.map((l) => l.toJson()).toList(),
  _ => value,
};

import 'property_field.dart';

/// Historical data from a retained live Root query, never an authenticator.
/// Decoding this value cannot recreate the session or its accepted objects.
final class DocsSourceOriginProjection {
  DocsSourceOriginProjection({
    required this.runId,
    required this.originalKey,
    required this.slot,
    required this.requestSha256,
    required this.sourceSha256,
    required Iterable<DocsSourceOriginFieldResult> fields,
  }) : fields = List.unmodifiable(fields) {
    _text(runId);
    _text(originalKey);
    _hash(requestSha256);
    _hash(sourceSha256);
    if (slot < 0 ||
        slot > 9007199254740991 ||
        this.fields.length != PropertyField.values.length ||
        this.fields.indexed.any(
          (entry) => entry.$2.field != PropertyField.values[entry.$1],
        )) {
      throw const FormatException(
        'Original slot and all17 ordered fields required.',
      );
    }
  }

  factory DocsSourceOriginProjection.fromJson(Object? value) {
    final data = _object(value);
    _keys(data, _kProjectionKeys);
    if (data['schemaVersion'] is! int ||
        data['schemaVersion'] != 1 ||
        data['namespace'] != namespace ||
        data['kind'] != kind ||
        data['scope'] != scope ||
        data['platform'] != 'web' ||
        data['slot'] is! int ||
        data['fields'] is! List ||
        _kUnproved.keys.any((key) => data[key] != false)) {
      throw const FormatException(
        'Closed origin-only historical projection required.',
      );
    }
    return DocsSourceOriginProjection(
      runId: _text(data['runId']),
      originalKey: _text(data['originalKey']),
      slot: data['slot']! as int,
      requestSha256: _hash(data['requestSha256']),
      sourceSha256: _hash(data['sourceSha256']),
      fields: (data['fields']! as List).map(
        DocsSourceOriginFieldResult.fromJson,
      ),
    );
  }

  static const namespace = 'docs-source-origin-proof-v1';
  static const kind = 'historical-docs-source-origin-projection';
  static const scope = 'accepted-source-origin-only';
  final String runId;
  final String originalKey;
  final int slot;
  final String requestSha256;
  final String sourceSha256;
  final List<DocsSourceOriginFieldResult> fields;

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': kind,
    'namespace': namespace,
    'runId': runId,
    'originalKey': originalKey,
    'slot': slot,
    'platform': 'web',
    'scope': scope,
    'requestSha256': requestSha256,
    'sourceSha256': sourceSha256,
    'fields': fields.map((field) => field.toJson()).toList(),
    ..._kUnproved,
  };
}

/// A disposition of the original field and its predeclared dependencies.
/// A null reason is a historical origin claim, not portable proof authority.
final class DocsSourceOriginFieldResult {
  DocsSourceOriginFieldResult({
    required this.field,
    required this.sourceStatus,
    required Set<PropertyField> dependencies,
    required this.rejectionReason,
  }) : dependencies = Set.unmodifiable(dependencies) {
    if (!const {
          'observed',
          'verifiedAbsent',
          'unproved',
        }.contains(sourceStatus) ||
        (sourceStatus != 'observed' && rejectionReason == null) ||
        this.dependencies.contains(field)) {
      throw const FormatException(
        'Origin disposition cannot prove absent or unproved data.',
      );
    }
    if (rejectionReason != null) _text(rejectionReason);
  }

  factory DocsSourceOriginFieldResult.fromJson(Object? value) {
    final data = _object(value);
    _keys(data, const {
      'field',
      'sourceStatus',
      'dependencies',
      'rejectionReason',
    });
    final dependencies = data['dependencies'];
    if (dependencies is! List ||
        (data['rejectionReason'] != null &&
            data['rejectionReason'] is! String)) {
      throw const FormatException('Original field dependency list required.');
    }
    final parsed = dependencies.map(_field).toList();
    if (parsed.toSet().length != parsed.length ||
        parsed.indexed.any(
          (entry) =>
              entry.$1 > 0 && parsed[entry.$1 - 1].index >= entry.$2.index,
        )) {
      throw const FormatException(
        'Dependencies must retain unique enum order.',
      );
    }
    return DocsSourceOriginFieldResult(
      field: _field(data['field']),
      sourceStatus: _text(data['sourceStatus']),
      dependencies: parsed.toSet(),
      rejectionReason: data['rejectionReason'] as String?,
    );
  }

  final PropertyField field;
  final String sourceStatus;
  final Set<PropertyField> dependencies;
  final String? rejectionReason;

  Map<String, Object?> toJson() => {
    'field': field.name,
    'sourceStatus': sourceStatus,
    'dependencies': [
      for (final dependency in PropertyField.values)
        if (dependencies.contains(dependency)) dependency.name,
    ],
    'rejectionReason': rejectionReason,
  };
}

const _kUnproved = <String, Object?>{
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
};
const _kProjectionKeys = {
  'schemaVersion',
  'kind',
  'namespace',
  'runId',
  'originalKey',
  'slot',
  'platform',
  'scope',
  'requestSha256',
  'sourceSha256',
  'fields',
  'sourceAuthenticated',
  'sharedCaseAuthenticated',
  'sharedFrameProved',
  'constraintCorrespondenceProved',
  'textScaleEquivalenceProved',
  'cropCorrespondenceProved',
  'wholePaintExtentProved',
  'pairEligible',
};

Map<String, Object?> _object(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('Origin projection object required.');
  }
  return value.cast<String, Object?>();
}

void _keys(Map<String, Object?> value, Set<String> keys) {
  if (value.length != keys.length || !keys.every(value.containsKey)) {
    throw const FormatException('Closed origin projection fields required.');
  }
}

String _text(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Nonempty origin projection text required.');
  }
  return value;
}

String _hash(Object? value) {
  final text = _text(value);
  if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(text)) {
    throw const FormatException('Origin audit SHA-256 required.');
  }
  return text;
}

PropertyField _field(Object? value) {
  for (final field in PropertyField.values) {
    if (value == field.name) return field;
  }
  throw const FormatException('Original property field required.');
}

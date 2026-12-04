import 'docs_surface_capture_request.dart';
import 'property_field.dart';

/// Diagnostic progress, independent of canonical artifact-write outcomes.
enum DocsContextAuditStatus { sampled, unsupported, notCompleted, unattempted }

/// A Native constraint bound. Decimal text preserves large finite doubles.
final class DocsContextBound {
  DocsContextBound.finite(double value)
    : valueDecimal = value == 0 ? '0.0' : value.toString() {
    if (!value.isFinite || value < 0) {
      throw const FormatException('Expected a finite nonnegative bound.');
    }
  }

  const DocsContextBound.unbounded() : valueDecimal = null;

  factory DocsContextBound.fromJson(Object? value) {
    final v = _object(value);
    if (v['kind'] == 'unbounded') {
      _closed(v, const {'kind'});
      return const DocsContextBound.unbounded();
    }
    _closed(v, const {'kind', 'valueDecimal'});
    if (v['kind'] != 'finite') {
      throw const FormatException('Unknown bound kind.');
    }
    final decimal = _text(v['valueDecimal']);
    final result = DocsContextBound.finite(double.parse(decimal));
    if (result.valueDecimal != decimal) {
      throw const FormatException('Expected a round-trip decimal bound.');
    }
    return result;
  }

  final String? valueDecimal;
  Map<String, Object?> toJson() => valueDecimal == null
      ? {'kind': 'unbounded'}
      : {'kind': 'finite', 'valueDecimal': valueDecimal};
}

/// Engine-origin diagnostic facts. Their presence never authenticates a read.
final class DocsSurfaceContextFacts {
  DocsSurfaceContextFacts({
    required String platform,
    required String origin,
    required Map<String, Object?> facts,
    required Map<String, Object?> checkpoint,
    required List<String> limitations,
  }) : _json = _freezeMap({
         'platform': _platform(platform),
         'origin': _text(origin),
         'facts': facts,
         'checkpoint': checkpoint,
         'limitations': _strings(limitations),
       });

  factory DocsSurfaceContextFacts.fromJson(Object? value) {
    final v = _object(value);
    _closed(v, const {
      'platform',
      'origin',
      'facts',
      'checkpoint',
      'limitations',
    });
    return DocsSurfaceContextFacts(
      platform: _platform(v['platform']),
      origin: _text(v['origin']),
      facts: _object(v['facts']),
      checkpoint: _object(v['checkpoint']),
      limitations: _strings(v['limitations']),
    );
  }

  final Map<String, Object?> _json;
  String get platform => _json['platform']! as String;
  Map<String, Object?> toJson() => _copyMap(_json);
}

/// One additive context audit, bound to original intent and optional v1 data.
/// All proof/eligibility flags are false; no authenticator is implemented here.
final class DocsSurfaceContextAuditRow {
  factory DocsSurfaceContextAuditRow({
    required DocsSurfaceCaptureRequest request,
    required DocsSurfaceCaptureRecord? sourceRecord,
    required String platform,
    required DocsContextAuditStatus status,
    required DocsSurfaceContextFacts? context,
    required String? reason,
    Map<PropertyField, List<String>> additionalBlockers = const {},
  }) {
    _platform(platform);
    final record = sourceRecord == null
        ? null
        : DocsSurfaceCaptureRecord.fromJson(
            sourceRecord.toJson(),
            request: request,
          );
    final event = record?.readEvent;
    if (record != null && record.observation.platform != platform) {
      throw const FormatException('Foreign source-record platform.');
    }
    if ((status == DocsContextAuditStatus.sampled) != (event != null) ||
        (context != null && status != DocsContextAuditStatus.sampled) ||
        (context != null && context.platform != platform)) {
      throw const FormatException('Context/read progress is inconsistent.');
    }
    if (context == null || status != DocsContextAuditStatus.sampled) {
      _text(reason);
    } else if (reason != null) {
      _text(reason);
    }
    final recordSha = record == null
        ? null
        : docsSurfaceJsonSha256(record.toJson());
    final fields = record?.observation.toJson()['fields'] as List?;
    return DocsSurfaceContextAuditRow._(
      _freezeMap({
        'schemaVersion': 1,
        'kind': 'docs-surface-context-audit',
        'key': request.key,
        'platform': platform,
        'requestValueSha256': request.sha256,
        'sourceIdentity': request.identity.toJson(),
        'sourceRecordValueSha256': recordSha,
        'readEventValueSha256': event == null
            ? null
            : docsSurfaceJsonSha256(event),
        'sourceReadStatus': status.name,
        'contextAvailability': context == null ? 'unavailable' : 'available',
        'context': context?.toJson(),
        'reason': reason,
        'sourceAuthenticated': false,
        'pairEligible': false,
        'fields': [
          for (final field in PropertyField.values)
            {
              'field': field.name,
              'sourceObservationReference': recordSha == null
                  ? null
                  : {
                      'recordValueSha256': recordSha,
                      'pointer': '/observation/fields/${field.index}',
                    },
              'sourceStatus': fields == null
                  ? 'missing'
                  : _object(fields[field.index])['status'],
              'diagnosticBlockers': _strings(
                additionalBlockers[field] ?? const <String>[],
              ),
              'blockers': [
                'SOURCE_AUTHENTICATION_NOT_IMPLEMENTED',
                'SHARED_CASE_CORRESPONDENCE_UNPROVED',
                'LOCAL_CHECKPOINT_FRAME_RELATION_UNPROVED',
                'CONSTRAINT_CORRESPONDENCE_UNPROVED',
                if (context == null) 'ACTUAL_CONTEXT_UNAVAILABLE',
                if (fields == null)
                  'SOURCE_OBSERVATION_MISSING'
                else if (_object(fields[field.index])['status'] == 'unproved')
                  _fieldUnprovedReason(fields[field.index]),
                ...?additionalBlockers[field],
              ],
              'sourceAuthenticated': false,
              'pairEligible': false,
            },
        ],
      }),
    );
  }

  DocsSurfaceContextAuditRow._(this._json);

  factory DocsSurfaceContextAuditRow.fromJson(
    Object? value, {
    required DocsSurfaceCaptureRequest request,
    required DocsSurfaceCaptureRecord? sourceRecord,
  }) {
    final v = _object(value);
    _closed(v, const {
      'schemaVersion',
      'kind',
      'key',
      'platform',
      'requestValueSha256',
      'sourceIdentity',
      'sourceRecordValueSha256',
      'readEventValueSha256',
      'sourceReadStatus',
      'contextAvailability',
      'context',
      'reason',
      'sourceAuthenticated',
      'pairEligible',
      'fields',
    });
    if (v['schemaVersion'] is! int ||
        v['schemaVersion'] != 1 ||
        v['kind'] != 'docs-surface-context-audit' ||
        v['sourceAuthenticated'] != false ||
        v['pairEligible'] != false) {
      throw const FormatException('Invalid audit version or proof claim.');
    }
    final fields = v['fields'];
    if (fields is! List || fields.length != PropertyField.values.length) {
      throw const FormatException('Expected all17 context-audit fields.');
    }
    final extras = <PropertyField, List<String>>{};
    for (final field in PropertyField.values) {
      final row = _object(fields[field.index]);
      _closed(row, const {
        'field',
        'sourceObservationReference',
        'sourceStatus',
        'diagnosticBlockers',
        'blockers',
        'sourceAuthenticated',
        'pairEligible',
      });
      extras[field] = _strings(row['diagnosticBlockers']);
    }
    final status = DocsContextAuditStatus.values.where(
      (s) => s.name == v['sourceReadStatus'],
    );
    if (status.length != 1) {
      throw const FormatException('Unknown context-audit progress.');
    }
    final result = DocsSurfaceContextAuditRow(
      request: request,
      sourceRecord: sourceRecord,
      platform: _platform(v['platform']),
      status: status.single,
      context: v['context'] == null
          ? null
          : DocsSurfaceContextFacts.fromJson(v['context']),
      reason: v['reason'] == null ? null : _text(v['reason']),
      additionalBlockers: extras,
    );
    if (docsSurfaceJsonSha256(v) != docsSurfaceJsonSha256(result.toJson())) {
      throw const FormatException('Context audit source/reference changed.');
    }
    return result;
  }

  final Map<String, Object?> _json;
  String get key => _json['key']! as String;
  String get platform => _json['platform']! as String;
  String get requestValueSha256 => _json['requestValueSha256']! as String;
  Map<String, Object?> toJson() => _copyMap(_json);
}

/// Complete original requested roster. Missing context never removes a row.
final class DocsSurfaceContextAuditBook {
  DocsSurfaceContextAuditBook({
    required DocsSurfaceCaptureBook requests,
    required String platform,
    required Iterable<DocsSurfaceContextAuditRow> rows,
  }) : rows = List.unmodifiable(rows),
       _requestBookValueSha256 = docsSurfaceJsonSha256(requests.toJson()),
       _manifestSha256 = requests.manifestSha256,
       _captureId = requests.captureId,
       platform = _platform(platform) {
    if (this.rows.length != requests.requests.length ||
        this.rows.indexed.any(
          (p) =>
              p.$2.key != requests.requests[p.$1].key ||
              p.$2.requestValueSha256 != requests.requests[p.$1].sha256 ||
              p.$2.platform != platform,
        )) {
      throw const FormatException('Context audit changed original roster.');
    }
  }

  factory DocsSurfaceContextAuditBook.fromJson(
    Object? value, {
    required DocsSurfaceCaptureBook requests,
    required Map<String, DocsSurfaceCaptureRecord> sourceRecords,
  }) {
    final v = _object(value);
    _closed(v, const {
      'schemaVersion',
      'kind',
      'requestBookValueSha256',
      'manifestSha256',
      'captureId',
      'platform',
      'sourceAuthenticated',
      'pairEligible',
      'rows',
    });
    final rows = v['rows'];
    final keys = requests.requests.map((r) => r.key).toSet();
    if (v['schemaVersion'] is! int ||
        v['schemaVersion'] != 1 ||
        v['sourceAuthenticated'] != false ||
        v['pairEligible'] != false ||
        rows is! List ||
        rows.length != requests.requests.length ||
        !keys.containsAll(sourceRecords.keys)) {
      throw const FormatException('Invalid complete context-audit book.');
    }
    final result = DocsSurfaceContextAuditBook(
      requests: requests,
      platform: _platform(v['platform']),
      rows: [
        for (final (i, request) in requests.requests.indexed)
          DocsSurfaceContextAuditRow.fromJson(
            rows[i],
            request: request,
            sourceRecord: sourceRecords[request.key],
          ),
      ],
    );
    if (docsSurfaceJsonSha256(v) != docsSurfaceJsonSha256(result.toJson())) {
      throw const FormatException('Original audit book binding changed.');
    }
    return result;
  }

  final List<DocsSurfaceContextAuditRow> rows;
  final String platform;
  final String _requestBookValueSha256;
  final String _manifestSha256;
  final String _captureId;
  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': 'docs-surface-context-audit-book',
    'requestBookValueSha256': _requestBookValueSha256,
    'manifestSha256': _manifestSha256,
    'captureId': _captureId,
    'platform': platform,
    'sourceAuthenticated': false,
    'pairEligible': false,
    'rows': rows.map((r) => r.toJson()).toList(),
  };
}

Map<String, Object?> _object(Object? value) {
  if (value is! Map || value.keys.any((k) => k is! String)) {
    throw const FormatException('Expected a string-key JSON object.');
  }
  return Map<String, Object?>.from(value);
}

String _fieldUnprovedReason(Object? value) =>
    'SOURCE_FIELD_UNPROVED: ${_object(value)['reason']}';

void _closed(Map<String, Object?> value, Set<String> keys) {
  if (value.length != keys.length || !keys.containsAll(value.keys)) {
    throw const FormatException('Unexpected context-audit object shape.');
  }
}

String _text(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Expected nonempty diagnostic text.');
  }
  return value;
}

String _platform(Object? value) {
  if (value != 'flutter' && value != 'web') {
    throw const FormatException('Unknown context platform.');
  }
  return value! as String;
}

List<String> _strings(Object? value) {
  if (value is! List) {
    throw const FormatException('Expected diagnostic text list.');
  }
  return List.unmodifiable(value.map(_text));
}

Map<String, Object?> _freezeMap(Map<String, Object?> value) {
  // The existing tagged codec validates exact finite/safe JSON first.
  docsSurfaceJsonSha256(value);
  Object? freeze(Object? v) => switch (v) {
    Map<Object?, Object?> m => Map<String, Object?>.unmodifiable(
      _object(m).map((k, item) => MapEntry(k, freeze(item))),
    ),
    List<Object?> items => List<Object?>.unmodifiable(items.map(freeze)),
    _ => v,
  };
  return freeze(value)! as Map<String, Object?>;
}

Map<String, Object?> _copyMap(Map<String, Object?> value) {
  Object? copy(Object? v) => switch (v) {
    Map<String, Object?> m => m.map((k, item) => MapEntry(k, copy(item))),
    List<Object?> items => items.map(copy).toList(),
    _ => v,
  };
  return copy(value)! as Map<String, Object?>;
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scenes.dart';

import '../source/docs_capture_surface.dart';
import 'docs_surface_observation.dart';
import 'docs_surface_pair.dart';
import 'matrix_entry.dart';
import 'property_field.dart';
import 'property_snapshot.dart';

/// Predeclared inputs. Neither this book nor its IDs authenticate a producer.
final class DocsSurfaceCaptureBook {
  DocsSurfaceCaptureBook({
    required this.manifestSha256,
    required this.captureId,
    required Iterable<DocsSurfaceCaptureRequest> requests,
  }) : requests = List.unmodifiable(requests) {
    _hash(manifestSha256);
    _name(captureId);
    if (this.requests.isEmpty ||
        this.requests.map((r) => r.key).toSet().length !=
            this.requests.length ||
        this.requests.any((r) => r.captureId != captureId) ||
        this.requests
                .map((r) => r.identity.toJson()['sourceHead'])
                .toSet()
                .length !=
            1 ||
        this.requests
                .map((r) => r.identity.toJson()['sourceTree'])
                .toSet()
                .length !=
            1) {
      throw const FormatException('Invalid complete capture request roster.');
    }
  }

  factory DocsSurfaceCaptureBook.fromJson(Object? value) {
    final v = _object(value);
    _keys(v, const {
      'schemaVersion',
      'manifestSha256',
      'captureId',
      'requests',
    });
    if (v['schemaVersion'] is! int ||
        v['schemaVersion'] != 1 ||
        v['requests'] is! List) {
      throw const FormatException('Invalid request book version/roster.');
    }
    return DocsSurfaceCaptureBook(
      manifestSha256: _string(v['manifestSha256']),
      captureId: _string(v['captureId']),
      requests: (v['requests']! as List).map(
        DocsSurfaceCaptureRequest.fromJson,
      ),
    );
  }

  final String manifestSha256;
  final String captureId;
  final List<DocsSurfaceCaptureRequest> requests;

  void requireEntries(
    Iterable<MatrixEntry> entries, {
    required String actualManifestSha256,
  }) {
    final actual = entries.toList();
    if (actualManifestSha256 != manifestSha256 ||
        actual.length != requests.length) {
      throw const FormatException(
        'Capture book differs from original manifest.',
      );
    }
    for (var i = 0; i < actual.length; i++) {
      requests[i].requireEntry(actual[i]);
    }
  }

  DocsSurfaceCaptureRequest requestFor(MatrixEntry entry) {
    final matching = requests.where((r) => r.key == entry.key).toList();
    if (matching.length != 1) {
      throw const FormatException('Missing request key.');
    }
    return matching.single..requireEntry(entry);
  }

  /// A stopped run still publishes every original row, without a fake read.
  List<DocsSurfaceCaptureRecord> completeRecords({
    required String platform,
    required Map<String, DocsSurfaceCaptureRecord> records,
    required Map<String, String> failures,
  }) {
    final keys = requests.map((r) => r.key).toSet();
    if (!keys.containsAll(records.keys) || !keys.containsAll(failures.keys)) {
      throw const FormatException(
        'Unexpected or conflicting completed capture rows.',
      );
    }
    return [
      for (final request in requests)
        if (records[request.key] case final record?)
          DocsSurfaceCaptureRecord.fromJson(record.toJson(), request: request)
        else
          request.unproved(
            platform: platform,
            reason: failures.containsKey(request.key)
                ? 'Capture failed before a complete current sidecar: '
                      '${failures[request.key]}'
                : 'Original entry was not attempted because capture stopped.',
          ),
    ]..forEach((record) {
      if (record.observation.platform != platform) {
        throw const FormatException('Completed row platform changed.');
      }
    });
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'manifestSha256': manifestSha256,
    'captureId': captureId,
    'requests': requests.map((r) => r.toJson()).toList(),
  };
}

/// Exact original descriptor plus semantic intent, with no expected scalars.
final class DocsSurfaceCaptureRequest {
  DocsSurfaceCaptureRequest({
    required this.captureId,
    required Map<String, Object?> descriptor,
    required this.identity,
    required this.context,
    required Map<PropertyField, Set<PropertyField>> dependencies,
  }) : descriptor = _freeze(descriptor),
       dependencies = DocsSurfacePairRequest(
         key: _string(descriptor['key']),
         identity: identity,
         context: context,
         dependencies: dependencies,
       ).dependencies {
    _name(captureId);
    final entry = MatrixEntry.fromJson(this.descriptor);
    requireEntry(entry);
    final id = identity.toJson();
    final ctx = context.toJson();
    if (id['quantityId'] != DocsCaptureSurface.quantity ||
        id['recipeVersion'] != 1 ||
        id['descriptorSha256'] != docsSurfaceJsonSha256(this.descriptor) ||
        ctx['themeMode'] != entry.theme.name ||
        ctx['style'] != entry.surfaceStyle.name) {
      throw const FormatException(
        'Surface request identity/context differs from descriptor.',
      );
    }
  }

  factory DocsSurfaceCaptureRequest.fromJson(Object? value) {
    final v = _object(value);
    _keys(v, const {
      'schemaVersion',
      'captureId',
      'descriptor',
      'identity',
      'context',
      'dependencies',
    });
    if (v['schemaVersion'] is! int || v['schemaVersion'] != 1) {
      throw const FormatException('Invalid surface request version.');
    }
    final deps = _object(v['dependencies']);
    _keys(deps, PropertyField.values.map((f) => f.name).toSet());
    return DocsSurfaceCaptureRequest(
      captureId: _string(v['captureId']),
      descriptor: _object(v['descriptor']),
      identity: DocsSurfaceIdentity.fromJson(v['identity']),
      context: DocsSurfaceContext.fromJson(v['context']),
      dependencies: {
        for (final f in PropertyField.values) f: _dependencies(deps[f.name]),
      },
    );
  }

  final String captureId;
  final Map<String, Object?> descriptor;
  final DocsSurfaceIdentity identity;
  final DocsSurfaceContext context;
  final Map<PropertyField, Set<PropertyField>> dependencies;
  String get key => descriptor['key']! as String;
  String get sha256 => docsSurfaceJsonSha256(toJson());

  void requireEntry(MatrixEntry entry) {
    if (docsSurfaceJsonSha256(entry.toJson()) !=
        docsSurfaceJsonSha256(descriptor)) {
      throw const FormatException('Original full descriptor changed.');
    }
  }

  /// Uses the existing document/manifest value-authority contract. A successful
  /// check is still not independent source-proof authentication.
  DocsCaptureSurface requireScene({
    required DocsScene scene,
    required Map<String, String> authority,
    required String manifestSha256,
  }) {
    _keys(authority, const {
      'component',
      'reference',
      'tag',
      'documentPath',
      'documentSha256',
      'sourceClosureSha256',
      'manifestSha256',
      'sceneValueSha256',
    });
    final contract = DocsCaptureSurface(
      scene,
      sourceComponent: descriptor['component']! as String,
    );
    if (scene.reference != descriptor['variant'] ||
        contract.sceneValueSha256 != identity.toJson()['sceneValueSha256'] ||
        authority['component'] != descriptor['component'] ||
        authority['reference'] != descriptor['variant'] ||
        authority['tag'] != scene.tag ||
        authority['sceneValueSha256'] != contract.sceneValueSha256 ||
        authority['manifestSha256'] != manifestSha256) {
      throw const FormatException(
        'Actual scene/source value authority changed.',
      );
    }
    _hash(authority['documentSha256']);
    _hash(authority['sourceClosureSha256']);
    _name(_string(authority['documentPath']));
    return contract;
  }

  DocsSurfaceCaptureRecord unproved({
    required String platform,
    required String reason,
  }) => DocsSurfaceCaptureRecord._(
    DocsSurfaceObservation(
      key: key,
      platform: platform,
      identity: identity,
      context: context,
      localEvidence: DocsSurfaceLocalEvidence(
        captureId: captureId,
        frameId: null,
        sourceProofId: null,
      ),
      fields: [
        for (final field in PropertyField.values)
          DocsUnprovedField(field, reason),
      ],
    ),
    null,
  );

  /// Call only around a real synchronous sampler read. The event records actual
  /// data; its digest is a reference, never a sourceAuthenticated flag.
  DocsSurfaceCaptureRecord sampled({
    required String platform,
    required Map<PropertyField, Object> values,
    required Map<PropertyField, String> unproved,
    required Map<String, Object?> raw,
    required Map<String, Object?> ownerEvidence,
    required String actualPhase,
  }) {
    if (values.keys.any(unproved.containsKey) ||
        {...values.keys, ...unproved.keys}.length !=
            PropertyField.values.length) {
      throw const FormatException('Sampler must account for all17 fields.');
    }
    final event = _freeze({
      'schemaVersion': 1,
      'key': key,
      'platform': platform,
      'captureId': captureId,
      'requestSha256': sha256,
      'actualPhase': _string(actualPhase),
      'ownerEvidence': ownerEvidence,
      'raw': raw,
      'fieldValues': {
        for (final e in values.entries)
          e.key.name: _wire(validateDocsSurfaceFieldValue(e.key, e.value)),
      },
    });
    final digest = docsSurfaceJsonSha256(event);
    return DocsSurfaceCaptureRecord._(
      DocsSurfaceObservation(
        key: key,
        platform: platform,
        identity: identity,
        context: context,
        // Neither engine exposes an authenticated local frame ID here.
        localEvidence: DocsSurfaceLocalEvidence(
          captureId: captureId,
          frameId: null,
          sourceProofId: null,
        ),
        fields: [
          for (final field in PropertyField.values)
            if (values.containsKey(field))
              DocsObservedField(
                field,
                value: values[field],
                proofId: 'sha256:$digest#/fieldValues/${field.name}',
                dependencies: dependencies[field]!,
              )
            else
              DocsUnprovedField(field, unproved[field]!),
        ],
      ),
      event,
    );
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'captureId': captureId,
    'descriptor': descriptor,
    'identity': identity.toJson(),
    'context': context.toJson(),
    'dependencies': {
      for (final field in PropertyField.values)
        field.name: PropertyField.values
            .where(dependencies[field]!.contains)
            .map((f) => f.name)
            .toList(),
    },
  };
}

/// Additive wire envelope; the original canonical property file is untouched.
final class DocsSurfaceCaptureRecord {
  DocsSurfaceCaptureRecord._(this.observation, this.readEvent);

  factory DocsSurfaceCaptureRecord.fromJson(
    Object? value, {
    required DocsSurfaceCaptureRequest request,
  }) {
    final v = _object(value);
    _keys(v, const {'schemaVersion', 'observation', 'readEvent'});
    if (v['schemaVersion'] is! int || v['schemaVersion'] != 1) {
      throw const FormatException('Invalid surface record version.');
    }
    final o = DocsSurfaceObservation.fromJson(v['observation']);
    if (o.key != request.key ||
        o.localEvidence.captureId != request.captureId ||
        o.localEvidence.frameId != null ||
        o.localEvidence.sourceProofId != null ||
        docsSurfaceJsonSha256(o.identity.toJson()) !=
            docsSurfaceJsonSha256(request.identity.toJson()) ||
        docsSurfaceJsonSha256(o.context.toJson()) !=
            docsSurfaceJsonSha256(request.context.toJson())) {
      throw const FormatException('Surface record request changed.');
    }
    if (v['readEvent'] == null) {
      if (o.fields.any((f) => f is! DocsUnprovedField)) {
        throw const FormatException('Missing actual read event.');
      }
      return DocsSurfaceCaptureRecord._(o, null);
    }
    final event = _object(v['readEvent']);
    _keys(event, const {
      'schemaVersion',
      'key',
      'platform',
      'captureId',
      'requestSha256',
      'actualPhase',
      'ownerEvidence',
      'raw',
      'fieldValues',
    });
    if (event['schemaVersion'] is! int ||
        event['schemaVersion'] != 1 ||
        event['key'] != o.key ||
        event['platform'] != o.platform ||
        event['captureId'] != request.captureId ||
        event['requestSha256'] != request.sha256) {
      throw const FormatException('Read event binding changed.');
    }
    _name(_string(event['actualPhase']));
    _object(event['ownerEvidence']);
    _object(event['raw']);
    final actual = _object(event['fieldValues']);
    final observed = o.fields.whereType<DocsObservedField>().toList();
    if (o.fields.any((f) => f is DocsAbsentField) ||
        actual.length != observed.length) {
      throw const FormatException('Read event field roster changed.');
    }
    final digest = docsSurfaceJsonSha256(event);
    for (final f in observed) {
      if (f.proofId != 'sha256:$digest#/fieldValues/${f.field.name}' ||
          docsSurfaceJsonSha256(_wire(f.value)) !=
              docsSurfaceJsonSha256(actual[f.field.name]) ||
          !_sameDependencies(f.dependencies, request.dependencies[f.field]!)) {
        throw const FormatException('Read event value/reference changed.');
      }
    }
    return DocsSurfaceCaptureRecord._(o, _freeze(event));
  }

  final DocsSurfaceObservation observation;
  final Map<String, Object?>? readEvent;

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'observation': observation.toJson(),
    'readEvent': readEvent,
  };
}

/// Version1 typed-JSON digest, NOT the byte SHA of a JSON file. Tagging every
/// node kind avoids collisions with user strings/objects. Number leaves use
/// exact Float64 big-endian bits: 1 == 1.0 and -0 == 0, without an epsilon.
/// Integral magnitudes outside JS's exact safe range are rejected before any
/// int-to-double conversion. Tiny fractional exponent values remain exact.
/// Original DocsScene identity/source-file SHA contracts are not changed.
String docsSurfaceJsonSha256(Object? value) =>
    sha256.convert(utf8.encode(jsonEncode(_canonical(value)))).toString();

/// Ordinary SHA256 of literal file bytes, including the ORIGINAL manifest.
/// This is separate from the versioned typed-JSON event/reference encoding.
String docsSurfaceBytesSha256(List<int> bytes) =>
    sha256.convert(bytes).toString();
Object? _canonical(Object? v) => switch (v) {
  null => ['null'],
  bool b => ['boolean', b],
  String s => ['string', s],
  num n => ['number', _numberBits(n)],
  Map<Object?, Object?> m => _canonicalObject(m),
  List<Object?> l => ['array', l.map(_canonical).toList()],
  _ => throw const FormatException('Expected typed finite JSON data.'),
};

Object _canonicalObject(Map<Object?, Object?> value) {
  final object = _object(value);
  return [
    'object',
    [
      for (final key in object.keys.toList()..sort())
        [key, _canonical(object[key])],
    ],
  ];
}

String _numberBits(num value) {
  const safeInteger = 9007199254740991;
  if (!value.isFinite ||
      (value is int && (value > safeInteger || value < -safeInteger))) {
    throw const FormatException('Number is outside the exact JS wire domain.');
  }
  final number = value.toDouble();
  if (number.abs() > safeInteger && number == number.truncateToDouble()) {
    throw const FormatException('Unsafe integral magnitude in JS wire data.');
  }
  // The pinned ByteData API defaults to big-endian.
  final data = ByteData(8)..setFloat64(0, number == 0 ? 0.0 : number);
  return [
    for (var i = 0; i < 8; i++)
      data.getUint8(i).toRadixString(16).padLeft(2, '0'),
  ].join();
}

Map<String, Object?> _freeze(Map<String, Object?> v) {
  Object? freeze(Object? x) => switch (x) {
    null || bool() || String() => x,
    num n when n.isFinite => n,
    List<Object?> l => List<Object?>.unmodifiable(l.map(freeze)),
    Map<Object?, Object?> m => Map<String, Object?>.unmodifiable(
      _object(m).map((k, v) => MapEntry(k, freeze(v))),
    ),
    _ => throw const FormatException('Expected finite JSON data.'),
  };
  return freeze(v)! as Map<String, Object?>;
}

Map<String, Object?> _object(Object? v) {
  if (v is! Map || v.keys.any((k) => k is! String)) {
    throw const FormatException('Expected JSON object.');
  }
  return Map<String, Object?>.from(v);
}

void _keys(Map<String, Object?> v, Set<String> keys) {
  if (v.length != keys.length || !v.keys.toSet().containsAll(keys)) {
    throw const FormatException('Unexpected object shape.');
  }
}

String _string(Object? v) {
  if (v is! String || v.trim().isEmpty) {
    throw const FormatException('Expected nonempty string.');
  }
  return v;
}

void _name(String v) {
  _string(v);
}

void _hash(Object? v) {
  if (v is! String || !RegExp(r'^[0-9a-f]{64}$').hasMatch(v)) {
    throw const FormatException('Invalid SHA256.');
  }
}

Set<PropertyField> _dependencies(Object? v) {
  if (v is! List ||
      v.any(
        (n) => n is! String || !PropertyField.values.any((f) => f.name == n),
      ) ||
      v.toSet().length != v.length) {
    throw const FormatException('Invalid field dependencies.');
  }
  return {
    for (final n in v) PropertyField.values.singleWhere((f) => f.name == n),
  };
}

bool _sameDependencies(Set<PropertyField> a, Set<PropertyField> b) =>
    a.length == b.length && a.containsAll(b);
Object _wire(Object value) => switch (value) {
  NormalizedColor c => c.toJson(),
  FourSidePx p => p.toJson(),
  List<BoxShadowLayer> shadows => shadows.map((s) => s.toJson()).toList(),
  _ => value,
};

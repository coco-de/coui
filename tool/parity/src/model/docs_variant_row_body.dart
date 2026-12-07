import 'dart:convert';

import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';

import 'docs_scene_body_contract.dart';
import 'docs_surface_capture_request.dart';
import 'matrix_entry.dart';
import 'property_field.dart';

/// Literal normal-renderer inputs, not evidence that a renderer consumed them.
const kDocsVariantRowBodySourcePaths = <String, String>{
  'document': 'docs_core/content/components/button.md',
  'webScene': 'docs_core/lib/internal/preview/web_scene.dart',
  'webStage': 'docs_core/lib/internal/preview/web_stage.dart',
  'webSelection': 'docs_core/lib/internal/preview/web_selection.dart',
  'webProps': 'docs_core/lib/pages/button/button_web.dart',
  'flutterScene': 'docs_core/lib/internal/preview/flutter_scene.dart',
  'flutterStage': 'docs_core/lib/internal/preview/flutter_stage.dart',
  'flutterSelection': 'docs_core/lib/internal/preview/flutter_selection.dart',
  'flutterProps': 'docs_core/lib/pages/button/button_flutter.dart',
};

/// A separate body-only declaration. Every original request remains in order.
final class DocsVariantRowBodyBook {
  factory DocsVariantRowBodyBook({
    required DocsSurfaceCaptureBook originalBook,
    required Iterable<MatrixEntry> originalEntries,
    required String actualManifestSha256,
    required Map<String, DocsScene> scenesByVariant,
    required Map<String, DocsSceneBodySource> sources,
  }) {
    final original = DocsSurfaceCaptureBook.fromJson(originalBook.toJson())
      ..requireEntries(
        originalEntries,
        actualManifestSha256: actualManifestSha256,
      );
    _keys(sources, kDocsVariantRowBodySourcePaths.keys.toSet());
    final frozenSources = <String, DocsSceneBodySource>{};
    for (final entry in kDocsVariantRowBodySourcePaths.entries) {
      final source = DocsSceneBodySource.fromJson(sources[entry.key]!.toJson());
      if (source.repoPath != entry.value) {
        throw const FormatException(
          'Original normal body source path changed.',
        );
      }
      frozenSources[entry.key] = source;
    }
    final variants = original.requests
        .map((r) => r.descriptor['variant'])
        .toSet();
    if (scenesByVariant.length != variants.length ||
        !variants.containsAll(scenesByVariant.keys)) {
      throw const FormatException(
        'Resolved scenes must cover the whole roster.',
      );
    }
    final sourceJson = {
      for (final entry in frozenSources.entries)
        entry.key: entry.value.toJson(),
    };
    final cases = <DocsVariantRowBodyCase>[];
    for (final request in original.requests) {
      for (final raw in request.descriptor['probes']! as List) {
        final fields = _map(raw)['fields'];
        final names = PropertyField.values.map((f) => f.name).toSet();
        if (fields is! List ||
            fields.length != names.length ||
            fields.toSet().length != names.length ||
            !names.containsAll(fields)) {
          throw const FormatException('Every original role must retain all17.');
        }
      }
      cases.add(
        DocsVariantRowBodyCase._(
          request,
          scenesByVariant[request.descriptor['variant']]!,
          sourceJson,
        ),
      );
    }
    return DocsVariantRowBodyBook._(
      original,
      Map.unmodifiable(frozenSources),
      List.unmodifiable(cases),
    );
  }

  factory DocsVariantRowBodyBook.fromJson(Object? value) {
    final v = _map(value);
    if (v['schemaVersion'] is! int || v['schemaVersion'] != 1) {
      throw const FormatException('Unknown normal body book version.');
    }
    final original = DocsSurfaceCaptureBook.fromJson(v['originalRequestBook']);
    final scenes = <String, DocsScene>{};
    for (final raw in _list(v['cases'])) {
      final scene = DocsScene.fromJson(_map(_map(raw)['originalScene']));
      final prior = scenes[scene.reference];
      if (prior != null && !_same(prior.toJson(), scene.toJson())) {
        throw const FormatException('Conflicting original normal body scene.');
      }
      scenes[scene.reference] = scene;
    }
    final result = DocsVariantRowBodyBook(
      originalBook: original,
      originalEntries: original.requests.map(
        (r) => MatrixEntry.fromJson(r.descriptor),
      ),
      actualManifestSha256: original.manifestSha256,
      scenesByVariant: scenes,
      sources: _map(v['sources']).map(
        (key, source) => MapEntry(key, DocsSceneBodySource.fromJson(source)),
      ),
    );
    _requireSame(
      v,
      result.toJson(),
      'Changed or unknown normal body book input.',
    );
    return result;
  }

  DocsVariantRowBodyBook._(this.originalBook, this.sources, this.cases);

  static const quantity = 'docs-original-variant-row-body-v1';
  final DocsSurfaceCaptureBook originalBook;
  final Map<String, DocsSceneBodySource> sources;
  final List<DocsVariantRowBodyCase> cases;

  void requireOriginal({
    required Iterable<MatrixEntry> entries,
    required String actualManifestSha256,
  }) => originalBook.requireEntries(
    entries,
    actualManifestSha256: actualManifestSha256,
  );

  DocsVariantRowBodyCase caseFor(MatrixEntry entry) {
    final found = cases.where((c) => c.key == entry.key).toList();
    if (found.length != 1) {
      throw const FormatException('Unknown original normal body case.');
    }
    found.single.originalRequest.requireEntry(entry);
    return found.single;
  }

  /// A partial run retains every original row and never invents a body read.
  List<DocsVariantRowBodyRow> completeRows({
    required String platform,
    required Map<String, DocsVariantRowBodyRow> rows,
    required Map<String, String> failures,
  }) {
    _platform(platform);
    final keys = cases.map((c) => c.key).toSet();
    if (!keys.containsAll(rows.keys) ||
        !keys.containsAll(failures.keys) ||
        rows.keys.any(failures.containsKey)) {
      throw const FormatException('Foreign normal body ledger key.');
    }
    return List.unmodifiable([
      for (final bodyCase in cases)
        if (rows[bodyCase.key] case final row?)
          DocsVariantRowBodyRow.fromJson(
            row.toJson(),
            bodyCase: bodyCase,
            expectedPlatform: platform,
          )
        else
          bodyCase.unread(
            platform: platform,
            status: failures.containsKey(bodyCase.key)
                ? DocsVariantRowBodyReadStatus.notCompleted
                : bodyCase.supportsBody
                ? DocsVariantRowBodyReadStatus.unattempted
                : DocsVariantRowBodyReadStatus.unsupported,
            reason:
                failures[bodyCase.key] ??
                bodyCase.unsupportedReason ??
                'Original body was not attempted.',
          ),
    ]);
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': 'original-variant-row-body-book',
    'originalRequestBook': originalBook.toJson(),
    'originalRequestBookValueSha256': docsSurfaceJsonSha256(
      originalBook.toJson(),
    ),
    'sources': {
      for (final entry in sources.entries) entry.key: entry.value.toJson(),
    },
    'cases': cases.map((c) => c.toJson()).toList(),
    ..._kGates,
  };
}

/// Exact original scene inputs; this is not the Playground/frame recipe.
final class DocsVariantRowBodyCase {
  DocsVariantRowBodyCase._(
    this.originalRequest,
    DocsScene scene,
    Map<String, Object?> sources,
  ) : _scene = _freeze(scene.toJson()),
      _sources = _freeze(sources) {
    requireScene(scene);
  }

  final DocsSurfaceCaptureRequest originalRequest;
  final Map<String, Object?> _scene;
  final Map<String, Object?> _sources;
  String get key => originalRequest.key;
  DocsScene get originalScene => DocsScene.fromJson(_copy(_scene));
  String get sceneValueSha256 =>
      originalRequest.identity.toJson()['sceneValueSha256']! as String;
  String get sceneMetadataSha256 => docsSurfaceJsonSha256(_scene);
  String get caseSha256 => docsSurfaceJsonSha256({
    'quantityId': DocsVariantRowBodyBook.quantity,
    'originalRequestValueSha256': originalRequest.sha256,
    'originalScene': _scene,
    'sources': _sources,
  });

  bool get supportsBody {
    final scene = originalScene;
    if (scene.tag != 'VariantRow' ||
        originalRequest.descriptor['component'] != 'button' ||
        scene.selections.length != 1) {
      return false;
    }
    final selected = scene.selections.single;
    return selected.kind == PreviewSelectionKind.props &&
        selected.component == 'button' &&
        PreviewSelection.attributes(scene.attributes).identity ==
            selected.identity;
  }

  String? get unsupportedReason => supportsBody
      ? null
      : 'No implemented singleton original Button VariantRow body recipe.';

  void requireScene(DocsScene actual) {
    if (actual.reference != originalRequest.descriptor['variant'] ||
        docsSurfaceBytesSha256(utf8.encode(actual.identity)) !=
            sceneValueSha256 ||
        !_same(actual.toJson(), _scene)) {
      throw const FormatException(
        'Original normal body scene or metadata changed.',
      );
    }
  }

  DocsVariantRowBodyRow unread({
    required String platform,
    required DocsVariantRowBodyReadStatus status,
    required String reason,
  }) {
    _platform(platform);
    _text(reason);
    if (status == DocsVariantRowBodyReadStatus.read ||
        (status == DocsVariantRowBodyReadStatus.unsupported && supportsBody)) {
      throw const FormatException('Normal body progress contradicts support.');
    }
    return DocsVariantRowBodyRow._(this, platform, status, null, reason);
  }

  /// The platform witness guards actual mounted objects before and after this.
  /// Supplied facts remain local body observations, never component scalars.
  DocsVariantRowBodyRow read({
    required String platform,
    required Map<String, Object?> bodyFacts,
    required Map<String, Object?> checkpoint,
  }) {
    _platform(platform);
    if (!supportsBody) {
      throw const FormatException('Unsupported normal body case.');
    }
    _keys(bodyFacts, const {
      'normalEntry',
      'sceneFactoryCalls',
      'retainedBodyMounted',
      'retainedSelectionMounted',
      'originalSelection',
      'stage',
      'selectedReturn',
      'context',
    });
    if (bodyFacts['normalEntry'] !=
            (platform == 'web' ? 'renderWebScene' : 'renderFlutterScene') ||
        bodyFacts['sceneFactoryCalls'] is! int ||
        bodyFacts['sceneFactoryCalls'] != 1 ||
        bodyFacts['retainedBodyMounted'] != true ||
        bodyFacts['retainedSelectionMounted'] != true ||
        !_same(
          bodyFacts['originalSelection'],
          originalScene.selections.single.toJson(),
        )) {
      throw const FormatException(
        'Body facts do not describe this original normal return.',
      );
    }
    for (final key in ['stage', 'selectedReturn', 'context']) {
      _map(bodyFacts[key]);
    }
    _noProof(bodyFacts);
    _noProof(checkpoint);
    final event = _freeze({
      'schemaVersion': 1,
      'key': key,
      'platform': platform,
      'caseValueSha256': caseSha256,
      'bodyFacts': bodyFacts,
      'checkpoint': checkpoint,
    });
    return DocsVariantRowBodyRow._(
      this,
      platform,
      DocsVariantRowBodyReadStatus.read,
      event,
      null,
    );
  }

  Map<String, Object?> toJson() => {
    'key': key,
    'caseValueSha256': caseSha256,
    'originalRequestValueSha256': originalRequest.sha256,
    'originalDescriptor': originalRequest.descriptor,
    'originalScene': _copy(_scene),
    'sceneValueSha256': sceneValueSha256,
    'sceneMetadataSha256': sceneMetadataSha256,
    'supportsBody': supportsBody,
    'unsupportedReason': unsupportedReason,
    ..._kGates,
  };
}

enum DocsVariantRowBodyReadStatus {
  unattempted,
  unsupported,
  notCompleted,
  read,
}

/// Body read and selected-component fields are deliberately separate facts.
final class DocsVariantRowBodyRow {
  DocsVariantRowBodyRow._(
    this.bodyCase,
    this.platform,
    this.bodyReadStatus,
    this.bodyReadEvent,
    this.reason,
  );

  factory DocsVariantRowBodyRow.fromJson(
    Object? value, {
    required DocsVariantRowBodyCase bodyCase,
    required String expectedPlatform,
  }) {
    final v = _map(value);
    if (v['schemaVersion'] is! int || v['schemaVersion'] != 1) {
      throw const FormatException('Unknown normal body row version.');
    }
    final status = DocsVariantRowBodyReadStatus.values
        .where((s) => s.name == v['bodyReadStatus'])
        .toList();
    if (status.length != 1) {
      throw const FormatException('Unknown body read status.');
    }
    final event = v['bodyReadEvent'];
    final row = status.single == DocsVariantRowBodyReadStatus.read
        ? bodyCase.read(
            platform: expectedPlatform,
            bodyFacts: _map(_map(event)['bodyFacts']),
            checkpoint: _map(_map(event)['checkpoint']),
          )
        : bodyCase.unread(
            platform: expectedPlatform,
            status: status.single,
            reason: _text(v['reason']),
          );
    _requireSame(v, row.toJson(), 'Changed normal body row or event.');
    return row;
  }

  final DocsVariantRowBodyCase bodyCase;
  final String platform;
  final DocsVariantRowBodyReadStatus bodyReadStatus;
  final Map<String, Object?>? bodyReadEvent;
  final String? reason;

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': 'original-variant-row-body-row',
    'quantityId': DocsVariantRowBodyBook.quantity,
    'key': bodyCase.key,
    'platform': platform,
    'caseValueSha256': bodyCase.caseSha256,
    'bodyReadStatus': bodyReadStatus.name,
    'bodyReadEvent': bodyReadEvent == null ? null : _copy(bodyReadEvent!),
    'bodyReadEventValueSha256': bodyReadEvent == null
        ? null
        : docsSurfaceJsonSha256(bodyReadEvent),
    'reason': reason,
    'componentFields': [
      for (final probe
          in bodyCase.originalRequest.descriptor['probes']! as List)
        for (final field in _map(probe)['fields']! as List)
          {
            'role': _map(probe)['role'],
            'field': field,
            'status': 'unproved',
            'reason':
                'Body-only read does not observe selected-component fields.',
          },
    ],
    ..._kGates,
  };
}

const _kGates = <String, Object?>{
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'pairEligible': false,
  'numericComparisonEligible': false,
  'sharedFrameProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
};

String _platform(String value) {
  if (value != 'web' && value != 'flutter') {
    throw const FormatException('Unknown body platform.');
  }
  return value;
}

String _text(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Expected nonempty text.');
  }
  return value;
}

Map<String, Object?> _map(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('Expected a string-keyed body object.');
  }
  return Map<String, Object?>.from(value);
}

List<Object?> _list(Object? value) {
  if (value is! List) throw const FormatException('Expected a body list.');
  return List<Object?>.from(value);
}

void _keys(Map<String, Object?> value, Set<String> expected) {
  if (value.length != expected.length ||
      !value.keys.toSet().containsAll(expected)) {
    throw const FormatException('Unknown or missing body input.');
  }
}

bool _same(Object? a, Object? b) =>
    docsSurfaceJsonSha256(a) == docsSurfaceJsonSha256(b);
void _requireSame(Object? a, Object? b, String message) {
  if (!_same(a, b)) throw FormatException(message);
}

Map<String, Object?> _copy(Map<String, Object?> value) =>
    _map(jsonDecode(jsonEncode(value)));
Map<String, Object?> _freeze(Map<String, Object?> value) {
  Object? freeze(Object? v) => switch (v) {
    Map<Object?, Object?>() => Map<String, Object?>.unmodifiable(
      _map(v).map((k, v) => MapEntry(k, freeze(v))),
    ),
    List<Object?>() => List<Object?>.unmodifiable(v.map(freeze)),
    null || String() || bool() || num() => v,
    _ => throw const FormatException('Body facts must be literal JSON.'),
  };
  docsSurfaceJsonSha256(value);
  return freeze(value)! as Map<String, Object?>;
}

void _noProof(Object? value) {
  if (value is Map) {
    for (final entry in value.entries) {
      if (_kGates.containsKey(entry.key) ||
          const {
            'frameId',
            'sourceProofId',
            'proofId',
            'readEvent',
            'fieldValues',
            'componentFields',
            'sourceReadStatus',
            'canonicalOutput',
          }.contains(entry.key)) {
        throw const FormatException(
          'Body facts cannot publish proof or component fields.',
        );
      }
      _noProof(entry.value);
    }
  } else if (value is List) {
    value.forEach(_noProof);
  }
}

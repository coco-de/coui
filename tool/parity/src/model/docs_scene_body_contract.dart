import 'dart:convert';

import 'package:docs_core/internal/preview/scenes.dart';

import 'docs_surface_capture_request.dart';
import 'matrix_entry.dart';
import 'property_field.dart';

/// A current source-file identity, not proof that a renderer consumed it.
final class DocsSceneBodySource {
  DocsSceneBodySource({
    required this.repoPath,
    required this.sha256,
    required this.bytes,
  }) {
    validateDocsSceneBodyRepoPath(repoPath);
    _hash(sha256);
    _length(bytes);
  }

  factory DocsSceneBodySource.fromJson(Object? value) {
    final v = _object(value);
    _keys(v, const {'repoPath', 'sha256', 'bytes'});
    return DocsSceneBodySource(
      repoPath: _string(v['repoPath']),
      sha256: _string(v['sha256']),
      bytes: _integer(v['bytes']),
    );
  }

  final String repoPath;
  final String sha256;
  final int bytes;

  Map<String, Object?> toJson() => {
    'repoPath': repoPath,
    'sha256': sha256,
    'bytes': bytes,
  };
}

/// An explicitly reviewed literal byte range, not a parsed or executed body.
final class DocsSceneBodyExcerpt {
  DocsSceneBodyExcerpt({
    required this.source,
    required this.symbol,
    required this.startByte,
    required this.endByte,
    required this.body,
    required this.bodySha256,
  }) {
    _string(symbol);
    _hash(bodySha256);
    if (startByte < 0 || endByte <= startByte || endByte > source.bytes) {
      throw const FormatException('Invalid reviewed source byte range.');
    }
    final encoded = utf8.encode(body);
    if (encoded.length != endByte - startByte ||
        docsSurfaceBytesSha256(encoded) != bodySha256) {
      throw const FormatException('Reviewed source excerpt digest changed.');
    }
  }

  factory DocsSceneBodyExcerpt.fromJson(Object? value) {
    final v = _object(value);
    _keys(v, const {
      'source',
      'symbol',
      'startByte',
      'endByte',
      'body',
      'bodySha256',
    });
    return DocsSceneBodyExcerpt(
      source: DocsSceneBodySource.fromJson(v['source']),
      symbol: _string(v['symbol']),
      startByte: _integer(v['startByte']),
      endByte: _integer(v['endByte']),
      body: _string(v['body']),
      bodySha256: _string(v['bodySha256']),
    );
  }

  final DocsSceneBodySource source;
  final String symbol;
  final int startByte;
  final int endByte;
  final String body;
  final String bodySha256;

  /// Checks the supplied literal file without path reads or execution.
  void requireSourceBytes(List<int> actual) {
    if (actual.length != source.bytes ||
        docsSurfaceBytesSha256(actual) != source.sha256 ||
        docsSurfaceBytesSha256(actual.sublist(startByte, endByte)) !=
            bodySha256 ||
        utf8.decode(actual.sublist(startByte, endByte)) != body) {
      throw const FormatException('Reviewed source file or range changed.');
    }
  }

  Map<String, Object?> toJson() => {
    'source': source.toJson(),
    'symbol': symbol,
    'startByte': startByte,
    'endByte': endByte,
    'body': body,
    'bodySha256': bodySha256,
  };
}

/// A reviewed mismatch retains both independently authored bodies.
/// It cannot declare either body equivalent or authenticate a shared case.
final class DocsSceneBodyMismatch {
  DocsSceneBodyMismatch({
    required this.component,
    required this.demo,
    required this.reason,
    required this.flutter,
    required this.web,
  }) {
    _slug(component);
    _string(demo);
    _string(reason);
    if (!flutter.source.repoPath.endsWith('_flutter.dart') ||
        !web.source.repoPath.endsWith('_web.dart') ||
        flutter.source.repoPath == web.source.repoPath) {
      throw const FormatException('Expected distinct platform body sources.');
    }
  }

  factory DocsSceneBodyMismatch.fromJson(Object? value) {
    final v = _object(value);
    _keys(v, const {'component', 'demo', 'reason', 'flutter', 'web'});
    return DocsSceneBodyMismatch(
      component: _string(v['component']),
      demo: _string(v['demo']),
      reason: _string(v['reason']),
      flutter: DocsSceneBodyExcerpt.fromJson(v['flutter']),
      web: DocsSceneBodyExcerpt.fromJson(v['web']),
    );
  }

  final String component;
  final String demo;
  final String reason;
  final DocsSceneBodyExcerpt flutter;
  final DocsSceneBodyExcerpt web;

  /// Tagged JSON value digest, not a literal file hash or runtime proof.
  String get identity => docsSurfaceJsonSha256(toJson());

  Map<String, Object?> toJson() => {
    'component': component,
    'demo': demo,
    'reason': reason,
    'flutter': flutter.toJson(),
    'web': web.toJson(),
  };
}

/// Explicit review input. An empty book leaves every original row unproved.
final class DocsSceneBodyMismatchBook {
  DocsSceneBodyMismatchBook(Iterable<DocsSceneBodyMismatch> declarations)
    : declarations = List.unmodifiable(declarations) {
    final keys = this.declarations.map((d) => '${d.component}/${d.demo}');
    if (keys.toSet().length != this.declarations.length) {
      throw const FormatException('Duplicate reviewed body declaration.');
    }
  }

  factory DocsSceneBodyMismatchBook.fromJson(Object? value) {
    final v = _object(value);
    _keys(v, const {'schemaVersion', 'kind', 'declarations'});
    if (v['schemaVersion'] is! int ||
        v['schemaVersion'] != 1 ||
        v['kind'] != 'reviewed-original-docs-body-mismatches') {
      throw const FormatException('Unknown reviewed body input version.');
    }
    return DocsSceneBodyMismatchBook(
      _list(v['declarations']).map(DocsSceneBodyMismatch.fromJson),
    );
  }

  final List<DocsSceneBodyMismatch> declarations;

  DocsSceneBodyMismatch? forScene(
    String component,
    Map<String, Object?> scene,
  ) {
    final selections = _list(scene['selections']).map(_object);
    final matches = declarations.where(
      (d) =>
          d.component == component &&
          selections.any((s) => s['kind'] == 'demo' && s['name'] == d.demo),
    );
    if (matches.length > 1) {
      throw const FormatException('Ambiguous reviewed body declaration.');
    }
    return matches.isEmpty ? null : matches.single;
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': 'reviewed-original-docs-body-mismatches',
    'declarations': declarations.map((d) => d.toJson()).toList(),
  };
}

/// Complete original metadata only. No factory, owner, scalar or pair evidence.
final class DocsSceneBodyContract {
  DocsSceneBodyContract({
    required this.manifestSha256,
    required this.manifestBytes,
    required this.reviewedMismatchSha256,
    required this.reviewedMismatchBytes,
    required this.sourceHead,
    required this.sourceTree,
    required this.reviewedMismatches,
    required Iterable<DocsSceneBodySource> sources,
    required Iterable<Map<String, Object?>> descriptors,
    required Map<String, Map<String, Object?>> scenesByKey,
    required Map<String, DocsSceneBodySource> documentsByComponent,
  }) : sources = List.unmodifiable(sources) {
    _hash(manifestSha256);
    _hash(reviewedMismatchSha256);
    _length(manifestBytes);
    _length(reviewedMismatchBytes);
    if (!_revision.hasMatch(sourceHead) || !_revision.hasMatch(sourceTree)) {
      throw const FormatException('Invalid source head/tree identity.');
    }
    final sourceByPath = {
      for (final source in this.sources) source.repoPath: source,
    };
    if (sourceByPath.length != this.sources.length) {
      throw const FormatException('Duplicate current source path.');
    }
    void requireSource(DocsSceneBodySource source) {
      if (!_same(sourceByPath[source.repoPath]?.toJson(), source.toJson())) {
        throw const FormatException('Missing or inconsistent current source.');
      }
    }

    for (final declaration in reviewedMismatches.declarations) {
      requireSource(declaration.flutter.source);
      requireSource(declaration.web.source);
    }
    final originals = descriptors.toList();
    final keys = <String>{};
    final sceneValues = <String, Map<String, Object?>>{};
    final components = <String>{};
    final rows = <Map<String, Object?>>[];
    for (final original in originals) {
      final descriptor = _freeze(original);
      final entry = _entry(descriptor);
      if (!keys.add(entry.key)) {
        throw const FormatException('Duplicate original manifest key.');
      }
      components.add(entry.component);
      final scene = _scene(scenesByKey[entry.key]);
      final parsed = DocsScene.fromJson(scene);
      if (parsed.reference != entry.variant) {
        throw const FormatException('Original scene differs from descriptor.');
      }
      final sceneKey = '${entry.component}/${entry.variant}';
      final prior = sceneValues[sceneKey];
      if (prior != null && !_same(prior, scene)) {
        throw const FormatException('One original scene has different bodies.');
      }
      sceneValues[sceneKey] = scene;
      final document = documentsByComponent[entry.component];
      if (document == null ||
          document.repoPath !=
              'docs_core/content/components/${entry.component}.md') {
        throw const FormatException('Missing original document source.');
      }
      requireSource(document);
      final mismatch = reviewedMismatches.forScene(entry.component, scene);
      rows.add(
        _freeze({
          'key': entry.key,
          'originalDescriptor': descriptor,
          'originalScene': scene,
          // Full typed-JSON metadata includes source origins. This differs
          // from the original sceneValueSha256 identity contract.
          'sceneMetadataSha256': docsSurfaceJsonSha256(scene),
          'documentSource': document.toJson(),
          'normalDispatch': _dispatch(parsed.tag),
          'disposition': {
            'status': mismatch == null ? 'unproved' : 'fixtureMismatch',
            'reason': mismatch?.reason ?? _kUnproved,
            'reviewedDeclarationSha256': mismatch?.identity,
          },
          'fields': [
            for (final probe in _list(descriptor['probes']).map(_object))
              for (final field in _list(probe['fields']))
                {
                  'role': probe['role'],
                  'field': field,
                  'status': 'unproved',
                  'reason': _kUnproved,
                },
          ],
          ..._kGates,
        }),
      );
    }
    if (rows.isEmpty ||
        keys.length != scenesByKey.length ||
        !keys.containsAll(scenesByKey.keys) ||
        components.length != documentsByComponent.length ||
        !components.containsAll(documentsByComponent.keys)) {
      throw const FormatException('Original metadata roster changed.');
    }
    _rows = List.unmodifiable(rows);
  }

  factory DocsSceneBodyContract.fromJson(Object? value) {
    final v = _object(value);
    _keys(v, {
      'schemaVersion',
      'kind',
      'manifest',
      'reviewedMismatchInput',
      'sourceHead',
      'sourceTree',
      'sources',
      'reviewedMismatches',
      'rows',
      ..._kGates.keys,
    });
    if (v['schemaVersion'] is! int ||
        v['schemaVersion'] != 1 ||
        v['kind'] != 'original-docs-scene-body-contract') {
      throw const FormatException('Unknown original body contract version.');
    }
    final manifest = _input(v['manifest']);
    final reviewed = _input(v['reviewedMismatchInput']);
    final descriptors = <Map<String, Object?>>[];
    final scenes = <String, Map<String, Object?>>{};
    final documents = <String, DocsSceneBodySource>{};
    for (final row in _list(v['rows']).map(_object)) {
      final descriptor = _object(row['originalDescriptor']);
      final entry = _entry(descriptor);
      if (scenes.containsKey(entry.key)) {
        throw const FormatException('Duplicate serialized original row.');
      }
      descriptors.add(descriptor);
      scenes[entry.key] = _object(row['originalScene']);
      final document = DocsSceneBodySource.fromJson(row['documentSource']);
      final prior = documents[entry.component];
      if (prior != null && !_same(prior.toJson(), document.toJson())) {
        throw const FormatException('Original document identity changed.');
      }
      documents[entry.component] = document;
    }
    final contract = DocsSceneBodyContract(
      manifestSha256: _string(manifest['sha256']),
      manifestBytes: _integer(manifest['bytes']),
      reviewedMismatchSha256: _string(reviewed['sha256']),
      reviewedMismatchBytes: _integer(reviewed['bytes']),
      sourceHead: _string(v['sourceHead']),
      sourceTree: _string(v['sourceTree']),
      reviewedMismatches: DocsSceneBodyMismatchBook.fromJson(
        v['reviewedMismatches'],
      ),
      sources: _list(v['sources']).map(DocsSceneBodySource.fromJson),
      descriptors: descriptors,
      scenesByKey: scenes,
      documentsByComponent: documents,
    );
    if (!_same(contract.toJson(), v)) {
      throw const FormatException('Original metadata or closed gates changed.');
    }
    return contract;
  }

  final String manifestSha256;
  final int manifestBytes;
  final String reviewedMismatchSha256;
  final int reviewedMismatchBytes;
  final String sourceHead;
  final String sourceTree;
  final DocsSceneBodyMismatchBook reviewedMismatches;
  final List<DocsSceneBodySource> sources;
  late final List<Map<String, Object?>> _rows;

  List<Map<String, Object?>> get rows => _rows;

  /// Binds independent raw inputs. JSON digests are not authentication.
  void requireInputs({
    required List<int> manifest,
    required List<int> reviewedMismatchInput,
    required String actualSourceHead,
    required String actualSourceTree,
  }) {
    if (manifest.length != manifestBytes ||
        docsSurfaceBytesSha256(manifest) != manifestSha256 ||
        reviewedMismatchInput.length != reviewedMismatchBytes ||
        docsSurfaceBytesSha256(reviewedMismatchInput) !=
            reviewedMismatchSha256 ||
        actualSourceHead != sourceHead ||
        actualSourceTree != sourceTree ||
        !_same(
          DocsSceneBodyMismatchBook.fromJson(
            jsonDecode(utf8.decode(reviewedMismatchInput)),
          ).toJson(),
          reviewedMismatches.toJson(),
        )) {
      throw const FormatException('Original metadata input or epoch changed.');
    }
    final descriptors = docsSceneBodyDescriptors(
      jsonDecode(utf8.decode(manifest)),
    );
    if (descriptors.length != rows.length) {
      throw const FormatException('Original manifest count changed.');
    }
    for (var i = 0; i < descriptors.length; i++) {
      if (!_same(descriptors[i], rows[i]['originalDescriptor'])) {
        throw const FormatException('Original manifest order/body changed.');
      }
    }
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': 'original-docs-scene-body-contract',
    'manifest': {'sha256': manifestSha256, 'bytes': manifestBytes},
    'reviewedMismatchInput': {
      'sha256': reviewedMismatchSha256,
      'bytes': reviewedMismatchBytes,
    },
    'sourceHead': sourceHead,
    'sourceTree': sourceTree,
    'sources': sources.map((s) => s.toJson()).toList(),
    'reviewedMismatches': reviewedMismatches.toJson(),
    'rows': rows,
    ..._kGates,
  };
}

/// Full, original descriptor values and list order; no reduced projection.
List<Map<String, Object?>> docsSceneBodyDescriptors(Object? value) {
  final v = _object(value);
  _keys(v, const {'entries'});
  final entries = _list(v['entries']).map(_object).map(_freeze).toList();
  final keys = <String>{};
  for (final descriptor in entries) {
    if (!keys.add(_entry(descriptor).key)) {
      throw const FormatException('Duplicate original manifest descriptor.');
    }
  }
  if (entries.isEmpty) {
    throw const FormatException('Empty original manifest.');
  }
  return List.unmodifiable(entries);
}

const _kUnproved =
    'Metadata only; no shared-case consumption, mounted owner, actual field '
    'read, context correspondence or numeric eligibility is proved.';
const Map<String, Object?> _kGates = {
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'ownerEvidenceAvailable': false,
  'pairEligible': false,
  'numericComparisonEligible': false,
};
final _revision = RegExp(r'^[0-9a-f]{40}$');

MatrixEntry _entry(Map<String, Object?> value) {
  _keys(value, const {
    'key',
    'component',
    'variant',
    'theme',
    'surfaceStyle',
    'tier',
    'probes',
  });
  for (final key in const [
    'key',
    'component',
    'variant',
    'theme',
    'surfaceStyle',
    'tier',
  ]) {
    _string(value[key]);
  }
  _slug(_string(value['component']));
  final probes = _list(value['probes']);
  final roles = <String>{};
  for (final raw in probes) {
    final probe = _object(raw);
    _keys(probe, {
      'role',
      'webSelector',
      'flutterFinder',
      'fields',
      if (probe.containsKey('nativeBoxSource')) 'nativeBoxSource',
      if (probe.containsKey('boxObservationSource')) 'boxObservationSource',
    });
    _string(probe['webSelector']);
    _string(probe['flutterFinder']);
    if (probe.containsKey('nativeBoxSource')) {
      _string(probe['nativeBoxSource']);
    }
    if (probe.containsKey('boxObservationSource')) {
      final box = _object(probe['boxObservationSource']);
      _keys(box, const {
        'schemaVersion',
        'logicalUnitId',
        'quantityId',
        'nativeAdapterId',
        'webAdapterId',
      });
      _integer(box['schemaVersion']);
      for (final key in const [
        'logicalUnitId',
        'quantityId',
        'nativeAdapterId',
        'webAdapterId',
      ]) {
        _string(box[key]);
      }
    }
    final fields = _list(probe['fields']);
    final names = PropertyField.values.map((f) => f.name).toSet();
    if (!roles.add(_string(probe['role'])) ||
        fields.length != names.length ||
        fields.toSet().length != names.length ||
        !names.containsAll(fields)) {
      throw const FormatException('Every original role must retain all17.');
    }
  }
  if (probes.isEmpty) {
    throw const FormatException('Missing original probes.');
  }
  final entry = MatrixEntry.fromJson(value);
  if (!_same(entry.toJson(), value) ||
      !entry.variant.startsWith(docsScenePrefix)) {
    throw const FormatException('Expected a full original docs descriptor.');
  }
  return entry;
}

Map<String, Object?> _scene(Object? value) {
  final v = _freeze(_object(value));
  final tag = _string(v['tag']);
  _dispatch(tag);
  _keys(v, {
    'tag',
    'attributes',
    'selections',
    'origins',
    'anatomyParts',
    if (tag == 'Card') ...{
      'cardBody',
      'cardIndex',
      'captureUnit',
      'nativeCardAttributes',
      'nativeCardBody',
    },
    if (tag == 'Anatomy') 'anatomyBody',
  });
  _strings(v['attributes']);
  final selections = _list(v['selections']);
  if (selections.isEmpty || _list(v['origins']).isEmpty) {
    throw const FormatException('Missing original selections/origins.');
  }
  for (final raw in selections) {
    final s = _object(raw);
    _keys(s, const {'kind', 'component', 'name', 'props', 'label'});
    if (!const {'props', 'demo', 'example'}.contains(s['kind'])) {
      throw const FormatException('Unknown original selection kind.');
    }
    _strings(s['props']);
    for (final name in const ['component', 'name', 'label']) {
      if (s[name] != null && s[name] is! String) {
        throw const FormatException('Invalid original selection text.');
      }
    }
    switch (s['kind']) {
      case 'props':
        _string(s['component']);
        if (s['name'] != null) {
          throw const FormatException('Props selection has a demo name.');
        }
      case 'demo':
        _string(s['name']);
        if (s['component'] != null ||
            _object(s['props']).isNotEmpty ||
            s['label'] != null) {
          throw const FormatException('Demo selection inputs changed.');
        }
      case 'example':
        _string(s['component']);
        _string(s['name']);
        if (_object(s['props']).isNotEmpty || s['label'] != null) {
          throw const FormatException('Example selection inputs changed.');
        }
    }
  }
  _list(v['origins']).forEach(_string);
  for (final part in _list(v['anatomyParts'])) {
    if (part is! String) {
      throw const FormatException('Invalid original anatomy part.');
    }
  }
  if (tag == 'Card') {
    _strings(v['nativeCardAttributes']);
    if (v['nativeCardBody'] is! String) {
      throw const FormatException('Missing original Native Card body.');
    }
    _nodes(v['cardBody']);
  }
  if (tag == 'Anatomy') {
    _nodes(v['anatomyBody']);
  }
  if (!_same(DocsScene.fromJson(v).toJson(), v)) {
    throw const FormatException('Original scene/body cannot be reduced.');
  }
  return v;
}

void _nodes(Object? value) {
  for (final raw in _list(value)) {
    final v = _object(raw);
    if (v.containsKey('text')) {
      _keys(v, const {'text', 'raw'});
      if (v['text'] is! String || v['raw'] is! bool) {
        throw const FormatException('Invalid original text node.');
      }
    } else {
      _keys(v, const {'tag', 'attributes', 'children'});
      _string(v['tag']);
      _strings(v['attributes']);
      if (v['children'] != null) {
        _nodes(v['children']);
      }
    }
  }
}

Map<String, Object?> _dispatch(String tag) => switch (tag) {
  'Playground' => {
    'flutter': 'renderFlutterScene/_PlaygroundFrame',
    'web': 'renderWebScene/buildWebPlaygroundView',
    'bodyScope': 'original-selection-and-distinct-documentation-controls',
  },
  'Preview' => {
    'flutter': 'renderFlutterScene/DocsStage',
    'web': 'renderWebScene/buildWebDocsStage',
    'bodyScope': 'whole-original-selection-return',
  },
  'VariantRow' => {
    'flutter': 'renderFlutterScene/DocsStage(compact)',
    'web': 'renderWebScene/buildWebDocsStage(compact)',
    'bodyScope': 'whole-original-compact-selection-return',
  },
  'Anatomy' => {
    'flutter': 'renderFlutterScene/DocsStage',
    'web': 'renderWebScene/buildWebDocsAnatomy',
    'bodyScope': 'original-target-and-retained-annotation-body',
  },
  'SizeSpec' => {
    'flutter': 'renderFlutterScene/FlutterDocsSizeSpec',
    'web': 'renderWebScene/buildWebSizeSpec',
    'bodyScope': 'all-original-size-selections-captions-and-table',
  },
  'Card' => {
    'flutter': 'renderFlutterScene/buildFlutterDocsCardScene',
    'web': 'renderWebScene/buildWebStandaloneDocsCard',
    'bodyScope': 'whole-card-with-original-platform-body-representations',
  },
  _ => throw const FormatException('Unknown original DocsScene tag.'),
};

Map<String, Object?> _input(Object? value) {
  final v = _object(value);
  _keys(v, const {'sha256', 'bytes'});
  _hash(_string(v['sha256']));
  _length(_integer(v['bytes']));
  return v;
}

Map<String, Object?> _object(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('Expected a string-keyed object.');
  }
  return Map<String, Object?>.from(value);
}

Map<String, Object?> _freeze(Map<String, Object?> value) {
  Object? freeze(Object? v) => switch (v) {
    Map<Object?, Object?>() => Map<String, Object?>.unmodifiable(
      _object(v).map((k, v) => MapEntry(k, freeze(v))),
    ),
    List<Object?>() => List<Object?>.unmodifiable(v.map(freeze)),
    null || String() || bool() || num() => v,
    _ => throw const FormatException('Expected literal JSON metadata.'),
  };
  docsSurfaceJsonSha256(value);
  return freeze(value)! as Map<String, Object?>;
}

bool _same(Object? a, Object? b) =>
    docsSurfaceJsonSha256(a) == docsSurfaceJsonSha256(b);

List<Object?> _list(Object? value) {
  if (value is! List) {
    throw const FormatException('Expected a list.');
  }
  return List<Object?>.from(value);
}

void _strings(Object? value) {
  final v = _object(value);
  if (v.keys.any((k) => k.isEmpty) || v.values.any((v) => v is! String)) {
    throw const FormatException('Expected original string attributes.');
  }
}

String _string(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Expected nonempty metadata text.');
  }
  return value;
}

int _integer(Object? value) {
  if (value is! int) {
    throw const FormatException('Expected an integer.');
  }
  return value;
}

void _length(int value) {
  if (value <= 0 || value > 9007199254740991) {
    throw const FormatException('Invalid raw byte length.');
  }
}

void _hash(String value) {
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(value)) {
    throw const FormatException('Invalid literal SHA256.');
  }
}

void _slug(String value) {
  if (!RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$').hasMatch(value)) {
    throw const FormatException('Invalid original component slug.');
  }
}

/// Validates an input path before file access; creates no source reference.
void validateDocsSceneBodyRepoPath(String value) {
  if (RegExp(r'[\x00-\x1f\x7f]').hasMatch(value) ||
      value.contains(r'\') ||
      value.startsWith('/') ||
      value.split('/').any((s) => s.isEmpty || s == '.' || s == '..') ||
      RegExp('^[A-Za-z]:').hasMatch(value)) {
    throw const FormatException('Expected a portable repository file path.');
  }
}

void _keys(Map<String, Object?> value, Set<String> expected) {
  if (value.length != expected.length ||
      !value.keys.toSet().containsAll(expected)) {
    throw const FormatException('Unknown or missing closed metadata field.');
  }
}

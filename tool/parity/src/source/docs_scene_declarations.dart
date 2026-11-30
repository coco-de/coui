import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Ordered original declaration/factory inputs for Anatomy value authority.
/// Observer/test implementation files are authenticated by capture preflight,
/// rather than being unrelated quantity premises in this declaration closure.
const kDocsAnatomyDeclarationSources = <String>[
  'docs_core/lib/previews/flutter_registry.dart',
  'docs_core/lib/internal/preview/scene_file.dart',
  'docs_core/lib/internal/preview/scenes.dart',
  'docs_core/lib/internal/preview/selection.dart',
  'docs_core/lib/internal/preview/native_docs_tag.dart',
  'docs_core/lib/internal/preview/flutter_scene.dart',
  'docs_core/lib/internal/preview/flutter_stage.dart',
  'docs_core/lib/internal/preview/flutter_selection.dart',
  'tool/parity/src/manifest/parity_manifest.dart',
  'tool/parity/src/manifest/variant_registry.dart',
  'tool/parity/src/manifest/capture_probes.dart',
];

/// A frozen value book from the original parser, not a live scene publisher.
/// Loading and lookup never resolve a scene or invoke a preview/build/style.
class DocsSceneDeclarations {
  DocsSceneDeclarations._({
    required Directory sourceRoot,
    required Map<String, Object?> perKey,
    required Map<String, Object?> sceneInputs,
    required Map<String, Map<String, Object?>> gitRows,
    required String contractSha256,
    required String allGitSha256,
    required String manifestSha256,
  }) : _sourceRoot = sourceRoot,
       _perKey = perKey,
       _sceneInputs = sceneInputs,
       _gitRows = gitRows,
       _contractSha256 = contractSha256,
       _allGitSha256 = allGitSha256,
       _manifestSha256 = manifestSha256;

  factory DocsSceneDeclarations.load({
    required Directory sourceRoot,
    required File manifestFile,
    required File declarationsFile,
  }) {
    final contractBytes = declarationsFile.readAsBytesSync();
    final contract = _object(jsonDecode(utf8.decode(contractBytes)));
    if (contract['schemaVersion'] is! int || contract['schemaVersion'] != 1) {
      throw const FormatException(
        'Unsupported original scene declaration book',
      );
    }
    final manifestBytes = manifestFile.readAsBytesSync();
    final manifestSha = _digest(manifestBytes);
    final expectedManifest = _object(contract['expectedDefaultManifest']);
    if (expectedManifest['sha256'] != manifestSha ||
        expectedManifest['bytes'] != manifestBytes.length) {
      throw const FormatException(
        'Declaration book belongs to another manifest',
      );
    }
    final manifest = _object(jsonDecode(utf8.decode(manifestBytes)));
    final entries = _array(manifest['entries']);
    final allKeys = _array(contract['allKeys']);
    final perKey = _object(contract['perKey']);
    final inputs = _object(contract['sceneInputs']);
    final ordered = <String>[];
    final uniqueKeys = <String>{};
    final usedInputs = <String>{};
    for (final (ordinal, value) in entries.indexed) {
      final entry = _object(value);
      final key = entry['key'];
      if (key is! String || key.isEmpty || !uniqueKeys.add(key)) {
        throw const FormatException('Manifest keys must be unique strings');
      }
      ordered.add(key);
      final row = _object(perKey[key]);
      if (row['manifestOrdinal'] is! int ||
          row['manifestOrdinal'] != ordinal ||
          row['key'] != key ||
          row['component'] != entry['component'] ||
          row['sceneReference'] != entry['variant'] ||
          row['theme'] != entry['theme'] ||
          row['surfaceStyle'] != entry['surfaceStyle']) {
        throw const FormatException(
          'Every ordered declaration must match entry',
        );
      }
      final probes = _array(entry['probes']);
      final roots = probes
          .map(_object)
          .where((probe) => probe['role'] == 'root');
      if (roots.length != 1 ||
          jsonEncode(row['sourceTuple']) !=
              jsonEncode(roots.single['boxObservationSource'])) {
        throw const FormatException('Declaration source tuple changed');
      }
      final input = _object(inputs[row['inputKey']]);
      final scene = _object(input['originalSceneJSON']);
      final identity = input['originalIdentityJSON'];
      final identityValue = Map<String, Object?>.of(scene)..remove('origins');
      if (row['inputKey'] is! String ||
          row['tag'] is! String ||
          !const {
            'Playground',
            'Preview',
            'VariantRow',
            'Card',
            'SizeSpec',
            'Anatomy',
          }.contains(row['tag']) ||
          row['tag'] != input['tag'] ||
          scene['tag'] != input['tag'] ||
          input['component'] != entry['component'] ||
          input['sceneReference'] != entry['variant'] ||
          input['inputKey'] != row['inputKey'] ||
          row['inputKey'] != '${entry['component']}/${entry['variant']}' ||
          row['sourceLogicalPath'] != input['sourceLogicalPath'] ||
          identity is! String ||
          identity != jsonEncode(identityValue) ||
          row['originalIdentityJSONSHA256'] != _digest(utf8.encode(identity))) {
        throw const FormatException('Original resolved scene input changed');
      }
      usedInputs.add(row['inputKey']! as String);
    }
    if (jsonEncode(ordered) != jsonEncode(allKeys) ||
        perKey.length != ordered.length ||
        !ordered.every(perKey.containsKey) ||
        inputs.length != usedInputs.length ||
        !usedInputs.every(inputs.containsKey)) {
      throw const FormatException('Whole manifest declaration roster required');
    }
    final gitRef = _object(contract['allGitSourceBook']);
    final gitBytes = File(gitRef['path']! as String).readAsBytesSync();
    if (_digest(gitBytes) != gitRef['sha256'] ||
        gitBytes.length != gitRef['bytes']) {
      throw const FormatException('Original whole Git book changed');
    }
    final git = _object(jsonDecode(utf8.decode(gitBytes)));
    if (git['sourceHead'] != contract['sourceHead'] ||
        git['sourceTree'] != contract['sourceTree']) {
      throw const FormatException('Declaration and Git source epochs differ');
    }
    final gitRows = <String, Map<String, Object?>>{};
    for (final value in _array(git['rows'])) {
      final row = _object(value);
      final path = row['path'];
      if (path is! String || path.isEmpty || gitRows.containsKey(path)) {
        throw const FormatException('Whole Git source rows must be unique');
      }
      gitRows[path] = row;
    }
    final result = DocsSceneDeclarations._(
      sourceRoot: sourceRoot,
      perKey: perKey,
      sceneInputs: inputs,
      gitRows: gitRows,
      contractSha256: _digest(contractBytes),
      allGitSha256: _digest(gitBytes),
      manifestSha256: manifestSha,
    );
    kDocsAnatomyDeclarationSources.forEach(result._sourceRow);
    return result;
  }

  final Directory _sourceRoot;
  final Map<String, Object?> _perKey;
  final Map<String, Object?> _sceneInputs;
  final Map<String, Map<String, Object?>> _gitRows;
  final String _contractSha256;
  final String _allGitSha256;
  final String _manifestSha256;

  String tagFor({
    required String entryKey,
    required String component,
    required String reference,
  }) => _entry(entryKey, component, reference)['tag']! as String;

  Map<String, String> anatomyAuthority({
    required String entryKey,
    required String component,
    required String reference,
  }) {
    final row = _entry(entryKey, component, reference);
    if (row['tag'] != 'Anatomy') {
      throw const FormatException(
        'Only the declared Anatomy value is supported',
      );
    }
    final input = _object(_sceneInputs[row['inputKey']]);
    final documentPath = input['sourceLogicalPath'];
    if (!RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$').hasMatch(component) ||
        documentPath != 'docs_core/content/components/$component.md') {
      throw const FormatException('Original document path changed');
    }
    final documentRow = _sourceRow(documentPath! as String);
    final closureRows = [
      for (final path in kDocsAnatomyDeclarationSources) _sourceRow(path),
      documentRow,
    ];
    // This exact ordered JSON serialization is also the decoder contract.
    // Complete capture Git/SDK/code provenance remains a separate preflight.
    final closure = {
      'declarationContractSHA256': _contractSha256,
      'allGitSourceBookSHA256': _allGitSha256,
      'sourceRows': closureRows,
    };
    return Map.unmodifiable({
      'component': component,
      'reference': reference,
      'tag': 'Anatomy',
      'documentPath': '${_sourceRoot.absolute.path}/$documentPath',
      'documentSha256': documentRow['sha256']! as String,
      'sourceClosureSha256': _digest(utf8.encode(jsonEncode(closure))),
      'manifestSha256': _manifestSha256,
      'sceneValueSha256': _digest(
        utf8.encode(input['originalIdentityJSON']! as String),
      ),
    });
  }

  Map<String, Object?> _entry(
    String key,
    String component,
    String reference,
  ) {
    final row = _object(_perKey[key]);
    if (row['key'] != key ||
        row['component'] != component ||
        row['sceneReference'] != reference ||
        row['tag'] is! String) {
      throw const FormatException(
        'No exact original declaration for operation',
      );
    }
    return row;
  }

  Map<String, Object?> _sourceRow(String logical) {
    if (logical.startsWith('/') || logical.split('/').contains('..')) {
      throw const FormatException('Only original logical source paths allowed');
    }
    final declared = _gitRows[logical];
    final file = File('${_sourceRoot.path}/$logical');
    if (declared == null ||
        declared['gitMode'] != '100644' ||
        FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file) {
      throw const FormatException(
        'Missing original ordinary declaration source',
      );
    }
    final bytes = file.readAsBytesSync();
    final mode = '0o${(file.statSync().mode & 0xfff).toRadixString(8)}';
    final gitBlob = sha1.convert([
      ...utf8.encode('blob ${bytes.length}\u0000'),
      ...bytes,
    ]).toString();
    if (_digest(bytes) != declared['sha256'] ||
        bytes.length != declared['bytes'] ||
        mode != declared['mode'] ||
        gitBlob != declared['gitBlobSHA1']) {
      throw FormatException(
        'Current original declaration source changed: $logical',
      );
    }
    return {
      'path': logical,
      'gitMode': declared['gitMode'],
      'gitBlobSHA1': declared['gitBlobSHA1'],
      'sha256': declared['sha256'],
      'bytes': declared['bytes'],
      'mode': declared['mode'],
    };
  }
}

Map<String, Object?> _object(Object? value) {
  if (value is! Map<String, Object?>) {
    throw const FormatException('A typed declaration object is required');
  }
  return value;
}

List<Object?> _array(Object? value) {
  if (value is! List<Object?>) {
    throw const FormatException('A complete declaration list is required');
  }
  return value;
}

String _digest(List<int> bytes) => sha256.convert(bytes).toString();

// Internal correlation/export only. Capture owners retain their own guards.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:coui_web/coui_web.dart' show CoreSurfaceStyleId;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:path/path.dart' as p;

import '../baseline/artifact_name.dart';
import '../baseline/parity_platform.dart';
import '../diff/comparator.dart';
import '../model/box_observation_source_spec.dart';
import '../model/capture_body.dart';
import '../model/docs_surface_capture_request.dart'
    show docsSurfaceBytesSha256, docsSurfaceJsonSha256;
import '../model/matrix_entry.dart';
import '../model/parity_theme.dart';
import '../model/property_field.dart';
import 'entry_loader.dart';

/// Data selection only. Callers supply the pinned full original manifest and
/// current readDocsScenes('button') results, never replicas of normal bodies.
DocsSceneFramePairPlan prepareDocsSceneFramePairPlan({
  required Map<String, Object?> manifest,
  required List<DocsScene> buttonScenes,
}) {
  final rows = (manifest['entries']! as List).cast<Map<String, Object?>>();
  if (rows.length != 20370 ||
      rows.where((row) => row['surfaceStyle'] == 'defaultStyle').length !=
          4074) {
    throw const FormatException('Original full/default manifest required.');
  }
  final entries = <MatrixEntry>[];
  for (final row in rows) {
    final entry = MatrixEntry.fromJson(row);
    if (docsSurfaceJsonSha256(entry.toJson()) != docsSurfaceJsonSha256(row) ||
        entry.probes.isEmpty ||
        entry.probes.map((probe) => probe.role).toSet().length !=
            entry.probes.length ||
        entry.probes.any(
          (probe) =>
              probe.fields.length != PropertyField.all.length ||
              !probe.fields.containsAll(PropertyField.all),
        )) {
      throw const FormatException('Original descriptors/17 order changed.');
    }
    entries.add(entry);
  }
  final selected = <MatrixEntry>[];
  final scenes = <String, DocsScene>{};
  for (final tag in DocsSceneFramePairPlan._tags) {
    final matches = buttonScenes
        .where(
          (scene) =>
              scene.tag == tag &&
              switch (tag) {
                'Anatomy' => scene.attributes['demo'] == 'button/anatomy',
                'VariantRow' =>
                  scene.attributes['component'] == 'button' &&
                      scene.attributes['name'] == 'primary',
                'Card' =>
                  scene.attributes['component'] == 'button' &&
                      scene.attributes['title'] == 'rectangle',
                _ => scene.attributes['component'] == 'button',
              },
        )
        .toList();
    if (matches.length != 1) {
      throw StateError('Missing or ambiguous original Button $tag.');
    }
    final scene = matches.single;
    final key = 'button-${scene.reference}-light-defaultStyle';
    final matching = entries.where((entry) => entry.key == key).toList();
    if (matching.length != 1 || matching.single.probes.length != 1) {
      throw StateError('One complete original root descriptor is required.');
    }
    selected.add(matching.single);
    scenes[scene.reference] = scene;
  }
  return DocsSceneFramePairPlan(
    originalEntries: entries,
    cases: selected,
    scenesByVariant: scenes,
  );
}

/// The initial normal-capture profile is light/defaultStyle, one of each tag.
/// This does not select source scenes or grant source/owner/pair authority.
final class DocsSceneFramePairPlan {
  DocsSceneFramePairPlan({
    required List<MatrixEntry> originalEntries,
    required List<MatrixEntry> cases,
    required Map<String, DocsScene> scenesByVariant,
  }) : originalEntries = List.unmodifiable(originalEntries) {
    final byKey = <String, MatrixEntry>{};
    for (final entry in originalEntries) {
      if (byKey.containsKey(entry.key)) {
        throw ArgumentError('Duplicate original entry: ${entry.key}');
      }
      byKey[entry.key] = entry;
    }
    if (cases.length != _tags.length) {
      throw ArgumentError('The plan requires all six predeclared cases.');
    }
    final selected = <DocsSceneFramePairCase>[];
    for (final (index, entry) in cases.indexed) {
      if (!identical(byKey[entry.key], entry) ||
          entry.theme != ParityTheme.light ||
          entry.surfaceStyle != CoreSurfaceStyleId.defaultStyle ||
          entry.key.contains('/') ||
          entry.key.contains(r'\')) {
        throw ArgumentError('Not an original light/defaultStyle case.');
      }
      final scene = scenesByVariant[entry.variant];
      if (scene == null ||
          scene.reference != entry.variant ||
          scene.tag != _tags[index]) {
        throw ArgumentError('Scene reference/tag/order mismatch.');
      }
      final roots = entry.probes.where((probe) => probe.role == 'root');
      if (roots.length != 1) {
        throw ArgumentError('The original case requires one root probe.');
      }
      final root = roots.single;
      if (root.fields.length != PropertyField.all.length ||
          !root.fields.containsAll(PropertyField.all) ||
          root.boxObservationSource != _unitFor(scene.tag)) {
        throw ArgumentError('Original root fields/logical unit mismatch.');
      }
      selected.add(DocsSceneFramePairCase._(entry, scene));
    }
    this.cases = List.unmodifiable(selected);
  }

  static const List<String> _tags = [
    'Preview',
    'Anatomy',
    'VariantRow',
    'Playground',
    'SizeSpec',
    'Card',
  ];

  /// The full supplied manifest stays in its original order, unmodified.
  final List<MatrixEntry> originalEntries;
  late final List<DocsSceneFramePairCase> cases;

  /// Copies a successful, already guarded normal capture without re-encoding.
  /// [entryKey]/[probeRole] are correlation, not observations from the PNG.
  /// The driver keeps fixtureMismatch/failed capture results and must not
  /// export those as successful captures. No proof flag is changed here.
  File exportOriginalPng({
    required DocsSceneFramePairCase originalCase,
    required ParityPlatform platform,
    required String entryKey,
    required String probeRole,
    required String actualSceneTag,
    required String actualLogicalUnitId,
    required Uint8List pngBytes,
    required Directory capturedDir,
  }) {
    _requireCase(originalCase);
    if (entryKey != originalCase.originalEntry.key ||
        probeRole != originalCase.probeRole ||
        actualSceneTag != originalCase.sceneTag ||
        actualLogicalUnitId != originalCase.logicalUnitId) {
      throw ArgumentError('Capture/case correlation mismatch.');
    }
    if (pngBytes.isEmpty) {
      throw const FormatException('The original PNG is empty.');
    }
    final file = _file(capturedDir, originalCase, platform);
    final originalBytes = Uint8List.fromList(pngBytes);
    file
      ..createSync(exclusive: true)
      ..writeAsBytesSync(originalBytes, flush: true);
    return file;
  }

  /// Pixel-only diagnostics, after both final producer indices accept all six.
  /// Indices are retained run results, not source/owner/pair capabilities.
  /// Root still verifies each actual producer EOF0 separately.
  List<ComparisonResult> compareExportedPixels({
    required Directory capturedDir,
    required File flutterProducerIndex,
    required File webProducerIndex,
  }) {
    for (final originalCase in cases) {
      _requireCase(originalCase);
    }
    final flutter = _readProducerIndex(flutterProducerIndex);
    final web = _readProducerIndex(webProducerIndex);
    for (final key in ['sourceHead', 'sourceTree', 'manifestSHA256']) {
      if (flutter.data[key] != web.data[key]) {
        throw const InfraFailure('Producer source/manifest epochs differ.');
      }
    }
    final flutterPngs = _requireProducerIndex(
      flutter.data,
      .flutter,
      capturedDir,
    );
    final webPngs = _requireProducerIndex(web.data, .web, capturedDir);
    final pairs = <(DocsSceneFramePairCase, Uint8List, Uint8List)>[];
    for (final (index, originalCase) in cases.indexed) {
      Uint8List read(({File file, int bytes, String sha256}) declared) {
        if (FileSystemEntity.typeSync(
              declared.file.path,
              followLinks: false,
            ) !=
            FileSystemEntityType.file) {
          throw const InfraFailure('The original regular PNG is required.');
        }
        final bytes = readCapturedPng(declared.file);
        if (bytes.length != declared.bytes ||
            docsSurfaceBytesSha256(bytes) != declared.sha256) {
          throw const InfraFailure('PNG differs from final producer index.');
        }
        return bytes;
      }

      pairs.add((originalCase, read(flutterPngs[index]), read(webPngs[index])));
    }
    if (docsSurfaceBytesSha256(flutterProducerIndex.readAsBytesSync()) !=
            flutter.sha256 ||
        docsSurfaceBytesSha256(webProducerIndex.readAsBytesSync()) !=
            web.sha256) {
      throw const InfraFailure('Final producer index changed while loading.');
    }
    return List.unmodifiable([
      for (final (originalCase, flutterPng, webPng) in pairs)
        compareEntry(
          key: originalCase.originalEntry.key,
          probeRole: originalCase.probeRole,
          signal: .pixel,
          flutterPng: flutterPng,
          webPng: webPng,
          pixelModes: const {.parity},
        ),
    ]);
  }

  ({Map<String, Object?> data, String sha256}) _readProducerIndex(File file) {
    if (!p.isAbsolute(file.path) ||
        p.basename(file.path) != 'index.json' ||
        FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file) {
      throw const InfraFailure('The final producer index.json is required.');
    }
    final bytes = file.readAsBytesSync();
    final Object? decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map<String, Object?>) {
      throw const InfraFailure('Malformed final producer index.');
    }
    return (data: decoded, sha256: docsSurfaceBytesSha256(bytes));
  }

  List<({File file, int bytes, String sha256})> _requireProducerIndex(
    Map<String, Object?> data,
    ParityPlatform platform,
    Directory capturedDir,
  ) {
    bool noErrors(Object? value) => value is List && value.isEmpty;
    bool unproved(Map<Object?, Object?> value) => _unprovedGateKeys.every(
      (key) => value[key] == false,
    );
    final declarations = [
      for (final originalCase in cases)
        {
          'descriptor': originalCase.originalEntry.toJson(),
          'scene': originalCase.originalScene.toJson(),
          'probeRole': originalCase.probeRole,
          'logicalUnitId': originalCase.logicalUnitId,
        },
    ];
    if (!data.containsKey('failure') ||
        data['failure'] != null ||
        !noErrors(data['cleanupErrors']) ||
        !unproved(data) ||
        data['cancelWriteFailure'] != null ||
        data['entryKeysAndProbeRolesAreCorrelationOnly'] != true ||
        data['manifestEntries'] != originalEntries.length ||
        docsSurfaceJsonSha256(data['predeclaredCases']) !=
            docsSurfaceJsonSha256(declarations) ||
        !RegExp(r'^[0-9a-f]{40}$').hasMatch('${data['sourceHead']}') ||
        !RegExp(r'^[0-9a-f]{40}$').hasMatch('${data['sourceTree']}') ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch('${data['manifestSHA256']}')) {
      throw const InfraFailure('Failed/incomplete/foreign producer index.');
    }
    final native = platform == ParityPlatform.flutter;
    final rows = data[native ? 'captures' : 'records'];
    if (rows is! List ||
        rows.length != cases.length ||
        data[native ? 'completedLocalPngs' : 'exportedWebPngCount'] !=
            cases.length) {
      throw const InfraFailure('Both producers must accept all six cases.');
    }
    final result = <({File file, int bytes, String sha256})>[];
    for (final (index, originalCase) in cases.indexed) {
      final row = rows[index];
      if (row is! Map<String, Object?> ||
          row['entryKey'] != originalCase.originalEntry.key ||
          row['probeRole'] != originalCase.probeRole ||
          row['sceneTag'] != originalCase.sceneTag ||
          row['logicalUnitId'] != originalCase.logicalUnitId ||
          !row.containsKey('failure') ||
          row['failure'] != null ||
          !noErrors(row['cleanupErrors']) ||
          !unproved(row) ||
          (native ? row['completed'] != true : row['status'] != 'exported')) {
        throw const InfraFailure(
          'A producer case failed or was not attempted.',
        );
      }
      if (native) {
        final history = row['history'];
        final facts = row['facts'];
        if (row['frameClosed'] != true ||
            row['postExportCurrentObserved'] != true ||
            history is! Map<String, Object?> ||
            history['attempted'] != true ||
            history['completed'] != true ||
            history['retired'] != true ||
            !history.containsKey('failure') ||
            history['failure'] != null ||
            facts is! Map<String, Object?> ||
            facts['sceneTag'] != originalCase.sceneTag ||
            facts['logicalUnitId'] != originalCase.logicalUnitId) {
          throw const InfraFailure('Native final currentness/close failed.');
        }
      }
      final file = _file(capturedDir, originalCase, platform);
      final path = row[native ? 'png' : 'exportedPNG'];
      final bytes = row[native ? 'pngBytes' : 'bytes'];
      final sha256 = row[native ? 'pngSHA256' : 'sha256'];
      if (path is! String ||
          !p.isAbsolute(path) ||
          !p.equals(path, file.path) ||
          bytes is! int ||
          bytes <= 0 ||
          sha256 is! String ||
          !RegExp(r'^[0-9a-f]{64}$').hasMatch(sha256)) {
        throw const InfraFailure('Original canonical PNG declaration differs.');
      }
      result.add((file: file, bytes: bytes, sha256: sha256));
    }
    return result;
  }

  static const Set<String> _unprovedGateKeys = {
    'sourceAuthenticated',
    'sharedCaseAuthenticated',
    'sharedFrameProved',
    'constraintCorrespondenceProved',
    'textScaleEquivalenceProved',
    'cropCorrespondenceProved',
    'wholePaintExtentProved',
    'pairEligible',
  };

  void _requireCase(DocsSceneFramePairCase originalCase) {
    if (!cases.any((candidate) => identical(candidate, originalCase))) {
      throw ArgumentError('This case belongs to a different plan.');
    }
    originalCase._requireUnchanged();
  }

  File _file(
    Directory capturedDir,
    DocsSceneFramePairCase originalCase,
    ParityPlatform platform,
  ) {
    if (!p.isAbsolute(capturedDir.path) ||
        FileSystemEntity.typeSync(capturedDir.path, followLinks: false) !=
            FileSystemEntityType.directory) {
      throw ArgumentError('An existing absolute output directory is required.');
    }
    return File(
      p.join(
        capturedDir.path,
        ArtifactName(
          key: pixelArtifactKey(
            originalCase.originalEntry.key,
            originalCase.probeRole,
          ),
          platform: platform,
          signal: .pixel,
        ).fileName,
      ),
    );
  }

  static BoxObservationSourceSpec _unitFor(String tag) => switch (tag) {
    'Preview' ||
    'Anatomy' ||
    'VariantRow' => BoxObservationSourceSpec.docsStage,
    'Playground' => BoxObservationSourceSpec.docsPlayground,
    'SizeSpec' => BoxObservationSourceSpec.docsSizePreview,
    'Card' => BoxObservationSourceSpec.wholeDocCard,
    _ => throw ArgumentError('Unsupported documentation tag: $tag'),
  };
}

/// Retains the original local data objects; it is not a capture capability.
final class DocsSceneFramePairCase {
  DocsSceneFramePairCase._(this.originalEntry, this.originalScene)
    : _entryJson = jsonEncode(originalEntry.toJson()),
      _sceneJson = jsonEncode(originalScene.toJson());

  final MatrixEntry originalEntry;
  final DocsScene originalScene;
  final String _entryJson;
  final String _sceneJson;

  String get probeRole => 'root';
  String get sceneTag => originalScene.tag;
  String get logicalUnitId =>
      DocsSceneFramePairPlan._unitFor(sceneTag).logicalUnitId;

  void _requireUnchanged() {
    if (jsonEncode(originalEntry.toJson()) != _entryJson ||
        jsonEncode(originalScene.toJson()) != _sceneJson) {
      throw StateError('The retained case/scene declaration changed.');
    }
  }
}

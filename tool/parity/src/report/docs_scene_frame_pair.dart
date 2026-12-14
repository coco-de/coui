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
import '../model/matrix_entry.dart';
import '../model/parity_theme.dart';
import '../model/property_field.dart';
import 'entry_loader.dart';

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

  /// Pixel-only diagnostics using the existing comparator and thresholds.
  /// Loads every original pair before comparison; there is no passing subset.
  /// No properties, baseline promotion, resizing or pair eligibility is added.
  List<ComparisonResult> compareExportedPixels({
    required Directory capturedDir,
  }) {
    final pairs = <(DocsSceneFramePairCase, Uint8List, Uint8List)>[];
    for (final originalCase in cases) {
      _requireCase(originalCase);
      pairs.add((
        originalCase,
        readCapturedPng(_file(capturedDir, originalCase, .flutter)),
        readCapturedPng(_file(capturedDir, originalCase, .web)),
      ));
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

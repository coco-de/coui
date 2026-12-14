/// Data-only input preparation and integrity checks for a separately completed
/// normal Jaspr/Flutter build. Nothing here starts a compiler or rebuilds it.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:path/path.dart' as p;

import '../model/capture_surface.dart';
import '../model/docs_surface_capture_request.dart';
import '../report/docs_scene_frame_pair.dart';

const String kNormalPlaygroundServerEntry =
    'lib/parity/normal_playground_capture.server.dart';
const String kNormalPlaygroundClientBundle =
    'normal_playground_capture.client.dart.js';
const Map<String, bool> _kUnproved = {
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
};

/// Reuses the original full six-case selection. Only its Playground case is
/// handed to the distinct normal route; the other five are never substituted.
File prepareNormalPlaygroundBuildInput({
  required Directory sourceRoot,
  required File manifest,
  required String manifestSHA256,
  required String sourceHead,
  required String sourceTree,
  required File output,
}) {
  if (!p.isAbsolute(sourceRoot.path) ||
      !RegExp(r'^[0-9a-f]{40}$').hasMatch(sourceHead) ||
      !RegExp(r'^[0-9a-f]{40}$').hasMatch(sourceTree) ||
      sha256.convert(manifest.readAsBytesSync()).toString() != manifestSHA256) {
    throw StateError(
      'The explicit original source/manifest input is required.',
    );
  }
  const logical = 'docs_core/content/components/button.md';
  final file = File(p.join(sourceRoot.path, logical));
  _regular(file);
  final markdown = file.readAsStringSync();
  final scenes = visibleDocsScenes(markdown, sourcePath: logical);
  final plan = prepareDocsSceneFramePairPlan(
    manifest: (jsonDecode(manifest.readAsStringSync()) as Map).cast(),
    buttonScenes: scenes,
  );
  final original = plan.cases.singleWhere(
    (value) => value.sceneTag == 'Playground',
  );
  final payload = {
    'entryKey': original.originalEntry.key,
    'probeRole': original.probeRole,
    'descriptor': original.originalEntry.toJson(),
    'scene': original.originalScene.toJson(),
    'manifestSHA256': manifestSHA256,
    'manifestEntries': plan.originalEntries.length,
    'sourceRoot': sourceRoot.absolute.path,
    'sourceHead': sourceHead,
    'sourceTree': sourceTree,
    'sourcePath': logical,
    'sourceFile': file.absolute.path,
    'markdown': markdown,
    'markdownSHA256': sha256.convert(file.readAsBytesSync()).toString(),
    'captureAvailableWidthPx': kCaptureAvailableWidthPx,
    'entryKeysAndProbeRolesAreCorrelationOnly': true,
    ..._kUnproved,
  };
  if (FileSystemEntity.typeSync(output.path, followLinks: false) !=
          FileSystemEntityType.notFound ||
      p.isWithin(sourceRoot.path, output.absolute.path)) {
    throw StateError('A fresh external build-input path is required.');
  }
  output
    ..createSync(exclusive: true)
    ..writeAsStringSync(jsonEncode(payload), flush: true);
  return output;
}

/// Seal a completed serving directory, after the normal deployment asset merge
/// if it was needed. Original build files are only read, never rewritten.
File indexCompletedNormalPlaygroundBundle({
  required Directory directory,
  required Directory buildControl,
  required File originalInput,
  required File output,
}) {
  final input = _json(originalInput);
  _requireClosedBuild(
    buildControl,
    input,
    originalInput: originalInput,
    servingDirectory: directory,
  );
  final files = <Map<String, Object?>>[];
  for (final entity in directory.listSync(
    recursive: true,
    followLinks: false,
  )) {
    if (entity is Directory) continue;
    if (entity is! File) {
      throw StateError('A regular original build asset is required.');
    }
    _regular(entity);
    files.add({
      'path': p.relative(entity.path, from: directory.path),
      ..._fingerprint(entity),
    });
  }
  files.sort((a, b) => (a['path']! as String).compareTo(b['path']! as String));
  _requireAssetBoundary(directory, files);
  if (p.isWithin(directory.path, output.absolute.path) ||
      p.isWithin(input['sourceRoot']! as String, output.absolute.path) ||
      FileSystemEntity.typeSync(output.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
    throw StateError('A fresh external build-index path is required.');
  }
  output
    ..createSync(exclusive: true)
    ..writeAsStringSync(
      jsonEncode({
        'route': 'normal-docs-playground-embedded-bundle-v1',
        'sourceHead': input['sourceHead'],
        'sourceTree': input['sourceTree'],
        'originalInput': {
          'path': originalInput.absolute.path,
          ..._fingerprint(originalInput),
        },
        'buildControl': buildControl.absolute.path,
        'buildControlRefs': {
          for (final name in [
            'config.ACTUAL-GO.json',
            'START.runner.json',
            'EOF.runner.json',
            'EOF.official.json',
          ])
            name: _fingerprint(File(p.join(buildControl.path, name))),
        },
        'files': files,
        'externalNetworkResourcesQualified': false,
        ..._kUnproved,
      }),
      flush: true,
    );
  return output;
}

final class CompletedNormalPlaygroundBundle {
  CompletedNormalPlaygroundBundle._(
    this.directory,
    this.index,
    this.data,
    this.input,
  ) : _indexSHA = sha256.convert(index.readAsBytesSync()).toString(),
      _dataJson = jsonEncode(data),
      _inputJson = jsonEncode(input);
  factory CompletedNormalPlaygroundBundle.open({
    required Directory directory,
    required File index,
  }) {
    _regular(index);
    final data = _json(index);
    if (data['route'] != 'normal-docs-playground-embedded-bundle-v1' ||
        _kUnproved.keys.any((key) => data[key] != false)) {
      throw StateError('The distinct original embedded build is required.');
    }
    final inputRef = (data['originalInput']! as Map).cast<String, Object?>();
    final inputFile = File(inputRef['path']! as String);
    _requireFingerprint(inputFile, inputRef);
    final input = _json(inputFile);
    return CompletedNormalPlaygroundBundle._(
      directory,
      index,
      data,
      input,
    )..requireCurrent();
  }
  final Directory directory;
  final File index;
  final Map<String, Object?> data;
  final Map<String, Object?> input;
  final String _indexSHA;
  final String _dataJson;
  final String _inputJson;

  void _requireInputCurrent() {
    _regular(index);
    if (jsonEncode(data) != _dataJson ||
        jsonEncode(input) != _inputJson ||
        sha256.convert(index.readAsBytesSync()).toString() != _indexSHA ||
        data['sourceHead'] != input['sourceHead'] ||
        data['sourceTree'] != input['sourceTree']) {
      throw StateError('The completed normal build input changed.');
    }
    final ref = (data['originalInput']! as Map).cast<String, Object?>();
    _requireFingerprint(File(ref['path']! as String), ref);
  }

  void requireCurrent() {
    _requireInputCurrent();
    final control = Directory(data['buildControl']! as String);
    final inputRef = (data['originalInput']! as Map).cast<String, Object?>();
    _requireClosedBuild(
      control,
      input,
      originalInput: File(inputRef['path']! as String),
      servingDirectory: directory,
    );
    final refs = (data['buildControlRefs']! as Map).cast<String, Object?>();
    for (final entry in refs.entries) {
      _requireFingerprint(
        File(p.join(control.path, entry.key)),
        (entry.value! as Map).cast(),
      );
    }
    final files = (data['files']! as List)
        .cast<Map<String, Object?>>()
        .map((x) => x.cast<String, Object?>())
        .toList();
    _requireAssetBoundary(directory, files);
    final actual = <String>{};
    for (final entity in directory.listSync(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is Directory) continue;
      if (entity is! File) {
        throw StateError(
          'The original build asset roster contains a link or special file.',
        );
      }
      _regular(entity);
      actual.add(p.relative(entity.path, from: directory.path));
    }
    if (actual.length != files.length ||
        !actual.containsAll(files.map((row) => row['path']! as String))) {
      throw StateError('The original build asset roster changed.');
    }
    for (final row in files) {
      _requireFingerprint(
        File(p.join(directory.path, row['path']! as String)),
        row,
      );
    }
  }

  /// No remote URL, outside path, old artifact, rebuild or response rewriting.
  List<int>? readAsset(String requestPath) {
    // The full directory/control check runs before and after capture. Each
    // response checks the small sealed input/index plus its own original bytes,
    // without rehashing the complete Flutter bundle for every asset request.
    _requireInputCurrent();
    final relative = requestPath == '/'
        ? 'index.html'
        : requestPath.replaceFirst(RegExp('^/'), '');
    if (p.isAbsolute(relative) || p.split(relative).contains('..')) return null;
    final matches = (data['files']! as List).cast<Map<String, Object?>>().where(
      (row) => row['path'] == relative,
    );
    if (matches.length != 1) return null;
    final file = File(p.join(directory.path, relative));
    return _readVerified(file, matches.single.cast());
  }
}

void _requireClosedBuild(
  Directory directory,
  Map<String, Object?> input, {
  required File originalInput,
  required Directory servingDirectory,
}) {
  final config = _json(File(p.join(directory.path, 'config.ACTUAL-GO.json')));
  final start = _json(File(p.join(directory.path, 'START.runner.json')));
  final end = _json(File(p.join(directory.path, 'EOF.runner.json')));
  final official = _json(File(p.join(directory.path, 'EOF.official.json')));
  final sourceRoot = input['sourceRoot'];
  final environment = config['environmentRequiredBeforeInvoke'];
  final pins = config['requiredSourceSHA256'];
  _regular(originalInput);
  if (sourceRoot is! String ||
      !p.isAbsolute(sourceRoot) ||
      config['sourceRoot'] != sourceRoot ||
      environment is! Map<String, Object?> ||
      pins is! Map<String, Object?> ||
      environment['COUI_NORMAL_PLAYGROUND_BUILD_INPUT'] !=
          originalInput.absolute.path ||
      pins[originalInput.absolute.path] !=
          sha256.convert(originalInput.readAsBytesSync()).toString()) {
    throw StateError(
      'The exact input consumed by the normal build is required.',
    );
  }
  final buildSite = p.join(sourceRoot, 'docs_site');
  if (p.normalize(servingDirectory.absolute.path) !=
          p.normalize(p.join(buildSite, 'build', 'jaspr')) ||
      FileSystemEntity.typeSync(servingDirectory.path, followLinks: false) !=
          FileSystemEntityType.directory) {
    throw StateError('The actual normal build output directory is required.');
  }
  if (config['sourceHead'] != input['sourceHead'] ||
      config['sourceTree'] != input['sourceTree'] ||
      end['exitCode'] != 0 ||
      official['exitCode'] != 0 ||
      end['primaryError'] != null ||
      end['postcheckError'] != null ||
      official['TERMRequested'] != false ||
      official['forcedKill'] != false ||
      official['automaticRetry'] != false ||
      official['officialPIDAbsent'] != true ||
      official['officialPGAbsent'] != true ||
      (official['jobDirectoriesPresent']! as List).isNotEmpty ||
      docsSurfaceJsonSha256((start['source']! as Map)['Git']) !=
          docsSurfaceJsonSha256([input['sourceHead'], input['sourceTree']]) ||
      docsSurfaceJsonSha256((end['source']! as Map)['Git']) !=
          docsSurfaceJsonSha256([input['sourceHead'], input['sourceTree']])) {
    throw StateError(
      'The actual successful original embedded build is required.',
    );
  }
  final stages = (end['stages']! as List).cast<Map<String, Object?>>();
  final declared = (config['stages']! as List).cast<Map<String, Object?>>();
  if (stages.isEmpty ||
      stages.length != declared.length ||
      stages.indexed.any(
        (entry) =>
            entry.$2['exitCode'] != 0 ||
            entry.$2['name'] != declared[entry.$1]['name'] ||
            entry.$2['cwd'] != declared[entry.$1]['cwd'] ||
            docsSurfaceJsonSha256(entry.$2['argv']) !=
                docsSurfaceJsonSha256(declared[entry.$1]['argv']),
      ) ||
      !stages.any((row) {
        final argv = (row['argv']! as List).cast<String>();
        return row['cwd'] == buildSite &&
            argv.contains('build') &&
            argv.contains('--optimize=1') &&
            (argv.contains('--input=$kNormalPlaygroundServerEntry') ||
                (argv.contains('--input') &&
                    argv.indexOf('--input') + 1 < argv.length &&
                    argv[argv.indexOf('--input') + 1] ==
                        kNormalPlaygroundServerEntry));
      })) {
    throw StateError('The declared normal peer build did not complete.');
  }
  // Generated options may be declared outputs of this job. Do not relabel a
  // changed physical output as sourceSTART==EOF or a new source capability.
}

void _requireAssetBoundary(Directory root, List<Map<String, Object?>> files) {
  final names = files.map((row) => row['path']! as String).toSet();
  if (!names.containsAll([
        'index.html',
        'flutter_bootstrap.js',
        'flutter.js',
        'main.dart.js',
      ]) ||
      !names.any((name) => p.basename(name) == kNormalPlaygroundClientBundle) ||
      files.any(
        (row) =>
            p.isAbsolute(row['path']! as String) ||
            p.split(row['path']! as String).contains('..'),
      ) ||
      !File(
        p.join(root.path, 'index.html'),
      ).readAsStringSync().contains(kNormalPlaygroundClientBundle)) {
    throw StateError(
      'The original peer bundle and normal Flutter bootstrap assets '
      'are required.',
    );
  }
}

void _regular(File file) {
  if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
      FileSystemEntityType.file) {
    throw StateError('An original regular build file is required.');
  }
}

Map<String, Object?> _fingerprint(File file) {
  _regular(file);
  final bytes = file.readAsBytesSync();
  return {
    'sha256': sha256.convert(bytes).toString(),
    'bytes': bytes.length,
    'mode': file.statSync().mode & 0x1ff,
  };
}

void _requireFingerprint(File file, Map<String, Object?> expected) {
  _readVerified(file, expected);
}

List<int> _readVerified(File file, Map<String, Object?> expected) {
  _regular(file);
  final bytes = file.readAsBytesSync();
  _regular(file);
  if (sha256.convert(bytes).toString() != expected['sha256'] ||
      bytes.length != expected['bytes'] ||
      (file.statSync().mode & 0x1ff) != expected['mode']) {
    throw StateError(
      'An original completed build byte/mode changed: ${file.path}',
    );
  }
  return bytes;
}

Map<String, Object?> _json(File file) =>
    (jsonDecode(file.readAsStringSync()) as Map).cast<String, Object?>();

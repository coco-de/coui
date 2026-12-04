#!/usr/bin/env dart

/// Exports original scene inputs and reviewed differences without rendering.
library;

import 'dart:convert';
import 'dart:io';

import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:path/path.dart' as p;

import 'src/cli/flags.dart';
import 'src/model/docs_scene_body_contract.dart';
import 'src/model/docs_surface_capture_request.dart';

void main(List<String> args) {
  try {
    _generate(parseDocsSceneBodyArguments(args));
  } on FormatException catch (error) {
    _fail(error);
  } on FileSystemException catch (error) {
    _fail(error);
  } on ProcessException catch (error) {
    _fail(error);
  }
}

void _fail(Object error) {
  stderr.writeln('[docs_scene_body_contract] $error');
  exitCode = ParityExitCode.infraFailed;
}

/// Closed metadata-only CLI inputs. No component, style or outcome filters.
final class DocsSceneBodyArguments {
  const DocsSceneBodyArguments({
    required this.manifest,
    required this.manifestSha256,
    required this.mismatchBook,
    required this.mismatchBookSha256,
    required this.sourceHead,
    required this.sourceTree,
    required this.output,
  });

  final String manifest;
  final String manifestSha256;
  final String mismatchBook;
  final String mismatchBookSha256;
  final String sourceHead;
  final String sourceTree;
  final String output;
}

/// Rejects unknown, missing, empty, repeated and positional arguments.
DocsSceneBodyArguments parseDocsSceneBodyArguments(List<String> args) {
  const names = {
    'manifest',
    'manifest-sha256',
    'mismatch-book',
    'mismatch-book-sha256',
    'source-head',
    'source-tree',
    'out',
  };
  final flags = parseFlags(args);
  if (args.length != names.length ||
      flags.length != names.length ||
      !flags.keys.toSet().containsAll(names) ||
      flags.values.any((v) => v.trim().isEmpty) ||
      args.any((a) => !a.startsWith('--') || !a.contains('=')) ||
      !RegExp(r'^[0-9a-f]{64}$').hasMatch(flags['manifest-sha256']!) ||
      !RegExp(r'^[0-9a-f]{64}$').hasMatch(flags['mismatch-book-sha256']!) ||
      !RegExp(r'^[0-9a-f]{40}$').hasMatch(flags['source-head']!) ||
      !RegExp(r'^[0-9a-f]{40}$').hasMatch(flags['source-tree']!)) {
    throw const FormatException(
      'Required: --manifest=PATH --manifest-sha256=SHA256 '
      '--mismatch-book=PATH --mismatch-book-sha256=SHA256 '
      '--source-head=HEAD --source-tree=TREE --out=NEW_PATH',
    );
  }
  return DocsSceneBodyArguments(
    manifest: flags['manifest']!,
    manifestSha256: flags['manifest-sha256']!,
    mismatchBook: flags['mismatch-book']!,
    mismatchBookSha256: flags['mismatch-book-sha256']!,
    sourceHead: flags['source-head']!,
    sourceTree: flags['source-tree']!,
    output: flags['out']!,
  );
}

void _generate(DocsSceneBodyArguments args) {
  final root = findRepoRoot();
  _requireSource(root, args.sourceHead, args.sourceTree);
  final manifest = File(p.normalize(p.absolute(args.manifest)));
  final mismatchFile = File(p.normalize(p.absolute(args.mismatchBook)));
  final output = newDocsSceneBodyOutput(
    sourceRoot: root,
    inputs: [manifest, mismatchFile],
    outputPath: args.output,
  );
  final manifestBytes = _readFile(manifest);
  final mismatchBytes = _readFile(mismatchFile);
  if (docsSurfaceBytesSha256(manifestBytes) != args.manifestSha256 ||
      docsSurfaceBytesSha256(mismatchBytes) != args.mismatchBookSha256) {
    throw const FormatException(
      'Literal manifest/review input digest changed.',
    );
  }
  final descriptors = docsSceneBodyDescriptors(
    jsonDecode(utf8.decode(manifestBytes)),
  );
  final reviewed = DocsSceneBodyMismatchBook.fromJson(
    jsonDecode(utf8.decode(mismatchBytes)),
  );
  final sourceBytes = <String, List<int>>{};
  final sourceRefs = <String, DocsSceneBodySource>{};
  DocsSceneBodySource source(String repoPath) {
    // The model checks portable paths before they are used for file access.
    validateDocsSceneBodyRepoPath(repoPath);
    return sourceRefs.putIfAbsent(repoPath, () {
      final file = File(p.join(root.path, repoPath));
      final actual = file.resolveSymbolicLinksSync();
      if (!p.isWithin(root.resolveSymbolicLinksSync(), actual)) {
        throw const FileSystemException('Source file left the checkout.');
      }
      final bytes = _readFile(file);
      sourceBytes[repoPath] = bytes;
      return DocsSceneBodySource(
        repoPath: repoPath,
        sha256: docsSurfaceBytesSha256(bytes),
        bytes: bytes.length,
      );
    });
  }

  for (final path in _kMetadataSources) {
    source(path);
  }
  for (final declaration in reviewed.declarations) {
    for (final excerpt in [declaration.flutter, declaration.web]) {
      final current = source(excerpt.source.repoPath);
      excerpt.requireSourceBytes(sourceBytes[current.repoPath]!);
    }
  }
  final documents = <String, DocsSceneBodySource>{};
  final componentScenes = <String, List<DocsScene>>{};
  final scenesByKey = <String, Map<String, Object?>>{};
  for (final descriptor in descriptors) {
    final component = descriptor['component']! as String;
    final scenes = componentScenes.putIfAbsent(component, () {
      final repoPath = 'docs_core/content/components/$component.md';
      documents[component] = source(repoPath);
      // This is the existing source parser, not another Markdown parser.
      // It constructs metadata nodes only; no selection factory is invoked.
      return readDocsScenes(
        component,
        contentDir: p.join(root.path, 'docs_core/content/components'),
      );
    });
    final matches = scenes.where(
      (scene) => scene.reference == descriptor['variant'],
    );
    if (matches.length != 1) {
      throw const FormatException(
        'Missing or ambiguous original source scene.',
      );
    }
    final scene = matches.single;
    final originalFile = p.join(root.path, documents[component]!.repoPath);
    final originPrefix = '$originalFile:';
    if (scene.origins.any((origin) => !origin.startsWith(originPrefix))) {
      throw const FormatException('Original document origin changed.');
    }
    scenesByKey[descriptor['key']! as String] = scene.toJson();
  }
  final contract = DocsSceneBodyContract(
    manifestSha256: args.manifestSha256,
    manifestBytes: manifestBytes.length,
    reviewedMismatchSha256: args.mismatchBookSha256,
    reviewedMismatchBytes: mismatchBytes.length,
    sourceHead: args.sourceHead,
    sourceTree: args.sourceTree,
    reviewedMismatches: reviewed,
    sources: sourceRefs.values,
    descriptors: descriptors,
    scenesByKey: scenesByKey,
    documentsByComponent: documents,
  );
  DocsSceneBodyContract.fromJson(contract.toJson()).requireInputs(
    manifest: manifestBytes,
    reviewedMismatchInput: mismatchBytes,
    actualSourceHead: args.sourceHead,
    actualSourceTree: args.sourceTree,
  );
  void requireUnchangedInputs() {
    _requireSource(root, args.sourceHead, args.sourceTree);
    if (docsSurfaceBytesSha256(_readFile(manifest)) != args.manifestSha256 ||
        docsSurfaceBytesSha256(_readFile(mismatchFile)) !=
            args.mismatchBookSha256 ||
        sourceRefs.values.any((s) {
          final current = _readFile(File(p.join(root.path, s.repoPath)));
          return docsSurfaceBytesSha256(current) != s.sha256;
        })) {
      throw const FormatException('Metadata inputs changed during export.');
    }
  }

  requireUnchangedInputs();
  newDocsSceneBodyOutput(
    sourceRoot: root,
    inputs: [manifest, mismatchFile],
    outputPath: output.path,
  );
  output.parent.createSync(recursive: true);
  output.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(contract.toJson())}\n',
    flush: true,
  );
  requireUnchangedInputs();
  final mismatchCount = contract.rows.where((row) {
    final disposition = row['disposition']! as Map<String, Object?>;
    return disposition['status'] == 'fixtureMismatch';
  }).length;
  stdout.writeln(
    '[docs_scene_body_contract] ${contract.rows.length} '
    'original metadata rows, '
    '$mismatchCount reviewed fixture mismatches; '
    'all fields unproved; no factory, render, owner or pair evidence.',
  );
}

/// Validates a new external file without creating or reserving any path.
/// Normal host aliases are resolved; a symlink destination is never replaced.
File newDocsSceneBodyOutput({
  required Directory sourceRoot,
  required Iterable<File> inputs,
  required String outputPath,
}) {
  final candidate = p.normalize(p.absolute(outputPath));
  if (FileSystemEntity.typeSync(candidate, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw const FileSystemException(
      'Scene contract output must be a new path.',
    );
  }
  final resolved = _resolveFuture(candidate);
  bool overlaps(String other) =>
      p.equals(resolved, other) ||
      p.isWithin(resolved, other) ||
      p.isWithin(other, resolved);
  if (overlaps(sourceRoot.resolveSymbolicLinksSync()) ||
      inputs.any((file) => overlaps(file.resolveSymbolicLinksSync()))) {
    throw const FileSystemException('Scene output overlaps source or inputs.');
  }
  return File(resolved);
}

String _resolveFuture(String path) {
  var existing = Directory(path);
  final suffix = <String>[];
  while (FileSystemEntity.typeSync(existing.path, followLinks: false) ==
      FileSystemEntityType.notFound) {
    suffix.insert(0, p.basename(existing.path));
    existing = existing.parent;
  }
  if (!existing.existsSync()) {
    throw const FileSystemException('Output parent is not a directory.');
  }
  return p.normalize(
    p.joinAll([existing.resolveSymbolicLinksSync(), ...suffix]),
  );
}

List<int> _readFile(File file) {
  if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
      FileSystemEntityType.file) {
    throw FileSystemException('Expected an original regular file.', file.path);
  }
  return file.readAsBytesSync();
}

void _requireSource(Directory root, String head, String tree) {
  String git(List<String> args) {
    final result = Process.runSync('git', args, workingDirectory: root.path);
    if (result.exitCode != 0) {
      throw ProcessException('git', args, '${result.stderr}', result.exitCode);
    }
    return (result.stdout as String).trim();
  }

  if (git(['rev-parse', 'HEAD']) != head ||
      git(['rev-parse', 'HEAD^{tree}']) != tree ||
      git(['status', '--porcelain', '--untracked-files=all']).isNotEmpty) {
    throw const FormatException('A clean exact source head/tree is required.');
  }
}

// Parser/registry source declarations, not renderer invocation proof.
const List<String> _kMetadataSources = [
  'tool/parity/docs_scene_body_contract.dart',
  'tool/parity/src/model/docs_scene_body_contract.dart',
  'tool/parity/src/model/docs_surface_capture_request.dart',
  'tool/parity/src/model/matrix_entry.dart',
  'tool/parity/src/model/probe_spec.dart',
  'tool/parity/src/model/property_field.dart',
  'docs_core/lib/internal/preview/scene_file.dart',
  'docs_core/lib/internal/preview/scenes.dart',
  'docs_core/lib/internal/preview/native_docs_tag.dart',
  'docs_core/lib/internal/preview/selection.dart',
  'docs_core/lib/internal/preview/flutter_scene.dart',
  'docs_core/lib/internal/preview/web_scene.dart',
  'docs_core/lib/internal/preview/flutter_selection.dart',
  'docs_core/lib/internal/preview/web_selection.dart',
  'docs_core/lib/internal/preview/flutter_stage.dart',
  'docs_core/lib/internal/preview/web_stage.dart',
  'docs_core/lib/internal/preview/flutter_card_view.dart',
  'docs_core/lib/internal/preview/web_card_view.dart',
  'docs_core/lib/internal/preview/web_anatomy_view.dart',
  'docs_core/lib/internal/preview/web_playground_view.dart',
  'docs_core/lib/shared/playground_spec.dart',
  'docs_core/lib/shared/size_spec.dart',
  'docs_core/lib/previews/props/flutter_doc_demos.dart',
  'docs_core/lib/previews/props/web_doc_demos.dart',
  'docs_core/lib/previews/props/flutter_prop_previews.dart',
  'docs_core/lib/previews/props/web_prop_previews.dart',
  'docs_core/lib/previews/flutter_registry.dart',
  'docs_core/lib/previews/web_registry.dart',
  'docs_core/tool/gen_page_registry.dart',
];

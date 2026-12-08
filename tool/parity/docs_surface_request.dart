#!/usr/bin/env dart

// Like manifest.dart, this CLI maps rejected source/usage contracts to exit 2.
// ArgumentError and StateError are intentional rejection signals here.
// ignore_for_file: avoid_catching_errors

/// Predeclares an additive observation request from an unchanged docs manifest.
/// This records source identity and intent; it authenticates no producer read.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:path/path.dart' as p;

import 'src/cli/flags.dart';
import 'src/model/docs_normal_capture_context.dart';
import 'src/model/docs_surface_capture_request.dart';
import 'src/model/docs_surface_observation.dart';
import 'src/model/matrix_entry.dart';
import 'src/model/property_field.dart';
import 'src/source/docs_capture_surface.dart';

void main(List<String> args) {
  try {
    _generate(args);
  } on FormatException catch (error) {
    _fail(error);
  } on ArgumentError catch (error) {
    _fail(error);
  } on StateError catch (error) {
    _fail(error);
  } on FileSystemException catch (error) {
    _fail(error);
  } on ProcessException catch (error) {
    _fail(error);
  }
}

void _fail(Object error) {
  stderr.writeln('[docs_surface_request] $error');
  exitCode = ParityExitCode.infraFailed;
}

/// Shared authoring core. Existing main always supplies no context profile.
void writeDocsSurfaceRequests(
  List<String> args, {
  DocsNormalCaptureProfile? contextProfile,
}) => _generate(args, contextProfile: contextProfile);

/// Exact original six-flag contract, before source or filesystem access.
Map<String, String> parseDocsSurfaceRequestArguments(List<String> args) {
  const names = {
    'manifest',
    'manifest-sha256',
    'capture-id',
    'source-head',
    'source-tree',
    'out',
  };
  final flags = parseFlags(args);
  if (args.length != names.length ||
      flags.length != names.length ||
      !flags.keys.toSet().containsAll(names) ||
      flags.values.any((value) => value.trim().isEmpty) ||
      args.any((arg) => !arg.startsWith('--') || !arg.contains('='))) {
    throw ArgumentError(
      'Required: --manifest=PATH --manifest-sha256=SHA256 '
      '--capture-id=LABEL --source-head=HEAD --source-tree=TREE --out=NEW_PATH',
    );
  }
  return flags;
}

void _generate(
  List<String> args, {
  DocsNormalCaptureProfile? contextProfile,
}) {
  DocsSurfaceContext context(DocsSurfaceContext original) =>
      contextProfile?.contextFor(original) ?? original;
  final flags = parseDocsSurfaceRequestArguments(args);
  final source = findRepoRoot();
  final head = flags['source-head']!;
  final tree = flags['source-tree']!;
  _requireSource(source, head: head, tree: tree);
  final output = File(flags['out']!).absolute;
  if (FileSystemEntity.typeSync(output.path, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw const FileSystemException('Output must be a new owned path.');
  }
  var existingParent = output.parent;
  while (!existingParent.existsSync()) {
    existingParent = existingParent.parent;
  }
  final physicalSource = source.resolveSymbolicLinksSync();
  final physicalParent = existingParent.resolveSymbolicLinksSync();
  if (p.equals(physicalSource, physicalParent) ||
      p.isWithin(physicalSource, physicalParent)) {
    throw const FileSystemException(
      'Request output must be outside the source checkout.',
    );
  }
  final input = File(flags['manifest']!);
  final bytes = input.readAsBytesSync();
  final manifestSha = sha256.convert(bytes).toString();
  if (manifestSha != flags['manifest-sha256']) {
    throw const FormatException('Original manifest digest changed.');
  }
  final decoded = jsonDecode(utf8.decode(bytes));
  if (decoded is! Map || decoded.length != 1 || decoded['entries'] is! List) {
    throw const FormatException('Expected the original manifest envelope.');
  }
  final entries = <MatrixEntry>[];
  final requests = <DocsSurfaceCaptureRequest>[];
  final scenes = <String, List<DocsScene>>{};
  var supported = 0;
  for (final raw in decoded['entries']! as List) {
    if (raw is! Map || raw.keys.any((key) => key is! String)) {
      throw const FormatException('Expected an original matrix descriptor.');
    }
    final descriptor = raw.cast<String, Object?>();
    final entry = MatrixEntry.fromJson(descriptor);
    if (docsSurfaceJsonSha256(entry.toJson()) !=
        docsSurfaceJsonSha256(descriptor)) {
      throw const FormatException(
        'Original full descriptor cannot be reduced.',
      );
    }
    if (!entry.variant.startsWith(docsScenePrefix)) {
      throw const FormatException('A docs request needs every original scene.');
    }
    final matches = scenes
        .putIfAbsent(
          entry.component,
          () => readDocsScenes(
            entry.component,
            contentDir: '${source.path}/docs_core/content/components',
          ),
        )
        .where((scene) => scene.reference == entry.variant)
        .toList();
    if (matches.length != 1) {
      throw const FormatException(
        'Expected one actual original document scene.',
      );
    }
    final scene = matches.single;
    final contract = DocsCaptureSurface(
      scene,
      sourceComponent: entry.component,
    );
    if (contract.supportsPlayground) supported++;
    entries.add(entry);
    requests.add(
      DocsSurfaceCaptureRequest(
        captureId: flags['capture-id']!,
        descriptor: descriptor,
        identity: DocsSurfaceIdentity(
          quantityId: DocsCaptureSurface.quantity,
          recipeVersion: 1,
          sceneValueSha256: contract.sceneValueSha256,
          descriptorSha256: docsSurfaceJsonSha256(descriptor),
          sourceHead: head,
          sourceTree: tree,
          // No authenticated shared case registry exists yet.
          sharedCaseId: null,
          sharedCaseSha256: null,
        ),
        context: context(
          DocsSurfaceContext(
            themeMode: entry.theme.name,
            style: entry.surfaceStyle.name,
            interactionCase: 'original-scene-initial-properties',
            semanticCheckpoint: 'actual-mounted-selected-component-read',
            settlingPolicy: 'platform-canonical-capture-phase-unpaired-v1',
            constraintPolicyId: 'platform-documentation-host-unpaired-v1',
            constraintParameters: const {'correspondenceProved': false},
          ),
        ),
        dependencies: {
          for (final field in PropertyField.values)
            field: switch (field) {
              PropertyField.borderColor => {PropertyField.borderWidthPx},
              PropertyField.outlineOffsetPx => {PropertyField.outlineWidthPx},
              _ => <PropertyField>{},
            },
        },
      ),
    );
  }
  final book = DocsSurfaceCaptureBook(
    manifestSha256: manifestSha,
    captureId: flags['capture-id']!,
    requests: requests,
  )..requireEntries(entries, actualManifestSha256: manifestSha);
  DocsSurfaceCaptureBook.fromJson(book.toJson()).requireEntries(
    entries,
    actualManifestSha256: manifestSha,
  );
  _requireSource(source, head: head, tree: tree);
  if (sha256.convert(input.readAsBytesSync()).toString() != manifestSha) {
    throw const FormatException('Original manifest changed during generation.');
  }
  output.parent.createSync(recursive: true);
  output.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(book.toJson())}\n',
    flush: true,
  );
  _requireSource(source, head: head, tree: tree);
  stdout.writeln(
    '[docs_surface_request] ${entries.length} original rows, '
    '$supported supported semantic owners, '
    '${entries.length - supported} explicitly unsupported; '
    'no producer authentication or constraint correspondence claimed.',
  );
}

void _requireSource(
  Directory source, {
  required String head,
  required String tree,
}) {
  String git(List<String> args) {
    final result = Process.runSync('git', args, workingDirectory: source.path);
    if (result.exitCode != 0) {
      throw ProcessException('git', args, '${result.stderr}', result.exitCode);
    }
    return (result.stdout as String).trim();
  }

  if (!RegExp(r'^[0-9a-f]{40}$').hasMatch(head) ||
      !RegExp(r'^[0-9a-f]{40}$').hasMatch(tree) ||
      git(['rev-parse', 'HEAD']) != head ||
      git(['rev-parse', 'HEAD^{tree}']) != tree ||
      git(['status', '--porcelain', '--untracked-files=all']).isNotEmpty) {
    throw const FormatException(
      'A clean exact current source head/tree is required.',
    );
  }
}

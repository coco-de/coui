import 'dart:convert';
import 'dart:io';

import 'package:docs_core/internal/preview/native_docs_tag.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart';

import 'docs_original_button_role.dart';

/// Retains the actual original Native tag occurrence, including its complete
/// Markdown body. Legacy DocsScene VariantRow references have no body channel.
/// This source witness does not create a widget, style or source authority.
final class DocsOriginalNativeVariantRowSource {
  DocsOriginalNativeVariantRowSource._(
    this.scene,
    this.tag,
    this._file,
    this._bytes,
  ) : _sceneLiteral = jsonEncode(scene.toJson()),
      _tagLiteral = _literal(tag);

  factory DocsOriginalNativeVariantRowSource.read(DocsScene scene) {
    if (scene.tag != 'VariantRow' ||
        scene.reference != kOriginalPrimaryVariantRowReference ||
        scene.attributes['component'] != 'button' ||
        scene.attributes['name'] != 'primary') {
      throw const FormatException(
        'Original primary VariantRow source required.',
      );
    }
    final file = File(
      '${findRepoRoot().path}/docs_core/content/components/button.md',
    );
    if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw StateError('Original normal Markdown must remain a regular file.');
    }
    final bytes = file.readAsBytesSync();
    final matching = <DocsTag>[];
    void visit(String source) {
      for (final match in findDocsTags(source)) {
        final tag = match.tag;
        if (tag.name == scene.tag) {
          final parsed = visibleDocsScenes(
            source.substring(match.start, match.end),
            sourcePath: 'original-button-fragment.md',
          );
          if (parsed.any(
            (candidate) =>
                candidate.reference == scene.reference &&
                candidate.identity == scene.identity,
          )) {
            matching.add(tag);
          }
        }
        final body = tag.innerMarkdown;
        if (body != null) {
          visit(body);
        }
      }
    }

    visit(utf8.decode(bytes));
    if (matching.length != 1) {
      throw StateError(
        'fixtureMismatch: missing or ambiguous original primary VariantRow '
        'full body.',
      );
    }
    return DocsOriginalNativeVariantRowSource._(
      scene,
      matching.single,
      file,
      List.unmodifiable(bytes),
    );
  }

  final DocsScene scene;
  final DocsTag tag;
  final File _file;
  final List<int> _bytes;
  final String _sceneLiteral;
  final String _tagLiteral;
  bool _retired = false;

  void requireCurrent() {
    try {
      if (_retired ||
          FileSystemEntity.typeSync(_file.path, followLinks: false) !=
              FileSystemEntityType.file) {
        throw StateError('DOCS_ORIGINAL_VARIANT_SOURCE_CHANGED');
      }
      final now = _file.readAsBytesSync();
      if (now.length != _bytes.length ||
          now.indexed.any((entry) => entry.$2 != _bytes[entry.$1]) ||
          jsonEncode(scene.toJson()) != _sceneLiteral ||
          _literal(tag) != _tagLiteral) {
        throw StateError('DOCS_ORIGINAL_VARIANT_SOURCE_CHANGED');
      }
    } on Object {
      _retired = true;
      rethrow;
    }
  }

  void requireFor(DocsScene actualScene, DocsTag actualTag) {
    requireCurrent();
    if (!identical(actualTag, tag) ||
        actualScene.reference != scene.reference ||
        actualScene.identity != scene.identity) {
      _retired = true;
      throw StateError('DOCS_ORIGINAL_VARIANT_SOURCE_FOREIGN_INPUT');
    }
  }

  void close() => _retired = true;
}

String _literal(DocsTag tag) => jsonEncode({
  'name': tag.name,
  'attributes': tag.attributes,
  'innerMarkdown': tag.innerMarkdown,
});
